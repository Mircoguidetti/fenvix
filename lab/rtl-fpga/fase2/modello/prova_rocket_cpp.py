"""Rocket nel modello C++ (MODELLO-CPP.md §3 punto 5 e punto 7).

1. compila il chip FNX-IR come mgen.py (catene di mux ad albero, legalizzazione, C5a, C5, regola di k o `--k`),
   scrive il programma su file e lo rilegge;
2. `--cicli-rif` Vcycle in modello_rif e nel modello C++ insieme, stato uguale a ogni Vcycle (con i tempi dei due);
3. `--cicli` Vcycle con `corri` (C++, senza Python per ciclo) e l'interprete della fase 1 con gli stessi ingressi:
   lo sha256 dello stato per nome (uscite, registri, memorie; `veloce.forma_stato`) uguale a ogni ciclo, cioè tutti i
   bit a ogni ciclo; poi, con `--controllo`, il segno di fine e il valore di controllo del programma di prova letti
   dalla memoria MMIO del modello C++ (come fase1/prova_rocket.py).

Ingressi: solo `reset`, alto nei cicli [0, 20) e [N/2, N/2 + 20) come il banco della fase 1.
Uso: venv/python modello/prova_rocket_cpp.py FILE.fnx --cicli 24000 [--cicli-rif 300] [--k K] [--controllo]
"""
import argparse
import gc
import os
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir'), os.path.join(QUI, '..', '..', 'fase1')]
import compila_fpga  # noqa: E402
import compila  # noqa: E402
import esporta  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402

MEMORIA_MMIO = 'mmio_mem/srams/mem'
FINE_ATTESA, CONTROLLO_ATTESO = 0xC0FFEE01, 0x2D13DE8      # fase1/prova_rocket.py (controllo_atteso())


def costruisci_corri():
    sha = veloce.sha_sorgente()
    corri_cpp = os.path.join(QUI, 'corri.cpp')
    etichetta = veloce.hashlib.sha256((sha + veloce.sha_sorgente(corri_cpp) + veloce.OPZIONI).encode()).hexdigest()[:16]
    os.makedirs(veloce.CARTELLA, exist_ok=True)
    eseguibile = os.path.join(veloce.CARTELLA, f'corri-{etichetta}')       # uno per sorgenti e opzioni (FNXM_OPZIONI)
    if not os.path.exists(eseguibile):
        r = subprocess.run(['g++', '-std=c++17', *veloce.OPZIONI.split(), f'-DSORGENTE_SHA="{sha}"', '-I', QUI,
                            os.path.join(QUI, 'corri.cpp'), '-o', eseguibile + '.tmp'], capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f'compilazione di corri fallita:\n{r.stderr}')
        os.replace(eseguibile + '.tmp', eseguibile)
    return eseguibile


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('--cicli', type=int, default=24000)
    a.add_argument('--cicli-rif', type=int, default=300)
    a.add_argument('--k', type=int)
    a.add_argument('--L', type=int, default=14)
    a.add_argument('--reset', type=int, default=20)
    a.add_argument('--controllo', action='store_true')
    a.add_argument('--F', type=int, default=1, help='FPGA (FRA-FPGA.md): con F > 1 compila con compila_fpga')
    a = a.parse_args()
    f = fnx.leggi_testo(open(a.fnx).read())
    if [n for _i, n, _w in f.ingressi] != ['reset']:
        raise SystemExit('ingressi attesi: solo reset')
    t0 = time.time()
    tab = ISA.leggi_tabella()
    f0 = f
    if a.F > 1:                    # FRA-FPGA.md: il riferimento è l'interprete sul FNX-IR con le letture anticipate
        # (stessi nomi del programma, registri D compresi), confrontato a ogni ciclo con
        # l'interprete sul FNX-IR originale sui nomi originali
        doc, prog, info = compila_fpga.compila_fpga(f, a.F, k=a.k, L=a.L, tab=tab)
        f = info['fnx']
        print(f'compilazione: F = {a.F}, k = {info["k"]}, VCPL {info["vcpl"]} (per FPGA {info["vcpl_fpga"]}), '
              f'letture anticipate {info["letture_anticipate"]} su {info["letture_anticipabili"]}, operazioni {info["operazioni"]} -> {info["dopo_anticipa"]}, per FPGA '
              f'{info["operazioni_fpga"]} (copie {info["copie"]}), parole scambiate {info["parole_scambiate"]}, '
              f'{time.time() - t0:.1f} s', flush=True)
    else:
        W = compila_fpga.prepara(f)          # T6: catene di mux ad albero, legalizzazione, C5a
        doc, prog, info = compila.compila(W, k=a.k, L=a.L, tab=tab)
        print(f'compilazione: k = {info["k"]}, VCPL {info["vcpl"]}, {time.time() - t0:.1f} s', flush=True)
    meta = a.cicli // 2
    reset = lambda c: 1 if c < a.reset or meta <= c < meta + a.reset else 0   # noqa: E731
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, tab)
        p = modello_rif.Programma.da_file(nome, tab)
        # 2: modello_rif e C++ insieme
        m1, m2 = modello_rif.Macchina(p), veloce.Macchina(p)
        t1 = t2 = 0.0
        for c in range(a.cicli_rif):
            x = time.time()
            m1.scrivi_ingressi({'reset': reset(c)})
            s1 = m1.vcycle()
            y = time.time()
            m2.scrivi_ingressi({'reset': reset(c)})
            s2 = m2.vcycle()
            z = time.time()
            t1, t2 = t1 + y - x, t2 + z - y
            if s1 != s2:
                raise SystemExit(f'ciclo {c}: il modello C++ dà un altro stato del modello Python')
        print(f'{a.cicli_rif} Vcycle uguali fra modello_rif e modello C++ (stato per nome a ogni Vcycle); modello_rif '
              f'{a.cicli_rif / t1:.1f} Vcycle/s, modello C++ da Python (ctypes, stato per nome a ogni Vcycle) '
              f'{a.cicli_rif / t2:.1f} Vcycle/s (MISURATO)', flush=True)
        # 3: corri contro l'interprete
        with open(nome + '.fnxm', 'w') as g:
            g.write(esporta.testo(p))
        with open(nome + '.ing', 'w') as g:
            prima = None
            for c in range(a.cicli):
                if reset(c) != prima:
                    g.write(f'{c} {"reset".encode().hex()} {reset(c):x}\n')
                    prima = reset(c)
        corri = costruisci_corri()
        x = time.time()
        r = subprocess.run([corri, nome + '.fnxm', nome + '.ing', str(a.cicli), '--stato', str(a.cicli - 1)],
                           capture_output=True, text=True)
        t_corri = time.time() - x
        if r.returncode:
            raise SystemExit(f'corri: {r.stdout[-2000:]}{r.stderr[-2000:]}')
        print(r.stderr.strip(), flush=True)
        v = subprocess.run([corri, nome + '.fnxm', nome + '.ing', str(a.cicli), '--senza-hash'],
                           capture_output=True, text=True)      # velocità del motore da solo (punto 7)
        if v.returncode:
            raise SystemExit(f'corri --senza-hash: {v.stdout[-2000:]}{v.stderr[-2000:]}')
        print(f'senza hash: {v.stderr.strip()}', flush=True)
        righe = r.stdout.splitlines()
        hash_c = [ln.split()[1] for ln in righe if not ln.startswith('stato ')]
        foto = {bytes.fromhex(ln.split()[2]).decode('utf-8', 'surrogatepass') if ln.split()[2] != '-' else '': ln.split()[3:]
                for ln in righe if ln.startswith('stato ')}
        del m1, m2, doc, prog, info          # memoria (64 core: i due interpreti non stanno con la compilazione viva)
        if a.F == 1:
            del W
        gc.collect()
        rif = interprete.Interprete(f)
        rif0 = interprete.Interprete(f0) if f0 is not f else None
        x = time.time()
        for c in range(a.cicli):
            rif.imposta({'reset': reset(c)})
            uscite = rif.valuta()
            rif.fronte()
            if rif0:
                rif0.imposta({'reset': reset(c)})
                u0 = rif0.valuta()
                rif0.fronte()
                s1, s0 = rif.stato(), rif0.stato()
                if u0 != uscite or any(s1.get(n) != v for n, v in s0.items()):
                    raise SystemExit(f'ciclo {c}: il FNX-IR con le letture anticipate dà un altro stato dell\'originale')
            tutti = {d['nome']: rif.R[i] for i, d in f.regs.items()}     # anche i registri interni (stato()
            tutti.update(rif.stato())                                      # li salta): tutti i bit
            h = veloce.hash_stato(p, uscite, tutti)
            if h != hash_c[c]:
                raise SystemExit(f'ciclo {c}: hash dello stato diverso fra modello C++ ({hash_c[c]}) e interprete ({h})')
        t_rif = time.time() - x
        print(f'{a.cicli} cicli: stato per nome del modello C++ (corri) uguale all\'interprete della fase 1 a ogni '
              f'ciclo (sha256 di uscite, registri e memorie), hash finale {hash_c[-1][:16]}; corri {t_corri:.1f} s '
              f'compresa la lettura, interprete con l\'hash {t_rif:.1f} s (MISURATO)', flush=True)
        if a.controllo:
            parole = [int(x, 16) for x in foto[MEMORIA_MMIO]]
            ppv = p.memorie[MEMORIA_MMIO]['parole_per_voce']
            voce0 = sum(w << (16 * i) for i, w in enumerate(parole[:ppv]))
            fine, valore = voce0 & 0xFFFFFFFF, voce0 >> 32
            esito = fine == FINE_ATTESA and valore == CONTROLLO_ATTESO
            print(f'programma di prova (memoria MMIO del modello C++ all\'ultimo ciclo): segno di fine {fine:#x} '
                  f'(atteso {FINE_ATTESA:#x}), valore di controllo {valore:#x} (atteso {CONTROLLO_ATTESO:#x}): '
                  f'{"giusto" if esito else "SBAGLIATO"}', flush=True)
            if not esito:
                raise SystemExit(1)


if __name__ == '__main__':
    main()

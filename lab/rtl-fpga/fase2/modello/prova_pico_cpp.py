"""PicoRV32 nel modello C++ con il banco reattivo (MODELLO-CPP.md §3 punto 6).

Il banco della fase 1 (`fase1/banco/banco_pico.py`) guida `veloce.Macchina` ciclo per ciclo: gli ingressi del ciclo
dopo dipendono dalle uscite del modello C++. L'interprete della fase 1 gira con gli stessi ingressi (quelli del banco
guidato dal modello C++); a ogni ciclo lo sha256 dello stato per nome (`veloce.hash_stato`: uscite, tutti i registri
compresi gli interni, memorie) deve essere uguale. Si ferma quando il firmware finisce (trap) e controlla il testo e
il valore di fine del firmware contro la prova della fase 1 (`/tmp/prova_pico/risultato.txt`: 'ok\\n', 3331305460,
621533 cicli; MISURATO nella fase 1).

Uso: venv/python modello/prova_pico_cpp.py [--fnx /tmp/prova_pico/pico.fnx] [--fw /tmp/prova_pico/fw/firmware.bin]
     [--k K] [--cicli N]
"""
import argparse
import os
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir'), os.path.join(QUI, '..', '..', 'fase1', 'banco')]
import bilancia  # noqa: E402
import compila  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402
import isa as ISA  # noqa: E402
import legalizza  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402
from banco_pico import BancoPico  # noqa: E402

ATTESO = {'testo': 'ok\n', 'fine': 3331305460, 'cicli': 621533}     # fase 1, /tmp/prova_pico/risultato.txt


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--fnx', default='/tmp/prova_pico/pico.fnx')
    a.add_argument('--fw', default='/tmp/prova_pico/fw/firmware.bin')
    a.add_argument('--k', type=int)
    a.add_argument('--L', type=int, default=14)
    a.add_argument('--cicli', type=int, default=1000000)
    a.add_argument('--F', type=int, default=1, help='FPGA (FRA-FPGA.md): con F > 1 compila con compila_fpga')
    a = a.parse_args()
    f = fnx.leggi_testo(open(a.fnx).read())
    t0 = time.time()
    tab = ISA.leggi_tabella()
    f0 = f
    if a.F > 1:                 # come prova_rocket_cpp: riferimento = interprete sul FNX-IR con le letture anticipate,
        # confrontato a ogni ciclo con l'interprete sull'originale (nomi originali)
        import compila_fpga
        doc, prog, info = compila_fpga.compila_fpga(f, a.F, k=a.k, L=a.L, tab=tab)
        f = info['fnx']
        print(f'compilazione: F = {a.F}, k = {info["k"]}, VCPL {info["vcpl"]} (per FPGA {info["vcpl_fpga"]}), '
              f'parole scambiate {info["parole_scambiate"]}, {time.time() - t0:.1f} s', flush=True)
    else:
        W, _ = bilancia.bilancia(legalizza.legalizza(f))
        doc, prog, info = compila.compila(W, k=a.k, L=a.L, tab=tab)
        print(f'compilazione: k = {info["k"]}, VCPL {info["vcpl"]}, {time.time() - t0:.1f} s', flush=True)
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, tab)
        p = modello_rif.Programma.da_file(nome, tab)
    m = veloce.Macchina(p)
    rif = interprete.Interprete(f)
    rif0 = interprete.Interprete(f0) if f0 is not f else None
    banco = BancoPico(open(a.fw, 'rb').read())
    t_m = t_r = 0.0
    k = 0
    for k in range(a.cicli):
        ingressi = banco.ingressi(k)
        x = time.time()
        m.scrivi_ingressi(ingressi)
        s = m.vcycle()
        y = time.time()
        rif.imposta(ingressi)
        uscite = rif.valuta()
        rif.fronte()
        if rif0:
            rif0.imposta(ingressi)
            u0 = rif0.valuta()
            rif0.fronte()
            s1, s0 = rif.stato(), rif0.stato()
            if u0 != uscite or any(s1.get(n) != v for n, v in s0.items()):
                raise SystemExit(f'ciclo {k}: il FNX-IR con le letture anticipate dà un altro stato dell\'originale')
        tutti = {dd['nome']: rif.R[i] for i, dd in f.regs.items()}
        tutti.update(rif.stato())
        h_r = veloce.hash_stato(p, uscite, tutti)
        z = time.time()
        h_m = veloce.hash_stato(p, s['uscite'], {**s['registri'], **s['memorie']})
        t_m, t_r = t_m + y - x, t_r + z - y
        if h_m != h_r:
            diversi = [n for n in uscite if uscite[n] != s['uscite'].get(n)]
            raise SystemExit(f'ciclo {k}: stato diverso fra modello C++ e interprete (uscite diverse: {diversi[:5]})')
        banco.osserva(k, s['uscite'])          # il banco reagisce alle uscite del modello C++
        if banco.finito:
            break
    cicli = k + 1
    print(f'{cicli} cicli col banco reattivo guidato dal modello C++: stato per nome (sha256 di uscite, registri e '
          f'memorie) uguale all\'interprete a ogni ciclo, hash finale {h_m[:16]}; modello C++ da Python '
          f'{cicli / t_m:.1f} Vcycle/s, interprete con l\'hash {cicli / t_r:.1f} cicli/s (MISURATO)', flush=True)
    esito = {'testo': banco.testo, 'fine': banco.fine, 'cicli': cicli}
    print(f'firmware: testo {banco.testo!r}, valore di fine {banco.fine}, cicli {cicli}, accessi {banco.accessi}; '
          f'fase 1: {ATTESO}: {"uguale" if esito == ATTESO else "DIVERSO"}', flush=True)
    if esito != ATTESO:
        raise SystemExit(1)


if __name__ == '__main__':
    main()

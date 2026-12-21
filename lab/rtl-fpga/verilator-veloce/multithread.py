"""Verilator con più thread (PIANO-MULTITHREAD.md): stesso chip, stesso Verilog e stesso main della misura a un thread
(fase2/numeri/istruzioni_verilator.py, usato da fuori, senza cambiarlo), con `--threads N` di Verilator.

Per ogni N: modello con le stesse opzioni di istruzioni_verilator.costruisci più `--threads N`; controllo che
l'impronta (registri di ogni core e MMIO) ai cicli 1.200 e TEMPO sia uguale a quella del binario a un thread della
stessa corsa (stesso lavoro simulato); poi 3 corse a tempo, mediana, cicli al secondo (MISURATO).
Uso: multithread.py CHIP --lavoro DIR --thread 2 4 [--uscita FILE]
   (DIR = la cartella di lavoro già usata da istruzioni_verilator.py per lo stesso chip: serve il suo binario a 1 thread)
"""
import argparse
import os
import shutil
import statistics
import sys
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase2', 'numeri'))
import istruzioni_verilator as IV  # noqa: E402


# variante "fissa": lo stesso main, copiato e cambiato in una sola riga per chiamare ctx->threads(N), che in Verilator
# 5.054 è l'unico modo di chiedere l'assegnazione dei thread ai core (verilated.cpp: m_useNumaAssign = true solo in
# VerilatedContext::threads; verilated_threads.cpp: "NUMA assignment not requested"). Il file della fase 2 non si tocca.
# A 2 thread il pool ha 1 worker e Verilator non assegna niente ("too few threads"): lì "fisso" cambia solo il numero
# di worker del pool (1 invece dei 3 del contesto di serie, che parte con 4 su 4 vCPU). Il fissaggio vale a 4 thread.
RIGA_CTX = 'VerilatedContext* ctx = new VerilatedContext;'


def main_fisso(obj, n):
    with open(os.path.join(IV.QUI, 'vl_misura.cpp')) as f:
        testo = f.read()
    if testo.count(RIGA_CTX) != 1:
        raise IV.ErroreMisura(f'vl_misura.cpp: riga del contesto trovata {testo.count(RIGA_CTX)} volte, attesa 1')
    p = os.path.join(obj, 'vl_misura_fisso.cpp')
    with open(p, 'w') as f:
        f.write(testo.replace(RIGA_CTX, RIGA_CTX + f' ctx->threads({n});'))
    return p


def costruisci_mt(file_v, top, definizioni, lavoro, chip, n, lavori, fisso):
    """Come IV.costruisci (opzioni -O3 di Verilator e del C++), più --threads n, in una cartella sua."""
    obj = os.path.join(lavoro, f'misura-t{n}' + ('-fisso' if fisso else ''))
    shutil.rmtree(obj, ignore_errors=True)
    os.makedirs(obj)
    open(os.path.join(obj, 'sonda.inc'), 'w').close()
    sorgente = main_fisso(obj, n) if fisso else os.path.join(IV.QUI, 'vl_misura.cpp')
    t0 = time.time()
    IV.esegui([IV.VERILATOR, '--cc', '--exe', '-O3', '--threads', str(n), '--x-assign', '0', '--x-initial', '0',
               '--no-timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top, '-CFLAGS', '-O3',
               *[f'-D{x}' for x in definizioni], '--Mdir', obj, sorgente, file_v,
               '-o', 'vl_misura'])
    t_v = time.time() - t0
    voci, mmio, core = IV.scegli(chip, IV.dichiarazioni(obj, top))
    IV.scrivi_sonda(obj, top, voci, mmio, core)
    t0 = time.time()
    r = IV.esegui(['make', '-j', str(lavori), '-C', obj, '-f', f'V{top}.mk', 'OPT_FAST=-O3', 'OPT_SLOW=-O3',
                   'OPT_GLOBAL=-O3'])
    righe = [x for x in r.stdout.split('\n') if x.startswith('g++') and ' -c ' in x]
    senza = [x for x in righe if '-O3' not in x.split()]
    if senza:
        raise IV.ErroreMisura(f'righe di g++ senza -O3: {senza[:2]}')
    return os.path.join(obj, 'vl_misura'), f'verilator {t_v:.0f} s, g++ {time.time() - t0:.0f} s, {len(righe)} file'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('chip', choices=sorted(IV.CORE))
    a.add_argument('--lavoro', required=True)
    a.add_argument('--thread', type=int, nargs='+', required=True)
    a.add_argument('--uscita')
    a.add_argument('--lavori', type=int, default=3)
    a.add_argument('--cicli', type=int, help='cicli delle corse a tempo (predefinito: quelli della fase 2)')
    x = a.parse_args()
    lavoro = os.path.abspath(x.lavoro)
    file_v, top, definizioni, fw = IV.verilog(x.chip, lavoro)
    nt = x.cicli or IV.TEMPO[x.chip]
    righe, errori = [], []

    def scrivi(r):
        righe.append(r)
        print(r, flush=True)

    uno = os.path.join(lavoro, 'misura', 'vl_misura')
    if not os.path.exists(uno):
        raise SystemExit(f'manca il binario a un thread {uno}: lanciare prima istruzioni_verilator.py')
    scrivi(f'# multithread {x.chip}: {file_v}, {os.cpu_count()} CPU viste dal sistema')
    # riferimento e tempo a 1 thread nella stessa corsa, stesso modo (3 corse, mediana)
    rif = {}
    prove = [(1, False)] + [(n, f) for n in x.thread for f in (False, True)]
    for n, fisso in prove:
        nome = f'{n}{" fisso" if fisso else ""}'
        if n == 1:
            b, info = uno, 'binario di istruzioni_verilator.py'
        else:
            b, info = costruisci_mt(file_v, top, definizioni, lavoro, x.chip, n, x.lavori, fisso)
        tempi, uguale, imp = [], True, {}
        for _ in range(3):
            u, sec = IV.corri(b, nt, fw)
            tempi.append(sec)
            imp = IV.leggi(u)['impronta']
            if n == 1 and not rif:
                rif = imp
            # ogni corsa, non solo l'ultima (rilievo 4 del revisore del piano)
            uguale = uguale and all(imp.get(c) == rif.get(c) is not None for c in sorted({IV.CONTROLLO, nt}))
        if not uguale:
            errori.append(f'impronta a {nome} thread diversa da 1 thread')
        med = statistics.median(tempi)
        scrivi(f'thread {nome}: {info}; tempo {nt} cicli: {", ".join(f"{t:.3f}" for t in tempi)} s, mediana {med:.3f} s, '
               f'{int(float(f"{nt / med:.3g}"))} cicli/s (MISURATO); impronta {imp.get(nt)} '
               f'{"uguale a 1 thread in 3 corse su 3" if uguale else "DIVERSA da 1 thread"}')
    scrivi('ESITO multithread ' + ('impronte uguali' if not errori else 'ERRORI: ' + '; '.join(errori)))
    if x.uscita:
        with open(x.uscita, 'a') as f:
            f.write('\n'.join(righe) + '\n\n')
    return 1 if errori else 0


if __name__ == '__main__':
    sys.exit(main())

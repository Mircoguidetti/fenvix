"""Passo A: per ogni FPGA, da sola, sparge fra i core il lavoro che serve alle altre (spargi.py), con chi riceve che legge dal ciclo 0.
Uso: python3 passo_a.py CARTELLA X P FPGA...    (scrive CARTELLA/div<X>-<p>.pkl: la divisione nuova fra i core)"""
import multiprocessing
import os
import pickle
import sys
import time

import sys

sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')]
import rete
from scambio import entrate
from spargi import spargi

PESO = 2600         # istruzioni di un core oltre le quali le parole che gli arrivano le prende un core più scarico


def una(a):
    cartella, X, P, p = a
    t0 = time.time()
    f = rete.Fpga(cartella, p)
    log = []

    def prova(_d):
        g = f.grafo(entrate(f, 'uno', PESO))
        coda = g.dura.copy()
        coda[g.xs] = rete.L + X
        prio = g.priorita(coda)
        t = g.calendario(None, coda, prio)
        log.append((int(t[g.xs].max()), int((t + g.dura).max())))
        return int((t + coda).max()), prio[:len(f.P.nodi)], g.jackson(g.teste(), prio)
    prima = len(set(f.div.core.values()))
    v, div, storia = spargi(f, prova, P)
    with open(os.path.join(cartella, f'div{X}-{p}.pkl'), 'wb') as h:
        pickle.dump(div, h)
    return p, prima, storia, log, round(time.time() - t0)


if __name__ == '__main__':
    cartella, X, P = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    with multiprocessing.Pool(int(os.environ.get('PROCESSI', 3))) as pool:
        for p, _k, storia, log, s in pool.imap_unordered(una, [(cartella, X, P, int(p)) for p in sys.argv[4:]], chunksize=1):
            i = min(range(len(storia)), key=lambda q: storia[q])
            print(f'FPGA {p}: periodo con scambio X {X} in coda e a = 0: {storia[0][0]} -> {storia[i][0]} (limite di Jackson {storia[i][1]}); '
                  f'ultimo XSEND {log[0][0]} -> {log[i][0]}; calcolo {log[0][1]} -> {log[i][1]}; {len(storia) - 1} passi, {s} s', flush=True)

"""Il periodo sotto il quale nessun calendario può scendere con queste divisioni, contando solo le dipendenze (PIANO.md §3, passo 5).

Un valore che entra nella FPGA p dalla FPGA i e serve a calcolare quello che p manda a j obbliga: XSEND verso j >= XRCV da i + cammino.
Ogni giro di FPGA dà P >= media dei (cammino + L + X) lungo il giro. Il massimo sui giri si trova sul grafo delle 56 coppie.
Uso: python3 limite.py CARTELLA 'FILE-%.pkl' X...
"""
import multiprocessing
import sys

import numpy as np

import rete
from insieme import grafo_di
from scambio import F, Scambio

NIENTE = -10 ** 7


def cammini(grafi):
    """D[p][i][j]: il cammino più lungo in p da un XRCV di una parola di i a un XSEND di una parola letta da j."""
    s, D = Scambio(grafi), np.full((F, F, F), NIENTE, np.int64)
    for p, g in enumerate(grafi):
        da_chi = np.array([o for o, _s in g.xr_parola])
        for i in range(F):
            testa = np.full(g.n, NIENTE, np.int32)
            testa[g.xr[da_chi == i]] = 0
            fine = g.teste(testa)
            for n, lotto in s.manda[p]:
                j = s.a[lotto]
                D[p, i, j] = max(D[p, i, j], int(fine[g.xs[n]]))
    return D


def media_massima(D, X):
    """la media più grande su un giro: archi = coppie (i, p), dall'arco (i, p) all'arco (p, j) con peso D + L + X."""
    def cresce(P):                                      # c'è un giro con media sopra P?
        v = np.zeros((F, F))
        for _ in range(F * F + 1):
            nuovo = v.copy()
            for p in range(F):
                nuovo[p] = np.maximum(nuovo[p], (v[:, p, None] + D[p] + rete.L + X - P).max(axis=0))
            if (nuovo == v).all():
                return False
            v = nuovo
        return True
    lo, hi = 0, 20000
    while lo < hi:
        m = (lo + hi) // 2
        lo, hi = (m + 1, hi) if cresce(m) else (lo, m)
    return lo


if __name__ == '__main__':
    with multiprocessing.get_context('fork').Pool(3, maxtasksperchild=1) as pool:
        grafi = [r[0] for r in pool.map(grafo_di, [(sys.argv[1], p, sys.argv[2], False) for p in range(F)], chunksize=1)]
    D = cammini(grafi)
    vuoto = max(int(g.teste().max()) for g in grafi)
    carico = max(int(np.bincount(g.core).max()) for g in grafi)
    print(f'cammino più lungo da un arrivo a un invio, per FPGA: {D.max(axis=(1, 2)).tolist()}; istruzioni nel core più carico {carico}')
    for X in map(int, sys.argv[3:]):
        print(f'X {X}: nessun calendario sotto {max(media_massima(D, X), carico, vuoto)} (giro fra FPGA {media_massima(D, X)}, calcolo {max(carico, vuoto)})')

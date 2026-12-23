"""Sceglie per ogni FPGA uno dei semi di ridividi.py guardando il periodo CON lo scambio (il calcolo più corto senza scambio può essere il seme
sbagliato: rilievo del revisore, giro 4). Uguale per tutte le divisioni del chip.

Si parte da una scelta e si tratta sulle scadenze, un lotto per parola. Con quelle scadenze ferme si prova ogni seme in ogni FPGA e si tiene quello
che chiede il periodo più corto; poi si tratta di nuovo. Tre giri da ognuna delle partenze: la scelta di metti_div.py e i semi da soli.

Uso: python3 scegli_semi.py CARTELLA X SEME [SEME ...]     → CARTELLA/scelti-X<X>-<p>.pkl, e il periodo svelto dei semi da soli
"""
import multiprocessing
import os
import shutil
import sys

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'quota-scambio'))
from insieme import grafo_di  # noqa: E402
from rete import L  # noqa: E402
from scambio import F, Scambio  # noqa: E402

GIRI = 12


def chiede(s, p, t, r, X):
    """il periodo che la FPGA p chiede da sola: la fine del suo calcolo, e i suoi XSEND contro le prime letture (r) di chi riceve."""
    q = s.manda[p]
    fine = int((t + s.g[p].dura).max())
    return max(fine, int((t[s.g[p].xs[q[:, 0]]] + L + X - r[q[:, 1]]).max())) if len(q) else fine


def scegli(grafi, X, scelta, detto=print):
    """grafi[p][seme]; scelta: seme di ogni FPGA. Torna (P, scelta)."""
    def tratta(c):
        s = Scambio([grafi[p][c[p]] for p in range(F)])
        s = Scambio(s.g, {v: i for i, v in enumerate(s.voci)})
        return s, s.tratta(X, giri=GIRI)
    s, (P, scad, _t, m, _g) = tratta(scelta)
    meglio = P, list(scelta)
    for _giro in range(3):
        nuova = []
        for p in range(F):
            voti = []
            for k in range(len(grafi[p])):
                z = Scambio([grafi[q][k if q == p else scelta[q]] for q in range(F)], s.lotto)
                t = z.calendari(scad, np.full(z.n, X), m['fase_usata'], [p])[p]
                voti.append((chiede(z, p, t, m['r'], X), k != scelta[p], k))
            nuova.append(min(voti)[2])
        if nuova == scelta:
            break
        scelta = nuova
        s, (P, scad, _t, m, _g) = tratta(scelta)
        detto(f'   semi {scelta}: P {P}', flush=True)
        if P < meglio[0]:
            meglio = P, list(scelta)
    return meglio


def carica(a):
    cartella, p, seme = a
    return grafo_di((cartella, p, os.path.join(cartella, f's{seme}-%.pkl'), False))[::3]


def main():
    cartella, X, semi = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
    with multiprocessing.get_context('fork').Pool(3, maxtasksperchild=1) as pool:
        r = pool.map(carica, [(cartella, p, s) for p in range(F) for s in semi], chunksize=1)
    grafi = [[r[p * len(semi) + k][0] for k in range(len(semi))] for p in range(F)]
    solo = [[r[p * len(semi) + k][1] for k in range(len(semi))] for p in range(F)]
    prove = []
    for nome, c in [('calcolo più corto', [int(np.argmin(x)) for x in solo])] + [(f'seme {s}', [k] * F) for k, s in enumerate(semi)]:
        print(f'da {nome}:')
        prove.append(scegli(grafi, X, c))
    P, c = min(prove)
    for p in range(F):
        shutil.copyfile(os.path.join(cartella, f's{semi[c[p]]}-{p}.pkl'), os.path.join(cartella, f'scelti-X{X}-{p}.pkl'))
    print(f'X {X}: semi {[semi[k] for k in c]}, periodo svelto con un lotto per parola {P}')


if __name__ == '__main__':
    main()

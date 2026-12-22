"""Le 8 FPGA insieme con V = 1 (PIANO.md §3, passi 3 e 6): scadenze trattate fra chi manda e chi riceve, prima con un lotto per ogni
parola (il meglio che si può), poi con al più LOTTI lotti per coppia di FPGA (quello che il core v4 permette),
in più uno per le parole che nessuno legge.

Uso: python3 insieme.py CARTELLA USCITA [--div 'FILE-%.pkl'] [--X 2666 890 ...] [--lotti 6] [--giri 30] [--oggi] [--fasi]
  --div   divisioni fra i core di ridividi.py (% = numero della FPGA); senza, quelle di A2
  --oggi  il core di oggi che manda mentre calcola: niente XRCV, i valori che arrivano sono nei registri dal ciclo 0
  --fasi  le FPGA possono stare sfasate; senza, partono tutte insieme (la regola del contratto)
Scrive USCITA-X<X>.pkl (divisioni, lotti, scadenze, fasi, tempi) per controlla.py e rtl_quota.py.
"""
import argparse
import multiprocessing
import pickle
import time
import types

import numpy as np

import rete
from scambio import F, PESO, Scambio, entrate, registri_rete


def grafo_di(a):
    """(grafo leggero, senza i nodi del compilatore; divisione; VCPL di A2; calcolo senza scambio con questa divisione)."""
    cartella, p, div, oggi = a
    f = rete.Fpga(cartella, p)
    if div:
        with open(div.replace('%', str(p)), 'rb') as h:
            f.rifai(pickle.load(h))
    g0 = f.grafo()
    solo = int((g0.calendario() + g0.dura).max())
    g = g0 if oggi else f.grafo(entrate(f, 'uno', PESO))
    g.f = types.SimpleNamespace(p=p, NX=f.NX, NY=f.NY, lettori=set(f.lettori), arrivi=f.arrivi)
    return g, f.div, f.vcpl, solo


def tratta(grafi, X, quanti, giri, fasi=False, detto=print):
    """(Scambio, risultato di `tratta` con al più `quanti` lotti per coppia, P con un lotto per parola)."""
    s = Scambio(grafi, None, fasi)
    uno = s.tratta(X, giri=giri)                                # un lotto per coppia
    if quanti == 1:
        return s, uno, None
    s = Scambio(grafi, {v: i for i, v in enumerate(s.voci)}, fasi)
    r = s.tratta(X, giri=giri)
    migliore = Scambio(grafi, None, fasi), uno
    for k in sorted({quanti, (quanti + 1) // 2}):
        q = Scambio(grafi, s.lotto, fasi)
        scad = q.raggruppa(r[3], r[1], k)
        r2 = q.tratta(X, giri=giri, scad=scad, fase=r[3]['fase'])
        detto(f'   X {X}: al più {k} lotti per coppia ({q.n} in tutto): P {r2[0]}')
        if r2[0] < migliore[1][0]:
            migliore = q, r2
    detto(f'   X {X}: un lotto per coppia P {uno[0]}; un lotto per parola P {r[0]}')
    return (*migliore, r[0])


def main():
    a = argparse.ArgumentParser()
    a.add_argument('cartella')
    a.add_argument('uscita')
    a.add_argument('--div')
    a.add_argument('--X', type=int, nargs='+', default=[2666])
    a.add_argument('--lotti', type=int, default=6)
    a.add_argument('--giri', type=int, default=30)
    a.add_argument('--oggi', action='store_true')
    a.add_argument('--fasi', action='store_true')
    x = a.parse_args()
    t0 = time.time()
    with multiprocessing.get_context('fork').Pool(3, maxtasksperchild=1) as pool:
        grafi, divs, vcpl, solo = zip(*pool.map(grafo_di, [(x.cartella, p, x.div, x.oggi) for p in range(F)], chunksize=1))
    print(f'calcolo senza scambio: A2 {max(vcpl)}, con queste divisioni {max(solo)} {list(solo)}; {time.time() - t0:.0f} s', flush=True)
    for X in x.X:
        s, r, P_parola = tratta(grafi, X, x.lotti, x.giri, x.fasi)
        P, scad, t, m, _g = s.sfoltisci(r, X)
        lotto, da, verso, altre = s.non_lette(P)
        scad = np.append(scad, altre).astype(np.int64)
        lunghi = np.bincount(da, minlength=F).max(), np.bincount(verso, minlength=F).max()
        print(f'X {X}: P {P}{f" con le fasi {m["fase"].tolist()}" if x.fasi else ""}; {len(scad)} lotti (di parole non lette {len(altre)}), al più {lunghi[0]} in uscita e {lunghi[1]} in arrivo; '
              f'calcolo per FPGA {m["fine"].tolist()}; registri di rete {max(int(registri_rete(g, t[g.f.p]).max()) for g in grafi)}; {time.time() - t0:.0f} s', flush=True)
        with open(f'{x.uscita}-X{X}.pkl', 'wb') as h:
            pickle.dump(dict(v=P, parola=P_parola, solo=solo, div=list(divs), scad=scad, t=t, X=X, vcpl=max(vcpl), m=m, lotto=lotto, da=da, a=verso, n=len(scad),
                             g=[dict(xs=g.xs, casella=g.casella, xr=g.xr, xr_parola=g.xr_parola, core=g.core) for g in grafi]), h)


if __name__ == '__main__':
    main()

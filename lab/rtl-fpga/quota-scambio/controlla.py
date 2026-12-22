"""Controllo indipendente di un risultato di insieme.py: ogni calendario riletto dalle regole dell'ISA (verifica.py), i lotti in tempo,
registri, cassetta e lunghezza dei programmi. Uso: python3 controlla.py CARTELLA FILE.pkl"""
import multiprocessing
import pickle
import sys
import types

import rete
from scambio import F, PESO, entrate, registri_rete
from verifica import troppo, verifica, verifica_lotti


def una(p):
    f = rete.Fpga(CARTELLA, p)
    f.rifai(D['div'][p])
    g = f.grafo(entrate(f, 'uno', PESO))
    t, m = D['t'][p], D['m']
    scad = {(o, s): int(D['scad'][i]) for (o, s, q), i in D['lotto'].items() if q == p}
    err, conti = verifica(g, t, m['P'], scad)
    assert conti['rete'] == int(registri_rete(g, t).max()), 'il conto svelto dei registri di rete non è quello di verifica.py'
    xs, urg = t[g.xs], g.priorita(_solo_xsend(g)) > 0
    f.alleggerisci()
    leggero = types.SimpleNamespace(n=g.n, tipo=g.tipo, val=g.val, xs=g.xs, casella=g.casella,
                                    f=types.SimpleNamespace(p=p, lettori=set(f.lettori), arrivi=f.arrivi))
    return leggero, err, conti, dict(ultimo=int(xs.max()), fine=int((t + g.dura).max()), xrcv=len(g.xr), istruzioni=g.n,
                                     urgenti=round(100 * float(urg.mean()), 1), P90=int(sorted(xs)[int(.9 * len(xs))]))


def _solo_xsend(g):
    import numpy as np
    c = np.zeros(g.n, np.int32) - 10 ** 7
    c[g.xs] = rete.L
    return c


if __name__ == '__main__':
    CARTELLA = sys.argv[1]
    D = pickle.load(open(sys.argv[2], 'rb'))
    with multiprocessing.get_context('fork').Pool(2, maxtasksperchild=1) as pool:
        r = pool.map(una, range(F), chunksize=1)
    male = 0
    for p, (_g, err, conti, info) in enumerate(r):
        male += len(err) + len(troppo(conti))
        print(f'FPGA {p}: errori {err or 0}; {info}; {conti}{" NON STA: " + str(troppo(conti)) if troppo(conti) else ""}')
    di = lambda o, s, g: (o, g, D['lotto'][o, s, g])
    err, lotti = verifica_lotti([x[0] for x in r], [D['t'][p] for p in range(F)], D['m']['P'], D['X'], D['m']['fase'], di)
    err0, _l = verifica_lotti([x[0] for x in r], [D['t'][p] for p in range(F)], D['m']['P0'], D['X'], [0] * F, di)
    male += len(err) + len(err0)
    fine = max(x[3]['fine'] for x in r)
    print(f'P {D["m"]["P"]} (fasi {D["m"]["fase"].tolist()}), senza fasi {D["m"]["P0"]}; calcolo più lungo {fine}; lotti {len(lotti)}, in ritardo {len(err)} e {len(err0)}, '
          f'margine più piccolo {min(v[2] for v in lotti.values())}; ultimo XSEND {max(v[0] for v in lotti.values())}, '
          f'scadenze da {min(v[1] for v in lotti.values())} a {max(v[1] for v in lotti.values())}')
    print('CONTROLLO: OK' if not male and fine <= D['m']['P'] else f'CONTROLLO: {male} ERRORI')
    sys.exit(bool(male))

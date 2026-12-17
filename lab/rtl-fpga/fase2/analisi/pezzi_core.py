"""Voce C (SPOSTA.md §3): com'è fatto il lavoro di un core su una FPGA salvata da `salva_fpga.py` (MISURATO).

Per il core dato: i nodi del calendario per tipo e istruzione, i pezzi connessi dei suoi nodi `op` (archi fra nodi
dello stesso core), per i pezzi più grandi quanti archi interni, quanti nodi hanno più di un lettore nel pezzo, gli
archi che entrano da fuori (per core e tipo del nodo di partenza) e la coda più lunga.

Uso: pezzi_core.py FPGA.pkl CORE
"""
import collections
import os
import pickle
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import calendario as C  # noqa: E402


def main():
    d = pickle.load(open(sys.argv[1], 'rb'))
    c = int(sys.argv[2])
    W = d['W']
    P = C.pianifica(W, d['div'], d['L'], d['esporta'])
    assert P.vcpl == d['vcpl']
    nodi = P.nodi
    mie = [z for z in nodi if z.core == c]
    print(f'FPGA {d["fpga"]}, core {c}: {len(mie)} nodi {dict(collections.Counter(z.tipo for z in mie))}')
    print('  istruzioni', collections.Counter(W.istr[z.k]['nome'] for z in mie if z.tipo == 'op').most_common(8))
    dentro = {z.n for z in mie if z.tipo == 'op'}
    par = {n: n for n in dentro}

    def f(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    archi = set()
    for z in nodi:
        for s, _c in z.succ:
            if z.n in dentro and s.n in dentro:
                par[f(z.n)] = f(s.n)
                archi.add((z.n, s.n))
    pezzi = collections.Counter(f(n) for n in dentro)
    print(f'  pezzi connessi dei nodi op: {len(pezzi)}, dimensioni {sorted(pezzi.values(), reverse=True)[:10]}')
    for r, n in pezzi.most_common(3):
        membri = {x for x in dentro if f(x) == r}
        interni = [(a, b) for a, b in archi if a in membri]
        lettori = collections.Counter(a for a, _b in interni)
        da_fuori = collections.Counter()
        for z in nodi:
            for s, _c in z.succ:
                if s.n in membri and z.n not in membri:
                    da_fuori[(z.core, z.tipo)] += 1
        print(f'  pezzo di {n} nodi: {len(interni)} archi interni, {sum(1 for v in lettori.values() if v > 1)} nodi con '
              f'più di un lettore, {n - len(lettori)} senza lettore nel pezzo; archi da fuori {sum(da_fuori.values())}, '
              f'i primi {da_fuori.most_common(4)}; coda più lunga {max(nodi[x].prio for x in membri)}')


if __name__ == '__main__':
    main()

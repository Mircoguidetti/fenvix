"""Misura prima del codice della LUT (COMPILATORE.md C5): quante istruzioni tolgono i coni e di quanto si accorcia
il cammino critico (che su M-GEN fa il VCPL: 7.729 contro 547 x 14 = 7.658).

Uso: /home/claude/strumenti/venv/bin/python -B analisi/misura_lut.py <file.fnx> ...   (da fase2/)
Coni: dall'ultima istruzione in giù, AND/OR/XOR (non copie OR x, x), figli usati una volta sola, al più 4 foglie.
Tavola: foglie distinte in a, b, c, d nell'ordine in cui il cono le incontra; posti vuoti = la prima foglia (regola del
piano: la tavola non dipende da loro). Classe = la tavola più piccola fra i 24 ordini delle foglie.
"""
import collections
import itertools
import os
import sys

Q = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'compilatore')
sys.path[:0] = [Q, os.path.join(Q, '..', '..', 'fase1', 'fnxir')]
import fnx  # noqa: E402
import legalizza  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402

OPS = {'AND': lambda a, b: a & b, 'OR': lambda a, b: a | b, 'XOR': lambda a, b: a ^ b}


def permuta(t, p):
    """tavola con la foglia di posto i spostata al posto p[i]."""
    u = 0
    for idx in range(16):
        if t >> idx & 1:
            u |= 1 << sum(((idx >> i) & 1) << p[i] for i in range(4))
    return u


def misura(path):
    W = legalizza.legalizza(fnx.leggi_testo(open(path).read()))
    I = W.istr
    prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}
    usi = collections.Counter()
    for d in I:
        for c in CAMPI_REG:
            if c in d:
                usi[d[c]] += 1
    for _n, _w, xs in W.uscite:
        usi.update(xs)
    for s in W.stato.values():
        usi.update(s['next'])

    def logico(k):
        return I[k]['nome'] in OPS and I[k]['a'] != I[k]['b']
    preso, coni = set(), {}                      # radice -> (dentro, foglie)
    for k in range(len(I) - 1, -1, -1):
        if k in preso or not logico(k):
            continue
        foglie, dentro, cambiato = [I[k]['a'], I[k]['b']], [k], True
        while cambiato:
            cambiato = False
            for x in list(foglie):
                j = prod.get(x)
                if j is not None and j not in preso and logico(j) and usi[x] == 1:
                    nuove = list(dict.fromkeys([y for y in foglie if y != x] + [I[j]['a'], I[j]['b']]))
                    if len(nuove) <= 4:
                        foglie, cambiato = nuove, True
                        dentro.append(j)
                        preso.add(j)
                        break
        if len(dentro) > 1:
            coni[k] = (dentro, foglie)

    def tavola(k, foglie):
        t = 0
        for idx in range(16):
            val = {x: (idx >> i) & 1 for i, x in enumerate(foglie)}
            memo = {}

            def ev(x):
                if x in val:
                    return val[x]
                if x not in memo:
                    d = I[prod[x]]
                    memo[x] = OPS[d['nome']](ev(d['a']), ev(d['b']))
                return memo[x]
            if ev(I[k]['rd']):
                t |= 1 << idx
        return t                                  # posti vuoti: la tavola non dipende da loro (bit ripetuti)

    guadagno, cl = collections.Counter(), {}
    for k, (dentro, foglie) in coni.items():
        t = tavola(k, foglie)
        if len(foglie) < 4:                      # posti vuoti: rendi la tavola indipendente da loro (copia dei bit)
            n = len(foglie)
            t = sum(1 << idx for idx in range(16) if t >> (idx % (1 << n)) & 1)
        c = min(permuta(t, p) for p in itertools.permutations(range(4)))
        cl[k] = c
        guadagno[c] += len(dentro) - 1
    tenute = {c for c, _g in guadagno.most_common(32)}

    def profondita(fusi):
        tolte = {j for k in fusi for j in coni[k][0][1:]}
        prof = {}
        for k, d in enumerate(I):
            if d['nome'] == 'SET' or k in tolte:
                continue
            if k in fusi:
                arg = coni[k][1]
            else:
                arg = [d[c] for c in CAMPI_REG if c in d]
            prof[k] = 1 + max([prof[prod[x]] for x in arg if x in prod and prod[x] in prof], default=0)
        return max(prof.values(), default=1), len(I) - len(tolte)
    p0, n0 = profondita(set())
    p1, n1 = profondita(set(coni))
    p2, n2 = profondita({k for k in coni if cl[k] in tenute})
    print(f'{path}: istruzioni {len(I)}, AND/OR/XOR {sum(1 for k in range(len(I)) if logico(k))}, coni {len(coni)}, '
          f'classi {len(guadagno)}')
    print(f'  senza LUT:       cammino critico {p0}, istruzioni {n0}')
    print(f'  tutti i coni:    cammino critico {p1}, istruzioni {n1} ({100 * (n0 - n1) / n0:.1f}% in meno)')
    print(f'  32 classi:       cammino critico {p2}, istruzioni {n2} ({100 * (n0 - n2) / n0:.1f}% in meno), '
          f'cammino {100 * (p0 - p2) / p0:.1f}% più corto')


if __name__ == '__main__':
    for a in sys.argv[1:]:
        misura(a)

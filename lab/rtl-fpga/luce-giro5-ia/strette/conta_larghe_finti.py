"""Conta i nodi larghi (risultato o operando oltre 64 bit) di mul/div/mod, shrs e confronti con segno nei chip finti di
prova_strette.py, con o senza --larghe, per vedere che le forme larghe ci sono davvero.
Uso: python3 -I conta_larghe_finti.py SEME_DA SEME_A TILE... [--larghe]"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prova_strette as PS  # noqa: E402

arg = [x for x in sys.argv[1:] if x != '--larghe']
if '--larghe' in sys.argv:
    PS.LIMITE.update(aritmetica=127, shrs=260)          # come prova_strette.py --larghe
OPS = ('mul', 'divu', 'divs', 'modu', 'mods', 'shrs', 'slt', 'sle', 'sgt', 'sge')
totale = collections.Counter()
for seme in range(int(arg[0]), int(arg[1])):
    for nt in map(int, arg[2:]):
        f, _ist = PS.costruisci(seme, nt)
        c = collections.Counter()
        for _i, (n, w, a, _int) in f.nodi.items():
            if n in OPS and max([w] + [f.larghezze[x] for x in a]) > 64:
                c[n] += 1
        totale.update(c)
        print(f'seme {seme} tile {nt}: nodi larghi {dict(sorted(c.items()))}')
print('totale per operazione:', {n: totale.get(n, 0) for n in OPS})

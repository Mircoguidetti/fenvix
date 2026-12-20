"""Conta nel FNX-IR i nodi larghi (risultato o operando oltre 64 bit) di mul/div/mod, shrs e confronti con segno, e i
nodi di quelle operazioni di qualsiasi larghezza: (operazione, larghezza massima) -> numero di nodi.
Uso: python3 -I conta_larghe.py CHIP.fnx"""
import collections
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fase1', 'fnxir'))
import fnx as FNX  # noqa: E402

OPS = ('mul', 'divu', 'divs', 'modu', 'mods', 'shrs', 'slt', 'sle', 'sgt', 'sge')
f = FNX.leggi_testo(open(sys.argv[1]).read())
larghe, tutte = collections.Counter(), collections.Counter()
for _i, (n, w, a, _int) in f.nodi.items():
    if n in OPS:
        tutte[n] += 1
        m = max([w] + [f.larghezze[x] for x in a])
        if m > 64:
            larghe[(n, m)] += 1
print('nodi di queste operazioni, qualsiasi larghezza:', {n: tutte.get(n, 0) for n in OPS})
print('nodi larghi (operazione, larghezza massima):', sorted(larghe.items()), 'totale', sum(larghe.values()))

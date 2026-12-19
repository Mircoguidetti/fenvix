"""Luce giro 5, 16 tile: quanti nodi del FNX-IR hanno un operando in una fascia di larghezza diversa da quella del
risultato, con le fasce delle parole strette di larghezze.py (fino a 8 bit in 1 byte, 16 in 2, 32 in 4, 64 in 8,
oltre in più parole). Con parole strette ognuno di questi chiede una conversione.
Le costanti non contano (si scrivono già nella larghezza giusta). Uso: python3 -I operandi_misti.py CHIP.fnx"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx as FNX  # noqa: E402

FASCE = (8, 16, 32, 64, float('inf'))
fascia = lambda w: next(x for x in FASCE if w <= x)  # noqa: E731
f = FNX.leggi_testo(open(sys.argv[1]).read())
tot, misti, per_op = 0, 0, collections.Counter()
for i, n in f.nodi.items():
    if n[0] == 'const':
        continue
    tot += 1
    w = fascia(f.larghezze[i])
    if any(fascia(f.larghezze[a]) != w for a in n[2]
           if a in f.larghezze and not (a in f.nodi and f.nodi[a][0] == 'const')):
        misti += 1
        per_op[n[0]] += 1
print(f'nodi non costanti {tot}; con un operando di fascia diversa {misti} ({100 * misti / tot:.1f}%)')
print('per operazione:', ', '.join(f'{op} {k}' for op, k in per_op.most_common()))

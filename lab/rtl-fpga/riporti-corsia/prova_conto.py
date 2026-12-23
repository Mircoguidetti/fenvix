"""Il conto trova quello che deve trovare? Due prove, senza rifare corse.
1. Il calendario della FPGA 5 di lr10 fatto prima della correzione (`corsia-lr10`, revisione del giro 2): noto, 2 legami spezzati su 879.
   E quello della FPGA 5 dopo la correzione: 0.
2. Guasti apposta su quest'ultimo: un `ADDC` spostato in un altro core -> 1 spezzato (o 2, se ha anche chi legge il suo riporto).
Uso: venv-o8/python -I prova_conto.py PEZZI VECCHIO.pkl NUOVO.pkl TSV"""
import os
import pickle
import sys

sys.dont_write_bytecode = True
QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import conta_riporti as C  # noqa: E402
sys.path.insert(0, os.path.join(QUI, '..', 'o8-memorie'))
import lr10  # noqa: E402
import lut  # noqa: E402

pezzi, vecchio, nuovo, tsv = sys.argv[1:]
W = lut.fondi(lr10.programma(pezzi, '5')[0])[0]
core = {}
for nome, f, attesi in (('vecchio', vecchio, 2), ('nuovo', nuovo, 0)):
    with open(f, 'rb') as h:
        d = pickle.load(h)
    core = {z[3]: z[1] for z in d['nodi'] if z[0] == 'op'}
    n, rotti = C.conta(W, core, d['NX'] * d['NY'])
    C.scrivi_tsv(tsv, nome, W, core, d['NX'] * d['NY'])
    print(nome, n)
    assert n['legami_spezzati'] == attesi and n['legami'] == 879, n
leg = C.legami(W)
for k, p in (leg[0], leg[len(leg) // 2], leg[-1]):
    x = dict(core)
    x[k] = (x[k] + 1) % 300
    attesi = 1 + sum(1 for _a, b in leg if b == k)
    n, rotti = C.conta(W, x, d['NX'] * d['NY'])
    print('guasto', k, n['legami_spezzati'], 'atteso', attesi)
    assert n['legami_spezzati'] == attesi and any(a == k for a, _b in rotti)
print('tutto come atteso')

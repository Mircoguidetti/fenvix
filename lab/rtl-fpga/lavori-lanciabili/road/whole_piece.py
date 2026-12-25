"""The whole chip as one piece (one FPGA, no exchange), in the format that prepara.py reads. Usage: python -I whole_piece.py CHIP.fnx FOLDER
With --mix FOLDER P: what the instructions of piece P are, after the fusion into 4-input functions."""
import collections
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(HERE, '..', '..')
sys.path[:0] = [os.path.join(R, 'o8-memorie'), os.path.join(R, 'fase2', 'compilatore'), os.path.join(R, 'fase1', 'fnxir')]

if sys.argv[1] == '--mix':
    import lr10
    import lut
    W, _x = lr10.programma(sys.argv[2], sys.argv[3])
    W = lut.fondi(W)[0]
    c = collections.Counter(d['nome'] for d in W.istr if d['nome'] != 'SET')
    n = sum(c.values())
    print(n, 'instructions:', ', '.join(f'{k} {v} ({100 * v / n:.0f} %)' for k, v in c.most_common()))
else:
    import catene_mux
    import fnx
    os.makedirs(sys.argv[2], exist_ok=True)
    c = catene_mux.catene_mux(fnx.leggi_testo(open(sys.argv[1]).read()))[0]
    open(os.path.join(sys.argv[2], 'p0.fnx'), 'w').write(c.testo())
    pickle.dump({}, open(os.path.join(sys.argv[2], 'p0.caselle.pkl'), 'wb'))
    print(len(c.nodi), 'operations')

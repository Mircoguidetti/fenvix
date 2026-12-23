"""Il minimo che nessun numero di core può battere: la fila più lunga di istruzioni che si aspettano, per L (14) cicli l'una
(`fase2/compilatore/mgen.py`, `cammino`), per ogni FPGA di lr10. Gli invii fra core non sono contati: il VCPL vero sta sopra.
Uso: venv-o8/python -I minimo.py PEZZI > risultati/minimo-lr10sm.txt"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lr10  # noqa: E402  (mette nel percorso i moduli della fase 2)
import lut as LUT  # noqa: E402
import mgen  # noqa: E402

print('#FPGA\tistruzioni in fila\tminimo in cicli\tistruzioni in tutto')
for p in range(8):
    W, _e = lr10.programma(sys.argv[1], p)
    W = LUT.fondi(W)[0]
    n = mgen.cammino(W)
    print(p, n, n * lr10.misura.L, len(W.istr), sep='\t', flush=True)

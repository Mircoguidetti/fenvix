# MISURA: forme degli hw.array_get nell'MLIR di firtool (lunghezza, bit dell'indice, potenza di 2). Uso: python3 -I analisi/misura_array.py fase1/fnxir F.fir F.anno.json
import sys, collections
sys.path.insert(0, sys.argv[1])
import converti
fir = sys.argv[2]; anno = sys.argv[3]
mlir, _ = converti.mlir_da_firrtl(fir, anno, True)
st = collections.Counter()

import re
# conta le forme degli array letti: lunghezza e larghezza dell'indice
for m in re.finditer(r'hw\.array_get"\(%[\w.]+, %[\w.]+\) : \(!hw\.array<(\d+)x[^>]*>, i(\d+)\)', mlir):
    n, wi = int(m.group(1)), int(m.group(2))
    st[(n, wi, n == 1 << wi)] += 1
for k, v in sorted(st.items()): print(k, v)

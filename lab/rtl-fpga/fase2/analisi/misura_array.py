# MISURA: forme degli hw.array_get nell'MLIR di firtool (lunghezza, bit dell'indice, potenza di 2). Uso (da fase2/): python3 -I analisi/misura_array.py ../fase1/fnxir F.fir F.anno.json
import sys, collections
sys.path.insert(0, sys.argv[1])
import converti
fir = sys.argv[2]; anno = sys.argv[3]
mlir, _ = converti.mlir_da_firrtl(fir, anno, True)
st = collections.Counter()

import re
# conta le forme degli array letti: lunghezza e larghezza dell'indice
righe = [r for r in mlir.splitlines() if '"hw.array_get"' in r]
for r in righe:  # ogni lettura, anche con attributi {sv.namehint = ...} prima dei tipi (revisione C0)
    m = re.search(r':\s*\(!hw\.array<(\d+)x[^>]*>, i(\d+)\)', r)
    if m is None:
        raise SystemExit(f"riga non riconosciuta: {r[:200]}")
    n, wi = int(m.group(1)), int(m.group(2))
    st[(n, wi, n == 1 << wi)] += 1
print(f'letture hw.array_get: {len(righe)}')
for k, v in sorted(st.items()): print(k, v)

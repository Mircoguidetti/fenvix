#!/bin/bash
# Giro 8 dei revisori del codice N5: registro senza valore iniziale, con reset asincrono, che tiene se stesso (rc.v,
# due clock), lo stesso con un valore iniziale (rci.v) e, dalla prova a caso dopo il giro 8, un registro senza valore
# iniziale e senza reset che vale 4 o tiene se stesso (cz.v, un clock dichiarato: clkb=8@3). Convertitore v2 +
# confronto con Verilator (prova2.py, modi v2 e v0, semi 1 e 2). FNX_CONVERTI si può dare per provare un converti.py
# più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro8.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
P=$C/../../fnxir2/prova2.py
for f in rc rci cz; do
  echo "== $f.v"
  if [ $f = cz ]; then CL="--clock clkb=8@3"; else CL="--clock clka=2 --clock clkb=6@1"; fi
  if [ -n "${FNX_CONVERTI:-}" ]; then
    python3 -I - "$P" "$C/$f.v" $CL <<'PY' 2>&1 | grep -E "seme|ERRORE|Errore|DIFFERENZA" | cut -c1-220
import importlib.util, sys, runpy
spec = importlib.util.spec_from_file_location("converti", __import__("os").environ["FNX_CONVERTI"])
m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.argv = [sys.argv[1], sys.argv[2], "--top", "q", *sys.argv[3:], "--reset", "rst_n", "--tick", "300",
            "--semi", "1,2"]
try:
    runpy.run_path(sys.argv[0], run_name="__main__")
except m.ErroreConversione as e:
    print("ERRORE del convertitore:", e)
PY
  else
    python3 -I "$P" "$C/$f.v" --top q $CL --reset rst_n --tick 300 --semi 1,2 2>&1 \
      | grep -E "seme|ErroreConversione:" | cut -c1-220
  fi
done

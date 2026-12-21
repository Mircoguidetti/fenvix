#!/bin/bash
# Giro 9 dei revisori del codice N5 (gstack/43 e gstack/44): forme che il convertitore di allora accettava e che
# davano un risultato diverso da Verilator. y_a4, y_b4: variabile di stato scritta da una funzione con argomento
# output (dal giro 10 il convertitore le dà 0: devono passare con 0 differenze); y_b2, y_c8: memoria con elementi
# costanti e elementi con dati; y_aif: memoria che tiene se stessa scritta a mano; y_ag2: sotto-modulo con due
# parametri, uno a sole costanti; y_aw: memoria scritta tutta insieme; y_if2, y_ifin: registro dentro una interface
# (scritto dal modulo o dentro l'interface). Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi
# 1 e 2, 200 tick attivi). FNX_CONVERTI si può dare per provare un converti.py più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro10.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
P=$C/../../fnxir2/prova2.py
for f in y_a4.v y_b4.v y_b2.v y_c8.v y_aif.sv y_ag2.v y_aw.sv y_if2.sv y_ifin.sv; do
  echo "== $f"
  A="--clock clk=2"
  if [ -n "${FNX_CONVERTI:-}" ]; then
    python3 -I - "$P" "$C/$f" $A <<'PY' 2>&1 | grep -E "seme|ERRORE" | cut -c1-200
import importlib.util, sys, runpy
spec = importlib.util.spec_from_file_location("converti", __import__("os").environ["FNX_CONVERTI"])
m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.argv = [sys.argv[1], sys.argv[2], "--top", "q", *sys.argv[3:], "--tick", "200", "--semi", "1,2"]
try:
    runpy.run_path(sys.argv[0], run_name="__main__")
except m.ErroreConversione as e:
    print("ERRORE del convertitore:", e)
PY
  else
    python3 -I "$P" "$C/$f" --top q $A --tick 200 --semi 1,2 2>&1 | grep -E "seme|ErroreConversione:" | cut -c1-200
  fi
done

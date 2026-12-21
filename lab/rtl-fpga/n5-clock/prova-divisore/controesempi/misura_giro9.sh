#!/bin/bash
# Rilettura del giro 8 dei revisori del codice N5 (gstack/41 e gstack/42): registri senza valore iniziale che il
# controllo di allora non vedeva. x_p2, x_n3: registro con lo stesso nome in un sotto-modulo; x_p9, x_g1: sotto-modulo
# usato due volte con parametri diversi; x_p1: un altro registro r2_1; x_p5: registro q nel modulo q; x_p7, x_p7b:
# array packed e struct packed; x_bl: variabile di stato scritta solo con `=`; x_ua: memoria scritta solo con
# costanti. Forme giuste che devono passare: x_p4z (porta output reg con reset a 0 che tiene se stessa), x_p6b (enum
# con reset al valore 0). Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 1 e 2, 200 tick
# attivi). FNX_CONVERTI si può dare per provare un converti.py più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro9.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
P=$C/../../fnxir2/prova2.py
for f in x_p2 x_n3 x_p9 x_g1 x_p1 x_p5 x_p7 x_p7b x_bl x_ua x_p4z x_p6b; do
  echo "== $f.v"
  case $f in
    x_p*) A="--clock clka=2 --reset rst" ;;
    *) A="--clock clk=2" ;;
  esac
  if [ -n "${FNX_CONVERTI:-}" ]; then
    python3 -I - "$P" "$C/$f.v" $A <<'PY' 2>&1 | grep -E "seme|ERRORE" | cut -c1-200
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
    python3 -I "$P" "$C/$f.v" --top q $A --tick 200 --semi 1,2 2>&1 | grep -E "seme|ErroreConversione:" | cut -c1-200
  fi
done

#!/bin/bash
# Giro 10 dei revisori del codice N5 (gstack/45 e gstack/46): forme nuove sbagliate o fermate per sbaglio dalle copie
# con gli zeri del giro 10. Commenti con `;` dentro la dichiarazione (z_t1, z_t5, z_t6, z_c1, z_c6: devono passare con
# 0 differenze), ramo `ifdef` dentro la dichiarazione (z_t7: deve fermarsi), colonne spostate sulla stessa riga
# (z_t14: posedge di un filo negato dopo un registro azzerato, deve fermarsi per D6 come z_t14b; z_t8, z_t9, z_n1:
# discesa scritta giusta, devono passare con 0 differenze), messaggio col file dell'utente (z_t17: si ferma, il
# messaggio deve citare z_t17.sv e non una cartella fnx_zeri_). Convertitore v2 + confronto con Verilator (prova2.py,
# modi v2 e v0, semi 1 e 2, 200 tick attivi). FNX_CONVERTI si può dare per provare un converti.py più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro11.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
P=$C/../../fnxir2/prova2.py
for f in z_t1.v z_t5.v z_t6.v z_c1.v z_c6.v z_t7.v z_t14.v z_t14b.v z_t8.v z_t9.sv z_n1.v z_t17.sv; do
  echo "== $f"
  A="--clock clk=2"
  case $f in z_t14*) A="$A --reset rst_n";; esac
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

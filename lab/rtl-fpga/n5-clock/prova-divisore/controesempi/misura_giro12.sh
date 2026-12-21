#!/bin/bash
# Giro 11 dei revisori del codice N5 (gstack/47 e gstack/48): forme sbagliate o fermate per sbaglio dalle copie con
# gli zeri. Commento `/* */` prima del nome sulla stessa riga o su due righe, con il nome dentro (w_e1, w_e2, w_e3,
# w_e5, w_c1, w_c2: Verilator conta il commento come una colonna, lo 0 finiva nel commento; devono passare con 0
# differenze), `timeunit` dopo una porta ANSI (w_b3, w_a6b), `$bits(struct packed {...;...})` in una porta (w_a7),
# stessa variabile scritta con `always_ff` in una variante e `always` nell'altra (w_c2_varianti_ff): devono passare
# con 0 differenze; D6 con la colonna spostata da un commento (w_d4_d6: deve fermarsi per D6 come w_d4b_d6);
# identificatore con escape che contiene `//` (w_a3d: confronto delle sole uscite, senza --public-flat-rw, perché il
# banco non legge quel nome; deve passare con 0 differenze). Convertitore v2 + confronto con Verilator (prova2.py,
# modi v2 e v0, semi 1 e 2, 200 tick attivi). FNX_CONVERTI si può dare per provare un converti.py più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro12.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
P=$C/../../fnxir2/prova2.py
for f in w_e1_commento_prima.v w_e2_dich_commentata.v w_e3_dich_commentata_ff.sv w_e5_commento_su_due_righe.v \
         w_c1_comm.v w_c2_ff.sv w_b3_timeunit.sv w_a6b_timeunit.sv w_a7_bits.sv w_c2_varianti_ff.sv w_d4_d6.sv \
         w_d4b_d6.sv; do
  echo "== $f"
  A="--clock clk=2"
  case $f in w_d4*) A="$A --reset rst_n";; esac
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
echo "== w_a3d_esc.v (solo le uscite, senza --public-flat-rw)"
python3 -I - "$C/../../fnxir2" "$C/w_a3d_esc.v" <<'PY' 2>&1 | cut -c1-200
import importlib.util, os, sys, tempfile
alt = os.environ.get("FNX_CONVERTI")
if alt:
    spec = importlib.util.spec_from_file_location("converti", alt)
    m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
f = os.path.abspath(sys.argv[2])
with tempfile.TemporaryDirectory(prefix="n5_g12_") as cart:
    try:
        p = P.prepara([f], "q", ["clk=2"], cart)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:180])
        sys.exit(0)
    P.prepara_senza_pfrw(p, [f], cart)
    for seme in (1, 2):
        for modo in ("v2", "v0"):
            try:
                P.corsa_senza_pfrw(p, modo, seme, 200, [])
                print(f"  seme {seme} modo {modo}: 0 differenze sulle uscite in 200 tick attivi")
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:150]}")
PY

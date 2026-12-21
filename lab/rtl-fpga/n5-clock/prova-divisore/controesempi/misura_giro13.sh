#!/bin/bash
# Giro 12 dei revisori del codice N5 (gstack/49 e gstack/50): nome dichiarato che non c'è alla lettera sulla riga
# (identificatore con escape `\u ` uguale a `u`, o nome dato da una macro) con un'altra `u` sulla stessa riga
# (attributo, altro modulo, blocco generate vivo o spento). Il convertitore di 1d63612f, quando la colonna di
# Verilator non si poteva usare, cercava l'unica occorrenza del nome sulla riga e scriveva lì lo 0: risultato
# sbagliato. Dal giro 13 (decisione di Mirco del 21/12, "Torno al ripiego del giro 11") lo 0 non si scrive e decide
# la sonda: tutti devono fermarsi o passare con 0 differenze. v_a4 e v_r4 si confrontano sulle sole uscite (senza
# --public-flat-rw: il banco non trova in Verilator il nome della variabile nel blocco generate, H5).
# Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [FNX_CONVERTI=.../converti.py] bash .../misura_giro13.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
for f in v_a1_esc_gen.v v_a2_esc_mod.v v_a3_macro.v v_a4_macro_gen.sv v_a5_porta_ff.sv v_a6_sonda_porta_ff.sv \
         v_a7_esc_ff.sv v_r1_esc_genmorto.v v_r2_macro_genmorto.v v_r3_esc_ff.sv v_r4_esc_genvivo.v \
         v_r5_sonda_porta_ff.sv v_r6_esc_attributo.sv; do
  case $f in v_a4*|v_r4*) solo=1; echo "== $f (solo le uscite, senza --public-flat-rw)";; *) solo=0; echo "== $f";; esac
  python3 -I - "$C/../../fnxir2" "$C/$f" $solo <<'PY' 2>&1 | cut -c1-200
import importlib.util, os, sys, tempfile
alt = os.environ.get("FNX_CONVERTI")
if alt:
    spec = importlib.util.spec_from_file_location("converti", alt)
    m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
f, solo = os.path.abspath(sys.argv[2]), sys.argv[3] == "1"
with tempfile.TemporaryDirectory(prefix="n5_g13_") as cart:
    try:
        p = P.prepara([f], "q", ["clk=2"], cart)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:180])
        sys.exit(0)
    if solo:
        P.prepara_senza_pfrw(p, [f], cart)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                if solo:
                    P.corsa_senza_pfrw(p, modo, seme, 200, [])
                else:
                    P.corsa(p, modo, seme, 200, [])
                print(f"  seme {seme} modo {modo}: 0 differenze" + (" sulle uscite" if solo else ""))
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:150]}")
PY
done

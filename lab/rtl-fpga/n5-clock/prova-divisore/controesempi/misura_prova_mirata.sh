#!/bin/bash
# Prova mirata del 22/12/2026 (chiesta da Mirco dopo la chiusura di N5): casi scritti a mano accanto alla prova a
# caso fuzz/prova_mirata.py. pm_elemento_a_pezzi_dati, pm_elemento_intero_e_pezzo, pm_elemento_a_pezzi_bit_da_1:
# memoria piccola con un elemento scritto a pezzi di bit con dati (giusti: devono passare con 0 differenze; con il
# convertitore di 7065644b il primo e il terzo si fermano, fermata di troppo); pm_pezzo_costante e
# pm_elemento_mai_scritto: un pezzo o un elemento che circt-verilog sostituisce con una costante (devono fermarsi);
# pm_mem_*: memorie tenute intere con un elemento scritto solo con costanti (devono passare con 0 differenze).
# pm_d6_*, pm_c56_2_*: rilievo del revisore esterno (gstack/58): `line con un commento prima sulla stessa riga o
# dentro una macro (devono fermarsi; con il convertitore di 7065644b danno un valore sbagliato in silenzio).
# Ogni file deve fermarsi o passare con 0 differenze. Convertitore v2 + confronto con Verilator (prova2.py, modi
# v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): bash .../misura_prova_mirata.sh
# (per un altro commit: questo programma e i pm_* copiati in un albero fatto con git archive)
set -u
C=$(cd "$(dirname "$0")" && pwd)
while read -r f top rst clk; do
  [ "${rst:-}" = "-" ] && rst=""
  echo "== $f (top $top${rst:+, reset $rst})"
  python3 -I - "$C/../../fnxir2" "$C/$f" "$top" "${rst:-}" "${clk:-clka=2}" <<'PY' 2>&1 | cut -c1-220
import os, sys, tempfile
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
reset = [x for x in sys.argv[4].split(",") if x]
with tempfile.TemporaryDirectory(prefix="n5_pc_") as cart:
    f = os.path.join(cart, "q.v")
    with open(sys.argv[2]) as h:
        testo = h.read()
    with open(f, "w") as h:
        h.write(testo.replace("@SELF@", f))
    lavoro = os.path.join(cart, "lavoro")
    os.makedirs(lavoro)
    try:
        p = P.prepara([f], sys.argv[3], [sys.argv[5]], lavoro)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:200])
        sys.exit(0)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                P.corsa(p, modo, seme, 200, reset)
                print(f"  seme {seme} modo {modo}: 0 differenze")
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:160]}")
PY
done <<'LISTA'
pm_elemento_a_pezzi_dati.v q
pm_elemento_intero_e_pezzo.v q
pm_elemento_a_pezzi_bit_da_1.v q
pm_pezzo_costante.v q
pm_elemento_mai_scritto.v q
pm_mem_scritta_solo_costante.v q
pm_mem_elemento_costante.v q
pm_d6_commento_prima_di_line.v q rst_n clk=2
pm_c56_2_commento_prima_di_line.v q rst_n clk=2
pm_d6_line_in_macro.v q rst_n clk=2
LISTA

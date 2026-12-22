#!/bin/bash
# Revisione unica del piano C (gstack/55 = p_r55_*, gstack/56 = p_c56_*; 22/12/2026). Per la regola di Mirco ogni
# forma che dà un valore sbagliato in silenzio deve fermarsi con un messaggio. Forme: memoria divisa in registri in un
# modulo con copie di grandezza diversa (p_r55_mem_varianti_elementi, p_c56_1; p_r55_mem_varianti_fermata_di_troppo e
# p_c56_m2 sono le stesse famiglie nel verso delle fermate di troppo), elemento di memoria scritto a pezzi
# (p_r55_mem_elemento_diviso, p_c56_3), D6 aggirato con `line dentro `ifdef VERILATOR`/`ifndef VERILATOR`
# (p_r55_d6_ifdef_line, p_c56_2; p_r55_d6_controllo_senza_ifdef è il controllo dei revisori).
# Ogni file deve fermarsi o passare con 0 differenze. @SELF@ = percorso del file (copiato in una cartella temporanea).
# Convertitore v2 + confronto con Verilator (prova2.py, modi v2 e v0, semi 3 e 5, 200 tick attivi).
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): bash .../misura_pianoC.sh
# (per un altro commit: questo programma e i p_* copiati in un albero fatto con git archive)
set -u
C=$(cd "$(dirname "$0")" && pwd)
while read -r f top rst; do
  echo "== $f (top $top${rst:+, reset $rst})"
  python3 -I - "$C/../../fnxir2" "$C/$f" "$top" "${rst:-}" <<'PY' 2>&1 | cut -c1-220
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
        p = P.prepara([f], sys.argv[3], ["clk=2"], lavoro)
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
p_r55_mem_varianti_elementi.v t
p_r55_mem_varianti_fermata_di_troppo.v t
p_r55_mem_elemento_diviso.v t
p_r55_d6_ifdef_line.v q rst_n
p_r55_d6_controllo_senza_ifdef.v q rst_n
p_c56_1_memoria_varianti_elementi.v cima
p_c56_m2_memoria_due_dimensioni.v cima
p_c56_3_memoria_elemento_diviso.v cima
p_c56_2_d6_stesso_nome_line.v q rst_n
LISTA

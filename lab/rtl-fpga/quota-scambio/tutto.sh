#!/bin/bash
# Rifà la misura da capo (circa 2 ore, 0 €, serve 15 GB di memoria). Uso: tutto.sh ROCKET.fnx DIVISIONE_8_FPGA.pkl CARTELLA_LAVORO
#   ROCKET.fnx: Rocket a 64 core; DIVISIONE: quella di oggi fra le 8 FPGA (come rifarli: LEGGIMI.md)
#   ORDINI: quali compilazioni (se no "0 1 2"); PYVENV: il python con kahypar; VERILATOR e il resto da `ambiente.sh` degli strumenti.
set -eo pipefail
QUI=$(dirname "$(readlink -f "$0")"); FNX=$1; DIV8=$2; D=$3; PYVENV=${PYVENV:-/home/claude/strumenti/venv/bin/python}
mkdir -p "$D" "$QUI/risultati"
g++ -O2 -shared -fPIC -o "$D/lista.so" "$QUI/lista.cpp"
export QUOTA_LISTA="$D/lista.so"
for k in ${ORDINI:-0 1 2}; do
    [ -s "$D/a$k/fpga7.pkl" ] || "$PYVENV" -I "$QUI/prepara.py" "$FNX" a$k --divisione-oggi "$DIV8" --uscita "$D/a$k"   # come A2, circa 13 minuti
    for p in 0 1 2 3 4 5 6 7; do
        [ -s "$D/a$k/div-$p.pkl" ] || "$PYVENV" -I "$QUI/ridividi.py" "$D/a$k" $p 0.03 1 "$D/a$k/div-$p.pkl"     # circa 1 minuto
    done | tee -a "$QUI/risultati/ridividi-a$k.txt"
    python3 "$QUI/insieme.py" "$D/a$k" "$D/a$k/nuovo" --div "$D/a$k/div-%.pkl" --X 2666 1700 0 | tee "$QUI/risultati/periodo-a$k.txt"
    python3 "$QUI/insieme.py" "$D/a$k" "$D/a$k/oggi" --div "$D/a$k/div-%.pkl" --oggi --fasi --lotti 1 --giri 1 --X 2666 1700 | tee "$QUI/risultati/core-di-oggi-a$k.txt"
    python3 "$QUI/insieme.py" "$D/a$k" "$D/a$k/prima" --X 2666 --giri 20 | tee "$QUI/risultati/divisione-di-oggi-a$k.txt"
    python3 "$QUI/insieme.py" "$D/a$k" "$D/a$k/sfasate" --div "$D/a$k/div-%.pkl" --fasi --X 2666 1700 | tee "$QUI/risultati/sfasate-a$k.txt"
    python3 "$QUI/limite.py" "$D/a$k" "$D/a$k/div-%.pkl" 1700 2666 | tee "$QUI/risultati/limite-a$k.txt"
    [ $k != 0 ] || python3 "$QUI/insieme.py" "$D/a0" "$D/a0/sens" --div "$D/a0/div-%.pkl" --X 1250 2200 3150 4000 | tee "$QUI/risultati/sensibilita-a0.txt"
    [ $k != 0 ] || python3 "$QUI/limite.py" "$D/a0" "$D/a0/div-%.pkl" 1250 2200 3150 4000 | tee -a "$QUI/risultati/sensibilita-a0.txt"
    for c in "2666 2032" "1700 982"; do
        set -- $c
        python3 "$QUI/rtl_quota.py" "$D/a$k/nuovo-X$1.pkl" $2 > "$QUI/risultati/rtl-a$k-X$1.txt" &
        python3 "$QUI/controlla.py" "$D/a$k" "$D/a$k/nuovo-X$1.pkl" | tee "$QUI/risultati/controllo-a$k-X$1.txt"
        wait $!
        cat "$QUI/risultati/rtl-a$k-X$1.txt"
    done
done
awk -f "$QUI/conto.awk" "$QUI"/risultati/periodo-a?.txt "$QUI"/risultati/rtl-a?-X*.txt | tee "$QUI/risultati/conto.txt"
python3 "$QUI/prove.py" "$D/a0" 2 | tee "$QUI/risultati/prove.txt"

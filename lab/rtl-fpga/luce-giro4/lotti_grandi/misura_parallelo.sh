#!/bin/bash
# Luce giro 4: tutti i core della macchina occupati insieme (prova della contesa della memoria): N copie di Verilator
# (un core ciascuna), poi N copie dei lotti B=8 con 16 corsie. Somma dei cicli al secondo (Verilator) e dei
# cicli*corsie al secondo (lotti). Uso: bash misura_parallelo.sh N VERILATOR CARTELLA_LOTTI CICLI_VL CICLI_LOTTI USCITA
set -euo pipefail
[ $# -eq 6 ] || { echo "uso: bash misura_parallelo.sh N VERILATOR CARTELLA_LOTTI CICLI_VL CICLI_LOTTI USCITA" >&2; exit 1; }
n=$1; vl=$2; L=$3; cv=$4; cl=$5; out=$6; t=$(mktemp -d)
echo "# $n copie insieme (taskset un core ciascuna). MISURATO $(date +%d/%m/%Y). $(nproc) core, $(lscpu | awk -F: '/Model name/{gsub(/^ +/,"",$2); print $2}')" > "$out"
for r in 1 2 3; do
  for c in $(seq 0 $((n - 1))); do taskset -c $c "$vl" "$cv" > $t/v$c & done; wait
  for c in $(seq 0 $((n - 1))); do taskset -c $c "$L/lotti_b8" "$cl" 16 "$L/modello.mappa" > $t/l$c & done; wait
  sv=$(cat $t/v* | awk '/cicli al secondo/{s += $NF} END {print s}')
  sl=$(cat $t/l* | awk '/cicli\*corsie/{s += $NF} END {print s}')
  echo "corsa $r verilator_totale $sv lotti_b8_totale $sl rapporto $(python3 -c "import sys; print('%.3f' % (float(sys.argv[1]) / float(sys.argv[2])))" "$sl" "$sv")" >> "$out"
done
rm -rf $t; cat "$out"

#!/bin/bash
# Luce giro 5: secondo modo di misura, indipendente dal cronometro dentro i banchi: tempo reale di tutto il processo
# (con avvio e caricamento) preso da fuori con `date +%s.%N`, stesso core 2, stessi cicli. Velocità = cicli / tempo
# (Verilator: CICLI + 8; lotti: (CICLI + 11) × 16 corsie). 3 corse alternate.
# Uso: bash misura_esterna.sh NOME VERILATOR CARTELLA_LOTTI CICLI USCITA
set -euo pipefail
nome=$1; vl=$2; L=$3; c=$4; out=$5
echo "# $nome: tempo da fuori del processo intero, taskset -c 2, $c cicli. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in 1 2 3; do
  t0=$(date +%s.%N); taskset -c 2 "$vl" "$c" > /dev/null; t1=$(date +%s.%N)
  taskset -c 2 "$L/lotti_b8" "$c" 16 "$L/modello.mappa" > /dev/null; t2=$(date +%s.%N)
  python3 -c "import sys; c, a, b, d = int(sys.argv[1]), *map(float, sys.argv[2:]); v = (c + 8) / (b - a); l = (c + 11) * 16 / (d - b); print(f'corsa $r verilator {v:.0f} lotti_b8 {l:.0f} rapporto_b8 {l / v:.3f}')" "$c" "$t0" "$t1" "$t2" >> "$out"
done
cat "$out"

#!/bin/bash
# Luce giro 5, 16 tile: lotti con blocchi da 8 corsie (B=8, AVX-512, stato per blocco NT x 64 B = 130 MB) e da 4 corsie
# (B=4, AVX2, 65 MB), tutti e due con 16 corsie, alternati con Verilator, 5 corse sul core 2. Motivo: banda di un core
# che crolla tra 96 e 112 MB (risultati/banda-memoria.txt). Uso: bash misura_b.sh NOME VERILATOR CARTELLA_LOTTI CICLI USCITA
# (Motivo superato dopo la revisione: conta lo stato toccato a ogni ciclo, non NT intero; vedi RISULTATO-16tile.md §4.)
set -euo pipefail
nome=$1; vl=$2; L=$3; c=$4; out=$5
echo "# $nome: 5 corse alternate, taskset -c 2; $c cicli per tutti; lotti con 16 corsie, B=8 e B=4. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in 1 2 3 4 5; do
  v=$(taskset -c 2 "$vl" "$c" | awk '/cicli al secondo/{print $NF}')
  l8=$(taskset -c 2 "$L/lotti_b8" "$c" 16 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  l4=$(taskset -c 2 "$L/lotti_b4" "$c" 16 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  python3 -c "import sys; v, a, b = map(float, sys.argv[1:]); print(f'corsa $r verilator {v:.0f} lotti_b8 {a:.0f} rapporto_b8 {a / v:.3f} lotti_b4 {b:.0f} rapporto_b4 {b / v:.3f}')" "$v" "$l8" "$l4" >> "$out"
done
cat "$out"

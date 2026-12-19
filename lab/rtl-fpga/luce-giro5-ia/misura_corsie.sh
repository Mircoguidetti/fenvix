#!/bin/bash
# Luce giro 5, 16 tile: come luce-giro4/lotti_grandi/misura.sh, ma i lotti B = 8 con 8 corsie (un blocco solo) e con 16
# (due blocchi), alternati con Verilator, 5 corse sul core 2. Motivo: a 16 tile lo stato dei lotti con 16 corsie è
# NT × 8 byte × 16 = circa 260 MB (NT = 2.032.069 parole), grande come la L3 della macchina; con 8 corsie la metà.
# (Motivo superato dopo la revisione: lo stato toccato a ogni ciclo è il 20,8% di NT, più R; vedi analisi/ e RISULTATO-16tile.md §4.)
# Uso: bash misura_corsie.sh NOME VERILATOR CARTELLA_LOTTI CICLI USCITA
set -euo pipefail
nome=$1; vl=$2; L=$3; c=$4; out=$5
echo "# $nome: 5 corse alternate, taskset -c 2; $c cicli per tutti; lotti B=8 con 8 e con 16 corsie. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in 1 2 3 4 5; do
  v=$(taskset -c 2 "$vl" "$c" | awk '/cicli al secondo/{print $NF}')
  l8=$(taskset -c 2 "$L/lotti_b8" "$c" 8 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  l16=$(taskset -c 2 "$L/lotti_b8" "$c" 16 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  python3 -c "import sys; v, a, b = map(float, sys.argv[1:]); print(f'corsa $r verilator {v:.0f} lotti_8corsie {a:.0f} rapporto_8 {a / v:.3f} lotti_16corsie {b:.0f} rapporto_16 {b / v:.3f}')" "$v" "$l8" "$l16" >> "$out"
done
cat "$out"

#!/bin/bash
# Luce giro 5, piano A: Verilator, lotti vecchi e lotti con il codice dei tile condiviso (tile/genera_tile.py), stessi
# cicli per tutti, 16 corsie, corse alternate sullo stesso core.
# Uso: bash misura_tile.sh NOME VERILATOR LOTTI_VECCHI LOTTI_TILE CICLI CORSE CORE USCITA
set -euo pipefail
nome=$1; vl=$2; L=$3; N=$4; c=$5; corse=$6; core=$7; out=$8
echo "# $nome: $corse corse alternate, taskset -c $core; $c cicli per tutti; lotti B=8 con 16 corsie. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in $(seq "$corse"); do
  v=$(taskset -c "$core" "$vl" "$c" | awk '/cicli al secondo/{print $NF}')
  a=$(taskset -c "$core" "$L/lotti_b8" "$c" 16 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  b=$(taskset -c "$core" "$N/lotti_b8" "$c" 16 "$N/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  python3 -c "import sys; v, a, b = map(float, sys.argv[1:]); print(f'corsa $r verilator {v:.0f} lotti_vecchi {a:.0f} rapporto_vecchi {a / v:.3f} lotti_tile {b:.0f} rapporto_tile {b / v:.3f}')" "$v" "$a" "$b" >> "$out"
done
cat "$out"

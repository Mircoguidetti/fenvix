#!/bin/bash
# Parole strette: quanto conta AVX-512. Verilator e quattro lotti, 16 corsie, corse alternate sullo stesso core:
#   strette B=8 con AVX-512 (lotti_b8 di fai.sh), strette B=8 con le conversioni generiche (lotti_gen8),
#   strette B=4 senza AVX-512 (lotti_avx2, -mno-avx512f), tile di oggi B=4 senza AVX-512 (tile/lotti_avx2).
# Varianti fatte con compila_variante.sh. Uso: bash misura_varianti.sh CARTELLA_CHIP CICLI CORSE CORE USCITA
set -euo pipefail
C=$1; c=$2; corse=$3; core=$4; out=$5
echo "# $(basename "$C"): varianti di compilazione, $corse corse alternate, taskset -c $core, $c cicli, 16 corsie. MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC." > "$out"
lo() { taskset -c "$core" "$C/$1" "$c" 16 "$C/$(dirname "$1")/modello.mappa" | awk '/cicli\*corsie/{print $NF}'; }
for r in $(seq "$corse"); do
  v=$(taskset -c "$core" "$C/vl3/vl" "$c" | awk '/cicli al secondo/{print $NF}')
  a=$(lo strette/lotti_b8); b=$(lo strette/lotti_gen8); d=$(lo strette/lotti_avx2); e=$(lo tile/lotti_avx2)
  python3 -c "
import sys
v, a, b, d, e = map(float, sys.argv[1:])
print(f'corsa $r verilator {v:.0f} | strette B8 AVX-512 {a:.0f} ({a / v:.3f}) | strette B8 generico {b:.0f} ({b / v:.3f}) | '
      f'strette B4 senza AVX-512 {d:.0f} ({d / v:.3f}) | tile B4 senza AVX-512 {e:.0f} ({e / v:.3f})')" "$v" "$a" "$b" "$d" "$e" >> "$out"
done
cat "$out"

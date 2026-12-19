#!/bin/bash
# Luce giro 5: stesso chip, solo il numero di corsie dei lotti cambia (più stato toccato a ogni ciclo, codice uguale).
# Corse alternate sul core dato: Verilator, lotti B=8 con NC1 corsie, lotti B=8 con NC2 corsie, stessi cicli per tutti.
# Uso: bash misura_corsie_n.sh NOME VERILATOR CARTELLA_LOTTI CICLI NC1 NC2 CORSE CORE USCITA
set -euo pipefail
nome=$1; vl=$2; L=$3; c=$4; n1=$5; n2=$6; corse=$7; core=$8; out=$9
echo "# $nome: $corse corse alternate, taskset -c $core; $c cicli per tutti; lotti B=8 con $n1 e con $n2 corsie. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in $(seq "$corse"); do
  v=$(taskset -c "$core" "$vl" "$c" | awk '/cicli al secondo/{print $NF}')
  a=$(taskset -c "$core" "$L/lotti_b8" "$c" "$n1" "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  b=$(taskset -c "$core" "$L/lotti_b8" "$c" "$n2" "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
  python3 -c "import sys; v, a, b = map(float, sys.argv[1:]); print(f'corsa $r verilator {v:.0f} lotti_${n1}corsie {a:.0f} rapporto_$n1 {a / v:.3f} lotti_${n2}corsie {b:.0f} rapporto_$n2 {b / v:.3f}')" "$v" "$a" "$b" >> "$out"
done
cat "$out"

#!/bin/bash
# Luce giro 4, idea 1 sui chip grandi: 5 corse alternate, processo fissato sul core 2, Verilator (1 test) contro i
# lotti (B = 4, 8, 16 se costruiti; 16 corsie). I cicli di Verilator e dei lotti si danno a parte (CICLI_VL, CICLI_LOTTI):
# si confrontano i cicli al secondo, non i tempi.
# Uso: bash misura.sh NOME VERILATOR CARTELLA_LOTTI CICLI_VL CICLI_LOTTI USCITA
set -euo pipefail
[ $# -eq 6 ] || { echo "uso: bash misura.sh NOME VERILATOR CARTELLA_LOTTI CICLI_VL CICLI_LOTTI USCITA" >&2; exit 1; }
nome=$1; vl=$2; L=$3; cv=$4; cl=$5; out=$6
echo "# $nome: 5 corse alternate, taskset -c 2; Verilator $cv cicli (+8 di reset), lotti $cl cicli (+11) con 16 corsie. MISURATO $(date +%d/%m/%Y)." > "$out"
for r in 1 2 3 4 5; do
  v=$(taskset -c 2 "$vl" "$cv" | awk '/cicli al secondo/{print $NF}')
  [ -n "$v" ] || { echo "misura di Verilator mancante (corsa $r)" >&2; exit 1; }
  riga="corsa $r verilator $v"
  for B in 4 8 16; do
    [ -x "$L/lotti_b$B" ] || continue
    l=$(taskset -c 2 "$L/lotti_b$B" "$cl" 16 "$L/modello.mappa" | awk '/cicli\*corsie/{print $NF}')
    [ -n "$l" ] || { echo "misura dei lotti B=$B mancante (corsa $r)" >&2; exit 1; }
    riga="$riga lotti_b$B $l rapporto_b$B $(python3 -c "import sys; print('%.3f' % (float(sys.argv[1]) / float(sys.argv[2])))" "$l" "$v")"
  done
  echo "$riga" >> "$out"
done
cat "$out"

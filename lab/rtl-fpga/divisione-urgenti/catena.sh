#!/bin/bash
# Una divisione del chip, dalla compilazione corta ai 3 semi di ridividi.py. Uso: catena.sh ROCKET.fnx ORDINE DIVISIONE.pkl CARTELLA [PROCESSI]
set -eo pipefail
QUI=$(dirname "$(readlink -f "$0")"); FNX=$1; ORD=$2; DIV=$3; D=$4; N=${5:-3}; Q=$QUI/../quota-scambio; PYVENV=${PYVENV:-/home/claude/strumenti/venv/bin/python}
mkdir -p "$D"
grep -qs "^istruzioni per FPGA" "$D/prepara.txt" || "$PYVENV" -I "$QUI/prepara_corta.py" "$FNX" "$ORD" "$DIV" "$D" --processi "$N" > "$D/prepara.txt"
for s in 1 2 3; do for p in 0 1 2 3 4 5 6 7; do [ -s "$D/s$s-$p.pkl" ] || echo "$s $p"; done; done |
    xargs -r -P "$N" -L1 bash -c "\"$PYVENV\" -I \"$Q/ridividi.py\" \"$D\" \$1 0.03 \$0 \"$D/s\$0-\$1.pkl\" > \"$D/s\$0-\$1.txt\""
python3 "$QUI/metti_div.py" "$D" 1 2 3 | tee "$D/semi.txt"

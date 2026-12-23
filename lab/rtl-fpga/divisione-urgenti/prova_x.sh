#!/bin/bash
# Rifà un calendario col trasporto lento e un altro X (lo scambio vero, sull'RTL, può essere più lungo di quello stimato): periodo, controllo, prova RTL.
# Uso: prova_x.sh CARTELLA SEME X TRASPORTO_RTL CARTELLA_USCITE     (QUOTA_LISTA e PYTHONPATH come in tutto.sh)
#   RISULTATI §4: per X in 2740 2770 2800: prova_x.sh LAVORO/rc-a0 s2 X 2047 LAVORO/x-a0
set -eo pipefail
QUOTA=$(dirname "$(readlink -f "$0")")/../quota-scambio; D=$(readlink -f "$1"); q=$2; X=$3; U=$(readlink -m "$5")
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
mkdir -p "$U"
python3 "$QUOTA/insieme.py" "$D" "$U/$q" --div "$D/$q-%.pkl" --X "$X" > "$U/periodo-$q-X$X.txt"
for p in "$D"/fpga?.pkl; do ln -sf "$p" "$U/"; done
python3 "$QUOTA/controlla.py" "$U" "$U/$q-X$X.pkl" > "$U/$q-X$X-controllo.txt"
python3 "$QUOTA/rtl_quota.py" "$U/$q-X$X.pkl" "$4" > "$U/$q-X$X-rtl.txt" || grep -q "^RTL:" "$U/$q-X$X-rtl.txt"

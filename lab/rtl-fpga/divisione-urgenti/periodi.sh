#!/bin/bash
# Periodi di una divisione del chip, coi due trasporti: semi migliori per FPGA (metti_div.py) e i tre semi da soli.
# Uso: periodi.sh CARTELLA X_LENTO X_VELOCE [quali: "meglio s1 s2 s3"]     → CARTELLA/periodo-<quale>.txt e i calendari CARTELLA/<quale>-X<X>.pkl
set -eo pipefail
QUI=$(dirname "$(readlink -f "$0")"); D=$1
for q in ${4:-meglio s1 s2 s3}; do
    grep -qs "^X $3:" "$D/periodo-$q.txt" || python3 "$QUI/../quota-scambio/insieme.py" "$D" "$D/$q" --div "$D/$q-%.pkl" --X "$2" "$3" > "$D/periodo-$q.txt"
    grep "^X" "$D/periodo-$q.txt" | cut -d';' -f1 | sed "s#^#$(basename "$D") $q #"
done

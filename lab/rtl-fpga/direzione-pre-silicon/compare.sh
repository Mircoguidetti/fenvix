#!/bin/sh
# Runs both implementations and fails if a single line differs.
set -e
cd "$(dirname "$0")"
python3 -I calc.py > calc.txt
awk -f calc.awk inputs.txt ../obiettivo-uvm/vcs_public.csv ../mercato/dati/gruppi-per-azienda.csv > calc_awk.txt
cmp calc.txt calc_awk.txt && echo "same: $(wc -l < calc.txt) lines"
python3 -I points.py > points.txt
awk -f points.awk points_inputs.txt > points_awk.txt
cmp points.txt points_awk.txt && echo "same: $(wc -l < points.txt) lines"

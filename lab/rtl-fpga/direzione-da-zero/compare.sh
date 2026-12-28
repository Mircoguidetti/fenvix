#!/bin/sh
# Runs both versions and stops if one line differs.
set -e
cd "$(dirname "$0")"
data=../mercato/dati
census=../../../docs/rtl-fpga/aziende-ai-revisione/dati/censimento.csv
python3 calc.py > calc.txt
awk -F';' -f calc.awk inputs.txt chips.txt gone.txt $census $data/aziende-tutte.csv $data/gruppi-per-azienda.csv > calc_awk.txt
diff calc.txt calc_awk.txt
echo "same: $(wc -l < calc.txt) lines"

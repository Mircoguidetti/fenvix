#!/bin/bash
# Tutte le misure: 3 serie (a, b, c) da 5 corse per chip, core 2, cicli come ieri (3.000 a 4 e 8 tile, 2.000 a 16).
# Nient'altro deve girare sulla macchina. Poi calcola.py -> risultati/tabelle.txt. Uso: bash misura_tutte.sh
set -euo pipefail
cd "$(dirname "$0")"
for s in a b c; do
  for x in "4g16 3000" "8g16 3000" "16g16 2000"; do
    set -- $x
    bash misura_avx2.sh /tmp/av/$1 $2 5 2 risultati/misura-$1-$s.txt > /dev/null
  done
done
python3 -I calcola.py risultati/misura-*g16-[abc].txt > risultati/tabelle.txt

#!/bin/bash
# A2, passo 4: le 22 compilazioni (docs/rtl-fpga/fase3a/a2/PIANO-A2.md, sez. 4), una alla volta (memoria), prima
# k 96 poi k 80. Salta quelle già fatte (file d'uscita presente). Uso: bash a2/corse.sh FNX CARTELLA_DIVISIONI
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); PY=${PY:-/home/claude/strumenti/venv/bin/python}
FNX=$1; DIV=$2; OUT=$QUI/../risultati/a2-misura; mkdir -p "$OUT" "$DIV"
for k in 96 80; do
  for c in "oggi a a0" "A2 a a0" "oggi a a1" "A2 a a1" "oggi a a2" "A2 a a2" "oggi b s2" "A2 b s1" "oggi b s3" "A2 b s2" "A2 b s3"; do
    set -- $c; f="$OUT/$1-k$k-$2-$3.txt"
    [ -s "$f" ] && { echo "già fatta: $f"; continue; }
    echo "== $(date +%H:%M) $1 k$k $2 $3"
    $PY -I "$QUI/misura.py" "$FNX" $1 $k $2 $3 --divisione-oggi "$DIV/div-oggi.pkl" --uscita "$f.tmp" > "$f.log" 2>&1 \
      && mv "$f.tmp" "$f" || { echo "FALLITA: $1 k$k $2 $3 (vedi $f.log): ci si ferma (piano, sez. 4)"; tail -5 "$f.log"; exit 1; }
  done
done

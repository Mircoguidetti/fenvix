#!/bin/bash
# A2, controllo in più (revisore esterno 15b, MEDIO 1): A2 compilato sulle divisioni s2 e s3 di oggi, più oggi su
# s2 per provare la divisione ricostruita. Sono i comandi lanciati il 22/12 (dalle 06:49 UTC). Un'uscita .txt c'è
# solo se misura.py è finito con 0 (mv dopo &&); ogni riga di corse.log ora scrive anche il codice d'uscita.
# Uso, dalla cartella fase3a: bash a2/corse_extra.sh /tmp/a2/c64/rocket.fnx /tmp/a2/div
set -uo pipefail
FNX=$1; DIV=$2; O=risultati/a2-misura-extra; X=$DIV/../divx; PY=${PY:-/home/claude/strumenti/venv/bin/python}
mkdir -p $O $X
for s in s2 s3; do
  [ -s $X/div-oggi-$s-come-a.pkl ] || python3 -I a2/divisione_da_b.py $DIV/div-oggi.pkl $DIV/div-oggi-$s.pkl $X/div-oggi-$s-come-a.pkl || exit 1
done
for c in "oggi 96 s2" "A2 96 s2" "A2 96 s3" "A2 80 s2" "A2 80 s3"; do
  set -- $c; f=$O/$1-k$2-su-oggi-$3.txt; [ -s $f ] && continue
  echo "== $(date -u +%H:%M) $c" >> $O/corse.log
  $PY -I a2/misura.py $FNX $1 $2 a a0 --divisione-oggi $X/div-oggi-$3-come-a.pkl --uscita $f.tmp > $f.log 2>&1; r=$?
  echo "   uscita $r" >> $O/corse.log
  [ $r = 0 ] && mv $f.tmp $f || { echo "FALLITA $c" >> $O/corse.log; exit 1; }
done
for f in $O/*-su-oggi-*.txt; do python3 conto/otto.py risultati/corsa-21-12.txt risultati/taratura.txt --matrice $f > ${f%.txt}.otto; done
python3 -I a2/confronto_extra.py > $O/confronto.txt

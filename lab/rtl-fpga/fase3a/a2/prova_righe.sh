#!/bin/bash
# Prova di a2/righe.py: 22 uscite finte di misura.py -> 22 righe che verdetto.py accetta; una che manca o con
# l'intestazione sbagliata -> uscita 2; il t_x della riga è quello di otto.py --matrice (caso a mano di prova_otto.sh:
# con la corsa vera i numeri cambiano, quindi qui si confronta con otto.py stesso, e il conto a mano sta in prova_otto.sh)
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; ok=1; mkdir $T/m
for k in 80 96; do
  for c in "oggi a a0" "oggi a a1" "oggi a a2" "oggi b s2" "oggi b s3" "A2 a a0" "A2 a a1" "A2 a a2" "A2 b s1" "A2 b s2" "A2 b s3"; do
    set -- $c; v=$((4000 + RANDOM % 100))
    { echo "circuito $1"; echo "k $k"; echo "divisione $2"; echo "id $3"; echo "vcpl $v"; echo "vcpl_senza_sposta $((v + 50))"
      echo "coppie_da_0 0 64 64 0 0 0 0 0"; echo "coppie_da_1 33 0 0 0 0 0 0 0"; echo "coppie_da_2 0 0 0 0 0 0 0 0"
      echo "coppie_da_3 0 1 0 0 0 0 0 0"; for o in 4 5 6 7; do echo "coppie_da_$o 0 0 0 0 0 0 0 0"; done; } > $T/m/$1-k$k-$2-$3.txt
  done
done
python3 -I $QUI/righe.py $T/m > $T/in.txt || { echo "ERRATO: righe.py si ferma sulle 22 finte"; ok=0; }
[ $(grep -vc '^#' $T/in.txt) = 22 ] || { echo "ERRATO: righe diverse da 22"; ok=0; }
python3 -I $QUI/verdetto.py $T/in.txt > $T/v.txt; [ $? = 0 ] && grep -q VERDETTO $T/v.txt || { echo "ERRATO: verdetto.py non accetta le righe"; ok=0; }
tx=$(python3 $QUI/../conto/otto.py $QUI/../risultati/corsa-21-12.txt $QUI/../risultati/taratura.txt --matrice $T/m/A2-k96-b-s3.txt | sed -n 's/^TX_NS //p')
v=$(sed -n 's/^vcpl //p' $T/m/A2-k96-b-s3.txt)
grep -qxF "A2 96 b s3 $v $tx" $T/in.txt || { echo "ERRATO: la riga di A2 96 b s3 non è VCPL + TX_NS di otto.py"; ok=0; }
mv $T/m/oggi-k80-b-s3.txt $T/x.txt
python3 -I $QUI/righe.py $T/m > /dev/null 2>&1; [ $? = 2 ] || { echo "ERRATO: una compilazione che manca non ferma"; ok=0; }
sed 's/^k 80/k 96/' $T/x.txt > $T/m/oggi-k80-b-s3.txt
python3 -I $QUI/righe.py $T/m > /dev/null 2>&1; [ $? = 2 ] || { echo "ERRATO: intestazione sbagliata non ferma"; ok=0; }
{ cat $T/x.txt; echo "ATTENZIONE conto mio diverso"; } > $T/m/oggi-k80-b-s3.txt
python3 -I $QUI/righe.py $T/m > /dev/null 2>&1; [ $? = 2 ] || { echo "ERRATO: ATTENZIONE non ferma"; ok=0; }
[ $ok = 1 ] && echo "PROVA RIGHE: OK" || { echo "PROVA RIGHE: FALLITA"; exit 1; }

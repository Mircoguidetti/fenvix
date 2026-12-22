#!/bin/bash
# Prova di a2/controllo_verdetto.awk: sull'ingresso vero ridà risultati/a2-verdetto-controllo.txt; su ingressi
# sbagliati (id sconosciuto, riga mancante, t_x in µs, riga doppia, VCPL negativo) si ferma con 2.
QUI=$(cd "$(dirname "$0")" && pwd); I=$QUI/../risultati/a2-ingresso-verdetto.txt; T=$(mktemp -d); ok=1
awk -f $QUI/controllo_verdetto.awk $I | diff -q - $QUI/../risultati/a2-verdetto-controllo.txt > /dev/null || { echo "ERRATO: uscita diversa da quella salvata"; ok=0; }
sed 's/^A2 96 b s3/A2 96 b s4/' $I > $T/sconosciuto; head -22 $I > $T/manca
awk '!/^#/{$6=$6/1000;$7=$7/1000}1' $I > $T/micro; { cat $I; tail -1 $I; } > $T/doppia
sed 's/^oggi 80 a a0 6084/oggi 80 a a0 -5/' $I > $T/negativo
for f in sconosciuto manca micro doppia negativo; do
  cmp -s $I $T/$f && { echo "ERRATO: il caso $f non cambia l'ingresso"; ok=0; }
  awk -f $QUI/controllo_verdetto.awk $T/$f > /dev/null; [ $? = 2 ] || { echo "ERRATO: $f non si ferma con 2"; ok=0; }
done
rm -rf $T
[ $ok = 1 ] && echo "PROVA CONTROLLO: OK" || { echo "PROVA CONTROLLO: FALLITA"; exit 1; }

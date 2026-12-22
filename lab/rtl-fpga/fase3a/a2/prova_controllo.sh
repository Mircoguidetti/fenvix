#!/bin/bash
# Prova di a2/controllo_verdetto.awk: sull'ingresso vero ridà risultati/a2-verdetto-controllo.txt; su ingressi
# sbagliati (id sconosciuto, riga mancante, t_x in µs, riga doppia, VCPL negativo) si ferma con 2.
QUI=$(cd "$(dirname "$0")" && pwd); I=$QUI/../risultati/a2-ingresso-verdetto.txt; T=$(mktemp -d); ok=1
awk -f $QUI/controllo_verdetto.awk $I | diff -q - $QUI/../risultati/a2-verdetto-controllo.txt > /dev/null || { echo "ERRATO: uscita diversa da quella salvata"; ok=0; }
sed 's/^A2 96 b s3/A2 96 b s4/' $I > $T/sconosciuto; head -22 $I > $T/manca
awk '!/^#/{$6=$6/1000;$7=$7/1000}1' $I > $T/micro; { cat $I; tail -1 $I; } > $T/doppia
sed 's/^oggi 80 a a0 6084/oggi 80 a a0 -5/' $I > $T/negativo
# riga doppia al posto di un'altra (22 righe in tutto), leggero > pesante, inf, nan, testo attaccato, riga vuota
grep -v '^A2 96 b s3' $I > $T/dop22; grep '^A2 96 b s2' $I >> $T/dop22
awk '$1 == "A2" && $2 == 80 && $4 == "a0" {t = $6; $6 = $7; $7 = t} 1' $I > $T/rovescio
sed 's/^\(oggi 80 a a0 6084\) [^ ]*/\1 inf/' $I > $T/inf; sed 's/^\(oggi 80 a a0 6084 [^ ]*\) [^ ]*/\1 nan/' $I > $T/nan
sed 's/^\(oggi 80 a a0 6084 [^ ]*\)/\1xyz/' $I > $T/testo; { cat $I; echo; } > $T/vuota
for f in sconosciuto manca micro doppia negativo dop22 rovescio inf nan testo vuota; do
  cmp -s $I $T/$f && { echo "ERRATO: il caso $f non cambia l'ingresso"; ok=0; }
  awk -f $QUI/controllo_verdetto.awk $T/$f > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: $f non si ferma con 2"; ok=0; }
  grep -q '^CONTROLLO' $T/o.txt && { echo "ERRATO: $f stampa un verdetto dopo il FERMO"; ok=0; }
done
# la regola su casi fatti apposta (dall'ingresso vero):
# (1) A2 uguale a oggi riga per riga (A2 (a) aX = oggi (a) aX; A2 (b) s1 = oggi a0, s2 = oggi s2, s3 = oggi s3) -> piano B
awk '!/^#/ && $1 == "oggi" {print; v = $5 " " $6 " " $7; if ($3 == "a") print "A2", $2, "a", $4, v
     if ($3 == "a" && $4 == "a0") print "A2", $2, "b", "s1", v; if ($3 == "b") print "A2", $2, "b", $4, v}' $I > $T/uguale
[ "$(grep -vc '^#' $T/uguale)" = 22 ] || { echo "ERRATO: il caso uguale non ha 22 righe"; ok=0; }
awk -f $QUI/controllo_verdetto.awk $T/uguale | grep -qx 'CONTROLLO: piano B' || { echo "ERRATO: A2 uguale a oggi non dà piano B"; ok=0; }
# (2) A2 meglio nel pesante ma peggio nel leggero -> piano B. Oggi: t_x 1000 e 20000 ns (pesante 0,66-0,78, leggero
# almeno 1,34); A2: t_x 15000 e 15000 ns (0,84-1,18 nei due casi): meglio nel pesante, peggio nel leggero, a ogni k
awk '!/^#/ && $1 == "oggi" {$6 = 1000; $7 = 20000} !/^#/ && $1 == "A2" {$6 = 15000; $7 = 15000} 1' $I > $T/leggero
awk -f $QUI/controllo_verdetto.awk $T/leggero | grep -c 'pesante .* meglio; leggero .* peggio' | grep -qx 4 || { echo "ERRATO: il caso leggero non è meglio/peggio nelle 4 righe"; ok=0; }
awk -f $QUI/controllo_verdetto.awk $T/leggero | grep -qx 'CONTROLLO: piano B' || { echo "ERRATO: leggero peggio non dà piano B"; ok=0; }
python3 -I $QUI/verdetto.py $T/leggero | grep -q 'VERDETTO: piano B' || { echo "ERRATO: verdetto.py non dà piano B sul caso leggero"; ok=0; }
python3 -I $QUI/verdetto.py $T/uguale | grep -q 'VERDETTO: piano B' || { echo "ERRATO: verdetto.py non dà piano B sul caso uguale"; ok=0; }
rm -rf $T
[ $ok = 1 ] && echo "PROVA CONTROLLO: OK" || { echo "PROVA CONTROLLO: FALLITA"; exit 1; }

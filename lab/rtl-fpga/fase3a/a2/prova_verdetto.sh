#!/bin/bash
# Prova di a2/verdetto.py: casi con l'esito fatto a mano, i controesempi dei revisori dei giri 4-5 del piano
# (docs/rtl-fpga/fase3a/a2/gstack/05*.md) e gli ingressi sbagliati. Uso: bash a2/prova_verdetto.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); V="python3 -I $QUI/verdetto.py"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; ok=1
# scrive un ingresso: per ogni k le stesse righe (oggi a0 a1 a2, oggi s2 s3, A2 a0 a1 a2, A2 s1 s2 s3)
# argomenti: file, poi 11 terne "VCPL TXL TXP" in quell'ordine (t_x in ns)
scrivi() {
  local f=$1; shift; : > $f
  for k in 80 96; do
    local n=0
    for id in "oggi a a0" "oggi a a1" "oggi a a2" "oggi b s2" "oggi b s3" "A2 a a0" "A2 a a1" "A2 a a2" "A2 b s1" "A2 b s2" "A2 b s3"; do
      set -- $id; local c=$1 d=$2 i=$3; local x=${TERNE[$n]}; n=$((n + 1))
      echo "$c $k $d $i $x" >> $f
    done
  done
}
atteso() { # file, testo atteso nell'uscita
  local o; o=$($V $1); grep -qF -- "$2" <<<"$o" || { echo "ERRATO ($1): manca '$2'"; echo "$o" | sed 's/^/    /'; ok=0; }
}
# 1) A2 chiaramente meglio: stesso VCPL, t_x più bassi -> pesante e leggero "meglio", tiene
TERNE=("5135 8000 14000" "5150 8000 14000" "5170 8000 14000" "5140 8000 14000" "5160 8000 14000"
       "5135 6000 10000" "5150 6000 10000" "5170 6000 10000" "5300 6000 10000" "5320 6000 10000" "5340 6000 10000")
scrivi $T/meglio.txt; atteso $T/meglio.txt "VERDETTO: A2 tiene"; atteso $T/meglio.txt "passa, con la divisione (a)"
# 2) A2 chiaramente peggio: stessi t_x, VCPL +15 % -> piano B
TERNE=("5135 8000 14000" "5150 8000 14000" "5170 8000 14000" "5140 8000 14000" "5160 8000 14000"
       "5905 8000 14000" "5920 8000 14000" "5940 8000 14000" "5910 8000 14000" "5930 8000 14000" "5950 8000 14000")
scrivi $T/peggio.txt; atteso $T/peggio.txt "VERDETTO: piano B"; atteso $T/peggio.txt "non passa"
# 3) controesempio del giro 5 (05b, R1), letto in un solo modo: oggi (b) = a0, s2, s3. A mano (250 MHz, ciclo
#    35,958 µs): oggi (a) pesante 0,980-1,021, (b) 1,021-1,093 -> si sceglie (b); A2 (a) pesante 1,095 > 1,093
#    "meglio" ma leggero 1,270-1,293 sotto 1,300 "peggio"; A2 (b) pesante 1,019-1,036 "uguale" -> non passa, piano B
TERNE=("5376 8000 14000" "5600 8000 14000" "5500 8000 14000" "5250 7500 13000" "5300 7800 13500"
       "5600 7000 11000" "5650 7000 11000" "5700 7000 11000" "5900 7200 11500" "6000 7200 11500" "5950 7200 11500")
scrivi $T/c05b.txt; atteso $T/c05b.txt "k 96: divisione di oggi (b)"; atteso $T/c05b.txt "VERDETTO: piano B"
# 4) controesempio del giro 5 (05, MEDIO 1): t_x dalla matrice vera (oggi 5.727,7 / 10.822,5 ns, A2 3.559,7 /
#    7.509,7). A mano: oggi sceglie (a) (pesante 1,2202-1,2321); A2 (a) pesante 1,2792 > 1,2321 "meglio", leggero
#    1,4568-1,5282 contro 1,4675-1,4819 "uguale" -> passa; A2 (b) leggero 1,4594-1,4673 sotto 1,4675 "peggio".
#    Con la regola "basta una divisione" A2 tiene, con la divisione (a)
TERNE=("5135 5727.7 10822.5" "5100 5727.7 10822.5" "5150 5727.7 10822.5" "5300 5727.7 10822.5" "5350 5727.7 10822.5"
       "5300 3559.7 7509.7" "5420 3559.7 7509.7" "5560 3559.7 7509.7" "5520 3559.7 7509.7" "5535 3559.7 7509.7" "5550 3559.7 7509.7")
scrivi $T/c05.txt; atteso $T/c05.txt "k 96: divisione di oggi (a)"; atteso $T/c05.txt "passa, con la divisione (a)"
atteso $T/c05.txt "VERDETTO: A2 tiene"
# 5) precisione piena: il minimo pesante di A2 supera il massimo di oggi di circa 0,0001 (a 2 decimali sarebbero
#    uguali): "meglio". Oggi: VCPL 5135 e t_x pesante 14000 -> 250 x 21,958 / 5135 = 1,06905; A2 con VCPL 5134,5
#    -> 1,06915
TERNE=("5135 8000 14000" "5135 8000 14000" "5135 8000 14000" "5200 8000 14000" "5200 8000 14000"
       "5134.5 8000 14000" "5134.5 8000 14000" "5134.5 8000 14000" "6000 8000 14000" "6000 8000 14000" "6000 8000 14000")
scrivi $T/prec.txt; atteso $T/prec.txt "-> meglio; leggero"; atteso $T/prec.txt "VERDETTO: A2 tiene"
# 6) un k che non passa basta per il piano B: come il caso 1, ma a k 80 A2 peggio
TERNE=("5135 8000 14000" "5150 8000 14000" "5170 8000 14000" "5140 8000 14000" "5160 8000 14000"
       "5135 6000 10000" "5150 6000 10000" "5170 6000 10000" "5300 6000 10000" "5320 6000 10000" "5340 6000 10000")
scrivi $T/k80.txt; sed -i 's/^A2 80 \([ab]\) \(..\) [0-9.]*/A2 80 \1 \2 9000/' $T/k80.txt
atteso $T/k80.txt "A2 a k 80: non passa"; atteso $T/k80.txt "A2 a k 96: passa"; atteso $T/k80.txt "VERDETTO: piano B"
# 7) ingressi sbagliati: escono con 2
grep -v '^oggi 96 a a0' $T/meglio.txt > $T/senza.txt
$V $T/senza.txt > $T/o.txt; [ $? = 2 ] && grep -q 'INGRESSO SBAGLIATO' $T/o.txt || { echo "ERRATO: senza a0 non si ferma"; ok=0; }
{ cat $T/meglio.txt; echo "oggi 96 b s1 5135 8000 14000"; } > $T/s1.txt
$V $T/s1.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: oggi (b) con s1 non si ferma"; ok=0; }
{ cat $T/meglio.txt; echo "A2 96 a a0 5135 6000 10000"; } > $T/doppia.txt
$V $T/doppia.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: riga doppia non si ferma"; ok=0; }
sed '1s/ 14000$/ 1000/' $T/meglio.txt > $T/inv.txt
$V $T/inv.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: t_x leggero sopra il pesante non si ferma"; ok=0; }
[ $ok = 1 ] && echo "PROVA VERDETTO: OK" || { echo "PROVA VERDETTO: FALLITA"; exit 1; }

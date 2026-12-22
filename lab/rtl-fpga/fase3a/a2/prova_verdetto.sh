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
# --- casi del giro 6 (docs/rtl-fpga/fase3a/a2/gstack/06*.md): margini scelti a mano, obiettivo 25.000 Hz
#     (ciclo 40 µs), così margine = 250 x (40 - t_x in µs) / VCPL. scrivim: file, VCPL, poi 11 coppie "PESANTE LEGGERO"
#     nell'ordine di scrivi (oggi a0 a1 a2, oggi s2 s3, A2 a0 a1 a2, A2 s1 s2 s3); scrive i t_x che danno quei margini
echo "obiettivo_hz 25000" > $T/d.txt
scrivim() {
  local f=$1 v=$2; shift 2; TERNE=()
  for c in "$@"; do TERNE+=("$(awk -v v=$v -v c="$c" 'BEGIN { split(c, m, " ");
      printf "%s %.10g %.10g", v, (40 - m[2] * v / 250) * 1000, (40 - m[1] * v / 250) * 1000 }')"); done
  scrivi $f
}
attesod() { # come atteso, con l'obiettivo di prova
  local o; o=$($V $1 $T/d.txt); grep -qF -- "$2" <<<"$o" || { echo "ERRATO ($1): manca '$2'"; echo "$o" | sed 's/^/    /'; ok=0; }
}
attesor() { # come attesod, con un'espressione regolare (le cifre in fondo dei float)
  local o; o=$($V $1 $T/d.txt); grep -qE -- "$2" <<<"$o" || { echo "ERRATO ($1): manca /$2/"; echo "$o" | sed 's/^/    /'; ok=0; }
}
U="1.25 1.5"
# 8) valore stampato (VCPL 500: 250 x (40 - 37,5) / 500 = 1,25 e 250 x (40 - 37) / 500 = 1,5); tutto uguale: oggi
#    sceglie (a) a parità piena; A2 (a) tocca oggi -> "uguale", A2 (b) peggio -> piano B; "per caso" 0,00 % e i due avvisi
scrivim $T/val.txt 500 "$U" "$U" "$U" "$U" "$U" "$U" "$U" "$U" "1 1.5" "1 1.5" "1 1.5"
attesod $T/val.txt "k 96: divisione di oggi (a), campo pesante (1.25, 1.25), leggero (1.5, 1.5)"
attesod $T/val.txt "A2 (a): pesante (1.25, 1.25) -> uguale; leggero (1.5, 1.5) -> uguale"
attesod $T/val.txt "A2 (b): pesante (1.0, 1.0) -> peggio"
attesod $T/val.txt "VERDETTO: piano B"; attesod $T/val.txt "per caso se A2 non cambiasse niente: 0.00 %"
attesod $T/val.txt "AVVISO: oggi (a) a k 96 ha 3 margini uguali"; attesod $T/val.txt "AVVISO: A2 (a) a k 96 ha 3 margini uguali"
# 9) leggero che tocca: A2 (a) pesante 1,3 (meglio), leggero 1,5 = oggi (uguale, non peggio) -> passa con (a)
scrivim $T/tocca.txt 250 "$U" "$U" "$U" "$U" "$U" "1.3 1.5" "1.3 1.5" "1.3 1.5" "1 1.5" "1 1.5" "1 1.5"
attesor $T/tocca.txt "A2 \(a\): pesante \(1\.(3|29+[0-9]*), 1\.(3|29+[0-9]*)\) -> meglio; leggero \(1\.5, 1\.5\) -> uguale"
attesod $T/tocca.txt "passa, con la divisione (a)"; attesod $T/tocca.txt "VERDETTO: A2 tiene"
# 10) passa solo A2 (b); il suo leggero (1,45-1,55) si sovrappone a quello di oggi (1,5-1,6) -> "uguale"
scrivim $T/solob.txt 250 "1.25 1.5" "1.25 1.6" "1.25 1.6" "1.25 1.6" "1.25 1.6" "1 1.5" "1 1.5" "1 1.5" \
  "1.3 1.45" "1.3 1.5" "1.3 1.55"
attesor $T/solob.txt "A2 \(b\): pesante \([0-9.]+, [0-9.]+\) -> meglio; leggero \(1\.45[0-9]*, 1\.5(5|49+[0-9]*)\) -> uguale"
attesod $T/solob.txt "passa, con la divisione (b)"; attesod $T/solob.txt "VERDETTO: A2 tiene"
# 11) passano tutte e due: (b) ha il minimo pesante più alto (1,35 contro 1,3) -> si nomina (b)
scrivim $T/dueb.txt 250 "$U" "$U" "$U" "$U" "$U" "1.3 1.6" "1.3 1.6" "1.3 1.6" "1.35 1.6" "1.35 1.6" "1.4 1.6"
attesod $T/dueb.txt "passa, con la divisione (b)"; attesod $T/dueb.txt "VERDETTO: A2 tiene"
# 12) oggi: minimo pesante pari (1,0), (b) ha il massimo più alto (1,08 contro 1,05) -> (b)
scrivim $T/pari.txt 250 "1 1.5" "1.05 1.5" "1.05 1.5" "1.08 1.5" "1.08 1.5" "$U" "$U" "$U" "$U" "$U" "$U"
attesod $T/pari.txt "k 96: divisione di oggi (b)"
# 13) oggi: (a) ha il minimo pesante più alto (1,02 contro 1,0) ma il massimo più basso e il leggero peggiore -> (a)
scrivim $T/minimo.txt 250 "1.03 1.5" "1.02 1.5" "1.025 1.5" "1 1.6" "1.1 1.6" "$U" "$U" "$U" "$U" "$U" "$U"
attesod $T/minimo.txt "k 96: divisione di oggi (a)"
# 14) a0 conta in oggi (b): con a0 il minimo di (b) è 1,0 come (a) e vince (a) per il massimo (1,05 contro 1,02);
#     senza a0 vincerebbe (b) (minimo 1,02)
scrivim $T/a0b.txt 250 "1 1.5" "1.05 1.5" "1.05 1.5" "1.02 1.5" "1.02 1.5" "$U" "$U" "$U" "$U" "$U" "$U"
attesod $T/a0b.txt "k 96: divisione di oggi (a)"
# 15) k 96 che non passa basta per il piano B (il caso 6 rovesciato)
sed 's/^A2 96 \([ab]\) \(..\) [0-9.]*/A2 96 \1 \2 9000/' $T/meglio.txt > $T/k96.txt
atteso $T/k96.txt "A2 a k 80: passa"; atteso $T/k96.txt "A2 a k 96: non passa"; atteso $T/k96.txt "VERDETTO: piano B"
# 16) "per caso": senza rumore del seme (oggi (b) varia come (a), deviazione 0,02) circa il 5,3 %; con sb circa 4 sa
#     circa il 9,5 % (le due righe della tabella del giro 6, nullo.py, fatte in modo indipendente). Tolleranza 0,5
percaso() { # file, minimo, massimo
  local x; x=$($V $1 $T/d.txt | sed -n 's/.*k 96.*//; s/.*non cambiasse niente: \([0-9.]*\) %.*/\1/p' | tail -1)
  awk -v x="$x" -v a=$2 -v b=$3 'BEGIN { exit !(x != "" && x >= a && x <= b) }' || {
    echo "ERRATO ($1): per caso = '$x', atteso fra $2 e $3"; ok=0; }
}
scrivim $T/sb0.txt 250 "1 1.5" "1.02 1.5" "1.04 1.5" "1.02 1.5" "1.04 1.5" "1 1.5" "1.02 1.5" "1.04 1.5" "$U" "$U" "$U"
percaso $T/sb0.txt 4.8 5.8; attesod $T/sb0.txt "sa oggi = 0.02, sa A2 = 0.02, rumore del seme sb = 0)"
scrivim $T/sb4.txt 250 "1 1.5" "1.02 1.5" "1.04 1.5" "1.0825 1.5" "1.165 1.5" "1 1.5" "1.02 1.5" "1.04 1.5" "$U" "$U" "$U"
percaso $T/sb4.txt 9.0 10.0
# 17) altri ingressi sbagliati: VCPL zero o negativo, nan, inf, t_x negativo, dati.txt mancante o con obiettivo 0,
#     file d'ingresso mancante -> uscita 2
esce2() { # descrizione, poi il comando
  local d=$1; shift; "$@" > $T/o.txt 2>&1; local rc=$?
  [ $rc = 2 ] && grep -q 'INGRESSO SBAGLIATO' $T/o.txt || { echo "ERRATO: $d non si ferma con 2 (rc=$rc)"; ok=0; }
}
for x in "0 8000 14000" "-5135 8000 14000" "nan 8000 14000" "5135 nan 14000" "5135 8000 nan" "inf 8000 14000" \
         "5135 8000 inf" "5135 -inf 14000" "5135 -10 14000"; do
  sed "1s/^\(oggi 80 a a0\) .*/\1 $x/" $T/meglio.txt > $T/x.txt; esce2 "la riga '$x'" $V $T/x.txt
done
esce2 "dati.txt mancante" $V $T/meglio.txt $T/non-c-e.txt
echo "obiettivo_hz 0" > $T/d0.txt; esce2 "obiettivo 0" $V $T/meglio.txt $T/d0.txt
echo "obiettivo_hz nan" > $T/dn.txt; esce2 "obiettivo nan" $V $T/meglio.txt $T/dn.txt
esce2 "ingresso mancante" $V $T/non-c-e.txt
# --- casi del giro 7 (docs/rtl-fpga/fase3a/a2/gstack/07*.md)
assente() { # file, [dati], testo che NON deve esserci
  local o; o=$($V $1 $2); ! grep -qF -- "$3" <<<"$o" || { echo "ERRATO ($1): c'è '$3'"; ok=0; }
}
# 18) "per caso" ripetibile e con il valore del seme 1 (due decimali, 5,19 % e 9,65 %; i conti indipendenti del giro 7
#     danno 5,22-5,24 % e 9,54-9,60 %), uguale in due corse
for f in sb0 sb4; do
  a=$($V $T/$f.txt $T/d.txt | grep 'per caso'); b=$($V $T/$f.txt $T/d.txt | grep 'per caso')
  [ "$a" = "$b" ] || { echo "ERRATO ($f): il per caso cambia fra due corse"; ok=0; }
done
attesod $T/sb0.txt "non cambiasse niente: 5.19 %"; attesod $T/sb4.txt "non cambiasse niente: 9.65 %"
attesod $T/sb4.txt "rumore del seme sb = 0.08004)"
# 19) oggi (b) varia meno di oggi (a): il seme non aggiunge rumore, sb = 0 (non la radice di un numero negativo)
scrivim $T/sbneg.txt 250 "1 1.5" "1.02 1.5" "1.04 1.5" "1.01 1.5" "1.01 1.5" "$U" "$U" "$U" "$U" "$U" "$U"
attesod $T/sbneg.txt "rumore del seme sb = 0)"
# 20) rumore d'ordine solo in A2: oggi (a) fermo, oggi (b) e A2 (a) con deviazione 0,02 (sb = sa di A2): il per caso
#     sale (16,7 % nel conto indipendente del giro 7, 07a, p_asim con 400.000 prove); avviso solo per oggi (a)
scrivim $T/asim.txt 250 "1 1.5" "1 1.5" "1 1.5" "1.02 1.5" "1.04 1.5" "1 1.5" "1.02 1.5" "1.04 1.5" "$U" "$U" "$U"
percaso $T/asim.txt 16.0 17.5; attesod $T/asim.txt "non cambiasse niente: 16.61 %"; attesod $T/asim.txt "AVVISO: oggi (a) a k 96"; assente $T/asim.txt $T/d.txt "AVVISO: A2"
attesod $T/asim.txt "sa oggi = 0, sa A2 = 0.02, rumore del seme sb = 0.02)"
# 21) avviso: mai con VCPL diversi, mai con 2 uguali su 3, mai per A2 (b) (lì cambiano i semi)
assente $T/meglio.txt "" "AVVISO"
sed 's/^\(oggi 96 a a1\) [0-9.]*/\1 5135/' $T/meglio.txt > $T/due.txt; assente $T/due.txt "" "AVVISO"
sed 's/^\(A2 96 b s[123]\) [0-9.]*/\1 5300/' $T/meglio.txt > $T/bug.txt; assente $T/bug.txt "" "AVVISO"
# 22) commenti: una riga di commento e un commento in fondo a una riga non cambiano niente
{ echo "# commento"; sed '1s/$/  # in fondo/' $T/meglio.txt; } > $T/comm.txt
[ "$($V $T/comm.txt)" = "$($V $T/meglio.txt)" ] || { echo "ERRATO: i commenti cambiano l'uscita"; ok=0; }
# 23) altri ingressi sbagliati -> uscita 2
for x in "X 80 a a0" "oggi 112 a a0" "oggi 80 c a0"; do     # una riga in più, con il resto completo
  { cat $T/meglio.txt; echo "$x 5135 8000 14000"; } > $T/x.txt; esce2 "la riga in più '$x'" $V $T/x.txt
done
sed '1s/$/ 7/' $T/meglio.txt > $T/x.txt; esce2 "una riga con 8 campi" $V $T/x.txt
for x in "5135 14001 14000" "5135 8 14" "1e-310 8000 14000"; do
  sed "1s/^\(oggi 80 a a0\) .*/\1 $x/" $T/meglio.txt > $T/x.txt; esce2 "la riga '$x'" $V $T/x.txt
done
{ cat $T/meglio.txt; printf '# \xff\xfe\n'; } > $T/x.txt; esce2 "un byte non UTF-8" $V $T/x.txt
echo "obiettivo_hz 1e-320" > $T/dp.txt; esce2 "obiettivo 1e-320" $V $T/meglio.txt $T/dp.txt
[ $ok = 1 ] && echo "PROVA VERDETTO: OK" || { echo "PROVA VERDETTO: FALLITA"; exit 1; }

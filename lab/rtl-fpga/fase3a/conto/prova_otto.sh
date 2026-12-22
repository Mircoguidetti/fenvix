#!/bin/bash
# Prova del conto a 8 FPGA: (1) un caso con numeri tondi fatto a mano; (2) otto.py e otto.awk danno gli stessi t_x e margini
# sulle righe della piattaforma finta; (3) senza M3 il conto si ferma. Uso: bash conto/prova_otto.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); TAR=$QUI/../risultati/taratura.txt; DATI=$QUI/../../fase2/numeri/dati.txt
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; ok=1
# (1) a mano: L_r = 4 x 250 = 1000 ns; L_w = 4 x (503 - 250 - 3) = 1000 ns; B_w = 8,96 (il più lento dei due M4),
# B_r = 10: scrittura 1000 + 35840 / 8,96 = 5000 ns.
# basso = 5000 + 1000 + 1000 + 8716,25 / 10 = 7871,6 ns -> 7,87 µs
# alto = 1,5 x (5000 + 2000 + 1000 + 35840 / 10) + 404 = 1,5 x 11584 + 404 = 17780 ns -> 17,78 µs
# con l'host BAR4: B = 4096 / 1024 = 4 B/ns; M5 500 + 4000 + 8716,25 / 4 + M8 1000 = 7679,06 -> 7,68;
# alto 500 + 4000 + 8960 + 1000 + 404 = 14864 -> 14,86
cat > $T/mano.txt <<'EOF'
FNX|INIZIO_MISURA|piattaforma=prova|base=0x0|campioni=10
FNX|M1|beat=1|n=3|min=100|p50=100|p99=100|max=100|cicli
FNX|M2|beat=1|n=3|min=150|p50=150|p99=150|max=150|cicli
FNX|M3|in_volo=32|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=50.00|ns_host=1|contatore_shell=512
FNX|M4|in_volo=1|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=50.00|ns_host=1|contatore_shell=512
FNX|ERRORE|M1: contatori di errore della shell saliti
FNX|FINE_MISURA|errori=1
FNX|riprova|tentativo 1 fallito|3min
FNX|INIZIO_MISURA|piattaforma=prova|base=0x0|campioni=10
FNX|M1|beat=1|n=10|min=250|p50=250|p99=260|max=260|cicli
FNX|M2|beat=1|n=10|min=503|p50=503|p99=553|max=553|cicli
FNX|M3|in_volo=32|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=10.00|ns_host=1|contatore_shell=512
FNX|M3|in_volo=32|indirizzo=fisso|raffiche=512|byte=4096|cicli=1|GB/s=20.00|ns_host=1|contatore_shell=512
FNX|M4|in_volo=1|indirizzo=fisso|raffiche=512|byte=4096|cicli=1|GB/s=10.00|ns_host=1|contatore_shell=512
FNX|M4|in_volo=1|indirizzo=cresce|raffiche=512|byte=4096|cicli=1|GB/s=8.96|ns_host=1|contatore_shell=512
FNX|M5|scheda_scrive_host_vede|n=10|min=500|p50=500|p99=500|max=500|ns
FNX|M6|bar4_scrivi4K_rileggi|n=10|min=1024|p50=1024|p99=1024|max=1024|ns
FNX|M8|thread=8|cpu=24|barriere=1000|ns_per_barriera=1000
FNX|FINE_MISURA|errori=0
EOF
P=$(python3 $QUI/otto.py $T/mano.txt $TAR); A=$(awk -f $QUI/otto.awk $TAR $T/mano.txt)
for r in "PCIM diretto: t_x(8) fra 7.87 e 17.78 µs" "con l'host (BAR4, 4.00 GB/s): t_x(8) fra 7.68 e 14.86 µs"; do
  grep -qF "$r" <<<"$P" || { echo "MANCA (python, a mano): $r"; ok=0; }
  grep -qF "$r" <<<"$A" || { echo "MANCA (awk, a mano): $r"; ok=0; }
done
# (2) i due modi sulle righe della finta (tutte le misure, M7 compresa)
F=$(bash $QUI/../banco/costruisci.sh /tmp/fnx-3a-otto) || { echo "costruzione fallita"; exit 1; }
FNX_GIRI_BARRIERA=2000 $F --campioni 20 > $T/finta.txt
# t_x e margini (awk legge VCPL e obiettivo da capo dal file della fase 2), sulla finta e sulla corsa vera del 21/12
for R in $T/finta.txt $QUI/../risultati/corsa-21-12.txt; do
  diff <(python3 $QUI/otto.py $R $TAR | grep -E '^(PCIM|con l|  64core|lr10)' | sed 's/ (STIMATO.*//; s/ \[.*//') \
       <(awk -v dati=$DATI -f $QUI/otto.awk $TAR $R) > $T/diff.txt || { echo "DIVERSI python e awk ($R):"; cat $T/diff.txt; ok=0; }
  [ $(grep -c '^  64core' <(awk -v dati=$DATI -f $QUI/otto.awk $TAR $R)) = 14 ] || { echo "MANCA: 14 righe di margini ($R)"; ok=0; }
done
[ $(wc -l < <(awk -f $QUI/otto.awk $TAR $T/finta.txt)) = 8 ] || { echo "MANCA: otto righe (PCIM, PCIM con i p99, BAR4 e XDMA con M8 e con la barriera attiva da 1 e 2 µs) sulla finta"; ok=0; }
# barriera attiva a mano (caso tondo, BAR4 a 4 B/ns): 500 + 4000 + 8716,25 / 4 + 2000 = 8679,06 ns; alto 500 + 4000 + 8960 + 2000 + 404 = 15864
grep -qF "con l'host (BAR4, 4.00 GB/s, barriera attiva 2 µs): t_x(8) fra 8.68 e 15.86 µs" <<<"$P" || { echo "ERRATO: barriera attiva a mano (python)"; ok=0; }
grep -qF "con l'host (BAR4, 4.00 GB/s, barriera attiva 2 µs): t_x(8) fra 8.68 e 15.86 µs" <<<"$A" || { echo "ERRATO: barriera attiva a mano (awk)"; ok=0; }
# p99 a mano (p99 di M1 260, di M2 553): L_r 1040, L_w 4 x (553 - 260 - 3) = 1160; 1,5 x (1160 + 4000 + 2080 + 1040 + 3584) + 404 = 18200 ns
grep -qF "PCIM diretto con i p99 di M1 e M2: caso pesante 18.20 µs" <<<"$P" || { echo "ERRATO: p99 a mano (python)"; ok=0; }
grep -qF "PCIM diretto con i p99 di M1 e M2: caso pesante 18.20 µs" <<<"$A" || { echo "ERRATO: p99 a mano (awk)"; ok=0; }
# margine a mano (caso tondo): k 96 a 250 MHz, ciclo 1e6 / 27810 = 35,958 µs: 250 x (35,958 - 17,78) / 5135 = 0,885
# e 250 x (35,958 - 7,8716) / 5135 = 1,367
grep -qF "  64core-F8-k96 (VCPL 5135), PCIM diretto: 250 MHz 0.89-1.37" <<<"$(awk -v dati=$DATI -f $QUI/otto.awk $TAR $T/mano.txt)" || { echo "ERRATO: margine a mano (awk)"; ok=0; }
grep -qF "  64core-F8-k96 (VCPL 5135), PCIM diretto: 250 MHz 0.89-1.37" <<<"$P" || { echo "ERRATO: margine a mano (python)"; ok=0; }
# lr10 a mano (R5): f = 5.120.000 / 1.541.605 = 3,3212; leggero 3000 + f x (4000 + 871,6) = 19180 ns; pesante
# 1,5 x 4000 + 404 + f x 1,5 x (4000 + 3584) = 44186 ns
grep -qF "lr10, byte del 64 core x 3.32 (R5, STIMATO): PCIM diretto t_x(8) fra 19.18 e 44.19 µs" <<<"$P" || { echo "ERRATO: lr10 a mano (python)"; ok=0; }
grep -qF "lr10, byte del 64 core x 3.32 (R5, STIMATO): PCIM diretto t_x(8) fra 19.18 e 44.19 µs" <<<"$(awk -v dati=$DATI -f $QUI/otto.awk $TAR $T/mano.txt)" || { echo "ERRATO: lr10 a mano (awk)"; ok=0; }
# lr10 a mano, le altre righe: esponente ln(34865/3291) / ln(1470854/32565) = 0,6194, f2 = 3,3212 ^ 0,6194 = 2,1034:
# 3000 + 2,1034 x 4871,6 = 13247, 6404 + 2,1034 x 11376 = 30332 ns; lettore medio 6404 + 3,3212 x 1,5 x (4000 + 871,6)
# = 30674 ns; fattore massimo k 96 a 250 MHz, t_max = 35958 - 5135 / 0,25 = 15418 ns: (15418 - 3000) / 4871,6 = 2,55 e
# (15418 - 6404) / 11376 = 0,79
AM=$(awk -v dati=$DATI -f $QUI/otto.awk $TAR $T/mano.txt)
for r in "lr10, byte del 64 core x 2.10 (crescita della fase 2, esponente 0.62, STIMATO): PCIM diretto t_x(8) fra 13.25 e 30.33 µs" \
         "lr10 caso pesante con il lettore medio invece del massimo: 30.67 µs" \
         "lr10 64core-F8-k96, fattore massimo dei byte per margine 1 (caso leggero e pesante): 250 MHz 2.55 e 0.79"; do
  grep -qF "$r" <<<"$P" || { echo "MANCA (python, lr10 a mano): $r"; ok=0; }
  grep -qF "$r" <<<"$AM" || { echo "MANCA (awk, lr10 a mano): $r"; ok=0; }
done
grep -qF "Chiamate di misura buttate perché con errori: 1 (errori=1)" <<<"$P" || { echo "MANCA: chiamata con errori buttata"; ok=0; }
# (2b) una chiamata buona e poi una con errori: vale la buona, nei due modi
awk '/INIZIO_MISURA/{n++} n==2' $T/mano.txt > $T/buona.txt; awk '/INIZIO_MISURA/{n++} n==1' $T/mano.txt > $T/cattiva.txt
cat $T/buona.txt $T/cattiva.txt > $T/rov.txt
grep -qF "PCIM diretto: t_x(8) fra 7.87 e 17.78" <<<"$(python3 $QUI/otto.py $T/rov.txt $TAR)" || { echo "ERRATO (python): usa la chiamata con errori"; ok=0; }
grep -qF "PCIM diretto: t_x(8) fra 7.87 e 17.78" <<<"$(awk -f $QUI/otto.awk $TAR $T/rov.txt)" || { echo "ERRATO (awk): usa la chiamata con errori"; ok=0; }
# (2c) due chiamate buone con M4 diversi: vale l'ultima nei due modi (giro 5: awk prendeva il minimo di tutte)
sed 's/GB\/s=8.96/GB\/s=1.00/' $T/buona.txt > $T/prima.txt
cat $T/prima.txt $T/buona.txt > $T/due.txt
grep -qF "PCIM diretto: t_x(8) fra 7.87 e 17.78" <<<"$(python3 $QUI/otto.py $T/due.txt $TAR)" || { echo "ERRATO (python): M4 non dell'ultima chiamata"; ok=0; }
grep -qF "PCIM diretto: t_x(8) fra 7.87 e 17.78" <<<"$(awk -f $QUI/otto.awk $TAR $T/due.txt)" || { echo "ERRATO (awk): M4 non dell'ultima chiamata"; ok=0; }
# (2d) M2 sotto M1 + b(1): L_w a 0 nei due modi, con avviso
sed 's/^FNX|M2|beat=1|.*/FNX|M2|beat=1|n=10|min=250|p50=250|p99=250|max=250|cicli/' $T/buona.txt > $T/neg.txt
PN=$(python3 $QUI/otto.py $T/neg.txt $TAR); AN=$(awk -f $QUI/otto.awk $TAR $T/neg.txt)
grep -q "L_w messo a 0" <<<"$PN" || { echo "MANCA: avviso L_w sotto zero"; ok=0; }
[ "$(grep '^PCIM' <<<"$PN" | sed 's/ (STIMATO.*//')" = "$(grep '^PCIM' <<<"$AN")" ] || { echo "DIVERSI python e awk con L_w sotto zero"; ok=0; }
# (3) senza M3 si ferma con 2
grep -v '^FNX|M3' $T/mano.txt > $T/senza.txt
python3 $QUI/otto.py $T/senza.txt $TAR > $T/o.txt; [ $? = 2 ] && grep -q 'MANCA: M3' $T/o.txt || { echo "ERRATO: senza M3 non si ferma (python)"; ok=0; }
awk -f $QUI/otto.awk $TAR $T/senza.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: senza M3 non si ferma (awk)"; ok=0; }
# (4) A2 passo 5, --matrice: una matrice piccola fatta a mano in cui scrittore più carico, lettore più carico e lettore
#     medio sono diversi, con VCPL diversi da dati.txt. Parole: 0->1 64, 0->2 64, 1->0 33, 3->1 1. A blocchi da 64 B:
#     128, 128, 128 (66 B salgono a 128), 64. Scrittore più carico la riga 0 = 256 B; lettore più carico la colonna 1 =
#     192 B; lettore medio (128 + 192 + 128) / 8 = 56 B. Con i numeri tondi di mano.txt (L_r = L_w = 1000 ns,
#     B_w = 8,96 B/ns, B_r = 10 B/ns): lo = 1000 + 256 / 8,96 + 1000 + 1000 + 56 / 10 = 3034,17 ns;
#     hi = 1,5 x (1000 + 28,57 + 2000 + 1000 + 19,2) + 404 = 6475,66 ns. Margini a 250 MHz con VCPL 4000:
#     250 x (35,958 - 6,4757) / 4000 = 1,84 e 250 x (35,958 - 3,0342) / 4000 = 2,06; senza spostamento (VCPL 4100) 1,80
{ echo "vcpl 4000"; echo "vcpl_senza_sposta 4100"
  echo "coppie_da_0 0 64 64 0 0 0 0 0"; echo "coppie_da_1 33 0 0 0 0 0 0 0"
  for o in 2 3 4 5 6 7; do [ $o = 3 ] && echo "coppie_da_3 0 1 0 0 0 0 0 0" || echo "coppie_da_$o 0 0 0 0 0 0 0 0"; done; } > $T/mat.txt
PM=$(python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat.txt); AMM=$(awk -v dati=$DATI -v matrice=$T/mat.txt -f $QUI/otto.awk $TAR $T/mano.txt)
for r in "PCIM diretto: t_x(8) fra 3.03 e 6.48 µs" "questa compilazione, con lo spostamento (VCPL 4000), PCIM diretto: 250 MHz 1.84-2.06" \
         "questa compilazione, senza spostamento (VCPL 4100), PCIM diretto: 250 MHz 1.80"; do
  grep -qF "$r" <<<"$PM" || { echo "MANCA (python, matrice a mano): $r"; ok=0; }
  grep -qF "$r" <<<"$AMM" || { echo "MANCA (awk, matrice a mano): $r"; ok=0; }
done
grep -qF "TX_NS 3034.17142857142" <<<"$PM" && grep -qF " 6475.65714285714" <<<"$PM" || { echo "MANCA: riga TX_NS a precisione piena"; ok=0; }
diff <(grep -E '^(PCIM|con l|  questa|lr10)' <<<"$PM" | sed 's/ (STIMATO.*//; s/ \[.*//') <(echo "$AMM") > $T/diff.txt \
  || { echo "DIVERSI python e awk con --matrice:"; cat $T/diff.txt; ok=0; }
grep -v '^coppie_da_5' $T/mat.txt > $T/mat5.txt
python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat5.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: matrice senza una riga non si ferma (python)"; ok=0; }
awk -v dati=$DATI -v matrice=$T/mat5.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: matrice senza una riga non si ferma (awk)"; ok=0; }
# (4b) --matrice senza VCPL o con un numero non valido: esce con 2 nei due modi; --vcpl-da prende i VCPL dall'altro file
for x in vcpl coppie_da_2; do
  if [ $x = vcpl ]; then grep -v '^vcpl ' $T/mat.txt > $T/matx.txt; else sed 's/^coppie_da_2 0/coppie_da_2 x/' $T/mat.txt > $T/matx.txt; fi
  python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/matx.txt > $T/o.txt; [ $? = 2 ] && grep -q MANCA $T/o.txt || { echo "ERRATO: matrice senza $x non si ferma con 2 (python)"; ok=0; }
  awk -v dati=$DATI -v matrice=$T/matx.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: matrice senza $x non si ferma con 2 (awk)"; ok=0; }
done
sed 's/^vcpl 4000/vcpl 5000/; s/^vcpl_senza_sposta 4100/vcpl_senza_sposta 5100/' $T/mat.txt > $T/altro.txt
PV=$(python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat.txt --vcpl-da $T/altro.txt)
AV=$(awk -v dati=$DATI -v matrice=$T/mat.txt -v vcpl_da=$T/altro.txt -f $QUI/otto.awk $TAR $T/mano.txt)
# 250 x (35,958 - 6,4757) / 5000 = 1,474 e 250 x (35,958 - 3,0342) / 5000 = 1,646
# senza spostamento (VCPL 5100): 250 x (35,958 - 6,4757) / 5100 = 1,445 e 250 x (35,958 - 3,0342) / 5100 = 1,614
for r in "PCIM diretto: t_x(8) fra 3.03 e 6.48 µs" "byte di questa compilazione, VCPL di altro.txt, con lo spostamento (VCPL 5000), PCIM diretto: 250 MHz 1.47-1.65" \
         "byte di questa compilazione, VCPL di altro.txt, senza spostamento (VCPL 5100), PCIM diretto: 250 MHz 1.45-1.61"; do
  grep -qF "$r" <<<"$PV" || { echo "MANCA (python, --vcpl-da): $r"; ok=0; }
  grep -qF "$r" <<<"$AV" || { echo "MANCA (awk, vcpl_da): $r"; ok=0; }
done
sed 's/^vcpl 4000/vcpl 0/' $T/mat.txt > $T/zero.txt
python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat.txt --vcpl-da $T/zero.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: --vcpl-da con VCPL 0 non si ferma (python)"; ok=0; }
awk -v dati=$DATI -v matrice=$T/mat.txt -v vcpl_da=$T/zero.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: vcpl_da con VCPL 0 non si ferma (awk)"; ok=0; }
awk -v dati=$DATI -v vcpl_da=$T/altro.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: vcpl_da senza matrice non si ferma (awk)"; ok=0; }
python3 $QUI/otto.py $T/mano.txt $TAR --vcpl-da $T/altro.txt > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: --vcpl-da senza --matrice non si ferma (python)"; ok=0; }
# file vcpl-da senza una delle due righe VCPL, senza righe coppie_da_, e file che non ci sono: tutti e due con 2
grep -v '^vcpl ' $T/altro.txt > $T/senza1.txt; grep -v '^vcpl_senza_sposta ' $T/altro.txt > $T/senza2.txt
grep -v '^coppie_da_' $T/altro.txt > $T/senzac.txt
grep -v '^coppie_da_7 ' $T/altro.txt > $T/sette.txt; mkdir -p $T/cartella.txt
{ cat $T/altro.txt; grep '^coppie_da_0 ' $T/altro.txt; } > $T/doppia.txt
grep -v '^coppie_da_7 ' $T/altro.txt > $T/dop7.txt; grep '^coppie_da_0 ' $T/altro.txt >> $T/dop7.txt
sed 's/^\(coppie_da_7\( [0-9]*\)\{7\}\) [0-9]*$/\1/' $T/altro.txt > $T/corta.txt
[ "$(grep -c '^coppie_da_7 [0-9]* [0-9]* [0-9]* [0-9]* [0-9]* [0-9]* [0-9]*$' $T/corta.txt)" = 1 ] || { echo "ERRATO: corta.txt non ha coppie_da_7 con 7 numeri"; ok=0; }
{ cat $T/altro.txt; echo 'vcpl 100'; } > $T/vdop.txt; { cat $T/altro.txt; echo 'vcpl_senza_sposta 100'; } > $T/vsdop.txt
{ cat $T/altro.txt; grep '^coppie_da_2 ' $T/altro.txt | sed 's/^/ /'; } > $T/spazio.txt
for f in senza1 senza2 senzac nonce sette cartella doppia dop7 corta zero vdop vsdop spazio; do
  python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat.txt --vcpl-da $T/$f.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: --vcpl-da $f non si ferma con 2 (python)"; ok=0; }
  awk -v dati=$DATI -v matrice=$T/mat.txt -v vcpl_da=$T/$f.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: vcpl_da $f non si ferma con 2 (awk)"; ok=0; }
  # una cartella: mawk stesso si ferma con 2 ("read error (Is a directory)"), senza il nome del file
  [ $f = cartella ] || grep -q "$f" $T/o.txt || { echo "ERRATO: il messaggio di awk non nomina $f"; ok=0; }
  python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/mat.txt --vcpl-da $T/$f.txt > $T/o.txt 2>&1
  grep -q "^MANCA.*$f" $T/o.txt || { echo "ERRATO: il messaggio di python non nomina $f"; ok=0; }
done
# matrice con una riga coppie_da_ doppia (e senza coppie_da_7): tutti e due con 2
grep -v '^coppie_da_7 ' $T/mat.txt > $T/mdop.txt; grep '^coppie_da_0 ' $T/mat.txt >> $T/mdop.txt
cat $T/mat.txt > $T/mdop2.txt; grep '^coppie_da_3 ' $T/mat.txt >> $T/mdop2.txt
{ cat $T/mat.txt; echo 'vcpl 100'; } > $T/mvdop.txt; { cat $T/mat.txt; echo 'vcpl_senza_sposta 100'; } > $T/msdop.txt
{ cat $T/mat.txt; echo ' vcpl 100'; } > $T/mspazio.txt
sed 's/^\(coppie_da_1 \)[0-9]*/\1²/' $T/mat.txt > $T/municode.txt; grep -q '²' $T/municode.txt || { echo "ERRATO: municode.txt senza ²"; ok=0; }
for f in mdop mdop2 mvdop msdop mspazio municode; do
  python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/$f.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: matrice $f non si ferma con 2 (python)"; ok=0; }
  grep -q "^MANCA.*$f" $T/o.txt || { echo "ERRATO: il messaggio di python non nomina $f"; ok=0; }
  awk -v dati=$DATI -v matrice=$T/$f.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: matrice $f non si ferma con 2 (awk)"; ok=0; }
  grep -q "^MANCA.*$f" $T/o.txt || { echo "ERRATO: il messaggio di awk non nomina $f"; ok=0; }
done
python3 $QUI/otto.py $T/mano.txt $TAR --matrice $T/nonce.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: --matrice di un file che non c'è non si ferma con 2 (python)"; ok=0; }
awk -v dati=$DATI -v matrice=$T/nonce.txt -f $QUI/otto.awk $TAR $T/mano.txt > $T/o.txt 2>&1; [ $? = 2 ] || { echo "ERRATO: matrice di un file che non c'è non si ferma con 2 (awk)"; ok=0; }
[ $ok = 1 ] && echo "PROVA OTTO: OK" || { echo "PROVA OTTO: FALLITA"; exit 1; }

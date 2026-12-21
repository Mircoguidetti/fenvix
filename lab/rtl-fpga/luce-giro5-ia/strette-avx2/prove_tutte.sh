#!/bin/bash
# Tutti i chip finti della strada AVX2 (B = 4 e B = 8, AVX-512 spento), in risultati/prove-chip-finti.txt e
# risultati/prove-larghe.txt. Uso: bash prove_tutte.sh
set -uo pipefail
cd "$(dirname "$0")"
F=risultati/prove-chip-finti.txt; L=risultati/prove-larghe.txt
echo "# prova_avx2.py: chip finti contro l'interprete, 10 cicli, 16 corsie, ogni ciclo tutte le uscite e tutti i registri; -mno-avx512f -DSTRETTE_RICHIEDI_AVX2. MISURATO $(date -u +%d/%m/%Y)." > $F
echo "# prova_avx2.py --larghe: forme larghe di mul/div/mod, shrs e confronti con segno, ognuna visibile; -mno-avx512f. MISURATO $(date -u +%d/%m/%Y)." > $L
for b in 4 8; do
  for args in "0 10 --tile 1 3 16 --pezzo 7 1000" "0 3 --tile 23 64 --pezzo 7 1000" "0 5 --tile 3 23 --pezzo 1"; do
    echo "== B = $b: python3 -I prova_avx2.py $args --b $b" >> $F
    python3 -I prova_avx2.py $args --b $b --cartella /tmp/prova_avx2_tutte >> $F 2>&1
  done
  echo "== B = $b: python3 -I prova_avx2.py 700 706 --tile 1 3 16 --pezzo 7 1000 --larghe --b $b" >> $L
  python3 -I prova_avx2.py 700 706 --tile 1 3 16 --pezzo 7 1000 --larghe --b $b --cartella /tmp/prova_avx2_tutte >> $L 2>&1
done
for x in $F $L; do echo "# righe UGUALI: $(grep -c -- '-> UGUALI' $x), DIVERSI: $(grep -c -- '-> DIVERSI' $x), ESITO: $(grep ESITO $x | sort | uniq -c | tr '\n' ' ')" >> $x; done

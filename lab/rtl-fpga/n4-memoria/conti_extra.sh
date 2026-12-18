#!/bin/bash
# N4: due conti piccoli del documento, ognuno in due modi (python e awk), con i dati letti dai file di risultati/.
# 1. URAM di programma di Gemmini con il programma condiviso: G 8 per PE e corsie insieme (s 0,4760) contro
#    G 32 per le PE (s 0,3851) e G 8 per le corsie (s 0,0909); core 80 (gemmini16-k80.core.tsv), s da o5-quota.txt.
# 2. Memorie per core con memoria: 64 core (memorie.tsv / core con memorie in core.tsv) e lr10 con "1 su 4" su 8 FPGA
#    da 320 core (640 core con memoria; memorie dalla lista di O7).
# Uso: bash conti_extra.sh   (dalla cartella lab/rtl-fpga/n4-memoria)
set -euo pipefail
cd "$(dirname "$0")/risultati"
C=$(awk 'NR>1' gemmini16-k80.core.tsv | wc -l)
M64=$(awk 'NR>1' c64-f8-k256.memorie.tsv | wc -l)
K64=$(awk -F'\t' 'NR>1 && $5>0' c64-f8-k256.core.tsv | wc -l)
LR=$(zcat o7-lr10-lista.tsv.gz | wc -l)
echo "# dati: core Gemmini $C; memorie 64 core $M64; core con memorie 64 core $K64; memorie lr10 $LR"
python3 -I -c "
C,M64,K64,LR=$C,$M64,$K64,$LR
print('python: G 8 per tutto %.1f URAM; G 32 PE + G 8 corsie %.1f URAM; differenza %.1f' % (C*(1-0.4760+0.4760/8), C*(1-0.4760+0.3851/32+0.0909/8), C*(0.4760/8-0.3851/32-0.0909/8)))
print('python: memorie per core con memoria: 64 core %.2f; lr10 1 su 4 su 8 FPGA da 320 core %.2f' % (M64/K64, LR/(8*320//4)))"
awk -v C=$C -v M64=$M64 -v K64=$K64 -v LR=$LR 'BEGIN {
  a = 0; b = 0; for (i = 0; i < C; i++) { a += 0.524 + 0.476 / 8; b += 0.524 + 0.3851 / 32 + 0.0909 / 8 }
  printf "awk: G 8 per tutto %.1f URAM; G 32 PE + G 8 corsie %.1f URAM; differenza %.1f\n", a, b, a - b
  n = 0; for (f = 0; f < 8; f++) for (c = 0; c < 320; c++) if (c % 4 == 0) n++
  printf "awk: memorie per core con memoria: 64 core %.2f; lr10 1 su 4 su 8 FPGA da 320 core %.2f\n", M64 / K64, LR / n }'

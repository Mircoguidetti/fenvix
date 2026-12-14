#!/usr/bin/env bash
# Campagna 2 (dopo il primo tentativo: C non partiva per -Xms > -Xmx in MB, B ucciso dal tetto con heap = T − O).
# Varianti dell'heap per B e per C a ogni tetto, simmetriche (PIANO.md: C prova 0,35/0,5/0,65; per equità anche B prova
# heap più piccoli, 0,5/0,75/1 × (T − O)). Un giro per variante; poi 3 giri per la variante migliore a L/2.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-/home/user/lab-th/campagna}
export PR_IN=/home/user/lab-th/dati/pr_100k
GiB=1073741824; O=$(( 13 * GiB / 10 )); L=$(( 6 * GiB )); TMAX=${TMAX:-300}
giro() { "$HERE/lancia_giro.sh" "$1" "$2" "$3" "$4" "$OUT" "$TMAX" | grep -E "^esito" | sed "s|^|$1 T=$2 heap=$3 rep=$4 |"; }
for T in $(( L / 2 )) $(( L * 3 / 4 )) $(( L * 4 / 10 )); do
  R=$(( T - O ))
  for f in 100 75 50; do giro B $T $(( R * f / 100 )) 1; done
  for f in 50 35 65; do giro C $T $(( R * f / 100 )) 1; done
done
echo CAMPAGNA2_FINITA

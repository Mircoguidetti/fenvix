#!/usr/bin/env bash
# Campagna 4: 3 giri per le varianti che decidono il confine (PIANO.md passo 5): G1 a 4,5 GiB (due heap) e a 3 GiB
# (heap 1,82 GB), TeraHeap a 3 GiB (H1 1,19 GB). A ha max/min 1,149 su 5 giri: il rumore è vicino alla soglia del 10%.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-/home/user/lab-th/campagna}
export PR_IN=/home/user/lab-th/dati/pr_100k
TMAX=${TMAX:-300}
giro() { "$HERE/lancia_giro.sh" "$1" "$2" "$3" "$4" "$OUT" "$TMAX" | grep -E "^esito" | sed "s|^|$1 T=$2 heap=$3 rep=$4 |"; }
for r in 2 3; do
  giro B 4831838208 3435134976 $r; giro B 4831838208 2576351232 $r
  giro B 3221225472 1824522240 $r; giro C 3221225472 1185939456 $r
done
echo CAMPAGNA4_FINITA

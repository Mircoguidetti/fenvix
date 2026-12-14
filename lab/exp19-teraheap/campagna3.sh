#!/usr/bin/env bash
# Campagna 3: conferme al confine (PIANO.md passo 4-5). A ha max/min 1,079 > 1,05 → 5 giri (2 in più).
# Le varianti entro +10% a 3 GiB passano a 3 giri; nuovo livello 2,7 GiB fra 3,0 (dentro) e 2,4 (fuori).
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-/home/user/lab-th/campagna}
export PR_IN=/home/user/lab-th/dati/pr_100k
GiB=1073741824; O=$(( 13 * GiB / 10 )); TMAX=${TMAX:-300}
giro() { "$HERE/lancia_giro.sh" "$1" "$2" "$3" "$4" "$OUT" "$TMAX" | grep -E "^esito" | sed "s|^|$1 T=$2 heap=$3 rep=$4 |"; }
for r in 4 5; do giro A 6442450944 4831838208 $r; done
for r in 2 3; do giro B 3221225472 1368391680 $r; giro C 3221225472 912261120 $r; done
T=$(( 27 * GiB / 10 )); R=$(( T - O ))
for f in 100 75 50; do giro B $T $(( R * f / 100 )) 1; done
for f in 50 35 65; do giro C $T $(( R * f / 100 )) 1; done
echo CAMPAGNA3_FINITA

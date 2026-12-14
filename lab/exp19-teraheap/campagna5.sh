#!/usr/bin/env bash
# Campagna 5: il minimo di G1 è fra 3,0 (fuori) e 4,5 GiB (dentro). Livelli intermedi 3,75 e 3,375 GiB per stringere
# il confine; stesse varianti dell'heap (1; 0,75; 0,5 × (T − O)); 3 giri per le varianti entro +10%.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-/home/user/lab-th/campagna}
export PR_IN=/home/user/lab-th/dati/pr_100k
GiB=1073741824; O=$(( 13 * GiB / 10 )); TMAX=${TMAX:-300}
riga() { "$HERE/lancia_giro.sh" "$1" "$2" "$3" "$4" "$OUT" "$TMAX" | grep -E "^esito" | sed "s|^|$1 T=$2 heap=$3 rep=$4 |"; }
A_MED=28.782
for T in $(( 375 * GiB / 100 )) $(( 3375 * GiB / 1000 )); do
  R=$(( T - O ))
  for f in 100 75 50; do
    H=$(( R * f / 100 )); out=$(riga B $T $H 1); echo "$out"
    D=$(ls -d $OUT/B/T$(( T / 1048576 * 1048576 ))/H$(( H / 1048576 * 1048576 ))/rep1)
    t=$(awk '/^PR_TEMPO_S/{print $2}' $D/driver.out)
    if echo "$out" | grep -q "esito=ok" && awk -v t="$t" -v a=$A_MED 'BEGIN{exit !(t/a <= 1.10)}'; then
      riga B $T $H 2; riga B $T $H 3
    fi
  done
done
echo CAMPAGNA5_FINITA

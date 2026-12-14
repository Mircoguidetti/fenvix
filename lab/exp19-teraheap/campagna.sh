#!/usr/bin/env bash
# Campagna di misure della prova 19 (PIANO.md, passi 4-5), PageRank su grafo da 100.000 nodi.
# O = 1,3 GiB misurato nel giro di taglia (taglia100k: picco rss del cgroup 4.970.029.056 B − heap impegnato
# 3384 MiB dal log del GC); L − O = 4,7 GiB ≈ X = 4,5 GiB (entro 10%).
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${OUT:-/home/user/lab-th/campagna}
export PR_IN=/home/user/lab-th/dati/pr_100k
GiB=1073741824
O=$(( 13 * GiB / 10 ))
L=$(( 6 * GiB ))
TMAX=${TMAX:-300}
giro() { "$HERE/lancia_giro.sh" "$@" "$OUT" "$TMAX" | grep -E "^esito" | sed "s|^|$1 T=$2 heap=$3 rep=$4 |"; }
X=$(( 4608 * 1024 * 1024 ))
for r in 1 2 3; do giro A $L $X $r; giro A1 $L $X $r; done
for T in $(( L / 2 )); do
  for r in 1 2 3; do giro B $T $(( T - O )) $r; giro C $T $(( (T - O) / 2 )) $r; done
done
for T in $(( L * 3 / 4 )) $(( L * 4 / 10 )); do
  giro B $T $(( T - O )) 1; giro C $T $(( (T - O) / 2 )) 1
done
echo CAMPAGNA_FINITA

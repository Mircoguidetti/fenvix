#!/bin/bash
# Secondo modo (grep, livello FILE) sul campione, da confrontare con i conteggi della ricerca codice (modo 1).
cd campione
tot=$(grep -rl 'runs-on' . | wc -l)
for p in 'services:' 'container:' 'docker'; do
  n=$(grep -rl 'runs-on' . | xargs grep -l -- "$p" | wc -l)
  awk -v p="$p" -v n=$n -v t=$tot 'BEGIN{printf "%-12s %5d / %d = %.1f%%\n", p, n, t, 100*n/t}'
done

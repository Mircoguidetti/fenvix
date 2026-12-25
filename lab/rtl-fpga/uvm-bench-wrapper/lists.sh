#!/bin/bash
# The lists of runs. Usage: bash lists.sh good|faults                                      for runs.sh
#                           bash lists.sh random-copies|random-wrapper|random-faults       for random_runs.sh
case $1 in
  good) for n in 1 2 4 8; do for s in 1 2 3; do echo "$n $s"; done; done;;
  faults) for f in 0 1 2 3 4 5 6 7; do for n in 1 2 4 8; do echo "$n 1 +FAULT=$f +MAX_CYCLES=300000"; done; done;;
  random-copies) for m in 0 1 2; do for s in 1 2 3; do echo "$m $s $((m == 2 ? 40000 : 20000)) 0"; done; done;;
  random-wrapper) for m in 0 1 2; do for s in 1 2 3; do echo "$m $s $((m == 2 ? 20000 : 10000)) 0"; done; done;;
  random-faults) for f in 0 1 2 3 4 5 6 7; do echo "2 2 50000 $f"; done;;
  *) echo "unknown list: $1" >&2; exit 2;;
esac

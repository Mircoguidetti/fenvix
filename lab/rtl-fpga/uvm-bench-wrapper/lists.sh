#!/bin/bash
# The lists of runs. Usage: bash lists.sh good|faults
case $1 in
  good) for n in 1 2 4 8; do for s in 1 2 3; do echo "$n $s"; done; done;;
  faults) for f in 0 1 2 3 4 5 6 7; do for n in 1 2 4 8; do echo "$n 1 +FAULT=$f +MAX_CYCLES=300000"; done; done;;
esac

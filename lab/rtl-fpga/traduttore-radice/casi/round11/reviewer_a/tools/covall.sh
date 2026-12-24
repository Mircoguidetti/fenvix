#!/bin/bash
. /tmp/rev_g11_a/env.sh
for k in 1 2 3 4 5 6 7; do timeout 99 python3 -I covi.py known $k/8 2>&1 | tail -1 | cut -c1-200; done
for g in clocks order structure expressions constants parameters indexes hard_indexes chain corners moments; do SEC=40 timeout 99 python3 -I covi.py gen $g 930000 2>&1 | tail -1 | cut -c1-200; done
JUNK=1 timeout 99 python3 -I covi.py known 0/8 2>&1 | tail -1 | cut -c1-200
JUNK=1 SEC=40 timeout 99 python3 -I covi.py gen expressions 940000 2>&1 | tail -1 | cut -c1-200
echo FINE

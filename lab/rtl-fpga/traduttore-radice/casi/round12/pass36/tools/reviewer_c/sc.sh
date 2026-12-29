#!/bin/bash
# sc.sh FILE TOP PARAM values...   times translate for different values of the parameter
f=$1; t=$2; p=$3; shift 3; source /tmp/rev_g36_c/env.sh; cd /tmp/rev_g36_c/c
for n in "$@"; do sed -E "/^module $t /s/(\b$p *= *)[0-9]+/\1$n/" $f > sc_${f%.*}_$n.sv; if [ -n "$CHK" ]; then python3 -I ../tools/tm.py ${TO:-95} python3 -I $FR/check.py sc_${f%.*}_$n.sv $t - | cut -c1-600; else python3 -I ../tools/tm.py ${TO:-95} python3 -I ../tools/tr.py sc_${f%.*}_$n.sv $t|cut -c1-700; fi; done

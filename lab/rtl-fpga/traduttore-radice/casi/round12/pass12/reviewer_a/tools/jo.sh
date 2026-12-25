#!/bin/bash
# j.sh NAME... : judge findings/NAME.sv, top NAME, clk=2 if there is a clk; with -O0 too
. /tmp/rev_g12p12_a/tools/env.sh; cd /tmp/rev_g12p12_a/findings/o
for n in "$@"; do c=-; o=; grep -q 'input[^;]*\bclk\b' $n.sv && o="clk=2"; printf '%s: ' $n; FRONT_PLAIN=${P-all} timeout 95 python3 -I $F/check.py $n.sv $n - $o 2>&1 | cut -c1-900 | tail -4; done

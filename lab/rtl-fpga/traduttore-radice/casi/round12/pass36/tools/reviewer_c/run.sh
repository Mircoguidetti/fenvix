#!/bin/bash
source /tmp/rev_g36_c/env.sh
for a in "$@"; do f=${a%%:*}; t=${a##*:}
FRONT_PLAIN=${FP:-all} python3 -I /tmp/rev_g36_c/tools/tm.py ${TO:-95} python3 -I check.py /tmp/rev_g36_c/c/$f $t ${RS:--} $CK 2>&1 | sed "s#/tmp/rev_g36_c/c/##g" | cut -c1-${W:-1500}; done

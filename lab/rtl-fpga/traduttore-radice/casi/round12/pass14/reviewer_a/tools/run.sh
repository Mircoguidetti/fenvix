#!/bin/bash
# run.sh DIR [clock] : judge every .sv of a folder, two at a time
. /tmp/rev_g14_a/tools/env.sh; cd $F
ls $1/*.sv | xargs -P2 -I{} bash -c 'f={}; s=$(date +%s); r=$(FRONT_PLAIN=all timeout 95 python3 -I check.py $f t - '"${2:-clk=2}"' 2>&1 | tail -1); echo "$(basename $f) [$(( $(date +%s)-s ))s] ${r:0:'"${W:-420}"'}"'

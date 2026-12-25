#!/bin/bash
source /tmp/rev_g15_c/env.sh; cd /tmp/rev_g15_c/old/lab/rtl-fpga/traduttore-radice/front; export FRONT_CACHE=/tmp/rev_g15_c/tmp/oldcache
printf '%s\n' "$@" | xargs -P2 -I{} sh -c 'r=$(timeout 95 python3 -I check.py {} t - ${CK:-clk=2} 2>&1 | tail -1 | cut -c1-${W:-700}); echo "## $(basename {}): $r"'

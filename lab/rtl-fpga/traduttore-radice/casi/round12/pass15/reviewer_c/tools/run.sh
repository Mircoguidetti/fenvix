#!/bin/bash
# judge every file given (top: module t, clock clk=2 or CK), 2 at a time
source /tmp/rev_g15_c/env.sh; cd $F
printf '%s\n' "$@" | xargs -P2 -I{} sh -c 'r=$(timeout 95 python3 -I check.py {} t - ${CK:-clk=2} 2>&1 | tail -1 | cut -c1-${W:-700}); echo "## $(basename {}): $r"'

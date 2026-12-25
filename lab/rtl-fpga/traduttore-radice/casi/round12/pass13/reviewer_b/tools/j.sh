#!/bin/bash
# judge each file (top = name of file), FRONT_PLAIN=all, two at once
. /tmp/rev_g13_b/tools/env.sh; export FRONT_PLAIN=all
one() { set -- $1; t=$(basename $1 .sv); s=$(date +%s); r=$(timeout 95 python3 -I check.py $(realpath $1) $t - ${CK:-clk=2} 2>&1 | tail -4 | cut -c1-${W:-700}); echo "== $t [$(( $(date +%s)-s ))s] $r"; }
export -f one; printf '%s\n' "$@" | xargs -P2 -I{} bash -c 'one {}'

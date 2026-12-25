# run.sh GROUPFILE : splits and judges all, 2 at a time
. /tmp/rev_g13_a/tools/env.sh
g=$(basename $1 .txt); d=/tmp/rev_g13_a/findings/$g
python3 -I /tmp/rev_g13_a/tools/split.py $1 $d > /tmp/rev_g13_a/tmp/$g.list
if [ -n "$OLD" ]; then cd /tmp/rev_g13_a/tmp/${OLD}repo/lab/rtl-fpga/traduttore-radice/front; else cd $F; fi
export FRONT_PLAIN=${P:-all}
xargs -P2 -L1 sh -c 'n=$0; s=$(date +%s); o=$(timeout 300 python3 -I check.py '$d'/$n.sv $n - "$@" 2>&1 | tail -3 | cut -c1-'${W:-420}'); e=$(date +%s); echo "== $n ($((e-s))s): $o"' < /tmp/rev_g13_a/tmp/$g.list

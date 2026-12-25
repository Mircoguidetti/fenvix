#!/bin/bash
# t.sh FILE...  judge each (top = file name)
source /home/claude/strumenti/ambiente.sh >/dev/null 2>&1; export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1 TMPDIR=/tmp/rev_g16_c/tmp FRONT_PLAIN=${FRONT_PLAIN-all}
cd /tmp/rev_g16_c/repo/lab/rtl-fpga/traduttore-radice/front_fixed
for f in "$@"; do b=$(basename $f .sv); echo "== $b"; timeout 100 python3 -I check.py $f $b ${R:--} ${C:-clk=2} 2>&1 | cut -c1-${W:-900} | sed "s#$f##"; done

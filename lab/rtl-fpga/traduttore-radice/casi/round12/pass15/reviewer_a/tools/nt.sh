. /tmp/rev_g15_a/tools/env.sh; cd /tmp/rev_g15_a/findings/${D}; for f in $(ls ${G:-*.sv}|sort -V); do timeout 60 python3 -I /tmp/rev_g15_a/tools/tm.py ${FR:-$FRONT} $f | cut -c1-${C:-260}; done

. /tmp/rev_g13_a/tools/env.sh; cd /tmp/rev_g13_a
for c in pe24 pe32; do F=$F timeout 900 python3 -I tools/tm.py findings/perf/$c.sv $c; F=/tmp/rev_g13_a/tmp/oldrepo/lab/rtl-fpga/traduttore-radice/front timeout 900 python3 -I tools/tm.py findings/perf/$c.sv $c | sed 's/^/OLD /'; done

. /tmp/rev_g13_a/tools/env.sh; cd /tmp/rev_g13_a
for N in 1000 2000 4000; do for d in $F /tmp/rev_g13_a/tmp/oldrepo/lab/rtl-fpga/traduttore-radice/front; do echo $d | grep -c oldrepo; F=$d timeout 900 python3 -I tools/tm.py findings/perf/reg$N.sv reg$N; done; done

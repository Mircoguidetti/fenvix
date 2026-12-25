. /tmp/rev_g13_a/tools/env.sh; cd /tmp/rev_g13_a
for k in gate arst mem div fn idx init tie cw; do for d in $F /tmp/rev_g13_a/tmp/oldrepo/lab/rtl-fpga/traduttore-radice/front; do echo -n "$(echo $d | grep -c oldrepo) "; F=$d timeout 400 python3 -I tools/tm.py findings/perf/s_${k}$1.sv s_${k}$1; done; done

. /tmp/rev_g12p12_c/tools/env.sh; export FRONT_PLAIN=all SECS=80; s=500001000
for k in $(seq 1 12); do for g in g_memw g_mid g_name; do timeout 98 python3 -I $R/tools/fz.py $g 200 $s 1; done; s=$((s+1000)); done

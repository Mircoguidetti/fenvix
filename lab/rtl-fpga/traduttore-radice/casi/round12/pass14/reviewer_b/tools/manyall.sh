source /tmp/rev_g14_b/tools/env.sh; ulimit -v 4000000
for k in g_lat chain clocks order structure rare mix init zero glat gclk gjump n_cpu n_mem g_mem ra_clk va xa pa_mix rb_a; do timeout 240 python3 -I /tmp/rev_g14_b/tools/many.py $k 736000000 12,24,48 2>&1 | tail -1 | cut -c1-300; done

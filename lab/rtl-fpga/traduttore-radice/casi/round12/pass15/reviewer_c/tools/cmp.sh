source /tmp/rev_g15_c/env.sh; cd /tmp/rev_g15_c; n=${N:-25}; s=867000000
for g in - gev glat gclk gmix order p_units p_mid p_wide w_int w_sub x_lane q_a rb_a va xb gc7 y_mem n_clk ra_clk; do
 python3 tools/dump.py old/lab/rtl-fpga/traduttore-radice/front tmp/old.jsonl $g $s $n & python3 tools/dump.py repo/lab/rtl-fpga/traduttore-radice/front tmp/new.jsonl $g $s $n; wait; done; echo END >> tmp/cmp.log

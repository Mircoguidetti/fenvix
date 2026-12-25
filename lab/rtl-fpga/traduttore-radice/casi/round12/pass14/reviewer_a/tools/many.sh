. /tmp/rev_g14_a/tools/env.sh; cd $F; s=701000000
for g in glat gclk ra_clk ra_own ra_two n_clk n_half gz gy2 rb_g rb_d q_h q_g x_lane rare init zero corners mix gc7 xb vd c_gt3 w_str w_sub b_gt p_table p_mid; do FRONT_PLAIN=all timeout 300 python3 -I fuzz.py 40 $s 0/1 1 $g | cut -c1-900; s=$((s+100)); done

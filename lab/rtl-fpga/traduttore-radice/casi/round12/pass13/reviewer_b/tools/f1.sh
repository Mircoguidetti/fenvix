. /tmp/rev_g13_b/tools/env.sh; export FRONT_PLAIN=all; for f in x1 y1 y4 y7 z2; do echo "$f | $(python3 -I check.py /tmp/rev_g13_b/findings/f1/$f.sv $f - clk=2 | cut -d' ' -f2- | cut -c1-250)"; done

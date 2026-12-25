. /tmp/rev_g14_a/tools/env.sh; cd $F
for f in $1/*.sv; do r=$(FRONT_PLAIN=all timeout 120 python3 -I check.py $f t rst_n clk=2 2>&1|tail -1); echo "$(basename $f) ${r#$f}"; done

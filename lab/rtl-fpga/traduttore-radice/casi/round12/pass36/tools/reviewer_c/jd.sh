source /tmp/rev_g36_c/env.sh
for f in "$@"; do FRONT_PLAIN=all python3 -I /tmp/rev_g36_c/tools/tm.py ${TO:-90} python3 -I check.py $f t - | sed 's#/tmp/rev_g36_c/c/f/##' | cut -c1-600; done

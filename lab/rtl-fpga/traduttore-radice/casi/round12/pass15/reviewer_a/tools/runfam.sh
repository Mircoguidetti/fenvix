for k in "$@"; do timeout 95 python3 -I /tmp/rev_g15_a/tools/fam.py 90 $k || echo "$k TIMEOUT"; done

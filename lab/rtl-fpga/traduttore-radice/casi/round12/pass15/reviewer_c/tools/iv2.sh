source /tmp/rev_g15_c/env.sh   # only the customer's Verilator, --public-flat-rw and -O0
for f in "$@"; do for o in "" "--public-flat-rw"; do d=$(mktemp -d); verilator --cc --exe --build -Wno-fatal $o --prefix Vt --top t -Mdir $d $f /tmp/rev_g15_c/tools/main2.cpp >$d/o 2>$d/e; echo "$(basename $f) [$o] $($d/Vt)"; rm -r $d; done; done

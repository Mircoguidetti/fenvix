source /tmp/rev_g15_c/env.sh
for f in "$@"; do echo "== $(basename $f)"; for o in "" "-O0" "-O3" "--public-flat-rw" "-fno-dfg"; do d=$(mktemp -d); verilator --cc --exe --build -Wno-fatal $o --prefix Vt --top t -Mdir $d $f /tmp/rev_g15_c/tools/main2.cpp >$d/o 2>$d/e || tail -3 $d/e; echo "[$o] $($d/Vt)"; rm -r $d; done; done

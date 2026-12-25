# iv.sh FILE TOP : output o after the first evaluation, clock never moved, in five versions of Verilator
for o in "" "-O0" "-O3" "--public-flat-rw" "-fno-dfg"; do d=$(mktemp -d); verilator --cc --exe --build -Wno-fatal $o --prefix Vtop --top $2 -Mdir $d $1 /tmp/rev_g14_c/tools/init_main.cpp >/dev/null 2>$d/e || tail -3 $d/e; echo "[$o] $($d/Vtop)"; rm -r $d; done

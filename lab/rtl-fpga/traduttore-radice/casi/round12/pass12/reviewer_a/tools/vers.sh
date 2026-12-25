#!/bin/bash
# vers.sh FILE.sv TOP MAIN.cpp : the C++ of Verilator alone, without code of the project
. /tmp/rev_g12p12_a/tools/env.sh; w=$(mktemp -d); for o in "" "-O0" "-O3" "--public-flat-rw" "-fno-dfg"; do rm -rf $w/o; $FNX_STRUMENTI/inst/bin/verilator --cc --exe --build --x-initial 0 --x-assign 0 --no-timing -Wno-fatal -Wno-lint -Wno-style $o --top-module $2 --prefix Vt -Mdir $w/o $(readlink -f $1) $(readlink -f $3) -o r >/dev/null 2>$w/e || head -3 $w/e; printf '%-18s ' "[$o]"; timeout 20 $w/o/r; done; rm -rf $w

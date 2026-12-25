# ver.sh FILE.sv TOP 'C++ statements on t' : runs four versions of Verilator with the same main
. /tmp/rev_g13_c/tools/env.sh
for o in "" -O0 -O3 --public-flat-rw; do d=$(mktemp -d); cat > $d/main.cpp <<C
#include "V$2.h"
#include <cstdio>
int main(){ V$2 t; $3 return 0;}
C
$FNX_STRUMENTI/inst/bin/verilator --cc --exe --build $o --x-initial 0 -Wno-fatal -Wno-lint -Wno-style --top-module $2 -Mdir $d $1 $d/main.cpp >$d/log 2>&1 && echo "[${o:-normal}] $($d/V$2)" || tail -3 $d/log; rm -rf $d; done

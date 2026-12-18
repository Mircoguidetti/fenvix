#!/bin/bash
# N4, prova A2: simula con Verilator le 3 varianti a 2 scritture (rf_2w4r_lvt, _lvt_array, _lvt_xor) contro un modello
# di riferimento (tb_equivalenza.sv). Prova di controllo: una variante rotta apposta (scrittura della rete persa) deve
# dare errori. Uso: bash equivalenza_a2.sh   (scrive risultati/a2-equivalenza.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=${A2EQ:-/tmp/a2eq}; V=${VERILATOR:-/home/claude/strumenti/inst/bin/verilator}
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
rm -rf $D; mkdir -p $D/ok $D/rotto
# ogni file ha il suo copia_1r1w: si rinomina per file, così stanno insieme nella stessa simulazione
for t in rf_2w4r_lvt rf_2w4r_lvt_array rf_2w4r_lvt_xor; do sed "s/copia_1r1w/c_$t/g" $QUI/$t.v > $D/ok/$t.v; done
cp $D/ok/*.v $D/rotto/; sed -i 's/if (wen) t1\[wan\] <= ~t0\[wan\];/if (wen \&\& wan[0]) t1[wan] <= ~t0[wan];/' $D/rotto/rf_2w4r_lvt_xor.v
grep -q 'wen && wan\[0\]' $D/rotto/rf_2w4r_lvt_xor.v
cat > $D/main.cpp <<'C'
#include "Vtb.h"
#include "verilated.h"
int main(int argc, char** argv) { Verilated::commandArgs(argc, argv); Vtb* t = new Vtb; t->clk = 0;
  while (!Verilated::gotFinish()) { t->clk = !t->clk; t->eval(); } delete t; return 0; }
C
{ $V --version
for k in ok rotto; do
  ( cd $D/$k && $V --cc --exe --build -O1 --x-initial 0 -Wno-fatal -Wno-lint --top-module tb $QUI/tb_equivalenza.sv \
      rf_2w4r_lvt.v rf_2w4r_lvt_array.v rf_2w4r_lvt_xor.v ../main.cpp -o Vtb > build.log 2>&1 )
  echo "# $k: $($D/$k/obj_dir/Vtb | grep cicli)"
done; } > $QUI/risultati/a2-equivalenza.txt
cat $QUI/risultati/a2-equivalenza.txt

#!/bin/bash
# N4, prova A2: simula con Verilator le 4 varianti a 2 scritture (rf_2w4r_lvt, _lvt_array, _lvt_xor, _lvt_xor_m8)
# contro un modello di riferimento (tb_equivalenza.sv). Prova di controllo: le varianti 2c e 2d rotte apposta (metà
# delle scritture della rete perse) devono dare errori. RAM64M8 si simula col modello di Yosys (share/xilinx/cells_sim.v).
# Uso: bash equivalenza_a2.sh   (scrive risultati/a2-equivalenza.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=${A2EQ:-/tmp/a2eq}; V=${VERILATOR:-/home/claude/strumenti/inst/bin/verilator}
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
rm -rf $D; mkdir -p $D/ok $D/rotto
# ogni file ha il suo copia_1r1w: si rinomina per file, così stanno insieme nella stessa simulazione
for t in rf_2w4r_lvt rf_2w4r_lvt_array rf_2w4r_lvt_xor rf_2w4r_lvt_xor_m8; do sed "s/copia_1r1w/c_$t/g" $QUI/$t.v > $D/ok/$t.v; done
cp $D/ok/*.v $D/rotto/; sed -i 's/if (wen) t1\[wan\] <= ~t0\[wan\];/if (wen \&\& wan[0]) t1[wan] <= ~t0[wan];/' $D/rotto/rf_2w4r_lvt_xor.v
grep -q 'wen && wan\[0\]' $D/rotto/rf_2w4r_lvt_xor.v
sed -i 's/\.WE(wen \&\& wan\[10:6\] == k)/.WE(wen \&\& wan[0] \&\& wan[10:6] == k)/' $D/rotto/rf_2w4r_lvt_xor_m8.v
grep -q 'wen && wan\[0\] && wan' $D/rotto/rf_2w4r_lvt_xor_m8.v
# modello di simulazione di RAM64M8 preso da Yosys
CS=$(ls ${YOSYS_VENV:-/home/claude/strumenti/venv-yosys}/lib/python3*/site-packages/yowasp_yosys/share/xilinx/cells_sim.v)
awk '/^module RAM64M8 /{p=1} p{print} p && /^endmodule/{exit}' $CS > $D/ram64m8_yosys.v; grep -q '^module RAM64M8' $D/ram64m8_yosys.v
cat > $D/main.cpp <<'C'
#include "Vtb.h"
#include "verilated.h"
int main(int argc, char** argv) { Verilated::commandArgs(argc, argv); Vtb* t = new Vtb; t->clk = 0;
  while (!Verilated::gotFinish()) { t->clk = !t->clk; t->eval(); } delete t; return 0; }
C
{ $V --version
for k in ok rotto; do
  ( cd $D/$k && $V --cc --exe --build -O1 --x-initial 0 -Wno-fatal -Wno-lint --top-module tb $QUI/tb_equivalenza.sv \
      rf_2w4r_lvt.v rf_2w4r_lvt_array.v rf_2w4r_lvt_xor.v rf_2w4r_lvt_xor_m8.v ../ram64m8_yosys.v ../main.cpp -o Vtb > build.log 2>&1 )
  echo "# $k: $($D/$k/obj_dir/Vtb | grep cicli)"
done; } > $QUI/risultati/a2-equivalenza.txt
cat $QUI/risultati/a2-equivalenza.txt

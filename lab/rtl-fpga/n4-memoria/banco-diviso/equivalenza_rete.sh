#!/bin/bash
# Simula rf_diviso_rete256_lutram con Verilator 5.054 contro il modello di tb_rete.sv; prova di controllo: la stessa
# variante con le scritture della rete perse quando wan[0] = 1 deve dare errori. Scrive risultati/rete-equivalenza.txt
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=${BDEQ:-/tmp/bdeq}; V=${VERILATOR:-/home/claude/strumenti/inst/bin/verilator}
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
rm -rf $D; mkdir -p $D/ok $D/rotto
cp $QUI/rf_diviso_rete256_lutram.v $D/ok/; cp $QUI/rf_diviso_rete256_lutram.v $D/rotto/
sed -i 's/copia_lr_256 #(8) cn0 (clk, wen,/copia_lr_256 #(8) cn0 (clk, wen \&\& !wan[0],/' $D/rotto/rf_diviso_rete256_lutram.v
grep -q 'wen && !wan\[0\]' $D/rotto/rf_diviso_rete256_lutram.v
cat > $D/main.cpp <<'C'
#include "Vtb.h"
#include "verilated.h"
int main(int argc, char** argv) { Verilated::commandArgs(argc, argv); Vtb* t = new Vtb; t->clk = 0;
  while (!Verilated::gotFinish()) { t->clk = !t->clk; t->eval(); } delete t; return 0; }
C
{ $V --version
for k in ok rotto; do
  ( cd $D/$k && $V --cc --exe --build -O1 --x-initial 0 -Wno-fatal -Wno-lint --top-module tb $QUI/tb_rete.sv \
      rf_diviso_rete256_lutram.v ../main.cpp -o Vtb > build.log 2>&1 )
  echo "# $k: $($D/$k/obj_dir/Vtb | grep cicli)"
done; } > $QUI/risultati/rete-equivalenza.txt
cat $QUI/risultati/rete-equivalenza.txt

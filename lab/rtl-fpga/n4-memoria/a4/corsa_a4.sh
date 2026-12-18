#!/bin/bash
# N4, prova A4: lr10 (Verilog di Parendi, BigRocket10x10CoreMeshConfig, commit 46cb8a7) con il banco di prova a
# 128 KiB (SIZE 16384, com'è) e a 64 KiB (SIZE 8192, SimTLRAM.sv r. 318), stesso programma mt-mm_32.hex.
# Opzioni di Verilator come il Makefile di Parendi per x86 (workloads/common/rules.mk e medium/rocket/Makefile),
# senza --debugi-V3EmitPoplarVertex (opzione del loro Verilator modificato, qui non serve), con Verilator 5.054.
# Uso: bash corsa_a4.sh s16384|s8192   (cartelle preparate in $A4, predefinito /tmp/a4; vedi prepara_a4.sh)
set -euo pipefail
v=$1; A4=${A4:-/tmp/a4}; S=${FNX_STRUMENTI:-/home/claude/strumenti}
P=${PARENDI:-/tmp/ext/parendi-paperspace-demo}/workloads
D=$A4/$v; cd $D
ls src/*.sv src/*.v > lista.f
ulimit -v 14000000
s=$(date +%s)
$S/inst/bin/verilator --cc --exe -O3 --x-assign 0 --top Main --stats --Mdir obj --threads 1 \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -URANDOMIZE_GARBAGE_ASSIGN -URANDOMIZE_MEM_INIT -Wno-WIDTH \
  -Wno-fatal $A4/VHarness.cpp -f lista.f > verilator.log 2>&1
m=$(date +%s); echo "verilator: $((m - s)) s"
make -C obj -f VMain.mk -j 4 > make.log 2>&1
c=$(date +%s); echo "compilazione C++: $((c - m)) s"
./obj/VMain +binary=$P/src/chipyard-common/bench/mt-mm/mt-mm_32.hex +max-cycles=1000000 > corsa.txt 2>&1 || true
e=$(date +%s); echo "corsa: $((e - c)) s"; cat corsa.txt

#!/bin/bash
# N4, prova A4: lr10 (Verilog di Parendi, BigRocket10x10CoreMeshConfig, commit 46cb8a7) con il banco di prova a
# 128 KiB (SIZE 16384, com'è) e a 64 KiB (SIZE 8192, SimTLRAM.sv r. 318), stesso programma mt-mm_32.hex.
# Opzioni di Verilator come il Makefile di Parendi per x86 (workloads/common/rules.mk e medium/rocket/Makefile),
# senza --debugi-V3EmitPoplarVertex (opzione del loro Verilator modificato, qui non serve), con Verilator 5.054.
# Il C++ si compila con -O0 (OPT_FAST/OPT_SLOW/OPT_GLOBAL): con -Os di Verilator un file chiede circa 80 s, con -O0
# 6 s (MISURATO su VMain___024root__300.cpp); cambia la velocità della corsa, non il suo risultato.
# Se obj/VMain.mk c'è già, Verilator non si rilancia.
# Uso: bash corsa_a4.sh s16384|s8192   (cartelle preparate da prepara_a4.sh in $A4, predefinito /tmp/a4)
set -euo pipefail
v=$1; A4=${A4:-/tmp/a4}; S=${FNX_STRUMENTI:-/home/claude/strumenti}
P=${PARENDI:-/tmp/ext/parendi-paperspace-demo}/workloads
D=$A4/$v; cd $D
ls src/*.sv src/*.v > lista.f
ulimit -v 12000000   # sotto l'80% dei 15 GB della macchina (CLAUDE.md)
s=$(date +%s)
[ -f obj/VMain.mk ] || $S/inst/bin/verilator --cc --exe -O3 --x-assign 0 --top Main --stats --Mdir obj --threads 1 \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -URANDOMIZE_GARBAGE_ASSIGN -URANDOMIZE_MEM_INIT -Wno-WIDTH \
  -Wno-fatal $A4/VHarness.cpp -f lista.f > verilator.log 2>&1
m=$(date +%s); echo "verilator: $((m - s)) s"
make -C obj -f VMain.mk -j ${JOBS:-2} OPT_FAST=-O0 OPT_SLOW=-O0 OPT_GLOBAL=-O0 >> make.log 2>&1
c=$(date +%s); echo "compilazione C++: $((c - m)) s"
./obj/VMain +binary=$P/src/chipyard-common/bench/mt-mm/mt-mm_32.hex +max-cycles=1000000 > corsa.txt 2>&1 || true
e=$(date +%s); echo "corsa: $((e - c)) s"; cat corsa.txt

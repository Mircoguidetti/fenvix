#!/bin/bash
# Size of the POWER processor A2O (openpower-cores/a2o), which the common reader refuses: it uses `byte` and `bit` as names, so it is read as plain Verilog, and its memories
# are blocks of the FPGA maker, which stay closed boxes (one cell each: the count is a minimum). Four of its parts, one at a time: their sum is compared with the threshold.
# Usage: bash a2o.sh > results/a2o.tsv   (needs YOSYS; downloads into $CHIPS/big/a2o)
set -euo pipefail
YOSYS=${YOSYS:-/home/claude/chips/tools/oss-cad-suite/bin/yosys}; REPO=${CHIPS:-/home/claude/chips}/big/a2o; COMMIT=397bed8ce3bc74425fdc8621e65ea06bcaa42ff5
if [ ! -d "$REPO/.git" ]; then git init -q "$REPO"; git -C "$REPO" fetch -q --depth 1 https://github.com/openpower-cores/a2o $COMMIT; git -C "$REPO" -c advice.detachedHead=false checkout -q $COMMIT; fi
[ "$(git -C "$REPO" rev-parse HEAD)" = $COMMIT ]
S=$REPO/rel/src/verilog; LOG=$(mktemp -d); ulimit -v 11000000; total=0
printf 'name\tgroup\tlogic_cells\n'
for part in rv fu iuq xu; do
  "$YOSYS" -p "read_verilog -lib +/xilinx/cells_sim.v +/xilinx/cells_xtra.v; read_verilog -defer -DSYNTHESIS -I$S/work -I$S/trilib $(echo "$S"/work/*.v "$S"/trilib/*.v); synth -top $part -run begin:fine; opt -fast -full; memory_map -rom-only; opt -full; techmap; opt -fast; abc -fast; opt -fast; memory_unpack; tee -o $LOG/$part.txt stat" > "$LOG/$part.log" 2>&1
  n=$(awk '$2 == "cells" && NF == 2 {n = $1} END {print n}' "$LOG/$part.txt"); total=$((total + n)); printf '%s\tpart\t%s\n' "$part" "$n"
done
printf 'a2o\t%s\t%s\n' "$([ $total -gt 150000 ] && echo large || echo 'not measured')" "$total"

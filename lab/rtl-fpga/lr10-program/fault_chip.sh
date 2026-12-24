#!/bin/bash
# R6, one operation of the chip changed before the compiler: in the 3x3, the comparison between ex_reg_pc of core 0 and the
# program counter it is checked against becomes "equal" instead of "different". Then compiler, model and compare.py as for the
# good chip. The comparison must stop at a cycle on a value: exit 0 only then, 1 if the traces are equal, 2 for anything else.
# Usage: bash fault_chip.sh CHIP.fnx WORDS.hex REFERENCE.txt OUT      (3x3 only; RUN_MODEL: the built run_model.cpp)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); chip=$1; words=$2; reference=$3; out=$4; mkdir -p "$out"
reg=$(awk '$1 == "reg" && $3 ~ /tile_prci_domain\/tile_reset_domain_tile\/core\/ex_reg_pc$/ {print $2}' "$chip")
awk -v r="$reg" '$3 == "ne" && ($5 == r || $6 == r) {n++; print "changed: " $0 > "/dev/stderr"; $3 = "eq"} {print} END {exit n != 1}' "$chip" > "$out/chip.fnx" \
  || { echo "the operation is not there exactly once"; exit 2; }
bash "$HERE/compile.sh" "$out/chip.fnx" "$out/all" 6x6 --tieni-stato-morto > "$out/compile.log" 2>&1 || { tail -5 "$out/compile.log"; exit 2; }
"${RUN_MODEL:-/tmp/lr10p/run_model}" "$out/all.fnxm" "$words" --cycles 5000 --threads 1 --trace "$out/trace.txt" || [ $? = 3 ] || { echo "the model stopped"; exit 2; }
said=$(python3 -I "$HERE/compare.py" "$out/trace.txt" "$reference" 2>&1) && code=0 || code=$?; echo "$said"
[ $code = 0 ] && { echo "NOT SEEN"; exit 1; }
[ $code = 1 ] && [[ $said == "DIFFERENT: cycle "*": model "* ]] || { echo "the comparison was not made"; exit 2; }
echo "SEEN"

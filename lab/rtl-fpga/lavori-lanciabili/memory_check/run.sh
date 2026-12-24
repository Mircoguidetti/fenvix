#!/bin/bash
# Where the two translators stop today with memories that do not start at 0. Needs lab/rtl-fpga/installa.sh.
# Usage: bash run.sh COMMIT > results.txt    (COMMIT: the version of traduttore-radice/front to try)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel); WORK=$(mktemp -d)
source /home/claude/strumenti/ambiente.sh; export PYTHONDONTWRITEBYTECODE=1
git -C "$ROOT" archive "$1" lab/rtl-fpga/traduttore-radice/front lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock | tar x -C "$WORK"
mkdir "$WORK/c"; cp "$HERE"/*.sv "$WORK/c/"; sed -i "s|\"img.hex\"|\"$HERE/img.hex\"|" "$WORK"/c/*.sv
echo "new translator at $1, old converter of the same commit"
for t in ram rom ramloop bigloop romfree ramfree; do
  echo "$t | new | $(cd "$WORK/lab/rtl-fpga/traduttore-radice/front" && python3 -I check.py "$WORK/c/$t.sv" "$t" - clk=2 2>&1 | tail -1 | sed "s|$WORK/c/||g")"
  echo "$t | old | $(cd "$WORK/c" && python3 -I "$WORK/lab/rtl-fpga/fase1/fnxir/converti.py" verilog --top "$t" "$t.sv" -o "$t.fnx" 2>&1 | head -1)"
done
(cd "$WORK/c" && python3 -I "$WORK/lab/rtl-fpga/fase1/fnxir/converti.py" verilog --top rom_reg rom_reg.sv -o rom_reg.fnx > /dev/null)
python3 -I "$HERE/early_reads.py" "$ROOT" "$WORK/c/rom_reg.fnx"
rm -r "$WORK"

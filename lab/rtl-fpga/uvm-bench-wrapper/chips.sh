#!/bin/bash
# The four copies of the 6-core chip. Usage: bash chips.sh NEW_WORK      (the chip has no license: outside the repository)
#   orig    the chip of the reference bench, as its prepare.sh makes it
#   zero    the same with the 6 wires that are z (tri-state) at 0: the wrapper is made from this one
#   fcount  the 7 faults of the bench chosen by an input, with the counter of the bench (fault_input.py)
#   fault   the same without the counter and with the 6 wires at 0: the wrapper with the faults is made from this one
source "$(dirname "$0")/common.sh"; mkdir "$1"; W=$(cd "$1" && pwd)
zero() { local n; n=$(grep -c "'bz;" "$1/src/DCache.sv"); [ "$n" = 6 ] || { echo "wires at z: $n, expected 6"; exit 1; }
  sed -i "s/'bz;/'h0;/" "$1/src/DCache.sv"; ! grep -rqE "'[bh]z" "$1/src" || { echo "another z in the chip"; exit 1; }; }
bash "$BENCH/prepare.sh" BigRocket3x3CoreMeshConfig "$W/orig"
cp -r "$W/orig" "$W/zero"; zero "$W/zero"
for f in fcount fault; do
  D=$W/$f; cp -r "$W/orig" "$D"; cp "$D/DigitalTop.before.sv" "$D/src/DigitalTop.sv"
  guard python3 -I "$HERE/fault_input.py" "$D/src" $([ $f = fault ] || echo counter)
  mv "$D/src/DigitalTop.sv" "$D/DigitalTop.before.sv"
  guard python3 -I "$BENCH/expose_tiles.py" "$D/DigitalTop.before.sv" "$D/src/DigitalTop.sv" "$D/tiles_connect.svh"
  guard python3 -I "$PINNED/lab/rtl-fpga/luce-giro4/rocket/involucro.py" "$D/src/DigitalTop.sv" > "$D/src/fnx_top.sv"
  # tb.sv of the bench is not changed: it includes this file inside the port list of the chip
  echo ".fault_sel(fnx_fault_pkg::sel[2:0])," >> "$D/tiles_connect.svh"
  printf 'package fnx_fault_pkg;\n  int sel = 0;\n  int nth = 20;\n  int hits = 0;\nendpackage\n' > "$D/fnx_fault_pkg.sv"
done
zero "$W/fault"
! grep -rniE '\bfnx_' "$W/fault/src" "$W/zero/src" | grep -v 'fnx-expose' | cut -d: -f1,2 || { echo "genera.py refuses these names"; exit 1; }
# the values that build.sh gives with -D, for genera.py, that has no -D: without them an assert of the chip stops the comparison
printf '`define PRINTF_COND 0\n`define STOP_COND 0\n`define ASSERT_VERBOSE_COND 0\n' > "$W/conditions.v"
guard python3 -I "$HERE/ports.py" "$W"/{orig,zero,fcount,fault}
guard python3 -I "$HERE/z_readers.py" "$W/orig/src"

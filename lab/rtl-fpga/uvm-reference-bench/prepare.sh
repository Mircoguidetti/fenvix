#!/bin/bash
# Prepares the chip under test. Usage: bash prepare.sh CONFIG DIR [faulty]
#   CONFIG: BigRocket3x3CoreMeshConfig (6 cores), BigRocket5x5CoreMeshConfig (22), BigRocket10x10CoreMeshConfig (lr10, 97).
# Steps: Parendi's Verilog at a fixed commit; asynchronous reset made synchronous, as lr10-fnxir/prepara.sh does for the
# engine; tileK_tl outputs (expose_tiles.py); FnxTop wrapper with one clock and one reset (luce-giro4 involucro.py, unchanged).
# The downloaded Verilog has no license: it stays in $DEMO and DIR, never in the repository.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); CFG=$1; OUT=$2
DEMO=${DEMO:-/home/claude/w/parendi}; C=46cb8a77c078a2ff19369894f2f8b80c55cd0037
G4=$HERE/../luce-giro4/rocket
[ -d "$DEMO" ] || git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"
[ "$(git -C "$DEMO" rev-parse HEAD)" = $C ] || git -C "$DEMO" checkout -q $C
V=$DEMO/workloads/src/rocket/$CFG
mkdir -p "$OUT/src"; rm -f "$OUT"/src/*
cp "$V"/*.sv "$V"/*top.mems.v "$OUT/src/"
# only the chip: the files of Parendi's own bench go away
rm -f "$OUT"/src/{TestHarness,ChipTop,SimTLMemGen,SimTLMemGen_1,SimTLRAM,SimTLRAM_1,SimRAMLoadHex,SimMMIOToHostSnooper}.sv "$OUT"/src/*_TestHarness_UNIQUIFIED.sv
n=$( (grep -l "posedge clock or posedge reset" "$OUT"/src/* || true) | wc -l)
sed -i 's/always @(posedge clock or posedge reset)/always @(posedge clock)/' "$OUT"/src/*
echo "$CFG: files with asynchronous reset made synchronous: $n"
[ "${3:-}" != faulty ] || python3 -I "$HERE/faults.py" "$OUT/src"
mv "$OUT/src/DigitalTop.sv" "$OUT/DigitalTop.before.sv"
python3 -I "$HERE/expose_tiles.py" "$OUT/DigitalTop.before.sv" "$OUT/src/DigitalTop.sv" "$OUT/tiles_connect.svh"
python3 -I "$G4/involucro.py" "$OUT/src/DigitalTop.sv" > "$OUT/src/fnx_top.sv"
cp "$G4/plusarg_stub.v" "$OUT/src/"
python3 -I -c "import sys; sys.dont_write_bytecode = True; sys.path.insert(0, '$HERE'); import tile_port; print(tile_port.gen_sv(), end='')" > "$OUT/tile_tl.svh"
grep -c '' "$OUT/tiles_connect.svh" > "$OUT/tiles.txt"

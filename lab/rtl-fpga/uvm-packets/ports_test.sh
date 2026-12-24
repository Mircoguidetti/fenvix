#!/bin/bash
# Builds and runs tb/ports_test.sv. Usage: bash ports_test.sh OUT_DIR
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; O=$(cd "$1" && pwd); BU=$HERE/../uvm-reference-bench
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
python3 -I "$HERE/rtl/gen_logic.py" 1 > "$O/pk_logic_n.sv"
python3 -I -c "import sys; sys.dont_write_bytecode = True; sys.path.insert(0, '$BU'); import tile_port; print(tile_port.gen_sv(), end='')" > "$O/tile_tl.svh"
verilator --binary --timing -j 2 -Mdir "$O/obj" --top-module ports_test -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH +incdir+"$O" \
  "$BU/uvm/bench_types.sv" "$HERE"/rtl/{pk_watch,pk_slave,pk_tile}.sv "$O/pk_logic_n.sv" "$HERE/tb/ports_test.sv" > "$O/build.log" 2>&1 || { grep -m9 Error "$O/build.log"; exit 1; }
"$O/obj/Vports_test"

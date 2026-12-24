#!/bin/bash
# Builds the bench for one prepared chip with Verilator 5.054 and UVM 2017-1.0. Usage: bash build.sh DIR [lint]
#   DIR prepared by prepare.sh. Result: DIR/obj/Vtb. "lint" only elaborates (used where the C++ would be too big).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); D=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
UVM=$FNX_STRUMENTI/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
MODE="--cc --exe --main --timing --output-groups 32 -Mdir $D/obj"; [ "${2:-}" != lint ] || MODE="--lint-only --timing"
PKG=; [ ! -f "$D/src/fnx_fault_pkg.sv" ] || PKG="+define+FAULTY_CHIP $D/src/fnx_fault_pkg.sv"
# --output-groups 32: many C++ files of middle size, so the compiler uses all the processors and less memory for each.
# -DPRINTF_COND/STOP_COND/ASSERT_VERBOSE_COND=0 and --x-assign 0 as in Parendi's Makefile; C++ at -O1 to build faster
time verilator $MODE -O3 --x-assign 0 --top-module tb -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH \
  +define+NTILES="$(cat "$D/tiles.txt")" -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 \
  +incdir+"$D" +incdir+"$HERE/uvm" $PKG "$UVM" "$HERE/uvm/bench_types.sv" "$HERE/uvm/bench_ifs.sv" "$HERE/uvm/bench_pkg.sv" \
  "$HERE/uvm/tb.sv" $(ls "$D"/src/*.sv "$D"/src/*.v | grep -v fnx_fault_pkg)
[ "${2:-}" != lint ] || exit 0
# make is started here and not by Verilator, which would keep its memory (gigabytes on a big chip) while the compiler runs
time make -s -C "$D/obj" -f Vtb.mk -j "${JOBS:-4}" OPT_FAST="${OPT:--O1}" OPT_SLOW=-O0 OPT_GLOBAL=-O1 Vtb

#!/bin/bash
# Builds a bench on a chip or on its wrapper. Usage: bash build.sh WORK CHIP chip|wrapper uvm|random NEW_OUT [more Verilator options]
#   CHIP: orig, zero, fcount, fault. Result: NEW_OUT/obj/Vtb. Same Verilator and compiler options as build.sh of the bench: only
#   the list of the chip's files changes, and the fingerprint is added. WRAPPER_DIR=folder: another wrapper of the
#   same chip; WRAPPER_SV=file: another text of the wrapper (defects.sh).
source "$(dirname "$0")/common.sh"; W=$(cd "$1" && pwd); C=$2; mkdir "$5"; O=$(cd "$5" && pwd); D=$W/$C; KIND=$3; TB=$4; shift 5
UVM=$FNX_STRUMENTI/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
F=(); [ ! -f "$D/fnx_fault_pkg.sv" ] || F=(+define+FAULTY_CHIP "$D/fnx_fault_pkg.sv")
if [ "$KIND" = chip ]; then CHIP=("$D"/src/*.sv "$D"/src/*.v)
else
  G=${WRAPPER_DIR:-$W/$C.wrapper}; python3 -I "$HERE/wrapper_hash.py" "$G" > "$O/wrapper.txt"
  g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$ENGINE" | cut -d' ' -f1)\"" "$ENGINE" -o "$O/libmotore.so"
  CHIP=("${WRAPPER_SV:-$G/guscio_FnxTop.sv}" "$G/guscio_FnxTop.cpp" "$G12/guscio_comune.cpp" "$G12/nomi.cpp"
    -CFLAGS "-I$G12" -CFLAGS -std=c++17 -LDFLAGS "-L$O -lmotore -Wl,-rpath,$O")
fi
if [ "$TB" = uvm ]; then
  B=(+define+NTILES="$(grep -c '^.tile' "$D/tiles_connect.svh")" +incdir+"$D" +incdir+"$BENCH/uvm" "${F[@]}" "$UVM"
     "$BENCH"/uvm/{bench_types,bench_ifs,bench_pkg,tb}.sv)
else B=("${F[@]}" "$HERE/random_tb.sv"); fi
verilator --cc --exe --main --timing --output-groups 32 -Mdir "$O/obj" -O3 --x-assign 0 --top-module tb -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 +incdir+"$D/ports" "$@" "${B[@]}" "${CHIP[@]}" "$HERE/fingerprint.sv" > "$O/build.log" 2>&1 \
  || { grep -E '^%Error' "$O/build.log" | cut -c1-300 | head | quote; exit 1; }
make -s -C "$O/obj" -f Vtb.mk -j "${JOBS:-4}" OPT_FAST=-O1 OPT_SLOW=-O0 OPT_GLOBAL=-O1 Vtb >> "$O/build.log" 2>&1 \
  || { grep -E 'error|undefined' "$O/build.log" | cut -c1-300 | head | quote; exit 1; }
# which copy of the chip this was, for compare.py and random_runs.sh
[ "$KIND" = wrapper ] || echo "chip $C sources $(cd "$D/src" && sha256sum -- * | sha256sum | cut -c1-16) program $(sha256sum "$O/obj/Vtb" | cut -c1-16)" > "$O/chip.txt"

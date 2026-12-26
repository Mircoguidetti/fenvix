#!/bin/bash
# uvm-attach/build.sh with the files of this folder. Builds the programs. Usage: bash build.sh engine OUT_DIR   ->  OUT_DIR/attach_engine
#                                 bash build.sh taps LOGIC_DIR TILES OUT_DIR  ->  OUT_DIR/taps_test    (LOGIC_DIR: OUT_DIR/logic of chip.sh)
#                                 bash build.sh uvm CHIP_DIR OUT_DIR  ->  OUT_DIR/obj/Vtb    (CHIP_DIR: OUT_DIR/chip of chip.sh)
#                                 bash build.sh sums LOGIC_DIR TILES OUT_DIR  ->  OUT_DIR/sum_test
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; UP=$BASE/uvm-packets; A=$BASE/uvm-attach; BU=$BASE/uvm-reference-bench/uvm; source "$FNX_STRUMENTI/ambiente.sh"
if [ "$1" = engine ]; then
  M=$(g++ -std=c++20 -M -I"$HERE" -I"$A" -I"$BASE" "$HERE/attach_engine.cpp" | grep -oE '[^ ]*fase3/modello/[^ ]*'); [ "$M" = "$BASE/fase3/modello/motore.cpp" ] || { echo "the engine model is not the fixed one: $M"; exit 1; }
  mkdir -p "$2"; g++ -std=c++20 -O2 -march=native -Wall -Wno-unused-function -I"$HERE" -I"$A" -I"$BASE" "$HERE/attach_engine.cpp" -rdynamic -ldl -pthread -o "$2/attach_engine"; exit
fi
if [ "$1" = sums ]; then
  L=$(cd "$2" && pwd); NT=$3; mkdir -p "$4"; O=$(cd "$4" && pwd)
  for ((k = 0; k < NT; k++)); do echo ".tile$k(t$k),"; done > "$O/logic_connect.svh"; for ((k = 0; k < NT; k++)); do echo "bench_types::tile_tl_t t$k;"; done > "$O/tiles.svh"
  verilator --cc --exe --build --vpi --public-flat-rw --x-initial 0 --x-assign 0 --no-timing -j "${JOBS:-4}" -Mdir "$O/obj" --top-module sum_top -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH +define+NTILES="$NT" +incdir+"$O" \
    "$L/bench_types.sv" "$UP/rtl/pk_watch.sv" "$HERE"/rtl/pk_{ring_sum,slave,tile}.sv "$L/pk_logic_$NT.sv" "$HERE/sum_top.sv" "$HERE/sum_test.cpp" "$A/shadow.cpp" "$UP/tb/pk_host.cpp" \
    -CFLAGS "-I$HERE -I$A -std=c++20 -O2 -DNTILES=$NT -DTOP=Vsum_top -DTOP_NAME=\\\"sum_top\\\" -DTOP_H=\\\"Vsum_top.h\\\"" -o ../sum_test; exit
fi
if [ "$1" = taps ]; then
  L=$(cd "$2" && pwd); NT=$3; mkdir -p "$4"; O=$(cd "$4" && pwd)
  # taps_test.cpp as it is, with pk_attach.cpp of this folder; its registers are random, so the sums cannot be equal and are not compared
  sed -e "s|#include \"pk_attach.cpp\"|#include \"$HERE/pk_attach.cpp\"|" -e 's|A.checks = false;|A.checks = false; A.ring_sums = false;|' "$A/taps_test.cpp" > "$O/taps_test.cpp"
  [ "$(grep -cE "uvm-ring-sum/pk_attach|ring_sums = false" "$O/taps_test.cpp")" = 2 ]
  for ((k = 0; k < NT; k++)); do echo ".tile$k(t[$k]),"; done > "$O/logic_connect.svh"
  verilator --cc --exe --build --vpi --public-flat-rw --x-initial 0 --x-assign 0 --no-timing -j "${JOBS:-4}" -Mdir "$O/obj" --top-module taps_top -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH +define+NTILES="$NT" +incdir+"$O" +incdir+"$BU" \
    "$L/bench_types.sv" "$UP/rtl/pk_watch.sv" "$HERE"/rtl/pk_{ring_sum,slave,tile}.sv "$L/pk_logic_$NT.sv" "$UP"/tb/pk_{types,sim,taps}.sv "$A/taps_top.sv" "$O/taps_test.cpp" "$A/shadow.cpp" "$UP/tb/pk_host.cpp" \
    -CFLAGS "-I$HERE -I$A -std=c++20 -O1 -DNTILES=$NT -DTOP=Vtaps_top -DTOP_NAME=\\\"taps_top\\\" -DTOP_H=\\\"Vtaps_top.h\\\"" -o ../taps_test; exit
fi
D=$(cd "$2" && pwd); NT=$(cat "$D/tiles.txt"); mkdir -p "$3"; O=$(cd "$3" && pwd); UVM=$FNX_STRUMENTI/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
verilator --cc --exe --main --timing --output-groups 8 -Mdir "$O/obj" -O3 --x-assign 0 --top-module tb -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH -Wno-MULTIDRIVEN -Wno-BLKANDNBLK \
  +define+NTILES="$NT" +incdir+"$D" +incdir+"$BU" +incdir+"$UP/uvm" "$UVM" "$BU"/bench_{types,ifs,pkg}.sv "$UP"/tb/pk_{types,sim}.sv "$UP/uvm/pk_pkg.sv" "$HERE/tb_attach.sv" "$UP/tb/pk_host.cpp" "$HERE/pk_attach.cpp" \
  -CFLAGS "-I$HERE -I$A -std=c++20"
make -s -C "$O/obj" -f Vtb.mk -j "${JOBS:-4}" OPT_FAST=-O2 OPT_SLOW=-O1 OPT_GLOBAL=-O2 Vtb

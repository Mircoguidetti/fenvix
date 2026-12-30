#!/bin/bash
# Builds trip on simulated boards. Usage: AWS_FPGA=<aws-fpga at c0671419> bash sim/build.sh <folder>; prints the program. Verilator 5.054 on the PATH.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); OUT=${1:?folder}; AWS=$(bash "$HERE/../../fase3a/banco/prendi_aws.sh" "${AWS_FPGA:-/home/claude/ext/aws-fpga}")
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "Verilator 5.054 wanted" >&2; exit 1;; esac
mkdir -p "$OUT"; D=$AWS/hdk/cl/examples/cl_dram_hbm_dma/design; L=$AWS/hdk/common/lib; VR=$(verilator --getenv VERILATOR_ROOT)
[ -f "$OUT/obj/Vcl_tst__ALL.a" ] || verilator --cc --build -j 4 -O3 -CFLAGS -O2 -Wno-fatal -Wno-lint -Wno-style --top-module cl_tst +define+NO_XILINX_XPM_RAM -Mdir "$OUT/obj" \
  "$D/cl_tst.sv" "$L/flop_fifo.sv" "$L/bram_2rw.sv" "$L/bram_1w1r.sv" > "$OUT/verilator.log" 2>&1 || { tail -30 "$OUT/verilator.log" >&2; exit 1; }
gcc -O2 -Wall -Wextra -Werror -std=c11 -c "$HERE/../${TRIP_C:-trip.c}" -o "$OUT/trip.o" -I"$HERE/.."
g++ -O2 -Wall -Wextra -Werror -std=c++17 -I"$OUT/obj" -isystem "$VR/include" -isystem "$VR/include/vltstd" -c "$HERE/boards_sim.cpp" -o "$OUT/sim.o"
[ -f "$OUT/v.o" ] || { g++ -O2 -std=c++17 -w -I"$VR/include" -c "$VR/include/verilated.cpp" -o "$OUT/v.o"; g++ -O2 -std=c++17 -w -I"$VR/include" -c "$VR/include/verilated_threads.cpp" -o "$OUT/vt.o"; }
g++ "$OUT/trip.o" "$OUT/sim.o" "$OUT/obj/Vcl_tst__ALL.a" "$OUT/v.o" "$OUT/vt.o" -lpthread -o "$OUT/trip"
echo "$OUT/trip"

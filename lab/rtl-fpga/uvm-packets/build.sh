#!/bin/bash
# Builds one bench. Usage: bash build.sh KIND CHIP_DIR OUT_DIR [TILES]
#   CHIP_DIR  a chip prepared by uvm-reference-bench/prepare.sh        TILES  cores with a transactor (default: all)
#   KIND  both    real chip, packets or today's bench (+PACKETS=1 or 0), can record
#         today   replay of a recording, today's bench exactly as it is in uvm-reference-bench (list of operations added)
#         fixed   replay, today's bench corrected so that it sleeps while nothing happens on the ports
#         packets replay, packets and UVM        logic  replay, synthesizable half without UVM        base  replay alone
#         uvm     UVM alone, fed with the packets written by a run with +TRACE
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); BU=$HERE/../uvm-reference-bench/uvm
KIND=$1; D=$(cd "$2" && pwd); mkdir -p "$3"; O=$(cd "$3" && pwd); NT=$(cat "$D/tiles.txt"); PT=${4:-$NT}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
UVM=$FNX_STRUMENTI/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
python3 -I "$HERE/rtl/gen_logic.py" "$PT" > "$O/pk_logic_n.sv"
for ((k = 0; k < PT; k++)); do echo ".tile$k(tile_tl[$k]),"; done > "$O/logic_connect.svh"
RTL="$HERE/rtl/pk_watch.sv $HERE/rtl/pk_slave.sv $HERE/rtl/pk_tile.sv $O/pk_logic_n.sv"
TYPES="$BU/bench_types.sv"; BENCH="$BU/bench_ifs.sv $BU/bench_pkg.sv"
HOST="$HERE/tb/pk_types.sv $HERE/tb/pk_sim.sv"
if [ "$KIND" = both ]; then
  CHIP=$(ls "$D"/src/*.sv "$D"/src/*.v | grep -v fnx_fault_pkg)
  [ ! -f "$D/src/fnx_fault_pkg.sv" ] || CHIP="+define+FAULTY_CHIP $D/src/fnx_fault_pkg.sv $CHIP"
else
  python3 -I "$HERE/tb/gen_replay.py" "$NT" > "$O/replay_top.sv"; CHIP="$O/replay_top.sv $HERE/tb/pk_timer.sv"
fi
case $KIND in
  both)    F="+define+PK_BOTH +define+PK_UVM $UVM $TYPES $BENCH $HOST $HERE/uvm/pk_pkg.sv $RTL $CHIP $HERE/tb/pk_taps.sv $HERE/tb/tb_pk.sv $HERE/tb/pk_record.sv";;
  packets) F="+define+PK_UVM $UVM $TYPES $BENCH $HOST $HERE/uvm/pk_pkg.sv $RTL $CHIP $HERE/tb/pk_taps.sv $HERE/tb/tb_pk.sv";;
  logic)   F="+define+PK_LOGIC $TYPES $HOST $RTL $CHIP $HERE/tb/pk_taps.sv $HERE/tb/tb_pk.sv";;
  uvm)     F="$UVM $TYPES $BENCH $HOST $HERE/uvm/pk_pkg.sv $HERE/tb/tb_uvm.sv";;
  base)    F="+define+PK_BASE $TYPES $CHIP $HERE/tb/tb_pk.sv";;
  today)   F="$UVM $TYPES $BENCH $HERE/uvm/pk_log_pkg.sv $BU/tb.sv $CHIP";;
  fixed)   F="+define+PK_UVM $UVM $TYPES $BENCH $HERE/uvm/pk_fixed_pkg.sv $CHIP $HERE/tb/tb_fixed.sv";;
  *) echo "unknown kind $KIND"; exit 2;;
esac
CPP="$HERE/tb/replay.cpp"; [ "$KIND" != uvm ] || CPP=; case $KIND in both|packets|logic|uvm) CPP="$CPP $HERE/tb/pk_host.cpp";; esac
# chip flags as in uvm-reference-bench/build.sh; the C++ at -O1 for the real chip (as there), -O2 for the replays, which are measured
verilator --cc --exe --main --timing --output-groups $([ "$KIND" = both ] && echo 32 || echo 8) -Mdir "$O/obj" -O3 --x-assign 0 --top-module tb \
  -Wno-fatal -Wno-lint -Wno-style -Wno-WIDTH -Wno-MULTIDRIVEN -Wno-BLKANDNBLK +define+NTILES="$NT" +define+PK_TILES="$PT" \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 +incdir+"$O" +incdir+"$D" +incdir+"$BU" +incdir+"$HERE/uvm" $F $CPP
OPT=$([ "$KIND" = both ] && echo -O1 || echo -O2)
make -s -C "$O/obj" -f Vtb.mk -j "${JOBS:-4}" OPT_FAST="$OPT" OPT_SLOW=$([ "$KIND" = both ] && echo -O0 || echo -O1) OPT_GLOBAL="$OPT" Vtb

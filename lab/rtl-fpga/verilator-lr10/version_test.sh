#!/bin/bash
# How much of the double comes from the version of Verilator? Same sources, same options of the paper (-O3 --x-assign 0), same g++ -Os, same threads and CPUs:
# only Verilator changes, 5.006 (the paper) against 5.054 (ours). Whole runs, one at a time, in alternated order. It speaks of this computer only.
# Usage: CHIP=3x3|lr10 THREADS=n PAIRS=n OLD=<folder of the 5.006 source, already built> VERILATOR=<5.054> bash version_test.sh [build] [run]
#   needs $FROM/sources.f, left by "CHIP=... bash bench.sh prepare"; results of 25/12/2026 in results/verilator-5006-5054.txt
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); CHIP=${CHIP:-3x3}; N=${THREADS:-2}; FROM=${FROM:-/tmp/verilator-lr10/$CHIP}; W=${WORK:-/tmp/v5006/$CHIP}
HEX=${PARENDI:-/tmp/ext/parendi-paperspace-demo}/workloads/src/chipyard-common/bench/mt-mm/mt-mm_32.hex
OPTIONS="--cc --exe --top Main --stats -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -URANDOMIZE_GARBAGE_ASSIGN -URANDOMIZE_MEM_INIT -Wno-WIDTH -Wno-fatal -O3 --x-assign 0"
mkdir -p "$W"; cd "$W"
build() { local v d; for v in 5006 5054; do d=$W/m$v-$N; [ ! -x "$d/VMain" ] || continue
  ( ulimit -v 12000000
    if [ $v = 5006 ]; then export VERILATOR_ROOT=$OLD; VERILATOR=$OLD/bin/verilator; else unset VERILATOR_ROOT; fi
    "$VERILATOR" $OPTIONS --threads "$N" --Mdir "$d" "$HERE/harness.cpp" -f "$FROM/sources.f" ) > "$d.log" 2>&1
  make -C "$d" -f VMain.mk -j 4 CXX=g++ LINK=g++ OPT_FAST=-Os OPT_GLOBAL=-Os VMain > "$d.make" 2>&1; done; }
run() { local i v order out line; echo "$CHIP, $N threads, $(lscpu | sed -n 's/^Model name: *//p'), load before $(cut -d' ' -f1-3 /proc/loadavg)"
  for ((i = 1; i <= ${PAIRS:-4}; i++)); do order="5006 5054"; ((i % 2)) || order="5054 5006"
    for v in $order; do
      out=$(FNX_THREADS=$N VERILATOR_NUMA_STRATEGY=none taskset -c "$(seq -s, 0 $((N - 1)))" "$W/m$v-$N/VMain" "+binary=$HEX" +max-cycles=1000000 2>&1) || { echo "ERROR $v: exit code $?"; exit 1; }
      line=$(awk '/^TIMED/ {c = $3} /^N4A4/ {sub(/^N4A4 /, ""); p = $0} END {print "CYCLES=" c "; PRINTS=\"" p "\""}' <<<"$out")
      grep -qF "$line" "$HERE/bench.sh" || { echo "ERROR $v: not the expected result: $line"; exit 1; }   # last cycle and fingerprints of bench.sh
      echo "$v $(awk '/^TIMED/ {print $7}' <<<"$out") kHz, cycle and fingerprints right"; done; done; }
for s in "${@:-run}"; do $s; done

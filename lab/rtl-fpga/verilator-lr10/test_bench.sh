#!/bin/bash
# bench.sh with a fake Verilator, a fake numactl and a fake llvm-profdata: the whole pipeline in seconds, then one fault at a time. Free.
# make, choose.py/awk and the check of sources and program are the real ones.
# Needs the clone of parendi-paperspace-demo at the pinned commit (PARENDI). Usage: bash test_bench.sh [case ...]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export PARENDI=${PARENDI:-/tmp/ext/parendi-paperspace-demo}
wrong() { touch "$T/bad"; }
T=$(mktemp -d /tmp/verilator-bench.XXXX); trap 'rm -rf "$T"' EXIT; F=$T/fake
bash "$HERE/fake_tools.sh" "$F"; export PATH=$F:$PATH
go() { # $1 case, $2 faults ("folder which-run what" or "folder verilate|compile|stale", separated by ;), then stages
  W=$T/$1; export FAULTS=$W.faults; tr ';' '\n' <<<"$2" | sed 's/^ *//' > "$FAULTS"; shift 2
  CHIP=3x3 WORK=$W VERILATOR=$F/verilator THREADS="${THREADS-28 20 16 24 12}" RUN_MAX=${RUN_MAX:-60} VJOBS=${VJOBS:-1} CONSOLE=/dev/null bash "$HERE/bench.sh" "$@" > "$W.out" 2>&1; }
want() { grep -qF -- "$1" "$W/lines.txt" || { echo "WRONG ($(basename "$W")): missing: $1"; wrong; }; }
never() { ! grep -qF -- "$1" "$W/lines.txt" || { echo "WRONG ($(basename "$W")): there is: $1"; wrong; }; }
count() { local g; g=$(grep -c "^RUN|$1" "$W/results.txt"); [ "$g" = "$2" ] || { echo "WRONG ($(basename "$W")): $g runs of $1, not $2"; wrong; }; }
how() { grep -qF -- "$2" "$W/m/$1/how" || { echo "WRONG ($(basename "$W")): $1 compiled with: $(cat "$W/m/$1/how")"; wrong; }; }

# --- the cases, one function each
case_good() {
go good ""; never ERROR; count scan 10; count select 12; count options 12; count control 1; count final 5
want "FNX|NUMBER|13.6500 kHz|full-pgo|20|pinned"; want "NO_PROFILES|guide 20 pinned 10.5000"; want "PAPER|paper 20 pinned 8.4000"; want "MISSING|nothing"; want "UNSTEADY|nothing"; want "REFERENCE|13.6500 kHz"; grep -qx pinned "$W/m/ccgen-20/place" "$W/m/profgen-20/place" || { echo "WRONG: trial runs not pinned"; wrong; }
how paper-20 "g++ -Os | "; how guide-20 "-O3 -march=native | -static"; how guide-gcc-20 "g++ -O3 -march=native | -static"; how full-pgo-20 "-fprofile-use=$W/m/cc-20.profdata | -static"
grep -- '-20 ' "$W.faults.commands" | grep -qF -- "--Mdir $W/m/paper-20 -O3 --x-assign 0 " || { echo "WRONG: options of paper"; wrong; }
grep -qF -- "--no-assert $W/m/profgen-20/profile.vlt" "$W.faults.commands" || { echo "WRONG: thread-pgo without its profile"; wrong; }
grep -v -- '--threads' "$W.faults.commands" && { echo "WRONG: a Verilator without --threads"; wrong; }
}
case_group() { # Verilators in groups of three: same models, same number; the one that fails stops nobody
VJOBS=3 go group "guide-16 verilate"; want "ERROR|verilate|guide-16"; count scan 8; want "NUMBER|13.6500 kHz|full-pgo|20|pinned"
}
case_print() {
go print "guide-20 1 print"; want "guide|20|pinned|10.5000|37.0910|wrong|fingerprints differ"; count "select|guide|20" 0; want "NUMBER|13.1300 kHz|full-pgo|16|pinned"
}
case_cycle() {
go cycle "guide-20 2 cycle"; want "wrong|last cycle is not 389456"; count "select|guide|20" 0; want "|pinned|median of 5"
}
case_crash() {
go crash "guide-20 1 crash"; want "wrong|exit code"; count "select|guide|20" 0; want "NUMBER|13.1300"
}
case_slow() {
RUN_MAX=8 go slow "guide-20 1 hang"; want "guide|20|pinned|0|0|late|stopped after 8 s"; want "ERROR|run|guide with 20 threads, pinned: stopped"
want "NUMBER|13.1300 kHz|full-pgo|16|pinned"; want "at least\"|guide-20-pinned"; count "select|guide|20|auto" 3
}
case_slow_auto() { # only the slow placement is out, not the build
RUN_MAX=8 go slow_auto "guide-20 2 hang"; want "guide|20|auto|0|0|late"; want "NUMBER|13.6500 kHz|full-pgo|20|pinned"; want "at least\"|guide-20-auto"
}
case_killed() { # killed at once is a crash, not a run out of time
go killed "guide-20 1 kill"; want "guide|20|pinned|0|0|wrong|exit code 137"; count "select|guide|20" 0
}
case_verilate() {
go verilate "guide-20 verilate"; want "ERROR|verilate|guide-20|rc=1|%Error: fake"; count "scan|guide|20" 0; want "NUMBER|13.1300"
}
case_compile() {
go compile "guide-20 compile"; want "ERROR|compile|guide-20|error: fake"; count "scan|guide|20" 0; want "NUMBER|13.1300"; want "ERROR|run|guide-20 not built"; want "at least\"|guide-20-pinned guide-20-auto"; never "ERROR|stage"
}
case_stale() {
go stale "thread-pgo-20 stale"; want "rc=profile-out-of-date"; count "options|thread-pgo" 0; want "full-pgo starts from guide"; want "at least\"|thread-pgo"; want "NUMBER|13.6500"
}
case_trial() {
go trial "ccgen-20 1 cycle"; want "ERROR|trial|ccgen-20 did not end"; want "ERROR|options|no compiler profile"; want "NUMBER|11.5500 kHz|thread-pgo"; want "at least\"|full-pgo"
}
case_last() {
go last "full-pgo-20 6 print"; count "final|full-pgo" 3; count "final|thread-pgo" 5; want "NUMBER|11.5500 kHz|thread-pgo"
}
case_twice() {
go twice "full-pgo-20 6 print; thread-pgo-20 6 print"; count final 6; want "NUMBER|none|"; want "REFERENCE|10.5000"
}
case_nothing() {
go nothing "guide-28 all print; guide-20 all print; guide-16 all print; guide-24 all print; guide-12 all print"; count select 0; want "ERROR|options|no valid run"; want "ERROR|final|no valid"; never "NUMBER|1"
}
case_stop() { # a stage stopped by the time limit of on_machine.sh: the run under it stops too
go stop "" prepare build; echo "guide-28 all hang" > "$FAULTS"
CHIP=3x3 WORK=$W VERILATOR=$F/verilator THREADS=28 CONSOLE=/dev/null timeout -k 5 2 bash "$HERE/bench.sh" scan > "$W.out" 2>&1; rc=$?
[ $rc = 124 ] || { echo "WRONG (stop): rc $rc"; wrong; }
( export VERILATOR=$F/verilator; CHIP=3x3 WORK=$W THREADS=28 CONSOLE=/dev/null bash "$HERE/bench.sh" report ); want "NUMBER|none"; want "at least\"|paper guide-gcc thread-pgo full-pgo control guide-28-pinned guide-28-auto guide-20-pinned"
sleep 1; pgrep -af "$W/m/guide-28" && { echo "WRONG (stop): a run goes on"; wrong; }
count scan 0
}
case_sources() { # wrong sources, wrong program: nothing starts
sed 's/PROGRAM_SHA=0/PROGRAM_SHA=1/' "$HERE/bench.sh" > "$T/other.sh"; cp "$HERE"/choose.* "$T/"
MEMORY_SV="$HERE/../n4-memoria/a4/SimRAMLoadHex.sv" CHIP=3x3 WORK=$T/program VERILATOR=$F/verilator THREADS=2 CONSOLE=/dev/null bash "$T/other.sh" > /dev/null 2>&1 && { echo "WRONG (program): accepted"; wrong; }
W=$T/program; want "the program is not the expected one"; never verilated
MEMORY_SV=$HERE/harness.cpp CHIP=3x3 WORK=$T/sources VERILATOR=$F/verilator THREADS=2 CONSOLE=/dev/null bash "$HERE/bench.sh" > /dev/null 2>&1 && { echo "WRONG (sources): accepted"; wrong; }
W=$T/sources; want "the sources of the chip are not the expected ones"; never verilated
}
[ $# -gt 0 ] || set -- good group print cycle crash slow slow_auto killed verilate compile stale trial last twice nothing stop sources
i=0; for c in "$@"; do ( "case_$c" ) & i=$((i+1)); [ $((i % 4)) = 0 ] && wait; done; wait
[ ! -e "$T/bad" ] && echo "bench: all the cases hold" || { echo "bench: SOMETHING IS WRONG"; exit 1; }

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
main_lines() { grep -v '^FNX|ALLCORES|' "$1"; }   # what the measurement of before says
never() { ! grep -qF -- "$1" "$W/lines.txt" || { echo "WRONG ($(basename "$W")): there is: $1"; wrong; }; }
count() { local g; g=$(grep -c "^RUN|$1" "$W/results.txt"); [ "$g" = "$2" ] || { echo "WRONG ($(basename "$W")): $g runs of $1, not $2"; wrong; }; }
pairs() { local g; g=$(grep -c "^PAIR|[1-5]|$1|" "$W/allcores.txt"); [ "$g" = "$2" ] || { echo "WRONG ($(basename "$W")): $g runs of $1 in the pairs, not $2"; wrong; }; }
how() { grep -qF -- "$2" "$W/m/$1/how" || { echo "WRONG ($(basename "$W")): $1 compiled with: $(cat "$W/m/$1/how")"; wrong; }; }

# --- the cases, one function each
case_good() {
go good ""; never ERROR; count scan 10; count select 12; count options 12; count control 1; count final 5
want "FNX|NUMBER|13.6500 kHz|full-pgo|20|pinned"; want "NO_PROFILES|guide 20 pinned 10.5000"; want "PAPER|paper 20 pinned 8.4000"; want "MISSING|nothing"; want "UNSTEADY|nothing"; want "FNX|REFERENCE|13.6500 kHz"; pairs full-pgo 10; pairs guide 10; want "ALLCORES|MISSING|nothing"; grep -q "^RUN.*allcores" "$W/results.txt" && { echo "WRONG: new runs among the old ones"; wrong; }; grep -qx pinned "$W/m/ccgen-20/place" "$W/m/profgen-20/place" || { echo "WRONG: trial runs not pinned"; wrong; }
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
go twice "full-pgo-20 6 print; thread-pgo-20 6 print"; count final 6; want "NUMBER|none|"; want "FNX|REFERENCE|10.5000"; want "ALLCORES|ERROR|not started: the measurement above has no number"; want "ALLCORES|MISSING|everything"; [ ! -s "$W/allcores.txt" ] || { echo "WRONG (twice): pairs without a number"; wrong; }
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
case_allcores() { # the lines of the measurement are the same with and without the new stage, whatever happens in it; only its own lines say what is missing
local before w=$T/allcores s name fault want_ x; go allcores "" prepare build scan select options final; before=$(main_lines "$W/lines.txt"); s=$(sha256sum < "$W/results.txt")
[ "$(grep -cE '^FNX\|(NUMBER|REFERENCE|NO_PROFILES|PAPER|UNSTEADY|MISSING)\|' <<<"$before")" = 6 ] || { echo "WRONG (allcores): the six lines are not there"; wrong; }
again() { # $1 faults, then VAR=value ...: the new stage alone, from the same measurement
  W=$w; echo "$1" | tr ';' '\n' | sed 's/^ *//' > "$W.faults"; shift; rm -f "$W/m"/*/count; grep -v ALLCORES "$W/lines.txt" > "$W/l"; mv "$W/l" "$W/lines.txt"
  env FAULTS="$W.faults" CHIP=3x3 WORK="$W" VERILATOR="$F/verilator" RUN_MAX=8 CONSOLE=/dev/null "$@" bash "${BENCH:-$HERE/bench.sh}" allcores > "$W.out" 2>&1
  [ "$(main_lines "$W/lines.txt")" = "$before" ] && [ "$(sha256sum < "$W/results.txt")" = "$s" ] \
    && [ "$(python3 -I "$HERE/choose.py" report "$W/results.txt" | sed 's/^/FNX|/')" = "$(tail -6 <<<"$before")" ]; }
same() { again "$@" || { echo "WRONG (allcores): the measurement of before has changed with: $*"; wrong; }; }
same ""; pairs full-pgo 10; pairs guide 10; want "ALLCORES|MISSING|nothing"; never "ALLCORES|ERROR"
want "ALLCORES|RATIO|full-pgo-20-pinned|1.050 1.050 1.050 1.050 1.050|median +5.0%|CHANGES"; want "ALLCORES|REFERENCE|14.3325 kHz"
[ "$(awk -F'|' '$3 == "guide" {printf "%s", $6}' "$w/allcores.txt")" = ABBAABBAAB ] || { echo "WRONG (allcores): order of the runs"; wrong; }
[ "$(cut -d'|' -f3 "$w/allcores.txt" | grep -v 20 | uniq | tr '\n' ' ')" = "full-pgo guide " ] || { echo "WRONG (allcores): the configuration of the number is not the first"; wrong; }
# the counter of the fake starts from zero: run 1 = A of pair 1, 2 = B of pair 1, 3 = B of pair 2, 4 = A of pair 2
same "full-pgo-20 3 print"; want "B|14.3325|16.1405|wrong|fingerprints differ"; pairs full-pgo 3; pairs guide 10; want "ALLCORES|CHECK|full-pgo-20-pinned"; want "ALLCORES|MISSING|full-pgo-20-pinned"; want "ALLCORES|REFERENCE|13.6500"
same "full-pgo-20 4 print"; pairs full-pgo 4; want "ALLCORES|CHECK|full-pgo-20-pinned"; pairs guide 10
same "guide-20 2 cycle"; want "last cycle is not 231334"; want "ALLCORES|MISSING|guide-20-pinned"; want "ALLCORES|REFERENCE|14.3325"
same "guide-20 1 crash; full-pgo-20 1 kill"; want "ALLCORES|MISSING|full-pgo-20-pinned guide-20-pinned"; pairs guide 1; pairs full-pgo 1
same "full-pgo-20 9 hang" RUN_MAX=3; want "late|stopped after 3 s"; pairs full-pgo 9; want "NO ANSWER: 4 whole pairs of 5"; want "ALLCORES|REFERENCE|14.3325"; never "CHECK"
same "" ALL_PROGRAM=/nothing; want "ALLCORES|ERROR|not started: the program is missing"; want "ALLCORES|MISSING|everything"; pairs guide 0
same "" ALL_PROGRAM="$PARENDI/workloads/src/chipyard-common/bench/mt-mm/mt-mm_32.hex"; want "not the expected one"; pairs guide 0
# a pair needs 46 s at the speed of "full-pgo" and 60 s at that of "guide": with 55 s left only the first starts; with 20 s none
same "" ALL_END=$(( $(date +%s) + 55 )); pairs full-pgo 10; pairs guide 0; want "ALLCORES|ERROR|time|pair 1 of guide-20-pinned needs 60 s"; want "ALLCORES|MISSING|guide-20-pinned"
same "" ALL_END=$(( $(date +%s) + 20 )); pairs full-pgo 0; want "needs 46 s"; want "ALLCORES|MISSING|full-pgo-20-pinned guide-20-pinned"
same "" ALL_END=$(( $(date +%s) + 49 )); pairs full-pgo 0; want "needs 46 s"   # 46 s and 10% more do not fit in 49 s
# with an estimate of one second for the first pair: the second one is judged from what the first really took; and a run stops when the time is over
sed 's:c / k / 1000 + 1:1:' "$HERE/bench.sh" > "$T/quick.sh"; cp "$HERE"/{choose,allcores}.* "$HERE"/*.hex "$HERE/harness.cpp" "$T/"; BENCH=$T/quick.sh
export MEMORY_SV=$HERE/../n4-memoria/a4/SimRAMLoadHex.sv
same "full-pgo-20 2 slow" ALL_END=$(( $(date +%s) + 12 )); pairs full-pgo 2; want "ALLCORES|ERROR|time|pair 2 of full-pgo-20-pinned needs"
same "full-pgo-20 2 hang" RUN_MAX=60 ALL_END=$(( $(date +%s) + 6 )); pairs full-pgo 2; grep -qE "[|]late[|]stopped after [1-6] s" "$W/allcores.txt" || { echo "WRONG (allcores): a run goes on after the end"; wrong; }; BENCH=
# planted faults: new runs written with the old ones, and an expected fingerprint changed: the checks above must see them
cp "$w/results.txt" "$T/keep"
sed 's/^  line="PAIR|$1|$2|$3|$4|$5|/  line="RUN|final|$2|$3|$4|/; s/echo "$line" >> "$ALL_RESULTS"; all_say/echo "$line" >> "$RESULTS"; all_say/' "$HERE/bench.sh" > "$T/mixed.sh"
cmp -s "$T/mixed.sh" "$HERE/bench.sh" && { echo "WRONG: fault not planted"; wrong; }
BENCH=$T/mixed.sh again "" && { echo "WRONG (allcores): new runs among the old ones, not seen"; wrong; }; cp "$T/keep" "$w/results.txt"
sed 's/557d70bdd8e26dec/557d70bdd8e26ded/' "$HERE/bench.sh" > "$T/print.sh"; BENCH=$T/print.sh same ""; want "fingerprints differ"; want "ALLCORES|MISSING|full-pgo-20-pinned guide-20-pinned"
}
case_one() { # the winner has no profiles: five pairs, not ten
go one "full-pgo-20 compile; thread-pgo-20 compile"; want "NUMBER|10.5000 kHz|guide|20|pinned"; pairs guide 10; [ "$(grep -c '^PLAN' "$W/allcores.txt")" = 1 ] || { echo "WRONG (one): two plans"; wrong; }; want "ALLCORES|MISSING|nothing"
}
case_sources() { # wrong sources, wrong program: nothing starts
sed 's/PROGRAM_SHA=0/PROGRAM_SHA=1/' "$HERE/bench.sh" > "$T/other.sh"; cp "$HERE"/choose.* "$T/"
MEMORY_SV="$HERE/../n4-memoria/a4/SimRAMLoadHex.sv" CHIP=3x3 WORK=$T/program VERILATOR=$F/verilator THREADS=2 CONSOLE=/dev/null bash "$T/other.sh" > /dev/null 2>&1 && { echo "WRONG (program): accepted"; wrong; }
W=$T/program; want "the program is not the expected one"; never verilated
MEMORY_SV=$HERE/harness.cpp CHIP=3x3 WORK=$T/sources VERILATOR=$F/verilator THREADS=2 CONSOLE=/dev/null bash "$HERE/bench.sh" > /dev/null 2>&1 && { echo "WRONG (sources): accepted"; wrong; }
W=$T/sources; want "the sources of the chip are not the expected ones"; never verilated
}
[ $# -gt 0 ] || set -- good group print cycle crash slow slow_auto killed verilate compile stale trial last twice nothing stop allcores one sources
i=0; for c in "$@"; do ( "case_$c" ) & i=$((i+1)); [ $((i % 4)) = 0 ] && wait; done; wait
[ ! -e "$T/bad" ] && echo "bench: all the cases hold" || { echo "bench: SOMETHING IS WRONG"; exit 1; }

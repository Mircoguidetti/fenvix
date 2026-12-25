#!/bin/bash
# Speed of Verilator on lr10, with the rules fixed in docs/rtl-fpga/verilator-lr10/PIANO.md. The same file runs here (free
# trial with few threads, or on the small 3x3 chip) and on the rented server: only the lists and the limits change.
#
# Usage: bash bench.sh [stage ...]     stages, in this order (default: all):
#   prepare   sources of the chip, checked by fingerprint
#   build     configuration "guide" for every number of threads: the Verilators together (VJOBS), the compilers one after the other
#   scan      one run of each number of threads x placement
#   select    three more runs of the four fastest: fixes threads and placement
#   options   the other configurations with those threads and that placement, three runs each, and one control run
#   final     five new runs of the fastest configuration: their median is the number; then the report
#   allcores  after the report: the program where every core works, in pairs with the usual one (PIANO-97-CORE.md). It never touches what is above:
#             its runs are in allcores.txt, its lines start with FNX|ALLCORES, its errors are not "ERROR" lines of the measurement
#   report    only the report, if "final" was stopped
# Each stage reads what the previous ones left in $WORK, so a stage can be stopped by a time limit and the next still works.
# No timed run ever overlaps a build: everything here is sequential, except the jobs inside a build.
#
# Environment (defaults in brackets):
#   WORK      working folder, outside the repository [/tmp/verilator-lr10/$CHIP]
#   CHIP      lr10 or 3x3 [lr10]
#   THREADS   numbers of threads, most promising first, because the time may end [28 32 24 20 16 48 12 8; 64 is the third with 64 real cores]
#   JOBS      parallel C++ jobs [number of CPUs];  VJOBS  Verilators at the same time in "build" [one every 10 GB of memory]
#   VERILATOR [verilator];  PARENDI  clone of parendi-paperspace-demo at the pinned commit
#   RUN_MAX   seconds allowed to one run [900];  VMEM_KB  memory limit of each build process [none]
#   ALL_END   second (date +%s) when "allcores" must have finished: a pair that does not fit does not start [none]
#   ALL_PROGRAM  the program where every core works [all-cores-97.hex or all-cores-6.hex, beside this file]
#   CLANG_EXTRA  extra flags for clang [none]
#   FNX_LINES file where the FNX| lines go [$WORK/lines.txt];  CONSOLE  second place for them [/dev/stdout]
set -uo pipefail
export LC_ALL=C
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CHIP=${CHIP:-lr10}; WORK=${WORK:-/tmp/verilator-lr10/$CHIP}; JOBS=${JOBS:-$(nproc)}; VJOBS=${VJOBS:-$(awk '/^MemTotal/ {n = int($2 / 10e6); print (n > 1 ? n : 1)}' /proc/meminfo)}
VERILATOR=${VERILATOR:-verilator}; RUN_MAX=${RUN_MAX:-900}; CLANG_EXTRA=${CLANG_EXTRA:-}
MEMORY_SV=${MEMORY_SV:-$HERE/../n4-memoria/a4/SimRAMLoadHex.sv}   # memory of prova A4: same circuit, plus fingerprints
mkdir -p "$WORK/m" "$WORK/out"
WORK=$(cd "$WORK" && pwd)
FNX_LINES=${FNX_LINES:-$WORK/lines.txt}; CONSOLE=${CONSOLE:-/dev/stdout}; RESULTS=$WORK/results.txt; touch "$RESULTS"
PARENDI=${PARENDI:-/tmp/ext/parendi-paperspace-demo}
PARENDI_COMMIT=46cb8a77c078a2ff19369894f2f8b80c55cd0037

# --- the only place of program, last cycle and fingerprints ---------------------------------------------------------
PROGRAM=workloads/src/chipyard-common/bench/mt-mm/mt-mm_32.hex
case $CHIP in
  # expected: cycle of "Test passed", then the N4A4 line of n4-memoria/a4/risultati/corsa-s8192.txt
  lr10) CONFIG=BigRocket10x10CoreMeshConfig; SOURCES_SHA=faf54e0e096f577a77abfa115ae7d2dfa7cffa0700fcf389d668906974ce1fe1
        CYCLES=451524; PRINTS="SIZE 8192 max_addr 4935 letture 2312 scritture 24 ultimo_ciclo_scrittura 430699 impronta_scritture 599429b53407891f impronta_64KiB 400aef3865d9d447"
        # lr10-all-cores/results/expected.txt
        ALL_NAME=all-cores-97.hex; ALL_SHA=58509c84324843f077b8398141e5ffbe835c5898e6aea2952e6a0423ba3cdf53; ALL_CYCLES=491403
        ALL_PRINTS="SIZE 8192 max_addr 7943 letture 9360 scritture 3584 ultimo_ciclo_scrittura 490890 impronta_scritture f3afe447eaedd000 impronta_64KiB bdb5fa17a8b3710f";;
  # expected: measured here with one thread and the options of the paper (results/3x3-reference.txt)
  3x3)  CONFIG=BigRocket3x3CoreMeshConfig; SOURCES_SHA=e0d9a170a79acb2d433e29b741ec47ee2e88d8ca161dad788af384038707ca22
        CYCLES=389456; PRINTS="SIZE 8192 max_addr 4935 letture 2328 scritture 80 ultimo_ciclo_scrittura 377725 impronta_scritture 8b7017ce210b3f79 impronta_64KiB d0c0852f3046718b"
        # lr10-all-cores/results/3x3-checks.txt (2 laps, 512 repetitions)
        ALL_NAME=all-cores-6.hex; ALL_SHA=75acc4a90ab84641eac2918cd2a02cad7a610fe707040071e4a959e29e2a5b41; ALL_CYCLES=231334
        ALL_PRINTS="SIZE 8192 max_addr 8159 letture 12016 scritture 5416 ultimo_ciclo_scrittura 230521 impronta_scritture 9e19329c6fc59880 impronta_64KiB 557d70bdd8e26dec";;
  *) echo "unknown CHIP $CHIP"; exit 2;;
esac
PROGRAM_SHA=0cc13ba3d268326b722dd73db8b498cf4dc7d05b9e691e36b5c857550d5dd2d4

exec 3>> "$CONSOLE"   # its own descriptor: lines written inside $(...) must not end up in the answer
say() { echo "FNX|$*" | cut -c1-300 | tee -a "$FNX_LINES" >&3; }
now() { date +%s; }

# --- configurations -------------------------------------------------------------------------------------------------
COMMON="--cc --exe --top Main --stats -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -URANDOMIZE_GARBAGE_ASSIGN -URANDOMIZE_MEM_INIT -Wno-WIDTH -Wno-fatal"
PAPER="-O3 --x-assign 0"                                            # Parendi's Makefile
GUIDE="-O3 --x-assign fast --x-initial fast --no-assert"            # Verilator guide, "Benchmarking & Optimization"
FAST="-O3 -march=native"

verilate() { # $1 folder, $2 threads, rest: options. Leaves the C++ in the folder
  local d=$1 n=$2 t; shift 2; t=$(now)
  rm -rf "$d"; mkdir -p "$d"
  ( [ -n "${VMEM_KB:-}" ] && ulimit -v "$VMEM_KB"
    "$VERILATOR" $COMMON --threads "$n" --Mdir "$d" "$@" "$HERE/harness.cpp" -f "$WORK/sources.f" ) > "$d.verilate.log" 2>&1
  local rc=$?
  # a profile that does not match is only a warning for Verilator: here it is an error
  grep -q 'PROFOUTOFDATE' "$d.verilate.log" && rc=profile-out-of-date
  [ "$rc" = 0 ] || { say "ERROR|verilate|$(basename "$d")|rc=$rc|$(grep -m1 -E '%Error|PROFOUTOFDATE' "$d.verilate.log" | cut -c1-120)"; return 1; }
  say "verilated|$(basename "$d")|$(( $(now) - t ))s|$(grep -o 'allocated [0-9.]* MB' "$d.verilate.log")"; }

compile() { # $1 folder, $2 compiler, $3 optimization, $4 linker flags
  local t; t=$(now)
  ( [ -n "${VMEM_KB:-}" ] && ulimit -v "$VMEM_KB"
    make -C "$1" -f VMain.mk -j "$JOBS" CXX="$2" LINK="$2" OPT_FAST="$3" OPT_GLOBAL="$3" USER_LDFLAGS="$4" VMain ) > "$1.make.log" 2>&1 \
    || { say "ERROR|compile|$(basename "$1")|$(grep -m1 -iE 'error' "$1.make.log" | cut -c1-120)"; return 1; }
  find "$1" -name '*.o' -delete; rm -f "$1"/*.a "$1"/*.gch "$1"/*.pch   # about 1 GB per model, not needed any more
  say "compiled|$(basename "$1")|$(( $(now) - t ))s"; }

CLANG="clang++ $CLANG_EXTRA"
copy_model() { rm -rf "$2"; mkdir -p "$2"; cp "$1"/*.cpp "$1"/*.h "$1"/*.mk "$2"/; }   # the C++ only

# --- one run --------------------------------------------------------------------------------------------------------
cpus() { # first $1 CPUs: one per real core, then the twins
  lscpu -p=CPU,CORE,SOCKET | grep -v '^#' | sort -t, -k3,3n -k2,2n -k1,1n \
    | awk -F, -v n="$1" '!(($3","$2) in seen) {seen[$3","$2] = 1; a[++i] = $1; next} {b[++j] = $1}
        END {for (k = 1; k <= j; k++) a[++i] = b[k]; for (k = 1; k <= n && k <= i; k++) printf "%s%s", (k > 1 ? "," : ""), a[k]}'; }

placement() { # $1 pinned|auto, $2 threads: what goes before the program
  # with 64 threads on 64 cores numactl restricts nothing: Verilator's own placement is switched off by name
  [ "$1" != pinned ] || echo "env VERILATOR_NUMA_STRATEGY=none numactl -C $(cpus "$2")"; }

measure() { # $1 output file, $2 configuration, $3 threads, $4 placement, $5 program, $6 last cycle, $7 fingerprints, $8 seconds allowed. Sets khz sec win ok why
  local f=$1 bin="$WORK/m/$2-$3/VMain" CYCLES=$6 PRINTS=$7 RUN_MAX=$8 place rc t
  ok=wrong why=""; place=$(placement "$4" "$3"); t=$(now)
  # --foreground: the run stays in the group of this script, so the time limit of a stage stops it too (it would go on beside the next stage)
  FNX_THREADS=$3 timeout --foreground -k 10 "$RUN_MAX" $place "$bin" "+binary=$5" +max-cycles=1000000 > "$f" 2>&1; rc=$?
  read -r khz sec <<<"$(awk '/^TIMED/ {print $7, $5}' "$f")"
  win=$(awk '/^WINDOW/ {v = $3; if (!n++) {a = lo = hi = v} if (v < lo) lo = v; if (v > hi) hi = v} END {if (n) printf "first=%s min=%s max=%s", a, lo, hi}' "$f")
  # too slow is not a wrong result: it says something about this placement, not about the build
  if [ $rc = 124 ] || { [ $rc = 137 ] && [ $(( $(now) - t )) -ge "$RUN_MAX" ]; }; then ok=late; why="stopped after $RUN_MAX s"
  elif [ $rc != 0 ]; then why="exit code $rc"
  elif ! grep -qE "^@ *$CYCLES: Test passed" "$f" || ! grep -q "^TIMED cycles $CYCLES " "$f"; then why="last cycle is not $CYCLES"
  elif ! grep -qF "N4A4 $PRINTS" "$f"; then why="fingerprints differ"
  else ok=ok; fi; }

run() { # $1 stage, $2 configuration, $3 threads, $4 placement (pinned|auto)
  local f="$WORK/out/$1-$2-$3-$4-$(grep -c "^RUN|$1|$2|$3|$4|" "$RESULTS").txt" ok why khz sec win
  [ -x "$WORK/m/$2-$3/VMain" ] || { say "ERROR|run|$2-$3 not built"; return 1; }
  measure "$f" "$2" "$3" "$4" "$PARENDI/$PROGRAM" "$CYCLES" "$PRINTS" "$RUN_MAX"
  local line="RUN|$1|$2|$3|$4|${khz:-0}|${sec:-0}|$ok|${why:-$win}"
  echo "$line" >> "$RESULTS"; say "$line"
  [ $ok = ok ] || { say "ERROR|run|$2 with $3 threads, $4: $why"; return 1; }; }
runs() { local i; for ((i = 0; i < $1; i++)); do run "${@:2}" || break; done; }   # $1 times; after a bad run the others would change nothing

choose() { # $1 question; the rule is written twice (choose.py, choose.awk) and the answers must be equal
  local a b; a=$(python3 -I "$HERE/choose.py" "$1" "$RESULTS"); b=$(awk -v question="$1" -f "$HERE/choose.awk" "$RESULTS")
  [ "$a" = "$b" ] || say "ERROR|choose|$1|the two ways differ: python '$(tr '\n' ';' <<<"$a")' awk '$(tr '\n' ';' <<<"$b")'"
  echo "$a"; }

# --- stages ---------------------------------------------------------------------------------------------------------
prepare() {
  [ "$(git -C "$PARENDI" rev-parse HEAD 2>/dev/null)" = $PARENDI_COMMIT ] || { say "ERROR|prepare|Parendi's repository is not at $PARENDI_COMMIT"; return 1; }
  local v=$PARENDI/workloads/src; rm -rf "$WORK/src"; mkdir -p "$WORK/src"
  cp "$v/rocket/$CONFIG"/*.sv "$v/rocket/$CONFIG"/*.v "$v/chipyard-common/Main.sv" "$WORK/src/"
  cp "$MEMORY_SV" "$WORK/src/SimRAMLoadHex.sv"
  sed -i 's/^    \.SIZE(16384),$/    .SIZE(8192),/' "$WORK/src/SimTLRAM.sv"   # 64 KiB, as in prepara_a4.sh
  local sha; sha=$(cat "$WORK"/src/* | sha256sum | cut -d' ' -f1)
  [ "$sha" = $SOURCES_SHA ] || { say "ERROR|prepare|the sources of the chip are not the expected ones ($sha)"; return 1; }
  sha=$(sha256sum "$PARENDI/$PROGRAM" | cut -d' ' -f1)
  [ "$sha" = $PROGRAM_SHA ] || { say "ERROR|prepare|the program is not the expected one ($sha)"; return 1; }
  ls "$WORK"/src/*.sv "$WORK"/src/*.v > "$WORK/sources.f"
  # what the scan must measure: the report compares it with what has been measured
  local n p; for n in $(threads); do for p in pinned auto; do grep -qx "PLAN|guide|$n|$p" "$RESULTS" || echo "PLAN|guide|$n|$p" >> "$RESULTS"; done; done
  say "machine|$(lscpu | sed -n 's/^Model name: *//p' | head -1)|$(nproc) cpu|$(cores) cores|$(lscpu | sed -n 's/^L3 cache: *//p')|$(free -g | awk '/^Mem:/ {print $2}') GB|$(lscpu | sed -n 's/^NUMA node(s): *//p') numa"
  say "tools|$("$VERILATOR" --version | cut -c1-40)|$(g++ --version | head -1 | cut -c1-60)|$(clang++ --version | head -1 | cut -c1-50)|$(uname -r)"
  say "prepared|$CHIP|$(wc -l < "$WORK/sources.f") files|sources and program as expected"; }

cores() { lscpu -p=CORE,SOCKET | grep -v '^#' | sort -u | wc -l; }
threads() { if [ -n "${THREADS:-}" ]; then echo "$THREADS"; else echo "28 32 $([ "$(cores)" -ge 64 ] && echo '64 ')24 20 16 48 12 8"; fi; }

build() { local n k pid group all; read -ra all <<<"$(threads)"
  for ((k = 0; k < ${#all[@]}; k += VJOBS)); do   # a group of Verilators starts together; each model is compiled as soon as it is ready
    group=("${all[@]:k:VJOBS}"); pid=()
    for n in "${group[@]}"; do verilate "$WORK/m/guide-$n" "$n" $GUIDE & pid+=($!); done
    for n in "${group[@]}"; do wait "${pid[0]}" && compile "$WORK/m/guide-$n" "$CLANG" "$FAST" -static; pid=("${pid[@]:1}"); done
  done; }

scan() { local n p
  for n in $(threads); do for p in pinned auto; do run scan guide "$n" $p; done; done; return 0; }

select_() { local c n p
  while read -r c n p _; do [ -z "${n:-}" ] || runs 3 select "$c" "$n" "$p"; done <<<"$(choose top4)"
  say "chosen|threads and placement|$(choose winner-select)"; }

options() { local c n p base m=$WORK/m
  read -r c n p _ <<<"$(choose winner-select)"; [ -n "${n:-}" ] || { say "ERROR|options|no valid run to start from"; return 1; }
  verilate "$m/paper-$n" "$n" $PAPER & [ "$VJOBS" -gt 1 ] || wait; verilate "$m/profgen-$n" "$n" $GUIDE --prof-pgo & wait
  compile "$m/paper-$n" g++ -Os "" && runs 3 options paper "$n" "$p"
  copy_model "$m/guide-$n" "$m/guide-gcc-$n" && compile "$m/guide-gcc-$n" g++ "$FAST" -static && runs 3 options guide-gcc "$n" "$p"
  # threads balanced on a trial run
  if compile "$m/profgen-$n" "$CLANG" "$FAST" -static && train "$m/profgen-$n" "$n" "$p" && [ -s "$m/profgen-$n/profile.vlt" ]; then
    verilate "$m/thread-pgo-$n" "$n" $GUIDE "$m/profgen-$n/profile.vlt" && compile "$m/thread-pgo-$n" "$CLANG" "$FAST" -static \
      && runs 3 options thread-pgo "$n" "$p"
  else say "ERROR|options|no thread profile"; fi
  # compiler profile on the faster of the two
  base=$(choose winner-clang | cut -d' ' -f1)
  copy_model "$m/$base-$n" "$m/ccgen-$n"
  if compile "$m/ccgen-$n" "$CLANG" "$FAST -fprofile-generate" "-static -fprofile-generate" && train "$m/ccgen-$n" "$n" "$p" \
     && llvm-profdata merge -output "$m/cc-$n.profdata" "$m/ccgen-$n"/*.profraw > "$m/cc-$n.log" 2>&1 && [ -s "$m/cc-$n.profdata" ]; then
    copy_model "$m/$base-$n" "$m/full-pgo-$n"; say "full-pgo starts from $base"
    compile "$m/full-pgo-$n" "$CLANG" "$FAST -fprofile-use=$m/cc-$n.profdata" -static && runs 3 options full-pgo "$n" "$p"
  else say "ERROR|options|no compiler profile"; fi
  # the first configuration once more: if the machine has slowed down since the selection, the report sees it
  run control "$c" "$n" "$p"; return 0; }

train() { # trial run that leaves the profiles in the folder of the model; not timed
  local place; place=$(placement "$3" "$2")
  ( cd "$1" && FNX_THREADS=$2 LLVM_PROFILE_FILE="$1/run.profraw" timeout --foreground -k 10 $((RUN_MAX * 3)) $place ./VMain "+binary=$PARENDI/$PROGRAM" +max-cycles=1000000 > trial.txt 2>&1 ) \
    && grep -q "^TIMED cycles $CYCLES " "$1/trial.txt" || { say "ERROR|trial|$(basename "$1") did not end at cycle $CYCLES"; return 1; }
  say "trial|$(basename "$1")|$(awk '/^TIMED/ {print $5}' "$1/trial.txt")s"; }

report() { choose report | while read -r line; do say "$line"; done; }
final() { local c n p again
  for again in 1 2; do   # a wrong result in the final runs eliminates the configuration: the next one takes its place, once
    read -r c n p _ <<<"$(choose winner-all)"; [ -n "${n:-}" ] || { say "ERROR|final|no valid configuration"; break; }
    runs 5 final "$c" "$n" "$p"
    [ "$(choose winner-all | cut -d' ' -f1-3)" = "$c $n $p" ] && break
  done
  report; }

# --- the stage with every core at work (PIANO-97-CORE.md) -------------------------------------------------------------
all_say() { say "ALLCORES|$*"; }
all_left() { if [ -n "${ALL_END:-}" ]; then echo $((ALL_END - $(now))); else echo 999999; fi; }   # seconds

all_run() { # $1 pair, $2 configuration, $3 threads, $4 placement, $5 A (the usual program) or B (every core works)
  local ok why khz sec win max program=$PARENDI/$PROGRAM cycles=$CYCLES prints=$PRINTS line
  [ "$5" = A ] || { program=$ALL_PROGRAM; cycles=$ALL_CYCLES; prints=$ALL_PRINTS; }
  max=$(all_left); [ "$max" -le "$RUN_MAX" ] || max=$RUN_MAX; [ "$max" -gt 0 ] || max=1
  measure "$WORK/out/allcores-$2-$3-$4-$1$5.txt" "$2" "$3" "$4" "$program" "$cycles" "$prints" "$max"
  line="PAIR|$1|$2|$3|$4|$5|${khz:-0}|${sec:-0}|$ok|${why:-$win}"
  echo "$line" >> "$ALL_RESULTS"; all_say "$line"; [ $ok = ok ]; }

all_pairs() { # $1 configuration, $2 threads, $3 placement, $4 its speed in kHz
  local i t need x; need=$(awk -v c=$((CYCLES + ALL_CYCLES)) -v k="$4" 'BEGIN {printf "%d", c / k / 1000 + 1}')   # seconds of a pair
  for i in 1 2 3 4 5; do
    [ $((need * 11 / 10)) -le "$(all_left)" ] || { all_say "ERROR|time|pair $i of $1-$2-$3 needs $need s, $(all_left) s left: not started"; return 1; }
    t=$(now)
    for x in $([ $((i % 2)) = 1 ] && echo A B || echo B A); do
      all_run "$i" "$1" "$2" "$3" "$x" || { all_say "ERROR|run|$1-$2-$3 stops at pair $i, program $x"; return 1; }; done
    need=$(( $(now) - t + 1 ))
  done; }

allcores() {
  local ALL_RESULTS=$WORK/allcores.txt ALL_PROGRAM=${ALL_PROGRAM:-$HERE/$ALL_NAME} main c n p k second reference a b line; : > "$ALL_RESULTS"
  main=$(python3 -I "$HERE/choose.py" report "$RESULTS")          # only read: the answer was given by "final"
  IFS='|' read -r _ k c n p _ <<<"$(grep '^NUMBER|[0-9]' <<<"$main")"
  if [ -z "${p:-}" ]; then all_say "ERROR|not started: the measurement above has no number"
  elif [ "$(sha256sum "$ALL_PROGRAM" 2>/dev/null | cut -c1-64)" != $ALL_SHA ]; then all_say "ERROR|not started: the program is missing or not the expected one"
  else
    second=$(sed -n 's/^NO_PROFILES|\([^ ]* [0-9]* [a-z]* [0-9.]*\)$/\1/p' <<<"$main"); [ "${second% *}" != "$c $n $p" ] || second=""
    { echo "PLAN|$c|$n|$p"; [ -z "$second" ] || { read -r a b line _ <<<"$second"; echo "PLAN|$a|$b|$line"; }; } >> "$ALL_RESULTS"
    all_pairs "$c" "$n" "$p" "${k% kHz}"
    [ -z "$second" ] || all_pairs $second
  fi
  reference=$(sed -n 's/^REFERENCE|\([0-9.]*\) kHz.*/\1/p' <<<"$main")
  a=$(python3 -I "$HERE/allcores.py" "$ALL_RESULTS" "$reference"); b=$(awk -v reference="$reference" -f "$HERE/allcores.awk" "$ALL_RESULTS")
  [ "$a" = "$b" ] && [ -n "$a" ] || all_say "ERROR|the two ways differ: python '$(tr '\n' ';' <<<"$a")' awk '$(tr '\n' ';' <<<"$b")'"
  while read -r line; do all_say "$line"; done <<<"$a"; return 0; }

[ $# -gt 0 ] || set -- prepare build scan select options final allcores
for stage in "$@"; do
  case $stage in prepare|build|scan|options|final|report|allcores) $stage;; select) select_;; *) echo "unknown stage $stage"; exit 2;; esac || { say "ERROR|stage|$stage stopped"; [ "$stage" != prepare ] || exit 1; }
done

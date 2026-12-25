#!/bin/bash
# Does the speed of Verilator change when all the cores work? (PIANO.md, section 3) One executable, configuration "guide" of verilator-lr10,
# THREADS threads, always on the same CPUs; whole runs of A = mt-mm_32 and B = the program of expected.txt, in the order A B, B A, A B, B A.
# Usage: bash speed.sh THREADS EXPECTED.txt [PAIRS]    -> lines "RUN pair program khz seconds", then speed_report.py
# Environment: WORK (folder with bench.sh's build), CHIP (lr10 or 3x3), DEMO. Nothing else may run on the machine meanwhile.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); n=$1; expected=$2; pairs=${3:-4}
CHIP=${CHIP:-lr10}; WORK=${WORK:-/tmp/lr10p/speed-$CHIP}; DEMO=${DEMO:-/home/claude/ext/demo}; S=${FNX_STRUMENTI:-/home/claude/strumenti}
python3 -I "$HERE/bus_fingerprint.py" --check "$expected" || exit 1
source "$S/ambiente.sh"; mkdir -p "$WORK"
if [ ! -x "$WORK/m/guide-$n/VMain" ]; then      # the timed runs start after the build has ended
  CHIP=$CHIP WORK=$WORK PARENDI=$DEMO THREADS=$n bash "$HERE/../verilator-lr10/bench.sh" prepare build || exit 1
fi
[ -x "$WORK/m/guide-$n/VMain" ] || { echo "no executable"; exit 1; }
sha256sum "$WORK/m/guide-$n/VMain" | cut -c1-16
read -r _ cores laps reps < <(grep '^size ' "$expected"); python3 -I "$HERE/make_program.py" "$WORK/b.hex" "$cores" "$laps" "$reps" || exit 1
[ "$(sha256sum < "$WORK/b.hex" | cut -d' ' -f1)" = "$(sed -n 's/^words //p' "$expected")" ] || { echo "not the expected program"; exit 1; }
a_hex=$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_32.hex
[ "$(sha256sum < "$a_hex" | cut -d' ' -f1)" = 0cc13ba3d268326b722dd73db8b498cf4dc7d05b9e691e36b5c857550d5dd2d4 ] || exit 1
b_cycles=$(sed -n 's/^cycles //p' "$expected"); b_prints=$(sed -n 's/^prints //p' "$expected")
case $CHIP in      # as in verilator-lr10/bench.sh
  lr10) a_cycles=451524; a_prints="SIZE 8192 max_addr 4935 letture 2312 scritture 24 ultimo_ciclo_scrittura 430699 impronta_scritture 599429b53407891f impronta_64KiB 400aef3865d9d447";;
  3x3) a_cycles=389456; a_prints="SIZE 8192 max_addr 4935 letture 2328 scritture 80 ultimo_ciclo_scrittura 377725 impronta_scritture 8b7017ce210b3f79 impronta_64KiB d0c0852f3046718b";;
esac
# one real core per thread, then the twins: the same list as cpus() of bench.sh
list=$(lscpu -p=CPU,CORE,SOCKET | grep -v '^#' | sort -t, -k3,3n -k2,2n -k1,1n | awk -F, -v n="$n" '!(($3","$2) in seen) {seen[$3","$2] = 1; a[++i] = $1; next}
  {b[++j] = $1} END {for (k = 1; k <= j; k++) a[++i] = b[k]; for (k = 1; k <= n; k++) printf "%s%s", (k > 1 ? "," : ""), a[k]}')
echo "machine: $(lscpu | sed -n 's/^Model name: *//p' | head -1), $(nproc) cpu, $(lscpu -p=CORE,SOCKET | grep -v '^#' | sort -u | wc -l) cores; $n threads on cpus $list; load before $(cut -d' ' -f1-3 /proc/loadavg)"
one() { # pair, program
  local hex cycles prints f=$WORK/run-$n-$1-$2.txt
  if [ "$2" = A ]; then hex=$a_hex cycles=$a_cycles prints=$a_prints; else hex=$WORK/b.hex cycles=$b_cycles prints=$b_prints; fi
  FNX_THREADS=$n VERILATOR_NUMA_STRATEGY=none numactl -C "$list" "$WORK/m/guide-$n/VMain" "+binary=$hex" +max-cycles=2000000 > "$f" 2>&1 \
    && grep -qE "^@ *$cycles: Test passed" "$f" && grep -q "^TIMED cycles $cycles " "$f" && grep -qF "N4A4 $prints" "$f" \
    || { echo "BAD RUN pair $1 program $2"; grep -E "Test|TIMED|N4A4" "$f"; return 1; }
  awk -v p="$1" -v x="$2" '/^TIMED/ {print "RUN", p, x, $7, $5} /^WINDOW/ {v = $3; if (!k++) lo = hi = v; if (v < lo) lo = v; if (v > hi) hi = v}
    END {if (k) print "  windows of 50,000 cycles: " lo " to " hi " kHz"}' "$f"; }
for ((p = 1; p <= pairs; p++)); do
  # the free machines stop after 6 hours: from the fourth pair on, only if it fits (SECONDS counts from the start of this script)
  ((p <= 3 || SECONDS + last < ${TIME_LIMIT:-18000})) || { echo "no time for pair $p"; break; }
  last=$SECONDS
  if ((p % 2)); then one $p A && one $p B; else one $p B && one $p A; fi || exit 1
  last=$((SECONDS - last))
done | tee "$WORK/speed-$n.txt"
[ "${PIPESTATUS[0]}" = 0 ] || exit 1
python3 -I "$HERE/speed_report.py" "$WORK/speed-$n.txt" "$n"

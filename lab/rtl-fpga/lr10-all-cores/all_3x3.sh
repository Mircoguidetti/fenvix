#!/bin/bash
# Everything on the 3x3, in two parts that can run on two machines. Usage: bash all_3x3.sh checks|faults     after setup.sh and build_3x3.sh
#   checks  the program with the size chosen for the 3x3 (2 laps, 512 repetitions), whole comparison (check 3 of PIANO.md); then the faults
#           with mt-mm_2 and from random states
#   faults  the short program (2 laps, 32 repetitions), whole comparison, then the same faults with it (about two hours)
# The same faulty programs everywhere: 12 with seed 1 (those of lr10-program) and 100 with seed 2.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; DEMO=${DEMO:-/home/claude/ext/demo}
show() { echo "== $1"; cut -c1-230 "$1"; }
case $1 in
  checks)
    python3 -I "$HERE/make_program.py" "$W/3x3/all-cores.hex" 6 2 512
    bash "$HERE/check_3x3.sh" all-cores 4
    cp "$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_2.hex" "$W/3x3/"
    bash "$HERE/check_3x3.sh" mt-mm_2 4
    for x in "12 1" "100 2"; do
      bash "$HERE/check_faults.sh" program mt-mm_2 $x
      bash "$HERE/check_faults.sh" states mt-mm_2 $x
    done;;
  faults)
    python3 -I "$HERE/make_program.py" "$W/3x3/short.hex" 6 2 32
    bash "$HERE/check_3x3.sh" short 4
    for x in "12 1" "100 2"; do bash "$HERE/check_faults.sh" program short $x; done;;
  *) echo "checks or faults"; exit 2;;
esac
for f in "$W"/faults/*.txt; do show "$f"; done

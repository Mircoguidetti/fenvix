#!/bin/bash
# Everything on the 3x3, in parts that can run on different machines. Usage: bash all_3x3.sh checks|faults-1|faults-2     after setup.sh and build_3x3.sh
#   checks  the program with the size chosen for the 3x3 (2 laps, 512 repetitions), whole comparison (check 3 of PIANO.md); then the faults
#           with mt-mm_2 and from random states
#   faults-1, faults-2  the short program (2 laps, 32 repetitions), whole comparison, then the same faults with it, half each
# The same faulty programs everywhere: 12 with seed 1 (those of lr10-program), 50 with seed 2 and 50 with seed 3.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; DEMO=${DEMO:-/home/claude/ext/demo}
show() { echo "== $1"; cut -c1-230 "$1"; }
case $1 in
  checks)
    python3 -I "$HERE/make_program.py" "$W/3x3/all-cores.hex" 6 2 512
    bash "$HERE/check_3x3.sh" all-cores 4
    cp "$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_2.hex" "$W/3x3/"
    bash "$HERE/check_3x3.sh" mt-mm_2 4
    for x in "12 1" "50 2" "50 3"; do
      bash "$HERE/check_faults.sh" program mt-mm_2 $x
      bash "$HERE/check_faults.sh" states mt-mm_2 $x
    done;;
  faults-1|faults-2)
    python3 -I "$HERE/make_program.py" "$W/3x3/short.hex" 6 2 32
    bash "$HERE/check_3x3.sh" short 4
    [ "$1" = faults-1 ] && list=("12 1" "50 2") || list=("50 3")
    for x in "${list[@]}"; do bash "$HERE/check_faults.sh" program short $x; done;;
  *) echo "checks, faults-1 or faults-2"; exit 2;;
esac
for f in "$W"/faults/*.txt; do show "$f"; done

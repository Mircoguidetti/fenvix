#!/bin/bash
# The tests of this folder on lr10, one of four pieces: 5,000 of the 20,000 states, on a machine with 4 CPUs and 16 GB, about an hour and a half with
# the compilation of lr10. After ../installa.sh. In one place only, without pieces, the command is the one written in hard_states.sh.
# Usage: bash check_lr10.sh PART OUT [SEED]      SEED of the states (default 1); PART 0 to 3; OUT: folder for the logs, which hold no Verilog. At the end, on the logs of the four pieces:
#   python3 -I merge.py 0 20000 lr10-?.?.log
# The same states are also given to the programs with one of 20 faults (seed 31, written in the plan): with fewer than 10 seen the piece fails.
# Part 0 also checks chip.h on lr10 against the interpreter of the project; part 1 asks fault_effect_2.py which of the 20 have an effect.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); part=$1; out=$2; seed=${3:-1}; export W=${W:-/tmp/lr10p}; S=${FNX_STRUMENTI:-/home/claude/strumenti}; A=$HERE/../lr10-all-cores; L=$W/10x10
mkdir -p "$out"
bash "$A/setup.sh"
[ -f "$L/prog.fnxm" ] || bash "$A/build_lr10.sh" | tee "$out/build-$part.log"
for f in chip.fnx prog.fnxm; do      # also when they were already there
  right=$(awk -v n="/tmp/lr10p/10x10/$f" '$2 == n {print $1}' "$HERE/../lr10-program/results/lr10-compile.txt")
  [ -n "$right" ] && [ "$(sha256sum < "$L/$f" | cut -d' ' -f1)" = "$right" ] || { echo "DIFFERENT fingerprint: $f"; exit 1; }
done
python3 -I "$HERE/pick_faults.py" "$L/prog.fnxm" 31:20 > "$out/faults.list"
bash "$HERE/hard_states.sh" "$out/lr10-$part" "$L/prog.fnxm" "$L/chip.fnx" 5000 4 --first $((part * 5000)) --seed "$seed" --removed "$L/prog.tolti.txt" --faults "$out/faults.list"
seen=$(grep -c "^31-[0-9]* SEEN" "$out/lr10-$part.txt" || true)
[ "$seen" -ge 10 ] || { echo "only $seen of the 20 faults seen: the counter-test does not hold"; exit 1; }
case $part in
0) for style in uniform paths:1000; do
     "$W/hard_states" "$L/prog.fnxm" "$L/chip.fnx" --removed "$L/prog.tolti.txt" --states 2 --seed 9 --style $style --write "$W/written.bin"
     "$S/venv-o8/bin/python" "$HERE/check_interpreter.py" "$W/v4/lab/rtl-fpga" "$L/chip.fnx" "$W/written.bin"
     rm -f "$W/written.bin"
   done 2>&1 | tee "$out/interpreter.txt";;
1) [ -x "$W/solvers/bin/python" ] || { python3 -m venv "$W/solvers"; "$W/solvers/bin/pip" -q install --only-binary :all: python-sat==1.9.dev27 z3-solver==5.5.0; }
   "$W/solvers/bin/python" "$HERE/fault_effect_2.py" "$L/prog.fnxm" "$out/faults.list" "$out/effect.txt" --seconds 120 --jobs 2
   cat "$out/effect.txt";;
esac

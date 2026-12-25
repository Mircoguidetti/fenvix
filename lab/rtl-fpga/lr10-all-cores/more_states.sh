#!/bin/bash
# The changed instructions nobody saw (count_faults.py --unseen), tried again from many more random states: SERIES series of 500 cycles, random
# registers at every cycle, chip out of reset. Usage: bash more_states.sh COUNT.txt [SERIES]      after all_3x3.sh checks, or the faulty programs
# of mt-mm_2 made again by check_faults.sh. Each series needs about 280 MB on disk and is deleted at its end.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; S=${FNX_STRUMENTI:-/home/claude/strumenti}; n=${2:-4}
sed -n 's/^seed \([0-9]*\), number \([0-9]*\): .*/\1 \2/p' "$1" > "$W/faults/again.list"
[ -s "$W/faults/again.list" ] && [ "$(wc -l < "$W/faults/again.list")" = "$(sed -n 's/^seen by nobody: //p' "$1")" ] || { echo "$1 has not the whole list: count_faults.py --unseen"; exit 1; }
series() { # number of the series
  local f=$W/faults/more-$1.bin s i said code
  "$S/venv-o8/bin/python" "$HERE/states.py" "$W/v4/lab/rtl-fpga" "$W/3x3/all.lavoro/chip.fnx" "$W/3x3/all" "$f" --cycles 500 --seed $((100 + $1)) --every 1 --reset-low
  said=$("$W/run_states" "$W/3x3/all.fnxm" "$f") || { echo "without faults: $said"; exit 1; }
  while read -r s i; do
    said=$("$W/run_states" "$W/faults/mt-mm_2-$s/instruction-$i.fnxm" "$f") && code=0 || code=$?
    case $code in 0) echo "series $1 seed $s number $i NOT SEEN";; 1) echo "series $1 seed $s number $i SEEN: ${said:0:160}";; *) echo "NO COMPARISON: $said"; exit 1;; esac
  done < "$W/faults/again.list"
  rm -f "$f"; }
pids=(); for ((k = 1; k <= n; k++)); do series $k > "$W/faults/more-$k.txt" 2>&1 & pids+=($!); done
for p in "${pids[@]}"; do wait "$p" || { cat "$W"/faults/more-*.txt | grep -vE "SEEN" ; exit 1; }; done
cat $(seq -f "$W/faults/more-%g.txt" 1 "$n") | grep -E " cycles, seed| SEEN: "
all=$(wc -l < "$W/faults/again.list")
[ "$(cat $(seq -f "$W/faults/more-%g.txt" 1 "$n") | grep -c "SEEN")" = $((n * all)) ] || { echo "the lists are not whole"; exit 1; }
seen=$(cat $(seq -f "$W/faults/more-%g.txt" 1 "$n") | sed -n 's/.*\(seed [0-9]* number [0-9]*\) SEEN: .*/\1/p' | sort -u | wc -l)
echo "$seen of $all seen now; never seen: $((all - seen))"

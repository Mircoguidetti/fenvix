#!/bin/bash
# What UVM costs by itself: its program on one processor, the chip in the program of the engine on the others.
# Usage: bash measure.sh CHIP_DIR BIN_DIR UVM_DIR HEX STIM_1 STIM_N OUT_CSV REPS "AGENTS..." [plusargs]     (STIM_1 for one agent, STIM_N for more: stalls of runs of check.sh)
# work_ns (a): from an answer that has arrived to the next question ready.  cpu_ns (d): processor time of the whole UVM program from the end of the reset to its end.
# The order turns round at every repetition. The time of the engine model is not a speed of the engine and is not written.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); C=$1; B=$2; U=$3; HEX=$4; S1=$5; SN=$6; OUT=$7; REPS=$8; read -ra AG <<< "$9"; shift 9
[ -s "$OUT" ] || echo "rep,agents,cycles,stops,trips,up,down,most_up,all_rings,work_ns,worst_ns,cpu_ns,load" > "$OUT"
first=$(($(tail -n 1 "$OUT" | cut -d, -f1 | grep -E '^[0-9]+$' || echo -1) + 1))
for ((rep = first; rep < first + REPS; rep++)); do
  order=("${AG[@]}"); if ((rep % 2)); then order=(); for n in "${AG[@]}"; do order=("$n" "${order[@]}"); done; fi
  for n in "${order[@]}"; do
    load=$(cut -d' ' -f1 /proc/loadavg); S=$SN; [ "$n" != 1 ] || S=$S1
    l=$(THREADS=${THREADS:-3} ENGINE_ON=${ENGINE_ON:-0-2} UVM_ON=${UVM_ON:-3} bash "$HERE/run.sh" "$C" "$B" "$U" "measure_$n" "$HEX" "$n" 1 +STIM="$S" "$@") || { echo "BAD RUN $n: $(cut -c1-300 <<< "$l")"; exit 1; }
    echo "$rep,$n,$(awk '/^ATTACH /{for (i = 2; i < NF; i += 2) if ($i == "trips_a_stop") i += 3; else v[$i] = $(i+1)
      print v["cycles"]","v["stops"]","v["trips"]","v["up"]","v["down"]","v["most_up"]","v["all_rings"]","v["work_ns"]","v["worst_ns"]","v["cpu_ns"]}' "$U/runs/measure_$n.log"),$load" >> "$OUT"
  done
done

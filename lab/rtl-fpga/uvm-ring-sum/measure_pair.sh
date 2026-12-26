#!/bin/bash
# What the sums of the rings cost to UVM: the same programs, the same stalls, sums read and compared or not (+RINGSUM), one after the other.
# Usage: bash measure_pair.sh CHIP_DIR BIN_DIR UVM_DIR HEX STIM_1 STIM_N OUT_CSV REPS "AGENTS..."      (as uvm-attach/measure.sh; UVM alone on processor 3)
# cpu_ns: processor time of the whole UVM program after the reset.  work_ns: from an answer to the next question. The order turns round at every repetition.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; C=$1; B=$2; U=$3; HEX=$4; S1=$5; SN=$6; OUT=$7; REPS=$8; read -ra AG <<< "$9"
[ -s "$OUT" ] || echo "rep,agents,ringsum,cycles,stops,trips,up,down,work_ns,cpu_ns,summed,compared,load" > "$OUT"
first=$(($(tail -n 1 "$OUT" | cut -d, -f1 | grep -E '^[0-9]+$' || echo -1) + 1))
for ((rep = first; rep < first + REPS; rep++)); do
  order=(); for n in "${AG[@]}"; do if ((rep % 2)); then order=("$n 1" "$n 0" "${order[@]}"); else order+=("$n 0" "$n 1"); fi; done
  for x in "${order[@]}"; do
    read -r n on <<< "$x"; load=$(cut -d' ' -f1 /proc/loadavg); S=$SN; [ "$n" != 1 ] || S=$S1
    l=$(THREADS=${THREADS:-3} ENGINE_ON=${ENGINE_ON:-0-2} UVM_ON=${UVM_ON:-3} bash "$BASE/uvm-attach/run.sh" "$C" "$B" "$U" "pair_${n}_$on" "$HEX" "$n" 1 +STIM="$S" +RINGSUM="$on") || { echo "BAD RUN $x: $(cut -c1-300 <<< "$l")"; exit 1; }
    echo "$rep,$n,$on,$(awk '/^ATTACH /{for (i = 2; i < NF; i += 2) if ($i == "trips_a_stop") i += 3; else v[$i] = $(i+1)
      print v["cycles"]","v["stops"]","v["trips"]","v["up"]","v["down"]","v["work_ns"]","v["cpu_ns"]","v["summed"]","v["compared"]}' "$U/runs/pair_${n}_$on.log"),$load" >> "$OUT"
  done
done

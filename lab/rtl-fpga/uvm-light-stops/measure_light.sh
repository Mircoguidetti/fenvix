#!/bin/bash
# What the lighter reader saves: the UVM program with the reader of uvm-ring-sum and the one with ours, the same stalls, the real engine, one after the other.
# Usage: bash measure_light.sh CHIP_DIR BIN_DIR UVM_OLD UVM_NEW HEX STIM_1 STIM_N OUT_CSV REPS "AGENTS..."      (as uvm-ring-sum/measure_pair.sh; UVM alone on processor 3)
# cpu_ns: processor time of the whole UVM program after the reset.  work_ns: from an answer to the next question. The order turns round at every repetition.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/../uvm-ring-sum/base.sh"; C=$1; B=$2; UO=$3; UN=$4; HEX=$5; S1=$6; SN=$7; OUT=$8; REPS=$9; read -ra AG <<< "${10}"
[ -s "$OUT" ] || echo "rep,agents,reader,cycles,stops,trips,up,down,work_ns,cpu_ns,summed,compared,load" > "$OUT"
first=$(($(tail -n 1 "$OUT" | cut -d, -f1 | grep -E '^[0-9]+$' || echo -1) + 1))
for ((rep = first; rep < first + REPS; rep++)); do
  order=(); for n in "${AG[@]}"; do if ((rep % 2)); then order=("$n new" "$n old" "${order[@]}"); else order+=("$n old" "$n new"); fi; done
  for x in "${order[@]}"; do
    read -r n which <<< "$x"; load=$(cut -d' ' -f1 /proc/loadavg); S=$SN; [ "$n" != 1 ] || S=$S1; U=$UO; [ "$which" = old ] || U=$UN
    l=$(THREADS=${THREADS:-3} ENGINE_ON=${ENGINE_ON:-0-2} UVM_ON=${UVM_ON:-3} bash "$BASE/uvm-attach/run.sh" "$C" "$B" "$U" "light_$n" "$HEX" "$n" 1 +STIM="$S") || { echo "BAD RUN $x: $(cut -c1-300 <<< "$l")"; exit 1; }
    echo "$rep,$n,$which,$(awk '/^ATTACH /{for (i = 2; i < NF; i += 2) if ($i == "trips_a_stop") i += 3; else v[$i] = $(i+1)
      print v["cycles"]","v["stops"]","v["trips"]","v["up"]","v["down"]","v["work_ns"]","v["cpu_ns"]","v["summed"]","v["compared"]}' "$U/runs/light_$n.log"),$load" >> "$OUT"
  done
done

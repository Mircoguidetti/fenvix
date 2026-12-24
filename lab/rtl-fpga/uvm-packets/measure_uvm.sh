#!/bin/bash
# U measured by itself: the program with UVM and nothing else (tb/tb_uvm.sv), fed with the packets of the long recording of measure.sh.
# Usage: bash measure_uvm.sh UVM_BUILD_DIR REC_DIR OUT_CSV REPS "AGENTS..."   (REC_DIR/packets_N.trace written by a packets run with +TRACE)
# host_ns: everything from the first packet to the end of the test. all_s: the whole program, start of UVM included.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); D=$1; R=$2; OUT=$3; REPS=$4; read -ra AG <<< "$5"
echo "rep,agents,host_ns,cycles,records,all_s,load" > "$OUT"
for ((rep = 0; rep < REPS; rep++)); do
  order=("${AG[@]}"); if ((rep % 2)); then order=(); for n in "${AG[@]}"; do order=("$n" "${order[@]}"); done; fi
  for n in "${order[@]}"; do
    r=$((n == 1 ? 1 : 22)); load=$(cut -d' ' -f1 /proc/loadavg)
    LIMIT=600 bash "$HERE/run.sh" "$D" measure "$R/long.hex" "$n" 1 +STIM="$R/long_$r.stim" +PACKETS_FROM="$R/packets_$n.trace" +MAX_CYCLES=10000000 > "$D/runs/verdict.txt" \
      || { echo "BAD RUN $n: $(cut -c1-200 "$D/runs/verdict.txt")"; exit 1; }
    p=$(awk '/^PACKETS /{for (i = 2; i < NF; i += 2) v[$i] = $(i+1); print v["uvm_ns"]","v["cycles"]","v["records"]}' "$D/runs/measure.log")
    echo "$rep,$n,$p,$(grep -oE 'walltime [0-9.]+' "$D/runs/measure.log" | cut -d' ' -f2),$load" >> "$OUT"
  done
done

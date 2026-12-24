#!/bin/bash
# Checks 2 and 5: seconds of the benches on the replayed outputs of the 5x5, in turns. Usage: bash measure.sh BUILDS_DIR REC_DIR OUT_CSV REPS "AGENTS..." [KINDS]
#   BUILDS_DIR  base, today, fixed, packets_T, logic_T made by build.sh (T = cores watched = AGENTS - 2, 0 for one agent)
#   REC_DIR     short_1, short_22 and long_1, long_22 (.bin .stim) recorded with 1 and with 22 agents, short.hex, long.hex.
#               The long ones are for base, logic and packets, whose differences are small.
# Each repetition runs every bench once, in an order that turns and is mirrored in the next repetition; logic runs twice (logicB is the
# test of the noise). idle = the program with UVM, not started. One program at a time. No list of operations and no other files while the clock runs.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); B=$1; R=$2; OUT=$3; REPS=$4; AG=$5; read -ra KINDS <<< "${6:-baseS today fixed base packets idle logic logicB}"
[ -s "$OUT" ] || echo "rep,place,agents,bench,recording,ns,cycles,host_ns,all_cycles,stops,ring_reads,records,bytes_up,bytes_down,load" > "$OUT"
rows() { python3 -I -c "import os, struct, sys; f = open(sys.argv[1], 'rb'); m, o, i, _ = struct.unpack('<4I', f.read(16)); print((os.path.getsize(sys.argv[1]) - 16) // 4 // (o + i))" "$1"; }
for ((rep = 0; rep < REPS; rep++)); do
  for n in $AG; do
    T=$((n > 2 ? n - 2 : 0)); r=$((n == 1 ? 1 : 22)); order=("${KINDS[@]}")
    for ((i = 0; i < rep / 2 % ${#KINDS[@]}; i++)); do order=("${order[@]:1}" "${order[0]}"); done
    if ((rep % 2)); then x=(); for k in "${order[@]}"; do x=("$k" "${x[@]}"); done; order=("${x[@]}"); fi
    place=0
    for k in "${order[@]}"; do
      len=long; dir=$B/$k; extra=
      case $k in
        today) len=short; extra=+UVM_TESTNAME=logged_test;;
        fixed) len=short;;
        baseS) len=short; dir=$B/base;;
        packets|idle) dir=$B/packets_$T;;
        logic|logicB) dir=$B/logic_$T;;
      esac
      rec=$R/${len}_$r; end=$(($(rows "$rec.bin") - 300))
      [[ $k != base* && $k != logic* && $k != idle ]] || extra="+STOP_AT=$((end + 1))"
      [ $k != idle ] || extra="$extra +NO_UVM=1"
      [[ $k != base* ]] || extra="$extra +NO_INPUTS"
      load=$(cut -d' ' -f1 /proc/loadavg)
      # shellcheck disable=SC2086
      LIMIT=600 bash "$HERE/run.sh" "$dir" measure "$R/$len.hex" "$n" 1 +REPLAY="$rec.bin" +STIM="$rec.stim" +MAX_CYCLES=10000000 +T0=100 +T1=$end $extra > /dev/null
      LOG=$dir/runs/measure.log
      t=$(awk '/^TIME ns/{print $3","$5}' "$LOG")
      p=$(awk '/^PACKETS /{for (i = 2; i < NF; i += 2) v[$i] = $(i+1); print v["uvm_ns"]","v["cycles"]","v["stops"]","v["ring_reads"]","v["records"]","v["bytes_up"]","v["bytes_down"]}' "$LOG")
      bad=$(grep -oE 'cycles with other inputs [0-9]+' "$LOG" | grep -vE ' 0$')
      e=$(awk '/^UVM_ERROR :/{print $3}' "$LOG")
      [ -n "$t" ] && [ -z "$bad" ] && [ "${e:-0}" = 0 ] || { echo "BAD RUN $n $k: $t $bad errors ${e:-none}"; exit 1; }
      echo "$rep,$place,$n,$k,$len,$t,${p:-,,,,,,},$load" >> "$OUT"
      place=$((place + 1))
    done
  done
done

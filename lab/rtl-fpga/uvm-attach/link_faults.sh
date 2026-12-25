#!/bin/bash
# Faults put in the link by the program of the engine: each must end with UVM_FATAL [LINK] or, after the last stop, with LINK CLOSED BADLY, and neither program may hang.
# Usage: bash link_faults.sh CHIP_DIR BIN_DIR UVM_DIR HEX STIM OUT_FILE       (8 agents; STIM: the stalls of a run of check.sh)
# Lines "WHAT | verdict | reason | exits, times the fault was put in". SEEN: it was put in, UVM stopped for the link, and both programs ended before the time limit.
# The second defence is tried with the sums not looked at. Nothing in the link can see a wrong word of data that has the right cycle, nor a packet of one core
# read in place of the one of another core (crossed) when both cycles fit: the operations of the run are then different, and check.sh sees it. Those lines may be UNCOVERED, whatever UVM says.
# Exit 0 only if every line is there and is SEEN, or UNCOVERED where data are expected to be.
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) CHIP=$1 BIN=$2 UVM=$3 HEX=$4 STIM=$5; OUT=$6
one() {     # KIND QUESTION NAME SUMS WAIT_MS MAX_CYCLES
  id=link_$1_$2_$(tr -dc 'a-z0-9_' <<< "$3")_$4_$6; B="--break $1:$2 --break-name $3"; END=
  case $1 in die) B="--die $2";; killed) B=; END="-s KILL $2";; frozen) B="--wait-ms 20000"; END="--foreground -s STOP -k 60 $2";; esac
  l=$(THREADS=1 LIMIT=300 UVM_END="$END" ENGINE="$B" bash "$HERE/run.sh" "$CHIP" "$BIN" "$UVM" "$id" "$HEX" 8 1 +STIM="$STIM" +SUMS="$4" +WAIT_MS="$5" +MAX_CYCLES="$6")
  why=$(grep -m1 -E '^UVM_FATAL .*\[LINK\]|^LINK CLOSED BADLY' "$UVM/runs/$id.log" | sed 's/.*\[LINK\] //' | cut -c1-170); struck=$(grep -oE 'FAULT struck [0-9]+' "$UVM/runs/$id.engine")
  other=$(grep -E '^UVM_ERROR .*@' "$UVM/runs/$id.log" | grep -oE '\[[A-Z]+\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}'); end=$(grep -oE 'exit [0-9]+, engine [0-9]+' <<< "$l")
  v="NOT SEEN"
  case $1 in
    die) [ -n "$why" ] && [ "$end" = "exit 5, engine 9" ] && v=SEEN;;                                           # the engine ends, UVM sees it
    killed|frozen) why=$(grep -m1 'ENGINE LINK' "$UVM/runs/$id.engine"); [ -n "$why" ] && [[ "$why" != *"nobody came"* ]] && [[ "$end" == *"engine 4" ]] && v=SEEN;;       # UVM ends or hangs, the engine sees it
    *) if [[ "$struck" != *" "[1-9]* ]]; then v="NOT PUT IN"; elif [ -n "$why" ] && [[ "$end" == "exit 5, engine "[04] ]]; then v=SEEN
       elif [[ "$3" == *data || "$3" == *words || "$1" == crossed ]] && [[ "$end" == "exit 0, engine 0" ]]; then v=UNCOVERED; fi;;
  esac
  printf '%s at %s, %s, sums %s, %s cycles | %s | %s%s | %s\n' "$1" "$2" "$3" "$([ "$4" = 1 ] && echo on || echo off)" "$6" "$v" "$why" "${other:+ (UVM: $other)}" "$end${struck:+, $struck}"
}
export -f one
LIST=$({
  for q in 4 25 60; do for k in lost twice old dirty; do echo "$k $q - 1 30000 60000"; done; done
  echo "lost 11 - 1 60000 60000"
  for q in 3 24 60; do echo "die $q - 1 60000 60000"; done
  for q in 4 12 25; do echo "killed $q - 1 60000 60000"; echo "frozen $q - 1 60000 60000"; done       # seconds
  for q in 4 25 60; do
    for m in t0/c_head t0/d_head t5/d_head u_mem/event_q u_mem/head; do for k in swapped double shifted; do echo "$k $q $m 0 60000 60000"; done; done
    for m in t0/c_wp t0/d_wp t5/d_wp u_mem/ep; do for k in more fewer; do echo "$k $q $m 0 60000 60000"; done; done
    echo "early $q - 0 60000 60000"
  done
  for m in t0/c_wp t0/d_wp t5/d_wp u_mem/ep; do for k in more fewer; do echo "$k 9 $m 1 60000 5000"; done; done        # 5,000 cycles: question 9 is the last stop
  for q in 4 25 60; do for k in swapped double shifted; do for m in t0/d_data u_mem/b0/words; do echo "$k $q $m 0 60000 60000"; done; done; done
  for q in 4 12 25 60; do for m in c_head d_head; do echo "crossed $q $m 0 60000 60000"; done; done
})
xargs -P "${PAR:-4}" -L1 bash -c 'one "$@"' _ <<< "$LIST" | sort -V > "$OUT"
want=$(grep -c . <<< "$LIST"); data=$(grep -cE 'data |words |^crossed ' <<< "$LIST"); seen=$(grep -c '| SEEN |' "$OUT"); un=$(grep -c '| UNCOVERED |' "$OUT")
echo "seen $seen, uncovered $un (at most $data), of $want"; grep '| NOT ' "$OUT"
[ $((seen + un)) = "$want" ] && [ "$(wc -l < "$OUT")" = "$want" ]

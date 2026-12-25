#!/bin/bash
# Faults put in the link by the program of the engine: each must end with UVM_FATAL [LINK], and neither program may hang.
# Usage: bash link_faults.sh CHIP_DIR BIN_DIR UVM_DIR HEX STIM OUT_FILE       (8 agents; STIM: the stalls of a run of check.sh)
# Lines "WHAT | verdict | reason | exits, times the fault was put in"; SEEN only if it was put in and UVM stopped for the link. The second defence is tried with the sums not looked at (SUMS=0).
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) CHIP=$1 BIN=$2 UVM=$3 HEX=$4 STIM=$5; OUT=$6
one() {     # KIND QUESTION NAME SUMS WAIT_MS
  id=link_$1_$2_$(tr -dc 'a-z0-9_' <<< "$3")_$4; B="--break $1:$2 --break-name $3"; [ "$1" != die ] || B="--die $2"
  l=$(THREADS=1 LIMIT=300 ENGINE="$B" bash "$HERE/run.sh" "$CHIP" "$BIN" "$UVM" "$id" "$HEX" 8 1 +STIM="$STIM" +SUMS="$4" +WAIT_MS="$5" +MAX_CYCLES=60000)
  why=$(grep -m1 '^UVM_FATAL .*\[LINK\]' "$UVM/runs/$id.log" | sed 's/.*\[LINK\] //' | cut -c1-150); struck=$(grep -oE 'FAULT struck [0-9]+' "$UVM/runs/$id.engine")
  other=$(grep -E '^UVM_ERROR .*@' "$UVM/runs/$id.log" | grep -oE '\[[A-Z]+\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}'); end=$(grep -oE 'exit [0-9]+, engine [0-9]+' <<< "$l")
  v="NOT SEEN"; [ -z "$why" ] || v=SEEN; [ "$1" = die ] || [[ "$struck" == *" "[1-9]* ]] || v="NOT PUT IN"
  printf '%s at question %s, %s, sums %s | %s | %s%s | %s\n' "$1" "$2" "$3" "$([ "$4" = 1 ] && echo on || echo off)" "$v" "$why" "${other:+ (UVM: $other)}" "$end${struck:+, $struck}"
}
export -f one
{
  for q in 4 25 60; do for k in lost twice old dirty; do echo "$k $q - 1 30000"; done; done
  echo "lost 11 - 1 60000"
  for q in 3 24 60; do echo "die $q - 1 60000"; done
  for q in 4 25 60; do
    for m in t0/c_head t0/d_head t5/d_head u_mem/event_q u_mem/head; do for k in swapped double shifted; do echo "$k $q $m 0 60000"; done; done
    for m in t0/c_wp t0/d_wp t5/d_wp u_mem/ep; do for k in more fewer; do echo "$k $q $m 0 60000"; done; done
    echo "early $q - 0 60000"
  done
  for q in 4 25 60; do for k in swapped double shifted; do for m in t0/d_data u_mem/b0/words; do echo "$k $q $m 0 60000"; done; done; done
} | xargs -P "${PAR:-4}" -L1 bash -c 'one "$@"' _ | sort -V > "$OUT"
grep -c '| SEEN' "$OUT"; grep '| NOT ' "$OUT"

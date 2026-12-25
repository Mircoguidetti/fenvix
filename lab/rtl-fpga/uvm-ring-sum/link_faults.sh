#!/bin/bash
# uvm-attach/link_faults.sh with the sums of the rings, and the new faults.
# Faults put in the link by the program of the engine: each must end with UVM_FATAL [LINK] or, after the last stop, with LINK CLOSED BADLY, and neither program may hang.
# Usage: bash link_faults.sh CHIP_DIR BIN_DIR UVM_DIR HEX STIM OUT_FILE old|new       (8 agents; STIM: the stalls of a run of check.sh)
# Lines "WHAT | verdict | reason | exits, times the fault was put in". SEEN: it was put in, UVM stopped for the link, and both programs ended before the time limit.
# old: the 128 of uvm-attach, the same questions and options. new: records of another ring, of the lap before, words that change places, wrong sums and pointers.
# "sums off" is about the sums of the messages, as in uvm-attach. RINGSUM=0: without the sums of the rings too, to see what passed before. UNCOVERED: the run ended as if nothing had happened.
# Exit 0 only if every line is there and is SEEN; with RINGSUM=0 a line may be UNCOVERED.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; export HERE RINGSUM=${RINGSUM:-1} CHIP=$1 BIN=$2 UVM=$3 HEX=$4 STIM=$5; OUT=$6; WHICH=$7
one() {     # KIND QUESTION NAME SUMS WAIT_MS MAX_CYCLES
  id=link${RINGSUM}_$1_$2_$(tr -dc 'a-z0-9_' <<< "$3")_$4_$6; B="--break $1:$2 --break-name $3"; END=
  case $1 in die) B="--die $2";; killed) B=; END="-s KILL $2";; frozen) B="--wait-ms 20000"; END="--foreground -s STOP -k 60 $2";; esac
  l=$(THREADS=1 LIMIT=300 UVM_END="$END" ENGINE="$B" bash "$BASE/uvm-attach/run.sh" "$CHIP" "$BIN" "$UVM" "$id" "$HEX" 8 1 +STIM="$STIM" +SUMS="$4" +RINGSUM="$RINGSUM" +WAIT_MS="$5" +MAX_CYCLES="$6")
  why=$(grep -m1 -E '^UVM_FATAL .*\[LINK\]|^LINK CLOSED BADLY' "$UVM/runs/$id.log" | sed 's/.*\[LINK\] //' | cut -c1-170); struck=$(grep -oE 'FAULT struck [0-9]+' "$UVM/runs/$id.engine")
  other=$(grep -E '^UVM_ERROR .*@' "$UVM/runs/$id.log" | grep -oE '\[[A-Z]+\]' | sort | uniq -c | awk '{printf "%s %s ", $2, $1}'); end=$(grep -oE 'exit [0-9]+, engine [0-9]+' <<< "$l")
  v="NOT SEEN"
  case $1 in
    die) [ -n "$why" ] && [ "$end" = "exit 5, engine 9" ] && v=SEEN;;                                           # the engine ends, UVM sees it
    killed|frozen) why=$(grep -m1 'ENGINE LINK' "$UVM/runs/$id.engine"); [ -n "$why" ] && [[ "$why" != *"nobody came"* ]] && [[ "$end" == *"engine 4" ]] && v=SEEN;;       # UVM ends or hangs, the engine sees it
    *) if [[ "$struck" != *" "[1-9]* ]]; then v="NOT PUT IN"; elif [ -n "$why" ] && [[ "$end" == "exit 5, engine "[04] ]]; then v=SEEN
       elif [[ "$end" == "exit 0, engine 0" ]]; then v=UNCOVERED; fi;;
  esac
  printf '%s at %s, %s, sums %s, %s cycles | %s | %s%s | %s\n' "$1" "$2" "$3" "$([ "$4" = 1 ] && echo on || echo off)" "$6" "$v" "$why" "${other:+ (UVM: $other)}" "$end${struck:+, $struck}"
}
export -f one
LIST=$(if [ "$WHICH" = new ]; then
  for q in 4 12 25 40 60; do for m in c_head d_head; do echo "packet $q $m 0 60000 60000"; for k in lap lapraw; do echo "$k $q t0/$m 0 60000 60000"; echo "$k $q t5/$m 0 60000 60000"; done; echo "words $q t0/$m 0 60000 60000"; echo "words $q t5/$m 0 60000 60000"; done
    for m in u_mem/e_sum/sum u_mmio/e_sum/sum t0/c_sum/sum t0/d_sum/sum t5/d_sum/sum; do [ "$RINGSUM" = 0 ] || echo "flip $q $m 0 60000 60000"; done; done
else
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
fi)
xargs -P "${PAR:-4}" -L1 bash -c 'one "$@"' _ <<< "$LIST" | sort -V > "$OUT"
want=$(grep -c . <<< "$LIST"); seen=$(grep -c '| SEEN |' "$OUT"); un=$(grep -c '| UNCOVERED |' "$OUT")
echo "seen $seen, uncovered $un, of $want"; grep '| NOT ' "$OUT"
{ [ "$RINGSUM" = 0 ] && seen=$((seen + un)); [ "$seen" = "$want" ]; } && [ "$(wc -l < "$OUT")" = "$want" ]

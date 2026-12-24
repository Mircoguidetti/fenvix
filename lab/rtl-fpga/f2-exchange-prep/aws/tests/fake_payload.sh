#!/bin/bash
# A program for launch.sh that does nothing, or does it badly: FAKE_PREPARE and FAKE_RUN say how (tests only).
go() { echo "cycle $1" >> "$FNX_OUT/progress.txt"; }
case "$1/${FAKE_PREPARE:-}/${FAKE_RUN:-}" in
  prepare/forever/*) sleep 1000;;
  prepare/fail/*) exit 3;;
  prepare/*) echo ready;;
  run/*/stall) trap 'echo "ended by the signal"; exit 0' TERM; go 1; sleep 1000 & wait;;
  run/*/deaf) trap '' TERM; go 1; while :; do sleep 1; done;;
  run/*/forever) i=0; while :; do i=$((i + 1)); go $i; sleep 1; done;;
  run/*/fail) go 1; exit 7;;
  run/*/many) go 1; for i in $(seq 20); do head -c $((90000 + i * 1000)) /dev/urandom > "$FNX_OUT/part$i"; done; echo small > "$FNX_OUT/made_by_run";;
  run/*/big) go 1; head -c 2000000 /dev/urandom > "$FNX_OUT/big[1]*.bin"; echo small > "$FNX_OUT/made_by_run";;
  run/*/escaped) go 1; setsid bash -c 'while :; do date >> "$FNX_OUT/monitor.log"; sleep 0.0123; done' & sleep 1; exit 0;;
  run/*/child) go 1; sleep 98765 & exit 0;;
  run/*) for i in 1 2 3; do go $i; sleep 0.2; done; echo "$FNX_AGFI" > "$FNX_OUT/made_by_run";;
esac

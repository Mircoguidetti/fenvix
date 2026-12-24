#!/bin/bash
# one process; every command under 100 s; ends when the file stop2 is there
. /tmp/rev_g11_a/env.sh; export FRONT_PLAIN=
for i in $(seq 1 30); do for g in memq hier memo wild expr; do
  [ -e /tmp/rev_g11_a/stop2 ] && exit 0
  timeout 99 python3 -I drive.py $g 80 1 both >> log/loop2.out 2>&1
done; done

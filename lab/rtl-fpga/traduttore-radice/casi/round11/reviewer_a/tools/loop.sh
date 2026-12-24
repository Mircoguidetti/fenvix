#!/bin/bash
# one process at a time, every command under 100 s; stops when the file stop is there
. /tmp/rev_g11_a/env.sh; export FRONT_PLAIN=
for i in $(seq 1 60); do
  [ -e stop ] && exit 0
  timeout 98 python3 -I drive.py mom2 84 1 bench >> log/loop.out 2>&1
  [ -e stop ] && exit 0
  timeout 98 python3 -I drive.py wild 84 1 both >> log/loop.out 2>&1
done

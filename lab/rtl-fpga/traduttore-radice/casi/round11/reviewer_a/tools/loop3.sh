#!/bin/bash
# one process; every command under 100 s; ends when the file stop3 is there
. /tmp/rev_g11_a/env.sh; export FRONT_PLAIN=
while pgrep -f loop2.sh > /dev/null; do sleep 2; done
for i in $(seq 1 40); do for g in init zero hier memq mom2 expr; do
  [ -e /tmp/rev_g11_a/stop3 ] && exit 0
  R=repo; case $g in init|zero) R=fix;; esac
  REPO=/tmp/rev_g11_a/$R timeout 99 python3 -I drive.py $g 80 1 both >> log/loop3.out 2>&1
done; done

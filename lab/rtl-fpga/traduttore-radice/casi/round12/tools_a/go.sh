#!/bin/bash
# go.sh NAME : split NAME.txt and run all
source /home/claude/strumenti/ambiente.sh; export PYTHONDONTWRITEBYTECODE=1 TMPDIR=/tmp/rev_g12_a/tmp
cd /tmp/rev_g12_a/h; python3 -I ../tools/split.py $1.txt >/dev/null; timeout 530 python3 -I ../tools/run.py $1/*.sv 2>&1 | tee ../log/h_$1.txt

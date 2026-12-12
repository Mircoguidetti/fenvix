#!/bin/bash
# Dopo la fotografia: (1) variante combinata SoftMax 2500 + MALLOC_ARENA_MAX=2, (2) livello disco sui byte freddi veri, (3) calcolo.
G=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}
B="-XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx4g -XX:ZUncommitDelay=1"
$G/bin/run_cfg2.sh C6_soft2500_arena2 300 20 500 "$B -XX:SoftMaxHeapSize=2500m" "MALLOC_ARENA_MAX=2"
bash $G/bin/pageout_disk.sh $G/results/S0_snapshot/cold_ext.bin > $G/results/S0_snapshot/disk_ext.txt 2>&1
bash $G/bin/pageout_disk.sh $G/results/S0_snapshot/cold.bin > $G/results/S0_snapshot/disk.txt 2>&1
python3 $G/bin/summ.py
cat $G/results/S0_snapshot/disk*.txt
python3 $G/bin/calc20.py

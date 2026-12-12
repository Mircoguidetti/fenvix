#!/bin/bash
# Varianti di configurazione della NameNode (stesso carico del caso base C0).
B="-XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx4g -XX:ZUncommitDelay=1"
R=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}/bin/run_cfg2.sh
$R C1_soft3000 300 20 500 "$B -XX:SoftMaxHeapSize=3000m"
$R C2_soft2750 300 20 500 "$B -XX:SoftMaxHeapSize=2750m"
$R C3_soft2500 300 20 500 "$B -XX:SoftMaxHeapSize=2500m"
$R C4_arena2 300 20 500 "$B" "MALLOC_ARENA_MAX=2"
$R C5_nmt 120 20 500 "$B -XX:NativeMemoryTracking=summary"

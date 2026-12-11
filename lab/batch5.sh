#!/bin/bash
cd $(dirname $0)
export MAIN=CacheServiceC
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20 hot=0.10"
# D1: curve (cbase max = 3209 MB)
for pct in 60 70 80; do L=$((3209*pct/100)); for i in 1 2; do ./run.sh c${pct}_$i $L $J $A; done; done
# D2: 50% with kernel stats, without and with the headroom controller
./run.sh c50v_1 1604 $J $A
for i in 1 2; do HEADROOM=1 ./run.sh c50h_$i 1604 $J $A; done
echo BATCH_DONE

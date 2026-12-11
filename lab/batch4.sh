#!/bin/bash
cd $(dirname $0)
export MAIN=CacheServiceC
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20 hot=0.10"
./run.sh cbase1 0 $J $A
MAX=$(awk '{print int($1/1048576)}' results/cbase1/max_usage.txt)
HALF=$((MAX/2))
echo "LIMIT cbase_max=${MAX}MB half=${HALF}MB"
for i in 1 2 3; do ./run.sh chalf$i $HALF $J $A; done
# same absolute limit as the original 50% runs, for a direct comparison
./run.sh cabs1 1700 $J $A
echo BATCH_DONE

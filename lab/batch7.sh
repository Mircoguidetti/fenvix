#!/bin/bash
cd $(dirname $0)
export MAIN=CacheServiceD
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20 hot=0.10"
./run.sh d70_1 2246 $J $A
./run.sh d50_1 1604 $J $A
echo BATCH_DONE

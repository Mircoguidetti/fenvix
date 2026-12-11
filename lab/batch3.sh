#!/bin/bash
cd $(dirname $0)
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20"
./run.sh shalf3 1700 $J $A sorted=1
./run.sh nwbase1 0 $J $A write=0
for i in 1 2; do ./run.sh nwhalf$i 1700 $J $A write=0; done
./run.sh q75_2 2550 $J $A
echo BATCH_DONE

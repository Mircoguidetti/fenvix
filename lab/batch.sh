#!/bin/bash
cd $(dirname $0)
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20"
for i in 1 2 3; do ./run.sh base$i 0 $J $A; done
for i in 1 2 3; do ./run.sh half$i 1700 $J $A; done
./run.sh q75_1 2550 $J $A
echo BATCH_DONE

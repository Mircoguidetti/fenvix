#!/bin/bash
cd $(dirname $0)
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20"
# Step A: hot/cold already separated (what a temperature-aware GC would produce)
./run.sh sbase1 0 $J $A sorted=1
for i in 1 2 3; do ./run.sh shalf$i 1700 $J $A sorted=1; done
# Step B: no record updates -> no old-gen garbage -> no full marking cycles during measurement
./run.sh nwbase1 0 $J $A write=0
for i in 1 2; do ./run.sh nwhalf$i 1700 $J $A write=0; done
# repeat 75% point
./run.sh q75_2 2550 $J $A
echo BATCH_DONE

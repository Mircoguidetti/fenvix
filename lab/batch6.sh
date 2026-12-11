#!/bin/bash
cd $(dirname $0)
export MAIN=CacheServiceC
J="-Xms5g -Xmx5g -XX:+UseG1GC --"
A="n=12000000 rate=20000 seconds=120 warm=20 hot=0.10"
OLD=$(cat /proc/sys/vm/page-cluster)
echo 0 > /proc/sys/vm/page-cluster
echo "page-cluster=$(cat /proc/sys/vm/page-cluster)"
for i in 1 2; do ./run.sh c70p0_$i 2246 $J $A; done
for i in 1 2; do ./run.sh c50p0_$i 1604 $J $A; done
echo $OLD > /proc/sys/vm/page-cluster
echo "restored page-cluster=$(cat /proc/sys/vm/page-cluster)"
echo BATCH_DONE

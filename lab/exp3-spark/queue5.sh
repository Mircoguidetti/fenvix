#!/bin/bash
# Quinta coda: ripetizione delle prove "base" con il tempo CPU dell'executor (costo di SoftMaxHeapSize e off-heap)
H=/home/user/fenvix-java/lab/exp3-spark
R="python3 -I $H/run_exp3.py"
while ! grep -q "CODA4 FINITA" /opt/exp3/queue4.out; do sleep 30; done
OFF="--conf spark.memory.offHeap.enabled=true --conf spark.memory.offHeap.size=3g --conf spark.executor.memory=2g --conf exp3.level=OFF_HEAP"
$R base_rdd10_b rdd 0.1 base
$R soft_rdd10_3700m_b rdd 0.1 base -XX:SoftMaxHeapSize=3700m
$R off_rdd10_b rdd 0.1 base $OFF
$R base_df10_b df 0.1 base
$R soft_df10_2900m_b df 0.1 base -XX:SoftMaxHeapSize=2900m
$R off_df10_b df 0.1 base $OFF
echo CODA5 FINITA

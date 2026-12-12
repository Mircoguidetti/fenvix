#!/bin/bash
# Seconda coda: SoftMaxHeapSize, off-heap di Spark, ripetizione della prova RDD 10%
H=/home/user/fenvix-java/lab/exp3-spark
R="python3 -I $H/run_exp3.py"
while ! grep -q "CODA1 FINITA" /opt/exp3/queue1.out; do sleep 30; done
$R soft_rdd10_3700m rdd 0.1 base -XX:SoftMaxHeapSize=3700m
$R soft_df10_2900m df 0.1 base -XX:SoftMaxHeapSize=2900m
$R soft_rdd10_4500m rdd 0.1 base -XX:SoftMaxHeapSize=4500m
$R soft_df10_3500m df 0.1 base -XX:SoftMaxHeapSize=3500m
OFF="--conf spark.memory.offHeap.enabled=true --conf spark.memory.offHeap.size=3g --conf spark.executor.memory=2g --conf exp3.level=OFF_HEAP"
$R off_rdd10 rdd 0.1 base $OFF
$R off_df10 df 0.1 base $OFF
$R page_rdd10b rdd 0.1 page; $H/analyze.sh /opt/exp3/runs/page_rdd10b
echo CODA2 FINITA

#!/bin/bash
# NameNode base (come C0) sotto carico; dopo il riscaldamento: istantanea coerente + analisi + compressione.
set -u
G=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}; H=$G/hadoop/hadoop-3.5.0; OUT=$G/results/${SNAP:-S0_snapshot}
IMG=${IMG:-$G/big}; NBLK=${NBLK:-6000000}
mkdir -p $OUT; rm -rf $OUT/*
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 HADOOP_CONF_DIR=$G/conf; unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS
pkill -f proc_namenode; sleep 2
find $G/nn/current -name 'edits_*' -delete; rm -f $G/nn/current/fsimage_*
cp $IMG/fsimage_0000000000000000000* $G/nn/current/; echo 0 > $G/nn/current/seen_txid
export HDFS_NAMENODE_OPTS="-XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx${XMX:-4g} -XX:ZUncommitDelay=1 -Xlog:gc:file=$OUT/gc.log:time,uptime"
( cd $G && setsid nohup $H/bin/hdfs namenode > $OUT/nn.log 2>&1 & )
for i in $(seq 1 600); do grep -q "NameNode RPC up" $OUT/nn.log 2>/dev/null && break; sleep 2; done
PID=$(pgrep -f proc_namenode | head -1)
CP=$($H/bin/hadoop classpath --glob)
java -Xmx3g -cp "$G/drv:$CP" NNDriver $IMG/hot_paths.txt $NBLK 20 500 400 $OUT/driver.txt > $OUT/driver.err 2>&1 &
DRV=$!
for i in $(seq 1 600); do grep -q READY $OUT/driver.txt 2>/dev/null && break; sleep 1; done
sleep 120
python3 -I $G/bin/snapshot.py $PID $OUT > $OUT/snapshot.txt 2>&1
kill $DRV 2>/dev/null; pkill -f proc_namenode; sleep 2
python3 -I $G/bin/analyze_hprof.py $OUT > $OUT/analyze.txt 2>&1
python3 -I $G/bin/compress_measure.py $OUT/cold.bin 0 > $OUT/compress.txt 2>&1
python3 -I $G/bin/compress_measure.py $OUT/cold_ext.bin 0 > $OUT/compress_ext.txt 2>&1
rm -f $OUT/heap.hprof $OUT/heap.mem
cat $OUT/snapshot.txt $OUT/analyze.txt $OUT/compress.txt $OUT/compress_ext.txt

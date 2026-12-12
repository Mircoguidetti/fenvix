#!/bin/bash
# Scala: NameNode con 8 milioni di file, 30% caldi (ultime 6 date su 20, come il 70% freddo dello studio Yahoo).
set -u
G=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}; H=$G/hadoop/hadoop-3.5.0
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 HADOOP_CONF_DIR=$G/conf
mkdir -p $G/big8; cd $G/big8
if [ ! -f fsimage_0000000000000000000 ]; then
  SECONDS=0; FPD=200 HOTD=6 python3 -I $G/bin/gen_fsimage_xml.py $G/big8 || exit 1; echo "generato in ${SECONDS}s"
  SECONDS=0; HADOOP_CLIENT_OPTS="-Xmx10g" $H/bin/hdfs oiv -p ReverseXML -i fsimage.xml -o fsimage_0000000000000000000 2>&1 | grep -v INFO | tail -3
  ls -la $G/big8; echo "convertito in ${SECONDS}s"
fi
export IMG=$G/big8 NBLK=12000000 HOTD=6
B="-XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx8g -XX:ZUncommitDelay=1"
$G/bin/run_cfg2.sh D0_8M_base 300 20 500 "$B"
$G/bin/run_cfg2.sh D6_8M_soft5000_arena2 300 20 500 "$B -XX:SoftMaxHeapSize=5000m" "MALLOC_ARENA_MAX=2"
SNAP=S8_snapshot XMX=8g bash $G/bin/snap_run.sh
python3 -I $G/bin/cold_from_xml.py $G/big8/fsimage.xml $G/results/big8_xml_B.json
bash $G/bin/pageout_disk.sh $G/results/S8_snapshot/cold_ext.bin > $G/results/S8_snapshot/disk_ext.txt 2>&1
cat $G/results/S8_snapshot/disk_ext.txt
python3 $G/bin/summ.py

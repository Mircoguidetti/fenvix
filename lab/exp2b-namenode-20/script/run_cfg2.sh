#!/bin/bash
# Esegue una configurazione della NameNode con il carico NNDriver e campiona la RSS.
# Uso: run_cfg.sh <nome> <secondi_misura> <report_sec> <reads> "<opzioni JVM>" ["<env extra>"]
set -u
NAME=$1; MEAS=$2; RSEC=$3; READS=$4; JOPTS=$5; EXTRA_ENV=${6:-}
G=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}; H=$G/hadoop/hadoop-3.5.0
IMG=${IMG:-$G/big}; NBLK=${NBLK:-6000000}
OUT=$G/results/$NAME; mkdir -p $OUT; rm -f $OUT/*
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 HADOOP_CONF_DIR=$G/conf
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS
pkill -f proc_namenode; sleep 2
# immagine pulita
find $G/nn/current -name 'edits_*' -delete; rm -f $G/nn/current/fsimage_*
cp $IMG/fsimage_0000000000000000000* $G/nn/current/; echo 0 > $G/nn/current/seen_txid
export HDFS_NAMENODE_OPTS="$JOPTS -Xlog:gc:file=$OUT/gc.log:time,uptime"
echo "$JOPTS | env: $EXTRA_ENV" > $OUT/config.txt
( cd $G && env $EXTRA_ENV setsid nohup $H/bin/hdfs namenode > $OUT/nn.log 2>&1 & )
for i in $(seq 1 600); do grep -q "NameNode RPC up" $OUT/nn.log 2>/dev/null && break; sleep 2; done
PID=$(pgrep -f proc_namenode | head -1); echo "pid=$PID" >> $OUT/config.txt
CP=$($H/bin/hadoop classpath --glob)
WARM=90
TOTAL=$((WARM + MEAS + 30))
java -Xmx3g -cp "$G/drv:$CP" NNDriver $IMG/hot_paths.txt $NBLK $RSEC $READS $TOTAL $OUT/driver.txt > $OUT/driver.err 2>&1 &
DRV=$!
# attende READY (primo giro di rapporti) poi riscaldamento
for i in $(seq 1 600); do grep -q READY $OUT/driver.txt 2>/dev/null && break; sleep 1; done
sleep $WARM
# campioni ogni 5 s: rss totale, anon, shmem (heap memfd), file
END=$(( $(date +%s) + MEAS ))
while [ $(date +%s) -lt $END ]; do
  awk -v t=$(date +%s) '/^VmRSS|^RssAnon|^RssFile|^RssShmem/{v[$1]=$2} END{print t, v["VmRSS:"], v["RssAnon:"], v["RssShmem:"], v["RssFile:"]}' /proc/$PID/status >> $OUT/rss.txt
  sleep 5
done
jcmd $PID GC.heap_info > $OUT/heap_info.txt 2>&1
jcmd $PID VM.native_memory summary > $OUT/nmt.txt 2>&1
wait $DRV
pkill -f proc_namenode; sleep 2
python3 -I - "$OUT" <<'EOF'
import sys,re,statistics as st
o=sys.argv[1]
rows=[list(map(int,l.split())) for l in open(o+"/rss.txt") if len(l.split())==5]
tot=[r[1]/1024 for r in rows]; shm=[r[3]/1024 for r in rows]; anon=[r[2]/1024 for r in rows]
gc=open(o+"/gc.log").read()
maj=len(re.findall(r"Major Collection",gc)); mnr=len(re.findall(r"Minor Collection",gc))
d=open(o+"/driver.txt").read().splitlines()
done=[l for l in d if l.startswith("t=")]
print("campioni=%d RSS_tot_media=%.0f MB (min %.0f max %.0f) heap_shmem_media=%.0f anon_media=%.0f GC_major=%d GC_minor=%d"%(
 len(tot),st.mean(tot),min(tot),max(tot),st.mean(shm),st.mean(anon),maj,mnr))
print("driver:", done[-1] if done else "?")
EOF

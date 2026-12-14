#!/usr/bin/env bash
# Un giro della prova 19 (PIANO.md): Spark standalone (master + worker + executor + driver) dentro un cgroup di
# memoria v1 NUOVO, figlio del cgroup della sessione, con tetto T; campionatore ogni secondo; tempo massimo TMAX.
# Uso: lancia_giro.sh <conf: A|A1|B|C> <T_byte> <heap_byte: G1/A1 = heap, C = H1> <rep> <dir_uscita> [TMAX_s]
# Variabili: PR_IN (dati), PR_ITERS, PR_SL lo decide la conf. Nessuna modifica fuori dai file e cgroup creati qui.
set -u
CONF=$1; T=$2; HEAP=$3; REP=$4; OUT=$5; TMAX=${6:-3600}
MiB=1048576
T=$(( T / MiB * MiB )); HEAP=$(( HEAP / MiB * MiB ))   # multipli di MiB: il tetto va a pagine e -Xms deve stare sotto -Xmx in MB
LAB=/home/user/lab-th
VISTO_EXEC=
HERE=$(cd "$(dirname "$0")" && pwd)
SPARK=$LAB/src/tera_applications/spark/spark-3.3.0
JTH=$LAB/src/teraheap/jdk17u067/build/linux-x86_64-server-release/images/jdk
JZU=$LAB/tools/zulu17.70.203-ca-crac-jdk17.0.21.1.1-linux_x64
SESS=/sys/fs/cgroup/memory$(awk -F: '$2=="memory"{print $3}' /proc/self/cgroup)
CAP=$(cat $SESS/memory.limit_in_bytes); LIM80=$(( CAP * 8 / 10 ))
H2=17213423616
STRIPE=32768
D=$OUT/$CONF/T$T/H$HEAP/rep$REP; mkdir -p "$D"
unset _JAVA_OPTIONS JAVA_TOOL_OPTIONS
export LD_LIBRARY_PATH=$LAB/src/teraheap/allocator/lib:$LAB/src/teraheap/tera_malloc/lib

# 1) controllo memoria della sessione (PIANO.md: uso + T <= 80% del tetto)
USO=$(cat $SESS/memory.usage_in_bytes)
if [ $(( USO + T )) -gt $LIM80 ]; then echo "STOP memoria: uso=$USO T=$T limite80=$LIM80" | tee "$D/esito.txt"; exit 3; fi

# 1b) nessun master/worker di un giro precedente ancora vivo (altrimenti l'executor può venire da lì)
if pgrep -f "org.apache.spark.deploy.(master.Master|worker.Worker)" >/dev/null; then echo "STOP: master/worker già attivi" | tee "$D/esito.txt"; exit 6; fi

# 2) parametri per configurazione
GCLOG="-Xlog:gc*:file=$D/gc_executor_%p.log:time,uptime"
case $CONF in
  A)  JH=$JZU; XMEM=$HEAP; SL=MEMORY_ONLY;     SF=0.5; XOPTS="-XX:+UseG1GC $GCLOG" ;;
  B)  JH=$JZU; XMEM=$HEAP; SL=MEMORY_AND_DISK; SF=0.5; XOPTS="-XX:+UseG1GC $GCLOG" ;;
  A1) JH=$JTH; XMEM=$HEAP; SL=MEMORY_ONLY;     SF=0.5
      XOPTS="-XX:+UseParallelGC -XX:ParallelGCThreads=4 -XX:-ClassUnloading -XX:-UseCompressedOops -XX:-UseCompressedClassPointers $GCLOG" ;;
  C)  JH=$JTH; XMEM=$(( HEAP + H2 )); SL=MEMORY_ONLY; SF=0.9
      XOPTS="-XX:+UseParallelGC -XX:ParallelGCThreads=4 -XX:-ClassUnloading -XX:+EnableTeraHeap -XX:TeraHeapSize=$H2 -XX:-UseCompressedOops -XX:-UseCompressedClassPointers -XX:AllocateH2At=$D/h2/ -XX:H2FileSize=$H2 -XX:TeraHeapPolicy=DefaultPolicy -XX:TeraStripeSize=$STRIPE -Xms$HEAP $GCLOG" ;;
  *) echo "conf sconosciuta"; exit 2 ;;
esac
XMEM_MB=$(( XMEM / 1024 / 1024 ))
EXTRA=(--conf "spark.executor.extraJavaOptions=$XOPTS -XX:+PrintFlagsFinal")
[ "$CONF" = C ] && EXTRA+=(--conf spark.teraheap.enabled=true --conf "spark.teraheap.heap.size=${XMEM_MB}m")

# 3) dati: togliere le pagine dei dati dalla cache dei file (file miei)
python3 -I -c 'import os,sys
for r,_,fs in os.walk(sys.argv[1]):
  for f in fs:
    fd=os.open(os.path.join(r,f),os.O_RDONLY); os.posix_fadvise(fd,0,0,os.POSIX_FADV_DONTNEED); os.close(fd)' "$PR_IN"

# 4) cgroup nuovo per questo giro
CG=$SESS/exp19_$$_$(date +%s)
mkdir "$CG" || exit 4
uccidi_tutto() {  # solo i processi del cgroup creato qui
  local i
  for i in $(seq 1 30); do
    [ -n "$(cat "$CG/cgroup.procs" 2>/dev/null)" ] || return 0   # i file dei cgroup hanno dimensione 0: -s non funziona
    for p in $(cat "$CG/cgroup.procs" 2>/dev/null); do kill -9 "$p" 2>/dev/null; done
    sleep 1
  done
  return 1
}
cleanup() {
  uccidi_tutto || echo "cleanup: processi ancora nel cgroup $CG" >> "$D/esito.txt"
  rmdir "$CG" 2>/dev/null || echo "cleanup: rmdir $CG fallito" >> "$D/esito.txt"
  rm -rf "$D/spill" "$D/h2"
}
trap cleanup EXIT
echo "$T" > "$CG/memory.limit_in_bytes" || { echo "STOP: tetto non scritto" > "$D/esito.txt"; exit 5; }
[ "$(cat $CG/memory.limit_in_bytes)" = "$T" ] || { echo "STOP: tetto letto diverso da T (allineamento a pagina?) $(cat $CG/memory.limit_in_bytes)" > "$D/esito.txt"; exit 5; }

export SPARK_HOME=$SPARK JAVA_HOME=$JH
export SPARK_LOG_DIR=$D/logs SPARK_PID_DIR=$D/pid SPARK_WORKER_DIR=$D/work SPARK_LOCAL_DIRS=$D/spill
export SPARK_WORKER_MEMORY=24g SPARK_WORKER_CORES=4 SPARK_DAEMON_MEMORY=256m
export SPARK_MASTER_HOST=127.0.0.1 SPARK_LOCAL_IP=127.0.0.1
mkdir -p "$SPARK_LOG_DIR" "$SPARK_PID_DIR" "$SPARK_WORKER_DIR" "$D/spill" "$D/h2"
# Configurazione nostra: la cartella conf/ della Spark degli autori ha spark-env.sh e spark-defaults.conf del loro
# cluster (JAVA_HOME, host, spark.teraheap.enabled=true per tutti...). Si usa una cartella vuota creata qui, con solo
# il log4j2 di serie (livello INFO, per vedere "Dropping block" nei log dell'executor).
export SPARK_CONF_DIR=$D/conf
mkdir -p "$SPARK_CONF_DIR" && : > "$SPARK_CONF_DIR/spark-defaults.conf" && : > "$SPARK_CONF_DIR/spark-env.sh"
cp "$SPARK/conf/log4j2.properties.template" "$SPARK_CONF_DIR/log4j2.properties"

# 5) avvio di tutto dentro il cgroup
date +%s.%N > "$D/t_inizio_esterno"
bash -c "echo \$\$ > $CG/cgroup.procs || exit 9
  $SPARK/sbin/start-master.sh >/dev/null 2>&1
  $SPARK/sbin/start-worker.sh spark://127.0.0.1:7077 >/dev/null 2>&1
  sleep 3
  PR_SL=$SL exec $SPARK/bin/spark-shell --master spark://127.0.0.1:7077 --driver-memory 1g \
    --conf spark.executor.memory=${XMEM_MB}m --conf spark.executor.cores=4 \
    --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
    --conf spark.memory.storageFraction=$SF --conf spark.ui.enabled=false \
    $(printf '%q ' "${EXTRA[@]}") -i $HERE/carichi/pagerank.scala" > "$D/driver.out" 2> "$D/driver.err" < /dev/null &
DRV=$!
sleep 1
grep -qx "$DRV" "$CG/cgroup.procs" || { echo "STOP: driver non nel cgroup" >> "$D/esito.txt"; kill -9 $DRV; exit 9; }

# 6) campionatore ogni secondo
printf 't\tusage\tcache\trss\tmapped_file\tdirty\twriteback\tmeminfo_dirty_kb\tmeminfo_wb_kb\texec_pid\texec_h2_rss_kb\texec_read_bytes\texec_write_bytes\texec_cpu_ticks\n' > "$D/campioni.tsv"
INIZIO=$(date +%s); STATO=finito
while kill -0 $DRV 2>/dev/null; do
  now=$(date +%s.%N)
  st=$(awk '$1=="cache"||$1=="rss"||$1=="mapped_file"||$1=="dirty"||$1=="writeback"{a[$1]=$2} END{printf "%s\t%s\t%s\t%s\t%s",a["cache"],a["rss"],a["mapped_file"],a["dirty"],a["writeback"]}' "$CG/memory.stat")
  mi=$(awk '$1=="Dirty:"{d=$2} $1=="Writeback:"{w=$2} END{printf "%s\t%s",d,w}' /proc/meminfo)
  EP=$(for p in $(cat "$CG/cgroup.procs"); do grep -lq CoarseGrainedExecutorBackend /proc/$p/cmdline 2>/dev/null && echo $p; done | head -1)
  h2=0; rb=0; wb=0; cpu=0
  if [ -n "$EP" ]; then
    h2=$(awk '/\/h2\// {f=1; next} f && /^Rss:/ {s+=$2; f=0} /^[0-9a-f]+-/ {f=0} END {print s+0}' /proc/$EP/smaps 2>/dev/null)
    rb=$(awk '$1=="read_bytes:"{print $2}' /proc/$EP/io 2>/dev/null); wb=$(awk '$1=="write_bytes:"{print $2}' /proc/$EP/io 2>/dev/null)
    cpu=$(awk '{print $14+$15}' /proc/$EP/stat 2>/dev/null)
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$now" "$(cat $CG/memory.usage_in_bytes)" "$st" "$mi" "${EP:-}" "${h2:-0}" "${rb:-0}" "${wb:-0}" "${cpu:-0}" >> "$D/campioni.tsv"
  [ -n "$EP" ] && VISTO_EXEC=1
  if [ $(( $(date +%s) - INIZIO )) -gt "$TMAX" ]; then STATO=tempo_massimo; break; fi
  if [ -z "${VISTO_EXEC:-}" ] && [ $(( $(date +%s) - INIZIO )) -gt 180 ]; then STATO=executor_assente; break; fi
  sleep 1
done
if [ "$STATO" != finito ]; then uccidi_tutto; fi   # tempo massimo o executor assente: si chiude tutto
wait $DRV 2>/dev/null; RC=$?
# Il REPL continua dopo un errore: il giro vale solo se il programma ha stampato PR_SOMMA (pagerank.scala)
if [ "$STATO" = finito ]; then
  if grep -q '^PR_SOMMA ' "$D/driver.out"; then ESITO=ok
  elif grep -q 'System memory .* must be at least' "$D/driver.out" "$D/driver.err" "$D"/work/*/*/stderr 2>/dev/null; then ESITO=configurazione_non_valida
  else ESITO=fallito; fi
else ESITO=$STATO; fi
date +%s.%N > "$D/t_fine_esterno"

# 7) lettura dei contatori di questo cgroup (validi per un solo giro)
{
  echo "conf=$CONF T=$T heap=$HEAP xmem=$XMEM rep=$REP sl=$SL"
  echo "esito=$ESITO stato=$STATO rc_driver=$RC"
  echo "max_usage=$(cat $CG/memory.max_usage_in_bytes) failcnt=$(cat $CG/memory.failcnt)"
  grep oom_kill "$CG/memory.oom_control" | tr '\n' ' '; echo
} > "$D/esito.txt"
cp "$CG/memory.stat" "$D/memory.stat.fine"
cat "$D/esito.txt"

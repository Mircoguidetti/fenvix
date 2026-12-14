#!/usr/bin/env bash
# Passo 1 della prova 19: test di TeraHeap (teraheap/tests/java) con la JVM compilata con gcc 13
# e l'allocatore con MAX_PARTITIONS = 32. Opzioni come teraheap/tests/run.sh (run_tests), cambiano solo:
# H2 in /home/user/lab-th/h2/, H2FileSize = 16 GiB + 32 MiB, TeraHeapSize = H2, Xmx = H1 + H2.
# Prova d'uso dell'H2: picco di Rss della mappatura del file H2 in /proc/<pid>/smaps (campionata ogni 50 ms).
set -u
LAB=/home/user/lab-th
J=$LAB/src/teraheap/jdk17u067/build/linux-x86_64-server-release/images/jdk/bin/java
OUT=${1:-$LAB/passo1}
mkdir -p "$OUT"
unset _JAVA_OPTIONS JAVA_TOOL_OPTIONS
export LD_LIBRARY_PATH=$LAB/src/teraheap/allocator/lib:$LAB/src/teraheap/tera_malloc/lib
H2=17213423616
# Correzione dopo la revisione: ogni test gira in un cgroup di memoria nuovo, figlio di quello della sessione,
# con tetto TT (default 6 GiB) e controllo uso + TT <= 80% del tetto della sessione (il giro 1 non lo aveva).
SESS=/sys/fs/cgroup/memory$(awk -F: '$2=="memory"{print $3}' /proc/self/cgroup)
TT=${TT:-6442450944}
LIM80=$(( $(cat $SESS/memory.limit_in_bytes) * 8 / 10 ))
STRIPE=$(( (256*1024*1024) / (8*1024) ))
printf 'test\trc\tsecondi\th2_rss_kb_max\tmax_usage_cgroup\toom_kill\n' > "$OUT/riepilogo.tsv"
for d in $LAB/tests-out/*/; do
  t=$(basename "$d")
  [ -n "${SOLO:-}" ] && [ "$t" != "$SOLO" ] && continue
  case $t in Array_List) XMS=3;; ClassInstance) XMS=2;; *) XMS=1;; esac   # come tests/run.sh:254-261
  XMX=$(( XMS*1024*1024*1024 + H2 ))
  USO=$(cat $SESS/memory.usage_in_bytes)
  [ $(( USO + TT )) -le $LIM80 ] || { echo "STOP memoria uso=$USO"; exit 3; }
  CG=$SESS/exp19_p1_$$_$t; mkdir "$CG" || exit 4
  echo $TT > "$CG/memory.limit_in_bytes" || exit 5
  start=$(date +%s.%N)
  bash -c "echo \$\$ > $CG/cgroup.procs || exit 9; exec \"\$0\" \"\$@\"" "$J" -server -XX:+UseParallelGC -XX:ParallelGCThreads=4 -XX:+EnableTeraHeap -XX:TeraHeapSize=$H2 \
    -Xmx$XMX -Xms${XMS}g -XX:-UseCompressedOops -XX:-UseCompressedClassPointers \
    -XX:TeraStripeSize=$STRIPE -XX:AllocateH2At=$LAB/h2/ -XX:H2FileSize=$H2 \
    -cp "$d" "$t" > "$OUT/$t.out" 2> "$OUT/$t.err" &
  pid=$!
  max=0
  while kill -0 $pid 2>/dev/null; do
    v=$(awk '/\/h2\// {f=1; next} f && /^Rss:/ {s+=$2; f=0} /^[0-9a-f]+-/ {f=0} END {print s+0}' /proc/$pid/smaps 2>/dev/null)
    [ -n "$v" ] && [ "$v" -gt "$max" ] && max=$v
    sleep 0.05
  done
  wait $pid; rc=$?
  oom=$(awk '$1=="oom_kill"{print $2}' "$CG/memory.oom_control"); maxu=$(cat "$CG/memory.max_usage_in_bytes")
  for p in $(cat "$CG/cgroup.procs"); do kill -9 $p; done; sleep 0.5; rmdir "$CG"
  end=$(date +%s.%N)
  printf '%s\t%s\t%.2f\t%s\t%s\t%s\n' "$t" "$rc" "$(echo "$end - $start" | bc)" "$max" "$maxu" "$oom" >> "$OUT/riepilogo.tsv"
done
cat "$OUT/riepilogo.tsv"

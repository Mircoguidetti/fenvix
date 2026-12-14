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
STRIPE=$(( (256*1024*1024) / (8*1024) ))
printf 'test\trc\tsecondi\th2_rss_kb_max\n' > "$OUT/riepilogo.tsv"
for d in $LAB/tests-out/*/; do
  t=$(basename "$d")
  [ -n "${SOLO:-}" ] && [ "$t" != "$SOLO" ] && continue
  case $t in Array_List) XMS=3;; ClassInstance) XMS=2;; *) XMS=1;; esac   # come tests/run.sh:254-261
  XMX=$(( XMS*1024*1024*1024 + H2 ))
  start=$(date +%s.%N)
  "$J" -server -XX:+UseParallelGC -XX:ParallelGCThreads=4 -XX:+EnableTeraHeap -XX:TeraHeapSize=$H2 \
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
  end=$(date +%s.%N)
  printf '%s\t%s\t%.2f\t%s\n' "$t" "$rc" "$(echo "$end - $start" | bc)" "$max" >> "$OUT/riepilogo.tsv"
done
cat "$OUT/riepilogo.tsv"

#!/bin/bash
# Starts one simulated agent sandbox inside its own memory cgroup and samples its memory every second.
# Usage: run.sh <name> <turns> <wait_min_s> <wait_max_s>
set -u
H=$(cd "$(dirname "$0")" && pwd)
LAB=$(dirname "$H")
REPO=$LAB/repo
NAME=$1; TURNS=$2; WMIN=$3; WMAX=$4
OUT=$LAB/runs/$NAME; mkdir -p "$OUT"
CG=/sys/fs/cgroup/memory/$NAME
mkdir -p "$CG"
# CPU used by everything in the sandbox (to count the cost of rebuilding programs)
CA=/sys/fs/cgroup/cpuacct/$NAME
mkdir -p "$CA"
FIFO=$OUT/lsp.fifo; rm -f "$FIFO"; mkfifo "$FIFO"
: > "$OUT/phases.log"

# Optional: load the "pulizia" hook into every Node program (GC on SIGUSR2). Does nothing until signalled.
if [ "${CLEANHOOK:-}" = "1" ]; then export NODE_OPTIONS="--expose-gc --require $H/gc_hook.cjs"; fi

incg() { sh -c 'echo $$ > '"$CG"'/cgroup.procs; echo $$ > '"$CA"'/cgroup.procs; exec "$@"' sh "$@"; }

export LSP_WARM_FILE=${LSP_WARM_FILE:-$(ls -d "$REPO"/pkgs/core/src/*/index.ts | head -1)}
incg node "$H/lsp_keeper.mjs" "$REPO/node_modules/.bin/tsc" "$REPO/pkgs/core" "$FIFO" "$OUT/lsp.log" > "$OUT/lsp.out" 2>&1 &
# Dev server: test watcher kept running for the whole session, reruns tests on each edit.
(cd "$REPO/pkgs/core" && incg "$REPO/node_modules/.bin/vitest" watch > "$OUT/watch.out" 2>&1) &
sleep 15
incg node "$H/agent.mjs" "$REPO" "$FIFO" "$OUT/phases.log" "$TURNS" "$WMIN" "$WMAX" 7 > "$OUT/agent.out" 2>&1 &
AGENT=$!
# Optional: run the product imitation that compresses memory during waits.
if [ "${MODE:-}" = "squeeze" ]; then
  LSP_FIFO="$FIFO" CORE_DIR="$REPO/pkgs/core" VITEST_BIN="$REPO/node_modules/.bin/vitest" WATCH_OUT="$OUT/watch.out" \
  python3 -I "$H/squeeze.py" "$CG" "$OUT/phases.log" "$OUT/squeeze.tsv" "$(cat $LAB/zram.dev)" > "$OUT/squeeze.out" 2>&1 &
  SQ=$!
fi

echo "ts usage_mb rss_mb cache_mb phase" > "$OUT/mem.tsv"
while kill -0 $AGENT 2>/dev/null; do
  U=$(cat $CG/memory.usage_in_bytes)
  R=$(awk '$1=="total_rss"{print $2}' $CG/memory.stat)
  C=$(awk '$1=="total_cache"{print $2}' $CG/memory.stat)
  P=$(tail -1 "$OUT/phases.log" | awk '{print $2}')
  echo "$(date +%s) $((U/1048576)) $((R/1048576)) $((C/1048576)) ${P:-start}" >> "$OUT/mem.tsv"
  # Every 20 s, during a wait, record who holds the memory.
  if [ "$P" = "wait" ] && [ $(( $(date +%s) % 20 )) -eq 0 ]; then
    echo "== $(date +%s)" >> "$OUT/procs.log"
    for p in $(cat $CG/cgroup.procs); do ps -o rss=,comm=,args= -p $p 2>/dev/null | awk '{printf "%d MB %s %s %s\n", $1/1024, $2, $3, $4}' | cut -c1-140; done >> "$OUT/procs.log"
  fi
  sleep 1
done
[ -n "${SQ:-}" ] && { sleep 1; kill $SQ 2>/dev/null; }
echo -1 > $CG/memory.limit_in_bytes
echo "cpu_ms $(( $(cat $CA/cpuacct.usage) / 1000000 ))" > "$OUT/cpu.txt"
# Stop everything this run started: every process in its own cgroup.
for p in $(cat $CG/cgroup.procs); do kill $p 2>/dev/null; done
sleep 2
for p in $(cat $CG/cgroup.procs); do kill -9 $p 2>/dev/null; done
echo "processes left in cgroup: $(wc -l < $CG/cgroup.procs)"

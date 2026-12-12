#!/bin/bash
# Analisi di una prova "page": partizioni fredde, analisi oggetto per oggetto, pagine, compressione in due modi.
# Uso: analyze.sh <run_dir>
set -e
D=$1; H=$(dirname "$(readlink -f "$0")")
unset _JAVA_OPTIONS JAVA_TOOL_OPTIONS
python3 -I - "$D" <<'PY'
import sys, os
d = sys.argv[1]; r = open(f"{d}/ctl/READY").read()
if "hotFromPart=" in r:
    h = int(r.split("hotFromPart=")[1].split()[0]); cold = range(h)
else:
    hot = r.split("hotDates=[")[1].split("]")[0].split(", "); first = min(hot)
    cold = [int(l.split()[0]) for l in open(f"{d}/ctl/partmap.txt") if l.split()[2] < first]
open(f"{d}/cold_parts.txt", "w").write("\n".join(map(str, cold)) + "\n")
print("partizioni fredde:", len(cold))
PY
RDD=$(grep -o 'rddId=[0-9]*' $D/ctl/READY | cut -d= -f2 || true)
java -Xmx12g -cp /opt/exp3/build HprofCold $D/snap/dump.hprof $D/snap $D/cold_parts.txt $D/ana $RDD > $D/ana.log 2>&1
python3 -I $H/pages.py $D > $D/pages.txt
python3 -I $H/lz4pages.py $D/ana/cold.bin - $D/lz4_cold_pages.npy > $D/lz4_cold.txt
/opt/exp3/zcomp $D/ana/cold.bin $(cat /tmp/zram.dev) > $D/zram_cold.txt
python3 -I $H/lz4pages.py $D/snap/heap.bin $D/snap/present_before.bin > $D/lz4_heap.txt
rm -f $D/ana/cold.bin $D/snap/heap.bin $D/snap/dump.hprof
cat $D/ana/analysis.txt | head -6; cat $D/pages.txt $D/lz4_cold.txt $D/zram_cold.txt $D/lz4_heap.txt

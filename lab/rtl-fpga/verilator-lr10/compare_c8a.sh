#!/bin/bash
# read_c8a.py and read_c8a.awk must print the same lines; writes them in results/aws-c8a-reading.txt. Usage: bash compare_c8a.sh
set -euo pipefail; cd "$(dirname "$0")"; export LC_ALL=C
A=$(mktemp); B=$(mktemp); trap 'rm -f "$A" "$B"' EXIT
python3 -I read_c8a.py > "$A"; awk -f read_c8a.awk results/aws-c8a-2026-12-25.txt ../lavori-lanciabili/synthesis_speed.txt aws/limits.sh aws/prices.txt > "$B"
diff "$A" "$B" && cp "$A" results/aws-c8a-reading.txt && echo "the two ways agree: $(wc -l < "$A") lines"

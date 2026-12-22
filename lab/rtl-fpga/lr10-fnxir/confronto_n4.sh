#!/bin/bash
# lr10-fnxir: le memorie del FNX-IR di lr10 sono quelle lette dal Verilog in N4 (n4-memoria/risultati/o7-lr10-lista.tsv.gz)?
# I pezzi delle macro (mem_R_C/ram) si rimettono insieme per nome. Uso: bash confronto_n4.sh lr10.fnx
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); export LC_ALL=C
zcat "$QUI/../n4-memoria/risultati/o7-lr10-lista.tsv.gz" | awk -F'\t' '$5 ~ /chiptop0\/system\//' \
  | sed -E 's|TestHarness/chiptop0/system/||; s|/Memory$||' | awk -F'\t' '{print $5 "\t" $2}' | sort > $T/n4
awk '$1 == "mem" {n = $3; sub(/^dut\//, "", n); sub(/\/Memory$/, "", n); sub(/\/mem_[0-9]+_[0-9]+\/ram$/, "", n); b[n] += $4 * $5}
     END {for (n in b) print n "\t" b[n]}' "$1" | sort > $T/fnx
echo "memorie logiche dentro DigitalTop: N4 $(wc -l < $T/n4), FNX-IR $(wc -l < $T/fnx); con gli stessi bit: $(comm -12 $T/n4 $T/fnx | wc -l)"
echo "solo in N4 (nome, bit):"; comm -23 $T/n4 $T/fnx
echo "solo nel FNX-IR (nome, bit):"; comm -13 $T/n4 $T/fnx

#!/bin/bash
# Where the time of the UVM program goes, old reader and new, with the tape in place of the engine: at once, and 30 ms after each question that runs the chip (caches gone cold, as in a real run).
# Usage: bash parts.sh TAPE_BIN UVM_OLD_PARTS UVM_NEW_PARTS UVM_OLD UVM_NEW HEX TAPES_DIR STIM_DIR OUT_FILE      (TAPES_DIR/t5_N, STIM_DIR/aN_s1_fgood.stim). The machine must be quiet
# A line for each run: agents, wait, reader, "parts" (the PARTS lines added up, us; wait: only its processor time) or "whole" (cpu_ns without any counter). 5 repetitions, then the medians.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); T=$1; declare -A U=([old-parts]=$2 [new-parts]=$3 [old]=$4 [new]=$5); HEX=$6; D=$7; S=$8; OUT=$9; : > "$OUT.runs"
for rep in 1 2 3 4 5; do for w in 0 30000; do for n in 1 8 22; do for k in old new old-parts new-parts; do
  bash "$HERE/tape.sh" play "$T" "$w" - "${U[$k]}" parts "$HEX" "$n" "$D/t5_$n" "$S/a${n}_s1_fgood.stim" > /dev/null || { echo "BAD RUN $k $n $w"; exit 1; }
  awk -v h="$rep $n $w $k" '/^ATTACH/ {for (i = 2; i < NF; i++) if ($i == "cpu_ns") print h, "cpu", $(i+1) / 1000}
    /^PARTS cpu_waiting/ {print h, "wait", $3; next} /^PARTS/ {for (i = 3; i < NF; i += 2) if ($i != "wait") s[$i] += $(i+1)} END {for (x in s) print h, x, s[x]}' "${U[$k]}/runs/parts.log" >> "$OUT.runs"
done; done; done; done
sort -k2,5 -k6g "$OUT.runs" | awk '{k = $2 " agents, wait " $3 " us, " $4 ", " $5; v[k, ++c[k]] = $6; if (c[k] == 1) o[++m] = k} END {for (i = 1; i <= m; i++) printf "%s: %.0f us\n", o[i], v[o[i], int((c[o[i]] + 1) / 2)]}' > "$OUT"

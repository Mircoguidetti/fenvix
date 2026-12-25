#!/bin/bash
# lr10 with memory and responder inside, converted and compiled for 8 FPGAs exactly as in lr10-program: the fingerprints must be the ones
# saved there, if not it stops. Usage: bash build_lr10.sh     -> W/10x10/chip.fnx, W/10x10/prog.*   (10.4 GB at the most)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); P=$HERE/../lr10-program; W=${W:-/tmp/lr10p}
export DEMO=${DEMO:-/home/claude/ext/demo} FERMO=$W/pinned V4=$W/v4
same() { local f; for f in "$@"; do
  local right; right=$(awk -v n="/tmp/lr10p/10x10/$f" '$2 == n {print $1}' "$P/results/lr10-compile.txt")
  [ -n "$right" ] && [ "$(sha256sum < "$W/10x10/$f" | cut -d' ' -f1)" = "$right" ] || { echo "DIFFERENT fingerprint: $f"; exit 1; }
  echo "same fingerprint as lr10-program: $f"; done; }
LIMIT=${LIMIT:-14} bash "$P/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
same chip.fnx
LIMIT=${LIMIT:-14} bash "$P/compile.sh" "$W/10x10/chip.fnx" "$W/10x10/prog" 18x18 | cut -c1-300
same prog.fnxp.json prog.fnxp.bin prog.fnxm

#!/bin/bash
# FNX-IR to a program for 8 FPGAs with compiler v4 as it is at a5e90ee0 (read from git, outside the repository), then to the text
# form the C++ model reads. Prints what the compiler says, time, peak memory and fingerprints.
# Usage: bash compile.sh CHIP.fnx OUT TORUS [more options of compila4.py]
#        3x3:  bash compile.sh /tmp/lr10p/3x3/chip.fnx /tmp/lr10p/3x3/all 6x6 --tieni-stato-morto
#        lr10: bash compile.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/10x10/prog 18x18
# Writes OUT.fnxp.json, OUT.fnxp.bin, OUT.tolti.txt (state removed), OUT.rapporto.json, OUT.fnxm.
# PYTHON: a Python with kahypar 1.3.7 and numpy 2.2.6. LIMIT: GB of memory for the whole machine.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; PYTHON=${PYTHON:-$S/venv-o8/bin/python}
V4=${V4:-/tmp/lr10p/v4}; chip=$1; out=$2; torus=$3; shift 3
[ -d "$V4/lab" ] || { mkdir -p "$V4"; git -C "$HERE/../../.." archive a5e90ee0 lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$V4"; }
begin=$(date +%s)
python3 "$V4/lab/rtl-fpga/fase1/rocket/misura_albero.py" --tetto "${LIMIT:-12}" "$PYTHON" "$V4/lab/rtl-fpga/compilatore-v4/compila4.py" \
  "$chip" --F 8 --toro "$torus" --memorie-ogni 4 --semi 1 --uscita "$out" "$@"
"$PYTHON" "$HERE/export_program.py" "$V4/lab/rtl-fpga" "$out" "$out.fnxm"
echo "compiled and exported in $(($(date +%s) - begin)) s"
sha256sum "$chip" "$out".fnxp.{json,bin} "$out.fnxm"

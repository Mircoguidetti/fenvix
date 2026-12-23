#!/bin/bash
# K0 from scratch, in a new folder outside the branch: copy of the files at the pinned commit, PicoRV32, cocotb 2.0.1,
# build, tests P1-P10, measurement (redone once if the runs are scattered), sums. It stops at the first error.
# Usage: bash lab/rtl-fpga/installa.sh   then   bash lab/rtl-fpga/cocotb-k0/rerun.sh NEW_FOLDER [no-measure]
# The tests use all the cores for 4-5 minutes; the measurement takes 15 minutes per series and wants the machine free.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
COMMIT=7e39d9e0
PROGRAM=924658ef9f2808830ca0c0b5378d15547c93b2cc52e7508752c1250b1c0f08d0
[ ! -e "$1" ] || { echo "$1 already exists"; exit 1; }
mkdir -p "$1/pinned"; W=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"

REPO=$(git -C "$HERE" rev-parse --show-toplevel)
git -C "$REPO" archive "$COMMIT" lab/rtl-fpga/g0-u0 lab/rtl-fpga/fase1 lab/rtl-fpga/fase2 docs/rtl-fpga/contratti | tar x -C "$W/pinned"
"$FNX_STRUMENTI/venv/bin/python" -I "$W/pinned/lab/rtl-fpga/g0-u0/guscio/prepara_pico.py" "$W/work"
echo "$PROGRAM  $W/work/pico.fnxm" | sha256sum -c -

python3 -m venv "$W/venv"
"$W/venv/bin/pip" -q install --only-binary :all: cocotb==2.0.1 find_libpython==0.5.1
P=$W/venv/bin/python
"$P" "$HERE/k0.py" build "$W/work" "$W/pinned"
"$P" "$HERE/k0.py" test "$W/work"
{ date -u; grep -m1 'model name' /proc/cpuinfo; verilator --version; "$W/venv/bin/pip" freeze; "$P" --version; } > "$W/work/machine.txt"
[ "${2:-}" != no-measure ] || exit 0
if "$P" "$HERE/k0.py" measure "$W/work"; then :; else
  rc=$?; [ $rc -eq 3 ] || exit $rc
  echo "scattered runs: redoing the series once"
  mv "$W/work/measures.csv" "$W/work/measures-first.csv"
  "$P" "$HERE/k0.py" measure "$W/work" || [ $? -eq 3 ]
fi
python3 -I "$HERE/analysis.py" "$W/work/measures.csv" | tee "$W/work/analysis.txt"
awk -f "$HERE/analysis.awk" "$W/work/measures.csv" | tee "$W/work/analysis_awk.txt"

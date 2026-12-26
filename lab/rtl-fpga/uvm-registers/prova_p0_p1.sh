#!/bin/bash
# Closing proof 7 on wrappers with --backdoor. P0: slang reads the wrapper with 0 errors (g4/prova_slang.py). P1: the C side needs
# from outside only svdpi.h (g4/prova_simboli.sh), with uvm_hdl_fnx.cpp too; the functions that the SystemVerilog exports to the C
# (`export "DPI-C"` of the wrapper, and m__uvm_report_dpi of UVM) are given here as empty ones: any other name is an error.
# Usage: bash prova_p0_p1.sh WORK GEN...
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); G=$HERE/../g1-g2; mkdir -p "$1"; W=$(cd "$1" && pwd); shift
e=0; dirs=()
for d in "$@"; do
  n=$(basename "$d"); sv=$(ls "$d"/guscio_*.sv); top=$(basename "$sv" .sv); top=${top#guscio_}
  /home/claude/venv-slang/bin/python -I "$HERE/../g4/prova_slang.py" "$top" "$sv" > "$W/$n.p0" 2>&1; rc=$?
  echo "P0 $n: exit $rc, $(tail -1 "$W/$n.p0")"; [ $rc -eq 0 ] || e=1
  mkdir -p "$W/$n/gen"; dirs+=("$W/$n/gen")
  { cat "$d/guscio_$top.cpp"; echo '#include "uvm_hdl_fnx.cpp"'; echo 'extern "C" {'
    echo 'void m__uvm_report_dpi(int, const char *, const char *, int, const char *, int) {}'
    grep -oE 'export "DPI-C" function \w+' "$sv" | awk '{print $NF}' | sort -u | while read -r f; do
      case $f in *_stop) echo "void $f(const char *) {}" ;; *) echo "int $f() { return 0; }" ;; esac; done
    echo '}'; } > "$W/$n/gen/guscio_$top.cpp"
  [ "$(grep -c 'export "DPI-C"' "$sv")" -eq 3 ] || { echo "$n: not a wrapper of --backdoor"; e=1; }
done
bash "$HERE/../g4/prova_simboli.sh" "$W/p1" "${dirs[@]}" || e=1
echo "P0 and P1 on $# wrappers with --backdoor: exit $e"; exit $e

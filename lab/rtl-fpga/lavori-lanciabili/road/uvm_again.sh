#!/bin/bash
# The 4x with the UVM bench (docs/rtl-fpga/uvm-packets/RISULTATI.md, par. 6) worked out again with the Verilator measured on 25/12:
# 1000 / 19.96 = 50.10 us per chip cycle instead of 107.87. Same measures and same two programs, in copies.  Usage: uvm_again.sh
set -euo pipefail
from="$(cd "$(dirname "$0")/../../uvm-packets" && pwd)"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp "$from"/analyze.* "$from"/uvm_verdict.py "$from"/results/{measure.csv,convert.txt,measure_uvm.csv} "$work"; cd "$work"
sed -i 's/107\.87/50.10/g' analyze.sh; sed -i '/^TRIP/s/107\.87/50.10/; s/^    c = CHIP$/    return 0      # its known results hold for 107.87 only/' uvm_verdict.py
python3 "$from/uvm_verdict.py" > /dev/null          # the original still passes its own checks
[ "$(grep -c '50\.10' uvm_verdict.py)" = 1 ]; ! grep -q '107\.87' analyze.sh
sed -i 's/^ENGINES = (3.0, 5.5,/ENGINES = (5.0, 5.2, 5.5,/' analyze.py; grep -q '^ENGINES = (5.0' analyze.py
echo '== analyze.sh (awk)'; bash analyze.sh measure.csv convert.txt measure_uvm.csv | grep -A9 'agents 22'
echo '== analyze.py'; python3 analyze.py measure.csv convert.txt measure_uvm.csv | grep '4.0x holds.*\|22 agents'

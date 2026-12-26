#!/bin/bash
# Are the chips of the three public UVM benches (U5) accepted by the new Verilog translator? Counts only: the values are NOT compared with Verilator.
# Usage: bash u5_translator.sh NEW_FOLDER [TRANSLATOR_COMMIT]   (1-2 minutes; downloads the three chips, which stay in the folder)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$(cd "$HERE/../../../.." && pwd); mkdir "$1"; W=$(cd "$1" && pwd); C=${2:-3ee90d10}
S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"; B=$R/lab/rtl-fpga/g0-u0/u5/banchi
get() { mkdir -p "$W/$1"; git -C "$W/$1" init -q; git -C "$W/$1" fetch -q --depth 1 "$2" "$3"; git -C "$W/$1" checkout -q FETCH_HEAD; }
get adder https://github.com/cheajguevara/Verilator_UVM 41aed9ff3f99de03dba6046ad0d961e4303bcb1c
get regfile https://github.com/iamavolk/UVM_3.1_Testbench f6afd72589ca4fb7bcdc39d34edab8faf99dc748
get mmu https://github.com/tenstorrent/tt-riscv-mmu-tb b0847b7d0fc7680977fcf64699926adcfe10f7cb
rm -rf "$W/mmu/rtl/openc910"; get mmu/rtl/openc910 https://github.com/akumartt/openc910 f3bbd357013f4eec5c302087565f21f51d4489f4
mkdir "$W/tr"; git -C "$R" archive "$C" lab/rtl-fpga/{traduttore-radice/front,fase1,fase2,n5-clock} docs/rtl-fpga/contratti | tar x -C "$W/tr"
# the files of the chip in one file, in the order of the bench, as g0-u0/u5/banchi/rifai_banchi.sh does
(cd "$W/mmu"; for f in $(sed '/\/\/ Testbench/,$d' filelist.f | grep -v '^//\|^+\|^ *$'); do cat "$f"; echo; done) > "$W/mmu.v"
echo "translator at $C"
size() { echo "$2" > "$W/files.f"; echo "== $1"; "$S/venv/bin/python" -I "$HERE/../new_translator_size.py" "$W/tr/lab/rtl-fpga/traduttore-radice/front" "$W/files.f" "$1" "$3" ''; }
size adder "$W/adder/rtl/adder.sv" clk=2
size regfile_porte "$W/regfile/tb/regfile_if.sv $W/regfile/tb/regfile.sv $B/regfile_porte.sv" clk=2
size ct_mmu_top "$W/mmu.v" forever_cpuclk=2
echo "== converter of today on regfile_porte"
(cd "$R/lab/rtl-fpga"; "$S/venv/bin/python" -I n5-clock/fnxir2/converti2.py verilog --top regfile_porte "$W/regfile/tb/regfile_if.sv" "$W/regfile/tb/regfile.sv" "$B/regfile_porte.sv" --clock clk=2 -o "$W/r.fnx2" 2>&1 | tail -1 | cut -c1-330) || true
size regfile "$W/regfile/tb/regfile_if.sv $W/regfile/tb/regfile.sv" clk=2
# the same on the MMU takes 3 minutes and 4 GB, so it is run by hand, from lab/rtl-fpga:
#   $S/venv/bin/python -I n5-clock/fnxir2/converti2.py verilog --top ct_mmu_top $W/mmu.v --clock forever_cpuclk=2 -o $W/mmu.fnx2
# what stops today: the wrapper of an asynchronous reset, from Verilog and from the version 0 made by abbassa.py
echo "== genera.py on adder"; cd "$R/lab/rtl-fpga"; P=("$S/venv/bin/python" -I); A=$W/adder/rtl/adder.sv
"${P[@]}" n5-clock/fnxir2/converti2.py verilog --top adder "$A" --clock clk=2 -o "$W/adder.fnx2"; "${P[@]}" n5-clock/fnxir2/abbassa.py "$W/adder.fnx2" -o "$W/adder.fnx"
"${P[@]}" g1-g2/genera.py --top adder --verilog "$A" -o "$W/g1" 2>&1 | tail -1 || true
"${P[@]}" g1-g2/genera.py --top adder --fnx "$W/adder.fnx" --verilog "$A" -o "$W/g2" 2>&1 | tail -1 || true

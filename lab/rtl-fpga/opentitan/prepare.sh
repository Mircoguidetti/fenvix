#!/bin/bash
# Downloads OpenTitan Earl Grey, the version of the public VCS report of 2025-02-08, and joins its Verilator top in one file that Verilator accepts.
# Usage: bash prepare.sh EMPTY_FOLDER      (the files of OpenTitan never enter this repository)
set -eu
here=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; cd "$1"; [ -z "$(ls -A)" ] || { echo "the folder is not empty"; exit 2; }
command -v verilator > /dev/null || { echo "verilator is not in the PATH: source /home/claude/strumenti/ambiente.sh"; exit 2; }
commit=9f20940d494a223cc950a5b98f748fb28109d458
git init -q ot; git -C ot fetch -q --depth 1 https://github.com/lowRISC/opentitan "$commit"; git -C ot checkout -q FETCH_HEAD
python3 -m venv venv; venv/bin/pip install -q --only-binary :all: pyyaml==6.0.2
venv/bin/python -I "$here/../mercato/uvm/elenco_file.py" ot lowrisc:systems:chip_earlgrey_verilator default tool_verilator > found.f
# FuseSoC writes the primitives prim_X that choose a technology: here each is the generic one with its name
mkdir gen; for f in ot/hw/ip/prim_generic/rtl/prim_generic_*.sv; do
  b=$(basename "$f" .sv); case $b in *_pkg) ;; *) sed 's/\bprim_generic_\([a-z0-9_]*\)\b/prim_\1/g' "$f" > "gen/${b/prim_generic_/prim_}.sv";; esac; done
echo 'package prim_pkg; typedef enum integer { ImplGeneric, ImplXilinx, ImplXilinx_ultrascale, ImplBadbit } impl_e; endpackage' > gen/prim_pkg.sv
pinmux=$(ls ot/hw/top_earlgrey/ip/pinmux/rtl/autogen/*_pkg.sv ot/hw/top_earlgrey/ip/pinmux/rtl/autogen/*_top.sv | tr '\n' ' ')
{ grep '^+incdir' found.f; echo gen/prim_pkg.sv
  grep -v '^+incdir' found.f | awk -v P="$pinmux" '/ip\/pinmux\/rtl\/pinmux_pkg.sv/ {n = split(P, a, " "); for (i = 1; i <= n; i++) print a[i]}
    /otp_ctrl_reg_pkg.sv/ {print "ot/hw/ip/prim/rtl/prim_otp_pkg.sv"} {print}'
  ls gen/*.sv; echo ot/hw/top_earlgrey/ip_autogen/flash_ctrl/rtl/flash_ctrl_prim_reg_top.sv; echo ot/hw/ip/otp_ctrl/rtl/otp_ctrl_prim_reg_top.sv; } | awk '!s[$0]++' > chip.f
verilator -E -P -DSYNTHESIS -DAST_BYPASS_CLK=1 -DIBEX_CUSTOM_PMP_RESET_VALUES=1 -DPRIM_DEFAULT_IMPL=prim_pkg::ImplGeneric -f chip.f > all.sv
verilator --lint-only -Wno-fatal -Wno-lint -Wno-style --top-module chip_earlgrey_verilator all.sv > lint.txt 2>&1 || { grep %Error lint.txt; exit 1; }
wc -l all.sv

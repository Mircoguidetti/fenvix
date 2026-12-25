#!/bin/bash
# U3, first question: does Verilator 5.054 run UVM 2020.3.2 with DPI and with our own uvm_hdl_* functions? Usage: bash backdoor.sh NEW_FOLDER (1 minute)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"; T=$S/src-verilator/test_regress/t
mkdir "$1"; cd "$1"
printf '#include <stdlib.h>\nextern "C" {\n' > rest.cc
for f in uvm_dpi.h uvm_common.c uvm_regex.cc uvm_svcmd_dpi.c; do echo "#include \"$T/uvm/v2020_3_2/dpi/$f\"" >> rest.cc; done; echo '}' >> rest.cc
verilator --binary -j 4 --vpi --timing -Wno-fatal -Wno-lint -Wno-style --top-module t +incdir+"$T/.." "$T/uvm/uvm_pkg_all_v2020_3_2_dpi.svh" \
  "$HERE/backdoor.sv" "$HERE/backdoor.cc" rest.cc -CFLAGS -O0 > build.log 2>&1 || { grep -i error build.log; exit 1; }
./obj_dir/Vt > run.log 2>&1; grep -E 'WRITE|READ|RAW|force|UVM_ERROR :|UVM_FATAL :' run.log

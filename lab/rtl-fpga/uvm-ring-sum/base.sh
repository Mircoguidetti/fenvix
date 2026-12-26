#!/bin/bash
# What this folder reads and does not change, taken from git at fixed commits and put outside the repository: the engine model, uvm-attach and uvm-packets as they
# were when uvm-attach was measured, the converter, the compiler. Source it: it sets BASE (lab/rtl-fpga at df25dcc4), FERMO, V4, FNX_STRUMENTI.
export BASE_DIR=${BASE_DIR:-/tmp/ua/base} FERMO=${FERMO:-/tmp/fermo} V4=${V4:-/tmp/ua/v4} FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}
_repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel 2>/dev/null || true)      # not needed if they have already been taken
_take() { [ -d "$2/lab" ] || { mkdir -p "$2.new" && git -C "$_repo" archive "$1" lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$2.new" && mv -T "$2.new" "$2"; }; }
_take df25dcc4 "$BASE_DIR" && _take 8581e1fc "$FERMO" && _take a5e90ee0 "$V4" || { echo "cannot take the fixed commits"; exit 1; }
export BASE=$BASE_DIR/lab/rtl-fpga

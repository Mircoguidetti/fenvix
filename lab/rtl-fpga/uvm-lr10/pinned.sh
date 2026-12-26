#!/bin/bash
# base.sh of uvm-ring-sum, and lr10-v4-run (run_v4.cpp, export.py) at the fixed commit a3d95b49 of claude/project-thread-jg0mhu, that is not on claude/agenti yet. Source it: V4RUN is the folder.
source "$(dirname "${BASH_SOURCE[0]}")/../uvm-ring-sum/base.sh"
export V4RUN=${V4RUN:-/tmp/ul/v4run}; V4RUN_COMMIT=a3d95b49e26455142dc740f8c7ff2a4f44b8f50e
if [ ! -d "$V4RUN/lab" ]; then
  git -C "$_repo" cat-file -e $V4RUN_COMMIT 2>/dev/null || git -C "$_repo" fetch -q origin claude/project-thread-jg0mhu
  mkdir -p "$V4RUN.new" && git -C "$_repo" archive $V4RUN_COMMIT lab/rtl-fpga/lr10-v4-run | tar x -C "$V4RUN.new" && mv -T "$V4RUN.new" "$V4RUN" || { echo "cannot take the fixed commit"; exit 1; }
fi
export V4RUN_DIR=$V4RUN/lab/rtl-fpga/lr10-v4-run
# export.py looks for multi-fpga beside itself: this repository's
[ -e "$V4RUN/lab/rtl-fpga/multi-fpga" ] || ln -s "$(cd "$(dirname "${BASH_SOURCE[0]}")/../multi-fpga" && pwd)" "$V4RUN/lab/rtl-fpga/multi-fpga"

#!/bin/bash
# The compiled lr10 from random states against the interpreter, every register and memory at every cycle: once with every input random
# (esegui_grande.py as it is), once with the reset low. Usage: bash states_lr10.sh [CYCLES]       after setup.sh and build_lr10.sh
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; W=${W:-/tmp/lr10p}; p=$W/10x10/prog; n=${1:-60}
run() { "$S/venv-o8/bin/python" "$HERE/random_states.py" "$W/v4/lab/rtl-fpga" "$@"; }
run "$W/10x10/chip.fnx" "$p" --tolti "$p.tolti.txt" --cicli "$n" --a-caso 1 --ogni 10
run --low reset "$W/10x10/chip.fnx" "$p" --tolti "$p.tolti.txt" --cicli "$n" --a-caso 2 --ogni 10

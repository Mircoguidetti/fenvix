#!/bin/bash
# The compiled lr10 from random states against the interpreter, every register and memory at every cycle: once with every input random
# (esegui_grande.py as it is), once with the reset low. With LONG=N also N cycles with new registers at every one, reset low, the series that sees
# the most faults on the 3x3. Usage: [LONG=300] bash states_lr10.sh [CYCLES]       after setup.sh and build_lr10.sh. CYCLES 0: only the long one
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; W=${W:-/tmp/lr10p}; p=$W/10x10/prog; n=${1:-60}
run() { "$S/venv-o8/bin/python" "$HERE/random_states.py" "$W/v4/lab/rtl-fpga" "$@"; }
[ "$n" != 0 ] || [ "${LONG:-0}" != 0 ] || { echo "nothing to run: CYCLES is 0 and LONG is not set"; exit 1; }
[ "$n" = 0 ] || {
run "$W/10x10/chip.fnx" "$p" --tolti "$p.tolti.txt" --cicli "$n" --a-caso 1 --ogni 10
run --reset-low "$W/10x10/chip.fnx" "$p" --tolti "$p.tolti.txt" --cicli "$n" --a-caso 2 --ogni 10; }
[ "${LONG:-0}" = 0 ] || run --reset-low "$W/10x10/chip.fnx" "$p" --tolti "$p.tolti.txt" --cicli "$LONG" --a-caso 3 --ogni 1

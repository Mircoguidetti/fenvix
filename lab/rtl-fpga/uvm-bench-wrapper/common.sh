# Sourced by every script. The code of the bench, of the wrapper and of the converter is read at fixed commits, from git and
# not from the working tree: another job changes lab/rtl-fpga/g1-g2 at the same time.
# No script deletes anything: each one makes a new folder and stops if it is already there.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel)
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti} FERMO=${FERMO:-/tmp/fermo-8581e1fc} PINNED=${PINNED:-/tmp/pinned-73e28dc2}
source "$FNX_STRUMENTI/ambiente.sh"
pin() { # COMMIT FOLDER
  [ ! -d "$2" ] || return 0
  local t; t=$(mktemp -d "$2.XXXX"); git -C "$ROOT" archive "$1" lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$t"; mv -T "$t" "$2"
}
pin 73e28dc2 "$PINNED"; pin 8581e1fc "$FERMO"
BENCH=$PINNED/lab/rtl-fpga/uvm-reference-bench; G12=$PINNED/lab/rtl-fpga/g1-g2; LR10=$PINNED/lab/rtl-fpga/lr10-fnxir
ENGINE=$PINNED/lab/rtl-fpga/fase2/modello/motore.cpp; PY=$FNX_STRUMENTI/venv/bin/python
# Error text can quote the chip, which has no license: on a GitHub machine, whose log is public, only its size is printed.
quote() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "error text not shown here: $(wc -l) lines"; else cat; fi; }
guard() { local e; e=$("$@" 2>&1 >&3) || { quote <<< "$e" >&2; exit 1; }; } 3>&1     # a command whose errors go through quote

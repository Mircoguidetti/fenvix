#!/bin/bash
# One line of checks.txt on a free standard machine:
#   lr10 SPLIT SEED lane|none|keep        the program of lr10 is the one of golden_lr10.txt
#   lr10-record COMMIT SPLIT SEED KIND    prints the fingerprints that the compiler of that commit gives, to be written there
#   python FILE.py ARGUMENTS              a proof of this folder (tests.py, fingerprints.py, faults.py, coverage_check.py)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); what=$1; shift
echo "COMPILER $(git -C "$HERE" rev-parse HEAD)"
[ "$what" != lr10 ] || exec bash "$HERE/lr10.sh" "$@" golden
if [ "$what" = lr10-record ]; then
  before=$HERE/../../multi-fpga-before; mkdir "$before"; git -C "$HERE/../../../.." archive "$1:lab/rtl-fpga/multi-fpga" | tar x -C "$before"; shift
  M=$before exec bash "$HERE/lr10.sh" "$@" record
fi
[ "$what" = python ] || { echo "lr10, lr10-record or python, not $what"; exit 1; }
S=${FNX_STRUMENTI:?}; mkdir -p "$S"
DEST=$S bash "$HERE/../../installa.sh" > "$S/tools.log" 2>&1 || { tail -20 "$S/tools.log"; exit 1; }
[ -d "$S/venv-o8" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
source "$S/ambiente.sh"; cd "$HERE/.."; date -u
"$S/venv-o8/bin/python" -B "$@"; date -u

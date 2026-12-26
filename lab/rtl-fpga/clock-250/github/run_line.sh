#!/bin/bash
# One line of run.txt: `real|five|new|new5|split5 FOLDER COMMAND...`. The copy, when there is one, goes to $COPY.
#   new, new5   as real and five, with the files of clock-250/rtl in place of those of the circuit: only before the graft
#   split5      as five, with the core of core_split.py: a proposal
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../../../.." && pwd); COPY=${COPY:-/tmp/clock-250-copy}
read -r KIND DIR COMMAND <<< "$1"
make_copy() { python3 "$HERE/../stages_copy.py" "$COPY" "$@"; ROOT=$COPY; }
case $KIND in
  real) ;;
  five) make_copy;;
  new) make_copy --keep-stages --rtl "$HERE/../rtl";;
  new5) make_copy --rtl "$HERE/../rtl";;
  split5) make_copy; python3 "$HERE/../core_split.py" "$COPY";;
  *) echo "unknown: $KIND"; exit 2;;
esac
cd "$ROOT/lab/rtl-fpga/$DIR"
exec bash -c "${COMMAND//'$COPY'/$COPY}"

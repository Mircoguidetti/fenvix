#!/bin/bash
# One line of run.txt on a free standard machine. Usage: bash job.sh whole SPLIT SEED lane|none LEVELS
#   whole: lr10 compiled, then the whole run (run_lr10.sh)
set -euo pipefail
A=$(cd "$(dirname "$0")/.." && pwd); mkdir -p "$W"
bash "$A/../installa.sh" > "$W/tools.log" 2>&1 || { tail -20 "$W/tools.log"; exit 1; }
bash "$A/setup.sh"
case $1 in
  whole) bash "$A/build_lr10.sh" "$2" "$3" "$4" "$5" 3; date -u; bash "$A/run_lr10.sh" "$4" 4; date -u;;
  *) echo "unknown job"; exit 2;;
esac

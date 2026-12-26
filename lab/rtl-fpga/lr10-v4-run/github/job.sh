#!/bin/bash
# One line of run.txt on a free standard machine. Usage: bash job.sh JOB ...
#   whole SPLIT SEED lane|none LEVELS   lr10 compiled, then the whole run (run_lr10.sh), then windows of it with delays and against the interpreter of the chip
#   six delays | six host | six faults lane|none     the proofs on the 6-core chip; each one begins with the whole comparison (check_3x3.sh)
#   random                              the random circuits
set -euo pipefail
A=$(cd "$(dirname "$0")/.." && pwd); mkdir -p "$W"
bash "$A/../installa.sh" > "$W/tools.log" 2>&1 || { tail -20 "$W/tools.log"; exit 1; }
bash "$A/setup.sh"; source "$A/env.sh"; d=$W/3x3
case "$1" in
  whole)
    bash "$A/build_lr10.sh" "$2" "$3" "$4" "$5" 3; date -u; bash "$A/run_lr10.sh" "$4" 4; date -u;;
  random) $PY "$A/check_random.py" --count 1000 --from 2000;;
  six)
    bash "$A/build_3x3.sh"; bash "$A/check_3x3.sh"; date -u
    case "$2" in
      delays) for kind in none lane; do WORDS=$d/short.hex bash "$A/windows.sh" "$d/$kind" "$d/short.$kind" 100 4 8000 24000 40000 56000 72000; date -u; done;;
      host)
        make -s -C "$A/../host-v4" build/tests.so build/model.so
        "$W/run_v4" "$d/none.run" "$d/short.hex" --cycles 83400 --state "$d/host.state" > /dev/null || [ $? = 3 ]
        for seed in 1 2 3; do echo "$A/host_run.py $d/none $d/short.hex $d/short.none.txt $d/host.state --cycles 83400 --seed $seed"; done | xargs -P 3 -I{} bash -c "$PY {} || { echo 'WRONG: {}'; exit 1; }";;
      faults) $PY "$A/faults.py" "$3";;
      *) echo "unknown job"; exit 2;;
    esac;;
  *) echo "unknown job"; exit 2;;
esac

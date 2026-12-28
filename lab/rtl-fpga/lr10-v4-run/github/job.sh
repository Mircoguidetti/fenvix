#!/bin/bash
# One line of run.txt on a free standard machine. Usage: bash job.sh JOB ...
#   whole SPLIT SEED lane|none LEVELS     lr10 compiled, then the whole run (run_lr10.sh)
#   windows SPLIT SEED lane|none LEVELS CYCLE [CASE]   the same program, compiled again: from CYCLE with delays and against the interpreter of the chip (windows_lr10.sh). CASE: only longest, over or random
#   first SPLIT SEED lane|none LEVELS     the same program: faults that have to be seen; without the lane the host program too (first_lr10.sh)
#   six delays | six host (and the test of run_lr10.sh) | six faults lane|none     the proofs on the 6-core chip; each one begins with the whole comparison (check_3x3.sh)
#   random                              the random circuits
set -euo pipefail
A=$(cd "$(dirname "$0")/.." && pwd); mkdir -p "$W"
for again in 60 180 0; do                                             # a download may fail; what is there already is not made again
  bash "$A/../installa.sh" > "$W/tools.log" 2>&1 && break
  tail -20 "$W/tools.log"; [ $again != 0 ] || exit 1; sleep $again
done
bash "$A/setup.sh"; source "$A/env.sh"; d=$W/3x3
case "$1" in
  whole)
    bash "$A/build_lr10.sh" "$2" "$3" "$4" "$5" $([ "$4" = lane ] && echo 3 || echo 2); date -u; MINUTES=$((335 - SECONDS / 60)) bash "$A/run_lr10.sh" "$4" 4; date -u;;
  windows) [ "$6" -le 60000 ] || { echo "too far for 6 hours: $6"; exit 1; }
    bash "$A/build_lr10.sh" "$2" "$3" "$4" "$5" $([ "$4" = lane ] && echo 3 || echo 2); date -u; [ -z "${7:-}" ] || export CASES=$7 PARALLEL=1; bash "$A/windows_lr10.sh" "$4" "$6"; date -u;;
  first) bash "$A/build_lr10.sh" "$2" "$3" "$4" "$5" $([ "$4" = lane ] && echo 3 || echo 2); date -u; bash "$A/first_lr10.sh" "$4"; date -u;;
  random) $PY "$A/check_random.py" --count 1000 --from 2000;;
  six)
    bash "$A/build_3x3.sh"; bash "$A/check_3x3.sh"; date -u
    case "$2" in
      delays) for kind in none lane; do CHIP=$d/chip.fnx WORDS=$d/short.hex bash "$A/windows.sh" "$d/$kind" "$d/short.$kind" 100 4 8000 24000 40000 56000 72000; date -u; done;;
      host)
        bash "$A/test_run_lr10.sh"; date -u
        make -s -C "$A/../host-v4" build/tests.so build/model.so
        for seed in 1 2 3; do echo "$A/host_run.py $d/none $d/short.hex $d/short.none.txt $d/short.none.state --cycles $(wc -l < "$d/short.none.marks") --seed $seed"; done | xargs -P 3 -I{} bash -c "$PY {} || { echo 'WRONG: {}'; exit 1; }";;
      faults) $PY "$A/faults.py" "$3";;
      *) echo "unknown job"; exit 2;;
    esac;;
  *) echo "unknown job"; exit 2;;
esac

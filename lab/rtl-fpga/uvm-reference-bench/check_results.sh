#!/bin/bash
# Says if the result files of run_all.sh are what they must be. Usage: bash check_results.sh RESULTS_DIR. Exit 1 at the first wrong one.
set -uo pipefail
R=$1
count() { grep -cE "$1" "$R/$2" 2>/dev/null || true; }
must() { # WHAT EXPECTED FOUND
  if [ "$2" != "$3" ]; then echo "NOT AS EXPECTED: $1: expected $2, found ${3:-nothing}"; exit 1; fi
  echo "ok: $1: $3"
}
CLEAN='^PASS .*errors 0 fatal 0 warnings 0 '
must "3x3 good runs"                       16 "$(count '^(PASS|FAIL)' 3x3-good.txt)"
must "3x3 good runs clean"                 16 "$(count "$CLEAN" 3x3-good.txt)"
must "5x5 good runs"                        9 "$(count '^(PASS|FAIL)' 5x5-good.txt)"
must "5x5 good runs clean"                  9 "$(count "$CLEAN" 5x5-good.txt)"
must "faulty chip with no fault clean"      4 "$(count "$CLEAN.*FAULT 0 applied 0 times" 3x3-faults.txt)"
# every fault acted, and with 8 agents the check named in the plan saw it
i=0
for id in TIMEOUT COHERENCE DATA RESULT TRAFFIC PROTOCOL DATA; do
  i=$((i + 1))
  must "fault $i seen as $id with 8 agents" 1 "$(count "^FAIL . agents 8 .*fatal 0.*\\[$id\\].*FAULT $i applied [1-9]" 3x3-faults.txt)"
  must "fault $i acted in every run"        4 "$(count "FAULT $i applied [1-9]" 3x3-faults.txt)"
done
must "ports used by the bench that differ, 3x3 and lr10" 1 "$(count '^ports used by the bench that differ: 0$' ports-3x3-lr10.md)"
echo "ALL CHECKS AS EXPECTED"

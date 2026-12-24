#!/bin/bash
# Proves that check_results.py stops on wrong results. Usage: bash test_check_results.sh RESULTS_DIR (right results; only a copy is changed)
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$1; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; bad=0
try() { # EXPECTED_EXIT WHAT COMMAND
  rm -rf "$T/r"; cp -r "$R" "$T/r"; (cd "$T/r" && eval "$3")
  python3 -I "$HERE/check_results.py" "$T/r" > "$T/out"; rc=$?
  [ $rc = "$1" ] || bad=1
  [ "$1" = 0 ] || ! diff -rq "$R" "$T/r" > /dev/null || { bad=1; echo "the change did nothing:"; }
  echo "exit $rc, expected $1 | $2 | $(head -1 "$T/out" | cut -c1-150)"
}
F=3x3-faults.txt
try 0 "nothing changed" true
try 1 "one good 3x3 run fails" "sed -i '1s/^PASS/FAIL/' 3x3-good.txt"
try 1 "all good 3x3 runs fail" "sed -i 's/^PASS/FAIL/' 3x3-good.txt"
try 1 "one warning on the 5x5" "sed -i '3s/warnings 0/warnings 1/' 5x5-good.txt"
try 1 "a 5x5 run is missing" "sed -i 1d 5x5-good.txt"
try 1 "all 3x3 runs with 1 agent" "sed -i 's/agents [248]/agents 1/' 3x3-good.txt"
try 1 "all 5x5 runs with 14 agents" "sed -i 's/agents 2[24]/agents 14/' 5x5-good.txt"
try 1 "fault 2: the simulator did not start" "sed -i 's/^FAIL | agents 8 .*+FAULT=2 .*/FAIL | agents 8 | seed 1 | +FAULT=2 | no end | errors ? fatal ? warnings ? | | | exit 127/' $F"
try 1 "fault 6 seen by another check" "sed -i 's/PROTOCOL/RESULT/' $F"
try 1 "fault 6 not seen with 4 agents" "sed -i '/agents 4 .*+FAULT=6 /{s/^FAIL/PASS/;s/errors 1/errors 0/;s/.PROTOCOL. 1//}' $F"
try 1 "fault 1 not seen with 1 agent" "sed -i '/agents 1 .*+FAULT=1 /s/^FAIL/PASS/' $F"
try 1 "fault 3 did not act" "sed -i 's/FAULT 3 applied [0-9]*/FAULT 3 applied 0/' $F"
try 1 "the check on shared data never worked" "sed -i 's/, shared [0-9]*,/, shared 0,/' checks-and-silence.txt"
try 1 "checks file empty" ": > checks-and-silence.txt"
try 1 "ports file empty" ": > ports-3x3-lr10.md"
try 1 "fault 4 seen, then a fatal and a crash" "sed -i '/agents 8 .*+FAULT=4 /{s/fatal 0/fatal 1/;s/exit 0/exit 134/}' $F"
try 1 "lr10 with 22 agents fails" "sed -i '/agents 22 /s/^PASS/FAIL/' lr10.txt"
try 1 "lr10 with many warnings" "sed -i 's/warnings [01]/warnings 99/' lr10.txt"
try 1 "lr10 with other options" "sed -i 's/+WINDOW=100000/+WINDOW=999999999/' lr10.txt"
try 1 "lr10 did not finish" "sed -i 's/test finished at/stopped at/' lr10.txt"
try 1 "a good 3x3 run crashed" "sed -i '2s/exit 0/exit 134/' 3x3-good.txt"
try 1 "a good 3x3 run names an error" "sed -i '2s/warnings 0 | |/warnings 0 | [DATA] 9 |/' 3x3-good.txt"
try 1 "no files" "rm -f ./*"
[ $bad = 0 ] && echo "ALL $(grep -c '^try 1' "$0") WRONG RESULTS STOPPED" || { echo "THE CHECKER IS WRONG"; exit 1; }

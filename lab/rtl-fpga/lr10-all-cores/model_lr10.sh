#!/bin/bash
# The whole lr10 in the engine model, all 97 cores at work, from reset to the end of the test, against the published chip in Verilator, which
# ran on another machine and left only fingerprints (expected.txt): both buses at every cycle, then the 64 KiB memory.
# Usage: bash model_lr10.sh EXPECTED.txt [THREADS]       after setup.sh and build_lr10.sh
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); P=$HERE/../lr10-program; W=${W:-/tmp/lr10p}; expected=$1; t=$W/10x10/all
python3 -I "$HERE/bus_fingerprint.py" --check "$expected"
export RUN_MODEL=$W/run_model
read -r _ cores laps reps < <(grep '^size ' "$expected"); python3 -I "$HERE/make_program.py" "$t.hex" "$cores" "$laps" "$reps"
[ "$(sha256sum < "$t.hex" | cut -d' ' -f1)" = "$(sed -n 's/^words //p' "$expected")" ] || { echo "not the expected program"; exit 1; }
cycles=$(sed -n 's/^cycles //p' "$expected")
bash "$P/run_long.sh" "$W/10x10/prog.fnxm" "$t.hex" "$t" 20000 $((cycles + 5000)) "${2:-4}" && code=0 || code=$?
grep -E "test_done|cycles in|STOPPED|TROUBLE" "$t.log" | cut -c1-300
python3 -I "$HERE/bus_fingerprint.py" "$t.txt" --expect "$expected"      # also when the model stopped: says where
[ $code = 0 ] || { echo "the model did not end well: $code"; exit 1; }
{ echo "== mt-mm_all"; sed -n 's/^prints /N4A4 /p' "$expected"; } > "$t.count"      # the form check_memory.py reads
python3 -I "$P/check_memory.py" "$W/10x10/prog" "$t.state" "$t.count" all "$t.hex"
python3 -I "$HERE/moved.py" "$W/10x10/prog" "$t.new" "$cores"                       # run_long.sh leaves the last save there
sha256sum "$t.txt" "$t.state" | sed "s#$W/##"

#!/bin/bash
# Does run_lr10.sh say "right" only when it is? Tried on the program of the 6-core chip without the lane, with the fingerprints of the published 6-core chip as expected.txt:
# the right run, stopped twice and started again; a second launch after the end; and what it has to refuse. Usage: bash test_run_lr10.sh      after check_3x3.sh
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; A=$LAB/lr10-all-cores; d=$W/3x3; t=$W/test-run; rm -rf "$t"; mkdir -p "$t/lr10"
bash "$A/run_published.sh" "$W/original-3x3" "$d/short.hex" "$t/bus" > "$t/log"
{ echo "size 6 2 32"; echo "words $(sha256sum < "$d/short.hex" | cut -d' ' -f1)"; sed -n 's/^@ *\([0-9]*\): Test passed.*/cycles \1/p; s/^N4A4 /prints /p' "$t/log"; python3 -I "$A/bus_fingerprint.py" "$t/bus"; } > "$t/expected.txt"
for x in fnxp.json fnxp.bin fnxc.bin run; do [ ! -f "$d/none.$x" ] || cp "$d/none.$x" "$t/lr10/"; done; cp "$W/run_v4" "$t/"
o=$t/lr10/none.all
spoil() { python3 -I -c "import re,sys; t=open(sys.argv[1]).read(); u=re.sub(sys.argv[2], lambda m: m.group()[:-1] + ('1' if m.group()[-1] == '0' else '0'), t, count=1, flags=re.M); assert t != u; print(end=u)" "$t/expected.txt" "$1" > "$t/e.txt"; }
new() { rm -f "$o".*; cp "$d/none.run" "$t/lr10/none.run"; cp "$t/expected.txt" "$t/e.txt"; }
run() { env W="$t" EXPECTED="$t/e.txt" STEP=30000 "$@" bash "$HERE/run_lr10.sh" none 4 > "$t/said" 2>&1; }
right() { shift; run "$@" && grep -q '^THE WHOLE RUN IS RIGHT$' "$t/said" || { cat "$t/said"; echo "WRONG: a right run is refused"; exit 1; }; }
refused() { local name=$1 why=$2; shift 2; if run "$@" || grep -q '^THE WHOLE' "$t/said"; then cat "$t/said"; echo "WRONG, not refused: $name"; exit 1; fi
  grep -q "$why" "$t/said" || { cat "$t/said"; echo "WRONG, refused for another reason: $name"; exit 1; }; echo "refused: $name ($(grep -m1 "$why" "$t/said" | cut -c1-150))"; }
new; refused "no time left" "NOT FINISHED" MINUTES=0
run LIMIT_CYCLES=30000; grep -q '^A TRIAL' "$t/said"; if grep -q 'THE WHOLE' "$t/said"; then exit 1; fi; echo "a trial says that it is one"
right "the rest" ; echo "right: from the cycle of the trial to the end"
right "again"; echo "right: the same command again, with every comparison"; cp "$t/said" "$t/right"
sha256sum < "$o.marks" | cmp - <(sha256sum < "$d/short.none.marks"); echo "the marks of the whole run"
while IFS='|' read -r name why line; do
  if [ "$name" = "the test never ends" ]; then sed 's/^cycles .*/cycles 73000/' "$t/expected.txt" > "$t/e.txt"; else spoil "$line"; fi      # the run stops at 78,000
  case "$name" in *beginning*) rm -f "$o".*;; esac                   # the others go on from the last machine saved
  refused "$name" "$why"; refused "$name, launched again" "$why\|without the end"
done <<'END'
the test never ends|test_done never comes|
the last cycles are different|DIFFERENT: first in block 80000|^block 80000.*$
the memory is different|DIFFERENT memory|64KiB .*$
a difference at the beginning, after the first piece|DIFFERENT: block 10000|^block 10000.*$
END
new; run LIMIT_CYCLES=30000; $PY "$HERE/export.py" "$d/none" "$t/lr10/none.run" --fault 1 > /dev/null; refused "another program with the files of the first" "of another program"
rm -rf "$t"; echo "run_lr10.sh: ALL RIGHT"

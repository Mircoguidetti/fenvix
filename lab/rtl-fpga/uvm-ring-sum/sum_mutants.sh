#!/bin/bash
# Can sum_test fail? Mistakes put in the logic or in the reader, one at a time, in a copy: each must end in a false alarm or in a missed fault, never in a good run.
# Usage: bash sum_mutants.sh LOGIC_DIR WORK_DIR      (LOGIC_DIR: rtl/convert.sh LOGIC_DIR 2)       Exit 0 only if every mistake is found
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; L=$(cd "$1" && pwd); mkdir -p "$2"; export L W=$(cd "$2" && pwd) HERE
one() {     # NAME, then for each change FILE OLD NEW
  n=$1; shift
  d=$W/$n; rm -rf "$d"; mkdir -p "$d"; cp -r "$HERE"/{rtl,*.sh,*.h,*.cpp,*.sv} "$d/"
  python3 -I - "$d" "$@" <<'P' || { echo "$n: NOT PUT IN"; return; }
import sys
d, a = sys.argv[1], sys.argv[2:]
for f, old, new in zip(a[::3], a[1::3], a[2::3]):
    if not f:
        continue
    s = open(f'{d}/{f}').read()
    if s.count(old) != 1:
        sys.exit(1)
    open(f'{d}/{f}', 'w').write(s.replace(old, new))
P
  JOBS=2 bash "$d/build.sh" sums "$L" 2 "$d/out" > "$d/build.log" 2>&1 || { echo "$n: NOT BUILT"; return; }
  r=; v="NOT FOUND"
  for x in "0 3 60000" "1 3 60000" "2 3 60000" "3 1 300000" "3 2 300000" "3 4 300000" "3 5 300000"; do      # a bus with no place left (mode 3) goes wrong only now and then
    [ "$v ${x% * *}" != "found 3" ] || break
    "$d/out/sum_test" $x 3000 > "$d/out.txt" 2>&1 || true        # found: a false alarm or a missed fault, not a program that does not start
    a=$(grep -c 'FALSE ALARM' "$d/out.txt" || true); k=$(grep -cE 'MISSED [1-9]|^BIT' "$d/out.txt" || true); [ "$a$k" = 00 ] || v=found; r="$r mode ${x%% *}: $a false alarms, $k faults missed or wrong bits mixed;"
  done
  { for s in $(seq 1 400); do "$d/out/sum_test" 4 $s 3000 40 || true; done; for s in 3001 3002 3003 3004; do "$d/out/sum_test" 4 $s 20000 300 || true; done; } > "$d/stories.txt" 2>&1
  a=$(grep -c 'FALSE ALARM' "$d/stories.txt" || true); k=$(grep -cE 'MISSED [1-9]|^BIT' "$d/stories.txt" || true); [ "$a$k" = 00 ] || v=found; r="$r 404 stories: $a false alarms, $k faults missed or wrong bits mixed;"
  "$d/out/sum_test" vector < "$W/vector.txt" > /dev/null 2>&1 || r="$r check_sum.py not the same"
  echo "$n: $v |$r"
}
export -f one
python3 -I "$HERE/check_sum.py" | grep VECTOR > "$W/vector.txt"
export BASE_DIR
{
m() { printf '%s\0' "$@"; for ((i = $#; i < 10; i++)); do printf '\0'; done; }      # up to three changes
m message_not_closed rtl/pk_ring_sum.sv "first ? sum : run" "run"
m long_message rtl/pk_ring_sum.sv "over ? sum : words" "words"
m long_request rtl/pk_ring_sum.sv "over ? 64'd0 : words" "words"
m no_bypass rtl/pk_ring_sum.sv "now ? closed : stored" "stored"
m no_doubt pk_attach.cpp "if (g.mixed)" "if (false)"
m log_only pk_attach.cpp "if (g.mixed)" "if (a < 2)"
m broad pk_attach.cpp "(now_of(b + \"err\") & 0x980) != 0;" "(now_of(b + \"err\") & 0x980) != 0; g.mixed |= g.out_of_step;"
m many_answers pk_attach.cpp "if (n > SLOTS && fresh && agent[a].no_place)" "if (false)"
m old_pointers pk_attach.cpp "n > SLOTS && fresh &&" "n > SLOTS &&"
m first_error pk_attach.cpp "if (n > SLOTS && fresh && agent[a].no_place)" "if (agent[a].out_of_step)"
m orders pk_attach.cpp "if (checks && !g.out_of_step &&" "if (checks &&"
m mixed_same_cycle rtl/pk_slave.sv "(fa | (a_left != 5'd0))" "(a_left != 5'd0)"
m mixed_halfway rtl/pk_slave.sv "(fa | (a_left != 5'd0))" "fa"
m mixed_after rtl/pk_slave.sv "| (fa & unread_now[ap[S-1:0]])" ""
# the same mistake in the logic and in the reader: no false alarm, the faults must say it
m no_name rtl/pk_ring_sum.sv "{NAME, id, RING}" "{NAME, 16'd0}" rtl/pk_ring_sum.sv "{NAME, id, 8'd0}" "{NAME, 16'd0}" ring_sum.h "(uint64_t)(agent & 255) << 8 | (uint64_t)ring" "0 * (uint64_t)(agent + ring)"
m no_data rtl/pk_ring_sum.sv "has ? add64(from, data) : from" "from" ring_sum.h "if (mask >> j & 1) s = add64" "if (0) s = add64"
m no_mask rtl/pk_ring_sum.sv "run, word[71:64])" "run, 8'd0)" ring_sum.h "add8(s, banks[3 * b + 2])" "add8(s, 0)"
m no_room rtl/pk_ring_sum.sv "after1024(sum)" "sum" ring_sum.h "after1024(s), request" "s, request"
m no_order rtl/pk_ring_sum.sv "add64(from, data)" "from ^ data" ring_sum.h "s = add64(s, two(data + 2 * j))" "s ^= two(data + 2 * j)"
} | xargs -0 -n10 -P "${PAR:-2}" bash -c 'one "$@"' _ | sort | tee "$W/mutants.txt"
[ "$(grep -c ': found' "$W/mutants.txt")" = 19 ]

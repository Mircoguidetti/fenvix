#!/bin/bash
# Can sum_test fail? Mistakes put in the logic or in the reader, one at a time, in a copy: each must end in a false alarm or in a missed fault, never in a good run.
# Usage: bash sum_mutants.sh LOGIC_DIR WORK_DIR      (LOGIC_DIR: rtl/convert.sh LOGIC_DIR 2)       Exit 0 only if every mistake is found
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; L=$(cd "$1" && pwd); mkdir -p "$2"; export L W=$(cd "$2" && pwd) HERE
one() {     # NAME FILE OLD NEW
  d=$W/$1; rm -rf "$d"; mkdir -p "$d"; cp -r "$HERE"/{rtl,*.sh,*.h,*.cpp,*.sv} "$d/"
  python3 -I - "$d/$2" "$3" "$4" <<'P' || { echo "$1: NOT PUT IN"; return; }
import sys
p, old, new = sys.argv[1:]
s = open(p).read()
sys.exit(1) if s.count(old) < 1 else open(p, 'w').write(s.replace(old, new, 1))
P
  JOBS=2 bash "$d/build.sh" sums "$L" 2 "$d/out" > "$d/build.log" 2>&1 || { echo "$1: NOT BUILT"; return; }
  r=
  for m in 0 1 2 3; do "$d/out/sum_test" $m 3 $((m == 3 ? 400000 : 60000)) 3000 > "$d/$m.txt" 2>&1 && r="$r mode $m good" || r="$r mode $m FOUND ($(grep -c 'FALSE ALARM' "$d/$m.txt" || true) alarm, $(grep -cE 'MISSED [1-9]' "$d/$m.txt" || true) kinds missed)"; done
  [[ "$r" == *FOUND* ]] && echo "$1: found |$r" || echo "$1: NOT FOUND |$r"
}
export -f one
export BASE_DIR
{
printf '%s\0' "message_not_closed" rtl/pk_ring_sum.sv "first ? sum : run" "run"
printf '%s\0' "long_message" rtl/pk_ring_sum.sv "over ? sum : words" "words"
printf '%s\0' "long_request" rtl/pk_ring_sum.sv "over ? 64'd0 : words" "words"
printf '%s\0' "no_bypass" rtl/pk_ring_sum.sv "now ? closed : stored" "stored"
printf '%s\0' "no_name" rtl/pk_ring_sum.sv "{NAME, id, RING}" "{NAME, 16'd0}"
printf '%s\0' "no_mask" ring_sum.h "add8(s, banks[3 * b + 2])" "after8(s)"
printf '%s\0' "no_data_in_both" rtl/pk_ring_sum.sv "has ? add64(from, data) : from" "from"
printf '%s\0' "capacity" pk_attach.cpp ">> 11 & 1" ">> 12 & 1"
} | xargs -0 -n4 -P "${PAR:-2}" bash -c 'one "$@"' _ | sort | tee "$W/mutants.txt"
[ "$(grep -c ': found' "$W/mutants.txt")" = 8 ]

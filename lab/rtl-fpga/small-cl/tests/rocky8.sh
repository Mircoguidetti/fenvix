#!/bin/bash
# As root in an empty Rocky Linux 8.10, the system of the rented machine: the first steps of small_payload.sh prepare as they are, with their own limits of time (the two archives, the AWS
# SDK, our program with the gcc of Rocky 8), from the three files that the machine downloads and nothing else. What wants a card is replaced: there is none here.
# Usage: rocky8.sh <folder with small_payload.sh, small-sources.tar.xz, small-recordings.tar.xz>
set -u
FILES=$1; W=$(mktemp -d); bad=0
wrong() { echo "WRONG: $*"; bad=1; }
grep -q 'release 8\.10 ' /etc/rocky-release || wrong "this is $(cat /etc/rocky-release)"
[[ "$(gcc -dumpfullversion)" == 8.* ]] || wrong "gcc $(gcc -dumpfullversion), not 8"
cat > "$W/hooks" <<'H'
for f in pages image driver card memory_test short_test; do eval "$f() { echo 'not here: there is no card'; }"; done
memory_test() { echo 'SMALL|memory|not here' > "$P/summary.txt"; }
H
mkdir -p "$W/files" "$W/out"; cp "$FILES"/{small_payload.sh,small-sources.tar.xz,small-recordings.tar.xz} "$W/files/"
export FNX_OUT=$W/out FNX_LOG=$W/lines FNX_CON=/dev/stdout FNX_AGFI=agfi-0123456789abcdef0 FNX_SMALL_TEST=$W/hooks
( cd "$W/files" && bash small_payload.sh prepare ); rc=$?
[ $rc = 0 ] || { wrong "the preparation ends with $rc"; tail -n 40 "$W"/out/prepare/*.log; }
echo "== what gcc $(gcc -dumpfullversion) says of our program"; cat "$W/out/prepare/program.log"
[ ! -s "$W/out/prepare/program.log" ] || wrong "warnings"
export LD_LIBRARY_PATH=$W/small/aws-fpga/sdk/userspace/lib/so
ldd "$W/small/small_run" || wrong "the program is not there"
ldd "$W/small/small_run" | grep -q 'not found' && wrong "a library is missing"
mkdir -p "$W/none"                                                            # without a card it must say so and fail
timeout 60 "$W/small/small_run" memory "$W/small/recordings" --out "$W/none"; rc=$?
[ $rc != 0 ] && [ $rc -lt 124 ] || wrong "with no card it ends with $rc"
grep -q '^SMALL|.*FAIL' "$W/none/summary.txt" || { wrong "with no card the summary does not say that it failed"; cat "$W/none/summary.txt"; }
[ $bad = 0 ] && echo "ROCKY 8.10 OK"
exit $bad

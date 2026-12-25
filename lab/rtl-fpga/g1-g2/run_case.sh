#!/bin/bash
# One bench with the chip and with the generated wrapper, same files and options (for reviewers and quick checks).
# Usage: [R=WORKDIR] [VLX="Verilator options"] [PRE="files before the chip"] [NOGEN=1] \
#        bash run_case.sh NAME TOP "CHIP FILES" BENCH.sv [genera.py arguments]
# Prints genera.py's exit code, then the output lines of the chip (rtl) and of the wrapper (gus); logs in WORKDIR.
QUI=$(cd "$(dirname "$0")" && pwd); R=${R:-/tmp/run_case}; mkdir -p "$R"; R=$(cd "$R" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"
M=$QUI/../fase2/modello/motore.cpp
sha=$(sha256sum "$M" | cut -d' ' -f1)
mkdir -p "$R/lib-$sha"      # by the engine source, so a changed one is built again
[ -f "$R/lib-$sha/libmotore.so" ] || { g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$sha\"" "$M" \
  -o "$R/lib-$sha/libmotore.so.$$" && mv "$R/lib-$sha/libmotore.so.$$" "$R/lib-$sha/libmotore.so"; }
n=$1 t=$2 c=$3 b=$4; shift 4
if [ -z "${NOGEN:-}" ]; then
  # shellcheck disable=SC2086
  "$S/venv/bin/python" -I "$QUI/genera.py" --top "$t" --verilog $c -o "$R/gen-$n" "$@" > "$R/genera-$n.log" 2>&1; rc=$?
  echo "genera $n: exit $rc $([ $rc = 0 ] || tail -1 "$R/genera-$n.log" | cut -c1-400)"
  [ $rc = 0 ] || rm -f "$R/gen-$n/guscio_$t.sv"
fi
one() {  # one LABEL FILES...: build and run
  local l=$1; shift
  rm -rf "$R/obj-$n-$l"
  # shellcheck disable=SC2086
  if verilator -Wno-fatal -Wno-lint -Wno-style --binary -j 2 --x-initial 0 --x-assign 0 --top-module tb ${VLX:-} \
       -Mdir "$R/obj-$n-$l" ${PRE:-} "$@" > "$R/build-$n-$l.log" 2>&1; then
    timeout 60 "$R/obj-$n-$l/Vtb" > "$R/run-$n-$l.log" 2>&1; echo "$l: exit $?"; grep -v '^-' "$R/run-$n-$l.log" | head -40
  else echo "$l: does not build"; grep -m3 '%Error' "$R/build-$n-$l.log"; fi
}
# shellcheck disable=SC2086
one rtl $c "$b"
[ -f "$R/gen-$n/guscio_$t.sv" ] && one gus "$R/gen-$n/guscio_$t.sv" "$R/gen-$n/guscio_$t.cpp" "$QUI/guscio_comune.cpp" \
  "$QUI/nomi.cpp" -CFLAGS "-I$QUI" -CFLAGS -std=c++17 -LDFLAGS "-L$R/lib-$sha" -LDFLAGS -lmotore \
  -LDFLAGS "-Wl,-rpath,$R/lib-$sha" "$b"
exit 0

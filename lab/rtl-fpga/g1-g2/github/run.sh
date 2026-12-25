#!/bin/bash
# One part of the G1-G3 tests on a free GitHub Actions machine (.github/workflows/g1-g2.yml), or on any machine.
# Usage: bash run.sh PART      PART is a line of jobs.txt:
#   suite STEP...        steps of rifai_g12.sh
#   casi REGEX           the cases of prova_casi.sh with those names
#   scope FIRST:LAST     fuzz_scope.py with those seeds
#   comb FIRST:LAST      fuzz_comb.py with those seeds (outputs that the wrapper computes)
#   env FIRST:LAST       fuzz_env.py with those seeds (chip macros, directives and time state)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); G=$(cd "$HERE/.." && pwd)
export DEST=${DEST:-$HOME/strumenti}; export FNX_STRUMENTI=$DEST
WORK=${WORK:-$HOME/work-g12}; mkdir -p "$WORK"; J=$(nproc)
grep -m1 'model name' /proc/cpuinfo; nproc; g++ --version | head -1; python3 --version
t0=$(date +%s)
bash "$G/../installa.sh" > "$WORK/install.log" 2>&1 || { tail -5 "$WORK/install.log"; exit 1; }
source "$DEST/ambiente.sh"
verilator --version | grep -F "5.054"
circt-verilog --version | grep -F "1.165.0"
echo "tools: $(( $(date +%s) - t0 )) s"; t0=$(date +%s)
read -r kind arguments <<< "$1"
rc=0
case $kind in
  tools) ;;
  # shellcheck disable=SC2086
  suite) W=$WORK/suite; bash "$G/rifai_g12.sh" "$W" $arguments || rc=$?
         cat "$W/risultato.txt"; [ $rc -eq 0 ] || for x in $arguments; do echo "=== $x"; tail -60 "$W/$x.log"; done;;
  casi)  bash "$G/prova_casi.sh" "$WORK/casi" "$arguments" || rc=$?;;
  scope) "$DEST/venv/bin/python" -I "$G/fuzz_scope.py" --genera "$G/genera.py" --work "$WORK/scope" --seeds "$arguments" -j "$J" || rc=$?
         grep -v '| same \|| stop \|| both \|| chip_no ' "$WORK/scope/summary.txt" | cut -c1-600 || true;;
  env)   "$DEST/venv/bin/python" -I "$G/fuzz_env.py" --genera "$G/genera.py" --work "$WORK/env" --seeds "$arguments" -j "$J" || rc=$?
         grep ' WRONG\| GENERA_ERROR\| PROOF_STOP' "$WORK/env/summary.txt" | cut -c1-600 || true;;
  comb)  "$DEST/venv/bin/python" -I "$G/fuzz_comb.py" --genera "$G/genera.py" --work "$WORK/comb" --seeds "$arguments" -j "$J" || rc=$?
         grep -v ' same ' "$WORK/comb/summary.txt" | cut -c1-600 || true;;
  *) echo "unknown part: $1"; exit 2;;
esac
echo "part \"$1\": exit $rc, $(( $(date +%s) - t0 )) s"
exit $rc

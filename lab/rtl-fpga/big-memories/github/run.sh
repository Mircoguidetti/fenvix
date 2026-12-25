#!/bin/bash
# What a machine of .github/workflows/big-memories.yml does. Usage: run.sh tools | run.sh "stages 0,1" | run.sh "every 1/4" | run.sh "host 1/2" | run.sh "same 4" | run.sh "small v4 1000 200"
# The same commands work in the container, with DEST where the tools are.
set -euo pipefail
export DEST=${DEST:-$HOME/strumenti} PYTHONDONTWRITEBYTECODE=1
HERE=$(cd "$(dirname "$0")/.." && pwd); S=${SCRATCH:-$HOME/big}; PY=$DEST/venv/bin/python
if [ "$1" = tools ]; then
  bash "$HERE/../installa.sh" > /dev/null
  "$PY" -m pip -q install --only-binary :all: numpy==2.2.6
  exit
fi
set +u; source "$DEST/ambiente.sh"; set -u
read -r what a b c <<< "$1"
mkdir -p "$S"
tree() { [ -d "$S/$1" ] || "$PY" -I "$HERE/build_tree.py" "$S/$1" "${@:2}" > /dev/null; make -s -C "$S/$1/lab/rtl-fpga/runtime-host"; }
[[ $what == today* ]] || tree tree
case $what in
  today-mutants | today-faults) # on the compiler with batches: the proofs that its owner runs after the graft; a = I, b = N
    bash "$HERE/graft_check.sh" "$S/graft" | tail -9; cd "$S/graft/today/lab/rtl-fpga/compilatore-v4"
    if [ "$what" = today-faults ]; then "$PY" prove.py guasti --processi 4 | tail -12
    else "$PY" coverage_check.py mutants --processes 4 --modules fronte compila4 controlla4 --part "$a" "$b"; fi ;;
  stages) "$PY" -I "$HERE/proofs/verilog.py" "$S/tree" "$S/work" all shell shell_plain no_image --jobs 4 | tail -1
    "$PY" -I "$HERE/proofs/stages.py" "$S/work" "$S/stages" --stages "$a" --jobs 4 ;;
  every) tree before --base; "$PY" -I "$HERE/proofs/every_test.py" "$S/before" "$S/tree" "$S/every" --part "$a" --jobs 2 ;;
  compiler | lane | host) "$PY" -I "$HERE/proofs/owners_faults.py" "$S/tree" "--$what" "$a" --jobs 4 ;;
  same) tree before --base; "$PY" -I "$HERE/proofs/same.py" "$S/tree" "$S/before" "$S/same" --one-in "$a" --jobs 4 ;;
  small) # route, first seed, how many: in 4 parts
    for k in 0 1 2 3; do "$PY" -I "$HERE/proofs/small.py" "$S/tree" "$a" $((b + k * c / 4)) $((c / 4)) "$S/small-$a-$k" & done
    bad=0; for j in $(jobs -p); do wait "$j" || bad=1; done; exit $bad ;;
esac

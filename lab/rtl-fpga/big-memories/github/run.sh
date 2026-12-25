#!/bin/bash
# What a machine of .github/workflows/big-memories.yml does. Usage: run.sh tools | run.sh "stages 0,1" | run.sh "every 1/4" | run.sh "host 1/2" | run.sh "same 4" | run.sh "small v4 1000 200"
# The same commands work in the container, with DEST where the tools are.
set -euo pipefail
export DEST=${DEST:-$HOME/strumenti} PYTHONDONTWRITEBYTECODE=1
HERE=$(cd "$(dirname "$0")/.." && pwd); S=${SCRATCH:-$HOME/big}; PY=$DEST/venv/bin/python
if [ "$1" = tools ]; then
  for i in 1 2 3; do bash "$HERE/../installa.sh" > /dev/null && break; [ $i -lt 3 ] || exit 1; rm -f "$DEST"/dl/*; sleep 30; done      # a download can fail, or be cut
  "$PY" -m pip -q install --only-binary :all: numpy==2.2.6
  exit
fi
set +u; source "$DEST/ambiente.sh"; set -u
read -r what a b c <<< "$1"
mkdir -p "$S"
tree() { [ -d "$S/$1" ] || "$PY" -I "$HERE/build_tree.py" "$S/$1" "${@:2}" > /dev/null; make -s -C "$S/$1/lab/rtl-fpga/runtime-host"; }
make_tree() { tree tree; }
[[ $what == today* ]] || make_tree
case $what in
  today-*) # on the common branch of the day, with the compiler with batches, where the changes will be grafted
    bash "$HERE/graft_check.sh" "$S/graft" | tail -9 || [ $? = 2 ]; T=$S/graft/today; for x in today before; do make -s -C "$S/graft/$x/lab/rtl-fpga/runtime-host"; done
    case $what in
      today-values) # the programs of proofs 1 and 2 again; the references are made by the tree that translates, and only read
        make_tree; "$PY" -I "$HERE/proofs/verilog.py" "$S/tree" "$S/work" all --jobs 4 | tail -1
        for r in v4 p2 lane; do for c in $(ls "$S/work"); do for F in 1 2; do [ $r$F = lane2 ] || echo "$r $F $c"; done; done; done > "$S/list"
        "$PY" -I "$HERE/proofs/callers.py" "$T" "$S/work" | tail -1
        xargs -P 4 -L 1 "$PY" -I "$HERE/proofs/verilog.py" "$T" "$S/work" < "$S/list" | cut -c1-300 ;;
      today-small) for r in v4 p2 lane; do "$PY" -I "$HERE/proofs/small.py" "$T" $r "$a" "$b" "$S/small-$r" & done
        bad=0; for j in $(jobs -p); do wait "$j" || bad=1; done; exit $bad ;;
      today-every) "$PY" -I "$HERE/proofs/every_test.py" "$S/graft/before" "$T" "$S/every" --part "$a" --jobs 2 ;;
      today-mutants) cd "$T/lab/rtl-fpga/compilatore-v4"; "$PY" coverage_check.py mutants --processes 4 --modules fronte compila4 controlla4 --part "$a" "$b" ;;
      today-faults) cd "$T/lab/rtl-fpga/compilatore-v4"; "$PY" prove.py guasti --processi 4 | tail -12 ;;
      today-host) "$PY" -I "$HERE/proofs/owners_faults.py" "$T" --host "$a" --jobs 4 ;;
    esac ;;
  stages) "$PY" -I "$HERE/proofs/verilog.py" "$S/tree" "$S/work" all shell shell_plain no_image --jobs 4 | tail -1
    "$PY" -I "$HERE/proofs/stages.py" "$S/work" "$S/stages" --stages "$a" --jobs 4 ;;
  every) tree before --base; "$PY" -I "$HERE/proofs/every_test.py" "$S/before" "$S/tree" "$S/every" --part "$a" --jobs 2 ;;
  compiler | lane | host) "$PY" -I "$HERE/proofs/owners_faults.py" "$S/tree" "--$what" "$a" --jobs 4 ;;
  same) tree before --base; "$PY" -I "$HERE/proofs/same.py" "$S/tree" "$S/before" "$S/same" --one-in "$a" --jobs 4 ;;
  small) # route, first seed, how many: in 4 parts
    for k in 0 1 2 3; do "$PY" -I "$HERE/proofs/small.py" "$S/tree" "$a" $((b + k * c / 4)) $((c / 4)) "$S/small-$a-$k" & done
    bad=0; for j in $(jobs -p); do wait "$j" || bad=1; done; exit $bad ;;
esac

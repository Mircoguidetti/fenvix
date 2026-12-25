#!/bin/bash
# What a machine of .github/workflows/big-memories.yml does. Usage: run.sh tools | run.sh "stages 0,1" | run.sh "every 1/4" | run.sh "host 1/2" | run.sh "same 4" | run.sh "small v4 1000 200"
# The same commands work in the container, with DEST where the tools are; not "graft exchange", which rewrites sources.txt in the checkout.
# "graft ...": the tests of the owners on this checkout, where the six changes are in the real files, against the common branch just before (BASE):
#   graft every K/N [TEXT] | mutants K N | guasti | compiler | lane-faults | host-faults K/N | same N | exchange ARGUMENTS | host ARGUMENTS | lane ARGUMENTS | g4 small | rocket
BASE=df25dcc4      # with the registers written by name; the parts of INNESTO.md before "L'ultima unione" ran on bb6db3f5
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
if [ "$what" = graft ]; then
  L=$(cd "$HERE/.." && pwd); ROOT=$(cd "$L/../.." && pwd); rest=${1#graft $a}; read -ra rest <<< "$rest"; export FNX_STRUMENTI=$DEST
  copy() { # before: BASE, with a commit; after: the same commit, and the files of this checkout on it: owners_faults.py looks at what has changed since the commit
    mkdir -p "$S/$1"; git -C "$ROOT" archive $BASE lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/$1"; git init -q "$S/$1"; git -C "$S/$1" add -A
    git -C "$S/$1" -c user.name=check -c user.email=check@localhost commit -qm base
    [ "$1" = before ] || { git -C "$ROOT" archive HEAD lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/$1"; git -C "$S/$1" add -AN; }
    make -s -C "$S/$1/lab/rtl-fpga/runtime-host"
  }
  aws() { # as in memory-images/github/run.sh
    bash "$L/fase3/f2/prendi_aws_cl.sh" "$HOME/aws-fpga-f3"
    git clone -q --filter=blob:none --no-checkout https://github.com/aws/aws-fpga.git "$HOME/aws-fpga"
    git -C "$HOME/aws-fpga" sparse-checkout set sdk/userspace
    git -C "$HOME/aws-fpga" checkout -q c0671419010779e0ebcc136987ba2c8fd167b063
    python3 -m venv "$DEST/venv-yosys"
    "$DEST/venv-yosys/bin/pip" install -q --only-binary :all: yowasp-yosys==0.72.0.0.post1310 yowasp-runtime==1.96 wasmtime==47.0.1 click==8.5.1 platformdirs==4.16.0
    "$DEST/venv-yosys/bin/yowasp-yosys" -V
    export FNX_YOSYS=$DEST/venv-yosys/bin/yowasp-yosys AWS_FPGA_CL=$HOME/aws-fpga-f3 AWS_FPGA=$HOME/aws-fpga XCL_BUILD=$HOME/build
  }
  mkdir -p "$S"; make -s -C "$L/runtime-host"
  case $a in
    every) copy before; copy after; "$PY" -I "$HERE/proofs/every_test.py" "$S/before" "$S/after" "$S/every" --part "$b" --only "${c:-}" --jobs 2 ;;
    mutants) cd "$L/compilatore-v4"; "$PY" coverage_check.py mutants --processes 4 --modules fronte compila4 controlla4 --part "$b" "$c" ;;
    guasti) cd "$L/compilatore-v4"; "$PY" prove.py guasti --processi 4 | tail -12 ;;
    compiler | lane-faults | host-faults) copy after; x=${a%-faults}; "$PY" -I "$HERE/proofs/owners_faults.py" "$S/after" "--$x" ${b:-} --jobs 4 ;;
    same) copy before; copy after; "$PY" -I "$HERE/proofs/same.py" "$S/after" "$S/before" "$S/same" --one-in "$b" --jobs 4 ;;
    exchange) [ -n "${GITHUB_ACTIONS:-}" ] || { echo "it writes sources.txt before the tests have passed: only on a machine that is thrown away"; exit 2; }
      aws; cd "$L/cl-v4-exchange"
      python3 make_rtl.py --check | grep changed || true      # what these tests have not seen: only the changes of the graft
      python3 make_rtl.py > /dev/null                         # only here: the list in the repository is written after the tests have passed
      python3 run_tests.py "${rest[@]}" ;;
    host) aws; cd "$L/host-v4"; make -s; python3 "tests/${rest[0]}" "${rest[@]:1}" ;;
    lane) cd "$L/lane-compiler"; "$PY" "${rest[@]}" ;;
    g4 | rocket)
      mkdir -p "$HOME/.cache/coursier"; sudo chmod 755 /root; sudo mkdir -p /root/.cache; sudo ln -sfn "$HOME/.cache/coursier" /root/.cache/coursier
      bash "$L/installa-rocket.sh" > "$S/rocket.log" 2>&1 || { tail -20 "$S/rocket.log"; exit 1; }
      if [ $a = rocket ]; then       # the lane compiler on the small Rocket: P7, P8, and P1 and P5 on the chip
        python3 -m venv "$DEST/venv-o8"; "$DEST/venv-o8/bin/pip" install -q --only-binary :all: kahypar==1.3.7 numpy==2.2.6
        cd "$L/lane-compiler"
        for x in "chips.py compile rocket $S/rocket" "chips.py run rocket $S/rocket" "chips.py words rocket $S/rocket" "proofs.py p1 --chip $S/rocket/chip.fnx --torus 8x8" "proofs.py p5 --chip $S/rocket/chip.fnx --torus 8x8"; do
          read -ra x <<< "$x"; echo "== ${x[*]}"; "$DEST/venv-o8/bin/python" "${x[@]}"
        done
        exit
      fi
      python3 -m venv "$HOME/venv-slang"; "$HOME/venv-slang/bin/pip" install -q --only-binary :all: pyslang==9.1.0
      SLANG=$HOME/venv-slang bash "$L/g4/prova_g4.sh" "$HOME/g4" "$b" ;;
    *) echo "what is $a?"; exit 2 ;;
  esac
  exit
fi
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

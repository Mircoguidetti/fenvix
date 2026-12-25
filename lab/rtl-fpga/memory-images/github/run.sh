#!/bin/bash
# One line of run.txt on one machine (.github/workflows/memory-images.yml): the tests of the other jobs, on the tree with the changes 1, 2 and 3.
#   exchange ARGUMENTS     cl-v4-exchange/run_tests.py
#   lane ARGUMENTS         lane-compiler/ARGUMENTS
#   g4 small|big           g4/prova_g4.sh of the UVM branch, joined to the rest
#   host ARGUMENTS         host-v4/tests/ARGUMENTS of its branch, joined to the rest, with the changes 4, 5, 6 and host-v4.patch too
# The commits of the day are here:
COMMON=73e28dc2; COMPILER=5f44b510; UVM=c350446c; HOST=484d4f48; APPLY="1 2 3"
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export FNX_STRUMENTI=${FNX_STRUMENTI:-$HOME/strumenti}; T=${RUNNER_TEMP:-/tmp}/graft; L=$T/lab/rtl-fpga
kind=$1; shift
join=(); [ "$kind" != g4 ] || join=("$UVM")
[ "$kind" != host ] || { join=("$HOST"); APPLY="1 2 3 4 5 6 host"; }
bash "$HERE/tree.sh" "$T" "$APPLY" $COMMON $COMPILER "${join[@]}"
source "$FNX_STRUMENTI/ambiente.sh"; PY=$FNX_STRUMENTI/venv/bin/python; "$PY" -m pip install -q --only-binary :all: numpy==2.2.6
aws() {
    bash "$L/fase3/f2/prendi_aws_cl.sh" "$HOME/aws-fpga-f3"
    git clone -q --filter=blob:none --no-checkout https://github.com/aws/aws-fpga.git "$HOME/aws-fpga"
    git -C "$HOME/aws-fpga" sparse-checkout set sdk/userspace
    git -C "$HOME/aws-fpga" checkout -q c0671419010779e0ebcc136987ba2c8fd167b063
    export AWS_FPGA_CL=$HOME/aws-fpga-f3 AWS_FPGA=$HOME/aws-fpga XCL_BUILD=$HOME/build
}
case $kind in
  exchange)
    aws; cd "$L/cl-v4-exchange"
    python3 make_rtl.py --check | grep changed || true        # which files these tests have never seen: only 1, 2 and 3 may have changed them
    python3 make_rtl.py > /dev/null                           # only in this copy: the tests refuse to start with a file they do not know
    python3 run_tests.py "$@";;
  lane) cd "$L/lane-compiler"; "$PY" "$@";;
  host) aws; cd "$L/host-v4"; make -s; python3 "tests/$1" "${@:2}";;
  g4)
    mkdir -p "$HOME/.cache/coursier"; sudo chmod 755 /root; sudo mkdir -p /root/.cache; sudo ln -sfn "$HOME/.cache/coursier" /root/.cache/coursier      # fase1/rocket/compila.sh looks there
    bash "$L/installa-rocket.sh" > "$T.rocket.log" 2>&1 || { tail -20 "$T.rocket.log"; exit 1; }
    python3 -m venv "$HOME/venv-slang"; "$HOME/venv-slang/bin/pip" install -q --only-binary :all: pyslang==9.1.0
    SLANG=$HOME/venv-slang bash "$L/g4/prova_g4.sh" "$HOME/g4" "$1";;
  *) echo "what is $kind?"; exit 2;;
esac

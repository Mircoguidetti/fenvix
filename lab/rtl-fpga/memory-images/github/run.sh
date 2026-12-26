#!/bin/bash
# One line of run.txt on one machine (.github/workflows/memory-images.yml): the tests of the other jobs, on the tree of a graft that has not been made yet.
#   exchange ARGUMENTS     cl-v4-exchange/run_tests.py
#   lane ARGUMENTS         lane-compiler/ARGUMENTS
#   g4 small|big           g4/prova_g4.sh
#   host ARGUMENTS         host-v4/tests/ARGUMENTS
# The common branch of the day, the branches joined to it if there are any, and the changes on top:
COMMON=35f024ff; JOIN=""; APPLY="4 5 6 host"
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export FNX_STRUMENTI=${FNX_STRUMENTI:-$HOME/strumenti}; T=${RUNNER_TEMP:-/tmp}/graft; L=$T/lab/rtl-fpga
kind=$1; shift
bash "$HERE/tree.sh" "$T" "$APPLY" $COMMON $JOIN
source "$FNX_STRUMENTI/ambiente.sh"; PY=$FNX_STRUMENTI/venv/bin/python; "$PY" -m pip install -q --only-binary :all: numpy==2.2.6
aws() {
    bash "$L/fase3/f2/prendi_aws_cl.sh" "$HOME/aws-fpga-f3"
    git clone -q --filter=blob:none --no-checkout https://github.com/aws/aws-fpga.git "$HOME/aws-fpga"
    git -C "$HOME/aws-fpga" sparse-checkout set sdk/userspace
    git -C "$HOME/aws-fpga" checkout -q c0671419010779e0ebcc136987ba2c8fd167b063
    python3 -m venv "$FNX_STRUMENTI/venv-yosys"      # only for the groups `form` and `mailbox`
    "$FNX_STRUMENTI/venv-yosys/bin/pip" install -q --only-binary :all: yowasp-yosys==0.72.0.0.post1310 yowasp-runtime==1.96 wasmtime==47.0.1 click==8.5.1 platformdirs==4.16.0
    "$FNX_STRUMENTI/venv-yosys/bin/yowasp-yosys" -V      # the first start compiles it: many at once break its file
    export FNX_YOSYS=$FNX_STRUMENTI/venv-yosys/bin/yowasp-yosys AWS_FPGA_CL=$HOME/aws-fpga-f3 AWS_FPGA=$HOME/aws-fpga XCL_BUILD=$HOME/build
}
case $kind in
  exchange)
    aws; cd "$L/cl-v4-exchange"
    python3 make_rtl.py --check | grep changed || true        # which files these tests have never seen: only the changes may have touched them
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

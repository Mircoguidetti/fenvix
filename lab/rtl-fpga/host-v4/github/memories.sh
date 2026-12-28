#!/bin/bash
# One line of memories.txt on one machine (.github/workflows/host-memories.yml): the host program with memories filled from files and memories in pieces.
#   v4 ARGUMENTS | asan ARGUMENTS      host-v4/tests/ARGUMENTS, without and with the sanitizers
#   before ARGUMENTS                   as v4, with the files of BASE: is something wrong since then, or was it already?
#   lane ARGUMENTS                     host-lane/ARGUMENTS
#   same ARGUMENTS                     host-lane/same.py against the libraries of BASE, the commit before this work, then same5.py
#   core                               runtime-host/tests/run_tests.py, also with the sanitizers
#   lines K/N                          every fault that can be put in the lines of runtime-host changed since BASE
#   big ARGUMENTS                      host-v4/tests/big.py, then its last part again with the sanitizers
#   opening | pieces | pieces-faults   the proofs of ../../memory-images and of ../../big-memories, on the files of today
set -euo pipefail
BASE=cb017864 AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
export DEST=${DEST:-$HOME/strumenti} PYTHONDONTWRITEBYTECODE=1
L=$(cd "$(dirname "$0")/../.." && pwd); S=${SCRATCH:-$HOME/scratch}; PY=$DEST/venv/bin/python; export FNX_STRUMENTI=$DEST
if [ "$1" = tools ]; then
  for i in 1 2 3; do bash "$L/installa.sh" > /dev/null && break; [ $i -lt 3 ] || exit 1; rm -f "$DEST"/dl/*; sleep 30; done      # a download can fail
  "$PY" -m pip -q install --only-binary :all: numpy==2.2.6 kahypar==1.3.7
  exit
fi
set +u; source "$DEST/ambiente.sh"; set -u
mkdir -p "$S"; cd "$L"; read -ra a <<< "$1"; kind=${a[0]}; a=("${a[@]:1}")
export HOST_V4_BUILD=$S/build HOST_V4_CL_BUILD=$S/build AWS_FPGA_CL=${AWS_FPGA_CL:-$HOME/aws-fpga-f3} AWS_FPGA=${AWS_FPGA:-$HOME/aws-fpga}
make -s -C runtime-host; make -s -C host-v4
aws() {
  [ -d "$AWS_FPGA_CL" ] || bash fase3/f2/prendi_aws_cl.sh "$AWS_FPGA_CL"
  [ -d "$AWS_FPGA" ] || { git clone -q --filter=blob:none --no-checkout https://github.com/aws/aws-fpga.git "$AWS_FPGA"
    git -C "$AWS_FPGA" sparse-checkout set sdk/userspace; git -C "$AWS_FPGA" checkout -q $AWS_COMMIT; }
}
today() { # the files of today with the translator that knows images and big memories
  "$PY" -I memory-images/build_tree.py "$S/today" --at HEAD --front --only 7; make -s -C "$S/today/lab/rtl-fpga/runtime-host"; make -s -C "$S/today/lab/rtl-fpga/host-v4"
}
old() { "$PY" -I memory-images/build_tree.py "$S/old" --at $BASE --base; make -s -C "$S/old/lab/rtl-fpga/runtime-host"; make -s -C "$S/old/lab/rtl-fpga/host-v4"; }
sanitizers() {
  FNXRT_LIB=$L/host-v4/build/tests-asan.so HOST_V4_MODEL=$L/host-v4/build/model-asan.so LD_PRELOAD="$(gcc -print-file-name=libasan.so) $(gcc -print-file-name=libubsan.so)" \
    PYTHONMALLOC=malloc ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 "$@"
}
case $kind in
  v4) aws; "$PY" "host-v4/tests/${a[0]}" "${a[@]:1}" ;;
  before) aws; old; "$PY" "$S/old/lab/rtl-fpga/host-v4/tests/${a[0]}" "${a[@]:1}" ;;
  asan) aws; sanitizers "$PY" "host-v4/tests/${a[0]}" "${a[@]:1}" ;;
  lane) aws; "$PY" "host-lane/${a[0]}" "${a[@]:1}" ;;
  same) old; "$PY" host-lane/same.py "$S/old" "${a[@]}"; "$PY" host-v4/tests/same5.py "$S/old" ;;
  core) "$PY" runtime-host/tests/run_tests.py; "$PY" runtime-host/tests/run_tests.py --asan ;;
  lines) "$PY" -I memory-images/build_tree.py "$S/lines" --at $BASE --base; git -C "$L/../.." archive HEAD lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/lines"
    make -s -C "$S/lines/lab/rtl-fpga/runtime-host"; "$PY" -I big-memories/proofs/owners_faults.py "$S/lines" --host "${a[0]}" --jobs 4 ;;
  big) today; "$PY" host-v4/tests/big.py "$S/today" "$S/big" "${a[@]}"; sanitizers "$PY" host-v4/tests/big.py "$S/today" "$S/big" "${a[@]}" --again ;;
  opening) today; "$PY" -I memory-images/build_tree.py "$S/before" --base; make -s -C "$S/before/lab/rtl-fpga/runtime-host"
    "$PY" -I memory-images/proofs/prove_circuits.py "$S/today" "$S/work" | tail -1
    # it ends with an error since before this work, for some files of others that are not in its list: here every proof must pass, and the list be the one of BASE
    "$PY" -I memory-images/proofs/opening.py "$S/today" "$S/before" "$S/work" --more memory-images/ported/paths.txt --jobs 3 | tee "$S/opening" || true
    "$PY" -I memory-images/build_tree.py "$S/base" --at $BASE --front --only 7
    "$PY" -I memory-images/proofs/opening.py "$S/base" "$S/before" "$S/work" --more "$S/base/lab/rtl-fpga/memory-images/ported/paths.txt" --scan > "$S/scan" || true
    [ "$(grep -c '^OK ' "$S/opening")" = 14 ] && ! grep '^BAD' "$S/opening" && grep '^  ' "$S/scan" | diff - <(grep '^  ' "$S/opening") && echo "RIGHT: 14 proofs, and the list of the files as it was" ;;
  pieces*) today; "$PY" -I big-memories/build_tree.py "$S/before" --base; make -s -C "$S/before/lab/rtl-fpga/runtime-host"
    "$PY" -I big-memories/proofs/verilog.py "$S/today" "$S/work" all --jobs 4 | tail -1; "$PY" -I big-memories/proofs/verilog.py "$S/today" "$S/work" all shell shell_plain no_image --jobs 3 | tail -1
    if [ "$kind" = pieces ]; then "$PY" -I big-memories/proofs/outside.py "$S/today" "$S/work" all "$S/before" --jobs 4
    else "$PY" -I big-memories/proofs/faults.py "$S/today" "$S/work" --jobs 4; fi ;;
  *) echo "what is $kind?"; exit 2 ;;
esac

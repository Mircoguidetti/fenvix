#!/bin/bash
# Every short test of the files that graft.patch changes, together: to run after each change, and after a `git pull` that touches lab/rtl-fpga.
#   short_tests.sh ROOT [LOGS]       ROOT: the copy, or the repository once grafted. About 5 minutes on 4 CPUs, up to 6 GB. rc 1 if one does not pass
# The two compilers use the loader too: here are the test that calls the changed function and the rules of the lane, with PY_COMPILER, a Python with kahypar==1.3.7 numpy==2.2.6.
# It wants what the tests want: FNX_YOSYS, FNX_TCLSH, FNX_KIT_BASE, Verilator on the PATH (installa.sh, core-v4-shell/LEGGIMI.md)
set -uo pipefail
LAB=$(cd "$1/lab/rtl-fpga" && pwd); LOGS=${2:-$(mktemp -d)}; mkdir -p "$LOGS"
: "${PY_COMPILER:?a Python with kahypar==1.3.7 numpy==2.2.6}"
export PY_COMPILER LOGS XCL_BUILD=${XCL_BUILD:-$LOGS/build}
one() { # name, folder, command
  local t=$SECONDS rc; (cd "$2" && eval "$3") > "$LOGS/$1.txt" 2>&1; rc=$?
  [ $rc = 0 ] && echo "ok    $1, $((SECONDS - t)) s" || { echo "WRONG $1: rc $rc, $LOGS/$1.txt"; return 1; }
}
export -f one
S=core-v4-shell; X=cl-v4-exchange
printf '%s\0' \
  "$S/aws|prova_rapporti|python3 prova_rapporti.py" "$S/aws|prova_clock|python3 prova_clock.py" "$S/aws|prova_design|python3 prova_design.py" \
  "$S/aws|prova_design_324|python3 prova_design.py --taglia '18 18 32768 $(printf '1%.0s' $(seq 81)) 256 lut 14 1'" \
  "$S/aws|test_macchina_1|bash test_macchina.sh passa tempi rapporti_tempo violata fino_phys_opt fino_opt rotta" \
  "$S/aws|test_macchina_2|bash test_macchina.sh vincoli memoria uccisa forma corsia mmcm mmcm_cascata" \
  "$S/aws|test_macchina_all_the_rest|bash test_macchina.sh \$(sed -n 's/^VUOLE=.*mmcm_cascata \([a-z_ ]*\)}.*/\1/p' test_macchina.sh)" \
  "$S/aws|test_aws_finto|bash test_aws_finto.sh" "$S/aws|test_collect|python3 test_collect.py" "$S/aws|fai_aws|python3 fai_aws.py --controlla" \
  "$S|regola|python3 regola.py --prova" "$S|fai_ponte|python3 fai_ponte.py --controlla" \
  "$X|run_tests|python3 run_tests.py lint form places mailbox" "$X|make_rtl|python3 make_rtl.py --check" \
  "compilatore-v4|masks|\$PY_COMPILER test_batches.py masks --count 100 --processes 2" \
  "lane-compiler|lane_rules|\$PY_COMPILER tests.py" "lane-compiler|lane_sources|\$PY_COMPILER sources.py check" |
  xargs -0 -P 4 -I{} bash -c 'IFS="|" read -r dir name command <<< "$1"; one "$name" "$0/$dir" "$command"' "$LAB" {}
rc=$?
[ $rc = 0 ] && echo "ALL THE SHORT TESTS PASSED" || echo "NOT PASSED"
exit $((rc != 0))

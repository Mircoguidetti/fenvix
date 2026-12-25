#!/bin/bash
# The changes of memory-images/patches put on a copy of the common branch, step by step: do they fit, and do the branches of the jobs still running
# go on? A patch that fits can still stop the tests of somebody else. Usage: bash graft_check.sh SCRATCH > graft_check.txt     (7 minutes; ambiente.sh first)
# Give the commits of the day in COMMON, HOST and BRANCHES; the ones written here are those of 25/12/2026, 05:30 in Italy, K1 already in the common one.
# Nothing is written outside SCRATCH, except the list of git worktrees.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel); S=$1; T=$S/tree
PATCHES=${PATCHES:-$ROOT/lab/rtl-fpga/memory-images/patches}      # the folder with 1-*.patch, 2-*.patch ...: give the one with the changes carried to today's files
APPLY=${APPLY:-1 2 3 4 5 6 7}      # the changes that COMMON does not have yet
STEPS=${STEPS:-0 3 5 6}; bad=0      # rc 1 if one of these steps cannot be reached or a branch or a test goes wrong
COMMON=${COMMON:-62112e95}; HOST=${HOST:-54f2843f}
BRANCHES=${BRANCHES:-"clock:1937bb21 uvm:c124da5e translator:12ba1816 host:$HOST compiler:33cb4d88"}
mkdir -p "$S"; git -C "$ROOT" worktree add -q --detach "$T" "$COMMON" || exit 1
trap 'git -C "$ROOT" worktree remove --force "$T"' EXIT
cd "$T"; g() { git -c user.name=check -c user.email=check@localhost "$@"; }
declare -A at; at[0]=$COMMON
for c in $COMMON $HOST $(printf '%s ' $BRANCHES | sed 's/[^ ]*://g'); do git cat-file -e "$c^{commit}" 2> /dev/null || { echo "commit $c is missing: git fetch"; exit 1; }; done
for n in $APPLY; do
  git apply "$PATCHES/$n-"*.patch 2> "$S/apply-$n.log" || { echo "patch $n: does NOT fit"; break; }
  git add -A; g commit -qm "patch $n"; at[$n]=$(git rev-parse HEAD); echo "patch $n: fits"
done
for step in $STEPS; do
  [ -n "${at[$step]:-}" ] || { echo "== step $step: NOT REACHED, a change before it does not fit"; bad=1; continue; }
  echo "== with the changes 1-$step"
  git checkout -q --detach "${at[$step]}"
  echo "exchange tests, check of the files they were made with: $(python3 lab/rtl-fpga/cl-v4-exchange/make_rtl.py --check | grep -c 'has changed') files changed"
  for b in $BRANCHES; do
    git checkout -q --detach "${b#*:}" || { echo "$b: not checked"; bad=1; continue; }
    if g merge -q -m check "${at[$step]}" > "$S/merge.log" 2>&1; then echo "${b%%:*}: joins"
    else echo "${b%%:*}: conflict in $(git diff --name-only --diff-filter=U | xargs -n1 basename | tr '\n' ' ')"; git merge --abort; bad=1; fi
  done
  git checkout -q --detach $HOST; g merge -q -m check "${at[$step]}" > /dev/null 2>&1 || { echo "host-v4: conflict, its tests are not run"; git merge --abort; bad=1; continue; }
  ( cd lab/rtl-fpga/host-v4; export HOST_V4_BUILD=$S/host-$step; make clean > /dev/null; make -s > "$S/make-$step.log" 2>&1 || echo "host-v4 does not build"; rc=0
    for t in loader runs; do timeout 300 python3 tests/$t.py > "$S/host-$step-$t.txt" 2>&1; r=$?; [ $r = 0 ] || rc=1; echo "host-v4 $t.py: rc $r, $(tail -1 "$S/host-$step-$t.txt")"; done; make clean > /dev/null; exit $rc ) || bad=1
done
exit $bad

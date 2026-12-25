#!/bin/bash
# The changes of patches/ on copies of the branches of the day: which ones fit, and which running branches they get in the way of (proof 8 of docs/rtl-fpga/big-memories/PIANO.md).
# Usage: bash graft_check.sh SCRATCH > graft_check.txt      Nothing is written outside SCRATCH, except the list of git worktrees. The commits are those of 25/12/2026.
#   1. on the common branch, with the changes of memory-images as they are;
#   2. on the common branch joined with the compiler with batches, with the changes of memory-images carried there (its `ported/`), and change 2 of these carried too (`ported/` here): the place
#      where they will be grafted;
#   3. every branch still running, joined with the first tree: a file in conflict because of these changes and not of those of memory-images is written down.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel); S=$1; mkdir -p "$S"; S=$(cd "$S" && pwd); bad=0
COMMON=${COMMON:-18214cd9}; BATCHES=${BATCHES:-33cb4d88}; PORTED=${PORTED:-e3355681}
BRANCHES=${BRANCHES:-"clock:7e597a09 uvm:d7b3bbf4 translator:13de50bb host-v4:484d4f48 compiler:33cb4d88 images:e3355681 block-RAMs:8af49cfb unseen-faults:92a8c014 E2:b1b6b9a1"}
g() { git -c user.name=check -c user.email=check@localhost "$@"; }
for c in $COMMON $BATCHES $PORTED $(printf '%s ' $BRANCHES | sed 's/[^ ]*://g'); do git -C "$ROOT" cat-file -e "$c^{commit}" 2> /dev/null || { echo "commit $c is missing: git fetch"; exit 1; }; done
git -C "$ROOT" worktree add -q --detach "$S/tree" "$COMMON" || exit 1
trap 'git -C "$ROOT" worktree remove --force "$S/tree"' EXIT
cd "$S/tree"
put() { # folder, name for the messages, numbers: one commit for each change
  local n fit=0
  for n in $3; do
    if git apply --whitespace=nowarn "$1/$n-"*.patch 2> "$S/apply.log"; then git add -A; g commit -qm "$2 $n"; echo "$2 $n: fits"
    else echo "$2 $n: does NOT fit: $(sed -n 's/^error: \(.*\): patch does not apply/\1/p' "$S/apply.log" | sort -u | tr '\n' ' ')"; fit=1; fi
  done
  return $fit
}
echo "== 1. on the common branch $COMMON"
put "$ROOT/lab/rtl-fpga/memory-images/patches" "memory-images" "1 2 3 4 5 6 7"; images=$(git rev-parse HEAD)
put "$HERE/patches" "big-memories" "1 2 3 4 5 6" || bad=1; mine=$(git rev-parse HEAD)
echo "== 3. the running branches, joined with 1"
conflicts() { git checkout -q --detach "$1" && { g merge -q -m check "$2" > /dev/null 2>&1 || { git diff --name-only --diff-filter=U; git merge --abort; }; }; }
for b in $BRANCHES; do
  before=$(conflicts "${b#*:}" "$images" | sort) after=$(conflicts "${b#*:}" "$mine" | sort)
  new=$(comm -13 <(echo "$before") <(echo "$after") | tr '\n' ' ')
  echo "${b%%:*}: $([ -z "${new// }" ] && echo "joins, nothing new in conflict" || echo "in conflict because of these changes: $new")$([ -n "$before" ] && echo " (already with memory-images alone: $(echo "$before" | xargs -n1 basename | tr '\n' ' '))")"
done
echo "== 2. on the common branch joined with the compiler with batches $BATCHES, memory-images carried there by $PORTED"
git checkout -q --detach "$COMMON"; g merge -q -m batches "$BATCHES" > "$S/merge.log" 2>&1 || { echo "the compiler does not join: $(git diff --name-only --diff-filter=U | tr '\n' ' ')"; git merge --abort; exit 1; }
mkdir -p "$S/ported"; git -C "$ROOT" archive "$PORTED" lab/rtl-fpga/memory-images/ported | tar -x -C "$S/ported" --strip-components=4
put "$S/ported" "memory-images carried" "1 2 3 4 5 6 7"; git rev-parse HEAD > "$S/ported-base"
put "$HERE/patches" "big-memories" "1" || bad=1
put "$HERE/ported" "big-memories carried" "2" || bad=1               # the only one written again by hand
put "$HERE/patches" "big-memories" "3 4 5 6" || bad=1
mkdir -p "$S/today"; git archive HEAD lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/today"      # the proofs that do not translate Verilog run on it: README.md
exit $bad

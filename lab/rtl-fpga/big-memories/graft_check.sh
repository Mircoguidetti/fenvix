#!/bin/bash
# The changes of patches/ on copies of the branches of the day: which ones fit, and which running branches they get in the way of (proof 8 of docs/rtl-fpga/big-memories/PIANO.md).
# Usage: bash graft_check.sh SCRATCH > graft_check.txt      Nothing is written outside SCRATCH, except the list of git worktrees. The commits are those of 25/12/2026.
#   1. on the common branch, which has the compiler with batches and changes 1, 2 and 3 of memory-images: with the other changes of memory-images (its `ported/`, at the commit IMAGES), and changes 1
#      and 2 of these written again for that branch (`ported/` here). It is the place where they will be grafted;
#   2. every branch still running, joined with that tree: a file with more conflicts than with those of memory-images alone is written down, with how many it has.
# Exit: 0, or 1 if a change does not fit, or 2 if they all fit and a running branch is in conflict because of them.
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel); S=$1; mkdir -p "$S"; S=$(cd "$S" && pwd); bad=0
COMMON=${COMMON:-df35b2e0}; IMAGES=${IMAGES:-df35b2e0}
BRANCHES=${BRANCHES:-"translator:0e81a854 host-v4:86f41502 block-RAMs:a97ec8a1"}
g() { git -c user.name=check -c user.email=check@localhost "$@"; }
for c in $COMMON $IMAGES $(printf '%s ' $BRANCHES | sed 's/[^ ]*://g'); do git -C "$ROOT" cat-file -e "$c^{commit}" 2> /dev/null || { echo "commit $c is missing: git fetch"; exit 1; }; done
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
echo "== 1. on the common branch $COMMON, memory-images carried there by $IMAGES"
mkdir -p "$S/ported"; git -C "$ROOT" archive "$IMAGES" lab/rtl-fpga/memory-images/ported | tar -x -C "$S/ported" --strip-components=4
put "$S/ported" "memory-images carried" "4 5 6 7"; images=$(git rev-parse HEAD)
put "$HERE/ported" "big-memories carried" "1 2" || bad=1             # the only ones written again by hand
put "$HERE/patches" "big-memories" "3 4 5 6" || bad=1; mine=$(git rev-parse HEAD)
# today: that tree, with these changes on top of its only commit, as build_tree.py does; before: the same without them. The proofs run on them: README.md
for x in today before; do
  mkdir -p "$S/$x"; git archive "$images" lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/$x"; git init -q "$S/$x"; git -C "$S/$x" add -A; (cd "$S/$x" && g commit -qm base)
  echo "$(git rev-parse --path-format=absolute --git-common-dir)/objects" > "$S/$x/.git/objects/info/alternates"
done
git archive "$mine" lab/rtl-fpga docs/rtl-fpga | tar -x -C "$S/today"; git -C "$S/today" add -AN
echo "== 2. the running branches, joined with 1"
conflicts() { git checkout -q --detach "$1" && { g merge -q -m check "$2" > /dev/null 2>&1 || { git diff --name-only --diff-filter=U | while read -r f; do echo "$f($(grep -c '^<<<<<<<' "$f"))"; done; git merge --abort; }; }; }
for b in $BRANCHES; do
  before=$(conflicts "${b#*:}" "$images" | sort) after=$(conflicts "${b#*:}" "$mine" | sort)
  new=$(comm -13 <(echo "$before") <(echo "$after") | tr '\n' ' '); [ -z "${new// }" ] || [ $bad = 1 ] || bad=2
  echo "${b%%:*}: $([ -z "${new// }" ] && echo "joins, nothing new in conflict" || echo "in conflict because of these changes: $new")$([ -n "$before" ] && echo " (already with memory-images alone: $(echo "$before" | xargs -n1 basename | tr '\n' ' '))")"
done
exit $bad

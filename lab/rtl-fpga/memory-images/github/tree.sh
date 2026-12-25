#!/bin/bash
# The tree of a graft that has not been made yet: commits of today joined, then the changes of ported/ on top. Never committed anywhere.
#   bash tree.sh FOLDER "1 2 3" COMMIT [COMMIT ...]        the first commit is the common branch, the others are the branches joined to it
# A change that does not fit, or a conflict, stops everything. FOLDER is a git worktree: `git worktree remove --force FOLDER` when it is not needed any more.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(git -C "$HERE" rev-parse --show-toplevel); T=$1; APPLY=$2; shift 2
g() { git -C "$T" -c user.name=tree -c user.email=tree@localhost "$@"; }
git -C "$ROOT" worktree add -q --detach "$T" "$1"; shift
for c in "$@"; do g merge -q -m "join $c" "$c"; done
for n in $APPLY; do g apply --index --whitespace=nowarn "$HERE/../ported/$n"-*.patch; echo "change $n: put"; done
[ -z "$APPLY" ] || g commit -q -m "changes $APPLY"
g rev-parse HEAD

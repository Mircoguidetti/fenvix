#!/bin/bash
# The changes of graft.patch on a copy of the repository, and a command run there: the real files are not touched.
#   try_copy.sh make                 makes the copy (again) in $FEWER_COPY: the commit of base.txt and graft.patch
#                                    it stops if the copy has changes that graft.patch does not have: `patch` saves them
#   try_copy.sh run DIR COMMAND...   runs the command from lab/rtl-fpga/DIR of the copy
#   try_copy.sh patch                writes graft.patch again from what is in the copy now
# The copy is a git worktree: `make` removes only the one it made before.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../../.." && pwd); COPY=${FEWER_COPY:-/tmp/fewer-bram-copy}
read -r BASE < <(grep -v '^#' "$HERE/base.txt")
changes() { git -C "$COPY" add -A -- lab docs; git -C "$COPY" diff --cached --binary "$(cat "$COPY/.made-by-try-copy")" -- lab docs; }
case "${1:-}" in
  make)
    if [ -e "$COPY" ]; then
      [ -f "$COPY/.made-by-try-copy" ] || { echo "ERROR: $COPY is there and this script did not make it" >&2; exit 1; }
      changes | cmp -s - "$HERE/graft.patch" || { echo "ERROR: $COPY has other changes than graft.patch: save them with \`patch\`, or remove the copy by hand" >&2; exit 1; }
      git -C "$ROOT" worktree remove --force "$COPY"
    fi
    git -C "$ROOT" worktree add -q --detach "$COPY" "$BASE"
    git -C "$COPY" rev-parse HEAD > "$COPY/.made-by-try-copy"
    git -C "$COPY" apply --index "$HERE/graft.patch"
    echo "copy in $COPY: $BASE and graft.patch ($(git -C "$COPY" diff --cached --name-only | wc -l) files)";;
  run) cd "$COPY/lab/rtl-fpga/$2"; shift 2; exec "$@";;
  patch)
    changes > "$HERE/graft.patch"
    git -C "$COPY" diff --cached --stat "$(cat "$COPY/.made-by-try-copy")" -- lab docs | tail -1;;
  *) sed -n '2,7p' "$0"; exit 2;;
esac

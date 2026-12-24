#!/bin/bash
# UNFINISHED WORK. Rebuilds the two working copies in a new folder; nothing in the repository changes.
# usage: restore.sh FOLDER     -> FOLDER/part1 (repository at a5e90ee0 + the corrections of round 9), FOLDER/part2/compilatore-v4 (batches)
set -e
here=$(cd "$(dirname "$0")" && pwd); repo=$(git -C "$here" rev-parse --show-toplevel); to=$1
[ -n "$to" ] && [ ! -e "$to" ] || { echo "usage: restore.sh FOLDER, a folder that does not exist yet"; exit 1; }
mkdir -p "$to/part1" "$to/part2"; to=$(cd "$to" && pwd)
git -C "$repo" archive a5e90ee0 lab/rtl-fpga docs/rtl-fpga | tar -x -C "$to/part1"
(cd "$to/part1" && patch -p1 --quiet < "$here/part1-round9/corrections.patch")
cp -r "$here/part2/compilatore-v4" "$to/part2/"
for x in "$repo"/lab/rtl-fpga/*; do [ "$(basename "$x")" = compilatore-v4 ] || ln -s "$x" "$to/part2/"; done
echo "part 1: $to/part1/lab/rtl-fpga/compilatore-v4"; echo "part 2: $to/part2/compilatore-v4"

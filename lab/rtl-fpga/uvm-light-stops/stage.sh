#!/bin/bash
# A copy of uvm-ring-sum with another reader in it, outside the repository: its scripts then build and test that reader without being changed.
# Usage: bash stage.sh DIR old|new|old-parts|new-parts     -> DIR/uvm-ring-sum     (parts: with the counters of parts.py, only to see where the time goes)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=$HERE/../uvm-ring-sum; source "$S/base.sh"; mkdir -p "$1"; D=$(cd "$1" && pwd)/uvm-ring-sum; rm -rf "$D"; mkdir "$D"
cp -r "$S"/{rtl,*.sh,*.h,*.cpp,*.sv,*.py} "$D/"
case $2 in old*) ;; new*) cp "$HERE/pk_attach.cpp" "$D/"
  # one of the mistakes of sum_mutants.sh is put in a line that is written in another way here: the text to look for changes, the mistake is the same
  sed -i 's/(now_of(b + \\"err\\") & 0x980) != 0;/(err \& 0x980) != 0;/g' "$D/sum_mutants.sh"; [ "$(grep -o '(err & 0x980) != 0;' "$D/sum_mutants.sh" | wc -l)" = 2 ];; *) echo "old or new?"; exit 2;; esac
case $2 in *-parts)
  python3 -I "$HERE/parts.py" "$D/pk_attach.cpp" "$BASE/uvm-packets/tb/pk_host.cpp" "$D/"; cp "$HERE/parts.h" "$D/"
  sed -i 's|"$UP/tb/pk_host.cpp" "$HERE/pk_attach.cpp"|"$HERE/pk_host.cpp" "$HERE/pk_attach.cpp"|' "$D/build.sh"; [ "$(grep -c '"$HERE/pk_host.cpp"' "$D/build.sh")" = 1 ];; esac

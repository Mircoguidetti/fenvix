#!/bin/bash
# mixed_platform.c on real huge pages, with the real fpga_dma_mem.c of AWS and one fake listed FPGA. It reserves huge pages and mounts file
# systems, so it runs only on a machine made for it (GitHub Actions). Uses sudo. Same shape as exchange-shell/tests/huge_pages.sh.
# It deletes nothing: the pages go back when its own ring directories are unmounted, and the machine is thrown away.
# Usage: huge_pages.sh <folder of aws-fpga> [--faults | --build-only]
#   --faults: also breaks mixed_platform.c, one line at a time; each must make it fail       --build-only: anywhere, it changes nothing
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); AWS=$(cd "$1" && pwd); SDK=$AWS/sdk/userspace; LAB=$(cd "$HERE/../.." && pwd); XS=$LAB/exchange-shell

build() {                                                      # build <folder with mixed_platform.c and peers.c> <output folder>
  local inc=(-I"$SDK/include" -DREAL_MEMORY -msse4.2 -g -O1 -Wall -Wextra -Werror) f
  gcc -std=gnu11 "${inc[@]}" -w -include "$XS/tests/redirect.h" -I"$SDK/fpga_libs/fpga_pci" -c "$SDK/fpga_libs/fpga_pci/fpga_pci_sysfs.c" -o "$2/sysfs.o" &&
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/fpga_libs/fpga_dma/fpga_dma_mem.c" -o "$2/dma.o" &&
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/utils/log.c" -o "$2/log.o" &&
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/utils/io.c" -o "$2/io.o" || return 1
  for f in "$XS/host/exchange_platform.c" "$1/mixed_platform.c" "$1/peers.c"; do
    gcc -std=c11 "${inc[@]}" -I"$HERE/../host" -include "$XS/tests/redirect.h" -c "$f" -o "$2/$(basename "$f" .c).o" || return 1
  done
  gcc -std=gnu11 "${inc[@]}" -I"$XS/tests" -I"$HERE/../host" "$XS/tests/fake_sdk.c" "$HERE/huge_pages_test.c" "$2"/*.o -lpthread -o "$2/test"
}
pages() { sudo bash -c "echo $1 > /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages"; }
run_all() {                                                    # run_all <folder with mixed_platform.c>: 0 if every check passes
  local out bad=0 d
  out=$(mktemp -d); chmod 755 "$out"
  build "$1" "$out" || { echo "BUILD FAILED"; return 3; }
  sudo bash -c 'for f in /sys/devices/system/node/node*/hugepages/hugepages-2048kB/nr_hugepages; do echo 0 > $f; done'
  check() { echo "- $1"; shift; "$@" || { echo "  ^ FAILED"; bad=1; }; }
  check "the machine is prepared, with the script of exchange-shell as it is" sudo "$XS/host/prepare_machine.sh" "$out/rings"
  pages 12
  check "a program with 7 fakes is killed, the next one finds the same 9 pages; the fakes exchange" sudo "$out/test" "$out" "$out/rings" killed
  check "the files are the expected ones" test "$(sudo ls "$out/rings" | tr '\n' ' ')" = "fake-1 fake-2 fake-3 fake-4 fake-5 fake-6 fake-7 ring-0 ring-host "
  check "a directory that is not a hugetlbfs" sudo "$out/test" "$out" "$out" fails "not on a hugetlbfs"
  sudo umount "$out/rings"
  check "a second ring directory" sudo "$XS/host/prepare_machine.sh" "$out/few"
  pages 6
  check "the pages end at the fifth fake: an error, not a crash" sudo "$out/test" "$out" "$out/few" fails "no free huge page"
  sudo umount "$out/few"
  pages 0
  return $bad
}

if [ "${2:-}" = --build-only ]; then T=$(mktemp -d); build "$HERE/../host" "$T"; echo "ok    huge pages: it builds (not run)"; exit 0; fi
[ "${GITHUB_ACTIONS:-}" = true ] || { echo "ERROR: this test changes the machine; it runs only on GitHub Actions" >&2; exit 2; }
run_all "$HERE/../host" && echo "ok    huge pages: every check passes" || { echo "FAIL  huge pages"; exit 1; }
[ "${2:-}" = --faults ] || exit 0

seen=0; all=0
fault() {                                                      # fault <text, there once> <replacement> <name>
  local t rc=0; t=$(mktemp -d); chmod 755 "$t"
  python3 - "$HERE/../host" "$t" "$LAB" "$1" "$2" <<'PY'
import os, sys
src, to, lab, old, new = sys.argv[1:]
for n in os.listdir(src):
    t = open(os.path.join(src, n)).read().replace('"../../', f'"{lab}/')      # the headers of the folders next to ours
    if n == 'mixed_platform.c':
        assert t.count(old) == 1, f'{old!r} is there {t.count(old)} times'
        t = t.replace(old, new)
    open(os.path.join(to, n), 'w').write(t)
PY
  all=$((all + 1))
  run_all "$t" > "$t/log" 2>&1 || rc=$?
  if [ $rc -ne 1 ]; then echo "FAIL  fault unseen, or not built: $3"; tail -5 "$t/log"; else seen=$((seen + 1)); echo "ok    fault seen: $3 ($(grep -B1 FAILED "$t/log" | head -1))"; fi
}
fault 'open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600);' '(unlink(path), open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600));' "the files are made anew at each start"
fault '"%s/fake-%d", dir, file);' '"%s/fake-%d", dir, file > 6 ? 6 : file);' "two fakes on the same page"
echo "faults: $seen seen of $all"
[ "$seen" -eq "$all" ]

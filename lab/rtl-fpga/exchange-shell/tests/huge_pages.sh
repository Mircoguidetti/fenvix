#!/bin/bash
# Real huge pages, real fpga_dma_mem.c of AWS, fake FPGAs. It reserves huge pages and mounts file systems, so it runs only on a machine
# made for it: .github/workflows/exchange-shell.yml. Uses sudo.
# Usage: huge_pages.sh <folder of aws-fpga> [--faults]     --faults: also breaks our files, one line at a time; each must make it fail
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); AWS=$(cd "$1" && pwd); SDK=$AWS/sdk/userspace
[ "${GITHUB_ACTIONS:-}" = true ] || { echo "ERROR: this test changes the machine; it runs only on GitHub Actions" >&2; exit 2; }

run_all() {                                                    # run_all <folder with host/ and tests/>: 0 if every check passes
  local src=$1 out rings bad=0
  out=$(mktemp -d); rings=$out/rings; chmod 755 "$out"
  local inc=(-I"$SDK/include" -DREAL_MEMORY -g -O1 -Wall -Wextra -Werror)
  gcc -std=gnu11 "${inc[@]}" -w -include "$src/tests/redirect.h" -I"$SDK/fpga_libs/fpga_pci" -c "$SDK/fpga_libs/fpga_pci/fpga_pci_sysfs.c" -o "$out/sysfs.o"
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/fpga_libs/fpga_dma/fpga_dma_mem.c" -o "$out/dma.o"
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/utils/log.c" -o "$out/log.o"
  gcc -std=gnu11 -w -I"$SDK/include" -c "$SDK/utils/io.c" -o "$out/io.o"
  gcc -std=c11 "${inc[@]}" -include "$src/tests/redirect.h" -c "$src/host/exchange_platform.c" -o "$out/platform.o"
  gcc -std=gnu11 "${inc[@]}" "$src/tests/fake_sdk.c" "$src/tests/huge_pages_test.c" "$out"/*.o -lpthread -o "$out/test"
  [ -x "$out/test" ] || { echo "BUILD FAILED"; return 3; }

  sudo bash -c 'for f in /sys/devices/system/node/node*/hugepages/hugepages-2048kB/nr_hugepages; do echo 0 > $f; done'
  check() { echo "- $1"; shift; "$@" || { echo "  ^ FAILED"; bad=1; }; }
  check "the machine is prepared" sudo "$src/host/prepare_machine.sh" "$rings"
  check "the ring directory is a hugetlbfs of 2 MiB pages, for root only" \
    test "$(sudo stat -f -c '%T %s' "$rings") $(sudo stat -c %a "$rings")" = "hugetlbfs 2097152 700"
  check "9 pages or more are there" test "$(cat /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages)" -ge 9
  check "a program is killed, the next one finds the same memory" sudo "$out/test" "$out" "$rings" killed
  sudo bash -c 'echo 12 > /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages'
  check "preparing again harms nothing" sudo "$src/host/prepare_machine.sh" "$rings"
  check "it does not take pages away" test "$(cat /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages)" -eq 12
  check "it does not mount twice" test "$(grep -c " $rings " /proc/mounts)" -eq 1
  check "nor touch the files" test "$(sudo ls "$rings" | tr '\n' ' ')" = "ring-0 ring-1 ring-host "
  check "a directory that is not a hugetlbfs" sudo "$out/test" "$out" "$out" fails "not on a hugetlbfs"
  mkdir "$out/big"; sudo mount -t tmpfs none "$out/big"
  check "prepare_machine.sh refuses another file system" bash -c "! sudo '$src/host/prepare_machine.sh' '$out/big'"
  sudo umount "$out/big"
  sudo rm "$rings/ring-1"
  sudo bash -c 'echo 2 > /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages'
  check "the pages are finished: an error, not a crash" sudo "$out/test" "$out" "$rings" fails "no free huge page"
  sudo rm -f "$rings/ring-0" "$rings/ring-1" "$rings/ring-host"                 # by name: this user cannot list the directory
  sudo bash -c 'echo 12 > /sys/kernel/mm/hugepages/hugepages-2048kB/nr_hugepages'
  sudo chmod 777 "$rings"; mkdir "$out/user"; sudo chown nobody "$out/user"
  # the runner's homes are closed to others: a copy of the program where nobody can read it
  check "without root: an error, not address 0" sudo -u nobody bash -c "ulimit -l unlimited 2>/dev/null; '$out/test' '$out/user' '$rings' fails 'physical address 0x0 '" 
  sudo umount "$rings"
  sudo rm -rf "$out"
  return $bad
}

run_all "$HERE/.." && echo "ok    huge pages: every check passes" || { echo "FAIL  huge pages"; exit 1; }
[ "${2:-}" = --faults ] || exit 0

T=$(mktemp -d); chmod 755 "$T"; seen=0; all=0
fault() {                                                      # fault <file> <text, once> <replacement> <name>
  rm -rf "$T/x"; mkdir -p "$T/x/exchange-shell" "$T/x/scambio-pcim"
  cp -r "$HERE/../host" "$HERE/../tests" "$T/x/exchange-shell/"; cp -r "$HERE/../../scambio-pcim/host" "$T/x/scambio-pcim/"
  python3 - "$T/x/exchange-shell/$1" "$2" "$3" <<'PY'
import sys
p, old, new = sys.argv[1:]
t = open(p).read()
assert t.count(old) == 1, f'{p}: {old!r} is there {t.count(old)} times'
open(p, 'w').write(t.replace(old, new))
PY
  all=$((all + 1))
  local rc=0
  run_all "$T/x/exchange-shell" > "$T/log" 2>&1 || rc=$?
  if [ $rc -ne 1 ]; then echo "FAIL  fault unseen, or not built: $4"; tail -5 "$T/log"; else seen=$((seen + 1)); echo "ok    fault seen: $4 ($(grep -B1 FAILED "$T/log" | head -1))"; fi
  mount | awk -v t="$T" '$3 ~ "/rings$|/big$" {print $3}' | xargs -r -n1 sudo umount
}
P=host/prepare_machine.sh; C=host/exchange_platform.c
fault $P 'echo "$PAGES" > "$f"' ':' "no page reserved, and the count not looked at"
fault $P '-lt "$PAGES" ]; then echo' '-ne "$PAGES" ]; then echo' "a larger reservation is lowered"
fault $P 'echo 9 || echo 5' 'echo 5 || echo 5' "too few pages on a machine with one node"
fault $P 'pagesize=2M,mode=0700' 'pagesize=2M,mode=0755' "rings open to everybody"
fault $P 'if ! mountpoint -q "$DIR"; then' 'if true; then' "mounted twice: the old rings are hidden"
fault $P '|| { echo "ERROR: $DIR is not' '|| true || { echo "ERROR: $DIR is not' "another file system accepted"
fault $C ' || fs.f_type != HUGETLBFS_MAGIC || fs.f_bsize != XS_PAGE)' ')' "any file system accepted"
fault $C 'if (pa == 0 || pa % XS_PAGE != 0)' 'if (pa % XS_PAGE != 0)' "address 0 accepted"
fault $C 'open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
  if (fd < 0) return fail(m, "cannot open %s: %s", path, strerror(errno));
  m->ring_fd' '(unlink(path), open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600));
  if (fd < 0) return fail(m, "cannot open %s: %s", path, strerror(errno));
  m->ring_fd' "the files are made anew at each start"
fault $C 'MPOL_F_NODE | MPOL_F_ADDR' 'MPOL_F_ADDR' "the node of a page is not read"
rm -rf "$T"
echo "faults: $seen seen of $all"
[ "$seen" -eq "$all" ]

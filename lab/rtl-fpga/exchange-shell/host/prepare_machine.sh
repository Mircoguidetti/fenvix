#!/bin/bash
# Prepares an F2 machine for exchange_platform.c: reserves 2 MiB huge pages and mounts the hugetlbfs that holds the rings.
# Run it as root once per boot, before the first host program. Running it again is harmless: it never lowers a reservation.
# Usage: prepare_machine.sh [ring directory] [pages per NUMA node]
#   Rings need one page per FPGA and one for the host. Default: 9 pages on a machine with one node, 5 per node otherwise (half of
#   the 8 FPGAs, and the host).
set -euo pipefail
DIR=${1:-/run/fnx-rings}
NODES=(/sys/devices/system/node/node[0-9]*)
[ -d "${NODES[0]}" ] || { echo "ERROR: no NUMA nodes in /sys" >&2; exit 1; }
PAGES=${2:-$([ "${#NODES[@]}" -eq 1 ] && echo 9 || echo 5)}

for node in "${NODES[@]}"; do
  f=$node/hugepages/hugepages-2048kB/nr_hugepages
  [ -e "$f" ] || { echo "ERROR: ${node##*/} has no 2 MiB huge pages" >&2; exit 1; }
  if [ "$(cat "$f")" -lt "$PAGES" ]; then echo "$PAGES" > "$f"; fi
  got=$(cat "$f")
  [ "$got" -ge "$PAGES" ] || { echo "ERROR: ${node##*/}: $got huge pages of $PAGES, memory is fragmented; do it right after boot" >&2; exit 1; }
  echo "${node##*/}: $got huge pages of 2 MiB"
done

mkdir -p "$DIR"
if ! mountpoint -q "$DIR"; then
  mount -t hugetlbfs -o pagesize=2M,mode=0700 none "$DIR"
fi
[ "$(stat -f -c '%T %s' "$DIR")" = "hugetlbfs 2097152" ] || { echo "ERROR: $DIR is not a hugetlbfs with 2 MiB pages" >&2; exit 1; }
echo "rings in $DIR"

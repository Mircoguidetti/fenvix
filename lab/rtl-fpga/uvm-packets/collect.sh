#!/bin/bash
# Copies the result lines of the GitHub Actions jobs into results/. Usage: bash collect.sh JOB_ID NAME
# Only lines made of counts, hashes and names of messages: a line that looks like data of the chip stops the script.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); O=$HERE/results/$2.txt; mkdir -p "$HERE/results"
gh api "repos/mircoguidetti/fenvix/actions/jobs/$1/logs" | sed -E 's/^[^ ]+Z //' | tr -d '\r' \
  | grep -E '^(agents [0-9]+ seed|    (today|packets): |same: [0-9]|PORTS [0-9]|[a-z_]+[0-9+-]*[a-z]*(_[a-z0-9]+)? \| (OK|BAD|NOT RUN) \|)' > "$O"
! grep -nE '\b[0-9a-f]{17,}\b' "$O" || { echo "data in the log?"; exit 1; }
echo "$O: $(wc -l < "$O") lines, sha256 $(sha256sum "$O" | cut -c1-16)"

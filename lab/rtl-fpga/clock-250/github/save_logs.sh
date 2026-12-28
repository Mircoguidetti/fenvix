#!/bin/bash
# save_logs.sh RUN FOLDER: the whole logs of the jobs that are over, in FOLDER/RUN, and jobs.tsv with a line for each job (id, status, how it ended, command).
# stuck.py --merge needs them: collect.py keeps only a few lines. Run it often: GitHub may lose the logs within days.
set -uo pipefail
D=$2/$1; mkdir -p "$D"; R=repos/mircoguidetti/fenvix/actions
for p in 1 2; do gh api "$R/runs/$1/jobs?per_page=100&page=$p" --jq '.jobs[]|[.id,.status,.conclusion//"-",.name]|@tsv'; done > "$D/jobs.tsv"
grep -P "\t(success|failure)\t" "$D/jobs.tsv" | while IFS=$'\t' read -r id _; do [ -s "$D/$id.log" ] || gh api "$R/jobs/$id/logs" > "$D/$id.log" || rm -f "$D/$id.log"; done
cut -f2,3 "$D/jobs.tsv" | sort | uniq -c

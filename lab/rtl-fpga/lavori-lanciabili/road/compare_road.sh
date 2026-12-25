#!/bin/bash
# road.py and road.awk must print the same account, also after a change of one input; a wrong input must be seen.  Usage: compare_road.sh
set -euo pipefail
cd "$(dirname "$0")"
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp road.py road.awk road_numbers.csv "$work"; cd "$work"
two() { python3 road.py > py.txt; awk -f road.awk road_numbers.csv > awk.txt; cmp -s py.txt awk.txt; }
two || { diff py.txt awk.txt; echo 'the two ways differ'; exit 1; }
lines=$(wc -l < py.txt) changes=0
for name in $(tail -n +2 road_numbers.csv | cut -d, -f1); do
    [[ $name == early_period || $name == six_5_fused ]] && continue       # tied to another input by a check; printed for the reader only
    cp ../"$(basename "$work")"/road_numbers.csv keep.csv; cp py.txt before.txt
    awk -F, -v OFS=, -v n="$name" '$1 == n { $2 = $2 * 1.03 } 1' keep.csv > road_numbers.csv
    [[ $name == vcpl_six_tries ]] && awk -F, -v OFS=, '$1 == "early_period" { $2 = $2 * 1.03 } 1' road_numbers.csv > t.csv && mv t.csv road_numbers.csv
    two || { diff py.txt awk.txt; echo "the two ways differ when $name changes"; exit 1; }
    cmp -s py.txt before.txt && { echo "$name changes nothing"; exit 1; }
    mv keep.csv road_numbers.csv; two; changes=$((changes + 1))
done
echo "$lines equal lines; equal also with each of $changes inputs moved by 3 %, and every one of them moves the account"

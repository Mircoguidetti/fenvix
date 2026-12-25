#!/bin/bash
# Every printed file of results/ that is a calculation, made again in both ways; stops at the first difference and then leaves results/ as it was.
# Usage: bash make_results.sh
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir "$T/new"
RUNS=${RUNS:-"ops-L14 words-L14 ops-L5 words-L5 words-L5-X1386 ops-L5-split2 words-L5-split2"}
PAIRS=${PAIRS:-"ops-L14:words-L14 ops-L5:words-L5 ops-L5-split2:words-L5-split2 ops-L5:ops-L5-split2 words-L5:words-L5-split2"}
NO_LOG="ops-L5"                                   # its log was lost (README): read from the report only
EXTRA="2805 2272 2322 2266 2334 2357 2602 2641"   # cycles quoted in the sheet that are not the period of a run of RUNS
same() { diff "$1" "$2" > /dev/null || { echo "DIFFERENT: $1 $2"; exit 1; }; }
CYCLES=""
for n in $RUNS; do CYCLES="$CYCLES $(jq -r 'if (.batches.exchange // 0) > 0 then .batches.period else .vcpl end' results/$n.rapporto.json)"; done
for n in $RUNS; do python3 read_reports.py results/$n.rapporto.json; done > "$T/new/reports.txt"
for n in $RUNS; do python3 read_reports.py --short results/$n.rapporto.json; done > "$T/new/reports-short.txt"
for n in $RUNS; do jq -r -f read_reports.jq results/$n.rapporto.json; done > "$T/second"; same "$T/new/reports-short.txt" "$T/second"
# third way, from the logs
for n in $RUNS; do [ $n = $NO_LOG ] || { python3 read_reports.py --short results/$n.rapporto.json > "$T/first"; awk -f read_reports.awk results/$n.log > "$T/second"; same "$T/first" "$T/second"; }; done
for p in $PAIRS; do a=results/${p%:*}.rapporto.json b=results/${p#*:}.rapporto.json
  echo "== ${p%:*} -> ${p#*:}" >> "$T/new/compare.txt"; python3 compare.py $a $b >> "$T/new/compare.txt"; jq -r -s -f compare.jq $a $b >> "$T/second.c"; done
grep -v '^==' "$T/new/compare.txt" > "$T/first"; same "$T/first" "$T/second.c"
# the exchange without the bell: with the last send of the weighted split (numbers.csv) and with the one of today's split; only the last four lines change
A=$(jq -r '[.batches.cuts[][-1]] | max' results/words-L5.rapporto.json); B=$(jq -r '[.batches.cuts[][-1]] | max' results/ops-L5.rapporto.json)
grep -q "^last_send,$A," numbers.csv || { echo "numbers.csv: last_send is not $A, the one of results/words-L5.rapporto.json"; exit 1; }
sed "s/^last_send,$A,.*/last_send,$B,results\/ops-L5.rapporto.json/" numbers.csv > "$T/numbers-ops.csv"
{ python3 no_bell.py numbers.csv; python3 no_bell.py "$T/numbers-ops.csv" | tail -4; } > "$T/new/no-bell.txt"
{ awk -F, -f no_bell.awk numbers.csv; awk -F, -f no_bell.awk "$T/numbers-ops.csv" | tail -4; } > "$T/second"; same "$T/new/no-bell.txt" "$T/second"
python3 balance_gain.py lane_numbers.csv 1.068:1.028 1.068:1.000 > "$T/new/balance-gain.txt"
awk -F, -v pairs="1.068:1.028 1.068:1.000" -f balance_gain.awk lane_numbers.csv > "$T/second"; same "$T/new/balance-gain.txt" "$T/second"
{ python3 late_send.py $A 940 1168; python3 late_send.py $B 940 1168; } > "$T/new/late-send.txt"
{ awk -v five=$A -v old="940 1168" -f late_send.awk; awk -v five=$B -v old="940 1168" -f late_send.awk; } > "$T/second"; same "$T/new/late-send.txt" "$T/second"
python3 speed.py $CYCLES $EXTRA > "$T/new/speed.txt"; awk -v cycles="$CYCLES $EXTRA" -f speed.awk > "$T/second"; same "$T/new/speed.txt" "$T/second"
python3 bound_gap.py ../corsia-lr10/risultati > "$T/new/bound-gap.txt"
jq -r -s '[.[] | select(.corsia == true and has("vcpl") and has("limite")) | 100 * (.vcpl - .limite) / .limite] | "\(length) schedules with the lane, 315 cores: from \(min * 10 | round / 10) to \(max * 10 | round / 10) % above their bound"' ../corsia-lr10/risultati/p*-k315-N4-s*.json > "$T/second"; same "$T/new/bound-gap.txt" "$T/second"
cp "$T"/new/*.txt results/
python3 check_numbers.py ../../../docs/rtl-fpga/speed-ideas/IDEE.md
echo "all the same in both ways"

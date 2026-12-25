#!/bin/bash
# table4.py and table4.sh, that share no code, must give the same numbers. Usage: bash compare4.sh MEASURE_CSV RATIO     Exit 0 if every number of one is in the other, in the same order.
set -euo pipefail
H=$(cd "$(dirname "$0")" && pwd); A=$(python3 "$H/table4.py" "$1" "$2"); B=$(bash "$H/table4.sh" "$1" "$2")
a=$(sed -nE 's/.*engine ([0-9.]+)x: middle ([0-9.]+-[0-9.]+), worst ([0-9.]+-[0-9.]+);.*/\1 \2 \3/p' <<< "$A"); b=$(awk -F' [|] ' 'NF == 6 {print $4 ($4 == 3 ? ".0" : ""), $5, $6}' <<< "$B")
c=$(sed -nE 's/.*UVM up to ([0-9.]+) us.*/\1/p; s/.*(never) 4x.*/0.00/p; s/.*needs an engine of ([0-9.]+)x.*/\1/p; s/.*4x with no engine.*/none/p' <<< "$A"); d=$(awk -F' [|] ' 'NF == 4 {sub(/.*(up to|needed) /, "", $2); print $2}' <<< "$B")
[ -n "$a" ] && [ -n "$c" ] && [ "$(wc -l <<< "$a")" = "$(grep -c 'engine .*middle' <<< "$A")" ] || { echo "nothing to compare"; exit 1; }
[ "$a" = "$b" ] && [ "$c" = "$d" ] && echo "SAME: $(wc -l <<< "$a") cases, $(wc -l <<< "$c") limits" || { diff <(echo "$a"; echo "$c") <(echo "$b"; echo "$d") | head -20; exit 1; }

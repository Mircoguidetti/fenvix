#!/bin/sh
# Way 2 of slack.py: with the slack added calendar.awk must give the same end, with half a day more a later one.
# Usage: slack-way2.sh works.csv slack.txt
end() { # case target work extra
    awk -F, -v OFS=, -v w="$3" -v x="$4" 'NR > 1 && $1 == w { $2 += x } { print }' "$LIST" > "$TMP/list.csv"
    awk -F, -f calendar.awk "$TMP/list.csv" | awk -F, -v c="$1" -v t="$2" '$1 == c && $2 == t { print $4 }'
}
LIST=$1; TMP=$(mktemp -d); bad=0; count=0
while IFS=, read -r case target work text; do
    case $text in 100*) x=99.5 ;; *) x=${text% days} ;; esac
    base=$(end "$case" "$target" "$work" 0)
    same=$(end "$case" "$target" "$work" "$x")
    more=$(end "$case" "$target" "$work" "$(echo "$x" | awk '{ print $1 + 0.5 }')")
    count=$((count + 1))
    [ -n "$base" ] && [ "$base" = "$same" ] || { echo "WRONG $case $target $work"; bad=1; }
    case $text in 100*) ;; *) [ "$more" != "$base" ] || { echo "WRONG $case $target $work"; bad=1; } ;; esac
done < "$2"
rm -r "$TMP"
echo "$count slacks checked, bad=$bad"; exit $bad

# The count of verdicts.py a second time, by another road: arrays filled file by file, nothing in common with it.
# Usage: awk -f verdicts.awk FAULTS ANSWERS_1.txt ANSWERS_2.txt SEEN...
FNR == 1 { file++ }
file == 1 && NF { listed[$1] = 1; total++; next }
(file == 2 || file == 3) && $2 == "NO" { no[$1]++; next }
file == 2 || file == 3 { next }
($1 in listed) && $2 ~ /^SEEN,?$/ { seen[$1] = 1 }
END {
    for (x in listed) { if (x in seen) s++; else if (no[x] == 2) n++; else missed++ }
    printf "%d faults, %d without effect, %d seen, %d not: %.1f %%\n", total, n, s, missed, 100 * s / (total - n)
}

# Second way for table.py, with nothing in common: takes the numbers out of the text of each line.  Usage: awk -f table.awk results/both/*.jsonl
function num(key) { return match($0, "\"" key "\": [0-9]+") ? substr($0, RSTART + length(key) + 4, RLENGTH - length(key) - 4) + 0 : -1 }
FNR == 1 { n++; file[n] = FILENAME; best[n] = 1e9; comp[n] = 1e9 }
{
    split($0, part, "\"fpgas\": "); all = part[2]; $0 = part[1]
    c = num("computation"); x[n] = num("X"); l[n] = num("L"); lane[n] = num("lane"); longest = 0
    while (match(all, /"period": [0-9]+/)) { v = substr(all, RSTART + 10, RLENGTH - 10) + 0; if (v > longest) longest = v; all = substr(all, RSTART + RLENGTH) }
    if (c * 1.024 > longest) longest = c * 1.024
    if (FNR == 1) { first[n] = longest; send[n] = num("last_send") }
    if (longest < best[n]) best[n] = longest
    if (c < comp[n]) comp[n] = c
    if ($0 !~ /"wrong": \[\]/) bad[n]++
}
END {
    for (i = 1; i <= n; i++) {
        printf "%d|%d|%s|%d|%.0f|%d|%.2f|%.2f|", substr(file[i], match(file[i], /-3[0-9][0-9]-/) + 1, 3), l[i], lane[i] ? "yes" : "no", x[i], first[i], send[i], 250000 / first[i] / 19.96, 229900 / first[i] / 19.96
        if (x[i]) printf "%.0f|%.2f|%.2f|", best[i], 250000 / best[i] / 19.96, 229900 / best[i] / 19.96; else printf "-|-|-|"
        printf "%d|%d\n", comp[i], bad[i]
    }
}

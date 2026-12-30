# Second way of already_measured.py: awk -F'|' -f already_measured.awk ../fase3a/risultati/corsa-21-12.txt
function val(name,   i, p) { for (i = 1; i <= NF; i++) { split($i, p, "="); if (p[1] == name) return p[2] } }
$2 == "M5" && $3 == "scheda_scrive_host_vede" && !m5 { m5 = val("p50") }
($2 == "M1" || $2 == "M2") && $3 == "beat=1" && !seen[$2]++ { split("min p50 p99 max", q, " "); for (k = 1; k <= 4; k++) t[$2, k] = 4 * val(q[k]) }
END {
  printf "M5 + M1, the sum used until now: %d ns\n", m5 + t["M1", 2]
  for (k = 1; k <= 4; k++) printf "M2, there and back, %s: %d ns; with one read at a time, the worst wait: %d ns\n", q[k], t["M2", k], t["M2", k] + t["M1", k]
}

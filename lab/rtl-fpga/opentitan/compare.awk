# Second way of compare.py, from the text of the rows: awk -f compare.awk ../obiettivo-uvm/vcs_public.csv results/ROWS.txt
BEGIN {FS = "|"; name["csrng_edn_concurrency_test"] = "chip_sw_csrng_edn_concurrency"; name["otp_ctrl_mem_access_test"] = "chip_sw_otp_ctrl_dai_lock"}
FNR == NR {split($0, f, ";"); if (FNR > 1) vcs[f[1]] = f[3] * 100000 / f[2] / 3600; next}
/^#/ {next}
!/\| (PASS|stopped at [0-9]+) +\| exit 0/ {print "left out: " $0; next}
{split($1, w, " "); id = w[1]; part = "whole"; if (match(id, /-[0-9]+$/)) {part = substr(id, RSTART + 1); id = substr(id, 1, RSTART - 1)}
 p = id ~ /csrng/ ? "csrng_edn_concurrency_test" : "otp_ctrl_mem_access_test"; sub("-" p, "", id); split($2, c, " "); split($3, s, " ")
 k = id " " p " " part; n[k]++; v[k, n[k]] = c[1] / s[1]; program[k] = p}
END {for (k in n) {m = n[k]; for (i = 1; i <= m; i++) a[i] = v[k, i]; for (i = 1; i <= m; i++) for (j = i + 1; j <= m; j++) if (a[j] < a[i]) {t = a[i]; a[i] = a[j]; a[j] = t}
 x = m % 2 ? a[(m + 1) / 2] : (a[m / 2] + a[m / 2 + 1]) / 2; printf "%s runs %d %.0f VCS %.0f ratio %.1f 5.5 times this %.0f kHz\n", k, m, x, vcs[name[program[k]]], x / vcs[name[program[k]]], 5.5 * x / 1000 | "sort"}}

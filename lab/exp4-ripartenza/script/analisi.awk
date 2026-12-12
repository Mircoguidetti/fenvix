# Metodo 2 (awk), indipendente da analisi.py: rifà da campioni.csv e prove.csv la RAM media nell'attesa
# (usage - cache - min(SwapCached, usage - rss - cache - altro) + zram) e da prove.csv mediana e massimo del tempo per condizione.
# Uso: awk -F, -f analisi.awk campioni.csv prove.csv | sort
FNR == NR { k = $1 SUBSEP $2; u = $4 - $8 - $5 - $9; if (u < 0) u = 0; sc = ($6 < u) ? $6 : u
            s[k] += $4 - $5 - sc + $7; n[k]++; next }
{ t[$1, ++nt[$1]] = $3 }
END {
  for (k in s) { split(k, a, SUBSEP); r[a[1]] += s[k] / n[k] / 1048576; np[a[1]]++ }
  for (c in np) {
    m = nt[c]
    for (i = 1; i <= m; i++) v[i] = t[c, i]
    for (i = 2; i <= m; i++) { x = v[i]; j = i - 1; while (j > 0 && v[j] > x) { v[j + 1] = v[j]; j-- } v[j + 1] = x }
    med = (m % 2) ? v[(m + 1) / 2] : (v[m / 2] + v[m / 2 + 1]) / 2
    printf "%-15s n=%2d RAM_MiB=%7.1f tempo_mediana=%.3f tempo_max=%.3f\n", c, np[c], r[c] / np[c], med, v[m]
  }
}

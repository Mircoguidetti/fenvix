# Secondo modo di analisi_alterna.py: stessa domanda, calcolo separato (mediane con ordinamento a mano).
# Uso: awk -F, -f analisi_alterna.awk misure_alterna.csv
function med(s,   a, n, i, j, x) { n = split(s, a, " ");
  for (i = 2; i <= n; i++) { x = a[i] + 0; for (j = i - 1; j >= 1 && a[j] + 0 > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
  return (n % 2) ? a[(n + 1) / 2] : (a[n / 2] + a[n / 2 + 1]) / 2 }
BEGIN { TV = 1000000 / 9270; TN = 1000000 / 27800; ATT[1] = "25f95a66e5a3a271"; ATT[8] = "00ef9d4098959b85" }
NR > 1 && $6 == "OK" && $5 == 621533 && $7 == ATT[$1] { t[$1 "," $2 "," $3] = $4 / 621533 * 1000000; n[$1] = 1; r[$1 "," $3] = 1 }
END {
  split("uvm17 uvm20", U, " ")
  for (a in n) for (q = 1; q <= 2; q++) {
    s1 = ""; s3 = ""; sq = ""
    for (k in r) { split(k, p, ","); if (p[1] != a) continue
      b1 = t[a ",rtl-" U[q] "," p[2]] - t[a ",rtl-base," p[2]]; b3 = t[a ",rip-" U[q] "," p[2]] - t[a ",rip-base," p[2]]
      s1 = s1 " " b1; s3 = s3 " " b3; sq = sq " " b3 / b1 }
    m1 = med(s1); m3 = med(s3)
    printf "N=%d %s: B modo 1 %.2f us, B modo 3 %.2f us, B3/B1 mediana %.3f; velocità lr10 RT 0/2/10 modo 3: %.2f / %.2f / %.2f\n",
      a, U[q], m1, m3, med(sq), (TV + m1) / (TN + m3), (TV + m1) / (TN + m3 + 2), (TV + m1) / (TN + m3 + 10)
  }
}

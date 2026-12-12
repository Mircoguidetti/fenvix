# Controllo in awk della prova 3: da prove.csv (cond,rep,ram,cpu,pronto,W) rifà medie e densità con u = 0,1.
# Uso: awk -F, -f analisi.awk prove.csv
{ r[$1] += $3; c[$1] += $4; n[$1]++; W = $6 }
END {
  q = 0.9; lav = W * (1 - q) / q; RN = r["N"] / n["N"]; RS = 30 * 1024 * 0.9; CS = 8 * 0.9
  for (k in n) {
    ram = (r[k] / n[k] * W + RN * lav) / (lav + W); core = (c[k] / n[k] + 0.1 * lav) / (lav + W)
    a = RS / ram; b = CS / core
    printf "%-9s n=%2d RAM=%6.1f CPU=%6.2f densita_u0.1=%4.0f\n", k, n[k], r[k] / n[k], c[k] / n[k], (a < b) ? a : b
  }
}

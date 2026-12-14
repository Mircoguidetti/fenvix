# Revisione S giro 5 (rilievo G5-A1) - METODO 2, indipendente: riempimento a passi di 1 GB, server per server.
# Uso: awk -f RG_quote_misurate.awk < /dev/null.  Stesse fonti e stessi K del metodo 1 (RG_quote_misurate.py).
# Per ogni server limitato dalla RAM (90 su 100) si vende 1 GB di VM alla volta finche' la DRAM occupata,
# (GB venduti) x (1 - K), resta entro 512 GB; il guadagno e' (GB venduti - 512). Nessuna formula k/(1-k).
BEGIN {
  n = split("0.048 0.064 0.07 0.19 0.20 0.32 0.30", K, " ")
  split("Google_cov15|Google_cov20|Meta_app_min|Meta_app_max|Meta_tot_min|Meta_tot_max|S3_caso1", NM, "|")
  for (j = 1; j <= n; j++) {
    tot = 0
    for (s = 1; s <= 90; s++) { v = 512; while ((v + 1) * (1 - K[j]) <= 512 + 1e-9) v++; tot += v - 512 }
    printf "  %-14s K = %5.1f%%  (A) = %6d GB  a noi %6.0f euro/anno\n", NM[j], 100 * K[j], tot, tot * 5.99 / 4 * 12 * 0.25
  }
}

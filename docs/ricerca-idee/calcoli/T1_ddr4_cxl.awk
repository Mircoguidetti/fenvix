# Secondo modo (awk + sort), stesso conto di T1_ddr4_cxl.py.
# Uso: awk '!/^#/ && NF {printf "%.6f\n", $2/$1}' T1_ddr4_cxl.dati | sort -g | awk -f T1_ddr4_cxl.awk
{ v[NR] = $1 }
END {
  n = NR; med = (n % 2) ? v[(n+1)/2] : (v[n/2] + v[n/2+1]) / 2
  printf "inserzioni: %d\n", n
  printf "DDR4 usata USD/GB: min %.2f mediana %.2f max %.2f\n", v[1], med, v[n]
  d5e = 3000 / 64; printf "DDR5 nuova EUR/GB (limite basso): %.2f\n", d5e
  split("1.0855", c, " "); split("min mediana max", nm, " ")
  x[1] = v[1]; x[2] = med; x[3] = v[n]
  for (i = 1; i <= 1; i++) for (j = 1; j <= 3; j++) {
    d5 = d5e * c[i]
    printf "cambio %.4f: DDR5 %.2f USD/GB; DDR4 %s %.2f; rapporto %.1fx; scheda pareggio 512 GB: %.0f USD\n", c[i], d5, nm[j], x[j], d5 / x[j], 512 * (d5 - x[j])
  }
}

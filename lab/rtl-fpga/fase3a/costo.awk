# Secondo modo di costo.py: stessi prezzi, conto per voce in centesimi di dollaro, poi in euro.
# Uso: awk -F= -f costo.awk aws/tetto.sh   (i tempi si leggono da lì, l'unico posto)
/^[A-Z_]+=[0-9]+$/ { t[$1] = $2 }
END {
  v[1] = "tipico"; m[1] = t["TIPICO_MIN"]; v[2] = "tetto"; m[2] = t["TETTO_MIN"] + t["AVVIO_MIN"]
  for (i = 1; i <= 2; i++) {
    ore = m[i] / 60
    cent = ore * 198 + 300 * 8 / 730 * ore + 0.5 * ore     # f2.6xlarge, disco 300 GB, IPv4
    printf "%s: %d min, %.4f $ = %.2f EUR con IVA\n", v[i], m[i], cent / 100, cent / 100 / 1.0855 * 1.22
  }
}

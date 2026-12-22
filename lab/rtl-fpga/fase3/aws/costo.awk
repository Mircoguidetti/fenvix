# Secondo modo di costo.py: stessi prezzi, conto per voce in centesimi di dollaro, poi in euro.
# Uso: awk -F= -f costo.awk tetto.sh
/^[A-Z_]+=[0-9]+$/ { t[$1] = $2 }
END {
  v[1] = "presto"; m[1] = t["PRESTO_MIN"]; v[2] = "tipico"; m[2] = t["TIPICO_MIN"]
  v[3] = "tetto"; m[3] = t["TETTO_MIN"] + t["AVVIO_MIN"]
  for (i = 1; i <= 3; i++) {
    ore = m[i] / 60
    cent = ore * 80.64 + 200 * 8 / 730 * ore + 0.5 * ore     # m7i.4xlarge, disco 200 GB, IPv4
    e = cent / 100 / 1.0855 * 1.22
    printf "%s: %d min, %.4f $ = %.2f EUR con IVA (%.1f%% dei 75 EUR)\n", v[i], m[i], cent / 100, e, 100 * e / 75
  }
}

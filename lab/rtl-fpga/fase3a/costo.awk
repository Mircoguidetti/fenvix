# Secondo modo di costo.py: stessi prezzi, conto per voce in centesimi di dollaro, poi in euro.
BEGIN {
  n = split("tipico 60 tetto 135", v, " ")
  for (i = 1; i <= n; i += 2) {
    ore = v[i+1] / 60
    cent = ore * 198 + 300 * 8 / 730 * ore + 0.5 * ore     # f2.6xlarge, disco 300 GB, IPv4
    printf "%s: %d min, %.4f $ = %.2f EUR con IVA\n", v[i], v[i+1], cent / 100, cent / 100 / 1.0855 * 1.22
  }
}

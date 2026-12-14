# U2 drawback - versione 2. Rifà in awk SOLO il Metodo 2 (base dati indipendente dal Metodo 1):
# rimborsabile = riesportazioni Census 2025 x aliquota media (base / importazioni Census 2025) x 0,99 x k
# chiesto      = base x quota ufficiale 2018 (OIG/CBP 1,2505 mld$ su 41,3 mld$ di dazi)
# Dati: U4023:2315 (420.840 M$), U4023:376 (3.414.511 M$), U4022:131-142, U2034:87, U2032:81,97,120.
BEGIN {
  reexp = 420840; imp = 3414511          # milioni di $
  chiesto18 = 1250.507327; dazi18 = 41300 # milioni di $
  base[1] = 195000 - 90000;          nome[1] = "con 232"
  base[2] = 195000 - 90000 - 29500;  nome[2] = "senza 232"
  for (i = 1; i <= 2; i++) {
    for (k = 0.5; k <= 1.01; k += 0.5) {
      pot = reexp * (base[i] / imp) * 0.99 * k
      ch  = base[i] * chiesto18 / dazi18
      printf "%-9s k=%.1f: rimborsabile %6.0f M$, chiesto %5.0f M$, non chiesto %6.0f M$\n", nome[i], k, pot, ch, pot - ch
    }
  }
}

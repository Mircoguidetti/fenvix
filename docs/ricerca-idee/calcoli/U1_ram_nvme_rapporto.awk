# Secondo modo (altro programma) per U1_ram_nvme_rapporto.py: quanti GB di disco costano come 1 GB di RAM,
# fatto 100 prima e dopo, con gli indici e moltiplicatori di U1023 r.211-216.
BEGIN {
  n = split("604/323 9/7 12/7 6/7", c, " ")
  for (i = 1; i <= n; i++) { split(c[i], x, "/"); printf "RAM %s / disco %s: GB di disco per 1 GB di RAM da 100 a %.0f\n", x[1], x[2], 100 * x[1] / x[2] }
}

# J1 - secondo metodo, indipendente: risparmio per GB di DRAM spostato su NVMe.
# risparmio_per_GB = prezzo_DRAM - costo_NVMe_per_GB * (GB_disco_comprati / GB_livello)
# Stessi dati del .py ma conto per GB e per due tagli di host (1 TB e 2 TB logici, 1:1).
# NVMe: costo di un disco 1.6 TB = 128 GB di DRAM [J1008]  -> per GB = p*128/1600
BEGIN {
  n = split("40.89 68 78", P, " ")
  split("1024 2048", H, " ")
  drive = 1600
  for (i = 1; i <= n; i++) {
    p = P[i]; nvgb = p * 128 / drive
    for (j = 1; j <= 2; j++) {
      logical = H[j]; tier = logical / 2
      for (m = 1; m <= 2; m++) {
        disks = m * (tier > drive ? 2 : 1)
        bought = disks * drive
        per_gb = p - nvgb * bought / tier
        printf "DRAM %6.2f $/GB host %4d GB tier %4d GB dischi %d: risparmio %7.2f $/GB spostato, %8.0f $/host\n", p, logical, tier, disks, per_gb, per_gb * tier
      }
    }
  }
}

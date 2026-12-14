# Rifatto in modo indipendente: si parte dal risparmio dell'intero cluster e si divide per host,
# invece di partire dal costo per host. Stessi dati di Y2_valore_mercato.py (fonti nel .py).
BEGIN {
  # cluster tipo: 50 host da 30.000 $ con rinnovo in 5 anni
  n = 50; costo = 30000; anni = 5; quota = 0.25
  split("0.10 0.20 0.33", p, " "); split("basso medio alto", nome, " ")
  print "B) Cluster da " n " host: spesa ferro annua = " n*costo/anni " $"
  for (i = 1; i <= 3; i++) {
    host_liberati = n * p[i]
    risp_cluster = host_liberati * costo / anni
    a_noi_cluster = risp_cluster * quota
    printf "   %s: %.1f host liberati, %d $/anno di risparmio, a noi %d $/anno = %.0f $/host\n", nome[i], host_liberati, risp_cluster, a_noi_cluster, a_noi_cluster / n
    fee[i] = a_noi_cluster / n
  }
  # Turbonomic: licenza totale del cluster / host
  printf "C) Turbonomic HorizonIQ: 300 VM x 135 = %d $/anno su 19 host = %.0f $/host\n", 300*135, 300*135/19
  printf "   Turbonomic Denver: 1500 VM x 135 = %d $/anno su 40 host = %.0f $/host\n", 1500*135, 1500*135/40
  printf "   VCF listino: 2 CPU x 16 core x 350 = %d $/host; reale %d-%d\n", 2*16*350, 2*16*185, 2*16*275
  printf "D) Budget liberato verso Proxmox Standard (2 x 550): %d-%d per host\n", 2*16*185 - 1100, 2*16*350 - 1100
  printf "E) Crescita host Proxmox apr 2025 -> nov 2026: %.1f M\n", (2.6 - 1.5)
  for (i = 1; i <= 3; i++) printf "F) %s: per 1 M$ servono %.0f host, %.0f clienti da 50 host\n", nome[i], 1e6/fee[i], 1e6/fee[i]/50
  printf "   quota sui 2,6 M host Proxmox (medio): %.4f%%\n", 100 * (1e6/fee[2]) / 2.6e6
}

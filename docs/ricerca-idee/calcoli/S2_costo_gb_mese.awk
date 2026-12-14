# Uso: awk -f S2_costo_gb_mese.awk < /dev/null
# S2 - CONTROLLO ARITMETICO del .py (giro 2, rilievo S2-5): stesse costanti e stessa formula riordinata (per host
# e poi diviso per G). Controlla solo i conti, NON le ipotesi. Il secondo modo indipendente e'
# S2_costo_gb_mese_hetzner.awk (altra fonte di prezzo).
# Cosa vendiamo e a chi: software che sposta le pagine fredde delle VM KVM fuori dalla DRAM locale,
#   per provider di hosting medi e MSP che comprano i server. Qui solo costo per GB-mese, niente mercato.
# Esempio: un host con G GB di pagine fredde da sistemare (G = 64, 128, 256).
# Per ogni posto: costo annuo per l'host (hardware comprato / anni) -> diviso per G e per 12.
#   DRAM: G GB x 47 euro [K2062], ammortizzati in A anni.
#   NVMe: si compra un disco intero da 30 TB a 22.600 $ [J1035] ma se ne usa solo la parte G x 2 (mirror):
#         costo = 22600 $ x (2G / 30000) -> in euro con 1 EUR = 7,09/5,99 $ [K2005], in A anni.
#   RDMA: 600 $ NIC + 318 $ switch + 52 $ OPEX in 3 anni [S2002] -> in euro per anno, per host.
#   RAM vendibile: G x 1,25 (EC) x 5,99/4 euro/mese x 12 [K2005].
BEGIN {
  usd = 7.09/5.99
  for (A = 3; A <= 5; A += 2) {
    printf "== ammortamento %d anni (euro per GB-mese) ==\n", A
    for (G = 64; G <= 256; G *= 2) {
      dram_anno = G*47/A
      nvme_anno = 22600*(2*G/30000)/usd/A
      rdma_anno = (600+318+52)/usd/3
      vend_anno = G*1.25*(5.99/4)*12
      printf "G=%3d  DRAM %.4f  NVMe %.4f  RDMA+EC %.4f  RDMA+EC+NVMe_backup %.4f  RAM_vendibile_EC %.4f\n", \
        G, dram_anno/G/12, nvme_anno/G/12, rdma_anno/G/12, (rdma_anno+nvme_anno)/G/12, vend_anno/G/12
    }
    # pareggio RDMA = NVMe: rdma_anno = 22600*2*G/30000/usd/A  ->  G = rdma_anno*A*usd*30000/(22600*2)
    printf "pareggio RDMA=NVMe: G = %.0f GB per host\n\n", (970/usd/3)*A*usd*30000/(22600*2)
  }
}
# Rete, secondo modo: byte al microsecondo = Gbit/s * 1000 / 8 ; pagine/s = 1e6 / tempo_pagina_us
END {
  n = split("1 10 25 100", g, " ")
  for (i = 1; i <= n; i++) { bpus = g[i]*1000/8; t = 4096/bpus; printf "%3d Gbit/s: %6.2f us/pagina, %8.0f mila pagine/s\n", g[i], t, 1e6/t/1e3 }
}
# Sensibilita', secondo modo: costo annuo per host a 256 GB -> rapporto fra i costi annui
END {
  usd = 7.09/5.99
  for (A = 3; A <= 5; A += 2) {
    rdma = 970/usd/3; nvme = 22600*(2*256/30000)/usd/A; dram = 256*47/A
    printf "A=%d anni: NVMe deve salire di %.1f volte per pareggiare RDMA; DRAM costa %.1f volte RDMA\n", A, rdma/nvme, dram/rdma
  }
}

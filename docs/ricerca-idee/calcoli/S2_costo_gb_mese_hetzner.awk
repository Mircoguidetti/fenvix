# Uso: awk -f S2_costo_gb_mese_hetzner.awk < /dev/null
# S2 (giro 2) - SECONDO MODO INDIPENDENTE (rilievo S2-5): altra fonte di prezzo e altro conto.
# Cosa vendiamo e a chi: software che sposta le pagine fredde delle VM KVM fuori dalla DRAM locale, per provider
#   di hosting medi e MSP che comprano (o affittano) i server. Qui solo costo per GB-mese, niente mercato.
# Differenze dal metodo 1 (S2_costo_gb_mese.py):
#   - fonte di prezzo diversa: listino di AFFITTO MENSILE dei componenti in piu' di un server dedicato Hetzner,
#     pagina aggiornata il 2026-12-01, prezzi senza IVA [S4018 r.15-115, r.146-211]. Nel metodo 1: prezzi di
#     ACQUISTO (DRAM 47 euro/GB [K2062], NVMe 22.600 $ per 30 TB [J1035]) con ammortamento 36/60 mesi.
#   - niente ammortamento, niente cambio euro/dollaro: il listino e' gia' in euro al mese.
#   - conto PER HOST: si sceglie quanti GB freddi G ha l'host, si somma cosa si affitta (moduli DRAM interi; dischi
#     in PROPORZIONE, si usa una parte di un disco), poi si divide per G. Correzione giro 3 (rilievo R-B4): con G
#     multiplo di 64 i moduli interi non cambiano nulla, quindi in pratica e' un conto per GB come il metodo 1.
#   - rete: prezzo 2026 di una rete 25 GbE (scheda + porta + quota di switch) al posto di RDMA Hydra 2022.
# Limite: e' il prezzo di Hetzner al suo cliente (c'e' dentro il suo margine), non il costo di chi compra.
#   La pagina non dice se schede e switch da 25 Gbit fanno RDMA (RoCE): non verificato.
# Dati [S4018]: DDR5 Reg. ECC: passo da 64 GB 119 euro/mese (r.110-112), da 96 GB 190 (r.113-115);
#   DDR4 Reg. ECC: passo da 64 GB 64 euro/mese (r.89-91). NVMe Datacenter: 3,84 TB 153, 7,68 TB 254,
#   15,36 TB 438 euro/mese (r.61-69). Rete: Dual 25 Gbit NIC 12, LAN connection 25 Gbit 7,50,
#   8-Port 25 Gbit Switch 68 euro/mese (r.162-163, r.178-179, r.209-210).
function ceil(x) { return (x == int(x)) ? x : int(x) + 1 }
BEGIN {
  rete25 = 12 + 7.50 + 68 / 8      # euro/mese per host: scheda + porta + 1/8 di switch a 8 porte
  printf "Rete 25 GbE in affitto: %.2f euro/mese per host\n\n", rete25
  n = split("64 128 256 512", GS, " ")
  for (i = 1; i <= n; i++) {
    G = GS[i]
    dram5 = ceil(G / 64) * 119              # moduli DDR5 interi da 64 GB
    dram4 = ceil(G / 64) * 64               # moduli DDR4 interi da 64 GB
    # NVMe: si usa una parte di un disco gia' presente (costo proporzionale), mirror x2
    nv768 = 2 * G * 254 / 7680
    nv1536 = 2 * G * 438 / 15360
    nv384 = 2 * G * 153 / 3840
    # pool: RAM ferma di un altro host (gia' pagata) + ridondanza EC su altra RAM ferma (0) + rete
    pool_gia = 0                            # rete veloce gia' presente
    pool_nuova = rete25                     # rete 25 GbE da aggiungere su ogni host
    printf "G=%3d GB freddi per host (euro per GB-mese):\n", G
    printf "  DRAM DDR5 %.3f | DRAM DDR4 %.3f\n", dram5 / G, dram4 / G
    printf "  NVMe mirror: 15,36 TB %.4f | 7,68 TB %.4f | 3,84 TB %.4f\n", nv1536 / G, nv768 / G, nv384 / G
    printf "  pool RAM ferma: rete gia' presente %.4f | rete 25 GbE nuova %.4f | + copia su NVMe 7,68 TB %.4f\n", \
      pool_gia / G, pool_nuova / G, (pool_nuova + nv768) / G
    printf "  DRAM DDR5 / NVMe 7,68 TB = %.0f volte\n\n", (dram5 / G) / (nv768 / G)
  }
  # pareggio: GB per host perche' la rete 25 GbE nuova costi come l'NVMe in mirror
  printf "Pareggio rete 25 GbE nuova = NVMe mirror: %.0f GB (7,68 TB), %.0f GB (15,36 TB), %.0f GB (3,84 TB) per host\n", \
    rete25 / (2 * 254 / 7680), rete25 / (2 * 438 / 15360), rete25 / (2 * 153 / 3840)
}

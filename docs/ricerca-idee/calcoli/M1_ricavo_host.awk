# M1 - METODO B (awk), indipendente dal metodo A:
#  - GB continui (niente arrotondamento a VM intere): ricavo = GB in piu' x prezzo per GB x 12;
#  - in piu', un prezzo "solo RAM": DigitalOcean v5 Shared, memoria 0,0162 $/ora per 4 GB [M1007],
#    x 730 ore/mese (convenzione; DO v5 fattura le ore reali): e' la parte del prezzo che paga la sola RAM;
#  - costo NVMe calcolato per GB di RAM venduta (disco per GB del piano) invece che per VM.
BEGIN {
  eur = 7.09/5.99; nvme = 22600/30000/eur; dram = 512; q = 0.25
  n = split("Hetzner_CX23:5.99:4:40 Hetzner_CPX22:19.99:4:80 netcup_VPS500:8.26:4:64 IONOS_M+:12:4:120 Contabo_VPS10:4.50:8:75 Aruba_O2A4:6.29:4:40 OVH_VPS1:3.8357:4:40 Hostinger_KVM1:10.1301:4:50 DO_Basic4:20.2775:4:80 Vultr_4GB:20.2775:4:100 Linode_8GB:40.5550:8:160", P, " ")
  # (prezzi USD gia' convertiti a mano con 1 EUR = 1,1836 $: 4.54->3.8357, 11.99->10.1301, 24->20.2775, 48->40.5550)
  ram_only = 0.0162*730/4/eur   # EUR per GB-mese, solo memoria, DO v5
  printf "prezzo solo RAM DO v5: %.3f EUR/GB-mese\n", ram_only
  for (fi = 25; fi <= 35; fi += 5) {
    f = fi/100; extra = dram/(1-f) - dram; cold = dram/(1-f)*f
    printf "\n== fredda %d%%: +%.1f GB\n", fi, extra
    for (i = 1; i <= n; i++) {
      split(P[i], a, ":"); pgb = a[2]/a[3]
      ric = extra*pgb*12
      costo = (extra*a[4]/a[3] + cold)*2*nvme/5
      printf "%-16s %.2f EUR/GB-mese  ricavo %8.0f  NVMe %6.0f  netto %8.0f  quota %7.0f\n", a[1], pgb, ric, costo, ric-costo, (ric-costo)*q
    }
    ro = extra*ram_only*12; cro = cold*2*nvme/5
    ra = extra*2.40*12; printf "%-16s %.2f EUR/GB-mese  ricavo %8.0f  NVMe %6.0f  netto %8.0f  quota %7.0f (solo RAM, Aruba VPC +1 GB, M1056)\n", "Aruba_soloRAM", 2.40, ra, cro, ra-cro, (ra-cro)*q
    printf "%-16s %.2f EUR/GB-mese  ricavo %8.0f  NVMe %6.0f  netto %8.0f  quota %7.0f (solo RAM, senza disco VM)\n", "DO_v5_soloRAM", ram_only, ro, cro, ro-cro, (ro-cro)*q
  }

  extra = 0.26*dram; printf "\n== scenario Coach (+26%% VM): +%.1f GB\n", extra
  for (i = 1; i <= n; i++) { split(P[i], a, ":"); printf "%-16s ricavo %8.0f EUR/a lordo\n", a[1], extra*a[2]/a[3]*12 }
  d = 3000/64; printf "\n== mesi per ripagare 1 GB di DRAM a %.1f EUR/GB\n", d
  for (i = 1; i <= n; i++) { split(P[i], a, ":"); printf "%-16s %5.1f mesi\n", a[1], d/(a[2]/a[3]) }
  printf "%-16s %5.1f mesi\n%-16s %5.1f mesi\n", "Aruba_soloRAM", d/2.40, "DO_v5_soloRAM", d/ram_only
}

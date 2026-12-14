#!/usr/bin/env python3
"""S2 - Costo per GB-mese di 1 GB di memoria FREDDA di una VM KVM, messo in 3 posti diversi.

Cosa vendiamo e a chi: un software che sposta le pagine fredde delle VM KVM su un posto piu' economico
della DRAM locale, per provider di hosting medi e MSP (Proxmox, OpenStack, VPS) che comprano i server.
Qui NON si stima il mercato: si confronta solo il costo per GB-mese di tre posti per la stessa pagina fredda.

Cosa si conta (per 1 GB di pagine fredde, al mese):
  (a) DRAM in piu' sull'host: prezzo DRAM / mesi di ammortamento.
  (b) NVMe locale: prezzo NVMe per GB x 2 (mirror RAID1) / mesi di ammortamento.
  (c) RAM libera di un altro server dello stesso provider (gia' pagata):
      c1 RAM davvero ferma (non vendibile, es. host pieno di CPU): costo = ridondanza + rete.
         - ridondanza "copia su NVMe" (come Infiniswap [S2001]): costo NVMe (b) in piu'.
         - ridondanza "erasure coding" k=8 r=2 -> 1,25x [S2002]: consuma solo altra RAM ferma (0 euro).
         - ridondanza "replica" 2x [S2002]: idem, 0 euro ma il doppio di RAM ferma.
         - rete TCP sulle schede che ci sono gia': 0 euro in piu' (ipotesi).
         - rete RDMA: Hydra 970 $ per macchina in 3 anni (NIC 600 $ + switch 318 $ + OPEX 52 $) [S2002],
           diviso per i GB prestati/presi da quella macchina (ipotesi: 64, 128, 256 GB).
      c2 RAM che si potrebbe vendere come VM: costo opportunita' = prezzo di vendita della RAM
         (Hetzner CX23 5,99 euro/mese per 4 GB [K2005], TETTO perche' il prezzo comprende CPU e disco)
         x fattore di ridondanza (1,25 / 2).
NON si conta: CPU per cifrare (non verificata, S2011 bloccata), lavoro di installazione, licenza nostra,
              costo del software, energia.

Dati (con fonte):
  DRAM ~47 euro/GB (Hostinger, memo) [K2062]
  NVMe 22.600 $ per 30 TB [J1035, dal memo/calcolo M1]; 1 EUR = 7,09/5,99 USD [K2005]
  Hetzner CX23 5,99 euro/mese per 4 GB [K2005]
  Hydra TCO RDMA 970 $ per macchina in 3 anni [S2002]
Ipotesi: ammortamento 36 o 60 mesi; mirror NVMe x2.
Giro 2: il secondo modo DAVVERO indipendente (altra fonte di prezzo: affitto mensile Hetzner 2026, per host) e'
  S2_costo_gb_mese_hetzner.awk. S2_costo_gb_mese.awk resta solo come CONTROLLO ARITMETICO (stesse costanti).
"""

EUR_USD = 7.09 / 5.99
DRAM_EUR_GB = 47.0
NVME_EUR_GB = 22600 / 30000 / EUR_USD
VPS_EUR_GB_MESE = 5.99 / 4
RDMA_USD_MACCHINA_3ANNI = 970.0
MIRROR = 2


def costi(mesi):
    a = DRAM_EUR_GB / mesi
    b = NVME_EUR_GB * MIRROR / mesi
    righe = [("(a) DRAM in piu' sull'host", a), ("(b) NVMe locale (mirror x2)", b)]
    righe.append(("(c1) RAM ferma, TCP, ridondanza EC 1,25x (solo RAM ferma)", 0.0))
    # giro 2 (rilievo S2-2): se schede RDMA e switch ci sono GIA' (condizione 1 del verdetto), sono gia' pagati
    righe.append(("(c1) RAM ferma, RDMA GIA' PRESENTE (gia' pagato), EC 1,25x", 0.0))
    righe.append(("(c1) RAM ferma, TCP, copia di sicurezza su NVMe", b))
    rdma_eur_mese = RDMA_USD_MACCHINA_3ANNI / EUR_USD / 36
    for gb in (64, 128, 256):
        righe.append((f"(c1) RAM ferma, RDMA, EC 1,25x, {gb} GB per macchina", rdma_eur_mese / gb))
    for fatt, nome in ((1.25, "EC 1,25x"), (2.0, "replica 2x")):
        righe.append((f"(c2) RAM vendibile (prezzo CX23), {nome}", VPS_EUR_GB_MESE * fatt))
    return righe


if __name__ == "__main__":
    print(f"NVMe {NVME_EUR_GB:.4f} euro/GB; DRAM {DRAM_EUR_GB:.2f} euro/GB; RAM venduta {VPS_EUR_GB_MESE:.4f} euro/GB-mese")
    print(f"RDMA (Hydra) {RDMA_USD_MACCHINA_3ANNI / EUR_USD / 36:.2f} euro/mese per macchina")
    for mesi in (36, 60):
        print(f"\n== ammortamento {mesi} mesi (euro per GB-mese) ==")
        for nome, v in costi(mesi):
            print(f"{nome:<62s} {v:8.4f}")
    # pareggio: quanti GB per macchina servono perche' RDMA costi come NVMe (solo hardware)
    for mesi in (36, 60):
        b = NVME_EUR_GB * MIRROR / mesi
        gb_pari = RDMA_USD_MACCHINA_3ANNI / EUR_USD / 36 / b
        print(f"\nPareggio RDMA = NVMe con ammortamento NVMe {mesi} mesi: {gb_pari:.0f} GB prestati per macchina")
    # rapporto DRAM / NVMe
    print(f"\nDRAM costa {DRAM_EUR_GB / (NVME_EUR_GB * MIRROR):.1f} volte l'NVMe mirror per GB")

    # Rete: tempo per mettere 4 KiB sul filo e pagine/s massime (solo aritmetica, senza protocollo)
    print("\nRete (solo serializzazione, senza intestazioni ne' protocollo):")
    for gbit in (1, 10, 25, 100):
        us = 4096 * 8 / (gbit * 1e9) * 1e6
        pps = gbit * 1e9 / 8 / 4096
        print(f"{gbit:>3d} Gbit/s: {us:6.2f} us per pagina 4 KiB, max {pps/1e3:8.0f} mila pagine/s, {gbit/8:.3f} GB/s")

    # Sensibilita': di quante volte deve salire il prezzo NVMe perche' RDMA+EC (256 GB/macchina) costi come NVMe
    for mesi in (36, 60):
        b = NVME_EUR_GB * MIRROR / mesi
        r = RDMA_USD_MACCHINA_3ANNI / EUR_USD / 36 / 256
        print(f"\nAmmortamento NVMe {mesi} mesi: RDMA+EC a 256 GB = NVMe se il prezzo NVMe sale di {r / b:.1f} volte")
        print(f"  RDMA+EC a 256 GB costa {(DRAM_EUR_GB / mesi) / r:.1f} volte MENO della DRAM nuova")

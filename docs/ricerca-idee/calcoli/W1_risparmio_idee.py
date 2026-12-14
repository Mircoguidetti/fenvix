#!/usr/bin/env python3
"""W1 - Quanto vale il risparmio per UN cliente tipo, per le idee della scheda W1.
Cosa si conta: GB di DRAM non comprati (capex) o non affittati (cloud) e la nostra quota a percentuale.
Prezzi da W1_valore_gb_ram.py: capex 21.31..43.75 $/GB; affitto AWS 15.88 (riservata 3a)..34.49 (on-demand) $/GiB-anno.
Tutti i parametri del cliente tipo sono IPOTESI dichiarate (non verificate su un cliente vero).
"""
CAPEX = (21.31, 43.75)      # $/GB
RENT = (15.88, 34.49)       # $/GB-anno
QUOTA = 0.30                # percentuale del risparmio verificato che chiediamo (ipotesi)

def riga(nome, gb_bassi, gb_alti, nvme_gb=(0, 0), nvme_prezzo=(1.0, 3.2)):
    cap_b = gb_bassi * CAPEX[0] - nvme_gb[0] * nvme_prezzo[0]
    cap_a = gb_alti * CAPEX[1] - nvme_gb[1] * nvme_prezzo[1]
    aff_b = gb_bassi * RENT[0]
    aff_a = gb_alti * RENT[1]
    print(f"{nome}\n  GB DRAM non comprati: {gb_bassi:,.0f} - {gb_alti:,.0f}")
    print(f"  on-prem (una tantum, netto NVMe): {cap_b:,.0f} - {cap_a:,.0f} $  -> quota {QUOTA:.0%}: {cap_b*QUOTA:,.0f} - {cap_a*QUOTA:,.0f} $")
    print(f"  cloud (all'anno): {aff_b:,.0f} - {aff_a:,.0f} $/anno -> quota {QUOTA:.0%}: {aff_b*QUOTA:,.0f} - {aff_a*QUOTA:,.0f} $/anno")

# Idea A: JVM a due heap (heap caldo in DRAM, heap freddo su NVMe) per app Java con heap grandi.
# Cliente tipo: 20 nodi x 512 GB = 10,240 GB usati da JVM grandi (Spark/Elasticsearch/servizi Java).
# Riduzione DRAM: da 1.2x (Giraph) a 2x (Spark, il paper arriva a 8x) [W1030] -> risparmio 1-1/1.2=16.7% .. 50%.
fleet = 20 * 512
nv = (fleet * (1 - 1/1.2), fleet * 0.5)
riga("A) JVM a due heap - 20 nodi x 512 GB", fleet * (1 - 1/1.2), fleet * 0.5, nvme_gb=nv)

# Idea B: tiering memoria DRAM->NVMe per cluster KVM/Proxmox (come VMware VCF 9, rapporto 1:1) [W1039 W1042].
# Cliente tipo: 10 host x 1 TB. Con 1:1 servono 512 GB DRAM + 512 GB NVMe per host per gli stessi 1 TB logici.
# Basso: solo il 25% della RAM diventa NVMe (carichi caldi); alto: 50% (rapporto 1:1 di VMware).
host, ram = 10, 1024
riga("B) tiering KVM/Proxmox - 10 host x 1 TB", host*ram*0.25, host*ram*0.5, nvme_gb=(host*ram*0.25, host*ram*0.5))

# Idea C: cache compatibile Redis su SSD. Caso Meesho [W1036]: 300 GB di dati, 45 GB di RAM -> 255 GB non in RAM.
riga("C) cache Redis su SSD - caso 300 GB dati / 45 GB RAM", 255, 255, nvme_gb=(300, 300))

# Idea D: SAP HANA Enterprise Edition: licenza a GB di memoria, ~1,500,000 $ = 1,500..1,600 GB [T1008].
for gb in (1500, 1600):
    print(f"D) HANA EE: licenza ~{1_500_000/gb:,.0f} $/GB + supporto 22%/anno [T1006] = {1_500_000/gb*0.22:,.0f} $/GB-anno")

# NameNode HDFS: 1 GB di heap per milione di blocchi [W1044 W1045]; esempio Cloudera 4.8 PB -> 12..36 GB.
for heap in (12, 36):
    print(f"NameNode {heap} GB x 2 (attivo+standby): RAM {heap*2*CAPEX[0]:,.0f} - {heap*2*CAPEX[1]:,.0f} $ una tantum")

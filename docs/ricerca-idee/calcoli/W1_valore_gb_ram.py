#!/usr/bin/env python3
"""W1 - Valore di 1 GB di RAM server NON comprato (o non affittato) nel 2026.

Cosa si conta: dollari risparmiati se un cliente non compra / non affitta 1 GB di DRAM DDR5 server.
NON si conta: elettricità, slot DIMM, licenze per-socket, costo del server intero (prudente: il valore vero è più alto).

Metodo 1 (ACQUISTO on-prem): prezzo $/GB del modulo RDIMM DDR5 64 GB, ammortizzato su 3 o 5 anni.
Metodo 2 (AFFITTO cloud): differenza di prezzo tra istanze AWS identiche tranne la RAM (r7i vs m7i).
Controllo 3: indice OVHcloud (RAM x6 giugno 2026 vs giugno 2025) applicato all'indietro, per vedere se i numeri tornano.
Fonti: vedi commenti [fonte: ID] (file in docs/ricerca-idee/fonti/).
"""

# ---------------- Metodo 1: acquisto ----------------
prezzi_gb = {
    # nome: $/GB
    "contratto_stimato_4Q26_basso": 1240 / 64 * 1.10,   # Samsung 64GB server $1,240 metà 2026 [W1010] + 4Q26 +10% [W1001]
    "contratto_stimato_4Q26_alto": 1240 / 64 * 1.15,    # idem +15% [W1001]
    "WWT_inizio_2026": 40.0,                            # "DDR5 RDIMM ~ $40/GB" [W1043]
    "Amazon_RDIMM_4800_dic2026": 2488.00 / 64,          # NEMIX 64GB RDIMM $2,488 [W1009]
    "Amazon_RDIMM_5600_dic2026": 2799.99 / 64,          # NEMIX 64GB RDIMM $2,799.99 [W1009]
}
print("== Metodo 1: acquisto (capex) ==")
for nome, p in prezzi_gb.items():
    print(f"{nome:32s} {p:7.2f} $/GB  -> 5 anni {p/5:6.2f} $/GB-anno  | 3 anni {p/3:6.2f} $/GB-anno  | al mese (5a) {p/60:5.3f}")
basso = min(prezzi_gb.values()); alto = max(prezzi_gb.values())
print(f"Intervallo capex: {basso:.2f} - {alto:.2f} $/GB; annuo {basso/5:.2f} - {alto/3:.2f} $/GB-anno")
# 1Q27: +3-8% [W1022]
print(f"Se si compra in 1Q27 (+3..8%): {basso*1.03:.2f} - {alto*1.08:.2f} $/GB")

# ---------------- Metodo 2: affitto cloud ----------------
# AWS us-east-1 Linux, stesso processore Sapphire Rapids, 4 vCPU [W1023 W1024 W1025]
m7i = {"gib": 16, "od": 0.2016, "r3y": 0.091}
r7i = {"gib": 32, "od": 0.2646, "r3y": 0.120}
od_gib_h = (r7i["od"] - m7i["od"]) / (r7i["gib"] - m7i["gib"])
r3_gib_h = (r7i["r3y"] - m7i["r3y"]) / (r7i["gib"] - m7i["gib"])
print("\n== Metodo 2: affitto (AWS, differenza r7i - m7i) ==")
print(f"on-demand: {od_gib_h:.6f} $/GiB-ora = {od_gib_h*730:.2f} $/GiB-mese = {od_gib_h*8760:.2f} $/GiB-anno")
print(f"riservata 3 anni: {r3_gib_h:.6f} $/GiB-ora = {r3_gib_h*730:.2f} $/GiB-mese = {r3_gib_h*8760:.2f} $/GiB-anno")

# ---------------- Controllo 3: indice OVH ----------------
# OVH: RAM indice 604 a giugno 2026 (giugno 2025 = 100), SSD 323 [U1023]
ram_idx, ssd_idx = 6.04, 3.23
print("\n== Controllo 3: indice OVH ==")
for nome in ("contratto_stimato_4Q26_basso", "Amazon_RDIMM_5600_dic2026"):
    p = prezzi_gb[nome]
    print(f"se oggi {p:.2f} $/GB e indice x6.04 -> prezzo implicito giugno 2025 = {p/ram_idx:.2f} $/GB")
print("Counterpoint: server DDR5 ~1.50 $/Gbit a fine 2025 = %.2f $/GB [W1012]" % (1.50 * 8))
print(f"Rapporto RAM/SSD: cresciuto di x{ram_idx/ssd_idx:.2f} da giugno 2025 (indice OVH) [U1023]")
print("Rapporto assoluto WWT inizio 2026: DDR5 40 $/GB / NVMe 1 $/GB = %.0f : 1 [W1043]" % (40 / 1))

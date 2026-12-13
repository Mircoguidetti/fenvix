#!/usr/bin/env python3
# P1 - calcoli per la scheda temi/P1-misure-kernel-tarato.md
# Cosa si conta: (A) costo di listino per noleggiare un server bare metal per la prova 1
# (3, 5, 7 giorni); (B) memoria liberata -> densita' equivalente, VMware contro misure gratuite;
# (C) rapporto di prezzo DRAM/NVMe; (D) altri rapporti dal whitepaper VMware; (E) budget scritture.
# Ogni numero di ingresso ha la fonte accanto. Nessun prezzo comprende IVA/GST.

ORE = [72, 120, 168]

# (nome, tariffa oraria, tetto mensile o None, valuta, fonte, note)
OFFERTE = [
    ("Hetzner AX41 (orario, tetto mese)", 0.0945, 59.0, "EUR", "P1019", "RAM/NVMe esatti non verificati"),
    ("Hetzner Server Auction (solo mese)", None, 86.70, "EUR", "P1018", "prezzo 'da', mese intero"),
    ("Scaleway Elastic Metal (da)", 0.077, None, "EUR", "P1026", "modello piu' piccolo"),
    ("Vultr bare metal (da)", 0.275, 185.0, "USD", "P1026", "tetto 672 h"),
    ("Cherry Gold 5315Y 32GB", 0.298, 174.33, "USD", "P1019", "32 GB: troppo poca RAM"),
    ("phoenixNAP s1.c1.medium 128GB 2x1TB NVMe", 0.24, None, "USD", "P1025", ""),
    ("phoenixNAP s4.c3.medium EPYC 128GB 2x2TB NVMe", 0.57, None, "USD", "P1025", ""),
    ("phoenixNAP d2.m1.xlarge 2x5315Y 512GB 2x4TB NVMe", 1.10, None, "USD", "P1025", ""),
    ("phoenixNAP d3.m4.xxlarge 1TB", 2.24, None, "USD", "P1025", ""),
    ("OVH Metal Small (da)", 0.78, None, "AUD", "P1027", "listino australiano"),
    ("OVH Metal Medium (da)", 1.33, None, "AUD", "P1027", ""),
    ("OVH Metal Large (da)", 2.26, None, "AUD", "P1027", ""),
    ("AWS i4i.metal on-demand 1TB 3750GB NVMe", 10.982, None, "USD", "P1020", ""),
    ("AWS i4i.metal spot", 2.831, None, "USD", "P1020", "puo' essere interrotto"),
]

def costo(tariffa, tetto, ore):
    if tariffa is None:
        return tetto
    c = tariffa * ore
    if tetto is not None and c > tetto:
        c = tetto
    return c

print("(A) Costo di listino della prova 1 (ore * tariffa, con tetto mensile se esiste)")
print("%-50s %4s %9s %9s %9s  fonte" % ("offerta", "val", "72h", "120h", "168h"))
for nome, t, tetto, val, fonte, nota in OFFERTE:
    cs = [costo(t, tetto, h) for h in ORE]
    print("%-50s %4s %9.2f %9.2f %9.2f  %s %s" % (nome, val, cs[0], cs[1], cs[2], fonte, nota))

print()
print("(B) Memoria liberata -> densita' equivalente = 1/(1 - liberata)")
MISURE = [
    ("VMware VCF9 rapporto 1:1 (densita' dichiarata 2x)", 0.50, "M2038", "perdita <10%"),
    ("DAOS auto-tuned (VM KVM, zram nel guest) min", 0.2473, "P1014", "rallentamento 0,59-2,04%"),
    ("DAOS auto-tuned max", 0.2510, "P1014", ""),
    ("DAOS prcl (pageout >=5 s)", 0.3710, "P1014", "rallentamento medio 13,66%"),
    ("TMO flotta Meta min (container)", 0.20, "P1005", "nessuna perdita notevole"),
    ("TMO flotta Meta max (container)", 0.32, "P1005", ""),
    ("TMO solo memoria applicazione max", 0.19, "P1005", ""),
]
for nome, f, fonte, nota in MISURE:
    print("%-52s liberata %5.1f%%  densita' %.2fx  %s %s" % (nome, f * 100, 1 / (1 - f), fonte, nota))
gap = 1 / (1 - 0.50) - 1 / (1 - 0.3710)
print("Distanza VMware 2x - miglior misura gratuita pubblicata in VM (DAOS prcl): %.2fx" % gap)
gap2 = 1 / (1 - 0.50) - 1 / (1 - 0.2510)
print("Distanza VMware 2x - DAOS a perdita <=2%%: %.2fx" % gap2)

print()
print("(C) Rapporto di prezzo DRAM/NVMe")
print("ScaleSwap FAST'26: DDR4 4,22 $/GB / NVMe 0,16 $/GB = %.1fx (P1012)" % (4.22 / 0.16))
ram_gb_mese = 119.0 / 64  # DDR5 Reg ECC, step 64 GB, mensile
nvme_gb_mese = 38.0 / 1000
nvme_dc_gb_mese = 153.0 / 3840
print("Hetzner add-on: RAM %.3f EUR/GB/mese, NVMe 1TB %.4f, NVMe DC 3,84TB %.4f (P1021)" % (ram_gb_mese, nvme_gb_mese, nvme_dc_gb_mese))
print("Rapporto Hetzner RAM DDR5 RegECC/NVMe consumer = %.1fx ; /NVMe DC = %.1fx" % (ram_gb_mese / nvme_gb_mese, ram_gb_mese / nvme_dc_gb_mese))
ram4 = 64.0 / 64
print("Hetzner DDR4 Reg ECC (64 GB a 64 EUR/mese) = %.3f EUR/GB/mese; /NVMe DC = %.1fx (P1021)" % (ram4, ram4 / nvme_dc_gb_mese))

print()
print("(D) Rapporti dal whitepaper VMware (M2038)")
print("CPU VDI 63,5%% -> 74%%: +%.1f punti, +%.1f%% relativo" % (74 - 63.5, (74 - 63.5) / 63.5 * 100))
print("vMotion 23,5 s -> 82 s: %.2fx" % (82 / 23.5))

print()
print("(E) Budget scritture")
for tb in (0.96, 1.92, 3.84):
    print("NVMe %.2f TB a 3 DWPD (consiglio VMware, M2038): %.2f TB/giorno = %.0f MB/s medi" % (tb, tb * 3, tb * 3 * 1e6 / 86400))
print("TMO regola le scritture SSD a 1 MB/s (P1005) = %.1f GB/giorno" % (1 * 86400 / 1000))

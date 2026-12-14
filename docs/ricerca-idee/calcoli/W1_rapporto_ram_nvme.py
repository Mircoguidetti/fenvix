#!/usr/bin/env python3
"""W1 giro 2 - Il GB di RAM e' diventato piu' caro di quello dell'SSD/NVMe da meta' 2025? Di quanto?
Cosa si conta: rapporto (variazione prezzo RAM) / (variazione prezzo SSD/NVMe) sullo stesso periodo, fonte per fonte.
>1 = la RAM e' rincarata piu' dell'SSD. Ogni fonte ha base e prodotto diversi: NON si mescolano in un numero unico.
"""

def r(x):
    return f"{x:.2f}"

print("=== 1. OVHcloud (acquisti propri, base giugno 2025) ===")
print("  grafico indice giugno 2026: RAM 604, SSD 323, HDD 148 [U1023:211, via InfoQ]")
print(f"    RAM/SSD = {r(6.04/3.23)}   RAM/HDD = {r(6.04/1.48)}")
print("  testo di Klaba (X -> The Register -> InfoQ/Clubic): 'NVMe x7, HDD x3,5', senza data [W4011:104, U1023:216, W4010:138]")
print(f"    RAM x6,04 / NVMe x7 = {r(6.04/7)}   RAM x9 (settembre) / NVMe x7 = {r(9/7)}   RAM x12 (inizio 2027) / NVMe x7 = {r(12/7)}")
print(f"  NVMe x7 / indice SSD 3,23 = {r(7/3.23)};  HDD x3,5 / indice HDD 1,48 = {r(3.5/1.48)};  RAM x12 / indice RAM 6,04 = {r(12/6.04)}")
print("  OVH di prima mano (blog 17/8/2026, Klaba): 'DDR5 costa sei volte un anno fa' [W4008:1355] -> conferma solo x6 RAM")

print("\n=== 2. VDURA Flash Volatility Index (SSD enterprise 30 TB TLC, base 3Q25) [W4020:59-85] ===")
v = {"3Q25": 3460, "4Q25": 7765, "1Q26": 17500, "2Q26": 18900, "3Q26": 22600}
for q, p in v.items():
    print(f"  {q}: {p:6d} $ -> x{p/v['3Q25']:.2f} su 3Q25; {p/30000:.3f} $/GB")
print(f"  RAM OVH x6,04 (giu 25 -> giu 26) / SSD VDURA x{v['2Q26']/v['3Q25']:.2f} (3Q25 -> 2Q26) = {r(6.04/(v['2Q26']/v['3Q25']))}"
      "  (basi diverse di un trimestre: indicativo)")

print("\n=== 3. TrendForce, prezzi a contratto, catena trimestrale ===")
# DRAM: 2Q26 convenzionale +58..63 [U1002:126]; 3Q26 server +13..18 [U1001:127]; 4Q26 conv. +10..15 [W1001:126]
# NAND: 2Q26 +70..75 [U1002:126]; 3Q26 +10..15 e 4Q26 rivisto +8..13 (19/11/2026) [W4021:95, Capital&Compute che cita TrendForce];
#       4Q26 originale +15..20 [W1001:126]
dram = (1.58 * 1.13 * 1.10, 1.63 * 1.18 * 1.15)
nand_riv = (1.70 * 1.10 * 1.08, 1.75 * 1.15 * 1.13)
nand_orig = (1.70 * 1.10 * 1.15, 1.75 * 1.15 * 1.20)
print(f"  DRAM 2Q..4Q26: x{dram[0]:.2f}..x{dram[1]:.2f}")
print(f"  NAND 2Q..4Q26 (4Q rivisto): x{nand_riv[0]:.2f}..x{nand_riv[1]:.2f} -> DRAM/NAND {r(dram[0]/nand_riv[1])}..{r(dram[1]/nand_riv[0])}")
print(f"  NAND 2Q..4Q26 (4Q originale): x{nand_orig[0]:.2f}..x{nand_orig[1]:.2f} -> DRAM/NAND {r(dram[0]/nand_orig[1])}..{r(dram[1]/nand_orig[0])}")

print("\n=== 4. Controllo della catena TrendForce contro Klaba (rilievo C7 del revisore) ===")
sett = (6.04 * 1.13, 6.04 * 1.18)
ini27 = (6.04 * 1.13 * 1.10 * 1.03, 6.04 * 1.18 * 1.15 * 1.08)
print(f"  da OVH x6,04 a giugno: settembre x{sett[0]:.1f}..x{sett[1]:.1f} (Klaba x9); inizio 2027 x{ini27[0]:.1f}..x{ini27[1]:.1f} (Klaba x12)")
print(f"  scarto: settembre {9/sett[1]-1:.0%}..{9/sett[0]-1:.0%}; inizio 2027 {12/ini27[1]-1:.0%}..{12/ini27[0]-1:.0%} sopra la catena")

print("\n=== 5. Rapporto assoluto oggi (stesso canale, da W1_valore_gb_v2.out) ===")
print("  dettaglio Amazon 79:1; contratto/VDURA 28..35:1; listino Hetzner 30..91:1; AWS NVMe locale 18..25:1; WWT (marzo 2026) 40:1 [W1043:205]")

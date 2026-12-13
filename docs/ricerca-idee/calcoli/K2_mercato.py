#!/usr/bin/env python3
"""K2 - Seconda passata su J1 (memoria a livelli DRAM+NVMe per host KVM): numeri di mercato.

Cosa vendiamo e a chi: software di memoria a livelli per host KVM (Proxmox/OpenStack/KVM dei
provider) a hosting provider e MSP; il valore e' la DRAM che non comprano (o le VM in piu' che
vendono sulla stessa DRAM). Ogni numero fuori da questa riga e' buttato.

Cosa si conta (metodo 1, "dall'alto", per azienda):
 A. Prezzo implicito di MEXT nel caso AMD IT [K2028]: costo MEXT per GB aggiunto e confronto
    con il listino pre-AMD 3,99 $/GB/anno [K2035].
 B. Quanto vale per OVHcloud (unico provider europeo con conti pubblici letti) tagliare una
    quota della DRAM negli acquisti di crescita, rispetto al suo utile netto [K2039][K2043].
    IPOTESI dichiarate (non verificate): quota server nel capex di crescita, quota DRAM nel
    costo del server, quota di DRAM tagliata dal tiering.
 C. Hostinger: valore per GB a prezzo di oggi (64 GB DDR5 > 3.000 EUR) [K2062].
 D. Crescita Proxmox 2025 -> 2026 [K2024][K2025].
Il secondo metodo indipendente e' in K2_mercato.awk (conto "dal basso", per server).
"""

# --- A. AMD IT [K2028] ---
gb_added = 58 * 1024          # "approximately 58TB of additional capacity" (TB -> GB, base 1024)
dram_equiv_usd = 3.3e6        # "equivalent capacity as DRAM would have cost approximately $3.3 million"
mext_cost_usd = 601_000       # "the MEXT software deployment cost approximately $601,000"
print("A. AMD IT (86 host, dati AMD non verificati) [K2028]")
print(f"   DRAM equivalente: {dram_equiv_usd/gb_added:6.2f} $/GB")
print(f"   costo MEXT (software+flash, non separato): {mext_cost_usd/gb_added:6.2f} $/GB "
      f"= {mext_cost_usd/dram_equiv_usd:.1%} della DRAM")
print(f"   listino pre-AMD 3,99 $/GB/anno x 3 anni = {3.99*3:.2f} $/GB "
      f"({3.99*3/(dram_equiv_usd/gb_added):.1%} della DRAM equivalente)")

# --- B. OVHcloud FY2026 [K2039][K2043] ---
rev = 1145.1e6                # ricavi FY2026 [K2039]
net_income = 9.4e6            # utile netto FY2026 [K2039]
growth_capex_share = 0.299    # capex di crescita / ricavi, H1 FY26 [K2043] (uso H1 come stima annua)
growth_capex = rev * growth_capex_share
print("\nB. OVHcloud FY2026: capex di crescita stimato "
      f"{growth_capex/1e6:.0f} M EUR (29,9% dei ricavi H1 applicato all'anno) [K2043]")
print("   ipotesi (NON verificate): server_share = quota server nel capex di crescita;")
print("   dram_share = quota DRAM nel costo server (Next Platform: 60-90%, media ~75% [J1024]);")
print("   cut = quota di DRAM tolta dal tiering (37,5% = 1:1 su host da 1 TB logico, scheda J1)")
for server_share in (0.5, 0.7):
    for dram_share in (0.6, 0.75):
        for cut in (0.2, 0.375):
            saved = growth_capex * server_share * dram_share * cut
            print(f"   server {server_share:.0%} dram {dram_share:.0%} taglio {cut:.1%}: "
                  f"{saved/1e6:6.1f} M EUR/anno = {saved/net_income:4.1f}x utile netto")

# --- C. Hostinger [K2062] ---
eur_per_gb = 3000 / 64
print(f"\nC. Hostinger: 64 GB DDR5 > 3.000 EUR -> > {eur_per_gb:.1f} EUR/GB (prima {300/64:.1f}-{400/64:.1f}) [K2062]")

# --- D. Proxmox [K2024][K2025] ---
h25, h26 = 1.5e6, 2.3e6
print(f"\nD. Proxmox: {h25/1e6:.1f} M host (2025) -> {h26/1e6:.1f} M server attivi (9/2026): "
      f"+{h26/h25-1:.0%} [K2024][K2025] (definizioni 'host' e 'active servers' forse diverse)")

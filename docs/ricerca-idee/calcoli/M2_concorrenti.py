#!/usr/bin/env python3
"""M2 - numeri nuovi della scheda temi/M2-concorrenti-memoria.md (13/12/2026).

Cosa si conta: solo controlli aritmetici sui numeri letti nelle fonti M2xxx (perdite di prestazioni
dichiarate da VMware/Lenovo/AMD, dimensionamento MEXT per un host di hosting, somme di raccolte).
Tutti i dati in ingresso sono dei venditori o dei giornali citati; qui si rifanno solo i conti.
Secondo modo indipendente: M2_concorrenti.awk (stessi ingressi, formule scritte di nuovo).
"""

def pct_loss(base, new):
    return (base - new) / base * 100.0

print("A. VMware VCF 9.0, studio di prestazioni (M2038), EUX Login Enterprise")
for name, base, new in [
    ("singolo nodo ModeB, 2TB DRAM -> 1TB+1TB tier", 8.6, 8.3),
    ("vSAN ModeB, 1TB DRAM -> 512GB+512GB tier", 7.5, 6.9),
]:
    print(f"  {name}: perdita {pct_loss(base, new):.1f}%")

print("B. Lenovo/Intel VCF 9.1 (J1008 = M2032), VDI EUX steady, stesso numero di desktop")
for name, base, new in [("8 GB, 120 desktop", 8.9, 8.7), ("6 GB, 160 desktop", 8.8, 7.9)]:
    print(f"  {name}: perdita {pct_loss(base, new):.1f}%")

print("C. AMD MEXT white paper agentic (M2011): prestazione / quota di DRAM tenuta")
casi = [
    ("mixed 50% DRAM", 3.921, 3.910, 0.50, 1.99),
    ("mixed 25% DRAM", 3.337, 3.910, 0.25, 3.41),
    ("mtpillow 50% DRAM", 15.94, 17.78, 0.50, 1.79),
    ("mtpillow 25% DRAM", 15.72, 17.78, 0.25, 3.54),
]
for name, new, base, frac, dichiarato in casi:
    rel = new / base
    print(f"  {name}: prestazione {rel*100:.1f}% -> {rel/frac:.2f}x (AMD dichiara {dichiarato}x)")
print("  nota: AMD scrive 'Performance was 99.7%' per 3.921 contro 3.910, ma 3.921/3.910 = "
      f"{3.921/3.910*100:.2f}% (sopra il 100%)")
print(f"  brief EDA (M2007): 87% / 50% = {0.87/0.50:.2f}x (AMD dichiara 1.74x)")

print("D. MEXT su un host di hosting (requisiti della guida v1.2, M2006)")
dram_host = 512  # GB, host tipo della scheda R1 del memo
default_pct = 0.20
mext_gb = dram_host * default_pct
print(f"  default +20% su {dram_host} GB = {mext_gb:.1f} GB di memoria MEXT")
print(f"  NVMe minimo 1,75x = {mext_gb*1.75:.1f} GB; consigliato 2x = {mext_gb*2:.1f} GB")
print("  ma in VM MEXT va nell'ospite: ogni ospite deve avere >= 8 vCPU e >= 64 GB di DRAM")
for vps_gb in (4, 8, 16, 32, 64):
    print(f"    VPS da {vps_gb} GB: {'ammessa' if vps_gb >= 64 else 'NON ammessa (sotto 64 GB)'}")
host_cores = 128
vm64 = dram_host // 64
print(f"  host {dram_host} GB tutto in VM da 64 GB: {vm64} ospiti -> {vm64} core al motore AI "
      f"(1 core per ospite, K2030) = {vm64/host_cores*100:.1f}% di un host a {host_cores} core")

print("E. WWT (M2031): host 2 TB, DRAM 40 $/GB, NVMe 1 $/GB")
tutto_dram = 2048 * 40
misto = 1024 * 40 + 1024 * 1
print(f"  tutto DRAM {tutto_dram} $; 1 TB DRAM + 1 TB NVMe {misto} $; differenza {tutto_dram-misto} $")

print("F. Soldi raccolti (somme)")
print(f"  Enfabrica (M2052): 50 + 125 + 115 = {50+125+115} M$")
print(f"  XCENA (M2054): 185 totale - 135 serie B = {185-135} M$ prima della serie B")
print(f"  Majestic Labs (M2098): ordini 600 / raccolti 100 = {600/100:.1f} volte")

print("G. Altri rapporti")
print(f"  Red Hat RFE-8136 (M2072): freddo:caldo 4:1 -> freddo {4/5*100:.0f}%; "
      f"esempio Optane 512 GB DRAM su 2 TB = {512/2048*100:.0f}% DRAM")
print(f"  Return Infinity (M2097): RAM 10.000 $ su server 20.000 $ = {10000/20000*100:.0f}%")

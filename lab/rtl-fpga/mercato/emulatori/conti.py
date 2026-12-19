#!/usr/bin/env python3
"""Conti del file docs/rtl-fpga/mercato/emulatori/EMULATORI.md (19/12/2026).
Ogni numero d'ingresso ha la fonte accanto. Secondo modo: conti.awk (stesse uscite)."""

print("# 1. Costo della sola capacita' di un emulatore da 1 miliardo di porte (STIMATO)")
# ACL Digital 2025, $/porta (RIPORTATO, fonte debole, gia' in studi/prezzi/PREZZI.md 2.3)
# Hogan 2013, 1-5 cent/porta (RIPORTATO, deepchip ESNUG 522-03)
porte = 1_000_000_000
for nome, lo, hi in [("ZeBu (ACL)", 0.0025, 0.01), ("Veloce (ACL)", 0.005, 0.02),
                     ("Palladium (ACL)", 0.02, 0.05), ("emulatore (Hogan 2013)", 0.01, 0.05)]:
    print(f"{nome}: {porte*lo/1e6:.1f}-{porte*hi/1e6:.1f} M$")
# Rizzatti, GSA, pubblicato il 24/02/2023: "below one penny per gate" (RIPORTATO)
print(f"emulatore (Rizzatti, GSA 2023): sotto {porte*0.01/1e6:.1f} M$")

print("# 2. Costo per ora del solo software/manutenzione (SemiAnalysis: 2-5 M$/anno per sistema, RIPORTATO)")
ore_anno = 365 * 24
for m in (2e6, 3e6, 5e6):
    print(f"{m/1e6:.0f} M$/anno / {ore_anno} h = {m/ore_anno:.0f} $/h (acceso 24 h su 24)")
f2 = 15.84  # f2.48xlarge $/h, PREZZI.md
print(f"rapporto con f2.48xlarge {f2} $/h: {2e6/ore_anno/f2:.1f}-{5e6/ore_anno/f2:.1f} volte")

print("# 3. Accelerazione UVM misurata da Mentor (DVCon, tab. I, DICHIARATO): ricalcolo ore*3600/secondi")
tab = [("Application Processor", 151, 3060, 177), ("Network Switch", 16.5, 240, 245),
       ("Graphics Sub-System", 86.5, 635, 491), ("Mobile Display Processor", 5, 46, 399),
       ("Memory Controller", 5, 308, 60), ("Face Recognition Engine", 0.5, 6.58, 128),
       ("Wireless Multi-Media Sub-System", 53, 658, 288), ("Raid Engine Controller I", 13, 174, 268),
       ("Raid Engine Controller II", 15.5, 327, 171)]
ric = []
for nome, h, s, dich in tab:
    r = h * 3600 / s
    ric.append(r)
    print(f"{nome}: {r:.1f}x (dichiarato {dich}x)")
ric.sort()
print(f"minimo {ric[0]:.1f}x, mediana {ric[len(ric)//2]:.1f}x, massimo {ric[-1]:.1f}x")

print("# 4. Amdahl: banco sulla CPU = frazione f del tempo di simulazione, chip infinitamente veloce")
for f in (0.2, 0.1):
    print(f"f = {f:.2f}: accelerazione massima {1/f:.0f}x")
for a in (60, 177, 491):
    print(f"per {a}x serve f <= {100/a:.2f}% del tempo di simulazione originale")

print("# 5. Etched (DICHIARATO da Synopsys): 16 ZeBu, 40 sviluppatori, 48 server (16 esecuzione, 32 costruzione)")
print(f"sviluppatori per emulatore: {40/16:.1f}; server di costruzione per emulatore: {32/16:.0f}")

print("# 6. Metrics 2018: 0,04 $/min per lavoro (RIPORTATO da un utente anonimo che lo valutava, deepchip ESNUG 580)")
print(f"{0.04*60:.2f} $/h per lavoro")

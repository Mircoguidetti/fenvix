#!/usr/bin/env python3
"""V2 idea 1 - correzioni dopo la revisione esterna giro 2 (14/12/2026). Uso: python3 -I V2_giro2.py
COSA VENDIAMO E A CHI: software che prepara scan (profilo collettivo + pacchetti di misure) e la parte tecnica degli
studi per energy hub / GTO, venduto a collettivi di aziende, hub-regisseur e consulenti nei Paesi Bassi.
COSA SI CONTA (metodo 1: dal FONDO del giro di sussidio EHUB, 9,6 M EUR, RE001 r.306):
 0) massimo per domanda "scan + studio" (art. 4.16.3, RE001 r.99-112, r.1366-1372: la somma vale solo per il minimo) -> 50.500
 1) mercato delle SCAN: i costi di una scan sono "hoofdzakelijk" strumenti di calcolo, "doorgaans" di fornitori
    esterni (RE001 r.746-751); importi fissi 5.000/8.500 pari a "typische verkenningsactiviteiten" (RE001 r.780-783)
 2) parte tecnica degli STUDI: quota Brabant 16,7% come MINIMO (il budget Brabant e' per 5/6 "proceskosten",
    voce esclusa dall'EHUB: RE001 r.122-124, r.761-766, r.791-795); scenario 25% = 1 aspetto su 4 (RE001 r.615-616)
 3) totale "software" per giro = scan + parte tecnica degli studi
 4) valore del coordinamento sul kWmax (ACM: R5001 r.2052-2055), tariffa Liander (V2028 r.125)
IPOTESI marcate IPOTESI. Secondo modo indipendente (dal NUMERO di hub, non dal fondo): V2_giro2.awk
"""
fondo = 9.6e6
# ---------- 0) tetto per domanda ----------
for nome, tetto in (("solo studio (tetto 42.000)", 42000), ("scan 8.500 + studio 42.000 (art. 4.16.3)", 50500),
                    ("minimo per domanda (25.000)", 25000)):
    print(f"0) {nome}: domande per hub nuovo finanziabili col fondo = {fondo/tetto:.0f}")

# ---------- 1) scan ----------
for quota_scan in (0.10, 0.15):           # IPOTESI (del revisore): quota del fondo che va in scan
    for contributo in (5000, 8500):       # RE001 r.99-102
        n = fondo * quota_scan / contributo
        print(f"1) {quota_scan:.0%} del fondo in scan da {contributo}: {n:.0f} scan; spesa in scan {fondo*quota_scan/1e6:.2f} M EUR")

# ---------- 2) parte tecnica degli studi con il resto del fondo ----------
MIN_Q, SCEN_Q = 10000 / 60000, 0.25       # V4004 r.346-347 (minimo); IPOTESI 1 aspetto su 4
for quota_scan in (0.10, 0.15):
    resto = fondo * (1 - quota_scan)
    for nome, perc in (("tutti hub nuovi (70%)", 0.7), ("tutti ampliamenti (40%)", 0.4)):
        spesa = resto / perc
        print(f"2) scan {quota_scan:.0%}, {nome}: spesa studi {spesa/1e6:.1f} M EUR; parte tecnica"
              f" minimo {spesa*MIN_Q/1e6:.2f} M (16,7%), scenario {spesa*SCEN_Q/1e6:.2f} M (25%, IPOTESI)")

# ---------- 3) totale per giro ----------
tot = []
for quota_scan in (0.10, 0.15):
    for perc in (0.7, 0.4):
        scan = fondo * quota_scan
        tec_min = fondo * (1 - quota_scan) / perc * MIN_Q
        tec_sc = fondo * (1 - quota_scan) / perc * SCEN_Q
        tot.append((scan + tec_min, scan + tec_sc))
lo = min(t[0] for t in tot); hi = max(t[0] for t in tot)
lo2 = min(t[1] for t in tot); hi2 = max(t[1] for t in tot)
print(f"3) software per giro (fondo usato tutto): minimo {lo/1e6:.1f}-{hi/1e6:.1f} M EUR; scenario 25% {lo2/1e6:.1f}-{hi2/1e6:.1f} M EUR")
print("3) attenzione: RE001 r.1241-1243 prevede che il fondo 'niet volledig zal worden benut': sono tetti per giro")

# ---------- 4) coordinamento sul kWmax ----------
p_kwmax = 3.57 * 12                       # V2028 r.125 (Liander; tariffa Enexis non verificata)
hub_kw = 3800 / 480 * 2800 / 14           # hub medio della scheda (V2042 r.76-77; R5011 r.300, r.311)
print(f"4) 1 kW di picco di gruppo in meno vale {p_kwmax:.2f} EUR/anno (kWmax, solo con coordinamento)")
for rid in (0.05, 0.10):                  # IPOTESI: riduzione del picco di gruppo oltre la base storica
    print(f"4) hub medio {hub_kw:,.0f} kW, picco -{rid:.0%} col coordinamento: {hub_kw*rid:,.0f} kW -> {hub_kw*rid*p_kwmax:,.0f} EUR/anno")

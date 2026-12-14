#!/usr/bin/env python3
"""Calcoli del tema Q1 (software di sistema). Ogni numero letto ha la fonte accanto.
Le IPOTESI sono dichiarate come tali. Secondo modo indipendente: Q1_calcoli.awk.
"""

# --- A. Spark accelerato (Gluten/Comet) -------------------------------------------
# Cosa si conta: quota della spesa di calcolo Spark che sparisce se i job girano piu' veloci.
# Accelerazione misurata da AWS Labs su TPC-DS 3TB [Q1038]: Comet 1.57x, Gluten 1.63x.
speedups = {"Comet 1.0 (Q1038)": 1.57, "Gluten 1.6 (Q1038)": 1.63}
print("A1. Risparmio di calcolo se TUTTO il job e' accelerato: 1 - 1/speedup")
for k, s in speedups.items():
    print(f"   {k}: speedup {s} -> risparmio {100*(1-1/s):.1f}%")

# Prezzo del motore accelerato di Google [Q1025]: DCU premium 0.089 $/h contro standard 0.06 $/h.
prem, std = 0.089, 0.06
print(f"A2. Dataproc serverless: premium/standard = {prem/std:.3f} -> serve speedup >= {prem/std:.3f}x per risparmiare")
# Add-on Lightning Engine sui cluster dal 1/6/2026: 0.0025 $/vCPU/h [Q1025]; gestione 0.010 $/vCPU/h [Q1025].
print(f"A3. Add-on Lightning sui cluster: 0.0025 $/vCPU/h = {0.0025/0.010:.0%} della tariffa di gestione (0.010)")

# Esempio cliente (IPOTESI): spesa Spark 1 M$/anno; quota accelerata senza fallback 50%-90% (IPOTESI);
# nostra quota 25% del risparmio verificato (stesso valore usato negli altri temi, IPOTESI).
spesa = 1_000_000
for cov in (0.5, 0.9):
    for k, s in speedups.items():
        ris = spesa * cov * (1 - 1 / s)
        print(f"A4. spesa {spesa:,} $, copertura {cov:.0%}, {k}: risparmio {ris:,.0f} $/anno, a noi 25% = {0.25*ris:,.0f} $")

# --- B. SAS -> Python con prova di equivalenza ------------------------------------
# Prezzi Corios su AWS Marketplace [Q1007]: Enterprise 750.000 $/anno illimitato; 300 $/carico convertito/anno.
ent, per_w = 750_000, 300
print(f"B1. Corios: l'Enterprise conviene sopra {ent/per_w:,.0f} carichi convertiti l'anno")
# T1A/Alchemist, 30 flussi SAS EG [Q1027]: 10 perfetti, 9 con differenze nei dati, 5 parziali, 6 con problemi.
flussi = {"perfetti": 10, "differenze dati": 9, "parziali": 5, "problemi": 6}
tot = sum(flussi.values())
print(f"B2. Alchemist: totale flussi {tot}")
for k, v in flussi.items():
    print(f"   {k}: {v}/{tot} = {100*v/tot:.0f}%")
print(f"B3. Flussi NON perfetti al primo colpo: {100*(tot-flussi['perfetti'])/tot:.0f}%")

# --- C. Mainframe: costo software per MIPS (dati IBM 2013, venditore di parte) ---------
# [Q1031] cliente finanziario europeo: prima 2.540 $/MIPS/anno su 8.800 MIPS; dopo 1.535,95 $/MIPS/anno su 8.900 MIPS;
# di cui IBM MLC 1.023,77 $/MIPS/anno.
prima = 2540 * 8800
dopo = 1535.95 * 8900
mlc = 1023.77 * 8900
print(f"C1. Software prima: {prima:,.0f} $/anno; dopo: {dopo:,.0f} $/anno; risparmio {prima-dopo:,.0f} $/anno")
print(f"C2. Sola MLC IBM dopo: {mlc:,.0f} $/anno ({100*mlc/dopo:.1f}% del software)")
# Ogni 1% di MIPS al picco tolto (IPOTESI: MLC proporzionale al picco R4HA, BMC [Q1010]; in realta' la curva e' a scaglioni)
print(f"C3. 1% di MLC su questo cliente = {0.01*mlc:,.0f} $/anno (IPOTESI di proporzionalita')")

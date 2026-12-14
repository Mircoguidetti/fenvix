#!/usr/bin/env python3
"""V1 - soglie che crollano. Calcoli con dati letti nelle fonti (ID tra parentesi).

COSA SI CONTA
A) IVA estera UE (rimborso diretta 2008/9/CE): valore annuo delle domande presentate,
   e la soglia sotto cui un'agenzia a commissione + minimo fisso non conviene al cliente,
   confrontata con un agente software.
B) Compensazioni EU261: soldi dovuti ma non pagati ogni anno (stima Commissione, 2025).
C) Conciliazioni utenze in Italia (ARERA, AGCOM/Co.re.com): soldi recuperati in un anno.
Niente numeri inventati: ogni ingresso ha la fonte. Le ipotesi sono segnate IPOTESI.
"""

# ---------- A) IVA estera ----------
domande_2016 = 670_157          # domande ricevute EU-26 (senza DE, UK) 2016 [V1006]
valore_medio = 4_900            # euro per domanda, media EU-20 2016 [V1006]
valore_annuo = domande_2016 * valore_medio
print(f"A1 valore domande IVA estera presentate (EU-26, 2016): {valore_annuo/1e9:.2f} mld euro/anno")

agenti_n, agenti_valore = 30_000, 71.7e6   # 3 agenti, 2016 [V1006]
print(f"A2 valore medio domanda via agente: {agenti_valore/agenti_n:,.0f} euro (fonte dice ~2.400)")

# Soglia di convenienza con agenzia tipo VAT IT: 50% standard, minimo 200 GBP a invio [V1014, V1022]
GBP_EUR = 1.15                  # IPOTESI cambio, non verificato
fee_pct, fee_min = 0.50, 200 * GBP_EUR
soglia_min = fee_min / fee_pct  # sotto questo importo scatta il minimo fisso
print(f"A3 agenzia 50% + minimo {fee_min:.0f} euro: il minimo scatta sotto {soglia_min:.0f} euro di IVA;"
      f" sotto {fee_min:.0f} euro il cliente non incassa nulla")

# Costo interno: 2-5 ore per domanda [V1006]; costo orario IPOTESI 40 euro/ora (non verificato)
for ore in (2, 5):
    print(f"A4 fatto in casa: {ore} ore x 40 euro = {ore*40} euro per domanda")

# Agente software: IPOTESI costo per domanda 10 euro (modello + calcolo), commissione 20%
costo_agente, fee_noi = 10, 0.20
soglia_noi = costo_agente / fee_noi
print(f"A5 agente software 20%, costo {costo_agente} euro: in pareggio da {soglia_noi:.0f} euro di IVA"
      f" (minimo di legge: 50 euro annuale, 400 trimestrale [V1002])")

for iva in (50, 100, 250, 460, 1000):
    netto_agenzia = max(iva - max(fee_pct * iva, fee_min), 0)
    netto_noi = iva * (1 - fee_noi)
    print(f"A6 domanda {iva:>5} euro: al cliente con agenzia {netto_agenzia:7.0f} | con agente 20% {netto_noi:7.0f}")

# ---------- B) EU261 ----------
dovuto_100 = 4_362e6    # compensazioni 2025 con 100% domande e 100% rispetto [V1005]
pagato_38 = 2_410e6     # compensazioni 2025 con 38% domande e 85% rispetto [V1005]
print(f"B1 compensazioni EU261 non pagate (stima 2025): {(dovuto_100-pagato_38)/1e9:.2f} mld euro/anno")
print(f"B2 quota pagata sul dovuto: {pagato_38/dovuto_100:.0%}")

# ---------- C) conciliazioni utenze Italia ----------
arera_comp, arera_dom, arera_pos = 25_421_623, 30_235, 15_506   # 2025 [V1016]
print(f"C1 ARERA: {arera_comp/1e6:.1f} mln euro; {arera_comp/arera_pos:,.0f} euro per procedura positiva")
corecom_2025 = 4_850_000     # Co.re.com 2025 [V1017]
agcom_2025 = 361_075         # AGCOM 2025 [V1017]
print(f"C2 telefonia (Co.re.com + AGCOM) 2025: {(corecom_2025+agcom_2025)/1e6:.2f} mln euro")
print(f"C3 pool commissioni al 20% su ARERA+telefonia: {0.2*(arera_comp+corecom_2025+agcom_2025)/1e6:.1f} mln euro/anno")

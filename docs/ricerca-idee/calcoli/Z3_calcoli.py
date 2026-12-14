"""Z3 - calcoli del tema sicurezza e regole per agenti (14/12/2026).

Cosa si conta (una riga): soldi pagati per i prodotti di sicurezza AI (prezzi di acquisto da documenti SEC o
comunicati), tempi e costi delle qualifiche che un copiatore deve ottenere per vendere in un angolo regolato,
quanti contratti al prezzo mediano servono a ripagare la qualifica. Nessun numero fuori da questa riga.
Ogni numero ha la fonte accanto (ID in docs/ricerca-idee/fonti/).
"""

# 1. Prezzi di acquisto (milioni di dollari)
acq = {
    "Prompt Security (SentinelOne, 5/9/2025)": 159.304,   # Z3004 r.676-701, 10-Q: fair value totale
    "Protect AI (Palo Alto, 22/7/2025)": 634.5,            # Z3011 r.3939-3947, 10-K
    "Lakera (Check Point, Q4 2025, cassa netta)": 190.0,  # Z3010, "approximately $190 million net cash"
}
# Intangibili "relazioni con i clienti" (indizio di quanti ricavi c'erano)
cust_rel = {"Prompt Security": 1.6}  # Z3004: Customer relationships 1,600 migliaia $, vita 2 anni
dev_tech = {"Prompt Security": 20.0, "Protect AI": 70.0}  # Z3004, Z3011

print("== 1. Prezzi pagati per prodotti di sicurezza AI (M$) ==")
tot = 0.0
for k, v in acq.items():
    print(f"  {k}: {v:.1f}")
    tot += v
print(f"  Totale tre acquisizioni: {tot:.1f} M$")
print(f"  Prompt: relazioni clienti {cust_rel['Prompt Security']:.1f} M$ = "
      f"{100*cust_rel['Prompt Security']/acq['Prompt Security (SentinelOne, 5/9/2025)']:.1f}% del prezzo")
print(f"  Prompt: tecnologia {dev_tech['Prompt Security']:.1f} M$ = "
      f"{100*dev_tech['Prompt Security']/acq['Prompt Security (SentinelOne, 5/9/2025)']:.1f}% del prezzo, vita utile 2 anni")
print(f"  Protect AI: tecnologia {dev_tech['Protect AI']:.1f} M$ = "
      f"{100*dev_tech['Protect AI']/acq['Protect AI (Palo Alto, 22/7/2025)']:.1f}% del prezzo, vita utile 5 anni")

# 2. Ricavi provati dei prodotti 'da copiare' nell'area (M$ di ARR)
print("\n== 2. Ricavi ricorrenti dichiarati o stimati ==")
vanta_arr_dic26, vanta_cust_dic26 = 400.0, 20000   # Z3009 (CEO su X, 8/12/2026), ">20.000 clienti"
vanta_arr_apr26, vanta_cust_apr26 = 300.0, 16000   # Z3008 (blog CEO, 29/4/2026), 16.000 clienti
snyk_arr = 326.0                                    # Z3037 (stima Sacra, feb 2026)
print(f"  Vanta dic 2026: {vanta_arr_dic26:.0f} M$ / {vanta_cust_dic26} clienti = "
      f"{1e6*vanta_arr_dic26/vanta_cust_dic26:,.0f} $ per cliente l'anno (tetto: i clienti sono 'piu di')")
print(f"  Vanta apr 2026: {vanta_arr_apr26:.0f} M$ / {vanta_cust_apr26} clienti = "
      f"{1e6*vanta_arr_apr26/vanta_cust_apr26:,.0f} $ per cliente l'anno")
print(f"  Snyk feb 2026 (stima Sacra): {snyk_arr:.0f} M$")

# 3. Tempi delle qualifiche (mesi) per un copiatore che parte da zero
print("\n== 3. Tempi per vendere nell'angolo regolato (mesi) ==")
# ACN (Italia): esame ACN 60 giorni, +30, +30 in casi complessi (Z3006 art.19 c.1 e c.3);
# le richieste di integrazione interrompono i termini (fino a 15 giorni ciascuna per rispondere).
acn_min_gg, acn_max_gg = 60, 60 + 30 + 30
print(f"  ACN, solo esame dell'Agenzia: {acn_min_gg}-{acn_max_gg} giorni = "
      f"{acn_min_gg/30:.0f}-{acn_max_gg/30:.0f} mesi (piu le pause per integrazioni)")
print("  ACN, caso reale Salesforce QC2: domanda gennaio 2024, qualifica marzo 2024 = circa 2 mesi (Z3016)")
print("  ACN, prima serve ISO 27001+27017+27018 (o CSA STAR 2) per QC1: mesi non trovati nelle fonti lette (Z3053)")
print("  ACN, durata qualifica: al massimo 24 mesi (Z3006 art.19 c.5)")
# C5 (Germania, sanita): Typ1 basta per i primi 18 mesi dopo l'immissione in commercio, poi Typ2 (Z3022 c.4)
# Typ2: osservazione di almeno 6 mesi (Z3031), 'spesso 12' (Z3015)
print("  C5 sanita: per un sistema nuovo basta il Typ1 per 18 mesi, dal 19esimo serve il Typ2 (Z3022)")
print("  C5 Typ2: periodo osservato minimo 6 mesi, spesso 12 (Z3031, Z3015)")
# SecNumCloud (Francia): 18-30 mesi (Z3026), 'una ventina' di solito, Free Pro oltre 30 (Z3028)
print("  SecNumCloud: 18-30 mesi (Z3026); Free Pro piu di 30 mesi (Z3028)")
print("  SecNumCloud: soci fuori UE al massimo 24% da soli, 39% insieme (Z3027)")

# 4. Costi della qualifica e quanti contratti servono a ripagarla
print("\n== 4. Costo della qualifica contro il prezzo di un contratto ==")
c5_testat = (40000, 120000)       # euro, Z3015
c5_gap = (5000, 25000)            # euro, Z3015
c5_beratung = (20000, 60000)      # euro, Z3015
iso_cert = (10000, 18000)         # euro, Z3015
iso_annual = (4000, 7000)         # euro/anno, Z3015
c5_tot = (c5_testat[0] + c5_gap[0] + c5_beratung[0], c5_testat[1] + c5_gap[1] + c5_beratung[1])
print(f"  C5: analisi {c5_gap} + consulenza {c5_beratung} + attestato {c5_testat} = {c5_tot[0]:,}-{c5_tot[1]:,} EUR")
print(f"  C5 senza consulenza (la fa Claude): {c5_gap[0]+c5_testat[0]:,}-{c5_gap[1]+c5_testat[1]:,} EUR")
print(f"  ISO 27001 (base per ACN QC1): {iso_cert[0]:,}-{iso_cert[1]:,} EUR + {iso_annual[0]:,}-{iso_annual[1]:,} EUR/anno")
lakera_median_usd = 175000        # Z3036, mediana di 5 contratti riportati da terzi (Vendr), non verificabile
prompt_top_usd = 80000            # Z3036, fascia alta Prompt Security
for nome, prezzo in [("mediana Lakera 175k$", lakera_median_usd), ("tetto Prompt 80k$", prompt_top_usd)]:
    lo = (c5_gap[0] + c5_testat[0]) / prezzo
    hi = c5_tot[1] / prezzo
    print(f"  Contratti annui al prezzo '{nome}' per ripagare il C5: {lo:.2f}-{hi:.2f} "
          "(EUR e $ messi alla pari: cambio non applicato)")

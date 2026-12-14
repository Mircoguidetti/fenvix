#!/usr/bin/env python3
"""Y3 - calcoli per l'angolo "Blacksmith dentro GitHub".
Cosa si conta (una riga): runner CI per team su GitHub (anche GHES/GHE.com) che non possono
o non vogliono far girare i job sulle macchine del venditore. Ogni numero fuori da questo non conta.
Fonti tra parentesi quadre (ID file in docs/ricerca-idee/fonti/).
"""

# 1. Ricavo annuo stimato di RunsOn (BYOC su AWS, fondatore solo)
#    quote per livello [Y3013 r.55-78], aziende [Y3009 r.249-250]
tiers = [("Starter", 0.79, 300), ("Growth", 0.14, 900), ("Scale", 0.06, 1800), ("Enterprise", 0.01, 3600)]
aziende = 1200
media = sum(q * p for _, q, p in tiers)
print("1. RunsOn")
print(f"   somma quote = {sum(q for _, q, _ in tiers):.2f}")
print(f"   prezzo medio ponderato = {media:.0f} EUR/anno")
print(f"   ricavo stimato (tetto: tutte paganti, listino nuovo) = {media*aziende:,.0f} EUR/anno")
# limite basso: se tutti restassero sul vecchio prezzo unico 300 EUR [Y3013 r.104-109]
print(f"   limite basso (tutti a 300 EUR) = {300*aziende:,.0f} EUR/anno")

# 2. Job RunsOn per regione, settimana 15-21/10/2026 [Y3011 r.48-49]
jobs = 24.4e6
for nome, q in [("USA", 0.74), ("Europa", 0.22), ("resto", 1 - 0.74 - 0.22)]:
    print(f"2. {nome}: {q*100:.0f}% = {jobs*q/1e6:.2f} M job/settimana")

# 3. Crescita picco giornaliero RunsOn [Y3010 r.59-78]: 990k gen-26 -> 7.17M nov-26
print(f"3. crescita picco giornaliero gen->nov 2026 = {7.17e6/990e3:.2f} volte")
# settimana ott-25 3,5M -> ott-26 22,7M [Y3011 r.103]
print(f"   crescita settimanale anno su anno = {22.7/3.5:.2f} volte")

# 4. CI su GPU: quanto spende scikit-learn [Y3027 r.148-149] al prezzo GitHub GPU 0,052 $/min [W4022 r.251-253]
tetto = 50.0
print(f"4. scikit-learn: < {tetto:.0f} $/mese = < {tetto/0.052:.0f} minuti GPU/mese = < {tetto*12:.0f} $/anno")

# 5. Thoughtworks AKS Windows: risparmio dichiarato 66%, ~7.800 $/anno [Y3047 r.205]
risp = 7800.0
prima = risp / 0.66
print(f"5. spesa prima ~ {prima:,.0f} $/anno ({prima/12:,.0f} $/mese), dopo ~ {prima-risp:,.0f} $/anno")
# con percentuale del risparmio al 30% (ipotesi nostra)
print(f"   nostra quota al 30% del risparmio = {0.30*risp:,.0f} $/anno")

# 6. Ricavo medio per cliente: RunsOn contro Blacksmith (Y1: 5.000-10.000 $/anno; cambio BCE 1,0820 [W4053 r.15])
eurusd = 1.0820
print(f"6. RunsOn medio = {media*eurusd:,.0f} $/anno; Blacksmith 5.000-10.000 $/anno (Y1_calcoli.out §4)")
print(f"   rapporto = {5000/(media*eurusd):.1f}-{10000/(media*eurusd):.1f} volte")

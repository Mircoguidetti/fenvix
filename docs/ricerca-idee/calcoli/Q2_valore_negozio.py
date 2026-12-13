# Q2 - Valore per negozio di un software che trova prima le perdite di refrigerante
# leggendo i regolatori gia' installati (supermercati italiani con centrale HFC).
# Cosa si conta: euro/anno risparmiati da UN negozio su (a) gas non ricaricato,
# (b) controlli periodici risparmiati se il software vale come "sistema di rilevamento",
# (c) energia. Poi la nostra quota (25% del risparmio, ipotesi di prezzo).
# Fonti (ID in fonti/):
#  GWP R404A 3922, R449A 1397 [Q2001 all. I; N3034]; soglie art.5(6) e art.6(1) [Q2001]
#  quote all. VII: 42.874.410 -> 21.665.691 tCO2e [Q2001]
#  prezzi al dettaglio IT 13/12/2026: R449A 10 kg 619 EUR, R404A rigenerato 10 kg 819 EUR [Q2012, Q2013]
#  perdite annue vecchi supermercati IT ">15%" e "12-15%" [Q2055, Q2056, numeri di Epta];
#  UK 12-14% [N3070]; Matelex 8% [N3072]
#  riduzione ricariche: 28% Auchan/Matelex [N3072]; 40% Sprouts/Axiom [N3019] (venditori)
#  perdita totale vecchi supermercati IT: 2.500 t/anno [Q2055, Q2056, numero Epta]
#  negozi: 17.440 supermercati + 946 ipermercati al 31/12/2023 [Q2008]
# IPOTESI non verificate (dichiarate): cariche 150/300/600 kg; costo di un controllo periodico
#  150-400 EUR (nessuna fonte trovata); energia = 0 nel caso base (nessuna fonte con numeri, N3070).

GWP = {"R404A": 3922, "R449A": 1397}
PREZZO = {"R449A": 619 / 10, "R404A_rig": 819 / 10}  # EUR/kg, dettaglio, bombola 10 kg
QUOTA = 0.25

print("== 1. Soglie in kg (tCO2e * 1000 / GWP) ==")
for g, gwp in GWP.items():
    for t in (5, 50, 500):
        print(f"{g}: {t} tCO2e = {t*1000/gwp:.1f} kg")

print("== 2. Taglio quote HFC 2027 (all. VII) ==")
a, b, base = 42874410, 21665691, 176700479
print(f"2025-26 = {a/base*100:.1f}% della base; 2027-29 = {b/base*100:.1f}%; taglio = {(1-b/a)*100:.1f}%")

print("== 3. Prezzi al kg ==")
for k, v in PREZZO.items():
    print(f"{k}: {v:.1f} EUR/kg")

print("== 4. Metodo A (dal basso): carica x perdita x riduzione x prezzo ==")
risultati = []
for carica in (150, 300, 600):
    for perdita in (0.08, 0.15):
        for rid in (0.28, 0.40):
            for gas, p in PREZZO.items():
                kg = carica * perdita * rid
                eur = kg * p
                risultati.append(eur)
                print(f"carica={carica} perdita={perdita:.2f} rid={rid:.2f} gas={gas} "
                      f"kg_salvati={kg:.1f} gas_EUR={eur:.0f} nostra_quota={eur*QUOTA:.0f}")
print(f"gas: min {min(risultati):.0f} max {max(risultati):.0f} EUR/negozio/anno")

print("== 5. Metodo B (dall'alto): 2.500 t/anno perse dai vecchi supermercati IT ==")
perso_kg = 2500 * 1000
negozi_tot = 17440 + 946
for quota_hfc in (0.5, 1.0):
    n = negozi_tot * quota_hfc
    kg_neg = perso_kg / n
    for rid in (0.28, 0.40):
        for gas, p in PREZZO.items():
            eur = kg_neg * rid * p
            print(f"negozi_HFC={n:.0f} kg_persi/negozio={kg_neg:.0f} rid={rid:.2f} gas={gas} "
                  f"gas_EUR={eur:.0f} nostra_quota={eur*QUOTA:.0f}")
print(f"mercato gas ricaricato (2.500 t) a 61,9-81,9 EUR/kg: {perso_kg*61.9/1e6:.0f}-{perso_kg*81.9/1e6:.0f} M EUR/anno")

print("== 6. Controlli risparmiati (solo 50-500 tCO2e, se il software vale come sistema) ==")
# 50-500 t: da 2 a 1 controllo/anno -> 1 controllo risparmiato per circuito.
# >=500 t: il sistema e' gia' obbligatorio (art.6) -> nessun risparmio di frequenza.
for circuiti in (1, 2, 4):
    for costo in (150, 400):
        print(f"circuiti={circuiti} costo_controllo={costo} risparmio={circuiti*costo} EUR/anno")

print("== 7. Totale caso medio (300 kg, 15%, 28%, R449A, 2 circuiti, 150 EUR, energia 0) ==")
gas = 300 * 0.15 * 0.28 * PREZZO["R449A"]
vis = 2 * 150
tot = gas + vis
print(f"gas={gas:.0f} visite={vis} totale={tot:.0f} nostra_quota={tot*QUOTA:.0f}")
print(f"catena da 300 negozi: totale={tot*300:.0f} nostra_quota={tot*300*QUOTA:.0f}")

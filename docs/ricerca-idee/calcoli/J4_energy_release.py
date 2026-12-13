#!/usr/bin/env python3
"""J4 - Quanto vale l'Energy Release PMI (art. 83 ddl bilancio 2027) per un cliente tipo e per noi.

COSA SI CONTA: l'aiuto annuo che una PMI non energivora puo' ricevere e la fee (percentuale) che ne ricaviamo.
Riga "cosa vendiamo e a chi": software che calcola e prepara la domanda Energy Release (e il piano di reinvestimento)
per micro e PMI italiane non energivore, pagato a percentuale dell'aiuto ottenuto.

Fonti (tutte in docs/ricerca-idee/fonti/):
- Tetti di spesa art. 83: 1.000 (2027), 1.430 (2028), 600 (2029), 500 (2030) M EUR; costi gestione fino al 2% [J4007, J4009].
- Formula massima: aiuto <= 50% prezzo medio ingrosso x 50% consumo annuo [J4007].
- Consumi 2025 (ARERA AR 2026, tab. 3.3) [J4025]: BT non domestici non energivori (escl. illuminazione) 64,54 TWh;
  MT non energivori (escl. illuminazione) 58,02 TWh. Sono un TETTO: dentro ci sono anche grandi imprese e PA.
- Prezzi: PUN 2025 medio 115,9 EUR/MWh [J4005]; ottobre 2026 230,82 [J4052]. Il prezzo 2028 e' uno SCENARIO.
- Fee: esempio di success fee 6% [J4004]; 10% e' uno scenario [deduzione].
"""

BUDGET = {2027: 1000e6, 2028: 1430e6, 2029: 600e6, 2030: 500e6}
GESTIONE = 0.02
C_BT, C_MT = 64.54e6, 58.02e6          # MWh
C_TETTO = C_BT + C_MT                  # MWh, tetto (non tutto PMI)
QUOTA_PMI = [0.5, 0.7, 1.0]            # quota del tetto che e' davvero PMI non energivora [scenario]
ADESIONE = [0.2, 0.5, 1.0]             # quota di quei consumi che fa domanda [scenario]
PREZZI = [115.9, 180.0, 230.82]        # EUR/MWh [scenario 2028]
CLIENTI = {"micro 10 MWh": 10, "piccola 50 MWh": 50, "piccola 200 MWh": 200, "media 1000 MWh": 1000}
FEE = [0.06, 0.10]

def aiuto_per_mwh(budget, prezzo, consumo_richiedente):
    """Aiuto per MWh: il minore tra il massimo di legge (25% del prezzo) e il budget diviso pro-rata."""
    massimo = 0.5 * prezzo * 0.5
    pro_rata = budget * (1 - GESTIONE) / consumo_richiedente
    return min(massimo, pro_rata), massimo

anno = 2028
b = BUDGET[anno]
print(f"ANNO {anno}, budget {b/1e6:.0f} M EUR, tetto consumi {C_TETTO/1e6:.2f} TWh")
print("massimo teorico se tutti i consumi del tetto ricevessero l'aiuto pieno:")
for p in PREZZI:
    print(f"  prezzo {p:7.2f}: {0.25*p*C_TETTO/1e9:6.2f} mld EUR  -> il budget copre il {b/(0.25*p*C_TETTO)*100:5.1f}%")
print()
print("aiuto per MWh effettivo (EUR/MWh), prezzo 230,82, per quota PMI x adesione:")
for q in QUOTA_PMI:
    for a in ADESIONE:
        c = C_TETTO * q * a
        v, m = aiuto_per_mwh(b, 230.82, c)
        print(f"  quota PMI {q:.1f} adesione {a:.1f}: consumo richiedente {c/1e6:6.1f} TWh -> {v:6.2f} EUR/MWh (max legge {m:.2f})")
print()
print("cliente tipo, scenario centrale (quota PMI 0.7, adesione 0.5, prezzo 230,82):")
v, _ = aiuto_per_mwh(b, 230.82, C_TETTO * 0.7 * 0.5)
for nome, mwh in CLIENTI.items():
    aiuto = v * mwh
    print(f"  {nome:18s}: aiuto {aiuto:9.0f} EUR/anno; fee 6% {aiuto*0.06:7.0f}; fee 10% {aiuto*0.10:7.0f}")
print()
print("cliente tipo, scenario favorevole (quota PMI 0.5, adesione 0.2 -> poca concorrenza sul budget):")
v, _ = aiuto_per_mwh(b, 230.82, C_TETTO * 0.5 * 0.2)
for nome, mwh in CLIENTI.items():
    aiuto = v * mwh
    print(f"  {nome:18s}: aiuto {aiuto:9.0f} EUR/anno; fee 10% {aiuto*0.10:7.0f}")
print()
tot = sum(BUDGET.values()) * (1 - GESTIONE)
print(f"monte aiuti 2027-2030 al netto gestione: {tot/1e9:.2f} mld EUR; monte fee se TUTTO passasse da intermediari:")
for f in FEE:
    print(f"  fee {f*100:.0f}%: {tot*f/1e6:.0f} M EUR in 4 anni")

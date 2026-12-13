# N3 - Valore di un rilevamento perdite di refrigerante per supermercato (scenari).
# Cosa si conta: kg di refrigerante non ricaricati in un anno grazie al rilevamento precoce, in euro.
# Fonti: prezzo autorizzazioni quota 16,15 EUR/tCO2e [N3034]; tassa quota 3 EUR/tCO2e [N3015];
# GWP R448A 1387 [N3034]; tasso di perdita 10-15%/anno [N3070 UK 12-14%, DE 5-10%; N3057 11-30%];
# riduzione delle ricariche 28% (Auchan/Matelex) [N3072] e 40% (Sprouts/Axiom) [N3019];
# carica per negozio: 907 kg (2000 lb, USA) [N3023]; 300 e 600 kg sono IPOTESI per l'Europa (non verificate).
# Prezzo 50 EUR/kg: IPOTESI (prezzo pieno non trovato); 26,6 EUR/kg e' solo la componente quota (proxy minimo).
GWP = 1387
quota_comp = GWP / 1000 * (16.15 + 3.0)
print(f"componente quota R448A: {quota_comp:.2f} EUR/kg")
quota = 0.25  # nostra quota sul risparmio (ipotesi)
for carica in (300, 600, 907):
    for perdita in (0.10, 0.15):
        for rid in (0.28, 0.40):
            for prezzo in (round(quota_comp, 2), 50.0):
                kg = carica * perdita * rid
                eur = kg * prezzo
                print(f"carica={carica} perdita={perdita:.2f} rid={rid:.2f} prezzo={prezzo:.2f} "
                      f"kg_salvati={kg:.1f} risparmio={eur:.0f} nostra_quota={eur*quota:.0f}")
# catena di 300 negozi, caso medio (600 kg, 12%, 34%, 40 EUR/kg - ipotesi centrale)
kg = 600 * 0.12 * 0.34
print(f"catena 300 negozi caso medio: kg/negozio={kg:.2f} risparmio_tot={300*kg*40:.0f} nostra_quota={300*kg*40*quota:.0f}")

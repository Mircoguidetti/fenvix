"""L1: ore di patch per la banca del caso Harness [L1038] e valore del risparmio.
Cosa si conta: ore-persona spese per applicare/testare/approvare le patch di 1.000 microservizi ogni 2 settimane.
Dati: 5 giorni di lavoro per servizio ogni 2 settimane, 1.000 servizi, risparmio dichiarato 500.000 ore (venditore).
Ipotesi (deduzione, non lette): giornata = 8 ore; costo orario 60-100 EUR (interni o contractor) -> solo per ordine di grandezza.
"""
GIORNI, ORE_G, SERVIZI, CICLI_ANNO = 5, 8, 1000, 26
# modo 1: per ciclo poi per anno
m1 = GIORNI * ORE_G * SERVIZI * CICLI_ANNO
# modo 2: per servizio all'anno poi per flotta
per_servizio = GIORNI * CICLI_ANNO * ORE_G
m2 = per_servizio * SERVIZI
assert m1 == m2
print(f"ore/anno prima: {m1:,} (modo1) = {m2:,} (modo2)")
print(f"risparmio dichiarato 500.000 ore = {500000/m1:.0%} delle ore/anno")
for c in (60, 100):
    print(f"valore 500.000 ore a {c} EUR/h: {500000*c/1e6:.0f} M EUR; quota 20%: {500000*c*0.2/1e6:.0f} M EUR")

"""W2 - idea D (farmacovigilanza). Cosa vendiamo e a chi: lavorazione agentica dei casi di reazione avversa
(ICSR) per aziende farmaceutiche medie; firma il QPPV/medico della sicurezza.
Cosa si conta: ore di lavoro manuale sui soli casi FAERS (W2029, numeri di Capgemini = venditore).
Il costo orario e un'IPOTESI."""
icsr = 2.5e6; ore = (4, 8); ore_ai = 0.5; costo_h = (30, 60)
for o in ore:
    for c in costo_h:
        print(f"{o} h x {c} EUR/h: lavoro {icsr*o*c/1e6:,.0f} M EUR; con AI {icsr*ore_ai*c/1e6:,.0f} M EUR")

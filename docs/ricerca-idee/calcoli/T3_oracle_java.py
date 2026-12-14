#!/usr/bin/env python3
"""T3, idea 3: uscire da Oracle Java. COSA SI CONTA: quanto paga in un anno un'azienda con N
dipendenti (definizione Oracle: dipendenti + collaboratori esterni) secondo il listino Oracle del
1/3/2023 [fonte T3015], e quanto varrebbe per noi il 25% del primo anno evitato.
Metodo: tutti i dipendenti al prezzo della fascia in cui cade N (come nell'esempio Oracle 28.000 x 6,75).
Sotto 3.000 dipendenti esiste un listino PMI diverso (non letto: pagina bloccata T3016), quindi i casi
sotto 3.000 sono solo indicativi."""
FASCE = [(1, 999, 15.00), (1000, 2999, 12.00), (3000, 9999, 10.50), (10000, 19999, 8.25),
         (20000, 29999, 6.75), (30000, 39999, 5.70), (40000, 49999, 5.25)]
def costo(n):
    for lo, hi, p in FASCE:
        if lo <= n <= hi:
            return n * p * 12
    raise ValueError("oltre 50.000: prezzo su richiesta")
for n in [500, 1000, 3000, 10000, 28000, 45000]:
    c = costo(n)
    print(f"{n:>6} dipendenti: {c:>12,.0f} $/anno; 25% del primo anno evitato = {c*0.25:>10,.0f} $")
assert costo(28000) == 2_268_000  # controllo con l'esempio stampato sul listino Oracle

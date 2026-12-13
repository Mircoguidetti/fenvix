# Cosa vendiamo e a chi: a un'azienda che ha GIA' un agente vocale (Retell/Vapi...), una quota del
# risparmio sulle chiamate che NON passano piu' all'operatore umano grazie alle nostre correzioni.
# Cosa si conta: risparmio per ogni trasferimento evitato, e quota nostra per un cliente tipo.
# Metodo 1 (dal basso): costo umano per chiamata - minuti AI in piu' per chiudere la chiamata.
# Fonti: I3025 (Retell, salario BLS $21.53/h, salario = 70% del costo, occupazione 60% ipotesi
# di Retell, 6 min di gestione, $0.13/min AI, $0.015/min telefonia); I3045 (Italia, costo medio al
# minuto di effettiva prestazione, livello 3, dicembre 2026: EUR 0.4908); H3033 (Retell: 4.000+ clienti,
# 100M+ chiamate/mese); H3037/H3033 (Asbury 3,1M minuti/anno).
# Ipotesi (NON dati): AI impiega 3 minuti in piu' per chiudere una chiamata che prima trasferiva;
# miglioramento = 5 punti di tasso di trasferimento; quota nostra 20%.

def usa_per_trasferimento(handle_min=6.0, occupazione=0.60, salario=21.53, quota_salario=0.70,
                          ai_min_extra=3.0, ai_rate=0.13, tel_rate=0.015):
    costo_min_pagato = salario / quota_salario / 60          # $/minuto pagato
    lavoro = handle_min / occupazione * costo_min_pagato      # $ lavoro per chiamata
    telefonia_risparmiata = handle_min * tel_rate             # la chiamata trasferita resta in linea
    ai_extra = ai_min_extra * ai_rate
    return costo_min_pagato, lavoro, lavoro + telefonia_risparmiata - ai_extra

def it_per_trasferimento(handle_min=6.0, costo_min=0.4908, ai_min_extra=3.0, ai_rate_eur=0.12):
    # costo_min italiano e' gia' "al minuto di effettiva prestazione" (include ore non lavorate)
    return handle_min * costo_min - ai_min_extra * ai_rate_eur

cmp, lav, net_us = usa_per_trasferimento()
net_it = it_per_trasferimento()
print(f"USA: costo per minuto pagato ${cmp:.4f}; lavoro per chiamata ${lav:.2f}; risparmio netto per trasferimento evitato ${net_us:.2f}")
print(f"ITA: risparmio netto per trasferimento evitato EUR {net_it:.2f} (EUR/$ non convertito)")

chiamate_medie = 100_000_000 / 4000   # media Retell per cliente al mese (media, non mediana)
print(f"Chiamate medie per cliente Retell al mese: {chiamate_medie:,.0f}")
casi = [("cliente medio Retell", chiamate_medie), ("cliente grande (Asbury-like, 3,1M min/anno, 3 min/chiamata)", 3_100_000/12/3)]
for nome, chiamate in casi:
    for punti in (0.02, 0.05, 0.10):
        evitati = chiamate * punti
        r_us = evitati * net_us; r_it = evitati * net_it
        print(f"{nome}: {chiamate:,.0f} chiamate/mese, -{punti*100:.0f} punti trasferimento -> {evitati:,.0f} evitati; "
              f"risparmio USA ${r_us:,.0f}/mese (quota 20% ${r_us*0.2:,.0f}); ITA EUR {r_it:,.0f}/mese (quota 20% EUR {r_it*0.2:,.0f})")
# Confronto con il prezzo degli strumenti (I3033 Cekura Startup $500/mese, I3034 Coval Growth $500/mese)
soglia = 500 / 0.2 / net_us
print(f"Trasferimenti evitati al mese perche' il 20% valga quanto un abbonamento da $500: {soglia:,.0f}")

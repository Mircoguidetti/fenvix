#!/usr/bin/env python3
"""V3 - valore per cliente di tre idee nate da obblighi UE/Italia 2026-2028.

Cosa si conta: quanti euro all'anno un singolo cliente puo' "risparmiare" e quanto
ne prenderemmo noi con il modello "percentuale del risparmio verificato".
Non si conta il mercato totale (numero clienti non verificato, vedi scheda).

Fonti dei numeri (ID in docs/ricerca-idee/fonti/):
- V3023: costo report divario retributivo 379-890 EUR per datore di lavoro;
         valutazione congiunta 1.180-2.266 EUR (stima Commissione, impact assessment 2021).
- V3012: prezzo TradeAware Professional 3.990 EUR/anno (venditore).
- V3035: CONAI procedura forfettaria "per tara" 110 EUR/t da luglio 2026;
         plastica fascia B1.2 228 EUR/t da gennaio 2026.
Le ipotesi (ore, tonnellate, quota export, quota fee) sono MIE e sono scritte qui sotto.
"""

QUOTA_FEE = 0.30  # ipotesi: noi prendiamo il 30% del risparmio verificato

# --- Idea C: trasparenza retributiva (Italia, >=150 dipendenti, primo report 7/6/2027)
report_min, report_max = 379, 890          # V3023, EUR per datore di lavoro per esercizio
valcong_min, valcong_max = 1180, 2266      # V3023, solo se divario >=5% non giustificato
# Caso migliore per noi: togliamo TUTTO il costo di report + valutazione congiunta.
pay_best = report_max + valcong_max
pay_worst = report_min
print("C trasparenza retributiva")
print(f"  costo evitabile per datore/anno: {pay_worst} .. {pay_best} EUR")
print(f"  nostra fee al {QUOTA_FEE:.0%}: {pay_worst*QUOTA_FEE:.0f} .. {pay_best*QUOTA_FEE:.0f} EUR/anno")

# --- Idea A/B: EUDR, PMI che importa (operatore) con dichiarazioni di dovuta diligenza
prezzo_software = 3990       # V3012, quello che il mercato paga gia' a un software
dds_anno = 50                # ipotesi: 50 DDS/anno (soglia del piano Professional, V3012)
for ore_per_dds in (1.0, 3.0):   # ipotesi: ore di lavoro manuale per DDS (raccolta+TRACES)
    costo_ora = 35.0             # ipotesi: costo orario impiegato amministrativo
    manuale = dds_anno * ore_per_dds * costo_ora
    print(f"B EUDR ore/DDS={ore_per_dds}: costo manuale {manuale:.0f} EUR/anno;"
          f" fee {QUOTA_FEE:.0%} = {manuale*QUOTA_FEE:.0f}; software gia' in vendita {prezzo_software}")

# --- Idea D: CONAI, recupero contributo ambientale su imballaggi esportati
for tonnellate, cac in ((200, 110), (500, 110), (500, 228)):
    for quota_export in (0.3, 0.6):
        cac_pagato = tonnellate * cac
        recuperabile = cac_pagato * quota_export
        print(f"D CONAI t={tonnellate} CAC={cac}EUR/t export={quota_export:.0%}:"
              f" pagato {cac_pagato:.0f}, recuperabile {recuperabile:.0f},"
              f" fee {QUOTA_FEE:.0%} = {recuperabile*QUOTA_FEE:.0f} EUR/anno")

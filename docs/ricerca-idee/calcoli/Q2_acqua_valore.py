#!/usr/bin/env python3
"""Q2 - Valore per cliente dell'ottimizzazione del pompaggio (acquedotti) e dell'aerazione (depuratori).

Cosa vendiamo e a chi: software che decide quali pompe accendere, quando e a che velocità (e, come
secondo modulo, quanta aria dare alle vasche dei depuratori), sopra lo SCADA che il gestore ha già;
a gestori idrici medi (circa 100.000 - 1,5 milioni di abitanti), in qualsiasi paese.
Prezzo: pilot a prezzo fisso, poi una quota del risparmio verificato.

Cosa si conta:
 1) Dai casi Suez Aquadvanced Energy [Q2028]: risparmio dichiarato (valuta locale/anno) e percentuale
    dichiarata -> spesa implicita di energia per il pompaggio = risparmio / percentuale.
 2) Quota per noi = QUOTA x risparmio (QUOTA ipotesi: 0.2, 0.3, 0.5).
 3) Aerazione [Q2005]: Cuxhaven 1,1 GWh/anno risparmiati; valore a prezzi dell'elettricità ipotetici
    (0.10, 0.15, 0.20 per kWh) -> non sono prezzi letti, sono ipotesi dichiarate.
 4) USA, ordine di grandezza [Q2025, articolo Derceto 2009]: 4 miliardi $/anno di elettricità per
    acqua e acque reflue, 90-95% per pompare; risparmi 6-15% (6-8,4% Derceto [Q2025], 10-15% Suez [Q2028]).
Tutti i numeri dei casi sono del venditore (non verificabili).
"""

casi = [  # nome, risparmio annuo dichiarato, valuta, percentuale dichiarata
    ("Eastern Municipal WD (USA)", 300_000, "USD", 0.11),
    ("El Paso Water (USA)", 620_000, "USD", 0.10),
    ("Peel Region (Canada)", 1_600_000, "$ (CAD?)", 0.10),
    ("Essex & Suffolk Water (UK)", 372_000, "GBP", 0.15),
    ("Consorci d'Aigues de Tarragona (Spagna)", 830_000, "EUR", 0.15),
]
QUOTE = [0.2, 0.3, 0.5]

print("1) Spesa implicita di energia per pompaggio e quota per noi (valuta locale/anno)")
for nome, risp, val, pct in casi:
    spesa = risp / pct
    quote = "  ".join(f"q{int(q*100)}%={q*risp:,.0f}" for q in QUOTE)
    print(f"  {nome:42s} spesa={spesa:>12,.0f} {val}  risparmio={risp:>10,.0f}  {quote}")

print("\n3) Aerazione Cuxhaven: 1,1 GWh/anno risparmiati")
kwh = 1_100_000
for prezzo in (0.10, 0.15, 0.20):
    v = kwh * prezzo
    print(f"  prezzo {prezzo:.2f}/kWh -> risparmio {v:,.0f}/anno; quota 30% = {0.3*v:,.0f}")

print("\n4) USA (dati 2009, articolo del venditore): elettricita' acqua+reflue 4,0 mld $/anno")
for quota_pompe in (0.90, 0.95):
    pompe = 4.0e9 * quota_pompe
    for r in (0.06, 0.10, 0.15):
        print(f"  pompaggio {quota_pompe:.0%} = {pompe/1e9:.2f} mld $; risparmio {r:.0%} = {pompe*r/1e6:,.0f} M$/anno;"
              f" quota 30% = {pompe*r*0.3/1e6:,.0f} M$/anno")

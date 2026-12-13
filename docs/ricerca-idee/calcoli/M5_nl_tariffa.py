# M5 - Congestione NL: oneri di potenza per un cliente media tensione da 1 MW, tariffe Liander 2026 [M5031].
# Cosa si conta: euro/anno legati ai kW (kW contratto 2,29 + kW max 3,57 EUR/kW/mese).
# IPOTESI: contratto e picco = 1.000 kW; sconto ATR non-firm ~50% sulla tariffa di trasporto [M5006], applicato
# a questi due termini (approssimazione: ACM parla della tariffa di trasporto, non di ogni voce).
kw = 1000
anno = (2.29 + 3.57) * kw * 12
print(f"oneri potenza/anno={anno:,.0f} EUR; risparmio ATR 50%={anno*0.5:,.0f} EUR; nostra quota 20%={anno*0.5*0.2:,.0f} EUR")

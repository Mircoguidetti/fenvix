# X1 - calcoli del tema energia e potenza per data center (14/12/2026)
# Cosa si conta: (A) EBITDA 2027 atteso di UIG implicito nel prezzo pagato da Vertiv;
# (B) quota delle richieste di connessione dei data center a Terna arrivate allo stadio avanzato.
# Fonti: X1058 (Vertiv-UIG, Dealroom), X1017 (Il Sole 24 Ore, 23/8/2026), X1040 (Terna PdS 2025).

# (A) UIG: prezzo base 1,45 mld $ "roughly 13x UIG's expected 2027 EBITDA"; earnout fino a 1,15 mld $ [X1058]
# Nota: l earnout scatta solo se l EBITDA sale (X1058 r.23 e r.31), quindi non calcolo un multiplo sul prezzo massimo.
prezzo_base = 1450.0   # M$
multiplo = 13.0
earnout = 1150.0       # M$
ebitda_2027 = prezzo_base / multiplo
print(f"A1 EBITDA 2027 atteso UIG (M$): {ebitda_2027:.1f}")
print(f"A2 prezzo massimo con earnout (M$): {prezzo_base + earnout:.0f}")

# (B) Terna, data center: 531 richieste per 95,38 GW; 15 richieste per 1,88 GW allo stadio piu' avanzato [X1017]
rich_tot, gw_tot = 531, 95.38
rich_av, gw_av = 15, 1.88
print(f"B1 quota richieste avanzate (numero): {100 * rich_av / rich_tot:.2f}%")
print(f"B2 quota richieste avanzate (GW): {100 * gw_av / gw_tot:.2f}%")
print(f"B3 taglia media richiesta (MW): {1000 * gw_tot / rich_tot:.0f}")
# Terna PdS 2025 al 31/12/2024: ~30 GW richieste DC; 0,6 GW con contratto; 0,17 GW in esercizio [X1040]
print(f"B4 quota con contratto di connessione al 31/12/2024: {100 * 0.6 / 30:.1f}%")
# crescita: 1 GW (2021) -> 95,38 GW (21/8/2026) [X1017]
print(f"B5 moltiplicatore 2021->ago 2026: {gw_tot / 1.0:.0f}x")

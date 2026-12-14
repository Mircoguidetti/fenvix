"""Revisione W2 giro 2 - verifiche del revisore. METODO 1 (Python).
COSA SI CONTA:
 (a) Bologna 2018: accessi agli atti per TITOLO edilizio (CILA+SCIA+PdC) invece che per tutte le pratiche (W3015 r.81, r.90-111).
 (b) B-progettisti: spesa RTI in Emilia-Romagna + Toscana (NTN 2025, W3026 r.4537, r.4548) ai prezzi della sola RTI
     (che richiede accesso agli atti): Immodoc 490 IVA inclusa -> netto (W3022 r.38-39, r.250); CRIF RES 450+200 + IVA
     (W3023 r.44-45, r.62-66, r.82-86); studio di Firenze 800-2.000 (RJ012 r.132). Quota di compravendite con RTI: NON verificata -> tetto.
 (c) MDR: accordi scritti firmati (W2005, serie 'written agreements', lettura S#19..S#1) 2024 contro 2025.
 (d) MDR: mercato al prezzo ridotto TEF 2.300 EUR (W3032 r.119).
 (e) Condono 1985 Bologna: velocita' con 11-12 anni invece di 13 (ipotesi: domande fino al 1986-87, NON verificato).
"""
acc, tot_pratiche = 15919, 12785
cila, scia, pdc = 4526, 2538, 95
tit = cila + scia + pdc
print(f"(a) titoli 2018 = {tit}; accessi/titolo = {acc/tit:.2f} (scheda: {acc/tot_pratiche:.2f} su tutte le pratiche)")
ntn = 68348 + 51566
for nome, p in (("Immodoc netto IVA", 490/1.22), ("CRIF RES RTI 450+200", 650), ("studio Firenze min", 800), ("studio Firenze max", 2000)):
    print(f"(b) {ntn} x {p:,.0f} EUR ({nome}) = {ntn*p/1e6:,.1f} M EUR/anno (tetto)")
ag7, ag13, ag18 = 11708, 18173, 21426
a24, a25 = ag13 - ag7, (ag18 - ag13) * 12 / 10
print(f"(c) accordi scritti 2024 = {a24}; 2025 annualizzato = {a25:,.0f}; rapporto = {a24/a25:.2f}")
for n in (4840, 4520):
    print(f"(d) {n} valutazioni x 2.300 EUR = {n*2300/1e6:.1f} M EUR/anno")
for anni in (11, 12, 13):
    v = 56000 * 0.9 / anni
    print(f"(e) {anni} anni: {v:,.0f}/anno; 1,0 M/anno = {1e6/v:.0f} volte; 1,42 M/anno = {1420333/v:.0f} volte")

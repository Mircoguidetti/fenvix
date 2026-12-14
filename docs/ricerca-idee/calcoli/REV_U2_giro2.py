#!/usr/bin/env python3
"""Revisione U2 giro 2 - verifica indipendente del Metodo 2 (drawback) e del calcolo D.
Cosa si conta: drawback rimborsabile e non chiesto all'anno (USA), come nella scheda U2; e il valore D.
Dati (file:riga): riesportazioni 2025 420.840 M$ [U4023:2315]; importazioni 2025 3.414.511 M$ [U4023:376];
chiesto 2018 1.250.507.327 $ [U4022:139]; dazi netti FY2018 41,3 mld$ [U2034:87];
tutti i rimborsi doganali FY2025 7.491.734.828,79 $ [J3044, J3-dati/fy.csv riga 2025];
basi 105 e 75,5 mld$ [U2032:81,97,120]; Metodo 1 della scheda 3-4 mld$ su 41,3 [U2024:156].
Definizione Census: le riesportazioni comprendono merce entrata in zone franche e depositi doganali
(che non paga dazi) [R9103:620-623].
"""
REEXP, IMP = 420.840, 3414.511
CH18, D18 = 1.250507327, 41.3
TETTO = 7.49173482879
BASI = {"con 232": 105.0, "senza 232": 75.5}
for nome, b in BASI.items():
    t = b / IMP
    pot1 = REEXP * t * 0.99          # k = 1
    m1 = (b * 3 / D18, b * 4 / D18)
    m2 = (pot1 * 0.5 - b * CH18 / D18, pot1 - b * CH18 / D18)
    lo, hi = max(m1[0], m2[0]), min(m1[1], m2[1])
    print(f"{nome}: M1 {m1[0]:.2f}-{m1[1]:.2f}; M2 {m2[0]:.2f}-{m2[1]:.2f}; "
          f"unione {min(m1[0], m2[0]):.2f}-{max(m1[1], m2[1]):.2f}; sovrapposizione {lo:.2f}-{hi:.2f} mld$")
    for k in (0.5, 1.0):
        print(f"   M2 con il tetto FY2025 come chiesto, k={k}: {pot1 * k - TETTO:+.2f} mld$")
    print(f"   k di pareggio (rimborsabile = tetto 7,49): {TETTO / pot1:.3f}")
# D: 47.000 $ su 340 spedizioni [U2017:82]; 3.333 fatture (ipotesi della scheda, 5 M$ / 1.500 $)
n, e = 5e6 / 1500, 47000 / 340
print(f"D lettura 'errore per spedizione' su tutte le fatture: {n * e:,.0f} $ = {n * e / 5e6:.1%} della spesa")
print(f"D lettura della scheda (solo 3-10% con errore): {n * 0.03 * e:,.0f}-{n * 0.10 * e:,.0f} $")
# Mercato delle VARIANTI a software (V1/V2): pratiche di drawback all'anno x prezzo per pratica.
# 35.000 pratiche dal 24/2/2018 [U4022, avvio ACE] al 23/8/2019 [U2024:165] = 545 giorni.
anno = 35000 / 545 * 365
for p in (9.95, 100, 1000):
    print(f"V2: {anno:,.0f} pratiche/anno x {p} $ = {anno * p / 1e6:.2f} M$/anno")

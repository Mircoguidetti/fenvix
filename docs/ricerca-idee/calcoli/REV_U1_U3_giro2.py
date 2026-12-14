#!/usr/bin/env python3
"""REVISIONE giro 2, controlli numerici su U1 e U3. Ogni riga: cosa si conta e fonte.
1) U1: valore di 1 kW di crescita diviso valore in bolletta di 1 kW (70,32 EUR/kW/anno [U1022 r.116-125]).
   Prezzi di 1 kW di crescita: 60 gestori [U5007 r.29]; 188 batteria con 40% sussidio; 312,5-500 batteria
   [U5006 r.2439-2440; U5008 r.29]. La scheda U1 r.141 scrive "1,5-9 volte".
2) U1: metodo A rifatto con il rapporto naturale MISURATO dal metodo B (0,856) e delta 5,2%: se esce come B
   (4.702 EUR/hub a phi 5%) i due metodi coincidono per costruzione sul parametro che decide.
3) U1: quota di mercato "fee x 500 hub" con solo le iniziative che puntano al GTO ("ruim de helft" [U1028 r.77]).
4) U3: Corbado, quota di login passkey = adozione x tasso di login [U3018 r.77-83] contro "risparmio SMS" [r.84-87].
5) U3: base B con o senza sovrapprezzi sul costo A (Twilio dice di mettere a budget i sovrapprezzi a parte
   [U3015 r.489]).
"""
KW = (2.29 + 3.57) * 12
print("1) crescita/bolletta per kW:")
for nome, v in (("gestori 60", 60.0), ("batteria con sussidio", 8 * 312.5 * 0.6 * 0.125),
                ("batteria 312,5", 312.5), ("batteria 500", 500.0)):
    print(f"   {nome:24s} {v:6.1f} EUR/kW/anno -> {v / KW:4.2f} volte la bolletta")
S = 7.9 * 200
for r, d in ((0.856, 0.05), (0.856, 0.052), (0.826, 0.052)):
    print(f"2) metodo A con r_nat={r}, delta={d:.1%}: tariffa {S * r * d * KW:,.0f} EUR/hub/anno (B phi 5%: 4.702)")
for lo, hi in ((0.596526, 0.814487), (0.587721, 1.060661)):
    print(f"3) fee x500 {lo:.2f}-{hi:.2f} M EUR -> con meta' degli hub in GTO {lo / 2:.2f}-{hi / 2:.2f} M EUR")
cor = (0.50 * 0.60, 0.80 * 0.90)
diy = (0.05 * 0.05, 0.10 * 0.10)
print(f"4) Corbado login passkey su tutti i login: {cor[0]:.0%}-{cor[1]:.0%}; fai-da-te {diy[0]:.2%}-{diy[1]:.2%}")
pmin, pmax = cor[0] - diy[1], cor[1] - diy[0]
B = 0.0083 + (0.0035 + 0.0045 + 0.005 + 0.005 + 0.0042) / 5
for p in (pmin, pmax):
    print(f"   punti in piu' {p * 100:.1f} -> nostro 20% a 1 M OTP/mese, base B: {1e6 * 12 * B * p * 0.2:,.0f} $/anno"
          f" (U3 v2 usa 50-85 punti: 15.288-25.990)")
A2 = 0.05 + 0.0083 + (B - 0.0083)
print(f"5) costo A con sovrapprezzi {A2:.4f} $; A/B = {A2 / B:.2f} (U3: 0,0583/0,0127 = {0.0583 / B:.2f})")

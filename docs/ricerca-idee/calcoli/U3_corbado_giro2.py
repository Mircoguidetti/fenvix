#!/usr/bin/env python3
"""U3 - Idea C, risposta alla revisione giro 2 (G2-U3-1, G2-U3-2).
COSA VENDIAMO E A CHI (una riga): livello "passkey-first" per aziende B2C con >= 1 M OTP SMS al mese; si conta
SOLO il risparmio SMS che dipende da noi (login spostati su passkey OLTRE il fai-da-te), al costo B (SMS +
sovrapprezzo operatore, quello che il cliente paga comunque se lascia Twilio Verify), quota nostra 20% (ipotesi).
Dati: Corbado (numeri del venditore) [U3018 r.76-87]: adozione 50-80% (fai-da-te 5-10%), tasso di login con
passkey 60-90% (fai-da-te 5-10%), entrambi "3 yrs"; "risparmio SMS possibile" 60-90% (5-10%), finestra non scritta.
VicRoads con Corbado: 30% dei login con passkey dopo 7 settimane [U3019 r.54].
Costo B = 0,0083 + media sovrapprezzi 0,0044 = 0,0127 $ [U5023 r.441, r.589-608].
Costo A con i sovrapprezzi a parte ("budgeting separately for carrier surcharges" [U3015 r.489]) = 0,0627 $.
Casi:
 (1) quota login passkey = adozione x tasso di login (stessa definizione e finestra 3 anni): Corbado 30-72%,
     fai-da-te 0,25-1%; punti in piu' 29-71,75. Vale se chi ha la passkey fa login quanto la media; se fa
     login piu' spesso (non verificato) la quota reale e' piu' alta.
 (2) riga "risparmio" del venditore: 50-85 punti (ottimista: supera la quota di login del caso 1).
 (3) primo anno: VicRoads 30% a 7 settimane meno fai-da-te max 1% = 29 punti (il fai-da-te a 7 settimane non e'
     noto: uso il suo valore a 3 anni, che lo favorisce).
"""
CARR = (0.0035 + 0.0045 + 0.005 + 0.005 + 0.0042) / 5
B = 0.0083 + CARR
A2 = 0.05 + 0.0083 + CARR
QUOTA = 0.20
cor = (0.50 * 0.60, 0.80 * 0.90)
diy = (0.05 * 0.05, 0.10 * 0.10)
casi = (("(1) adozione x login, minimo", cor[0] - diy[1]), ("(1) adozione x login, massimo", cor[1] - diy[0]),
        ("(2) riga risparmio venditore, minimo", 0.60 - 0.10), ("(2) riga risparmio venditore, massimo", 0.90 - 0.05),
        ("(3) primo anno, VicRoads 7 settimane", 0.30 - diy[1]))
print(f"costo B {B:.4f} $; costo A con sovrapprezzi {A2:.4f} $; A/B {A2 / B:.2f}")
print(f"Corbado login passkey {cor[0]:.0%}-{cor[1]:.0%}; fai-da-te {diy[0]:.2%}-{diy[1]:.2%}")
for otp in (1_000_000, 10_000_000):
    for nome, p in casi:
        v = otp * 12 * B * p * QUOTA
        print(f"OTP/mese {otp:>10,}: {nome:40s} {100 * p:5.2f} punti -> nostro 20% base B {v:9,.0f} $/anno")

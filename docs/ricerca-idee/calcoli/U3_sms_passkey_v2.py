#!/usr/bin/env python3
"""U3 - Idea C, ricalcolo dopo la revisione (rilievi U3-1, U3-3, U3-7).
COSA SI CONTA (una riga): livello "passkey-first" venduto a un'azienda B2C che oggi manda OTP via SMS;
si conta SOLO il risparmio che dipende dal nostro prodotto: login spostati da SMS a passkey OLTRE
quelli che il cliente sposterebbe da solo, valutati al costo per OTP che il cliente pagherebbe
comunque SENZA di noi.

Tre basi di costo per OTP (1 SMS per verifica, nessun reinvio: ipotesi):
 A) Twilio Verify: 0,05 $ per verifica riuscita + 0,0083 $ per SMS USA [U3015 r.409-410, r.439].
 B) solo SMS + sovrapprezzo operatore: 0,0083 $ [U5023 r.441] + media semplice dei 5 sovrapprezzi
    long code USA (AT&T 0,0035; T-Mobile 0,0045; Verizon 0,005; US Cellular 0,005; altri 0,0042)
    [U5023 r.589-608] = 0,0044 $. E' quello che paga chi lascia Verify per un fornitore senza tariffa
    di verifica (Plivo: "$0 Verification fee", fraud shield incluso [U5021 r.52-55]).
    Che il canone 0,0083 di Verify includa gia' i sovrapprezzi: NON verificato.
 C) solo SMS senza sovrapprezzo: 0,0083 $ (calcolo del revisore, REV_U3_sms_verifica).
Quale paga il cliente se cambia: chi resta su Verify e sposta un login su passkey fatta in casa
risparmia A; ma la stessa azienda puo' passare a un fornitore senza tariffa di verifica SENZA passkey,
quindi il risparmio che dipende da noi e' B (o C). Passkey dentro Twilio Verify: "Pilot program"
[U3015 r.479], prezzo non pubblico: se Twilio applica la base 0,05 $ anche alle passkey, il
risparmio per login scende a ~0,0083 $ (NON verificato).

Punti di sostituzione "in piu' grazie a noi" (stessa finestra dove possibile):
 1) 20 punti = 30% VicRoads a 7 settimane [U3019 r.54] - 10% fai-da-te [U3018 r.87]: finestre
    DIVERSE (7 settimane contro 3 anni), tenuto solo come caso storico di U3.
 2) stessa finestra (3 anni), stessa fonte del venditore: risparmio SMS fai-da-te 5-10% contro 60-90%
    con Corbado [U3018 r.84-87; la riga del risparmio non scrive la finestra, le righe vicine su
    adozione e login sono "3 yrs", r.77 e r.81]: punti in piu' da 60-10 = 50 a 90-5 = 85. NUMERI DEL VENDITORE.
Quota nostra 20% (ipotesi).
"""
A = 0.05 + 0.0083
CARR = (0.0035 + 0.0045 + 0.005 + 0.005 + 0.0042) / 5
B = 0.0083 + CARR
C = 0.0083
QUOTA = 0.20
PUNTI = (("20 pt (finestre diverse, U3 vecchio)", 0.20), ("50 pt (3 anni, min venditore)", 0.50),
         ("85 pt (3 anni, max venditore)", 0.85))
print(f"costo per OTP: A Verify {A:.4f} $ | B SMS+operatore {B:.4f} $ (sovrapprezzo medio {CARR:.4f}) | C solo SMS {C:.4f} $")
print(f"quota della tariffa Verify sul costo A: {0.05/A:.1%}")
for otp in (100_000, 1_000_000, 10_000_000):
    print(f"\nOTP/mese {otp:,}: spesa annua A {otp*12*A:,.0f} | B {otp*12*B:,.0f} | C {otp*12*C:,.0f} $")
    for nome, p in PUNTI:
        r = [otp * 12 * c * p for c in (A, B, C)]
        print(f"  {nome:38s} risparmio A {r[0]:10,.0f} B {r[1]:9,.0f} C {r[2]:9,.0f} | nostro 20%: "
              f"A {r[0]*QUOTA:9,.0f}  B {r[1]*QUOTA:8,.0f}  C {r[2]*QUOTA:8,.0f} $")

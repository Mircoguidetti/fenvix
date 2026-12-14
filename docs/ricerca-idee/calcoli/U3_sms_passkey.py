#!/usr/bin/env python3
"""U3 - Idea C: togliere il pedaggio SMS OTP con le passkey.
Cosa si conta: quanto paga in un anno un'azienda per gli OTP via SMS (Twilio Verify, prezzi USA
letti in U3015: 0,05 $ per verifica riuscita + 0,0083 $ per SMS), quanto risparmia se una quota
dei login passa a passkey, e quanto incasseremmo prendendo una percentuale del risparmio.
Le quote di sostituzione 5-10% (fai-da-te) e 60-90% (Corbado) sono NUMERI DEL VENDITORE (U3018).
Il 30% e' il "passkey login rate" di VicRoads dopo 7 settimane (U3019, caso scritto con il venditore).
"""
VERIFY = 0.05      # $ per verifica riuscita (U3015)
SMS_US = 0.0083    # $ per SMS USA (U3015)
COSTO = VERIFY + SMS_US  # 1 SMS per verifica (ipotesi: nessun reinvio)
QUOTA_NOSTRA = 0.20      # percentuale del risparmio che chiediamo (ipotesi)

print(f"costo per OTP (1 SMS, USA): {COSTO:.4f} $")
for otp_mese in (100_000, 1_000_000, 10_000_000):
    anno = otp_mese * 12 * COSTO
    print(f"\nOTP/mese={otp_mese:,}  spesa annua SMS OTP = {anno:,.0f} $")
    for nome, q in (("fai-da-te 5%", 0.05), ("fai-da-te 10%", 0.10), ("VicRoads 7 sett. 30%", 0.30),
                    ("venditore 60%", 0.60), ("venditore 90%", 0.90)):
        risp = anno * q
        print(f"  {nome:22s} risparmio={risp:12,.0f} $  nostro 20%={risp*QUOTA_NOSTRA:10,.0f} $")
    # valore incrementale rispetto al fai-da-te (quello che si puo' davvero fatturare)
    inc = anno * (0.30 - 0.10)
    print(f"  incrementale (30% - 10% fai-da-te) = {inc:,.0f} $ -> nostro 20% = {inc*QUOTA_NOSTRA:,.0f} $")

# Controllo NHS (U3016): 1,2 M GBP risparmiati in ~2 anni, oggi 6 M login passkey/mese.
# [deduzione] se la crescita e' stata lineare da 0 a 6 M in 24 mesi, i login cumulati sono 6M*24/2.
cumul = 6_000_000 * 24 / 2
print(f"\nNHS: login passkey cumulati (ipotesi rampa lineare) = {cumul:,.0f}")
print(f"NHS: risparmio implicito per login = {1_200_000/cumul:.4f} GBP")

# Revisione U3 idea C: quanto del costo per OTP e' "pedaggio SMS" e quanto e' tariffa Twilio Verify [U3015 r.439, r.465-469]
VERIFY, SMS = 0.05, 0.0083
print(f"quota Verify sul costo per OTP: {VERIFY/(VERIFY+SMS):.1%}")
for otp in (1_000_000, 10_000_000):
    raw = otp*12*SMS
    inc = raw*(0.30-0.10)
    print(f"{otp:,} OTP/mese, SMS senza Verify: {raw:,.0f} $/anno; incrementale 20 punti: {inc:,.0f}; nostro 20%: {inc*0.2:,.0f}")

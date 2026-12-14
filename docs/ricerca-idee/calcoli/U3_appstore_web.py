#!/usr/bin/env python3
"""U3 - Idea B: togliere la commissione App Store con il pagamento sul web (link-out).
Cosa si conta: ricalcolo indipendente dei numeri dell'esperimento RevenueCat su Dipsea (U3009):
ricavo lordo per variante, ricavo netto dopo commissioni, e la soglia di conversione sotto la quale
il web PERDE soldi anche senza commissione Apple. Commissione web 6% = numero RevenueCat (U3009).
"""
utenti = {"IAP": 3127, "IAP+web": 3191, "web": 3113}
ricavo = {"IAP": 9324, "IAP+web": 7865, "web": 6508}
quota_web_C = 0.36   # U3009: ~36% del ricavo della variante C viene dal web
FEE_WEB = 0.06
for apple in (0.30, 0.15):
    netto = {
        "IAP": ricavo["IAP"] * (1 - apple),
        "web": ricavo["web"] * (1 - FEE_WEB),
        "IAP+web": ricavo["IAP+web"] * (quota_web_C * (1 - FEE_WEB) + (1 - quota_web_C) * (1 - apple)),
    }
    print(f"\nCommissione Apple {apple:.0%}")
    for k in ("IAP", "IAP+web", "web"):
        print(f"  {k:8s} netto={netto[k]:8.0f} $  netto/utente={netto[k]/utenti[k]:.3f} $")
    soglia = (1 - apple) / (1 - FEE_WEB)
    print(f"  il web pareggia se il ricavo lordo/utente web >= {soglia:.1%} di quello IAP")
rapporto = (ricavo["web"] / utenti["web"]) / (ricavo["IAP"] / utenti["IAP"])
print(f"\nOsservato (U3009): ricavo lordo/utente web / IAP = {rapporto:.1%}")

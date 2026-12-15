# Quanto dei costi stimati del piano v3 (fasi 3-6) coprirebbero i crediti, se ottenuti.
# Conta: costo stimato in euro con IVA (PIANO-v3), tolta l'IVA, portato in dollari;
# i crediti coprono solo l'imponibile, mai l'IVA (termini AWS Promotional Credit, sez. 7).
COSTO_EUR_IVA = 1548.48   # PIANO-v3, totale stimato fasi 3-6 (STIMATO)
IVA = 1.22                # IVA italiana
CAMBIO = 1.0855           # dollari per euro, BCE 10/12/2026 (RIPORTATO nel piano)
CREDITI = {"nuovo account (100 + fino a 100)": 200.0, "Activate Founders (base)": 1000.0}
imponibile_eur = COSTO_EUR_IVA / IVA
imponibile_usd = imponibile_eur * CAMBIO
iva_eur = COSTO_EUR_IVA - imponibile_eur
tot = sum(CREDITI.values())
coperti_usd = min(tot, imponibile_usd)
resto_eur = (imponibile_usd - coperti_usd) / CAMBIO + iva_eur
print(f"imponibile {imponibile_eur:.2f} EUR = {imponibile_usd:.2f} USD; IVA {iva_eur:.2f} EUR")
print(f"crediti {tot:.2f} USD, coperti {coperti_usd:.2f} USD")
print(f"da pagare con i crediti: {resto_eur:.2f} EUR (di cui IVA {iva_eur:.2f})")

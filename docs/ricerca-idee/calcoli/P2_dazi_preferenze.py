"""P2 - Preferenze daziarie non usate da un importatore italiano (dazi pagati in piu').
Cosa si conta: dazio pagato in piu' recuperabile (3 anni indietro) e ogni anno dopo, e la quota a noi.
Fatti usati:
- UE, importazioni dal Regno Unito 2024: risparmi daziari persi per categoria (M EUR) 105,65,47,47,98,4,2,32,111,70
  e totale indicato 581 (P2003): qui si ricontrolla la somma.
- UE 2025: 30,7 mld EUR di dazi su 2.910 mld EUR di import (P2048) -> dazio medio effettivo.
- utilizzo delle preferenze all'import UE: 90% (P2001, dato 2018); dal Regno Unito 2024 in media 83-88% (P2003).
- esempi di dazio MFN: 2,5% frigoriferi, 2,7% mobili, 3,5% ricambi auto, 12% magliette (P2017).
- rimborso su domanda entro 3 anni (CDC art. 236, P2057; per il CDU non letto il testo).
Ipotesi (non verificate): import idoneo del cliente 2, 10, 30 M EUR/anno; quota idonea non dichiarata
in preferenza 5%, 12%, 30%; commissione 25%.
"""
cat = [105, 65, 47, 47, 98, 4, 2, 32, 111, 70]
print("somma categorie UK 2024 =", sum(cat), "M EUR (totale indicato 581)")
print(f"dazio medio effettivo UE 2025 = {30.7/2910*100:.3f}% del valore importato")
imports = [2e6, 10e6, 30e6]
mfn = [0.025, 0.035, 0.12]
quota_non_usata = [0.05, 0.12, 0.30]
fee = 0.25
print("import_M  mfn%  non_usata%  perso_anno_k  recupero_3anni_k  noi_3anni_k  noi_anno_dopo_k")
for v in imports:
    for m in mfn:
        for q in quota_non_usata:
            perso = v * m * q
            print(f"{v/1e6:5.0f}  {m*100:5.1f}  {q*100:5.0f}  {perso/1e3:10.1f}  {3*perso/1e3:10.1f}  {3*perso*fee/1e3:9.1f}  {perso*fee/1e3:9.1f}")

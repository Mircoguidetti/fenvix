#!/usr/bin/env python3
"""V3 idea D (CONAI export) e idea A (EUDR) - correzioni dopo la revisione esterna giro 1. Uso: python3 -I V3_correzioni.py
COSA VENDIAMO E A CHI (D): a PMI italiane che comprano imballaggi in Italia ed esportano merce imballata, il calcolo e
la pratica di esenzione/rimborso CONAI (mod. 6.5/6.6/6.10) sulla quota esportata; pagamento: % del recupero IN PIU'.
COSA SI CONTA:
 D) contributo recuperabile con i contributi PER MATERIALE 2026 (non piu' il forfait 110 EUR/t, che vale solo per chi
    IMPORTA imballaggi pieni, V3035 r.56-65) e fee solo sulla parte che il cliente oggi NON chiede.
 A) EUDR: valore per cliente (invariato) messo accanto al prezzo per DDS che il mercato paga gia'.
Fonte valori 2026: BDO EPRnews giugno 2026 [V4005 r.46-109] (consulente, non CONAI: conai.org risponde 403).
IPOTESI marcate IPOTESI.
"""
CAC = {  # EUR/t [V4005]: vetro r.47, legno r.49, acciaio r.51, alluminio r.53, carta fascia 1 r.61,
         # plastica B1.2 r.97 (228; 304 dal 1/10/2026), plastica B2.2 r.103 (724; 856 dal 1/10/2026)
    "vetro": 40, "legno": 9, "acciaio": 5, "alluminio": 12, "carta": 45, "plast_B12": 228, "plast_B22": 724}
MIX = {  # IPOTESI: composizione in peso degli imballaggi di tre tipi di esportatore
    "vino in bottiglia": {"vetro": 0.85, "carta": 0.13, "plast_B22": 0.02},
    "alimentare secco (cartone + film)": {"carta": 0.70, "plast_B22": 0.30},
    "bevande in PET": {"plast_B12": 0.75, "carta": 0.20, "plast_B22": 0.05},
}
QUOTA_FEE = 0.30
for nome, mix in MIX.items():
    cac_medio = sum(CAC[m] * q for m, q in mix.items())
    for t in (200, 500):                      # IPOTESI tonnellate/anno
        for exp in (0.3, 0.6):                # IPOTESI quota export
            rec = t * cac_medio * exp
            fees = [rec * nc * QUOTA_FEE for nc in (0.25, 1.0)]  # IPOTESI quota oggi NON chiesta: 25% o 100%
            print(f"D {nome}: CAC medio {cac_medio:.0f} EUR/t; {t} t, export {exp:.0%}: recuperabile {rec:,.0f} EUR/anno;"
                  f" fee 30% sul recupero in piu' {fees[0]:,.0f} (se oggi non chiede il 25%) - {fees[1]:,.0f} (se non chiede nulla)")
print("D vecchio calcolo scheda (110 EUR/t forfait import, 228 B1.2): fee 1.980-20.520 EUR/anno sul recupero TOTALE")

# A) EUDR
prezzo, dds = 3990, 50                       # V3012: TradeAware Professional, 50 DDS
print(f"A prezzo di mercato per DDS: {prezzo}/{dds} = {prezzo/dds:.1f} EUR")
for ore in (1, 3):                           # IPOTESI ore per DDS
    print(f"A lavoro manuale {ore} h x 35 EUR = {ore*35} EUR per DDS; 50 DDS = {ore*35*50:,} EUR/anno; fee 30% = {ore*35*50*0.3:,.0f}")

#!/usr/bin/env python3
"""U1 - Calcolo 1: quanto vale (in tariffe di rete) un'energiehub olandese con GTO,
e quanto potrebbe incassare chi vende il software a percentuale del risparmio.

COSA SI CONTA (una riga): software che gestisce un gruppo di aziende con contratto
di trasporto di gruppo (GTO) in Olanda; si conta SOLO il risparmio sulle voci di
tariffa legate alla potenza (kW contratto + kW max mese). Non si conta il valore
della capacita' "sbloccata" per crescere (non ha un prezzo pubblico).

DATI (tutti letti nelle fonti):
- Liander 2026, fascia MS >136 t/m 2.000 kW: kW contract 2,29 EUR/kW/mese,
  kW max mese 3,57 EUR/kW/mese [U1022].
- In GTO le componenti di potenza si calcolano sul profilo netto del GRUPPO per
  quarto d'ora [U1034, art. 3.15 Tarievencode 2026].
- Proposta netbeheerders 2024: fattore di correzione 1,21 sulle componenti di
  gruppo per togliere il vantaggio della "contemporaneita' casuale" [U1033].
  NON VERIFICATO che 1,21 sia nel codice finale -> calcolo con e senza.
- Esempio di hub reale: 20 aziende (Pannenweg, Nederweert) [U1016].
- 480 iniziative / ca. 3.800 aziende; obiettivo 500 hub nel 2030 [U1028].

IPOTESI (non lette, dichiarate):
- picco medio per azienda 400 kW (dentro la fascia MS 136-2000 kW);
- kW contratto individuale = picco individuale (contratto "pieno");
- f = picco di gruppo / somma dei picchi individuali, dopo il coordinamento;
- fee = 25% del risparmio.
"""

KW_CONTRATTO = 2.29   # EUR/kW/mese [U1022]
KW_MAX = 3.57         # EUR/kW/mese [U1022]
MESI = 12
N_AZIENDE = 20        # [U1016]
PICCO_KW = 400.0      # ipotesi
FEE = 0.25            # ipotesi
HUB_2030 = 500        # [U1028]


def costo_individuale(n, picco):
    somma = n * picco
    return somma * (KW_CONTRATTO + KW_MAX) * MESI


def costo_gruppo(n, picco, f, correzione):
    picco_gruppo = n * picco * f
    return picco_gruppo * correzione * (KW_CONTRATTO + KW_MAX) * MESI


def main():
    base = costo_individuale(N_AZIENDE, PICCO_KW)
    print(f"Costo potenza oggi (20 x 400 kW, individuale): {base:,.0f} EUR/anno")
    print("f    | corr | costo gruppo | risparmio  | risp % | fee 25%/hub | fee x 500 hub")
    for corr in (1.00, 1.21):
        for f in (0.50, 0.60, 0.70, 0.80, 0.83):
            g = costo_gruppo(N_AZIENDE, PICCO_KW, f, corr)
            r = max(0.0, base - g)
            print(f"{f:.2f} | {corr:.2f} | {g:12,.0f} | {r:10,.0f} | {100*r/base:5.1f}% |"
                  f" {r*FEE:11,.0f} | {r*FEE*HUB_2030:13,.0f}")
    # soglia: sotto quale f il gruppo risparmia con correzione 1,21
    print(f"Soglia di pareggio con correzione 1,21: f < {1/1.21:.3f}")


if __name__ == "__main__":
    main()

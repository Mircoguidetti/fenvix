#!/usr/bin/env python3
"""U2 - Idea B: recupero deduzioni ingiuste dei retailer per fornitori CPG (a percentuale).

COSA SI CONTA: per un fornitore con 100 M$ di vendite a retailer, quanti soldi di deduzioni
INGIUSTE oggi NON recupera (il risparmio misurabile), e quanto incasserebbe un servizio
che prende una percentuale del recuperato. Due insiemi di dati in conflitto:
- Indagine indipendente CRF 2012 (493 aziende) [U2011]: deduzioni 2% vendite (mediana, chi vende a
  retailer); 3-5% dei $ di deduzioni ingiusti (mediana); 70% degli ingiusti recuperati (mediana).
  Nota: misura gli ingiusti TROVATI, non quelli mai guardati (write-off automatico sotto soglia [U2011]).
- Venditori: 8VC ~10% ingiuste [U2013]; SPS: solo 20-30% contestate, 40% delle contestate vinte [U2014].
Commissione ipotizzata: 25% del recuperato (Glimpse: canone basso + commissione [U2013]; % non pubblica).
"""
VENDITE = 100e6
FEE = 0.25

def scenario(nome, quota_ded, quota_ingiuste, quota_gia_recuperata):
    ded = VENDITE * quota_ded
    ingiuste = ded * quota_ingiuste
    perso = ingiuste * (1 - quota_gia_recuperata)
    print(f"{nome:38s} deduzioni {ded/1e6:5.2f} M$  ingiuste {ingiuste/1e3:7.0f} k$  "
          f"non recuperate {perso/1e3:6.0f} k$  -> fee 25% {perso*FEE/1e3:5.1f} k$/anno")
    return perso

print("Fornitore con 100 M$ di vendite a retailer")
scenario("CRF 2012 mediana (2%,4%,70%)", 0.02, 0.04, 0.70)
scenario("CRF 2012 caso alto (2%,30%,70%)", 0.02, 0.30, 0.70)   # 15% dei rispondenti >30% ingiuste
scenario("Venditori (3%,10%, rec. 25%*40%/10%)", 0.03, 0.10, min(1.0, 0.25*0.40/0.10))
scenario("Venditori prudente (3%,10%,50%)", 0.03, 0.10, 0.50)
scenario("Salute/bellezza CRF (10%,4%,70%)", 0.10, 0.04, 0.70)

# Aggiunta dopo la revisione (rilievo R11): la stessa indagine CRF misura la quota dei $ di deduzioni
# CANCELLATA in automatico senza indagine: la fetta piu' grande (71%) e' "Less than 1%" [U2011:354-365;
# abbinamento etichetta-valore letto da un grafico convertito in testo: probabile, non certo].
# Tetto massimo del "sotto soglia" (anche se fosse tutto ingiusto e tutto recuperabile):
ded = VENDITE * 0.02
for q in (0.01, 0.03):
    print(f"Sotto soglia cancellato {q:.0%} delle deduzioni (2% vendite): {ded*q/1e3:5.0f} k$ -> fee 25% {ded*q*FEE/1e3:4.1f} k$/anno (tetto)")

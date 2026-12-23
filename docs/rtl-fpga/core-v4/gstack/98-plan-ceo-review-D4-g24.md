# Confronto D4, giro 24: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI. Istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `100`), su `dccc06f1`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`; 400 casi con formule sue; il passo 4 alla lettera su 4.000 casi inventati: finisce sempre, ogni caso ha una regola; `otto.py --matrice`.
- NON verificato: compilazioni, 3 copie sull'RTL, lr10 vero, clock e area.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | con un programma per due cicli in volo `scambio_vero.py` allunga il periodo senza dirlo: 424 cicli invece di 719 | si ferma e lo dice; l'adattamento è nei 14 giorni |
| B1 | passo 5: non è detto cosa mettere per l'altra strada | lr10 si compila solo per la strada scelta e si ripetono i suoi numeri |
| B2 | le 17.216 parole valgono per lo scambio; il trasporto ne conta 20.165 (prudente, circa 1 %) | scritto in §2 |

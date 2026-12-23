# Confronto D4, giro 22: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `94`), su `01012fa9`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`; la regola riscritta da zero e confrontata su 600 casi; i passi 1-4 con sei casi nuovi; tutti i rami di §6.
- NON verificato: clock e area, RTL, compilazioni, giorni, ore vere di r7i.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | passo 5: il comando tiene fisso il trasporto stimato (11,25 µs) e moltiplica sempre i passi: con A2 che non toglie dice v4 1,022 invece di 0,778 | dodicesimo numero, il trasporto: con quello i passi non si moltiplicano e le crescite sono 0; in python, awk e `prova_casi.sh` |
| M2 | passo 5: non dice quanti ordini di lr10 si provano, e con gli stessi dati il margine va da 0,985 a 1,004 | tre ordini, vale il più basso |
| B1 | ricompilare lr10 non è gratis: fino a 143 € | scritto, con il sì di Mirco |
| B2 | `xrcv.py` non ha ancora gli ordini nuovi e non stampa ultimo invio e distanza | scritto al passo 3, dentro gli 1,5 giorni |

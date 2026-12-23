# Confronto D4, giro 22: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Istanza di Claude separata, specialisti fatti uno per uno, su `01012fa9`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 1.500 casi con un terzo conto; 5 guasti messi apposta, tutti presi; `dati.txt` ricostruito dalle uscite; 22 misure rifatte uguali; le regole del contratto non sono cambiate.
- NON verificato: compilazioni del Rocket, corse RTL con 2 e 3 copie, gawk.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | rifare la prova di lr10 costa fino a 143 € e 2,5 giorni in più, non solo 9-20 € | scritto al passo 5 |
| B1 | gli strumenti non accettano i numeri di lr10 vero (trasporto fisso, scambio al più 10.000, al più 96 core) | aggiunti trasporto, limite 20.000 e griglia che cresce da sola |

# Sintesi di prova, giro 24: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 1 BASSO. Istanza di Claude nuova, solo file e domanda, su `627f5299`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: raccolta con `aws` finto in una sessione nuova e in un'altra regione; 150 corse a caso dalla macchina a `regola.py`, 0 scartate; orari, costi e tetto; codici d'uscita nel kit AWS.
- NON verificato: AWS, CloudShell e Vivado veri; `lancia.sh` oltre lo user-data solo letto; prove lunghe non rilanciate.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se i rapporti si fermano a metà, il programma decide con i soli 20.000 arrivi, che possono nascondere un percorso: V4 diventa SOTTO | con numeri parziali (riga finale assente, o una ricerca fallita) non decide |
| B1 | come M1 di gstack | corretto |

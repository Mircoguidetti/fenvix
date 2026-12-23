# Sintesi di prova, giro 5: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `071af0f1`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: D4 riscritta da capo e confrontata con `regola.py` su 200.000 casi (con la porta dell'host esclusa, come il programma di allora); circuito costruito con i parametri predefiniti e riletto; 2.359.372 parole di un programma suo; comandi AWS, costi, numeri dei documenti contro i file.
- NON verificato: Vivado e AWS veri; liste intere; `guasti_cl4.py`.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | la console chiama `conto_D4` il conto dei pezzi | ora `conto_pezzi` |
| B2 | `prove4.py`: 4 min nel piano, 358 s nel file | "4-6 min" |

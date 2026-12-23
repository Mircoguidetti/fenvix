# Sintesi di prova, giro 5: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 1 BASSO. Istanza di Claude nuova, specialisti fatti uno per uno, `e4584ddb..071af0f1`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: regola, comandi AWS, 17 casi della macchina finta, 16 della CL, 35 del core, totali risommati; 10 guasti suoi (8 presi, 2 innocui).
- NON verificato: Vivado e AWS veri; liste intere. Diff letto in parte: non letti `stima_yosys.py`, `tempi_yosys.py`, i due banchi in C++, `test_aws_finto.sh` (solo eseguito).

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | `regola.py 160 170 170 150 host` dice "sotto" e chiama "D4 alla lettera" un conto che esclude la porta dell'host; D4 esclude solo il buffer degli `XSEND` | la porta dell'host conta in D4 alla lettera; se è lei a fare la differenza l'esito è "incerto" e decide Mirco |
| B1 | con un decimale 237,4 e 237,5 su 250 danno tutti e due "95,0 %" ed esiti diversi | due decimali |

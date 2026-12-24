# Sintesi di prova, giro 12: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 1 MEDIO, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `3763e9ae`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: macchina di prima e nuova (HR 0 e 1) insieme, ciclo per ciclo, con programmi a caso, agenda, crediti, fermata, freno e reset: 5.500 semi, 1.455 reset, 13,7 milioni di cicli, **0 differenze**; fili larghi con un programma suo; ponte con 3 semi suoi; regola; comandi AWS, `test_macchina.sh` compreso.
- NON verificato: Vivado, 8 × 8 in simulazione, l'adattatore (solo letto), le prove lunghe.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | host più lento: condizione diversa fra piano e programma (119/130/130/118) | come M1 e B1 di 148 |
| B1 | "quattro" fili | corretto |
| B2 | l'eccezione di `r_addr` nel controllo dei fili larghi non era nel piano | scritta in §2 |

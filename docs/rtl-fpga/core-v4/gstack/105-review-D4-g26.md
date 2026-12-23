# Confronto D4, giro 26: gstack `review` completa, `--all-specialists` (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 2 MEDI, 2 BASSI. Istanza di Claude separata, specialisti uno per uno, su `65aa9678`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: 6 guasti messi apposta, tutti visti; 12 righe di `lr10_scambio.txt` rifatte.
- NON verificato: i 4 casi sull'RTL, i calendari B.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | come `104` M1 | giusto: nel programma la B è il massimo fra i due, non la somma; v4 su B 1,06-1,09 |
| M1 | scambio e passi di A e B non sono misurati su quei calendari | dichiarato in §2, A e B STIMATE |
| M2 | manca il limite del banco diviso | §2, e soglia da rifare se VCPL cambia |
| B1 | come `104` M3 | come `104` M3 |
| B2 | 17 cicli contati due volte nella v4 su lr10 | tolti: 133 MHz invece di 134 |

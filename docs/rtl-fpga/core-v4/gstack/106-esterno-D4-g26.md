# Confronto D4, giro 26: revisore esterno (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 3 MEDI, 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `65aa9678`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: simulazione a eventi della B sulle 8 FPGA; ingressi contro le fonti.
- NON verificato: calendari rifatti da zero, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | come `104` M1 | giusto: nel programma la B è il massimo fra i due, non la somma; v4 su B 1,06-1,09 |
| M1 | un percorso lento in un pezzo comune contava contro la v4 | clock della B = il più basso fra core di oggi e pezzi comuni |
| M2 | come `104` M3 | come `104` M3 |
| M3 | obiettivo e banco della rete detti con troppa certezza | §1, §2 e §3 |
| B1 | 134 MHz non è il caso peggiore se il programma si allunga del 7 % | soglia 140 MHz, conto aggiunto (138) |
| B2 | come `104` B3 | 1.680 |

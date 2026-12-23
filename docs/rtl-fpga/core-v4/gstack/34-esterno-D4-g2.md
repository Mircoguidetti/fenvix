# Confronto D4 e ISA 4.1, giro 2: revisore esterno (22/12/2026)

**Esito: NON PULITO.** 0 critici, 2 alti, 2 medi, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `701a377b`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: rapporti rifatti con un programma suo; citazioni aperte; nessuna regola del contratto cambiata.
- NON verificato: RTL non rilanciato; giorni, q, d, clock, area.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | come 32-A1: con la stessa misura il caso leggero dice B e il pesante dice v4 | come 32-A1 |
| A2 ALTO | come 33-M1; in più, per lr10 la FPGA 3 manda 59.054 parole: a 8 per passo il tetto è 1,22 per ogni strada | tetto e soluzione (16 parole per passo e V = 2) in §3 |
| M1 | come 32-M2 | come 32-M2 |
| M2 | a 266-320 core il core di oggi con il buffer `XSEND` di oggi non sta nelle BRAM | scritto in §5; il buffer più piccolo è nel lavoro di B |
| B1, B2 | "al massimo" su 1,25-1,59; definizione di X | corretti |

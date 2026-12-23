# Confronto D4, giro 1: gstack `plan-ceo-review` (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 4 MEDI, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `a5b8bff4`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rieseguiti e uguali; ingressi, costi, giorni e numeri dell'ISA 4.1 uguali alle fonti.
- NON verificato: che la sintesi in corso sia partita; il circuito della terza strada; area, clock, lr10 vero.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | manca la terza strada: il core di oggi può mandare i valori durante il calcolo (`contratti/ISA.md` §2 e §5 non lo vietano); contro quella la v4 vale 1,01-1,08, non 1,25-1,59 | tre strade A, B, C in tutta la carta; raccomandazione rifatta |
| M1 | "meno di 152 BRAM libere" ignora il buffer degli `XSEND` che sparisce | corretto, con i due casi (buffer nelle BRAM o nelle LUT: Yosys lo mette nelle LUT, quindi 20 BRAM per core non lo contengono) |
| M2 | "non più piano" è falso se VCPL cresce | tolto; righe con VCPL + 10 %, e VCPL nella misura |
| M3 | soglia di clock valida solo con lo scambio tutto nascosto | tabella per q e d |
| M4 | per lr10 solo il caso favorevole | righe con 266 core e con A2 che non toglie niente |
| B1-B3 | compilatore con più FPGA, costo della sintesi, caso peggiore in cima | corretti |

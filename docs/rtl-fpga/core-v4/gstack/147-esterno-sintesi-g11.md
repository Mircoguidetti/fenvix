# Sintesi di prova, giro 11: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 3 BASSI. Istanza di Claude nuova, solo file e domanda, su `d588ba8a`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: CL vecchia e nuova intere con lo stesso flusso (720 corse, tutto uguale); fili larghi con un attraversamento suo; attributi e costrutti contro le guide di Vivado; ponte; regola; comandi AWS.
- NON verificato: Vivado, 8 × 8, agenda e fermata nel suo confronto.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | il reset nuovo arriva anche ai registri per core di raccolta e consegna, il piano non lo dice | scritto |
| B2 | commento di `fnx4_macchina.sv` falso alla lettera | corretto |
| B3 | difetto di prima: dopo una corsa con zero passi di raccolta, un altro programma caricato senza reset può far partire la raccolta a motore fermo | scritto in `PROGETTO-core-v4.md` §5, si corregge con il prossimo cambio del core |

Sospetto tolto: una funzione usata prima della sua dichiarazione (`riga_di`) ora sta prima.

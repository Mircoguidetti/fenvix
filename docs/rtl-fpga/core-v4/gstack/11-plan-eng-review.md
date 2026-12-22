# Progetto del core v4, giro 5: gstack `plan-eng-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 7 BASSI. Skill gstack 1.113.1.0 completa, fatta da un'istanza di Claude separata.
Questo file riassume il suo rapporto: voti, prove e correzioni sono le sue. Oggetto: `PROGETTO-core-v4.md` a `e8f31180`.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il progetto contro il contratto e contro il codice, riga per riga; i conti (18 g, 10 g, 88 BRAM36, −200, +61, 13 g); i
  rilievi del giro 4 (tutti corretti, uno solo a metà: B1).
- NON verificato: area, frequenza, giorni, shell; i numeri presi dai rapporti 05 e 08; le corse intere.

## Rilievi (tutti BASSI) e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | "porta dell'host alla fine di ogni programma" è falso: 215 programmi di 5 prove hanno `letture_n1` = 0 in `prove4.json` | aggiunta la lettura intera a quelle prove |
| B2 | i registri non dicono DP | DP è nel registro 20; non si confronta, perché non cambia i valori |
| B3 | "nessun conto cambia" con DT è falso: picco della coda 5, 6, 7 e scambio 37, 39, 41 con DT = 1, 2, 3 | frase corretta |
| B4 | per V = 2 manca lo scolo: con un lotto di stato in più di quelli attesi `fnx4_passo` non si ferma in 5.000 cicli | scritto in §2.6 |
| B5 | con più voci di agenda che cicli del periodo ci sono pause sempre (48 voci, VCPL 40: 100 pause in 100 Vcycle) | scritto in §2.7 e §3 |
| B6 | Cp oltre il core si rifiuta solo se il posto è usato; un core senza memoria si rifiutava anche se il programma non la usa | frase corretta; il secondo ora si accetta |
| B7 | due frasi vecchie (r. 8-9 "non esiste un core v4"; r. 54, il passo non tiene il numero di corsa) | corrette |

Sezioni della skill: portata accettata; nessun blocco possibile con il credito preso al primo `XSEND`; nessun guasto silenzioso senza prova né
errore. Revisore esterno: rapporto 12.

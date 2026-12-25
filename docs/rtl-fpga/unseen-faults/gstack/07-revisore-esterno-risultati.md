# Revisore esterno sui risultati, giro 4 (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file e la domanda "prova a dimostrare che il documento dice qualcosa di falso". Commit fe28c0fb. **Esito: PULITO, 0 critici, 0 alti, 3 medi, 5 bassi.** Tutti corretti.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | lr10 provato con il programma prima delle correzioni | come in `06` |
| MEDIO | "17 su 18" e "96 su 97" contano guasti guardati mentre si sceglievano gli stati | scritto accanto a tutti e due |
| MEDIO | "senza risposta da un risolutore: 0" era falso: il primo non ha finito su 23 + 7, tutti visti dagli stati | scritto |
| BASSO | due insiemi diversi chiamati "le prove di prima" | come in `06` |
| BASSO | "175 su 181" aveva nel repository un solo risolutore | aggiunto il primo (`training-effect-1.txt`): stessi 18 guasti senza effetto |
| BASSO | "in 16 spesso" senza misura salvata | come in `06` |
| BASSO | registri di lr10 non confrontati | come in `06` |
| BASSO | "due file da cambiare" | come in `06` |

Le quattro serie in più sui 41 guasti dell'esame le hanno passate tutti e due i revisori, ognuno per conto suo: stessi 3 guasti visti (12-28, 13-21, 14-3) nei due file. Nel suo riassunto il revisore esterno ne ha scritto 1: vale quello che c'è nei file (`results/exam-old-tests-more.txt`).

Rifatto da capo, uguale: tutti i conti con un programma suo, i 20.000 stati sull'esame, quattro risposte dei risolutori, tre corse dal reset. Controllato nella storia di git e di GitHub che modo e numero di stati erano salvati prima dell'elenco dell'esame; che nessuno li abbia guardati senza salvarli la storia non può dirlo.

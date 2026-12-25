# Revisore esterno su risultati e script, giro 5 (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file, i log di GitHub e la domanda "è vero quello che dice RISULTATI.md?". Riassunto. **Esito: PULITO, 0 critici, 0 alti, 4 medi, 2 bassi.** Corretti tutti.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| MEDIO | negli stati a caso le memorie non sono a caso: dopo il primo ciclo lo 0,16% delle parole è diverso da zero, alla fine della serie da 300 cicli il 7,7% | scritto, anche fra i limiti |
| MEDIO | il testo tace che `mt-mm_32` fa sembrare Verilator più lento, cioè favorisce noi (8 coppie su 8) | scritto, con il conto 5,5 / 1,06 = 5,2 |
| MEDIO | la prima riga dice "non cambia" anche con 4 thread, dove lo scarto è 18,8% | separati |
| MEDIO | 79 guasti su 112 non è il numero che vale per lr10: con le sole prove fatte su lr10 sono 62 | scritto e contato da `count_faults.py`; in più si fa su lr10 anche la serie da 300 cicli |
| BASSO | dei "3 guasti visti solo da un programma" uno lo vede anche una serie in più | scritto |
| BASSO | 0,06 non è una misura | corretto, STIMATO |

Ha rifatto con un programma suo il confronto delle tracce del 3x3 (83.331 cicli per 40 segnali e 83.479 per 43 uscite: 0 differenze) e tutti i conti di velocità e guasti.

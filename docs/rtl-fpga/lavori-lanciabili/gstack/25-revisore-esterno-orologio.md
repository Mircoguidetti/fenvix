# Revisore esterno, giro 1: orologio innestato (25/12/2026)

Riassunto di chi ha scritto il documento, non il testo del revisore. Revisore nuovo, un'altra istanza di Claude, con solo i file e la domanda. **Esito: non pulito, 0 critici, 3 alti, 8 medi, 1 basso.** La decisione (due lavori possono partire) regge. Le correzioni sono in `../CONTROLLO-25-12-orologio.md`; **nessuno le ha rilette**.

| Grado | Rilievo |
| --- | --- |
| ALTO | `circuit_faults.py` e `moved.py` lanciano programmi figli che tornano alla forma vecchia: la prova 2 passerebbe senza provare la forma nuova |
| ALTO | "l'AFI vuole un progetto cifrato" non è verificato per F2, e le fonti si contraddicono |
| ALTO | la prova dell'allarme passa anche con un allarme morto, perché la macchina si spegne da sola dopo 15 minuti |
| MEDIO | `pauses` nella forma nuova è giusto ma non vede più due guasti |
| MEDIO | `l-agenda`, `l-long` e `l-period` non si possono rifare senza riscriverli |
| MEDIO | far scattare l'allarme a mano prova l'azione, non la misura |
| MEDIO | la prova del caricatore non diceva forma, parole, giri |
| MEDIO | dopo l'innesto dei 324 core la forma delle code non ha un valore di serie |
| MEDIO | nessuno installa il driver XDMA |
| MEDIO | "la sintesi a 324 core aspetta solo l'innesto" contraddice la tabella di marcia |
| MEDIO | Rocky 8.10 non si prova qui: serve una corsa breve su GitHub |
| BASSO | le prove da rifare prima dell'innesto saltavano la 3 e la 5 |

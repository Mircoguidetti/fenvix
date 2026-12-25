# Revisore esterno sul codice, giro 1 (24/12/2026)

Un'altra istanza di Claude, nuova: solo i file e la domanda. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 3 medi, 4 bassi.** Tutti corretti.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| MEDIO 1 | `check_faults.sh`: lo stesso rilievo ALTO di gstack | 1 guasto su 2 mai provato, uscita 0 | come sopra |
| MEDIO 2 | con l'ingresso di reset basso il chip rientra in reset da solo, perché anche i registri che contano i tre cicli diventano casuali | fuori dal reset 39 cicli su 60 e 155 su 300 | quei registri (`_catcher/`) messi a 1 |
| MEDIO 3 | `choose_size.sh`: una corsa finita con "Test failed" vale come "core poco occupati" | chip finto: sceglie la misura dopo, uscita 0 | si ferma |
| BASSO 1 | impronte perse in una pipe | uscita 0 | come sopra |
| BASSO 2 | `speed.sh`: senza la riga `prints` il controllo della memoria passa sempre | provato | `--check` all'inizio |
| BASSO 3 | impronte del 3x3 | come gstack | come sopra |
| BASSO 4 | `moved.py` conta 132 registri che nel chip non ci sono | 9.121 invece di 9.003 | esclusi |

Provati senza riuscire a romperli: `bus_fingerprint.py` (sette tracce rotte), programma con un risultato atteso sbagliato, versione con rapporto uguale alla normale fino alla fine, parola mai letta, regola della velocità.

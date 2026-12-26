# Revisore esterno, giro 1 sul codice (e sul piano corretto): 25/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. Contano solo i rilievi provati. **Esito: 0 critici, 5 alti, 2 medi, 0 bassi. Non pulito.** Nessun programma con un valore sbagliato.

| Voto | Rilievo | Prova del revisore | Che cosa ho fatto |
| --- | --- | --- | --- |
| ALTO | `cycles` è falso quando il credito non basta: il codice non taglia il lotto e non allunga il ciclo | seme 14, X = 1.000: 86 promessi, 363 misurati; seme 19: 23 contro 59,7; pause in 28 casi su 28 | il ciclo si allunga quanto serve, scelto fra Q = 2, 3 e 4; M2 non salta più nessun caso |
| ALTO | `exchange_tolerated` non conta il credito | falso in 2 programmi su 269 | conta anche quello. La prova chiede zero pause a quel numero e almeno una a quel numero più uno, in tutti i programmi |
| ALTO | rifiuta chip che con meno lotti passano | 15 su 200 rifiutati con 7 livelli, tutti buoni con 1 | si riprova con 3 e con 1, e il ciclo si allunga se serve |
| ALTO | cade (`KeyError`) con memorie già piene, corsia, più FPGA e letture anticipate insieme | 14 cadute; nessun circuito delle prove aveva memorie già piene | corretto da fuori; un circuito su 7 con memorie le ha già piene, e la situazione è obbligatoria |
| ALTO | nessuna prova guarda `guaranteed`, `exchange_bound` e il lavoro di troppo | tre guasti suoi sfuggiti a tutte le prove | confrontati in M1 e M4; 7 guasti nuovi |
| MEDIO | rifiuta programmi con molte uscite e poco calcolo | 64 registri da 64 bit: rifiutato, il compilatore della corsia lo fa in 35 cicli | il ciclo si allunga |
| MEDIO | `run_chip.py` non regge le letture anticipate, il piano diceva di sì | semi 8 e 24 | rifiuto con un messaggio, piano corretto; lr10 ne ha 0 (MISURATO, `early_reads` del rapporto) |

Sospetti non provati, che ho guardato: `finish` che toglie il seme quando mancano registri (ora si riprova con meno livelli); registri sulle porte fissi a 2 nel conto dello scambio (ora è un'opzione, `ports`, provata sul circuito con 1 e 2); `faults.py` che conta come visto anche un errore che non c'entra (stampa il messaggio, li ho letti uno per uno).

Controllato e giusto: 130 circuiti a caso, 104 programmi con memorie già piene, 110 programmi "garantiti" su 110 senza pause sul circuito vero, il ciclo con un banco che risponde mai superato in 269 programmi.

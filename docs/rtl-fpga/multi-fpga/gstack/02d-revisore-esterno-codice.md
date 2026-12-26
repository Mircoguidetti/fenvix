# Revisore esterno, giro 3 sul codice e sulla prova di lr10: 25/12/2026

Un'altra istanza di Claude, nuova: solo i file e la domanda. **Esito: "pulito", 0 critici, 0 alti, 5 medi, 1 basso.** Nessun programma sbagliato e nessun numero falso nel rapporto.

| Voto | Rilievo | Che cosa ho fatto |
| --- | --- | --- |
| MEDIO | la cartella di lavoro guarda il file di opzioni di KaHyPar nominato da una variabile che il compilatore non legge | guarda il file che KaHyPar carica davvero (`dividi.INI`, `dividi_fpga.INI`) |
| MEDIO | se la ricerca veloce della corsia si ferma (per esempio per la memoria), si usa quella lenta senza dirlo, e il risultato resta nella cartella | è un errore, con il messaggio; prova in `rules` |
| MEDIO | la regola 2 della prova di lr10 passerebbe per caso circa una volta su due | regola cambiata prima di vedere i risultati: si sceglie su 3 semi e si conferma su 3 nuovi (`03`) |
| MEDIO | la prova `files` non cambia stadi, core, stato da tenere e divisione nella stessa cartella | li cambia tutti, con 4 guasti nuovi |
| MEDIO | nessuna prova vede un programma con la corsia chiamato "garantito" | confronto in `random`, e un guasto |
| BASSO | un file `placed*.pkl` rovinato da fuori dà un errore incomprensibile | errore con un messaggio |

Controllato da lui e giusto: 110 programmi suoi su 1-8 FPGA (con e senza corsia, memorie già piene, letture anticipate), 120 programmi "garantiti" sul circuito vero con ingressi fermi e a flusso, 29 compilazioni in una cartella sola uguali a quelle in cartelle nuove.

Un suo sospetto: `github/lr10.sh` stampa l'impronta della divisione ma non la confronta. Il confronto lo faccio io leggendo i risultati, ed è scritto in quelli.

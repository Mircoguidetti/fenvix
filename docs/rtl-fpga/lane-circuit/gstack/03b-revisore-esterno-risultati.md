# Revisore esterno sui risultati (26/12/2026)

Un altro Claude, nuovo, solo file e domanda: "le frasi di `RISULTATI.md` sono vere, e sostenute dai file che citano?". Esito: **0 critici, 1 alto, 4 medi, 6 bassi. Nessun valore sbagliato nel circuito.** Ogni rilievo ricontrollato da chi scrive prima di correggere: tutti giusti.

| # | Voto | Rilievo | Correzione |
| --- | --- | --- | --- |
| 1 | ALTO | "Il più lento è ancora il core" è smentito da `clock-yosys.txt`: i percorsi vecchi della macchina 3 × 2 sono 7,81 / 10,51 / 13,21, per il nodo della rete. Con 18 colonne il nodo da solo fa 5,01 / 6,71 / 8,41, misurato dal revisore e, uguale, dal lavoro sui 250 MHz | frase e tabella corrette; scritto che il nodo nuovo va messo prima della sintesi |
| 2 | MEDIO | 2.046 cicli valgono solo con lo scambio entro 1.992 cicli; qui è 2.240 | 2.142 con lo scambio di 2.700; 2.046 con la sua condizione |
| 3 | MEDIO | 5,8 volte senza dire che il viaggio è stimato, né che con un banco che risponde a ogni ciclo i cicli sono 6.402 (1,96 volte) | scritto in breve, al §1 e al §6 |
| 4 | MEDIO | non detto che cosa fa lr10 nella prova: registri a caso, memorie a zero, nessun programma. 12.634 registri e memorie non confrontati | scritto, con i registri e le memorie che cambiano |
| 5 | MEDIO | `gstack/03` tace 23 guasti di `run_faults.py` e `fault_in_real_file.py` | aggiunti |
| 6 | BASSO | il comando salvato in `lr10-chip.txt` non ha `--held`, e manca il nome del programma | corretti, con l'impronta |
| 7 | BASSO | 29 dei 200 programmi di T3 e 11 dei 40 di T5 non hanno la corsia | scritto |
| 8 | BASSO | due dei cambi "senza effetto" erano guasti sfuggiti | scritto |
| 9 | BASSO | "due conti indipendenti": tutti e due con Yosys | corretto |
| 10 | BASSO | spazio contato con 16.384 parole per core, lr10 ne vuole 32.768 in un core su 4 | scritto |
| 11 | BASSO | T0 chiede anche le prove di `f2-exchange-prep` e di `4odp16`, che non sono su GitHub | scritto che cosa è stato fatto |

**Ricontrollato dal revisore e giusto:** cicli, volte e MHz; registri, memorie ed effetti di lr10; 1.579 casi e 119 guasti contati di nuovo, ognuno visto per una differenza vera; `same_net.py` rifatto; `compiled5.py` cade se il viaggio si allunga; posto e clock ricalcolati.
**Non controllato:** la corsa intera di lr10 e le prove complete non sono state rifatte; niente in Vivado.

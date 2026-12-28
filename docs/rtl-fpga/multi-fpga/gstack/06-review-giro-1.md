# gstack `review` completa, giro 1, su tutta la cartella `lab/rtl-fpga/multi-fpga/`: 28/12/2026

Skill `review` con `--all-specialists`. Letta tutta la cartella com'era sul ramo comune (`cb017864`), non solo le ultime modifiche: è la revisione che mancava. **Nessun programma sbagliato trovato.**

**Cosa ha verificato / cosa NON ha verificato.** Qui ci sono i rilievi che hanno portato a una modifica, con la modifica (commit `15ac520b`). Il voto dato a ognuno non è stato conservato, quindi non c'è la tabella dei conteggi: i rilievi della seconda lettura, con i voti, sono in `07`.

| Rilievo | Che cosa ho fatto |
| --- | --- |
| Un chip è rifiutato per i registri di **un core solo**, mentre gli altri sono quasi vuoti. `registri4.py` ha due rimedi (spedire più tardi, spostare istruzioni in un core vicino) e `compile_multi.finish` chiamava solo il primo | `remedies.py`: il secondo rimedio, e altre disposizioni, **solo quando il compilatore starebbe per dire no** |
| `fast_multi` accetta il programma di una compilazione con il file dei dati o della corsia di un'altra | controlla le impronte scritte nel programma |
| `guaranteed` poteva essere vero anche quando i lotti d'ingresso non hanno il tempo di essere consegnati | il tempo di consegna entra nel conto |
| Due compilazioni nella stessa cartella di lavoro si mescolano i file | cartella temporanea per la prima parte; una parte che non è quella scritta si rifà |
| `run_chip.py` ignora i contenuti iniziali delle memorie | rifiuta con il motivo |
| Un chip vuoto finisce in un errore di Python | rifiutato a parole |

Prove nuove nate da qui: `remedies`, `spoiled_files`, e le impronte di 2.000 chip (`fingerprints.txt`), fissate **prima** di toccare il codice.
**Dopo:** 1.799 programmi su 1.799 identici, byte per byte; 50 chip prima rifiutati ora hanno un programma, controllato contro l'interprete.

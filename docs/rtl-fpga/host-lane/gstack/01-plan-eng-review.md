# Piano, giro 1: gstack `plan-eng-review` (commit 0ac75129)
Riassunto fedele del rapporto. **Esito: NON PULITO.** 0 critici, 1 alto, 2 medi, 3 bassi. Eseguiti: `loader5` con misure cambiate, i cambi a caso di `loader.py`, le misure delle strutture. Il revisore ha applicato a mano i criteri della skill e ne ha letto solo in parte il file delle sezioni; niente diagrammi né registro.
1. **ALTO.** La prova 4 "senza lunghezze a zero deve fallire" non può fallire: `program()` dà sempre un reset, che azzera le lunghezze (`fnx5_lane.sv:113`). Corretto: corsia vecchia scritta dalla porta dopo il reset.
2. **MEDIO.** Pc deve essere uguale a quello del documento, non solo abbastanza grande. Corretto.
3. **MEDIO.** Errore del file `.fnxc.bin` mancante non detto; 8 dei 6.000 documenti rotti di `loader.py` diventano `isa` 5. Corretto: prima i campi, poi il file.
4. **BASSO.** Dove restano le parole della corsia fra `lane()` e `program()`. Corretto.
5. **BASSO.** `loader.py` ha una copia della struttura di `recorder.c`. Corretto.
6. **BASSO.** `XSEND` della corsia da ordinare per ciclo. Corretto.

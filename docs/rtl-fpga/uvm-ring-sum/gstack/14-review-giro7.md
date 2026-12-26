# gstack `review` completa, giro 7: c43e9999..4ec7947d (ultime correzioni e risultati)
Riassunto fedele del rapporto (in inglese). **Esito: PULITO.** 0 critici, 0 alti, 5 medi, 2 bassi.
Passi della skill non fatti: registro e controllo automatico (non installati), Codex (assente). La lista `cross-cutting` l'ha applicata il revisore stesso.

1. **MEDIO.** Puntatori vecchi ancora scusati: su un bus molto usato due fermate valgono 50-60 risposte, quindi n cade fra 65 e 79. Prova: un errore 11, poi traffico buono: persi 348, 347 e 348 di 400.
2. **MEDIO.** Lo sbaglio apposta `one_pointer` tolto da `sum_mutants.sh` senza dirlo; rimesso nel lettore, la batteria non lo trovava.
3. **MEDIO.** Foglio §4: le memorie non si confrontano a ogni ciclo, ma ogni 1.000 dopo l'inizio.
4. **MEDIO.** Foglio §4: l'anello pieno non c'è in tutte le prove.
5. **MEDIO.** Foglio §6: con il rapporto 1,92 e la somma viene 3,994 e 3,969, non detto.
6. **BASSO.** `taps_test` non era con il lettore finale. Rifatto dal revisore: uguale.
7. **BASSO.** Il titolo diceva "nessuno perso" senza i 1.089 nei messaggi vietati lunghi.

**Confermati:** tutti gli altri numeri del foglio, `cost4.py`, `cost4.sh`, `check_sum.py`; nessun falso allarme in 4.000 storie e 8 corse nuove.
**Non guardato:** corse vere con UVM, 5×5, tempi, le 19 prove con lo sbaglio, le corse da 3 milioni.

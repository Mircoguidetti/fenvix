# Piano, giro 1: gstack `plan-eng-review` (commit 56f67cf12)
Riassunto fedele del rapporto. **Esito: PULITO.** 0 critici, 0 alti, 2 medi, 2 bassi. Saltati: telemetria, Codex, ricerca web, salvataggi della skill. Nessuna compilazione di lr10 eseguita.
1. **MEDIO.** B4 dura 6.201 s, ma `run.sh` si ferma a 3.600 s, e una risposta può durare 80 s contro un limite di 60. Corretto.
2. **MEDIO.** `run_v4.cpp` tiene le uscite in 64 bit; `PkTop` ha `hr_head` da 96. Provato con un programmino: esce `3333` invece di `1111`. Corretto.
3. **BASSO.** Su lr10 senza pacchetti le letture anticipate sono 0 in tutti i 60 programmi: `early_reads.py` di oggi lo tratta da errore. Corretto.
4. **BASSO.** §7: `--limits` stampa 2.680, il piano diceva 2.681. Corretto.

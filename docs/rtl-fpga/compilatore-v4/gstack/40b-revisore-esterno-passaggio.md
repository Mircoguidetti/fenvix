# Revisione esterna: a71b540d..b16612bb

**PULITO.** CRITICO 0, ALTO 0, MEDIO 0, BASSO 2. Nessuna riga cambiata di PASSAGGIO.md porta a un lavoro sbagliato.

## BASSO
**B1. Con costo 0 la prova `cuts` arriva a K = 6, non a 7.** `RISULTATI-lotti-invii.md`, "Rilettura finale", parla del costo 0 e dice "Ora K arriva a 7".
- Causa: i semi con costo 0 e K = 7 (`s % 20 == 13` e `s // 10 % 3 == 2`) sono proprio quelli con `s % 6 == 5`, che subito dopo rimette un costo maggiore di 0.
- Prova, contata sui 3.000 semi: K con costo 0 = 5 in 63 casi, 6 in 61, 7 in nessuno. I 14 casi "più di 4" hanno tutti 5 gruppi esatti. Con `min(most, 5)` o `min(most, 6)` in `cut_long` la prova dà ancora 0 sbagliati su 3.000.
- Il codice è giusto: ho forzato K = 7 e costo 0 su 1.500 casi, 0 sbagliati. Con costo maggiore di 0 K arriva davvero a 7, e i limiti a 5 e a 6 vengono presi (10 e 4 sbagliati).
- Correzione: scrivere "K fino a 6 con costo 0, fino a 7 con costo", oppure non cambiare il costo in quei semi e aggiungere casi che chiedono 6 e 7 gruppi.

**B2. PASSAGGIO.md §6, GitHub Actions: il permesso è vero, ma il file citato non lo dice.** `PIANO-compilatore-v4.md` §4 (riga 102) dice solo "regola del 24/12 ... anche sulle macchine gratuite": niente sì di Mirco, niente "senza chiedere", niente "vale più di CLAUDE.md".
- Chi controlla la fonte trova `CLAUDE.md` righe 32 e 36, che dicono il contrario, e può fermarsi a chiedere.
- Il testo giusto è in `lavori-lanciabili/CONTROLLO-25-12-memorie.md` riga 124 (regola 4 di Mirco, "prevale su quello che CLAUDE.md dice"). Basta citare quello.

## Controllato e giusto
- **Prova `cuts` rifatta:** 3.000 su 3.000, stessi numeri del log e dei RISULTATI (308, 128 su 894, 66, 140, 14). Il limite a 4 con costo 0, che prima passava, ora dà 14 sbagliati: questa frase è vera. L4 del piano: 2 casi su 40, gruppi e tagli più tardi con costo 0, giusto.
- **8 FPGA fisse:** rifatto con grafi piccoli. Con 2 FPGA `IndexError`; con il solo `scambio.F = 2` ancora `IndexError`; cambiati tutti e due gira (134, come con 8). `L = 14`, `QUOTA_LISTA` e le righe 8-9 di `tutto.sh`: giusti, `lista.cpp` si compila.
- **Innesto A:** gli 8 file sono quelli di `2-compiler.patch` in questa cartella (la modifica tocca anche `fase2` e `fase3`).
- **Al più 16 parole per lotto:** ISA §9 e PROGETTO §4 lo dicono, `scambio.entrate` non lo fa. Ingressi dall'host con `XRCV`: `chip4.py` lo fa.
- **Limiti:** `NCON` 4.096 in `carica4.py`, nessun controllo nel compilatore; 252 e 250, con il tetto a 250 in `scambio.py`.
- **`lane-compiler`:** nessuna prova legge `sources.txt`; `sources.py check` dà 9 file nostri cambiati; le impronte le rifà l'innesto A.
- Sintesi fatta e core v4 scelto (`works.csv`, S1 e S2). `installa-rocket.sh` esiste. Voti dei rapporti 39 e 39b riportati giusti.
- **Segreti:** cercati chiavi, token, password, email e indirizzi IP nelle righe aggiunte: niente.

## Non controllato
Le altre parti di `test_batches.py` (guasti compresi: solo letto il log), `prove.py`, le corse su GitHub Actions, l'installazione del Rocket, la regola del 24/12 nella sua fonte fuori dal repository.

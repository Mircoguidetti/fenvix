# gstack `review` sulle correzioni di `lr10-v4-run` (26/12/2026)

**Esito: non pulito. 0 critici, 1 alto, 3 medi, 3 bassi.** I due rilievi gravi del primo giro (`run_lr10.sh`) sono corretti davvero. L'alto è nuovo, portato dalla correzione di B3: il lavoro `random`, già scritto in `run.txt`, finisce sempre in errore.

**Come:** gstack `review` (`SKILL.md`, `preamble.md`, `review-army.md`, `cross-cutting.md`) a mano sul commit `3efe7d08` e sui file interi. Saltati: avvio, telemetria, rete, domande, altri agenti, seconda voce, registri. Allentamenti di controlli (gate edits): nessuno.
**Prove:** in `/tmp/rev3g`. Per gli script ho usato un finto `run_v4` che ricopia la corsa giusta del 6 core. lr10: solo 600 cicli, per la velocità.

## ALTO
**A1. `check_random.py:127-142`: 4 circuiti dei 1.000 del lavoro `random` danno un falso errore, quindi il lavoro esce sempre con 1.** La prova cambia il registro della condizione o dell'indirizzo di una scrittura, ma altre scritture dello stesso core usano lo stesso registro. Una di quelle ferma il motore per prima, con un'altra parola. Il motore è giusto, la prova no.
- Prova: `check_random.py --count 1 --from 2002`: `a write to a word of no memory: it stopped with "FPGA 0 core 0 cycle 79: writes a word of no memory, 45"`, `1 wrong`. Uguale per 2765 e 2938; nel 2728 si rompe "an address outside the memory". Rifatte le sole fermate su tutti i circuiti 2000-2999: 5 programmi sbagliati, in 4 circuiti. Su 0-299: nessuno, per questo qui non si vede.
- Correzione, nei primi due casi: togliere le altre scritture di quel core, `alone = (q[:, 1] != N['LST']) | (q[:, 7] // W != q[i, 7] // W) | (np.arange(len(q)) == i)`, da aggiungere con `&` al filtro. Provata su una copia: 1.000 circuiti, 0 sbagliati, 877 + 877 + 767 fermate.

## MEDIO
**M1. `build_3x3.sh:9`: M3 del primo giro è corretto a metà.** L'impronta del compilatore guarda solo i `.py` dentro `lab/rtl-fpga`. Restano fuori `lane-compiler/schedule.cpp` (l'ordine delle istruzioni), `docs/rtl-fpga/corsia-v4/prova/corsia_isa.py` (caricato dal compilatore) e le opzioni scritte nello stesso script.
- Prova, su una copia: `#error` in `schedule.cpp`, poi `--exchange 5000`, poi una riga in più in `corsia_isa.py`: tutte e tre le volte non ricompila, stesse impronte `.run`, uscita 0. Con una riga in più in `lane.py` ricompila. Vale nel container, non su GitHub.
- Correzione: compilare sempre, o mettere nell'impronta tutti i file di `lab/rtl-fpga` e `docs/rtl-fpga` che non sono risultati, e `build_3x3.sh`.

**M2. `windows_lr10.sh:7-8`: la corsa fino a CYCLE si fa due volte, senza limite di tempo.** `run_lr10.sh` la fa, poi `windows.sh` ricomincia da 0.
- Prova, con CYCLE 40000, tratti chiesti al motore: `0-20000, 20000-40000, 40000-40100`, poi di nuovo `0-40000, 40000-40030, 40030-40050`.
- Conto per la corsia, CYCLE 300.000: preparazione 73 minuti (primo giro), due corse a 52 cicli al secondo (MISURATO qui, macchina occupata) 192, tre finestre da 30 cicli a 2-3 minuti l'uno, due insieme, 90-135. Totale 355-400, il limite è 355. Le finestre scrivono solo alla fine: quelle interrotte si perdono. Con una corsa sola: 259-304.
- Correzione: far partire `windows.sh` dallo stato salvato da `run_lr10.sh`. Fino ad allora, punti nella prima metà.

**M3. `compare_logs.py`: dice EQUAL anche senza due corse intere, e non guarda di quale programma sono.**
- Due prove corte da 30.000 cicli, senza `--first`: `EQUAL marks: 4 lines, the last one of 30000 cycles`, uscita 0. Doveva dire "there is no whole run in both".
- Con `--first`, un log di `words-1 seed 1` e uno di `ops-2 seed 3`, con impronte `.run` diverse: EQUAL. Il piano (§5) vuole lo stesso programma in P3, P3b, P4 e P5. Anche lo stesso log dato due volte: EQUAL.
- `windows_lr10.sh` accetta CYCLE 45000, ma `--first` si ferma a 39.999: lo stato di partenza non è confrontato con P3.
- Correzione: senza `--first` chiedere `THE WHOLE RUN IS RIGHT` nei due log; con `--first` chiedere la stessa impronta di `KIND.run`; CYCLE solo multipli di 10.000.

## BASSO
- **B1. `run_lr10.sh:20`: se finisce il tempo le impronte dei registri si perdono.** Prova: fermata a 60.000 cicli, scrive `NOT FINISHED` e nessuna riga `marks`. Il primo giro (M1) le chiedeva. Correzione: `mark_blocks.py` prima di uscire. Con le velocità misurate non dovrebbe succedere.
- **B2. `run_lr10.sh:29`: una prova corta più lunga del test passa anche se il test non finisce.** `LIMIT_CYCLES=90000`, chip bloccato dal ciclo 80.200: `A TRIAL`, uscita 0. Correzione: se il limite supera `cycles` di `expected.txt`, senza fine del test uscire con 1.
- **B3. B4 del primo giro non è rifatto, ma `PIANO.md` §7 dice "corretti tutti".** `short.none.txt` è delle 08:01 e `short.lane.txt` delle 08:13; `run_v4` è delle 09:03. `test_run_lr10.sh` ha ripassato solo il programma senza corsia. Correzione: rifare `check_3x3.sh`, o citare solo i risultati di GitHub.

## Corretti davvero (primo giro)
- **`02` C1 e A1, `02b` A1 e M1:** chip bloccato, `DIFFERENT: test_done never comes`, uscita 1; rilanciato, ancora 1; corsa giusta 0. Programma cambiato: rifiutato (log di `test_run_lr10.sh` dell'autore, letto).
- **`02` M2:** i comandi ci sono. **M4:** i cicli vengono dal file delle impronte. **B1, B2, B3:** corretti, ma B3 ha portato A1.
- **`02` M5:** `chip_window.py` gira sul 6 core con la corsia: uguale in 7 secondi. Con un bit cambiato nello stato di partenza, o in quello finale: `DIFFERENT`, uscita 1.
- **`first_lr10.sh none` su lr10** (log dell'autore, letto): riga cambiata e 3 bit visti. Programma host ancora in corso, circa 2 minuti ogni 1.000 cicli.

**Non verificato:** memoria e tempo di `chip_window.py` e `delays.py` su lr10; il workflow su GitHub; `first_lr10.sh lane`; se 3 processi di compilazione bastano di memoria per `none` (`multi-fpga/github/lr10.sh` ne usa 2).

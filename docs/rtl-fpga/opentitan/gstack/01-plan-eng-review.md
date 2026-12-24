# Revisione tecnica di `../PIANO.md` (gstack `plan-eng-review`, 24/12/2026)

Esito: **NON PULITO**. 0 critici, 4 alti, 6 medi, 2 bassi.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo i file:** piano, `lab/rtl-fpga/opentitan/*`, tabella di marcia, `PROVA-300-CHIP.md`, `vcs_public.*`, traduttore `front/`, sorgenti di OpenTitan al commit `9f20940d` (solo letti), registro della traduzione `/home/claude/ot/tr3.log`.
- **Verificato con un comando:** i cicli al secondo dei 26 test; 12 test su 26 con `chip_sw_base_vseq`; 178 blocchi con Verilator in `sw/device/tests/BUILD`; `full.py` che non finisce se Verilator fallisce (con un traduttore finto).
- **NON verificato:** la compilazione dei programmi e del chip con Verilator; se la rete lascia scaricare gli strumenti di OpenTitan; quanto rallentano traccia e RVFI; le pagine web del rapporto VCS (non riaperte); i tempi 25-30 s e la doppia esecuzione di `prepare.sh`, visti solo nei registri. Nessuna traduzione rifatta: la memoria non basta.
- **Skill:** letta da una copia, seguita a mano. Saltati avvio, telemetria, domande e voce esterna, come chiesto. Il revisore esterno resta da fare.

## Rilievi

### A1. ALTO: la traduzione intera si è fermata per memoria, e il file con l'ordine dei processi non si è aperto
- **Dove:** §2, "il file con l'ordine dei processi (2,6 GB) si apre" e "@END@".
- **Prova:** `tr3.log`: `loaded 347`, `clocks (...) 528`, `6.844044 GB`, poi `json/__init__.py ... loads` → `MemoryError`, `13.475724 GB`. `tree.load` apre solo l'albero `active`. L'albero `sched` lo apre `Schedule` (`schedule.py` r. 37), una volta sola, e lì è finita la memoria (tetto dello script: 13 GiB). Il processo non gira più.
- **Testo nuovo:** "**Traduzione intera, con quell'istruzione neutralizzata** (`full.py`): i segnali da fuori che fanno partire qualcosa sono 5 (clock principale, clock e selezione della porta SPI, reset, ricezione UART) e si trovano in 3 minuti, con 6,8 GB. Poi si ferma: il file con l'ordine dei processi (2,6 GB) non si apre entro 13 GiB di memoria (`MemoryError`, MISURATO). Quanta ne serve, e se dopo il chip si traduce, non si sa ancora."

### A2. ALTO: il chip che traduciamo non può caricare né finire i due programmi
- **Dove:** §7, O2: "chip intero uguale a Verilator sui due programmi".
- **Prova:** `prepare.sh` usa `-DSYNTHESIS`. In `prim_util_memload.svh` le funzioni che caricano le memorie stanno dentro `` `ifndef SYNTHESIS``; resta solo `$readmemh` con `MemInitFile`, che vale `""`. In `all.sv` le funzioni DPI sono 0 e `sim_sram`/`sw_test_status` compaiono 0 volte: il segnale di "PASS" sta in `chip_sim_tb.sv` (r. 169-205), che non è nel file. `traduttore-radice/PIANO.md` r. 116: `$readmemh` "non è nei conti". `PROVA-300-CHIP.md` e la tabella chiedono un sì di Mirco per le memorie da file.
- **Testo nuovo, dopo la tabella di §2:** "**Manca anche il modo di caricare il programma.** Il file preparato da `prepare.sh` è il chip senza banco: ROM, flash e OTP partono vuote, e il segnale di PASS sta nel banco di Verilator (`chip_sim_tb.sv`), che non traduciamo. Per O2 servono le memorie riempite da file, che aspettano il sì di Mirco (tabella di marcia, entro il 7/01), e un modo di leggere l'esito dal chip."
- **Testo nuovo, riga O2:** "**O2. Traduttore:** le forme che mancano, le memorie riempite da file e la lettura dell'esito | dopo che il traduttore è pulito (tappa 1) **e dopo il sì di Mirco alle memorie da file**. Le corregge il suo thread, non questo | 0 € | stesso chip, stesse immagini di ROM, flash e OTP: uguale a Verilator sui due programmi, fino a PASS"

### A3. ALTO: il testo per il thread fa usare GitHub Actions senza il sì di Mirco
- **Dove:** §8, "se qui la rete non lascia scaricarli, usa GitHub Actions".
- **Prova:** `CLAUDE.md`, Autorizzazione, punto 1: serve un sì esplicito per "minuti di GitHub Actions"; i push normali sono liberi solo "se il push non fa partire GitHub Actions". Altri file in `.github/workflows/` esistono già, ma non danno il sì per questo lavoro. Un file nuovo lì sta anche fuori dalle due cartelle che §8 promette di toccare.
- **Testo nuovo:** "se qui la rete non lascia scaricarli, o la memoria non basta, fermati, scrivi che cosa manca e chiedi il sì di Mirco per GitHub Actions. Con il sì si aggiunge un solo file nuovo, `.github/workflows/opentitan.yml`, che parte solo quando cambia `lab/rtl-fpga/opentitan/run.txt`."

### A4. ALTO: O1 mette insieme due lavori, e il secondo qui non può finire
- **Dove:** §7 riga O1 e §8, punto 3 del testo.
- **Prova:** A1: la traduzione ha superato 13,4 GB su una macchina da 16. La regola del progetto è sotto l'80% (12,6 GiB); `full.py` mette il tetto a 13 GiB, cioè l'82,8%. La misura di Verilator invece non dipende dal traduttore. Con la prova di oggi O1 resterebbe aperto per colpa della parte che non ci sta.
- **Testo nuovo, al posto della riga O1:**
  - "**O1a. Verilator:** i due programmi compilati e fatti girare, velocità misurata | **può partire subito** | 0 € | i due programmi finiscono con "PASS", con cicli e tempo scritti"
  - "**O1b. Traduzione intera** fino in fondo o fino a un motivo di arresto che non sia la memoria | dopo O1a, su una macchina con più memoria (sì di Mirco se è GitHub Actions) o quando il thread del traduttore legge l'albero con meno memoria | 0 € | numero di operazioni, oppure l'elenco dei motivi con un circuito piccolo per ognuno"
- **Testo nuovo, §8 punto 3:** "3) Solo dopo i punti 1 e 2, e mai insieme a loro: scrivi per il thread del traduttore quanta memoria chiede l'albero `sched` (2,6 GB su disco, oltre 13 GiB in memoria). Non rilanciare `full.py` su questa macchina."

### M1. MEDIO: gli orologi del chip di VCS non entrano da fuori
- **Dove:** §3, "ne ha invece quattro da fuori".
- **Prova:** `chip_earlgrey_asic` non ha porte di clock per sistema, I/O, USB e always-on. Nascono dentro il blocco AST: `sys_osc.sv` ("Behavioral Model", 100 MHz, con variazione), `io_osc.sv` (96 MHz), `usb_osc.sv` (48 MHz).
- **Testo nuovo:** "Il chip delle prove con VCS (`chip_earlgrey_asic`) ne ha invece quattro, fatti dentro da oscillatori simulati (100, 96 e 48 MHz e uno lento): quel modello non è un circuito e il nostro motore non lo può tradurre."

### M2. MEDIO: il Verilator di OpenTitan non è "il miglior Verilator"
- **Dove:** §8 punto 2 e §6, "il miglior Verilator".
- **Prova:** `chip_sim.core` compila con `--trace`, `--trace-fst`, `--trace-structs`, `RVFI=true` e `--threads 4`. Sono pezzi in più che un cliente toglie per andare veloce. Un Verilator più lento gonfia il nostro vantaggio. Quanto pesano non l'ho misurato.
- **Testo nuovo, §8 punto 2:** "2) Falli girare con Verilator 5.054 fino a "PASS", prima con le opzioni di OpenTitan, poi senza traccia e senza RVFI e con `-O3`, con 1, 2 e 4 thread. Il numero che conta è il più veloce. Scrivi macchina, opzioni, cicli, secondi e cicli al secondo; misura solo quando sulla macchina non gira altro."

### M3. MEDIO: manca il tempo dei due programmi
- **Prova:** in `sw/device/tests/BUILD`, `csrng_edn_concurrency_test`: "can take > 60 minutes"; `otp_ctrl_mem_access_test`: "can take > 40 minutes". Tutti e due sono `manual`. Con tre numeri di thread sono almeno 5 ore, contando i tempi di OpenTitan per ogni corsa.
- **Testo nuovo, in §5 dopo "Si parte da due":** "OpenTitan scrive che in Verilator durano più di 60 e più di 40 minuti. Si fa una corsa intera per programma, fino a PASS; per confrontare i thread bastano gli stessi primi 500.000 cicli."

### M4. MEDIO: `full.py` non finisce mai se Verilator fallisce
- **Prova:** eseguito con un `tree.py` finto che solleva `NoReference`: dopo 30 secondi era ancora in attesa (`timeout`, uscita 124). Il ciclo `while True` aspetta un file che non arriverà, e l'errore viene nascosto da `except tree.NoReference: pass`.
- **Testo nuovo:** `worker = threading.Thread(target=trees, daemon=True); worker.start()`, e nel ciclo, dopo `if size > 0 and size == old: break`: `if not worker.is_alive() and size <= 0: sys.exit("Verilator stopped before writing the trees")`. Tetto di memoria: `12 << 30`.

### M5. MEDIO: il segnale di arresto non ha una soglia
- **Dove:** §1, "se sul modello non siamo molte volte sopra i 276-425".
- **Prova:** la formula c'è già in `vcs_public.py`: motore = VCS / (0,85/5 − 0,05). Con 404 e 425 cicli al secondo dà 3,4 e 3,5 kHz. `VELOCITA-SIMULATORI-A-PAGAMENTO.md`: con il banco al 50% il 5× non si raggiunge con nessun motore.
- **Testo nuovo:** "un segnale presto: sui due programmi scelti (404 e 425 cicli al secondo in VCS) il 5× chiede un motore da almeno 3,5 kHz, scambio con il computer compreso, se il banco pesa il 20% e con i pacchetti (STIMATO). Se la stima di O3 sta sotto, il 5× su questo chip non c'è. Se sta sopra non è provato."

### M6. MEDIO: O3 e O4 non scrivono da che cosa dipendono
- **Prova:** O3 usa le operazioni del motore, che §4 dice di avere "solo quando il chip si traduce", ma la riga dice solo "dopo la tappa 3". Per O4, §3 dice che N5 accetta solo clock da fuori e che le memorie più grandi di un core non le ha ancora divise nessuno: non sono nella riga.
- **Testo nuovo:** O3: "dopo O2 e dopo la tappa 3 (per il solo numero di operazioni basta O1b)". O4: "dopo O3, con i clock fatti dentro il chip e le memorie grandi già provati sul modello; poi dopo la tappa 5 se sta in una FPGA, dopo la tappa 6 se ne servono di più".

### B1. BASSO: 178 su 221 vale per una cartella sola
- **Prova:** il conto torna su `sw/device/tests/BUILD`; in tutto `sw/device` i blocchi `opentitan_test` sono almeno 415.
- **Testo nuovo:** "Nella cartella principale dei test (`sw/device/tests/BUILD`) 178 programmi su 221 dichiarano anche Verilator, senza UVM."

### B2. BASSO: l'uscita dall'esame non è scritta dove serve
- **Prova:** `PROVA-300-CHIP.md` r. 55 conta ancora OpenTitan fra i 22 grandi da misurare. I nomi sono 31 e ne servono 28 con la riserva: diventano 30.
- **Testo nuovo, in fondo a §7:** "Restano 30 nomi per i 28 che servono. Lo deve scrivere in `PROVA-300-CHIP.md` il thread della prova sui chip."

## Le quattro parti della skill
- **Ambito:** giusto. Riusa traduttore, elenco dei file e conti di VCS; non serve codice nuovo oltre ai tre script.
- **Architettura:** A2, M1, M6. Percorso: programma → immagini ROM/flash/OTP → chip → esito. Oggi per noi mancano il secondo passaggio e l'ultimo.
- **Codice:** M4. `prepare.sh` e `survey.py`: nessun errore provato.
- **Prove:** A4, M3. Coperto: lettura del chip e processi uno per uno. Scoperto: programmi, traduzione intera, confronto con Verilator.
- **Prestazioni:** A1, M2, M5.
- **Fuori ambito, giusto così:** banco UVM di OpenTitan, prova del 5×, test con il banco che comanda le porte.
- **Errore silenzioso possibile:** confrontare due chip con memorie vuote e dirli uguali. Lo chiude A2, che chiede le stesse immagini e PASS.

## Con l'occhio di `plan-ceo-review`: che cosa parte subito, e l'ordine
- **Parte subito in un thread suo: solo O1a**, compilare i due programmi e misurare Verilator. Scrive solo in `lab/rtl-fpga/opentitan/` e `docs/rtl-fpga/opentitan/`, non aspetta nessuno e dà un numero che serve comunque. Condizioni: nessun altro lavoro pesante sulla stessa macchina, e A3 corretto.
- **Non parte subito:** la traduzione intera (O1b), per la memoria.
- **Ordine giusto:** O1a → O1b → O2 → O3 → O4. Le operazioni si contano già alla fine di O1b: se sono troppe per 8 FPGA lo si sa prima di lavorare a O2.
- **Valore:** resta un confronto di ordine di grandezza. §6 lo dice bene e non va ammorbidito.

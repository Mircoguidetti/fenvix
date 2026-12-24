# gstack `review` completa sul codice dell'innesto dello scambio, giro 2 (24/12/2026)

**0 critici / 0 alti / 0 medi / 6 bassi. PULITO.**

Bersaglio: commit 34a23030, `lab/rtl-fpga/exchange-shell/`, `.github/workflows/exchange-shell.yml`, `PIANO.md` e `RISULTATI.md` di questa cartella. Le correzioni del giro 1 sono `git diff 432ffbe3 34a23030`. Eseguita da un'altra istanza di Claude, senza domande a nessuno: a ogni bivio la scelta raccomandata, "decisa da Claude, da rivedere".

**Nel circuito e nella parte host non ho trovato errori di funzionamento, e le correzioni del giro 1 sono giuste.** I 6 bassi sono: tre prove che guardano meno di quello che dicono, due righe dei documenti da aggiornare, un commento rimasto vecchio.
Strumenti: Verilator 5.054, al più 2 processi. Prove in `/home/claude/tmp-review-code2-g`; nel repository cambia solo questo file.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- `run_tests.py --quick lint skid tap cl host`: tutto passa (64 s). Rubinetto con altri 1.000 semi e registro con altri 400: 0 errori. CL dietro il modulo con i semi 1-40: 0 risposte diverse.
- **Tutti gli 11 guasti nuovi o riscritti** (37-41, 50, 56, 68, 69, 71, 72): 11 visti su 11, ognuno dal controllo giusto. I testi da cambiare di tutti gli 84 ci sono una volta sola, e i 42 della parte host si compilano tutti.
- **La politica di memoria con il kernel vero:** 9 modi (anche con i flag `STATIC` e `RELATIVE`). Dopo un nodo sconosciuto e alla fine torna sempre quella di partenza, uguale byte per byte.
- **"1-2 gruppi alla volta"** di `RISULTATI.md`: rimisurato, 5 famiglie per 20 semi e i 43 casi diretti. Il massimo è 2.
- I conti: 86 + 1.090 = 1.176 corse, 271 programmi, 11 sostituzioni, 21 casi.
- La corsa intera è finita mentre lavoravo. Ho letto `results/tests.txt` e `results/duration.txt`: tutti i numeri di `RISULTATI.md` §2 tornano, uno per uno.
- La prova GitHub 51468622720, letta: passa, 9 guasti su 9 (vedi B4).

**Verificato, leggendo:** tutto il bersaglio; `fpga_dma_mem.c`, `fpga_pci.c`, `fpga_pci_sysfs.c` e l'apertura e chiusura di `fpga_mgmt.c` al commit c0671419; la spec della shell r. 245-310 e la ERRATA (nessuna regola di AWS vieta il dato prima dell'indirizzo); `fnxs_host.h`; `SCAMBIO.md` §4-§7.

**NON verificato:**
- niente su una F2 vera; clock e sintesi;
- il giro intero dei guasti (`@@FAULTS@@`): gira a parte, io ne ho rilanciati 11 su 84;
- le pagine grandi vere, rifatte da me: qui non ci sono, ho solo letto la prova di GitHub;
- la corsa intera, rilanciata da me: ho letto i suoi risultati.

## Le correzioni del giro 1, una per una
| Rilievo del giro 1 | Esito |
| --- | --- |
| M1, fili verso la CL non provati | giusta: la CL sta dietro tutto il modulo, i 5 guasti nuovi si vedono. Resta scoperto un gruppo di fili (B1) |
| B1, nodo sconosciuto | giusta: provata con la macchina finta e con il kernel vero |
| B2, dati prima dell'indirizzo | giusta: riga aggiunta, numero rimisurato |
| B3, "ordine di arrivo" | giusta nel circuito e nel piano; resta un commento (B6) |
| B4, memoria bloccata | giusta: scritta in `.h`, README e risultati |
| B5, lucchetto in comune | giusta: adesso è nella cartella della costruzione |
| B6, cartella `results/` | giusta |
| B4 del revisore esterno, guasti che non si compilano | giusta nel codice; il numero nel piano è sbagliato (B5) |

## Bassi

### B1. Sei fili dell'OCL del modulo non li guarda ancora nessuna prova
- **Dove:** `rtl/exchange_shell.sv:65-70` (`s_wstrb`, `s_bready`, `s_rready`, `m_awready`, `m_wready`, `m_wstrb`). Le prove tengono `BREADY` e `RREADY` fissi a 1 e `WSTRB` fisso a 15: `tests/cl_top.sv:16-19`, `tests/ocl_driver.h:7`.
- **Prova:** in una copia ho scambiato `s_bready` con `s_rready`, `m_awready` con `m_wready`, e mescolato i fili dei due `WSTRB`. `--quick lint tap cl bench`: **ALL PASSED**. `--quick cores`: 32 programmi, 0 sbagliati, **ALL PASSED**.
- **Conseguenza:** oggi i fili sono giusti (letti uno per uno, e provati qui sotto per `BREADY` e `RREADY`). Un errore futuro su `BREADY` o `RREADY` perderebbe risposte appena la shell li abbassa, e si vedrebbe solo sulla F2.
- **Rimedio, provato:** `a_bready` e `a_rready` a caso in `cl_top.sv` e `cl_bench.cpp`. Con i fili giusti: 0 diversi su 2 semi. Con i fili scambiati: fallisce entro 9 accessi. Serve anche il rimedio di B2, altrimenti dà un falso errore. Aggiungere il guasto con gruppo `cl`. Per `WSTRB`: qualche scrittura parziale ai registri dello scambio. `AWREADY` e `WREADY` così restano scoperti: `fnx_cl` e `fnx4_cl` li muovono sempre insieme (`fnx_cl.sv:263-264`, `fnx4_cl.sv:279-280`), quindi con quelle due CL lo scambio non cambia niente. Basta scriverlo.

### B2. `cl_bench` dice "la macchina non parte mai", ma la fa partire
- **Dove:** `tests/cl_bench.cpp:45` ("the machine is never started") e il commento in testa (r. 1-2). Il filtro cambia solo `v == 1`. Una scrittura di **3** a 0x1C ha lo stesso bit 0, quindi è una scrittura indiretta, e l'indirizzo può essere quello dell'avvio.
- **Prova:** in una copia ho portato fuori `o_corre` delle due CL. Seme 1: la macchina parte all'accesso 739 (dietro il modulo) e 740 (da sola). Seme 2: accessi 594 e 595.
- **Conseguenza:** nessun risultato sbagliato: i semi 1-40 passano. Però passano solo perché ogni accesso ha sempre la stessa durata. Se la durata cambia, i contatori che corrono danno un falso errore: con `BREADY` a caso e i fili **giusti**, `FAIL cl: read 0x50: 55d behind exchange_shell, 55a alone`.
- **Rimedio, provato:** per 0x1C togliere il bit 0 (`v &= ~1u`), oppure saltare solo la scrittura indiretta dell'avvio.

### B3. "Niente resta aperto" si controlla solo nella struttura, non nel sistema
- **Dove:** `tests/host_test.c:21-27`, `check_released`: il commento dice "nothing left open", ma guarda che `m.ring_fd[i]` valga −1.
- **Prova:** in una copia ho tolto `close(m->ring_fd[i])` da `release` (`host/exchange_platform.c`). Tutti i 21 casi passano. Contati i file aperti alla fine del caso `handles`: **900** invece di 0. Con il codice vero sono 0.
- **Stesso tipo, stessa prova:** passano anche togliendo la prima `fpga_mgmt_close` di `find_fpgas`, e togliendo `if (p->saved)` da `put_back`.
- **Conseguenza:** il codice di oggi è giusto. Se la chiusura si rompesse, un programma che apre e chiude molte volte finirebbe i file, e nessuna prova lo direbbe.
- **Rimedio:** contare i descrittori aperti prima e dopo in `check_released`; un guasto in più in `run_faults.py`.

### B4. La prova di GitHub citata è di prima dell'ultima modifica alla parte host
- **Dove:** `RISULTATI.md:36`, "GitHub, prova 51461558342".
- **Prova:** quella prova è del commit 28f613c0. Da allora `git diff --stat 28f613c0 34a23030` mostra `exchange_platform.c` cambiato (40 righe, proprio la parte che mappa gli anelli) e `fake_sdk.c`. La prova **51468622720**, sul commit 34a23030, è riuscita: ogni controllo a posto, 9 guasti su 9.
- **Conseguenza:** il risultato è vero anche per il codice di oggi, ma il numero scritto non lo dimostra.
- **Rimedio:** scrivere 51468622720.

### B5. "6 guasti che non si compilavano riscritti": sono 5
- **Dove:** `PIANO.md:99`.
- **Prova:** confronto fra i due elenchi di `run_faults.py`: riscritti 5 (bit di memoria, slot vuoti, anelli su qualunque nodo, politica del programma, nodo sconosciuto). Sono gli stessi 5 contati in `04b`. Il sesto della parte host ("an unknown node gets the node of the FPGA before") è nuovo, non riscritto. 78 + 5 fili + 1 = 84.
- **Rimedio:** "5 riscritti e 1 nuovo".

### B6. In due commenti è rimasto "ordine di arrivo"
- **Dove:** `tests/tap_bench.cpp:2-3` ("in order of arrival"); `rtl/exchange_ocl_tap.sv:31` ("set when it arrives").
- **Prova:** è la frase che il giro 1 ha mostrato falsa (`04`, B3), e che il commento in testa al rubinetto adesso dice bene: conta quando la lettura viene **presa**. Il codice della prova usa già la regola giusta (r. 71).
- **Conseguenza:** solo per chi legge.
- **Rimedio:** la stessa frase della testata del rubinetto.

## Note senza voto
- README e `.h` dicono di chiamare `xs_open` prima di riservare molta memoria. Dopo una ricarica dell'AFI però si richiama, e a quel punto la memoria c'è già: verrà bloccata tutta. Basta una mezza riga.
- "529 MB" in `RISULTATI.md:77` sono 529.024 kB di Linux, cioè 517 MiB: accanto a "512 MiB" l'unità inganna un poco.
- Il workflow dice "about 3 minutes"; le due prove riuscite durano 16 e 18 secondi.

## Sezioni e specialisti eseguiti
- **Conflitto deciso da Claude, da rivedere:** questa versione della skill dice di non lanciare gli specialisti nemmeno se richiesti. Le regole del repository chiedono `--all-specialists` e valgono sopra la skill: li ho fatti tutti, uno dopo l'altro, da solo.
- **Passi:** ramo e differenze; controllo del piano (`plan-completion`: fatto tutto quello che dipende da questo lavoro; nessuna aggiunta fuori dal piano); nessuna pull request, quindi nessun commento di bot; scansione dei controlli allentati (19 pezzi, 15 letti, 2 segnati ma fuori dal bersaglio: nessun rilievo); lista completa `checklist.md`, due passate; prove esplorative; ricerca dello stesso difetto altrove (da lì B3). `full-workflow` letto dove si applica: niente correzioni, perché l'incarico è di sola lettura. `shared-code-reuse` non si applica.
- **Specialisti:** testing e testing-reliability (B1, B2, B3), cross-cutting e reliability (0), api-contract (0), maintainability (B4, B5, B6), security (0; il workflow ha solo permessi di lettura), performance (0; durate confrontate), simplification (0), targeted (0). `data-migration` e `state-machines`: non c'è niente di loro competenza.
- **Non eseguiti:** il lettore separato di `cross-cutting` come altro agente (fatto da me, come da incarico); il registro di gstack (`gstack-review-log`); la voce esterna con Codex, che non è installato. Il revisore esterno ha il suo rapporto a parte, che non ho letto.

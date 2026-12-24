# gstack `review` completa sul codice dell'innesto dello scambio, giro 1 (23/12/2026)

**0 critici / 0 alti / 1 medio / 6 bassi. NON PULITO.**

Bersaglio: commit 432ffbe3, `lab/rtl-fpga/exchange-shell/`, `.github/workflows/exchange-shell.yml`, `PIANO.md` e `RISULTATI.md` di questa cartella. Eseguita da un'altra istanza di Claude, senza domande a nessuno: a ogni bivio la scelta raccomandata, "decisa da Claude, da rivedere".
**Nel codice del modulo non ho trovato difetti di funzionamento.** Il medio è un pezzo che nessuna prova guarda, con una riga dei risultati che dice il contrario. Dei bassi, uno solo è un errore di comportamento, senza danni ai dati (B1).
Strumenti: Verilator 5.054, al più 2 processi. Prove in `/home/claude/tmp-review-code1-g`; nel repository cambia solo questo file.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- `run_tests.py --quick` di lint, skid, tap, cl, host: tutto passa (66 s).
- Rubinetto con altri 1.500 semi (680.793 scritture, 416.271 letture), registro con altri 400, CL dietro il rubinetto con altri 33.095 accessi: 0 errori.
- **I fili dell'OCL verso la CL in `exchange_shell.sv` sono giusti:** la CL della fase 3 dietro il modulo intero, 16.590 accessi, 0 diversi (prova mia, vedi M1).
- Tutta la tabella delle durate dei risultati, rifatta con 10 giri: gli stessi numeri, uno per uno, banda compresa (16.660 → 16.785).
- La prova 51461558342 su GitHub, letta riga per riga: controlli a posto, 9 guasti su 9, ognuno visto dal controllo giusto, kernel 7.0, un nodo. Dopo quella prova la parte host non è cambiata.
- Lint con le porte vere di AWS: nessun avviso, nemmeno nei file che il filtro esclude.

**Verificato, leggendo le fonti:** SDK al commit c0671419 (elenco FPGA, BAR, `fpga_mgmt`, `fpga_dma_mem`; `libfpga_mgmt` contiene anche `fpga_dma`), `cl_ports.vh`, spec ed ERRATA, commento di `cl_dram_hbm_dma.sv` r. 278. Tornano i conti di 104 registri, 271 programmi, 1.176 corse, 11 sostituzioni, 20 casi.

**NON verificato:**
- niente su una F2 vera; clock e sintesi;
- la corsa intera (circa 25 minuti) e il numero dei guasti `@@FAULTS@@`: girano a parte;
- pagine grandi vere rifatte da me: qui non ci sono, ho solo letto la prova di GitHub;
- la regola di progetto sull'uso di GitHub citata da `PIANO.md` §4: non sta in un file che ho.

## Medio

### M1. I fili dell'OCL fra il modulo e la CL non li guarda nessuna prova, e i risultati dicono di sì
- **Dove:** `rtl/exchange_shell.sv:69-73`; `tests/bench_top.sv:38-40`; `tests/cl_top.sv:17`; `RISULTATI.md:34`.
- **Prova:** in una copia ho incrociato quattro fili: `ocl_awaddr` con `ocl_araddr`, `ocl_bresp` con `ocl_rresp`. `run_tests.py --quick lint skid tap cl bench`: **ALL PASSED**. `--quick cores`: 32 programmi, 0 sbagliati, **ALL PASSED**. Il gruppo `host` non usa l'RTL.
- **Perché:** la prova `cl` mette la CL dietro al solo `exchange_ocl_tap`. Il banco e i core veri usano il modulo intero, ma con quelle porte scollegate o a valori fissi.
- **Conseguenza:** `RISULTATI.md:34` dice "Registri della CL della fase 3 **dietro il modulo**", ma è solo dietro il rubinetto. Un errore in quei fili renderebbe muta la CL e si vedrebbe solo sulla F2, dopo una sintesi pagata. Oggi i fili sono giusti.
- **Rimedio:** in `cl_top.sv` usare `exchange_shell` al posto del rubinetto, con core e PCIM fermi. L'ho provato: 0 diversi con i fili giusti; con quelli incrociati fallisce al primo accesso (`read 0x1c: 464e5833 behind the tap, 0 alone`). Aggiungere il guasto a `run_faults.py`, con gruppo `cl`.

## Bassi

### B1. "Nodo sconosciuto, nessuna preferenza" non è vero dopo un nodo conosciuto
- **Dove:** `host/exchange_platform.c:143` (`prefer_node` esce senza fare niente), chiamata a r. 164; `exchange_platform.h:44`; `PIANO.md:28`.
- **Prova:** macchina finta, FPGA 0 con `numa_node` 1 e FPGA 1 con −1. Registro degli eventi: `prefer:2 map:0 map:1 prefer:2 map:8`. Prima di `map:1` la preferenza non viene tolta, e risulta `ring 1: wanted_node -1, node obtained 1`.
- **Conseguenza:** l'anello va sul nodo della FPGA di prima. Può essere più lento, mai sbagliato. Succede solo se alcune FPGA hanno il nodo e altre no.
- **Rimedio:** con nodo −1 rimettere la politica che il programma aveva all'inizio, e un caso in `host_test.c`.

### B2. Con i registri in mezzo i dati di scrittura possono arrivare alla shell prima del loro indirizzo: cambia una riga del contratto, e non è detto
- **Dove:** `exchange_shell.sv`, registri `aw` e `w`; `SCAMBIO.md:116` ("`WVALID` si alza pochi cicli dopo `AWVALID`"); elenco delle righe da aggiornare in `RISULTATI.md:75`.
- **Prova:** contatore aggiunto a una copia dell'arbitro: raffiche intere prese dalla shell prima che il loro `AWVALID` si sia mai alzato. Famiglia `caso`, semi 1-20: **64 con il modulo, 0 senza**. Casi diretti: 41 e 6 in due casi con il modulo, 0 in tutti e 43 senza.
- **Conseguenza:** AXI4 lo permette e tutte le prove passano. Però chi porta il pezzo sulla F2 legge nel contratto una cosa che sulle porte della shell non vale più.
- **Rimedio:** una riga in `RISULTATI.md` §4, accanto a quella del bit 2.

### B3. "In ordine di arrivo" non vale per una lettura tenuta ferma dietro un'altra lettura
- **Dove:** `rtl/exchange_ocl_tap.sv:4-6` e r. 57; `PIANO.md:44` ("quelle arrivate dopo aspettano lei").
- **Prova:** una lettura lenta in corso; al ciclo 2 si presenta la lettura di 0x218; al ciclo 12 si presenta una scrittura di 0x218. Risposta alla scrittura al ciclo 27, alla lettura al ciclo 31, con il valore **nuovo** (`0xbbbb`). Il conto si fa quando la lettura viene presa, non quando si presenta.
- **Conseguenza:** nessuna per il programma host, che aspetta ogni lettura prima di scrivere. L'attesa resta limitata a due scritture. È la descrizione a essere più forte del circuito.
- **Rimedio:** scrivere "arrivata = presa dal rubinetto (`ARREADY`)" nel commento e nel piano.

### B4. `xs_open` blocca in memoria tutto il programma, e non è scritto
- **Dove:** `host/exchange_platform.c:165`, che chiama `fpga_dma_mem_map`; dentro c'è `mlockall(MCL_CURRENT)` (`fpga_dma_mem.c`, `map_page`). Manca in `exchange_platform.h` e nei "tre fatti" di `PIANO.md:14`.
- **Prova:** programma con 512 MiB riservati e mai toccati, SDK vero: memoria usata da 1,5 MB a **529 MB** dopo una sola chiamata. Dopo `fpga_dma_mem_unmap` restano bloccati 527 MB.
- **Conseguenza:** un programma host che riserva molta memoria prima di `xs_open` la occupa tutta davvero, e resta bloccata anche dopo `xs_close`.
- **Rimedio:** una riga in `exchange_platform.h` e nel README: `xs_open` prima di riservare memoria grande.
- **Nota di trasparenza:** l'avevo già misurato come idea mia, ma cercando `mlockall` nella cartella ho visto una riga del rapporto del revisore esterno sullo stesso punto. Il resto di quel rapporto non l'ho letto.

### B5. Tutte le prove dell'host usano lo stesso lucchetto in `/tmp`: due insieme possono dare un falso errore
- **Dove:** `run_tests.py:137`, `/tmp/exchange-shell-link.lock`. `run_faults.py` lancia più gruppi `host` insieme.
- **Prova:** lo stesso programma con un lucchetto mio, due giri senza pausa da 3.000 volte: **917 volte su 6.000** dice "another program is using the FPGAs" invece di "cannot list the FPGAs". In quel caso la prova dà FAIL.
- **Conseguenza:** un guasto che nessuna prova vede può risultare "visto", o una corsa buona fallire. Nelle corse vere è raro: il programma dura 7 ms su circa 20 s di prova.
- **Rimedio:** mettere il lucchetto dentro `to`, la cartella di quella costruzione.

### B6. `run_faults.py` cade alla fine se `results/` non c'è
- **Dove:** `run_faults.py:146`. La cartella la crea solo `run_tests.py` intero, e git non tiene cartelle vuote.
- **Prova:** copia pulita, un guasto solo in elenco: `1 faults seen of 1`, poi `FileNotFoundError: .../results/faults.txt`, codice di uscita 1.
- **Conseguenza:** dopo una corsa lunga il file non si scrive (le righe a schermo restano) e l'uscita sembra un fallimento.
- **Rimedio:** `os.makedirs(..., exist_ok=True)` prima di scrivere, come in `run_tests.py`.

## Note senza voto
- Il commento del workflow dice "about 3 minutes"; la prova 51461558342 è durata 13 secondi.
- "Circa 7 secondi" per scoprire una FPGA che non si ferma: a me 9,3 s, con la macchina carica. La spiegazione dei risultati è giusta (100.000 attese da 10 µs).

## Sezioni e specialisti eseguiti
- **Conflitto deciso da Claude, da rivedere:** questa versione della skill dice di non lanciare gli specialisti nemmeno se richiesti. Le regole del repository chiedono `--all-specialists`, e valgono sopra la skill: li ho fatti tutti, uno dopo l'altro, da solo.
- **Passi:** ramo e differenze; controllo del piano (`plan-completion`: fatto tutto quello che dipende da questo lavoro; la prova 2 è parziale, vedi M1); nessuna pull request, quindi nessun commento di bot; scansione dei controlli allentati (31 pezzi, 8 letti: 7 `noqa` e un tempo massimo, nessun rilievo); lista completa `checklist.md`, due passate; prove esplorative; ricerca dello stesso difetto altrove. `full-workflow` letto dove si applica: niente correzioni, perché l'incarico è di sola lettura. `shared-code-reuse` non si applica.
- **Specialisti:** testing e testing-reliability (M1, B5, B6), cross-cutting e reliability (B1, B4), api-contract (B2, B3), maintainability (0), security (0; nessun segreto nel diff), performance (0; durate rifatte), simplification (0), targeted (0). `data-migration` e `state-machines`: non c'è niente di loro competenza.
- **Non eseguiti:** il lettore separato di `cross-cutting` come altro agente (fatto da me); il registro di gstack (`gstack-review-log`); la voce esterna con Codex, che non è installato. Il revisore esterno ha il suo rapporto a parte.

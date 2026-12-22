# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 1 (22/12/2026)

## Bersaglio

- Commit `52ff1a56` sul ramo `claude/agenti` (`git show 52ff1a56 --stat`: 11 file, 448 righe aggiunte, 2 tolte).
- Tutti i file di `lab/rtl-fpga/g0-u0/u5/banchi/` (`RISULTATI.md`, `rifai_banchi.sh`, `prova_mmu_init0.sh`,
  `rigioca_adder.py`, `memoria.py`, `adder_rotto.sv`, `regfile_porte.sv`, `regfile_riscritto.sv`,
  `risultati/risultato-rifai.txt`, `risultati/mmu-init0.txt`), letti per intero.
- La modifica a `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md` (diff del commit, più il resto del file).
- Fuori dal bersaglio: `lab/rtl-fpga/g1-g2/` (non tracciato, lavoro di un'altra sessione, entra nel diff di gstack
  contro il commit padre ma non l'ho rivisto).
- Confronti: log in `/home/claude/agw/u5b`, `/home/claude/agw/u5r`, `/home/claude/agw/u5i`; cloni dei banchi in
  `/home/claude/agw/u5r/`; codice di N5 (`n5-clock/fnxir2/converti2.py`, `forme_negedge.py`, `prova2.py`,
  `n5-clock/guscio/guscio.py`); `docs/rtl-fpga/contratti/FNX-IR-v2.md` §4; `docs/rtl-fpga/PIANO-v4.md`.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack1/`.

## Domande

1. Numeri e affermazioni di `RISULTATI.md` e dell'aggiornamento di `RICOGNIZIONE.md` tornano con i log, con il codice
   dei banchi e con il codice di N5? Ogni numero ha l'etichetta?
2. Gli script fanno quello che dicono? Le prove col chip rotto provano che il banco controlla il chip? Il conteggio
   "letture controllate 0" del regfile è giusto?
3. Le conclusioni (cosa ferma regfile e MMU nel convertitore, la soluzione) sono sostenute da prove?
4. Errori nuovi, cose dimenticate?

## Esito: NON PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 |
| MEDIO | 2 |
| BASSO | 4 |

Formato gstack: `Pre-Landing Review: 7 issues (1 critical, 6 informational)`; il rilievo ALTO è un CRITICAL per gstack
(conclusione sbagliata provata, `gstack-review-precision gate` eseguito: `[CRITICAL] (confidence: 9/10, blocking: yes)
lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md:35`).

## Rilievi (tutti provati)

### R1 — ALTO: il banco del regfile controlla le letture, e col chip giusto dà UVM_ERROR: il chip resta sempre in reset

Dove: `RISULTATI.md` r. 27 ("il regfile no: su 20 semi non controlla nessuna lettura"), r. 35 ("non provato: il banco
non controlla nessun dato, quindi non può vedere un chip rotto"), r. 114-115 ("anche tutto in Verilator non controlla
nessun dato"), r. 6 ("Ogni banco è provato anche con il chip rotto apposta"); `RICOGNIZIONE.md` r. 23.

Il numero "0 letture controllate su 20 semi" è giusto (vedi sotto, confermato), ma le conclusioni no. Prove:

1. Stesso eseguibile della corsa da zero (`/home/claude/agw/u5r/regfile/.obj_dir/Vtb_top`), stessi argomenti dello
   script (`+UVM_TESTNAME=reg_test +verilator+quiet +verilator+seed+$i +UVM_VERBOSITY=UVM_HIGH`, z3 nel PATH), semi
   1-300. Il seme 1 rifatto dà un log uguale byte per byte a `u5r/regfile-reg_test-1.log`. Risultato sui 300 semi:
   `300 semi: letture 755 saltate 717 matched 1`, e 37 righe `mismatch at` (UVM_ERROR) in 35 semi: il primo è il
   seme 22 (`mismatch at addr=7: expected=0x82, actual=0x0`), poi 28, 32, 34, 35, 39, 42, 47, 53, ... I semi 1-20
   non hanno nessuna lettura controllata (per questo la corsa dell'autore ha visto 0): è un caso, non una proprietà del
   banco.
2. Tutte le 37 differenze hanno `actual=0x0` (`grep -h "mismatch at" seme-*.log | awk '{print $NF}' | sort | uniq -c`
   → `37 actual=0x0`); l'unica lettura "giusta" (seme 113) legge `0x0` perché era stato scritto `0x0`.
3. Causa: `rst_n` non è mai pilotato dal banco. `grep -rn rst_n tb/` nel clone trova solo la dichiarazione
   (`tb/regfile_if.sv:5: logic rst_n;`) e il chip (`tb/regfile.sv:6-7`: `always_ff @(posedge vif.clk, negedge
   vif.rst_n) ... if (vif.rst_n == 0) vif.rdata <= '0;`). In Verilator la variabile parte da 0, quindi il chip è in
   reset per tutta la prova e `rdata` resta 0. Controprova: gli stessi semi con `+verilator+rand+reset+1` (variabili non
   inizializzate a 1, quindi `rst_n = 1`) danno `seme 22: addr=7 matched: 0x82; UVM_ERROR 0`, `seme 28: matched: 0xd9`,
   `seme 32: matched: 0xca`, `seme 155` e `226`: 2 letture giuste ciascuno, tutti con UVM_ERROR 0.

Quindi: il banco controlla i dati (una lettura su circa 20, 38 su 755); in Verilator 5.054 il chip del banco non esce
mai dal reset e il banco **lo vede** (UVM_ERROR su 35 semi su 300); "il banco gira con UVM_ERROR 0" vale solo per i semi
1-20. Il chip rotto si poteva provare: di fatto il chip nel banco è già "rotto", e il banco lo trova. Questo cambia il
punto 2 di "Cosa serve dopo" (il motivo per scartare il regfile) e mostra una cosa utile per U5: un banco pubblico che
in un simulatore a 4 stati (rst_n a X, `X == 0` falso) fa uscire il chip dal reset e in Verilator (a 2 stati, 0) no.

Comandi: `/home/claude/agw/rev-u5-gstack1/` (`seme-*.log` con le differenze, `rf-UVM_*.log`).

### R2 — MEDIO: la copia di UVM 1.2 (`gchinna/uvm-1.2`) è usata dalla MMU, non dall'adder

Dove: `RISULTATI.md` r. 18-19 ("che la copia di UVM 1.2 usata per l'adder (`gchinna/uvm-1.2` ...) sia uguale al
pacchetto di Accellera") e r. 57-58 ("`adder`: `make compile UVM_HOME=...`, ... con UVM 1.2 di `gchinna/uvm-1.2`
a3cb9113 e `uvm-verilator` 5d72b661").

Prova: `rifai_banchi.sh` r. 45 `U=$W/uvmvlt/src` (uvm-verilator) e r. 72 `make compile UVM_HOME=$U`; la prima riga di
`u5r/adder-build.log` (e di `u5b/adder-build.log`) è `verilator ... +incdir+/home/claude/agw/u5r/uvmvlt/src ...
/home/claude/agw/u5r/uvmvlt/src/uvm_pkg.sv ...`. La copia di gchinna entra solo nella MMU: r. 98
`UVM_ROOT=$W/uvm12`, e `u5r/mmu-build.log` nomina `uvm12/src`; il Makefile della MMU, senza `UVM_ROOT`, scaricherebbe
UVM da Accellera (r. 513-518, 627-636), che è il download rifiutato dal proxy. Quindi la cosa "NON verificata" riguarda
il banco più importante (MMU, i suoi 685-5913 controlli), non l'adder.

### R3 — MEDIO: il regfile raccoglie la copertura con Verilator

Dove: `RISULTATI.md` r. 17-18 ("la copertura dei banchi (nessuno dei tre la raccoglie con Verilator ...)").

Prova: `u5r/regfile/Makefile` ha `VERILATOR_COV := --coverage --coverage-user`, i bersagli `verilate_cov`, `run_cov`
(`+verilator+coverage+file+...`), `coverage` e `functional_coverage` (`verilator_coverage --filter-type covergroup`), e
`tb/reg_coverage.svh` ha un covergroup su `addr`, `wr_en`, `rd_en`. La MMU la raccoglie solo con VCS (`Makefile`
r. 363-372, `ifeq ($(SIM),vcs)`); l'adder no (`grep coverage` vuoto). Pesa perché il criterio di U5 nel piano è "stesso
esito e stessa copertura con e senza guscio" (`PIANO-v4.md` r. 479): il regfile è l'unico dei tre con un flusso di
copertura in Verilator.

### R4 — BASSO: `gated_clk_cell` non è nella cartella `fpga` di C910

Dove: `RISULTATI.md` r. 110 ("`assign clk_out = clk_in`, la cella della cartella `fpga` di C910").
Prova: `find . -name "gated_clk_cell*"` nel clone di openc910 trova solo
`C910_RTL_FACTORY/gen_rtl/clk/rtl/gated_clk_cell.v`; `u5r/mmu_rtl.txt` r. 3 usa quel file. Il contenuto citato
(`assign clk_out = clk_in;`) è giusto.

### R5 — BASSO: la memoria della conversione della MMU non sta in "4-4,5 GiB"

Dove: `RISULTATI.md` r. 82-83 ("va letta come '4-4,5 GiB' (MISURATO, 2 corse)"), r. 116 ("4 GiB e 153 s").
Prova: le misure sono 3983 MiB (`u5b/conv/mmu.log`, 3,89 GiB), 4403 MiB (`u5r/conv-mmu.log`), e sulla copia con la RAM a
0, che è lo stesso chip più una riga, 4363 MiB (`u5i/convb.log`) e 5045 MiB (`u5r/conv-mmu-init0.log`, 4,93 GiB). Il
massimo RSS di `memoria.py` è per processo (`RUSAGE_CHILDREN`, `ru_maxrss`): altre prove sulla macchina non lo fanno
salire, quindi la nota "con altre prove che giravano" (r. 103) non spiega i 5045 MiB. Intervallo misurato: 3,9-4,9 GiB.

### R6 — BASSO: la sezione "Cosa ha verificato / NON" di `RICOGNIZIONE.md` non è aggiornata

Dove: `RICOGNIZIONE.md` r. 14-15: "NON verificato: che questi banchi compilino e girino con il nostro Verilator 5.054
(non li ho costruiti ...); il convertitore sulla MMU di C910 (letto il codice, non lanciato)". Il commit aggiunge
l'aggiornamento (r. 20-27) ma lascia in cima due voci che ora sono misurate (CLAUDE.md: "Quando un numero citato da un
memo viene superato, la sua sezione in cima si aggiorna nello stesso commit").

### R7 — BASSO: "stessi risultati della prima corsa" per i 20+20 semi del regfile non ha il log della prima corsa

Dove: `RISULTATI.md` r. 79 ("stessi risultati della prima corsa per ogni test (regfile 20 + 20 semi ...)").
Prova: `ls u5b/regfile-*.log` dà solo `regfile-reg_test-1.log`, `-2.log`, `regfile-reg_write_only_test-1.log`, `-2.log`
(2+2 semi); in `u5/` non ci sono altri log. I 2+2 semi della prima corsa sono uguali a quelli della corsa da zero salvo
percorsi e la riga `time` (`diff` provato). Il confronto con la prima corsa vale per 2 semi, non per 20.

## Punti confermati (con la prova)

- `risultati/risultato-rifai.txt` è uguale a `u5r/risultato.txt` (`diff`: identici).
- "letture controllate 0" sui semi 1-20: giusto, contato in due modi. (a) `grep "matched:"` = 0, e il messaggio di
  match è a `UVM_HIGH` (`reg_scoreboard.svh` r. 45-47) ma la verbosità passa davvero anche con `UVM_NO_DPI`
  (`uvm_cmdline_report.svh` r. 66 usa `$value$plusargs`; prova: con `+UVM_VERBOSITY=UVM_DEBUG` escono 3 righe in più).
  (b) letture catturate 58, saltate 58, differenze 0 (`reg_test`); 0 letture in `reg_write_only_test` (100 scritture).
  Il conteggio è giusto; le conclusioni tratte da lui no (R1).
- I semi del regfile e dell'adder cambiano davvero il traffico (20 md5 diversi su 20 per `reg_test`, 3 su 3 per
  l'adder); `reg_write_only_test` dà 20 log uguali (stampa solo "captured write").
- Adder: 3 semi, 18 PASS su 18; chip rotto `sum + 1`: 18 UVM_ERROR con "expected" e valore sbagliato nel log; rigioco
  rifatto da me in una cartella nuova: `banco UVM: uscita 0, UVM_ERROR : 0 ..., PASS 18, FAIL 0` e `44 tick attivi, 0
  differenze` (uguale). Il registro del guscio ha 44 righe F, primo fronte a 5000 ps, `rst_n` a 1 a 25000: T = 5000 e
  T_ZERO = 5000 sono giusti (altrimenti `tick_da_fronti` si fermerebbe sul calendario). `rigioca` confronta tutte le
  uscite a ogni tick (`guscio.py` r. 281-292). Nel modo `rotto` il modello viene dal chip giusto e il banco usa la copia
  rotta: la differenza al tick 6 (modello 0x0, chip 0x1) prova che il confronto vede un chip sbagliato.
- MMU: 5 test con i controlli scritti; chip rotto: il file di `mmu_rotto` ha `^ 1` a r. 573, quello di `mmu` no; le
  differenze sono proprio sul bit 0 del PPN (`IFU MISMATCH [PA]: ... Whisper ppn=0xfe5dff vs DUT ppn=0xfe5dfe`); 622 su
  685. Il banco controlla davvero il chip.
- `tt-whisper-mmu` è pubblico: `git ls-remote` dà `ad5ce96d... refs/heads/main`, uguale al sottomodulo
  (`git ls-tree HEAD external/tt-whisper-mmu`); anche openc910 f3bbd357, mem-manager 585efffd, riescue c78c55ed e
  whisper 934df59a tornano.
- Messaggi del convertitore: rifatti da me per regfile (`rdata (e,9:15,9:20)`, Q2d) e regfile riscritto
  (`regfile_riscritto.mem`, Q5), uguali; le due regole sono in `FNX-IR-v2.md` §4 (r. 128-136 del contratto).
- MMU: memoria `fpga_ram.mem` (153,3 s, 3983 MiB nella prima corsa; 132,1 s, 4403 MiB da zero); con il `for` dentro un
  `initial` il convertitore si ferma su Q4 (`u5i/conv.log`, riga 694 di `u5i/mmu_init0.v`); con il blocco generate si
  ferma su D6 (154,5 s, 4363 MiB a mano; 177,2 s, 5045 MiB dallo script). `fpga_ram` alle righe 672, 843-871, 973-980
  di `mmu_unico.v`: giusto. 28 file (2 sono `.h`), 15.288 righe: giusto.
- La spiegazione del D6 è giusta, provata con un esperimento: un registro `always @(posedge gclk or negedge rst_b)` con
  `gclk` uscito da una cella `assign clk_out = clk_in` dà lo stesso errore (`registro s/q: reset attivo basso non
  scritto come negedge porta`); lo stesso registro col clock preso direttamente dalla porta passa (`top: 7 operazioni, 2
  registri`). Il codice: `forme_negedge.py` r. 129-130 (`direction == "INPUT"`) e `converti2.py` r. 239.
  "Quasi tutti i blocchi hanno il clock da una gated_clk_cell": 138 dei 142 `always @(posedge` della MMU usano un clock
  uscito da una cella (gli altri 4 sono le RAM, `PortAClk`/`CLK`).
- `memoria.py`: misura il massimo RSS del discendente più grande (`RUSAGE_CHILDREN` include nipoti attesi): fa quello
  che dice.
- `prova_mmu_init0.sh`: l'espressione trova una sola dichiarazione, `awk` aggiunge la riga dopo quella; il file
  `u5r/mmu_init0.v` r. 694 lo mostra. `rifai_banchi.sh`: `set -euo pipefail`, controllo che la riga del chip rotto della
  MMU ci sia una volta prima del `sed` (r. 104), sottomoduli controllati, sha256 delle intestazioni lz4, pacchetti a
  versione fissa e solo già compilati.
- `adder_rotto.sv` del repository è uguale a quello che `rigioca_adder.py` scrive nel modo `rotto` (`diff` vuoto); lo
  script non lo usa (serve come documento).
- Etichette: i numeri hanno etichetta (tabella "Tutti i numeri sono MISURATI", "STIMATO 1-2 h", "MISURATO, 2 corse",
  "MISURATO con l'orologio").

## Punti aperti (non provati né smentiti)

- I tempi di costruzione 72 s (regfile) e 144 s (MMU): i log non hanno tempi e i file non lo dicono; non controllabili.
- "Con il 3.13 di sistema manca `PyThreadState_GetUnchecked`": nessun log con quel messaggio in `/home/claude/agw`.
- "13-24 s l'uno" per i test della MMU torna con la prima corsa (`u5b`: 16, 13, 14, 14, 24 s dalle date dei file); nella
  corsa da zero `mmu_base_test` dura meno di 1 s e `mmu_ifu_test` 12 s. Non è un errore.
- La strada "ogni `gated_clk_cell` sostituita con un filo" (STIMATO 1-2 h) non è provata, come scritto.

## Risposte brevi

1. Quasi tutti i numeri tornano con i log e col codice (sopra). Non tornano: le conclusioni sul regfile (R1), il banco
   che usa UVM 1.2 di gchinna (R2), la copertura (R3), la cartella della cella (R4), l'intervallo di memoria (R5), e il
   confronto con la prima corsa per 20 semi (R7). Le etichette ci sono.
2. Sì per gli script (con le note di R5 e R7). Le prove col chip rotto di adder e MMU provano che il banco controlla il
   chip. Il conteggio "letture controllate 0" è giusto sui semi 1-20, ma è un caso: su 300 semi le letture controllate
   sono 38 e il chip del banco è sempre in reset (R1).
3. Sì per la MMU: la memoria senza valore iniziale e poi il D6 del clock da una cella sono provati (log e mio
   esperimento); la causa del D6 è quella scritta. Per il regfile la causa nel convertitore è giusta (Q2d, poi Q5), ma il
   motivo per scartarlo come prova di U5 ("non controlla nessun dato") è sbagliato (R1).
4. Nuovo: il reset del regfile mai pilotato (R1) e la copertura del regfile in Verilator (R3). Dimenticato: aggiornare
   la sezione in cima di `RICOGNIZIONE.md` (R6).

## Come ho seguito la skill

- Letti per intero: `review/SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `references/specialist-dispatch.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `greptile-triage.md` (inizio: nessuna PR, triage saltato), `design-checklist.md` (inizio: nessun file di interfaccia),
  tutte le liste in `specialists/` (testing, maintainability, security, performance, reliability,
  testing-reliability, data-migration, api-contract, simplification, state-machines, cross-cutting, targeted), e
  `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`.
- Eseguiti: `gstack-skill-start` (`SESSION_KIND: interactive`; la domanda sulla telemetria non l'ho fatta: sono un
  sotto-agente e non posso chiedere; resta spenta), `gstack-review-log --start` (review ed edge-case),
  `gstack-review-precision select --all-specialists` (`Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`),
  `gstack-gate-diff`, `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non disponibile:
  `APPROVAL_SOURCE_UNAVAILABLE`, base non su origin), `gstack-contributor-mode` (spento), `gstack-review-read`,
  `gstack-specialist-stats`, `gstack-review-precision gate` sul rilievo R1, `gstack-review-log --finish` per i due record.
- Base: il commit padre `52ff1a56^` al posto di `main`, come chiesto. PR type: mixed.
- Specialisti: il compito vieta altri agenti, quindi i 10 specialisti scelti (e reliability, testing-reliability,
  targeted) li ho applicati io, a mano, leggendo ogni lista. Risultati: testing → R1 (prova col chip rotto saltata su
  una deduzione sbagliata); security → nessun rilievo (download a commit fissi, sha256, pacchetti a versione fissa;
  nessun segreto); performance, data-migration, api-contract, design, state-machines → non applicabili (nessuna query,
  migrazione, API, interfaccia grafica o macchina a stati); maintainability → solo nota: `adder_rotto.sv` non è usato
  dagli script (avviso, non conta); simplification → niente da togliere; cross-cutting → R2, R3.
- Audit dei casi limite (a mano, come difensore e "chaos engineer"): semi oltre quelli provati (→ R1), valore iniziale
  delle variabili non pilotate (`+verilator+rand+reset+1`, → R1), assenza di z3 nel PATH (senza z3 `randomize()` fallisce
  con UVM_FATAL: lo script lo mette nel PATH, r. 20), memoria per processo (→ R5).
- Prove eseguite (QA, report-only, in `/home/claude/agw/rev-u5-gstack1/`): regfile seme 1 rifatto (uguale), 300 semi,
  6 semi con `rand+reset+1`, verbosità con `UVM_NO_DPI`, due conversioni del regfile, esperimento D6 con due file
  piccoli, rigioco dell'adder da capo (5 min 22 s), `git ls-remote`. Nessuna conversione della MMU rifatta.
- Gate edits: 1 listed, 1 read, 0 findings — 0 kept, 0 restored, 0 open (RH-13 `# noqa: E402` in `rigioca_adder.py`
  r. 16-17: import dopo `sys.path`, giustificato; gli altri 3 della lista sono in `lab/rtl-fpga/g1-g2/`, fuori
  bersaglio).
- Revisore esterno: Codex non è installato (`CODEX_MODE: not_installed`, outside coverage non disponibile); il compito
  vieta di lanciare altri agenti: il revisore esterno lo lancia chi mi ha chiamato.
- Nessun file del repository cambiato tranne questo rapporto; nessun commit.

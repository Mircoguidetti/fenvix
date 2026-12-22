# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 4 (22/12/2026)

## Bersaglio

- `git diff 9e8df0f1 70d2f967 -- lab/rtl-fpga/g0-u0/u5`: le correzioni del giro 3. Sono 4 file, 47 righe aggiunte e 25
  tolte: `RICOGNIZIONE.md`, `banchi/RISULTATI.md`, `banchi/prova_regfile_reset.sh` e
  `banchi/risultati/regfile-reset.txt`. Fra 70d2f967 e `HEAD` la cartella `u5/` non cambia.
- Ho letto per intero anche il resto di `u5/` e i rapporti dei giri 1-3 (`33-` ... `38-`).
- Ho confrontato con i log in `/home/claude/agw/u5b`, `u5r`, `u5r/regfile-reset` (1203 file), `rfreset.log`,
  `rfreset2.log` e `d6`, con il sorgente e la guida di Verilator 5.054 e con `n5-clock/fnxir2` (`forme_negedge.py`,
  `converti2.py`).
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack4/`. Non ho rifatto la conversione intera della MMU.

## Domande

1. Le correzioni risolvono i rilievi dei giri 1-3, con testi veri?
2. Ogni numero di `RISULTATI.md` è sostenuto da un file o da una misura?
3. Gli script fanno quello che dice il testo?
4. Ci sono errori nuovi?

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 3 |

Formato gstack: `Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Tutti e tre i rilievi riguardano il
testo. Nessuno cambia un numero misurato o una conclusione. Gli script non hanno errori di comportamento provati.
Poiché non c'è nessun CRITICAL, `gstack-review-precision gate` non serviva.

## Rilievi (tutti provati)

### R1 — BASSO: "135 blocchi `always` su 137 da riscrivere" è sbagliato: i blocchi sono 136, e da riscrivere ce ne sono 131

Dove: `RISULTATI.md` r. 134-135: "(MISURATO, 22/12, `/home/claude/agw/d6`; revisore esterno del giro 3: 135 blocchi
`always` su 137 da riscrivere)".

Il numero viene dal rapporto `38-` ("135 dei 137 blocchi `always @(posedge ...)` hanno un clock uscito da
`gated_clk_cell`", "solo i 2 di `fpga_ram`, `PortAClk`, hanno già una porta"). Nessun file lo sostiene, e due conteggi
miei dicono un'altra cosa.

Prova, `u5r/mmu_unico.v`:

- `grep -c "always @(posedge" mmu_unico.v` dà **137**. Però conta anche 6 righe di commento: per esempio r. 711
  `//always @(posedge PortAClk)`, e r. 5772, 7208, 7216, 7224, 13759 (`grep -n ... | grep -c "//"` dà 6). Non conta
  invece la forma `always@(posedge CLK)` senza spazio dei due `ct_f_spsram_*`.
- I blocchi veri, cioè senza i commenti e con ogni spaziatura, sono **136**. Metodo 1: `rev-u5-gstack4/clk.py`
  (Python, legge ogni modulo con le sue porte di ingresso e le istanze di `gated_clk_cell`). Metodo 2: `awk` per
  modulo e clock (`always_per_modulo.txt`). Tutti e due danno lo stesso risultato:
  - **131** blocchi hanno il clock da un'uscita `clk_out` di `gated_clk_cell`;
  - **5** hanno già una porta di ingresso del loro modulo: `fpga_ram` `PortAClk` (1), `ct_f_spsram_256x196` `CLK`
    (1), `ct_f_spsram_256x84` `CLK` (1), `ct_mmu_dutlb_read` `dplru_clk` e `dutlb_clk` (2; r. 131-132 del modulo:
    `input dplru_clk; input dutlb_clk;`).
- I due blocchi di `ct_mmu_dutlb_read` passano la regola così come sono. Lo dice `forme_negedge.py` r. 130: guarda
  `direction == "INPUT"` della variabile nel suo modulo. L'ho anche provato con un modulo piccolo
  (`rev-u5-gstack4/d6/porta_da_filo.v`): un sottomodulo con `always @(posedge c or negedge rst_b)`, con `c` porta di
  ingresso legata nel padre a un filo `assign g = clk`. Il convertitore passa (`cima2: 7 operazioni, 2 registri`,
  uscita 0).

Perché pesa poco: la strada resta la stessa (uno script nostro riscrive i blocchi), la stima resta 1-2 h e "quasi
tutti" (r. 126-127) è vero (131 su 136). Cambia solo il numero citato.

Correzione: "131 blocchi `always` su 136 da riscrivere (5 hanno già una porta)". Oppure togliere il numero.

### R2 — BASSO: "sono state fatte una volta" non vale per `prova_regfile_reset.sh`: è girato due volte

Dove: `RISULTATI.md` r. 17-19: "le due prove aggiunte dopo (`prova_regfile_reset.sh` e `prova_mmu_init0.sh`) usano
quella cartella e sono state fatte una volta, con il loro script".

Prova:

- `rfreset.log` è delle 08:47 e ha 4 righe nel formato vecchio.
- `rfreset2.log` è delle 09:07 e ha le 4 righe nuove più `FINE 0`. Anche i 1200 log di `u5r/regfile-reset/` sono
  delle 09:07 (`ls --time-style=full-iso`, ultimo `rotto-rand-300.log` alle 09:07:23).
- Tolta la parte nuova (`sed 's/; senza addr=15.*//' rfreset2.log`), le due corse danno le stesse righe di
  `rfreset.log`: `diff` mostra solo la riga `FINE 0`.

Quindi lo script è girato due volte e ha dato gli stessi numeri. Questo è a favore del testo, ma la frase è falsa.
`prova_mmu_init0.sh` invece è girato una volta (`u5r-init0.log`, 07:12).

Correzione: "`prova_regfile_reset.sh` due volte, con gli stessi numeri; `prova_mmu_init0.sh` una volta".

### R3 — BASSO: il "Risultato in breve" dice ancora "serve una correzione del convertitore"; i punti 1 e 2, corretti, ne chiedono due per ciascun chip

Dove: `RISULTATI.md` r. 44-46: "Il regfile e la MMU sono fermati da due regole volute del convertitore di N5 (variabile
di interface scritta in un blocco con fronte; memoria senza valore iniziale): serve una correzione del convertitore".

Prova, dallo stesso file:

- r. 127-128, punto 1: "per la MMU servono due cose nel convertitore di N5 ... la memoria senza valore iniziale e il
  clock che passa da una cella che lo copia".
- r. 141-143, punto 2, corretto in questo giro: "nel convertitore di N5 servono **due** correzioni".
- Per la MMU c'è una seconda fermata misurata, D6. `risultati/mmu-init0.txt`: "registro
  x_ct_mmu_iutlb/x_ct_mmu_iplru/refill_num_index: reset attivo basso non scritto come `negedge porta` ... (D6)".
  Il riassunto non la nomina.

La riga non fa parte del diff: è rimasta com'era. Ora però contraddice i due punti corretti, ed è la prima cosa che si
legge. È lo stesso tipo di errore di R2 del giro 3 (chiedere al padrone di N5 meno di quello che serve), ma qui i
punti 1 e 2 dicono già il giusto.

Correzione: "serve correggere il convertitore (un file di N5): per il regfile la variabile di interface e la memoria,
per la MMU la memoria e il clock che passa da `gated_clk_cell` (D6)".

## Corretti (rilievi dei giri 1-3, controllati con la prova)

- **Giro 3, esterno R1 (ALTO) e gstack R1 (MEDIO), `+verilator+rand+reset+1`: corretto.** R. 36-41,
  `RICOGNIZIONE.md` r. 28-30 e l'intestazione di `prova_regfile_reset.sh` r. 4-7 ora dicono "tutto a 1".
  - Sorgente: `verilated.cpp` r. 607 `VL_SCOPED_RAND_RESET_I`, corpo r. 608-616 (`if (randReset == 0) return 0;
    IData data = ~0; if (randReset != 1) { // if 2, randomize`). È proprio la funzione che usa il banco costruito:
    in `u5r/regfile/.obj_dir/*.cpp` ci sono 7 `VL_SCOPED_RAND_RESET_I`, 10 `_Q`, 2 `_W` e nessun `VL_RAND_RESET_I`.
  - Guida: `exe_sim.rst` r. 119-124 ("1 = Reset to all-ones. 2 = Randomize"). Versione: `verilated_config.h` dice
    `5.054 2026-11-01` e `git describe` dà `v5.054`.
  - **Il 38 + 39, contato da me in un secondo modo** (`rev-u5-gstack4/conta.py`, Python; lo script del progetto
    usa `grep`). Per ogni seme ho preso le letture controllate (tempo, indirizzo, valore atteso):
    - con l'opzione, tolte quelle `addr=15` con atteso `0xff`, restano 38 letture. **In tutti i 300 semi** sono
      identiche alle 38 letture controllate senza l'opzione (1 giusta + 37 differenze; semi diversi: 0). Quindi
      sono proprio quelle della sequenza;
    - le 39 di `addr=15`/`0xff` (in 38 semi) senza l'opzione non ci sono. Quindi non vengono da una scrittura vera
      della sequenza;
    - la prima transazione è una scrittura a 10000 ps in 300 log `giusto-rand` su 300. Nei log `giusto-senza` lo è
      in 0 su 300 (lì la prima transazione è a 30000 o 50000 ps). Questa è la scrittura finta;
    - chip rotto con l'opzione: 77 differenze in 73 semi, di cui 38 vere in 35 semi. Ogni `actual` è `~atteso`.
  - Valore 2: `rev-u5-gstack3/rr2/` dà 23 `mismatch at` in 20 file, tutti `actual=0x0`. Torna con "23 differenze in
    20 semi" (r. 41-42).
- **Giro 3, gstack R2 (MEDIO), le due correzioni per il regfile: corretto** nel punto 2 (r. 141-144). I log lo
  confermano: `u5r/conv-regfile.log` si ferma su "variabile di interface ... rdata ... (Q2d)",
  `conv-regfile-riscritto.log` su "memoria senza valore iniziale ... regfile_riscritto.mem". Resta solo il
  riassunto (R3 qui sopra).
- **Giro 3, esterno R2 (MEDIO), il filo dritto al posto di `gated_clk_cell`: corretto.** L'ho rifatto io
  (`rev-u5-gstack4/d6/`):
  - `filo.v` (`assign c2 = clk; always @(posedge c2 or negedge rst_b)`): uscita 2, "ERRORE: registro q: reset attivo
    basso non scritto come `negedge porta` ... (D6 ...)";
  - `sotto.v`/`cima`: uscita 0, e `cima.fnx2` è uguale byte per byte a `/home/claude/agw/d6/cima.fnx2`.
  - La strada scritta ora (il clock d'ingresso della cella, "che è una porta del loro modulo") è vera: in tutte le
    20 istanze di `gated_clk_cell` di `mmu_unico.v` `clk_in` è una porta di ingresso del modulo che la contiene
    (`clk.py`: 20 su 20).
  - Passa anche con due livelli di moduli sotto la cima (`tre_livelli.v`, `cima3`: uscita 0).
  - La cella è `assign clk_out = clk_in;` (`mmu_unico.v` r. 540-573), quindi cambiare il clock non cambia il
    comportamento.
  - Resta da correggere solo il numero citato (R1 qui sopra).
- **Giro 3, gstack R3 (BASSO), 35 → 34: corretto** (r. 166: "35 semi ... ricontati nel giro 2: 34").
- **Giro 3, gstack R4 ed esterno R3 (BASSO), "rifatto da zero": corretto** (r. 16-19: la frase vale solo per
  `rifai_banchi.sh`, e `grep -c prova_ rifai_banchi.sh` dà 0). Resta il dettaglio "una volta" (R2 qui sopra).
- **Giro 3, gstack R5 (BASSO), una cartella che non esiste: corretto.** R. 12 dello script. Prova eseguita:
  - senza argomenti: messaggio `uso: ... (manca CARTELLA/regfile/.obj_dir)` e uscita 1;
  - con una cartella che non esiste: lo stesso messaggio, uscita 1;
  - con una cartella vuota: lo stesso messaggio, uscita 1, cartella ancora vuota.
  - `ls / | grep -c regfile-reset` dà 0. Con `set -u` e zero argomenti il controllo non arriva a leggere `$1`
    (si ferma prima, su `[ $# -ge 1 ]`).
- **Tabella "Revisioni", riga 3:** i conteggi tornano con i rapporti: gstack 0/0/2/3 (`37-`), esterno 0/1/1/1 (`38-`).
- **Giri 1-2:** il giro 3 li aveva già controllati. Questa correzione non li tocca, e ne ho ricontrollato alcuni a
  campione:
  - r. 129, cartella `gen_rtl/clk/rtl`;
  - r. 102, 3,9-4,3 e 4,3-4,9 GiB;
  - r. 96, 2 + 2 semi della prima corsa;
  - r. 24-27 e 72-74, UVM della MMU e dell'adder;
  - r. 95, 17 min;
  - r. 52, 0,03 s;
  - r. 76-77, Python 3.13;
  - `rigioca_adder.py` r. 24, `abspath`;
  - `rifai_banchi.sh` r. 11, 3,9-4,3 GiB;
  - `RICOGNIZIONE.md` r. 14-18.

## Confermati (numeri e script, con la prova)

- `risultati/regfile-reset.txt` è uguale byte per byte a `u5r/regfile-reset/riassunto.txt` (`diff`: nessuna
  differenza) e alle 4 righe di `rfreset2.log`.
- **Lo script fa quello che dice, provato da capo a fondo.** Ho fatto una copia vera della cartella del regfile in
  `rev-u5-gstack4/w2/` e ho lanciato `prova_regfile_reset.sh` con N=30. Risultato:
  - uscita 0, il chip rotto è stato costruito e il riassunto ha il formato nuovo;
  - i 60 log del chip giusto sono uguali byte per byte a quelli salvati in `u5r/regfile-reset/`;
  - i 60 del chip rotto differiscono solo nella riga con il percorso di `uvm_test_runner.svh`;
  - nella copia, `diff -r` dei `tb/` mostra solo la r. 14 (`~mem`).
- Le due righe nuove del conteggio (r. 39-40) tolgono solo `addr=15` con atteso `0xff`. Il commento dice già che il
  numero è per difetto. Il conteggio Python dà gli stessi numeri: 38/0 per il chip giusto, 38 in 35 semi per il
  rotto.
- `risultati/mmu-init0.txt` è uguale a `/home/claude/agw/u5r-init0.log`.
- Segreti: il diff non contiene chiavi né token (`grep -iE "token|secret|api[_-]?key|password|ghp_|sk-|PRIVATE KEY"`
  sul diff: niente).

## Aperti

- Il fallimento di `filo.v` su D6 non ha un log salvato in `/home/claude/agw/d6`: lì ci sono solo `filo.v`, `sotto.v`
  e `cima.fnx2`. L'ho rifatto io e il risultato è quello scritto nel testo (`rev-u5-gstack4/d6/filo.log`). Non è un
  errore, ma conviene salvare l'uscita insieme alla prova.
- Restano aperti, come il testo già dice: i 72 s della prima costruzione del regfile, senza log; il modello della MMU
  con la RAM a 0, da controllare quando la conversione arriverà alla fine.
- **Incidente nelle mie prove, già sistemato.** Il primo tentativo della prova da capo a fondo l'ho fatto con una
  cartella di collegamenti (`w/regfile` → `u5r/regfile`). Lo script ha fatto `cp -r` del collegamento, quindi
  `regfile-reset/rotto` era lo stesso `u5r/regfile`. Così `sed` ha cambiato `u5r/regfile/tb/regfile.sv` (`~mem`) e
  lo script ha cancellato e ricostruito `u5r/regfile/.obj_dir` con il chip rotto. I log salvati non sono stati
  toccati (`find u5r -newer`: solo `regfile/`, `regfile/tb/regfile.sv` e `.obj_dir`). Cosa ho fatto per rimettere a
  posto:
  - `git checkout -- tb/regfile.sv` nel clone (`git status` pulito, r. 14 `vif.rdata <= mem[vif.addr];`);
  - la costruzione rifatta con il comando esatto di `rifai_banchi.sh` r. 48-50 (76 s,
    `rev-u5-gstack4/ripristino-build.log`);
  - i semi 1-300, con e senza l'opzione: **600 log su 600 uguali byte per byte** a quelli salvati
    (`rev-u5-gstack4/ripristino/`), e il seme 1 uguale anche a `u5r/regfile-reg_test-1.log`.

  L'eseguibile di `u5r/regfile` adesso è questa costruzione delle 09:23, non quella delle 06:24. Dà però le stesse
  uscite. Non lo conto come errore dello script: lo script chiede la cartella di `rifai_banchi.sh`, dove `regfile` è
  una cartella vera.

## Risposte brevi

1. Sì. Tutti i rilievi del giro 3 sono corretti con testi veri, e l'ho controllato sui log, sul sorgente di Verilator
   e con prove nuove. Restano tre piccoli resti nel testo: il numero 135/137 (R1), "una volta" (R2) e il riassunto
   con "una correzione" (R3).
2. Sì, tranne "135 su 137", che nessun file sostiene ed è smentito dal mio conteggio: 131 su 136 (R1). Tutti gli
   altri numeri nuovi (38, 39, 35, 23 in 20, r. 608-616) tornano con i log, rifatti in un secondo modo.
3. Sì. `prova_regfile_reset.sh` si ferma bene se gli argomenti sono sbagliati. Con la cartella giusta rifà gli stessi
   log byte per byte (30 semi).
4. Solo errori piccoli nel testo (R1-R3, BASSO). Nessun errore di comportamento.

## Come ho seguito la skill

- **Letti:** `review/SKILL.md`, `sections/full-workflow.md` (Step 3-5.8), `sections/review-army.md`, la lista attiva
  stampata da `gstack-review-precision select --markers`. `edge-case-audit.md`, `plan-completion.md`,
  `shared-code-reuse.md`, `references/*` e le liste in `specialists/` sono gli stessi file della stessa
  installazione dei giri 1-3.
- **Eseguiti:**
  - `gstack-skill-start`: `SESSION_KIND: interactive`, `TELEMETRY: off`. La domanda sulla telemetria non l'ho
    fatta: sono un sotto-agente e non posso chiedere, e non ho cambiato la configurazione.
  - `gstack-contributor-mode detect`: spento.
  - `gstack-review-log --start`, per review e per edge-case.
  - `gstack-review-precision select --diff-base 9e8df0f1 --all-specialists --markers`: "Dispatching 10 specialists:
    security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
    simplification, cross-cutting.", `REVIEW_MODE: multi-agent`.
  - `gstack-gate-diff 9e8df0f1`: `GATE_SUMMARY: listed=0 eligible=0`.
  - `gstack-banned-terms`: nessuna lista.
  - `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, perché la base non è su `origin`.
  - `gstack-learnings-search`: 1 voce, su `g1-g2`, che non c'entra.
  - `gstack-review-read`, `gstack-specialist-stats`.
  - `gstack-codex-probe preflight --native-review`: `CODEX_MODE: not_installed`, quindi la voce esterna di gstack
    (`gstack-outside-voice --pass edge-case`) non è partita. È copertura che manca: il revisore esterno lo lancia chi
    mi ha chiamato.
  - `gstack-review-log --finish` per i due record.
- **Base:** gli strumenti di gstack confrontano con l'albero di lavoro, quindi vedono anche altre cartelle (37 file).
  Ho guardato solo `u5/`. `Gate edits: none detected (0 listed, 0 read; patterns:
  RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)`.
- **Specialisti:** in questa sessione non ho lo strumento per lanciare altri agenti. Ho applicato io i 10 specialisti
  e l'audit dei casi limite (come difensore e "chaos engineer"):
  - testing: conteggio rifatto in un secondo modo (`conta.py`), prova da capo a fondo dello script;
  - cross-cutting: R1, R2, R3 (numeri e frasi da controllare contro altri punti e contro i log);
  - casi limite e affidabilità: argomenti sbagliati dello script, e i conteggi quando un log non c'è
    (`grep -vc` dà 0);
  - security: nessun rilievo (nessun segreto, nessun download nuovo);
  - maintainability e simplification: niente;
  - performance, data-migration, api-contract, design, state-machines: non riguardano questi file.
- Nessun file del repository cambiato tranne questo rapporto. Nessun commit, nessun push.

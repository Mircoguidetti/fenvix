# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 2 (22/12/2026)

## Bersaglio

- `git diff 52ff1a56 3c2a8e0b -- lab/rtl-fpga/g0-u0/u5` (correzione del giro 1: 4 file, 44 righe aggiunte, 21 tolte):
  `RICOGNIZIONE.md`, `banchi/RISULTATI.md`, `banchi/rifai_banchi.sh`, `banchi/rigioca_adder.py`.
- Letti per intero anche gli altri file di `lab/rtl-fpga/g0-u0/u5/` (`prova_mmu_init0.sh`, `memoria.py`,
  `risultati/*.txt`) e i rapporti del giro 1 (`33-review-u5-banchi-giro1.md`, `34-revisore-esterno-u5-banchi-giro1.md`).
  Fra `3c2a8e0b` e `HEAD` (28fe850f) la cartella `u5/` non cambia (`git diff --stat` vuoto).
- Confronti: log in `/home/claude/agw/u5b`, `u5r`, `u5i`; prove del giro 1 in `rev-u5-gstack1` e `rev-u5-est1`.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack2/`.

## Domande

1. La correzione risolve ogni rilievo del giro 1 (gstack ed esterno), con testi veri e sostenuti da prove?
2. Le frasi nuove (reset del regfile mai pilotato, 300 semi, copertura, UVM della MMU, memoria 3,9-4,9 GiB, 17 minuti,
   Python 3.13, percorsi assoluti in `rigioca_adder.py`) sono vere?
3. Ci sono errori nuovi?

## Esito: NON PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 |
| MEDIO | 1 |
| BASSO | 3 |

Formato gstack: `Pre-Landing Review: 5 issues (1 critical, 4 informational)`. Il rilievo ALTO è un CRITICAL per gstack
(conclusione sbagliata provata). Ho lanciato `gstack-review-precision gate` su di lui: `[CRITICAL] (confidence: 9/10,
blocking: yes) lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md:123`.

## Rilievi (tutti provati)

### R1 — ALTO: il banco del regfile si può usare senza cambiare nessun file; il punto 2 dice il contrario e lo toglie da U5

Dove: `RISULTATI.md` r. 122-125: "Per usarlo servirebbe un banco cambiato (una riga che mette `rst_n` a 1 dopo qualche
ciclo), cioè non più il banco pubblico così com'è: lo lascio fuori da U5". Stessa radice: la colonna "Chip rotto" della
r. 41 ("`rdata <= ~mem`, 20 semi, 0 UVM_ERROR (il banco non lo vede)").

Prova: ho usato l'eseguibile della corsa da zero (`u5r/regfile/.obj_dir/Vtb_top`, file del banco non cambiati) con gli
stessi argomenti dello script, più l'opzione di Verilator `+verilator+rand+reset+1`. Con quell'opzione le variabili mai
scritte partono a 1, quindi anche `rst_n`. Ho fatto girare i semi 1-300 (`rf/rr1/`):

```
base: letture 755 saltate 717 matched 1  mismatch 37 semi_con_errori 34 semi_fatal 0
rr1:  letture 755 saltate 678 matched 77 mismatch 0  semi_con_errori 0  semi_fatal 0
```

Ho fatto lo stesso col chip rotto del revisore esterno (`rev-u5-est1/regrotto`, unica differenza `vif.rdata <=
~mem[vif.addr]`, `diff` provato), in `rf/rotto-*`:

```
rotto-base: letture 755 saltate 717 matched 1 mismatch 37 semi_con_errori 34
rotto-rr1:  letture 755 saltate 678 matched 0 mismatch 77 semi_con_errori 73
```

Per esempio il seme 22 dà `mismatch at addr=7: expected=0x82, actual=0x7d`.

Quindi il banco pubblico, così com'è e con un'opzione di Verilator al momento della corsa (come `+verilator+seed`),
controlla 77 letture su 300 semi. Col chip giusto dà 0 errori. Col chip rotto dà errori in 73 semi. Senza l'opzione, il
chip rotto e quello giusto danno gli stessi 37 errori, perché il chip resta in reset: per questo "il banco non lo vede".
Non serve nessuna riga nuova nel banco.

È la stessa regola che il documento usa altrove: "senza cambiare i loro file" vale anche con variabili di `make` e con
una lista di file nostra (r. 29, 57-62). Il dato era già nella tabella (r. 41: "con `+verilator+rand+reset+1` il seme 22
dà `matched: 0x82`"), ma il punto 2 conclude il contrario.

Perché pesa: il regfile è l'unico dei tre banchi con un flusso di copertura in Verilator (r. 18-20). Il criterio di U5
è "stesso esito e stessa copertura" (`PIANO-v4.md` r. 479). Toglierlo da U5 su una premessa falsa è una decisione presa
su un dato sbagliato. Il convertitore lo ferma comunque oggi (interface, r. 41), ma quello è un altro motivo, già
scritto a parte.

Correzione: nel punto 2 scrivere che basta `+verilator+rand+reset+1` (dati sopra), senza cambiare file. Nella colonna
"Chip rotto" scrivere che con quell'opzione il banco vede `~mem` (73 semi su 300). La scelta di tenere o togliere il
regfile da U5 va poi rifatta su questi dati.

### R2 — MEDIO: la riga dell'adder dice ancora che usa UVM 1.2 di `gchinna`

Dove: `RISULTATI.md` r. 63-64: "`adder`: `make compile UVM_HOME=... VERILATOR=verilator`, così com'è, con UVM 1.2 di
`gchinna/uvm-1.2` a3cb9113 e `uvm-verilator` 5d72b661". Il rilievo MEDIO del giro 1 (gstack R2, che cita questa riga;
esterno, punto 1 dei corretti) è stato corretto solo nella sezione in cima (r. 21-24). Ora il documento si contraddice:
la r. 23 dice "l'adder usa invece UVM di `uvm-verilator`". La tabella "Revisioni" (r. 145) dà la correzione come fatta.

Prova: `grep -c uvm12 u5r/adder-build.log` dà 0. La r. 1 di quel log usa solo `+incdir+/home/claude/agw/u5r/uvmvlt/src`
e `.../uvmvlt/src/uvm_pkg.sv`. Invece `grep -c "uvm12/src" u5r/mmu-build.log` dà 5. `rifai_banchi.sh` r. 72 passa
`UVM_HOME=$U` (r. 45: `U=$W/uvmvlt/src`), e `UVM_ROOT=$W/uvm12` va solo alla MMU (r. 98). Anche la riga della MMU
(r. 65-72) non dice ancora quale UVM usa: l'esterno del giro 1 l'aveva notato.

### R3 — BASSO: i semi con errori falsi sono 34, non 35

Dove: `RISULTATI.md` r. 41 ("37 `mismatch ... actual=0x0` (UVM_ERROR) in 35 semi") e r. 145 ("errori falsi su 35 semi
su 300"). Il numero viene dal rapporto gstack del giro 1, che lo contava male.

Prova: rifatti i 300 semi (`rf/base/`). `grep -l "mismatch at" base/*.log | wc -l` dà 34, e anche i log con
`UVM_ERROR` diverso da 0 sono 34. Le 37 righe vengono da 31 semi con 1 differenza e 3 semi (155, 226, 281) con 2.
Nella cartella del giro 1 ci sono 35 file `seme-*.log`, ma uno è il seme 113, che non ha differenze: è l'unica lettura
giusta (`addr=5 matched: 0x0`). I 35 log del giro 1 sono uguali ai miei, salvo le righe del tempo. Le altre cifre sono
giuste (755, 717, 1, 37; primo errore al seme 22).

### R4 — BASSO: l'intestazione di `rifai_banchi.sh` ha ancora la vecchia forchetta della memoria

Dove: `rifai_banchi.sh` r. 11 (riga cambiata in questa correzione): "conversione della MMU 2-2,5 min e 4-4,5 GiB". Lo
script fa solo la conversione del chip vero (la RAM a 0 è in `prova_mmu_init0.sh`). Misurato: 3983 MiB (3,89 GiB,
`u5b`) e 4403 MiB (4,30 GiB, `u5r`), che `RISULTATI.md` r. 91 ora scrive giusto come "3,9-4,3 GiB". La tabella
"Revisioni" dà la "forchetta della memoria" come corretta. Il tempo (132 e 153 s) sta in "2-2,5 min".

### R5 — BASSO: i punti di "Cosa serve dopo" sono in ordine 1, 2, 4, 3

Dove: `RISULTATI.md` r. 126 ("4. **Quando la conversione...**") viene prima della r. 129 ("3. **La memoria del
convertitore conta:**"). In Markdown una lista numerata usa solo il primo numero, quindi a schermo il punto "4" diventa
3 e il "3" diventa 4. Chi legge il testo grezzo, o cita "punto 3", trova un punto diverso da chi legge la pagina.

## Punti confermati (con la prova)

- **Reset mai pilotato:** `grep -rn rst_n` in tutto il clone del regfile trova in `tb/` solo `tb/regfile_if.sv:5:
  logic rst_n;` e le letture in `tb/regfile.sv:6-7`. Gli altri `rst_n` sono in `rtl/fifo_ext_hshake*.sv` e
  `rtl/cdc_sync_reg.sv`, che non sono nella lista dei file. `tb/tb_top.sv` non lo scrive. Il `Makefile` del banco non ha
  `rand+reset` (`run`: solo `+UVM_TESTNAME`, `+verilator+quiet`, `+verilator+seed`). "Verilator lo tiene a 0" è vero:
  col valore di default tutte le 37 differenze hanno `actual=0x0`, e con `rand+reset+1` spariscono (R1).
- **300 semi:** 755 letture, 717 saltate, 1 giusta, 37 differenze, primo errore al seme 22 con `expected=0x82,
  actual=0x0`, tutte `actual=0x0`. Rifatti da me, uguali al giro 1 (salvo i semi: R3). Il seme 22 con `rand+reset+1`
  dà `matched` e UVM_ERROR 0.
- **Copertura:** `Makefile` del regfile r. 36-38 (`VERILATOR_COV := --coverage --coverage-user`), r. 68
  (`coverage`) e r. 76 (`functional_coverage`); `tb/reg_coverage.svh:6: covergroup cg_reg_transaction`. MMU:
  `Makefile` r. 362 `ifeq ($(SIM),vcs)`, r. 366 `ifeq ($(COV),1)`, r. 367 `+define+MMU_COVERAGE`, r. 372 `endif`
  (giusto "r. 362-372"); i covergroup della MMU (`sv/coverage/mmu_coverage_pkg.sv`) senza quella definizione non si
  compilano. Adder: `grep -rniE "covergroup|coverage"` (senza `obj_dir` e `.git`) non trova niente.
- **UVM della MMU:** `gchinna/uvm-1.2` a3cb9113 è lo stesso commit di `mercato/uvm/prepara.sh` r. 32; la MMU lo usa
  (`mmu-build.log`, 5 righe `uvm12/src`). L'adder usa `uvmvlt/src` (`adder-build.log` r. 1). Giusto in r. 21-24,
  sbagliato in r. 63 (R2).
- **Memoria:** 3983 MiB (3,9 GiB) e 4403 MiB (4,3 GiB) sul chip vero; 4363 MiB (4,26 GiB) e 5045 MiB (4,93 GiB) con
  la RAM a 0 (`risultati/mmu-init0.txt`). Quindi "3,9-4,3" e "4,3-4,9" sono giusti. `memoria.py` usa `RUSAGE_CHILDREN`
  (massimo del figlio più grande), quindi la frase "il massimo RSS è per processo" è giusta.
- **17 minuti:** la cartella `u5r` nasce alle 06:23:12 (`stat`, creata dallo script, r. 18) e `risultato.txt` è scritto
  l'ultima volta alle 06:40:13, cioè 17 min. `conv-mmu-init0.log` è delle 07:09-07:12: è un'altra corsa
  (`prova_mmu_init0.sh`), fuori dai 17 min. **92 s** per il regfile: `regfile.f` alle 06:23:20,5 e `Vtb_top` alle
  06:24:52,4.
- **Python 3.13:** il `python3` del PATH è `/usr/local/bin/python3` 3.13.18, e le sue intestazioni sono in
  `/usr/local/include/python3.13`. `nm -D` trova `PyThreadState_GetUnchecked` così: 3.11 → 0, 3.12 → 0, 3.13 → 1.
  pybind11 3.1.0 lo chiama (`pybind11/detail/internals.h:150`). Prova piccola (`py/t.c`): con le intestazioni 3.13 e
  `libpython3.11` dà `undefined reference to 'PyThreadState_GetUnchecked'`; con le intestazioni 3.11 il simbolo non è
  dichiarato. La frase nuova è vera. Nota: il `PY_SHLIB` di default del Makefile (`/usr/lib64/libpython3.11.so.1.0`,
  r. 152) su questa macchina non c'è; la frase non dice di averlo visto in un log, quindi non è un errore.
- **Percorsi assoluti in `rigioca_adder.py`:** l'ho lanciato con percorsi relativi (`../u5r/adder ../u5r/uvmvlt/src
  rig-rel`, da `rev-u5-gstack2/`). Risultato: `banco UVM: uscita 0, UVM_ERROR : 0 UVM_FATAL : 0, PASS 18, FAIL 0`, `44
  tick attivi, 0 differenze`, rc 0, in 6 min 18 s. Al giro 1 la stessa prova dava `FileNotFoundError`. Tutti i percorsi
  costruiti dopo la r. 24 partono da `clone`, `uvm` o `d`, che ora sono assoluti.
- **`RICOGNIZIONE.md`:** la sezione in cima ora dice cosa è stato verificato il 22/12 e dove (r. 14-18), e la frase su
  `tt-whisper-mmu` ("letto dal commento in `.gitmodules`, l'accesso non era stato provato") segue il punto aperto
  dell'esterno. L'aggiornamento (r. 25-27) è giusto (salvo R1 per la conclusione, che sta in `RISULTATI.md`).
- **Altre correzioni del giro 1 fatte e giuste:** cella `gen_rtl/clk/rtl/gated_clk_cell.v` (r. 118); prima corsa con
  2 + 2 semi (r. 86); `mmu_base_test` da 0,03 s (r. 43; misurati 0,029 e 0,043 s); "3 semi (dati diversi)" (r. 42);
  punto 4 sul modello con la RAM a 0 (r. 126-128); nota sulle altre prove (r. 110-111). I conteggi del giro 1 nella
  tabella "Revisioni" (gstack 0/1/2/4, esterno 0/0/2/6) tornano coi due rapporti.

## Punti aperti

- I 72 s di costruzione del regfile della prima corsa non hanno un log (scritto come aperto dall'autore; 92 s da zero
  confermati).
- Che il modello della MMU con la RAM a 0 parta da 0: si potrà vedere solo quando la conversione arriverà alla fine
  (scritto come aperto).

## Risposte brevi

1. No, non tutti. L'ALTO del giro 1 è corretto nei fatti (reset mai pilotato, errori falsi), ma la nuova conclusione
   del punto 2 è smentita dai dati (R1). Il MEDIO sull'UVM dell'adder è corretto in cima, ma la riga di r. 63 è rimasta
   (R2). La forchetta della memoria è corretta in `RISULTATI.md` ma non nell'intestazione dello script (R4). Gli altri
   rilievi sono corretti.
2. Sì, tutte le frasi controllate sono vere: reset mai pilotato, 300 semi (salvo 35 → 34, R3), copertura, UVM della
   MMU, memoria 3,9-4,3 e 4,3-4,9 GiB, 17 minuti, 92 s, Python 3.13 e percorsi assoluti (provati con un comando ciascuna,
   sopra).
3. Sì, ci sono errori nuovi: R1 (conclusione del punto 2), R3 (conteggio dei semi), R5 (ordine dei punti).

## Come ho seguito la skill

- Letti per intero: `review/SKILL.md`, `sections/preamble.md`, `sections/full-workflow.md`,
  `sections/plan-completion.md`, `sections/review-army.md`, `checklist.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`, `references/specialist-dispatch.md`. Gli altri (`edge-case-audit.md`,
  `shared-code-reuse.md`, le liste in `specialists/`, `greptile-triage.md`, `design-checklist.md`) li ho applicati come
  al giro 1 (stessi file, stessa installazione).
- Eseguiti: `gstack-skill-start` (`SESSION_KIND: interactive`, `TELEMETRY: off`; non ho fatto la domanda sulla
  telemetria perché sono un sotto-agente e non posso chiedere). Poi `gstack-contributor-mode detect` (spento),
  `gstack-review-log --start` (review ed edge-case), `gstack-review-precision select --all-specialists` (`Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting.`, PR type mixed), `gstack-gate-diff 52ff1a56`, `gstack-banned-terms` (nessuna lista),
  `gstack-approval-classes` (`APPROVAL_SOURCE_UNAVAILABLE`, base non su origin), `gstack-specialist-stats`,
  `gstack-learnings-search` (nessuna), `gstack-review-read`, `gstack-codex-probe preflight` (`CODEX_MODE:
  not_installed`), `gstack-review-precision gate` su R1, e `gstack-review-log --finish` per i due record.
- Base: gli strumenti di gstack confrontano col `HEAD`, quindi contro `52ff1a56` vedono anche i commit di altre cartelle
  (87 file). Ho guardato solo `u5/`. Il gate-diff non elenca nessun pezzo in `u5/`: `Gate edits: none detected (0
  listed in u5/, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)`. I 5 pezzi
  elencati sono in `fase3/`, `fase3a/` e `g1-g2/`, fuori dal bersaglio.
- Specialisti: il compito vieta altri agenti, quindi ho applicato io, a mano, i 10 specialisti scelti. Risultati:
  - testing → R1 (prova col chip rotto e premessa del punto 2);
  - cross-cutting → R2 e R4 (correzioni fatte in un posto e non nell'altro);
  - maintainability → R5;
  - security → nessun rilievo (nessun segreto né download nuovo; `os.path.abspath` sugli argomenti non apre percorsi
    nuovi);
  - performance, data-migration, api-contract, design, state-machines → non applicabili;
  - simplification → niente da togliere.
- Controllo delle stesse frasi in altri file del repository: `grep` di "4-4,5 GiB" e delle frasi sul regfile in `docs/`
  e `lab/`. Trova solo `rifai_banchi.sh` r. 11 (R4) e i rapporti del giro 1.
- Casi limite (audit a mano, come difensore e "chaos engineer"): semi oltre 1-20 e valore iniziale delle variabili non
  pilotate (→ R1, R3); chip rotto con e senza `rand+reset` (→ R1); percorsi relativi in `rigioca_adder.py` (provato:
  passa). Con meno di 3 argomenti `rigioca_adder.py` si ferma con `ValueError` invece di `IndexError`: il comportamento
  è lo stesso, non è un rilievo.
- Prove (QA, solo lettura sul repository, in `/home/claude/agw/rev-u5-gstack2/`): `rf/base`, `rf/rr1`, `rf/rotto-base`,
  `rf/rotto-rr1` (4 × 300 semi del regfile), `rig-rel/` e `rig-rel.out` (rigioco dell'adder con percorsi relativi),
  `py/t.c` (simbolo di Python), `cand.jsonl` (rilievo per il gate). Nessuna conversione della MMU rifatta.
- Revisore esterno: Codex non è installato. Il compito vieta di lanciare altri agenti, quindi il revisore esterno lo
  lancia chi mi ha chiamato.
- Nessun file del repository cambiato tranne questo rapporto; nessun commit.

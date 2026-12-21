# Fase 3a: plan-eng-review di `PIANO-3a.md` (gstack, 21/12/2026)

- **Bersaglio (fisso):** `docs/rtl-fpga/fase3a/PIANO-3a.md` (167 righe, non ancora nel repository: `git status` lo
  mostra come `??`), scelta C del cancello della skill ("file indicato").
- **Chi:** sessione Claude avviata da un'altra sessione (coordinatore). Skill gstack `plan-eng-review` al commit
  `c2a5f2a` (non modificata). Ai punti di approvazione ho preso la raccomandazione: ogni scelta qui sotto è
  **deciso da Claude, da rivedere**.
- **Ramo e commit del repository:** `claude/agenti`, `7a7fb637`. Codice AWS letto: `/home/claude/ext/aws-fpga`, ramo
  `f2`, commit `c067141` (16/12/2026).
- **Regole del compito:** nessun file cambiato tranne questo rapporto; niente AWS, niente spesa.
- **Prove fatte da me (gratis, in `/tmp/sonda-atg/`, non nel repository):** Verilator 5.054 compila i file di AWS non
  modificati; una sonda di 95 righe in C++ (sorgente nell'appendice B) fa girare il generatore di AWS (`cl_tst.sv`)
  contro una memoria finta con latenza nota. Le sonde sono una verifica di questa revisione, **non** il banco G1 del
  piano.

## 0. In breve (per Mirco)

**Il piano è buono e quasi pronto.** La scelta di fondo è giusta e l'ho verificata: il generatore di AWS si compila
in Verilator senza toccarlo (4 s) e misura davvero il tempo dentro la FPGA. Il costo (2,27 € tipico, tetto 5,10 €) l'ho
rifatto e torna.

**Prima di costruirlo vanno corrette 5 cose (una CRITICA, quattro ALTE):**
1. **CRITICO.** M2 con 10.000 giri non misura "scrive, aspetta la conferma, rilegge": misura solo la lettura. Nella
   sonda, con 200 cicli di scrittura e 200 di lettura: 1 giro = **410 cicli** (giusto), 1.000 giri = **207,2 cicli per
   giro** (solo la lettura). M2 va fatta un giro alla volta, ripetuta dall'host.
2. **ALTO.** Il generatore di AWS ha un buco: dopo una corsa di sole scritture, la prima lettura della corsa dopo parte
   senza aspettare la scrittura, e il confronto non se ne accorge perché i dati sono sempre gli stessi (sonda: 206
   cicli invece di 410, errore 0). Rimedio: dati diversi a ogni ripetizione e una corsa "di pulizia".
3. **ALTO.** Manca l'abilitazione del bus master della FPGA (`setpci ... 4.w=6`): senza, ogni accesso PCIM torna
   SLVERR. Il ripiego C3 ("senza driver resta PCIM") non regge senza questa riga.
4. **ALTO.** La formula per 8 FPGA non ha il costo dell'"attesa attiva" (chi legge deve sapere che chi scrive ha
   finito), che N3 chiede per nome.
5. **ALTO.** M6, M7, M8 girerebbero per la prima volta sulla macchina a pagamento: il livello di prova del piano
   copre solo i registri. Rimedio: una "piattaforma" finta che copre anche BAR4, driver e contatori.

Le altre (MEDIO e BASSO) sono in sezione 4. Con le correzioni la parte gratis resta **30-38 h STIMATE** (oggi 29-37 h).

## 1. Startup della skill (cosa ha funzionato e cosa no)

| Passo | Esito |
| --- | --- |
| Cancello del bersaglio | file indicato dal chiamante → scelta C, senza domanda (eccezione 2 della skill) |
| `gstack-skill-start` | funziona (`SKILL_START_PROTO: 1`, `SESSION_ID 521-1797855450-d5f19a33`). Dice `SESSION_KIND: interactive`, ma il chiamante dice che sono avviato da un'altra sessione: ho seguito il chiamante (decisioni prese da me). Potrebbe aver scritto il suo stato di sessione in `~/.gstack` (è il comando che la skill chiede per primo) |
| Blocchi di istruzioni | `upgrade-flow` (1.111.7.0 → 1.113.1.0): **saltato**, il chiamante vieta di modificare gstack. `feature-overlay`, `lake-intro`, `first-run-tip`: messaggi dati qui; i `touch` dei file segnale in `~/.gstack` **non fatti** (nessun file oltre il rapporto) |
| Contesto del "brain" | `brain unreachable; no cache available`: contesto freddo |
| Ricerca web | Aside assente (`NEEDS_ASIDE`); usato WebSearch dell'host, senza nomi del progetto |
| Documento di progetto (`/office-hours`) | nessuno trovato; offerta saltata (sessione avviata da un'altra) |
| Learnings di altri progetti | `cross_project_learnings` non impostato → D1 sotto (raccomandazione A, **non scritta** in config); ricerca: nessun learning |
| Storia dei file | `PIANO-3a.md`, `costo.py`, `costo.awk` non ancora nel repository: nessuna storia; `vivado-licenza/` ha 3 commit, nessun revert |
| `TODOS.md` | non esiste nel repository |
| Voce esterna (Codex) | `CODEX_MODE: not_installed`; il ripiego interno chiede il tipo di agente "Plan", TaskStop e lavori in background: qui non c'è lo strumento Agent → **non disponibile** (sezione 9) |
| File di stato di gstack (piano dei test, task JSONL, review log, learnings) | **non scritti**: il chiamante permette solo questo rapporto. Il loro contenuto è qui dentro, segnato "non persistito" |

## 2. Scope Challenge (Step 0)

### A. Cosa c'è già, minimo indispensabile, complessità

**Cosa risolve già ogni pezzo (verificato da me):**

| Pezzo del piano | Cosa esiste già | Prova |
| --- | --- | --- |
| Generatore di traffico verso la memoria host | `cl_tst.sv` dentro l'immagine pubblica `agfi-09d63a981b83fa3ea` | `cl_pcim_mstr.sv` r. 35 (`cl_tst #(.DATA_WIDTH(512)) CL_TST_PCI`); README r. 156-158 |
| Lo stesso generatore in una **seconda** immagine pubblica | `cl_sde` (Small Shell, `agfi-0925b211f5a81b071`), stesso `cl_tst` a OCL 0x1100 | `cl_sde/README.md` r. 89-91 e tabella OCL ("0x0000_1100 ... AXI4 Automatic Traffic Generator"); `cl_sde.sv` r. 1038; `diff` dei due `cl_tst.sv`: solo valori iniziali e `awid` |
| Compilare i file di AWS in Verilator | `bram_1w1r.sv`/`bram_2rw.sv` hanno già un modello semplice sotto `` `ifndef NO_XILINX_XPM_RAM`` | sonda: senza la define 2 errori `MODMISSING xpm_memory_sdpram/tdpram`; con `+define+NO_XILINX_XPM_RAM` e `flop_fifo.sv` il build va (rc=0, 4,4 s) |
| Buffer host con indirizzo fisico per PCIM | `fpga_dma_mem_map_huge`, usato da AWS stessa con un motore PCIM | `sde_c2h_user_buffers.c` r. 78 (`fpga_dma_mem_map_huge(&dma_buffer_va, &dma_buffer_pa)`) |
| Errori di PCIM visti dall'host | contatori della shell: `fpga-describe-local-image -S 0 --metrics` (`pcim-axi-protocol-bus-master-enable-error`, `pcim-range-error`, `pcim-write-count`, `pcim-read-count`, ...) | `hdk/docs/How_To_Detect_Shell_Timeout.md`, sezione "How to detect" |
| Accendere e spegnere una macchina da CloudShell | `lab/rtl-fpga/vivado-licenza/` (già usato il 19/12, risultati in `risultati/righe-fnx.txt`) | `lancia.sh` r. 53-57 (terminate allo spegnimento, disco cancellato) |
| Conto del costo | `lab/rtl-fpga/fase3a/costo.py` e `costo.awk` | eseguiti da me: 2,27 € e 5,10 € in entrambi; rifatto a mano 5,10 € |

**Minimo per lo scopo:** M1, M2 (fatta bene, rilievo A1), M3, M4, M5, M9 e il conto G6. M6, M7, M8 servono al "modo
con l'host" e al confronto col driver che N3 chiede (`CONTROLLO.md` §N3): restano, perché costano solo minuti nella
stessa corsa.

**Conto della complessità (file nuovi proposti dal piano):** `tb_atg.sv`, `memoria_host.cpp`, `misura.c`,
`bus_vero.c`, `bus_verilator.cpp`, `lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`, prova con AWS finto
(`test_aws_finto.sh`), `otto.py`, `otto.awk` = **11 file**, nessuna classe o servizio nuovo (C, C++, shell). STIMATO
dal testo del piano (r. 76-81). 11 ≥ 8: il cancello della complessità scatta (B sotto).

**Ricerca (pattern nuovi):** non ci sono pattern di architettura nuovi (niente server, code, concorrenza fra
servizi). Ho cercato solo un fatto: quanto testo tiene la console EC2. Le pagine AWS lette
([API GetConsoleOutput](https://docs.aws.amazon.com/AWSEC2/latest/APIReference/API_GetConsoleOutput.html),
[CLI get-console-output](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-console-output.html)) non danno né
il limite di dimensione né per quanto resta dopo lo spegnimento. Cercato in queste due pagine e con una ricerca web:
non trovato. Per questo Q2 chiede poche righe (vale con qualunque limite).

**Distribuzione:** nessun programma da pubblicare; gli script si scaricano a un commit fissato (come `vivado-licenza`).

### Righe di realtà (obbligatorie)

Tabella delle premesse (affermazioni di fatto del piano):

| Premessa | Affermazione | Prova | Esito |
| --- | --- | --- | --- |
| P1 | `rd_timer` conta da "via" all'ultima risposta | `cl_tst.sv` r. 1031-1035; sonda (206 = 200 + 6) | VERO |
| P2 | in sync mode una lettura aspetta la bresp della sua scrittura | r. 667-671, 998-1009 | VERO in generale, FALSO al primo giro dopo una corsa di sole scritture (A2) |
| P3 | M2 con 10.000 giri = viaggio intero | sonda: 207,2 cicli/giro contro 410 | **FALSO** (A1) |
| P4 | `wr_timer` conta solo l'emissione | r. 674-678, 818 | VERO |
| P5 | registri del generatore a OCL 0x000-0x0FF | `cl_ocl_slv.sv` r. 163, 308-311 (`slv_sel` 0 = pcim) | VERO |
| P6 | clock 250 MHz | `Clock_Recipes_User_Guide.md` r. 18 e 83 ("fixed at 250MHz") | VERO |
| P7 | timeout 8 µs, bus morto fino al ricaricamento | `AWS_Shell_Interface_Specification.md` r. 298-304 | VERO (non più solo RIPORTATO) |
| P8 | `fpga_dma_mem_map_huge` dà 2 MiB e indirizzo fisico | `fpga_dma_mem.h` r. 57-65, `fpga_dma_mem.c` r. 117-128 | VERO; serve root (legge `/proc/<pid>/pagemap`) e pagine grandi già riservate |
| P9 | IOMMU forse rompe l'indirizzo fisico (R1) | AWS usa lo stesso indirizzo con PCIM in `sde_c2h_user_buffers.c` r. 78 | rischio più basso di quanto scritto |
| P10 | Verilator compila i file AWS "senza toccarli" | sonda: serve `flop_fifo.sv` e `+define+NO_XILINX_XPM_RAM` | VERO con due aggiunte (S1) |
| P11 | senza driver XDMA resta il modo PCIM (C3) | shell spec r. 287-289 (SLVERR se BME spento); `cl_sde/software/src/README.md` r. 131-133 (`setpci ... 4.w=6`) | **incompleto** (A3) |
| P12 | 34.865 parole, coppia più carica 2.545 | `fase2/risultati/t8-64core-k80-sposta.txt` r. 5 | VERO |
| P13 | f2.6xlarge 1,98 $/h | [instances.vantage.sh](https://instances.vantage.sh/aws/ec2/f2.6xlarge): "$1.980" on-demand Linux, N. Virginia (letto il 21/12) | VERO (fonte terza, uguale al piano v4) |
| P14 | k da 1,0 a 1,5 | nessuna fonte; con 1 FPGA non si misura | non verificabile ora (dichiarato STIMATO nel piano, si misura in fase 4) |
| P15 | `numactl` c'è sull'AMI | l'installatore AWS di virtual-ethernet clona e compila `numactl` da sé (`Virtual_Ethernet_Application_Guide.md` r. 132): indizio che non è garantito; l'AMI non si può aprire da qui | non verificabile senza la macchina |
| P16 | FNX-IR del 64 core non c'è | `ls /tmp/c0/64/` → non esiste; `find / -name rocket.fnx` → niente | VERO |

`unverified=2` (P14, P15).

```
REALITY: premise-table finding 16 premesse, 2 false (P3, P11 incompleta), 1 vera solo in parte (P2), unverified=2 docs/rtl-fpga/fase3a/PIANO-3a.md:60
REALITY: already-done pass nessun commit su fase3a/PCIM (git log --all --grep "3a|PCIM" e --since 2026-12-20: nessun risultato su questi file) docs/rtl-fpga/fase3a/PIANO-3a.md:37
REALITY: surface-check finding fpga-load-local-image, fpga_pci_write_burst, sdk_setup.sh, install_xdma_driver.sh esistono; manca setpci per BME; numactl non garantito sull'AMI hdk/docs/AWS_Shell_Interface_Specification.md:287
REALITY: binding-decisions pass decision log vuoto; sì di Mirco alla corsa richiesto (r. 83, 167) come da regola del progetto docs/rtl-fpga/fase3a/PIANO-3a.md:83
REALITY: numbers pass costo 2,27/5,10 EUR rifatto (python e awk e terzo conto a mano); 8,7 KB, 35,6 KB, 14 GB/s rifatti lab/rtl-fpga/fase3a/costo.py:19
REALITY: deferred-asks finding N3 chiede "attesa attiva" e matrice 8x8: la prima manca nella formula, la seconda rinviata (R4) con motivo docs/rtl-fpga/controllo-piano/CONTROLLO.md:240
REALITY: pr-count pass nessun .gstack/ship-policy.json: un solo lavoro, nessun PR previsto dal piano docs/rtl-fpga/fase3a/PIANO-3a.md:3
```

### B. Selettori di complessità (11 file ≥ 8)

Tagli di funzione: **nessuno proposto** (ogni misura costa minuti nella stessa corsa; tagliarne una toglie copertura
a N3 senza un danno concreto da evitare).

Domanda della struttura (`plan-eng-review-structure`), D2 nel registro (sezione 10):
- *Disposizione originale:* 11 file (sopra).
- *Disposizione più piccola:* 9 file. Il banco è tutto in C++ con `cl_tst` come modulo di testa (la sonda lo fa già:
  `--top-module cl_tst`), quindi niente `tb_atg.sv`; `memoria_host.cpp` e `bus_verilator.cpp` diventano un solo
  `banco.cpp`. Stesse misure, stessi contratti, stesse prove.
- Rimedi non decisi qui: R1-R18 (sezione 10).

**Risposta (deciso da Claude, da rivedere):** B, disposizione più piccola.

Registro dello scopo: `feature answers: nessun taglio proposto; structure: B (D2, deciso da Claude); accepted scope:
misure M1-M9, lavori G1-G6 come nel piano, con banco in un solo file C++ (9 file); pending remedies: nessuno (tutti
decisi sotto da Claude)`.

### C. Rilievi della Scope Challenge

1. **S1 — MEDIO** `[INFORMATIONAL] (confidence: 9/10) PIANO-3a.md:76` — "`cl_tst.sv`, `bram_2rw.sv`, `bram_1w1r.sv`
   di AWS ... Verilator compila i file di AWS senza toccarli". Manca `hdk/common/lib/flop_fifo.sv` (usato in
   `cl_tst.sv` r. 1241 `flop_fifo #(.DEPTH(4) ...) RD_REQ_FIFO`) e la define `NO_XILINX_XPM_RAM` (`bram_1w1r.sv`
   `` `ifndef NO_XILINX_XPM_RAM`` → `xpm_memory_sdpram`, una libreria di Vivado che qui non c'è). Prova: senza define
   `%Error-MODMISSING ... 'xpm_memory_sdpram'`; con le due aggiunte `verilator --cc --build` rc=0 in 4,4 s, solo
   avvisi (WIDTH, PROCASSINIT). Conseguenza buona: il rischio di G1 ("1.462 righe mai passate da Verilator", r. 128)
   è già chiuso; G1 scende da 4-6 h a 2-3 h (STIMATO); i piani B1/B2 di G1 quasi certamente non servono.
2. **S2 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:141-142` — C1 dice "si cerca un'altra immagine
   pubblica con PCIM". C'è già: `cl_sde`, `agfi-0925b211f5a81b071`, stesso `cl_tst` a OCL 0x1100 (prove nella tabella
   sopra). Va scritta come ripiego con il suo indirizzo base. Attenzione: shell diversa (Small Shell), niente XDMA
   (`XDMA_Install.md`: "Designs built with the Small Shell have no DMA engine"); quindi M7 lì non c'è.
3. **S3 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:152-154` — R1 (IOMMU) "NON verificato": AWS stessa
   programma in un motore PCIM l'indirizzo di `fpga_dma_mem_map_huge` (`sde_c2h_user_buffers.c` r. 78), quindi il
   rischio è basso. Restano tre condizioni che il piano non scrive: (a) pagine grandi riservate prima
   (`sudo sysctl -w vm.nr_hugepages=N`, come `cl_sde/software/src/README.md` r. 139); (b) programma come root, perché
   `get_pagemap` legge `/proc/<pid>/pagemap` (`fpga_dma_mem.c` r. 27-34) e il kernel dice "Starting from 4.2 the PFN
   field is zeroed if the user does not have CAP_SYS_ADMIN" ([pagemap.rst](https://www.kernel.org/doc/Documentation/admin-guide/mm/pagemap.rst)); (c) controllo `indirizzo fisico != 0` prima di
   darlo alla FPGA, altrimenti la FPGA scriverebbe all'indirizzo 0 della macchina.

Disposizioni: S1, S2, S3 accettati (D3, D4, D5, deciso da Claude). Risultato: **scope accepted as-is** (la
disposizione più piccola non riduce lo scopo).

## 3. Disegni (ASCII)

Flusso di M2 come lo fa il generatore di AWS (dalla lettura di `cl_tst.sv`), e perché più giri non sommano le
latenze:

```
host: poke 0x08 = 0x3 (via a scritture e letture insieme)
          |
          v
 cfg_wr_go ---> wr_cyc_count := 0      cfg_rd_go ---> rd_cyc_count := 0, rd_timer := 0
          |                                    |
 [scrittura k] AW + W ---> shell ---> host     |  holdoff = (rd_cyc_count >= wr_cyc_count)   (r. 1002, registrato)
          |                                    |      |
          |<---- bresp k (dopo LW) ------------+      v
 wr_cyc_count++  (r. 670)                    [lettura k] parte solo se wr_cyc_count >= k
          |                                           |
 [scrittura k+1] NON aspetta bresp k (r. 818)         +---> dato k (dopo LR) ---> confronto ---> rd_timer si ferma
          |                                                                          all'ultima risposta
 => con N giri le scritture vanno avanti da sole; per giro resta solo LR      (sonda: 207,2 cicli/giro)
 => con 1 giro: LW + LR + ~10 cicli                                            (sonda: 410 cicli)
 => buco: al cycle del "via" holdoff usa i contatori della corsa PRIMA        (sonda: 206 dopo sole scritture)
```

Corsa su AWS (piano r. 85-89, con le correzioni proposte in `[...]`):

```
CloudShell: lancia.sh --run-instances f2.6xlarge (us-east-1) --> FNX|INIZIO entro 15 min, se no termina
macchina (root, user-data):
  shutdown +TETTO ; poweroff -f di riserva
  clone aws-fpga@c067141 ; sdk_setup.sh
  fpga-load-local-image agfi-09d63a981b83fa3ea   (se no: C1 -> agfi-0925b211f5a81b071, base 0x1100)
  [sysctl vm.nr_hugepages ; setpci BusMaster ; metrics prima]
  driver XDMA (se no: M7 saltata)
  misura M9, M8, M5, M6, M1, M2(1 giro x K), M7, M3, M4   [banda per ultima; metrics dopo ognuna]
  [riassunto sulla macchina: min/mediana/max, <= 40 righe FNX|, riga di controllo]
  FNX|FINE --> [spegnimento subito]
CloudShell: raccogli.sh --> righe FNX, termina, controlla 0 macchine e 0 dischi
```

Conto a 8 FPGA, modo PCIM diretto, come il piano (r. 102) e come proposto (A4):

```
piano:     t_x = max_i [ L_v + W_i/B_w + R_i/B_r ] * k + Δs
proposto:  t_x = [ L_w + max_j W_j/B_w ]  +  T_attesa  +  [ L_r + max_i R_i/B_r ]   (* k, + Δs)
             scrittura del più lento       chi legge     lettura del più carico
                                           scopre la fine
           T_attesa fra 1 e 2 letture da 64 B (giro di attesa attiva su una casella-bandiera), da M1 n = 1
           L_w = M2(1 giro) - M1(1 giro)    (sonda: 410 - 206 = 204 ≈ LW)
```

## 4. Revisione per sezioni

Formato: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga — descrizione`, più il voto chiesto dal chiamante.

### 4.1 Architettura

1. **A1 — CRITICO** `[CRITICAL] (confidence: 9/10) PIANO-3a.md:60` — "M2 | Scrittura + rilettura degli stessi byte,
   stessi n | generatore, sync mode + confronto, 10.000 giri | **il viaggio intero**". Con più giri il generatore non
   aspetta la bresp prima della scrittura dopo (`cl_tst.sv` r. 818 `assign wr_inp = (wr_state!=WR_IDLE);`, r. 821
   `assign bready = 1;`, nessuna attesa di B nella macchina a stati r. 600-635), e la lettura k aspetta solo la bresp k
   (r. 1002 `rd_cyc_holdoff <= (rd_cyc_count >= wr_cyc_count);`, r. 1009). Le scritture vanno avanti, quindi per giro
   resta solo la lettura. **Sonda** (LW = LR = 200 cicli): M2 1 giro = 410 cicli; M2 1.000 giri = 207.203 cicli =
   **207,2 per giro**; M1 sole letture 1.000 giri = 207,0 per giro. Quindi M2 a 10.000 giri = M1, e `L_v` della formula
   (r. 104, "viaggio intero di M2 con n = 1") verrebbe metà del vero se scrittura e lettura costano uguale.
   Rimedio: M2 a **un giro** (`0xc0` = `0xc8` = 1), "via" `0x08 = 0x3`, si legge `rd_timer`; l'host ripete K = 10.000
   volte e dà min/mediana/max. In più: `L_w = M2(1 giro) − M1(1 giro)`.
2. **A2 — ALTO** `[CRITICAL] (confidence: 9/10) PIANO-3a.md:60,69` — buco del generatore di AWS: al "via"
   `wr_cyc_count` e `rd_cyc_count` tornano a 0 (r. 668-669 e 1018-1021), ma `rd_cyc_holdoff` è un registro calcolato
   con i valori del ciclo prima (r. 998-1002). Se la corsa precedente ha lasciato più bresp che letture (per esempio M4,
   sole scritture), al primo ciclo `holdoff` = 0 e la prima lettura parte subito. **Sonda:** M1 1 giro, poi M4 1.000
   giri, poi M2 1 giro → **206 cicli invece di 410, errore di confronto 0**; la M2 subito dopo torna 410. Il confronto
   non lo vede perché il generatore scrive sempre gli stessi dati allo stesso indirizzo (r. 768 e 1101; AWS stessa:
   "Incrementing Loop Data mode not supported", `cl_dram_hbm_dma_utils.svh` r. 315). Con "ogni misura si ripete 5
   volte" (r. 69) l'ordine M1, M2, M3, M4, M1, M2... mette M2 dopo M4: il numero sbagliato esce in silenzio.
   Rimedio: a ogni ripetizione di M2 dati nuovi (`0x28` e `0x48`) e indirizzo nuovo nel buffer da 2 MiB, così una
   lettura in anticipo diventa ERRORE; prima di ogni serie di M2 una corsa di pulizia a 1 giro (sync) da scartare;
   controllo `M2 > M1 + 10 cicli`, se no ERRORE.
3. **A3 — ALTO** `[CRITICAL] (confidence: 8/10) PIANO-3a.md:146-147` — "C3: il driver XDMA non si installa: ...
   resta il modo PCIM e il modo con l'host via OCL e BAR4 (non serve il driver)". La shell rifiuta con SLVERR ogni
   accesso PCIM se "PCIe BusMaster Enable (BME) is not set" (`AWS_Shell_Interface_Specification.md` r. 287-289) e c'è
   un contatore apposta (`pcim-axi-protocol-bus-master-enable-error`, `How_To_Detect_Shell_Timeout.md`). Il driver
   XDMA, quando si lega, accende il bus master (`XDMA_Install.md`, passo 4: `Control: ... BusMaster+`); senza driver
   AWS dice di farlo a mano: `sudo setpci -s <DBDF> 4.w=6` (`cl_sde/software/src/README.md` r. 131-133). Il piano non lo
   nomina mai (`grep -n -i "setpci\|bus master\|BME" PIANO-3a.md` → niente). Rimedio: dopo il caricamento
   dell'immagine, leggere `lspci -vv` del dispositivo; se `BusMaster-`, `setpci`; riga `FNX|bme|...`.
4. **A4 — ALTO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:102` — `t_x(8) = max_i [ L_v + W_i / B_w + R_i / B_r ]
   × k + Δ_s`. Due problemi. (a) Manca il tempo in cui chi legge scopre che chi scrive ha finito: N3 chiede "la FPGA
   scrive in memoria host con PCIM e l'altra legge con **attesa attiva**" (`CONTROLLO.md` r. 240); la bresp dice
   "scritto" solo a chi scrive, non alle altre 7 FPGA. Il giro di attesa costa da 1 a 2 letture piccole (una lettura
   della bandiera che arriva subito dopo, nel caso peggiore una in più): da M1 con n = 1. (b) `max_i [W_i + R_i]` somma
   scrittura e lettura della stessa FPGA, ma chi legge aspetta lo scrittore **più lento**: va `max_j W_j/B_w +
   max_i R_i/B_r`. Con i numeri di R4 (35,6 KB per la FPGA più carica) la differenza può essere tutta una delle due
   parti. Rimedio: formula del disegno sopra, nei due modi (`otto.py` e `otto.awk`).
5. **A5 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:79` — G4 vede i guasti solo dai registri del
   generatore. La shell ha contatori propri (`fpga-describe-local-image -S 0 --metrics`: errori di protocollo, di
   indirizzo, di bus master, e `pcim-write-count`, `pcim-read-count`). Leggerli prima e dopo ogni misura dà (a) la
   causa di un errore senza indovinare, (b) un conto indipendente di scritture e letture (secondo modo, regola del
   progetto). Rimedio: riga `FNX|metrics|...` dopo ogni misura; se un contatore di errore sale → ERRORE e
   ricaricamento (R2).
6. **A6 — MEDIO** `[INFORMATIONAL] (confidence: 9/10 sul banco, 5/10 sulla F2) PIANO-3a.md:76,61-62` — il generatore
   regge solo un `awready` sempre alto: `awvalid <= (wr_state==WR_ADDR)` è registrato (r. 750) mentre lo stato passa
   a WR_DAT appena vede `awready` (r. 615). **Sonda:** con `awready` basso un ciclo su tre, 1.000 scritture → **1.000
   indirizzi AW in più** accettati senza dati. Sulla F2 c'è un `axi_register_slice` di Xilinx in mezzo
   (`cl_pcim_mstr.sv` r. 89), generato da Vivado e non nel repository (`top.vivado.f` r. 85 lo prende da
   `${HDK_CL_IP_SOURCES}`): se la shell frena gli AW (M3/M4 a piena banda), può succedere lo stesso → timeout di 8 µs →
   PCIM morto. **Non verificato** sulla F2. Rimedio: nel banco `awready` fisso a 1 (e scriverlo); sulla F2 le misure di
   banda per ultime, dopo tutte le latenze, con i contatori di A5.

**Due forme (il piano mette un confine nuovo: il livello `bus_*`, r. 77).**
- Forma A (piano): `misura.c` sopra un livello "registri" (peek/poke) con due versioni.
- Forma B (proposta): un livello "piattaforma" un po' più profondo, una sola interfaccia per tutto quello che
  `misura.c` tocca:
  ```c
  typedef struct piattaforma piattaforma;            /* not implemented */
  int  p_ocl_scrivi(piattaforma*, uint32_t off, uint32_t v);
  int  p_ocl_leggi (piattaforma*, uint32_t off, uint32_t *v);
  int  p_buffer    (piattaforma*, void **va, uint64_t *pa);   /* pagine grandi, root, pa != 0, BME: tutto qui dentro */
  int  p_bar4      (piattaforma*, uint64_t off, const void*, size_t, int leggi);
  int  p_dma       (piattaforma*, int verso, void*, size_t, uint64_t off);  /* -1 se il driver non c'è */
  int  p_metriche  (piattaforma*, struct metriche*);
  ```
- Scelta: **B** (deciso da Claude). Motivo: nasconde dietro una chiamata le regole che oggi il piano lascia sparse
  (pagine grandi, root, indirizzo non nullo, bus master, contatori), e permette di provare in locale anche M5-M7 con
  una piattaforma finta (rilievo T1). Costo: 2-3 funzioni in più per versione.
- Bandierine rosse (le otto della skill): **lista copiata a mano** (8) — il tetto vive in 4 posti (Q1); **fuga di
  informazione** (2) — gli indirizzi dei registri di `cl_tst` servono a `misura.c` e al banco: un solo file
  `atg_registri.h` per i due. Le altre sei: non trovate.

Sicurezza: nessuna chiave, nessuna porta aperta, niente dati di clienti (`lancia.sh` r. 7). Rischio concreto: la FPGA
scrive all'indirizzo fisico che le diamo → controllo `pa != 0` (S3). Distribuzione: script scaricati a un commit
fissato, come `vivado-licenza` (r. 4).

Disposizioni: A1-A6 accettati (D6-D11), forma B accettata (D12). Tutto **deciso da Claude, da rivedere**.

### 4.2 Qualità del codice

1. **Q1 — MEDIO** `[INFORMATIONAL] (confidence: 9/10) PIANO-3a.md:80,86,91` — il tetto diventa 120 min, ma oggi è
   scritto a mano in quattro posti con numeri diversi: `sulla_macchina.sh` r. 5 `TETTO_MIN=100`, `raccogli.sh` r. 36
   `[ $MIN -ge 115 ]` (15 + 100), `lancia.sh` r. 71 `'+100 min'`, `costo.py` r. 10 `TETTO_MIN = 120`. Copiando gli
   script per la F2 basta dimenticarne uno: per esempio `raccogli.sh` che termina a 115 min una corsa che ne ha 120.
   Rimedio: un solo valore (in `lancia.sh`, passato alla macchina nel carico) e una prova in `test_aws_finto.sh` che
   fallisce se i tre script non lo usano.
2. **Q2 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:88-89` — i risultati della prova Vivado sono stati
   "ricopiati a mano" da schermate di CloudShell (`vivado-licenza/risultati/righe-fnx.txt` r. 1); `raccogli.sh` stampa
   al più 150 righe tagliate a 300 caratteri (r. 51). La corsa F2 ne produrrebbe molte di più: solo M7 è 15 grandezze
   × 2 versi × 5 ripetizioni = 150 righe, più `lspci -vv`. Rimedio: riassunto sulla macchina (min/mediana/max per
   misura) in ≤ 40 righe `FNX|`, più una riga `FNX|controllo|righe=N|somma=...` per vedere un errore di copiatura.
   Dettagli grezzi solo in un file sulla macchina (si perde allo spegnimento: accettato).
3. **Q3 — BASSO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:65` — "circa 30 µs secondo Paderborn" per una
   chiamata al driver XDMA: la fonte parla di "ogni chiamata di un kernel lanciata dal programma sull'host"
   (`CONFRONTO-PROVIDER-FPGA.md` r. 67-69), cioè il lancio di un kernel, non una `read`/`write` sul driver. Rimedio:
   scrivere "numero di confronto di un'altra cosa", non attesa per M7.
4. **Q4 — BASSO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:61` — "1, 4, 16, 31 letture in volo": il registro
   0x14 conta da 0 e ha 9 bit (`cl_tst.sv` r. 306 e 397; il commento r. 192 "3:0" è sbagliato). "31" non è un limite.
   Rimedio: scrivere i valori del registro (0, 3, 15, 30 o 31) e, se si vuole, 63.
5. **Q5 — BASSO** `[INFORMATIONAL] (confidence: 6/10) PIANO-3a.md:67` — M9 usa `numactl -H`: AWS stessa, per la sua
   app virtual-ethernet, clona e compila `numactl` (`Virtual_Ethernet_Application_Guide.md` r. 132), quindi non è
   sicuro che sia sull'AMI (l'AMI da qui non si apre). Rimedio: `/sys/devices/system/node/` e la riga `NUMA node` di `lspci -vv` (mostrata in
   `XDMA_Install.md`) come ripiego.

Errori e casi limite non coperti (oltre ad A2, A3, A6): registro `0xc0/0xc8` lasciato a 0 in iteration mode → il
generatore gira 2^64 volte (r. 689: `wr_loop_count==cfg_wr_loop_iter` non arriva mai) → serve un tempo massimo
nell'attesa di fine (G4 "nessuna risposta" lo copre solo se l'attesa ha un limite: scriverlo).

Disposizioni: Q1-Q5 accettati (D13-D17).

### 4.3 Prove

Quadro: niente framework nel repository per questa cartella (nessun `## Testing` in `CLAUDE.md`); il progetto usa
script shell e prove Python/awk (come `vivado-licenza/test_*.sh`). Nessun framework nuovo proposto.

```
PERCORSI DEL CODICE (proposti)                       FLUSSI (Mirco, CloudShell)
[+] banco.cpp + cl_tst (G1)                          [+] lancia.sh
  ├── [GAP]  OCL scrivi/leggi (impulso cfg_wr)         ├── [★★ già provato] AWS finto: lancio normale, abbonamento mancante (test_aws_finto.sh)
  ├── [GAP]  memoria: latenza L, awready fisso         ├── [GAP] [→E2E] (headless) f2.6xlarge non offerta nella zona
  └── [GAP]  guasti: bit cambiato, SLVERR, muta        └── [GAP] tetto unico in tutti gli script (Q1)
[+] misura.c (G2)                                    [+] sulla_macchina.sh
  ├── M1  [GAP] n=1..64, 1 lettura in volo             ├── [GAP] immagine non caricata → C1 (base 0x1100)
  ├── M2  [GAP] 1 giro x K, dati nuovi (A1, A2)        ├── [GAP] BusMaster- → setpci (A3)
  ├── M3/M4 [GAP] banda, per ultime (A6)               ├── [GAP] pagine grandi assenti / pa = 0 (S3)
  ├── M5  [GAP] host vede la scrittura (orologio CPU)  └── [GAP] driver XDMA non si installa → M7 saltata
  ├── M6  [GAP] BAR4 → nessun banco (T1)             [+] raccogli.sh
  ├── M7  [GAP] driver → nessun banco (T1)             └── [★★ già provato] prova non finita, stato non letto
  ├── M8  [GAP] barriera, provabile in locale        [+] otto.py / otto.awk (G6)
  └── M9  [GAP] topologia, ripiego senza numactl       └── [GAP] stessi numeri nei due modi, formula A4
                                                     
COPERTURA: 2/22 percorsi con prova (9%) | codice 0/14 | flussi 2/8
QUALITÀ: ★★:2 | GAP: 20 (1 E2E headless)
```
Legenda: ★★★ comportamento + bordi + errori | ★★ caso normale | ★ esiste e basta.

Rilievi:
1. **T1 — ALTO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:77` — "lo stesso `misura.c` gira nei due": il
   livello proposto ha solo i registri, quindi in locale girano solo M1-M5. M6 (`fpga_pci_write_burst` su BAR4), M7
   (`/dev/xdma0_*`), M8 (thread), M9 (comandi) girerebbero per la prima volta sulla macchina a pagamento. Rimedio:
   forma B (sezione 4.1) con una piattaforma finta: BAR4 = memoria, DMA = file, metriche = testo di esempio dalla
   doc AWS. M8 e M9 si provano qui veri.
2. **T2 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:79` — G4 ha 3 guasti; mancano quelli trovati qui:
   lettura in anticipo dopo sole scritture (A2: deve dare ERRORE grazie ai dati nuovi), SLVERR da bus master spento
   (A3), `pa = 0` (S3), tempo massimo dell'attesa di fine (Q, 0xc0 = 0).
3. **T3 — BASSO** `[INFORMATIONAL] (confidence: 7/10) PIANO-3a.md:78,130` — G3 (4 latenze × 7 lunghezze, 2-3 h) è più
   grande del necessario: la sonda dà già `a` = 6-7 cicli, `b` = 1, `c` = 1 ciclo per blocco da 64 B (206 e 207 a
   L = 200; 270 con n = 64: 270 − 207 = 63). Rimedio: G3 diventa una riga della prova del banco (2 latenze × 2
   lunghezze, con questi valori come attesa): ~1 h.

Prove da aggiungere (con la carta del valore):
- `banco.cpp` caso "M2 dopo sole scritture" — Value: protects=una lettura in anticipo dà ERRORE e non un numero;
  fails_when=dati costanti fra ripetizioni o pulizia tolta; why_new=G4 non ha questo caso; seam=none;
  no_claim=comportamento della shell vera (memoria finta).
- `banco.cpp` caso "M2 1 giro ≈ LW + LR" — Value: protects=M2 misura scrittura+lettura; fails_when=si torna a N giri;
  why_new=nessuna prova di M2 nel piano; seam=none; no_claim=latenze vere della F2.
- `banco.cpp` caso "SLVERR su tutte le risposte" — Value: protects=bus master spento → ERRORE; fails_when=il
  programma ignora `rresp`/`0xd0-0xdc`; why_new=G4 ha SLVERR solo come guasto singolo; seam=none; no_claim=che la shell
  usi proprio SLVERR (lo dice la spec r. 287).
- piattaforma finta, `misura.c` M6/M7 — Value: protects=M6/M7 non si rompono alla prima corsa; fails_when=errore di
  apertura file, grandezze, conto dei µs; why_new=oggi nessuna prova (T1); seam=piattaforma finta (la stessa
  interfaccia della vera); no_claim=velocità vere di BAR4 e driver.
- `test_aws_finto.sh` caso "tetto" — Value: protects=un solo tetto in tutti gli script; fails_when=uno script tiene
  100 o 115; why_new=Q1; seam=none; no_claim=che AWS spenga davvero (provato il 19/12).
- `otto.py` contro `otto.awk` — Value: protects=formula A4; fails_when=si usa `max_i(W_i+R_i)` o manca T_attesa;
  why_new=G6 prova solo che i due modi coincidono; seam=none; no_claim=k e Δs (STIMATI).

Prove rese inutili da questo piano: nessuna. Regola di regressione: il piano copia e cambia tre script provati
(`vivado-licenza/`) senza toccarli là; il comportamento da tenere è quello di `test_aws_finto.sh` (lancio, abbonamento
mancante, prova non finita): lo stesso file, copiato, deve passare con f2.6xlarge.

Piano dei test (artefatto per `/qa`, **non persistito**: la sua cartella `~/.gstack/projects/Mircoguidetti-fenvix/`
non è permessa). Contenuto: appendice C.

Disposizioni: T1-T3 accettati (D18-D20).

### 4.4 Prestazioni

1. **P1 — BASSO** `[INFORMATIONAL] (confidence: 5/10) PIANO-3a.md:61-62` — M3/M4 ripetono la stessa istruzione allo
   stesso indirizzo da 4 KB per 10.000 giri: l'host risponde forse dalla cache. Scala: 40 MB in tutto, sempre gli
   stessi 4 KB. Se vale anche per l'uso vero non si può sapere senza la F2. Rimedio: una versione con il bit 6 (indirizzo che
   cresce a ogni giro, r. 700 e 1234) su tutto il buffer da 2 MiB, e dare i due numeri.
2. **P2 — BASSO** `[INFORMATIONAL] (confidence: 7/10) PIANO-3a.md:66` — M8 su f2.6xlarge: 8 thread su una macchina di
   24 vCPU (un socket, atteso da M9) danno il costo della barriera dentro un socket, non fra due socket della
   f2.48xlarge. Rimedio: thread fissati a core fisici diversi; scrivere che è il valore basso.

Tempo di calcolo: la sonda fa ~2,5 milioni di cicli del generatore in 0,2 s; G1-G4 sono veloci. Sulla F2 M1 con
10.000 giri a ~1-2 µs dura ~20 ms: il tempo della corsa è tutto avvio, driver e immagine (come il piano stima).

Disposizioni: P1, P2 accettati (D21, D22).

## 5. Cosa NON è nello scopo

- Matrice 8 × 8 completa (N3, prima riga): rinviata finché non si rigenera il FNX-IR del 64 core (R4, ~2 g); il conto
  si fa con l'intervallo 8,7-35,6 KB.
- Circuito di misura nostro (C2): solo se il generatore di AWS non basta; con A1-A2 corretti basta.
- Misura vera fra due socket e con 8 FPGA: chiede la f2.48xlarge (fase 4 o quota più alta).
- Prove con la shell vera in simulazione (Vivado con la VU47P): non serve, perché l'immagine è quella pubblica.
- Aggiornare gstack (`upgrade-flow`): vietato dal chiamante.

## 6. Cosa esiste già

Tabella in sezione 2.A. Riuso: generatore, immagine pubblica, SDK, contatori della shell, script `vivado-licenza`
(copiati, non toccati). Ricostruito: solo banco, programma delle misure e conto a 8 FPGA. Nessuna estrazione di codice
comune proposta (i tre script copiati restano separati da quelli di `vivado-licenza`, perché quelli sono già usati e
provati: cambiarli là rischia una prova già fatta).

## 7. Modi di guasto della corsa

| Percorso | Guasto realistico | Prova o gestione | Mirco lo vede? |
| --- | --- | --- | --- |
| M2 | numero metà del vero (A1) | rimedio A1 + prova del banco | oggi **no, silenzioso** → corretto con A1 |
| M2 dopo M4 | lettura in anticipo, confronto cieco (A2) | dati nuovi + pulizia + prova | oggi **no, silenzioso** → corretto con A2 |
| PCIM | bus master spento: tutto SLVERR (A3) | `setpci` + contatore BME | sì (ERRORE), ma corsa sprecata |
| PCIM | timeout 8 µs, bus morto (R2, A6) | contatori + ricaricamento + banda per ultima | sì |
| Buffer | `pa = 0` o pagine grandi assenti (S3) | controllo prima dell'uso | sì, se il controllo c'è |
| Console | troppe righe, copiatura a mano sbagliata (Q2) | riassunto + riga di controllo | sì |
| Script | tetti diversi negli script (Q1) | un valore solo + prova | no, finché non serve |
| Lancio | f2.6xlarge non offerta nella zona della VPC predefinita | `run-instances` fallisce: 0 € spesi | sì |

**Buchi critici** (nessuna prova, nessuna gestione, silenzioso): **2** oggi (A1, A2); 0 dopo i rimedi.

## 8. Parallelismo

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| Banco + generatore (G1, G3, G4) | `lab/rtl-fpga/fase3a/banco/` | — |
| Programma e piattaforme (G2) | `lab/rtl-fpga/fase3a/misura/` | interfaccia piattaforma (sezione 4.1) |
| Script AWS (G5) | `lab/rtl-fpga/fase3a/aws/` | — |
| Conto a 8 FPGA (G6) | `lab/rtl-fpga/fase3a/conto/` | — (dati finti fino alla corsa) |

Corsie: A: G1 → G2 (il banco serve a provare `misura.c`); B: G5; C: G6. Ordine: A, B e C insieme; G2 finisce dopo G1;
la corsa solo dopo A+B+C e il sì di Mirco. Conflitti: l'interfaccia della piattaforma e `atg_registri.h` sono comuni
ad A (scriverli per primi).

## 9. Voce esterna

Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`) e il ripiego interno della skill chiede
l'agente "Plan", TaskStop e lavori in background. In questa sessione non c'è lo strumento Agent, quindi non posso
lanciare **nessuna** altra istanza di Claude. Fix: il revisore esterno lo lancia la sessione che mi ha avviato,
con solo i file (`PIANO-3a.md`, questo rapporto, il codice AWS al commit `c067141`) e la domanda, non le mie
conclusioni. (OUTSIDE_VOICE_UNAVAILABLE)

Per la regola del progetto (`CLAUDE.md`, sezione gstack: se il revisore esterno manca, si lancia comunque un'altra
istanza di Claude; se non si può, si dice e ci si ferma) **questo giro non è finito**: la revisione con la skill è
completa, il revisore esterno manca. Giri: 1 (questo); rilievi del giro 1: 1 CRITICO, 4 ALTI (A2, A3, A4, T1), 8 MEDI,
6 BASSI; esito: non pulito, in attesa del revisore esterno.

## 10. Registro delle decisioni

Tutte le risposte: **deciso da Claude, da rivedere** (sessione avviata da un'altra, regola del chiamante).
Riferimento della risposta: "auto, 21/12/2026 12:30 UTC".

## Decision ledger

### D1 (selettore, non è un rimedio): learnings fra progetti
Domanda: abilitare la ricerca dei learnings degli altri progetti su questa macchina? A) Abilita (recommended) B) Solo
questo progetto. Risposta: A, deciso da Claude, da rivedere. **Non scritta** in `gstack-config` (scrittura vietata dal
chiamante). Nessun learning trovato in ogni caso.

### D2 (selettore della struttura, `plan-eng-review-structure`)
Domanda D2: il piano propone 11 file; si può fare con 9 tenendo tutte le misure? A) Original arrangement (11 file)
B) Smaller arrangement (9 file: banco tutto in C++, `cl_tst` in testa, memoria e bus in `banco.cpp`) (recommended).
Pending remedies not decided here: R1-R18. Risposta: B, deciso da Claude, da rivedere.

Per i rimedi sotto: ogni riga ha un'opzione A (applica, raccomandata) e B (lascia come nel piano). Griglia di
confronto per tutte: "valore attuale = testo del piano alla riga citata; A = rimedio scritto nel rilievo; B = nessun
cambio; le altre righe restano come approvate". Ogni scelta cambia solo la sua riga.

### R1: G1, file e opzioni di Verilator (S1)
Finding: S1, MEDIO, 9/10, PIANO-3a.md:76, revisore Claude. Plan baseline: 3 file AWS, "senza toccarli". Runtime
evidence: sonda, build rc=0 con `flop_fifo.sv` + `+define+NO_XILINX_XPM_RAM`.
Comparison grid: | R1 | attuale: 3 file | A: 4 file + define, G1 2-3 h | B: come piano |
Question D3: aggiungere `flop_fifo.sv` e la define a G1 e abbassare la stima? Recommendation: A because la sonda lo
prova e toglie 2-3 h di rischio. Header: G1 Verilator
Options:
A) Applica (recommended) — 4 file + define, G1 2-3 h; CC ~5 min.
B) Lascia — il primo build fallisce con MODMISSING; si scopre in G1.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: G1 con `flop_fifo.sv` e `+define+NO_XILINX_XPM_RAM`; stima G1 2-3 h.
History: nessuna.

### R2: C1 con immagine già trovata (S2)
Finding: S2, MEDIO, 8/10, PIANO-3a.md:141. Baseline: "si cerca un'altra immagine". Evidence: `cl_sde` README r. 89-91.
Grid: | R2 | attuale: da cercare | A: `agfi-0925b211f5a81b071`, base OCL 0x1100, senza M7 | B: come piano |
Question D4: scrivere in C1 l'immagine `cl_sde`? Recommendation: A because esiste già e ha lo stesso generatore.
Header: C1 seconda immagine
Options:
A) Applica (recommended) — base dei registri come parametro di `misura.c`; CC ~10 min.
B) Lascia — si cerca durante la corsa a pagamento.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: C1 = `agfi-0925b211f5a81b071`, base 0x1100, M7 saltata lì.
History: nessuna.

### R3: buffer host (S3)
Finding: S3, MEDIO, 8/10, PIANO-3a.md:152. Baseline: R1 "NON verificato". Evidence: `sde_c2h_user_buffers.c` r. 78.
Grid: | R3 | attuale: nessuna condizione | A: pagine grandi riservate, root, `pa != 0` | B: come piano |
Question D5: aggiungere le tre condizioni del buffer? Recommendation: A because senza `pa != 0` la FPGA potrebbe
scrivere all'indirizzo 0. Header: Buffer host
Options:
A) Applica (recommended) — dentro `p_buffer`; CC ~10 min.
B) Lascia — errore alla prima corsa o scrittura all'indirizzo 0.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: `sysctl vm.nr_hugepages`, programma come root, controllo `pa != 0`, R1 abbassato con la prova AWS.
History: nessuna.

### R4: M2 a un giro (A1)
Finding: A1, CRITICO, 9/10, PIANO-3a.md:60. Baseline: 10.000 giri sync. Evidence: sonda 410 contro 207,2.
Grid: | R4 | attuale: 10.000 giri | A: 1 giro × K = 10.000 ripetuti dall'host; L_w = M2 − M1 | B: come piano |
Question D6: misurare M2 un giro alla volta? Recommendation: A because con più giri si misura solo la lettura.
Header: M2 un giro
Options:
A) Applica (recommended) — ~10 righe in `misura.c`; corsa +~1 s; CC ~15 min.
B) Lascia — L_v sbagliato fino a metà.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: M2 a 1 giro ripetuta K volte, mediana; L_w = M2(1) − M1(1); prova del banco "M2 ≈ LW + LR".
History: nessuna.

### R5: dati nuovi e pulizia (A2)
Finding: A2, ALTO, 9/10, PIANO-3a.md:60,69. Baseline: dati fissi, nessuna pulizia. Evidence: sonda 206, errore 0.
Grid: | R5 | attuale: dati fissi | A: dati e indirizzo nuovi per ripetizione, corsa di pulizia, controllo M2 > M1 + 10 | B: come piano |
Question D7: rendere visibile la lettura in anticipo? Recommendation: A because oggi esce un numero sbagliato in
silenzio. Header: Buco sync mode
Options:
A) Applica (recommended) — CC ~15 min, prova del banco inclusa.
B) Lascia — M2 dopo M4 sbagliata e non vista.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R6: bus master (A3)
Finding: A3, ALTO, 8/10, PIANO-3a.md:146. Baseline: niente. Evidence: shell spec r. 287-289, `cl_sde` README r. 131-133.
Grid: | R6 | attuale: niente | A: `lspci -vv` → se `BusMaster-` allora `setpci -s <DBDF> 4.w=6`, riga FNX | B: come piano |
Question D8: accendere il bus master sulla macchina? Recommendation: A because senza, tutto PCIM dà SLVERR.
Header: Bus master
Options:
A) Applica (recommended) — 3 righe in `sulla_macchina.sh`; CC ~5 min.
B) Lascia — C3 non funziona; rischio di corsa sprecata.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: come A, più prova del banco "tutto SLVERR → ERRORE".
History: nessuna.

### R7: formula a 8 FPGA (A4)
Finding: A4, ALTO, 8/10, PIANO-3a.md:102. Baseline: `max_i[L_v + W_i/B_w + R_i/B_r]·k + Δs`. Evidence: `CONTROLLO.md` r. 240.
Grid: | R7 | attuale: formula del piano | A: `L_w + max_j W_j/B_w + T_attesa + L_r + max_i R_i/B_r` (·k, +Δs), T_attesa 1-2 letture da 64 B | B: come piano |
Question D9: cambiare la formula del modo PCIM diretto? Recommendation: A because manca il tempo che N3 chiede.
Header: Formula 8 FPGA
Options:
A) Applica (recommended) — `otto.py` e `otto.awk`; CC ~20 min.
B) Lascia — t_x troppo ottimista.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: come A, nei due programmi.
History: nessuna.

### R8: contatori della shell (A5)
Finding: A5, MEDIO, 8/10, PIANO-3a.md:79. Grid: | R8 | attuale: solo registri del generatore | A: `--metrics` prima e dopo ogni misura | B: come piano |
Question D10: leggere i contatori della shell? Recommendation: A because danno la causa e un secondo conto. Header: Contatori shell
Options:
A) Applica (recommended) — CC ~10 min.
B) Lascia — errori senza causa.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: riga `FNX|metrics` per misura; contatore di errore che sale = ERRORE + ricaricamento.
History: nessuna.

### R9: awready e ordine delle misure (A6)
Finding: A6, MEDIO, 9/10 banco, 5/10 F2, PIANO-3a.md:76. Grid: | R9 | attuale: niente | A: `awready` fisso nel banco; M3/M4 per ultime | B: come piano |
Question D11: proteggere dal difetto di `awready`? Recommendation: A because costa zero e salva le misure di
latenza se la banda rompe PCIM. Header: awready
Options:
A) Applica (recommended) — CC ~5 min.
B) Lascia.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R10: forma B del livello piattaforma (due forme)
Finding: sezione 4.1, MEDIO, 7/10, PIANO-3a.md:77. Grid: | R10 | attuale: livello registri | A: piattaforma (6 funzioni) + `atg_registri.h` | B: come piano |
Question D12: usare la forma B? Recommendation: A because permette di provare M5-M7 prima di pagare. Header: Livello piattaforma
Options:
A) Applica (recommended) — +1-2 h in G2.
B) Lascia — M6/M7 provate solo sulla F2.
State: approved
Actual answer: A, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R11-R15: qualità (Q1-Q5)
Finding: Q1 MEDIO 9/10 r. 80; Q2 MEDIO 8/10 r. 88; Q3 BASSO 8/10 r. 65; Q4 BASSO 8/10 r. 61; Q5 BASSO 5/10 r. 67.
Grid (una riga ciascuno, scelte indipendenti):
| R11 tetto | attuale: 4 valori | A: un valore + prova | B: come piano |
| R12 uscita | attuale: fino a 150+ righe a mano | A: ≤ 40 righe + riga di controllo | B: come piano |
| R13 Paderborn | attuale: "30 µs del driver" | A: etichetta "altra cosa" | B: come piano |
| R14 letture in volo | attuale: "1, 4, 16, 31" | A: valori del registro | B: come piano |
| R15 numactl | attuale: solo numactl | A: ripiego `/sys` + `lspci` | B: come piano |
Questions D13-D17 (una per riga): applicare il rimedio? Recommendation per ognuna: A because è testo o poche righe e
toglie un errore possibile. Header: Qualità Qn. Options: A) Applica (recommended) — CC ≤ 10 min ciascuna. B) Lascia.
State: approved (tutte e cinque)
Actual answer: A per D13, D14, D15, D16, D17, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: i cinque rimedi della sezione 4.2, più il tempo massimo nell'attesa di fine.
History: nessuna.

### R16-R18: prove (T1-T3)
Grid:
| R16 piattaforma finta | attuale: nessuna | A: finta per BAR4, DMA, metriche | B: come piano |
| R17 guasti in più | attuale: 3 | A: +4 (A2, A3, S3, tempo massimo) | B: come piano |
| R18 G3 | attuale: 4 × 7 punti, 2-3 h | A: 2 × 2 punti nella prova del banco, ~1 h | B: come piano |
Questions D18-D20: applicare? Recommendation: A because R16/R17 coprono guasti visti qui; R18 toglie lavoro già
misurato dalla sonda (copertura: si prova la formula su 4 punti invece di 28, rischio basso perché la formula è
lineare per costruzione del banco). Header: Prove Tn. Options: A) Applica (recommended). B) Lascia.
State: approved (tutte e tre)
Actual answer: A per D18, D19, D20, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: sezione 4.3.
History: nessuna.

### R19-R20: prestazioni (P1-P2)
Grid: | R19 cache | attuale: stesso indirizzo | A: anche versione con bit 6 | B: come piano | ; | R20 barriera | attuale: thread liberi | A: thread fissati, "valore basso" | B: come piano |
Questions D21-D22: applicare? Recommendation: A because costa minuti nella stessa corsa. Header: Prestazioni Pn.
Options: A) Applica (recommended). B) Lascia.
State: approved
Actual answer: A per D21 e D22, auto 21/12 (deciso da Claude, da rivedere)
Accepted scope: sezione 4.4.
History: nessuna.

### R21: TODO
Proposta: **What** rigenerare il FNX-IR del 64 core (k 80 e k 96) e fare la matrice 8 × 8 vera; **Why** N3 la chiede e
oggi si usa l'intervallo 8,7-35,6 KB (R4 del piano); **Pros** t_x con un intervallo più stretto; **Cons** ~2 g
(`installa-rocket.sh`), molta memoria (picco 5,9 GB, `t8-64core-k80-sposta.txt`); **Context** `analisi/misura_fra_fpga.py`
già conta le coppie, basta salvare tutta la matrice; **Depends on** niente della 3a.
Question D23: A) Aggiungi a TODOS.md (recommended) B) Salta C) Fai ora. Recommendation: A because non blocca la 3a.
State: approved. Actual answer: A, auto 21/12 (deciso da Claude, da rivedere). **Non persistito**: `TODOS.md` non
esiste e il chiamante permette solo questo rapporto. Accepted scope: voce TODO da scrivere quando permesso.

Approval readiness: PASS — R1-R21 controllati, ognuno con risposta "auto 21/12 (deciso da Claude, da rivedere)";
nessun rimedio senza risposta.

## 11. Piano di lavoro con le correzioni (proposto; `PIANO-3a.md` non è stato toccato)

| Lavoro | Piano | Con le correzioni (STIMATO) |
| --- | --- | --- |
| G1 banco | 4-6 h | 2-3 h (S1), in `banco.cpp` (D2) |
| G2 programma | 5-7 h | 7-9 h (forma B + piattaforma finta, R10, R16) |
| G3 taratura | 2-3 h | ~1 h (R18) |
| G4 guasti | 2 h | 3 h (R17) |
| G5 script | 4-5 h | 4,5-5,5 h (R6, R8, R11, R12, R15) |
| G6 conto | 3 h | 4 h (R7) |
| ricerca, gstack, revisori | 9-11 h | 9-11 h |
| **Totale gratis** | **29-37 h** | **30,5-36,5 h, arrotondo 30-38 h** |

Corsa: stessi 2,27 € tipici e 5,10 € di tetto (le aggiunte costano secondi: M2 a 10.000 ripetizioni ~1 s).

## Implementation Tasks
Synthesized from this review's findings. Each task derives from a specific finding above. Run with Claude Code or
Codex; checkbox as you ship. Rapporto fra ore umane e CC: prove ~50x, codice ~30x, script ~30x (supposto).

- [ ] **T1 (P1, human: ~3h / CC: ~15min)** — misura — M2 a un giro ripetuto, L_w = M2 − M1
  - Surfaced by: Architettura — A1 (`PIANO-3a.md:60`)
  - Files: `lab/rtl-fpga/fase3a/misura/misura.c`, `banco/banco.cpp`
  - Verify: banco con LW = LR = 200 → M2 ≈ 410 cicli, M1 ≈ 206
- [ ] **T2 (P1, human: ~3h / CC: ~15min)** — misura — dati nuovi per ripetizione, corsa di pulizia, controllo M2 > M1 + 10
  - Surfaced by: Architettura — A2
  - Files: `misura/misura.c`, `banco/banco.cpp`
  - Verify: banco "M1, M4, M2" → ERRORE, non 206
- [ ] **T3 (P1, human: ~1h / CC: ~5min)** — aws — bus master acceso e controllato
  - Surfaced by: Architettura — A3
  - Files: `aws/sulla_macchina.sh`, `misura/piattaforma_vera.c`
  - Verify: `test_aws_finto.sh` con `lspci` finto `BusMaster-` → chiamata a `setpci`; banco "tutto SLVERR" → ERRORE
- [ ] **T4 (P1, human: ~2h / CC: ~20min)** — conto — formula con T_attesa e max separati
  - Surfaced by: Architettura — A4
  - Files: `conto/otto.py`, `conto/otto.awk`
  - Verify: stessi numeri nei due; caso con scrittore più lento ≠ lettore più carico
- [ ] **T5 (P1, human: ~1h / CC: ~10min)** — misura — buffer: pagine grandi, root, `pa != 0`
  - Surfaced by: Scope — S3
  - Files: `misura/piattaforma_vera.c`, `aws/sulla_macchina.sh`
  - Verify: prova con `pa = 0` finto → ERRORE prima di scrivere il registro
- [ ] **T6 (P1, human: ~6h / CC: ~1h)** — misura — livello piattaforma (forma B) + finta per BAR4, DMA, metriche
  - Surfaced by: Architettura (due forme), Prove — T1
  - Files: `misura/piattaforma.h`, `piattaforma_vera.c`, `piattaforma_finta.c`, `atg_registri.h`
  - Verify: tutto `misura.c` (M1-M9) gira in locale con la finta
- [ ] **T7 (P2, human: ~1h / CC: ~5min)** — banco — 4 file AWS + define; `awready` fisso
  - Surfaced by: Scope — S1; Architettura — A6
  - Files: `banco/Makefile` o script di build
  - Verify: build rc=0 senza toccare i file AWS (`sha256sum` uguali al commit)
- [ ] **T8 (P2, human: ~1h / CC: ~10min)** — aws — contatori della shell per misura; banda per ultima
  - Surfaced by: Architettura — A5, A6
  - Files: `aws/sulla_macchina.sh`
  - Verify: `test_aws_finto.sh` con metriche finte che salgono → ERRORE e ricaricamento
- [ ] **T9 (P2, human: ~1h / CC: ~10min)** — aws — un solo tetto in tutti gli script
  - Surfaced by: Qualità — Q1
  - Files: `aws/lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`, `costo.py`
  - Verify: prova che fallisce se uno script ha un altro numero
- [ ] **T10 (P2, human: ~1h / CC: ~10min)** — aws — riassunto ≤ 40 righe e riga di controllo
  - Surfaced by: Qualità — Q2
  - Files: `aws/sulla_macchina.sh`, `raccogli.sh`
  - Verify: AWS finto con una riga cambiata → controllo fallisce
- [ ] **T11 (P2, human: ~1h / CC: ~10min)** — piano — C1 con `cl_sde`, etichetta di Paderborn, valori di 0x14, ripiego senza `numactl`
  - Surfaced by: Scope — S2; Qualità — Q3, Q4, Q5
  - Files: `docs/rtl-fpga/fase3a/PIANO-3a.md`
  - Verify: rilettura
- [ ] **T12 (P2, human: ~2h / CC: ~15min)** — banco — guasti in più (A2, A3, S3, tempo massimo) e G3 ridotto
  - Surfaced by: Prove — T2, T3
  - Files: `banco/banco.cpp`
  - Verify: ogni guasto dà ERRORE; G3 4 punti con a = 6-7, b = 1, c = 1
- [ ] **T13 (P3, human: ~30min / CC: ~5min)** — misura — M3/M4 anche con indirizzo che cresce; M8 con thread fissati
  - Surfaced by: Prestazioni — P1, P2
  - Files: `misura/misura.c`
  - Verify: due righe di banda per M3/M4

Task JSONL per `/autoplan`: **non persistito** (scrittura in `.gstack/tmp/` vietata dal chiamante); le righe sono la
lista sopra.

## Unresolved decisions

Unresolved decisions that may bite you later: nessuna senza risposta. Tutte le 23 risposte sono di Claude
("deciso da Claude, da rivedere"): Mirco può cambiarle una per una.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is (disposizione più piccola, stesso scopo)
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY`: vedi sotto), 2 unverified premises
- Architecture Review: 6 issues found (A1-A6) + 1 scelta di forma
- Code Quality Review: 5 issues found (Q1-Q5)
- Test Review: diagram produced, 20 gaps identified (3 rilievi T1-T3)
- Performance Review: 2 issues found (P1, P2)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 items proposed to user (non persistito)
- Failure modes: 2 critical gaps flagged (A1, A2; chiusi dai rimedi accettati)
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; ripiego interno senza strumento Agent)
- Parallelization: 3 lanes, 3 parallel / 1 sequential (G1 → G2)
- Lake Score: 21/21 = risposte che prendono l'opzione completa / risposte valutate

Scope Challenge (3) e voce esterna (0) contati a parte; `issues_found` delle quattro sezioni = 6 + 5 + 3 + 2 = 16.

## Appendici

### Appendice A. Copia non modificata del piano (`PIANO-3a.md`, sha256 71a52443378b4c00)

````markdown
# Fase 3a, parte gratis e N3: misura dello scambio FPGA → memoria host → FPGA (piano, 21/12/2026)

Richiesta: Mirco, 21/12/2026 12:07 UTC ("Thread 2 va bene così", nel progetto). Quota F di oggi: 32 vCPU, quindi una
sola f2.6xlarge (1 FPGA). Cartelle di questo lavoro: `lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/`.

## 0. In breve

**Sì, la misura del viaggio FPGA → memoria host → FPGA su una f2.6xlarge si può preparare tutta a 0 €, e costa meno del
previsto:** circa 2,27 € tipici, tetto 5,10 € (STIMATO, `lab/rtl-fpga/fase3a/costo.py`, rifatto in `costo.awk`),
contro gli 8,90 € del piano (4 h). Motivo: AWS pubblica un'immagine FPGA già pronta (`agfi-09d63a981b83fa3ea`,
esempio `cl_dram_hbm_dma`) che contiene un generatore di traffico verso la memoria dell'host (PCIM) con un contatore
di cicli dentro la FPGA. Si usa così com'è: **nessuna sintesi, nessuna immagine nostra, nessuna m7i.**

**Non sono d'accordo con una parte del compito come era scritto** ("il circuito di misura, simulato in Verilator"):
scrivere un circuito nostro vorrebbe dire pagare sintesi e immagine per misurare una cosa che il circuito di AWS
misura già. Regola del progetto: se esiste già, si usa quello. Il "circuito" diventa quindi: il circuito di AWS non
modificato + un banco Verilator nostro attorno ad esso + il programma host nostro. Un circuito nostro resta il piano B
(sezione 6), se quello di AWS non bastasse.

## 1. Cosa esiste già (cercato prima di proporre)

Nel repository:
- `docs/rtl-fpga/PIANO-v4.md` §6 fase 3a (r. 337-360) e §11 N3; `controllo-piano/CONTROLLO.md` §N3 (r. 234-246):
  cosa misurare, due modi (con il driver; PCIM con attesa attiva), catena.
- `docs/rtl-fpga/FASE0-crediti-quota.md` §3.2 voce C: con 24 vCPU si misura FPGA → memoria host → stessa FPGA su
  f2.6xlarge. È questo lavoro.
- `docs/rtl-fpga/idee-fable/RISULTATI-BANDA-HOST.md`: regole di PCIM (scritture da 512 bit, niente confine di 4 KB,
  8 µs per canale), tetto teorico della PCIe; dice "XDMA non supportato": **superato**, oggi la shell XDMA c'è (sotto).
- `docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` r. 67-71: misurare anche lo scambio avviato dalla FPGA, non solo
  il driver (circa 30 µs per chiamata contro meno di 3 µs, RIPORTATO su FPGA di Paderborn).
- `docs/rtl-fpga/vivado-licenza/` e `lab/rtl-fpga/vivado-licenza/`: il modo già provato con Mirco per accendere una
  macchina da CloudShell (`lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`, prove con AWS finto). Si riprende lo schema
  (copiato in questa cartella, non modificato là).
- `lab/rtl-fpga/fase2/numeri/soglia.py`: come t_x entra nella velocità (1 / (VCPL / f + t_x)).
- `lab/rtl-fpga/fase2/risultati/t8-64core-k80-sposta.txt`: Rocket a 64 core su 8 FPGA, 34.865 parole da 16 bit
  scambiate per ciclo, coppia più carica (3, 6) 2.545 parole (MISURATO dalla fase 2).
- Nessun circuito di misura, nessun programma host, nessun numero misurato di PCIM: cercato (`grep` di PCIM, XDMA,
  t_x, fase3a in `docs/` e `lab/`).

Fuori dal repository (AWS, `aws/aws-fpga` ramo `f2`, commit `c0671419`, letto il 21/12):
- `hdk/cl/examples/cl_dram_hbm_dma/README.md` r. 156-158: immagine pubblica `agfi-09d63a981b83fa3ea`, shell XDMA,
  solo us-east-1 (RIPORTATO).
- `design/cl_tst.sv` (il generatore, "ATG"): registri a OCL 0x000-0x0FF; `rd_timer` conta i cicli di `clk_main_a0`
  (250 MHz, 4 ns) da "via" fino all'ultima risposta di lettura (r. 1031-1035); in "sync mode" una lettura parte solo
  dopo la risposta (bresp) della scrittura corrispondente (r. 668-671, 1002-1006); confronto dei dati letti con quelli
  scritti (bit 3); numero di giri (bit 5, 0xc0). `wr_timer` conta solo il tempo di emissione, non aspetta bresp (r. 818).
- `verif/tests/cl_dram_hbm_dma_utils.svh` r. 206-300: la sequenza di registri che usa AWS per il generatore PCIM.
- `sdk/userspace/include/fpga_dma_mem.h` r. 57-65: `fpga_dma_mem_map_huge` dà un buffer da 2 MiB con il suo indirizzo
  fisico (serve al generatore). `fpga_pci.h`: `fpga_pci_attach`, `peek`, `poke`, `write_burst`.
- `hdk/docs/XDMA_Install.md`: driver XDMA, scaricato da GitHub al momento.
- Numeri pubblici di latenza PCIM su F2: cercati, non trovati (come nel file della banda).

## 2. Cosa si misura (tutto sulla stessa f2.6xlarge, in una corsa)

Ogni numero di questa tabella sarà MISURATO; oggi non c'è.

| # | Misura | Come | Cosa dice |
| --- | --- | --- | --- |
| M1 | Lettura dalla memoria host, n × 64 B, n = 1, 2, 4, 8, 16, 32, 64, una alla volta | generatore, solo letture, 10.000 giri; `rd_timer` / giri | latenza FPGA → memoria host → FPGA di una lettura |
| M2 | Scrittura + rilettura degli stessi byte, stessi n | generatore, sync mode + confronto, 10.000 giri | **il viaggio intero**: la FPGA scrive, aspetta la conferma, rilegge e trova i dati giusti |
| M3 | Banda in lettura con 1, 4, 16, 31 letture in volo, 4 KB per lettura | generatore, 0x14 | banda massima per la parte lettura |
| M4 | Banda in scrittura, 4 KB per scrittura | `wr_timer` (tempo di emissione) su 10.000 giri | banda massima della scrittura |
| M5 | Il modo con l'host: la FPGA scrive, l'host se ne accorge | l'host scrive "via" (OCL) e legge la memoria finché vede i dati; orologio della CPU | tempo del modo "l'host consegna" (ISA §5) |
| M6 | Host → FPGA: scrittura nella memoria della scheda da BAR4 (write combining) e lettura OCL | `fpga_pci_write_burst` + `peek`; orologio della CPU | l'altra metà del modo con l'host |
| M7 | Driver XDMA, 64 B - 1 MiB, nei due versi | `/dev/xdma0_h2c_0`, `/dev/xdma0_c2h_0` | il modo "una chiamata al driver" (circa 30 µs secondo Paderborn, RIPORTATO) |
| M8 | Barriera fra 8 thread dell'host | 8 thread, 100.000 barriere | il costo di mettere d'accordo 8 FPGA dall'host |
| M9 | Topologia | `lscpu`, `numactl -H`, `lspci -vv` (nodo NUMA della FPGA) | se la f2.6xlarge vede uno o due nodi di memoria |

Ogni misura si ripete 5 volte e si danno minimo, mediana e massimo. Se M9 trova due nodi NUMA, M1-M2 si rifanno con il
buffer sull'altro nodo (attraversamento del socket misurato gratis); se ne trova uno (atteso), resta STIMATO.

## 3. Cosa si fa gratis su questa macchina

| Lavoro | Cosa | Prova che deve passare |
| --- | --- | --- |
| G1 | Banco Verilator: `cl_tst.sv`, `bram_2rw.sv`, `bram_1w1r.sv` di AWS al commit fissato, **non modificati**, dentro un banco nostro (`tb_atg.sv` + `memoria_host.cpp`): memoria host finta con latenza scelta, bus OCL finto con l'impulso di `cfg_wr` come in `cl_ocl_slv.sv` | Verilator compila i file di AWS senza toccarli |
| G2 | Programma delle misure in C (`misura.c`), con un solo livello per i registri: `bus_vero.c` (SDK AWS, sulla F2) e `bus_verilator.cpp` (qui) | lo stesso `misura.c` gira nei due |
| G3 | Taratura: con la memoria finta a latenza L nota (0, 100, 500, 1.000 cicli) si legge `rd_timer` e si ricava quanto aggiunge il generatore stesso: `rd_timer = a + b·L + c·n` | la formula torna su tutti i punti; sulla F2 si sottrae a |
| G4 | Guasti: memoria che cambia un bit, risposta SLVERR, nessuna risposta | il programma li vede e scrive ERRORE, non un numero |
| G5 | Script AWS (`lancia.sh`, `sulla_macchina.sh`, `raccogli.sh`) presi da `vivado-licenza/` e cambiati per la f2.6xlarge; prova con AWS finto | tetto di 120 min, spegnimento che cancella la macchina, controllo finale "0 macchine, 0 dischi" |
| G6 | Programma del conto a 8 FPGA (`otto.py`, rifatto in `otto.awk`) che prende i numeri di M1-M8 | stesso risultato nei due modi |

## 4. La corsa su f2.6xlarge (a pagamento: prima il sì di Mirco)

Mirco lancia `lancia.sh` da CloudShell (us-east-1), come per la prova di Vivado. La macchina: FPGA Developer AMI
1.19.5 (`ami-00a9175da40155cbe`, già abbonata), si cancella da sola allo spegnimento, `shutdown` a 120 min dal suo
avvio. Sulla macchina: clona `aws/aws-fpga` al commit fissato, `sdk_setup.sh`, carica l'immagine pubblica, prova il
driver XDMA (se non si installa, M7 si salta e il resto va avanti), lancia le misure, scrive righe `FNX|...` sulla
console e si spegne. `raccogli.sh` legge la console, stampa le righe e controlla che non resti niente acceso.

Costo (STIMATO, `costo.py` e `costo.awk`, stesso risultato): **2,27 € tipico** (60 min), **tetto 5,10 €** (135 min:
120 di tetto + 15 di avvio, disco da 300 GB). Quota: 24 vCPU su 32. Le quattro protezioni del piano (spegnimento
automatico, allarme, script nel repo, budget) sono quelle già usate per Vivado.

## 5. Da 1 FPGA a 8 FPGA: come si stima (G6)

Cosa resta stimato dopo la corsa: solo quello che con una FPGA non esiste, cioè (a) 8 FPGA che usano la memoria
insieme e (b) il passaggio da un socket all'altro. Il resto è misurato.

**Modo PCIM diretto** (ogni FPGA scrive le sue uscite in memoria host, ogni FPGA legge quello che le serve):

t_x(8) = max_i [ L_v + W_i / B_w + R_i / B_r ] × k + Δ_s

- L_v = viaggio intero di M2 con n = 1 (MISURATO dopo la corsa), meno il tempo del generatore (G3);
- W_i, R_i = byte che la FPGA i scrive e legge per ciclo, in blocchi da 64 B per ogni destinazione (dal programma
  della fase 2: Rocket a 64 core, 34.865 parole da 16 bit, coppia più carica 2.545; la matrice 8 × 8 completa chiede
  il FNX-IR del 64 core, che non è su questa macchina: vedi rischio R4);
- B_w, B_r = bande di M3 e M4 (MISURATE);
- k = rallentamento con 8 FPGA insieme (STIMATO): il traffico totale per ciclo è circa 2 × 70 KB = 140 KB; a un ciclo
  ogni 10 µs sono 14 GB/s, piccoli rispetto alla memoria di un host a due socket. Si scrive con un intervallo
  dichiarato (k da 1,0 a 1,5) e la catena lo misura nella fase 4;
- Δ_s = costo dell'altro socket (STIMATO se M9 vede un solo nodo). Regola di disegno che lo riduce: ogni FPGA scrive
  nella memoria del socket di chi legge, così le letture restano sul socket proprio.

**Modo con l'host** (come ISA §5 lo descrive oggi): t_x(8) = max_i [ M5 + R_i / B_mmio ] + M8, con B_mmio da M6.

Uscita: t_x(8) con il suo intervallo, messo in `soglia.py` della fase 2 (dall'esterno, senza toccarlo) per dare la
velocità su lr10 con t_x misurato al posto dei due punti 2 µs e 10 µs. Confronto: il budget di 14,68 µs per ciclo
(piano v3) e i margini 1,40-1,65 (2 µs) e 1,07-1,26 (10 µs) di `fase2/RISULTATI-fase2.md`.

## 6. Stima da senior, lavoro per lavoro, e piano B

Stime STIMATE da me, in ore di lavoro. Motivo scritto per ognuna.

| Lavoro | Stima | Motivo | Piano B |
| --- | --- | --- | --- |
| Ricerca e questo piano | 3 h (fatto) | letti piano, fase 0, fase 2, codice AWS | - |
| G1 banco Verilator attorno al generatore | 4-6 h | 1.462 righe SystemVerilog di AWS mai passate da Verilator: costrutti da accettare con opzioni, non con modifiche | B1: opzioni di Verilator (`-Wno-...`, `--no-timing`); B2: se un costrutto non passa, un ATG nostro uguale nei registri, provato in Verilator, usato solo per provare `misura.c` (sulla F2 resta quello di AWS) |
| G2 programma delle misure, due livelli | 5-7 h | 9 misure, due bus, uscite in righe `FNX|` | se `fpga_dma_mem_map_huge` non dà l'indirizzo giusto (IOMMU), B: buffer del driver XDMA (C2H) come memoria di destinazione |
| G3 taratura | 2-3 h | 4 latenze × 7 lunghezze, formula, controllo | se la formula non torna, si sottrae il valore misurato a L = 0 per ogni n |
| G4 guasti | 2 h | 3 guasti nel modello della memoria | - |
| G5 script AWS e prova con AWS finto | 4-5 h | si riprendono 3 script già provati; nuovi: f2.6xlarge, clone dell'SDK, driver, immagine | se il clone da GitHub sulla macchina non va: i file dell'SDK necessari nel carico (limite 16 KB del user-data: oltre, da S3 con il sì di Mirco) |
| G6 conto a 8 FPGA, due modi | 3 h | formula sezione 5, intervalli | - |
| gstack e revisore esterno (piano, codice, risultati) | 6-8 h | le fasi passate hanno chiesto 3-6 giri per lavoro | - |
| **Totale gratis** | **29-37 h, circa 4-5 giorni** | il piano v4 dava 2 g (circuito) + 1,5-2 g (N3) = 3,5-4 g | - |
| Corsa su f2.6xlarge | 1 h di macchina, tetto 2 h 15 min | avvio 5 min, SDK e driver 15, immagine 2, misure 20, margine 18 (STIMATO) | sotto |

Se una parte finisce fuori dal ±30% della sua stima, si rilegge da capo (regola del piano v4 §5).

**Catena se la corsa va male (dalla meno cara):**
- C1: l'immagine pubblica non si carica (versione della shell): si prova `agfi-064211c86af3e2d62` (`cl_mem_perf`, stessa
  shell) per M6-M8 e si cerca un'altra immagine pubblica con PCIM; 0 € in più se nella stessa corsa;
- C2: il generatore di AWS non basta (per esempio la sync mode non fa quello che dice il commento): circuito nostro
  (lettore che aspetta un numero di sequenza), provato in Verilator con lo stesso banco, poi sintesi e immagine su
  m7i.4xlarge (quota Standard 64 vCPU, approvata): circa 2 h di m7i, 2,27 € STIMATO con lo stesso conto, + 2-3 g;
- C3: il driver XDMA non si installa: M7 si salta, resta il modo PCIM e il modo con l'host via OCL e BAR4 (non serve
  il driver);
- C4: si continua con le fasi gratis (regola dei 4 mesi), con t_x come intervallo.

## 7. Rischi

- R1: indirizzo fisico del buffer. Il generatore scrive all'indirizzo che gli diamo; se la macchina ha una IOMMU che
  traduce, l'indirizzo dell'SDK potrebbe non essere quello che vede la scheda. Prova: M2 con confronto acceso fallisce
  subito (si vede in G4 come errore) e la corsa passa al piano B di G2. NON verificato prima della corsa.
- R2: timeout di 8 µs su PCIM: dopo un timeout il bus non funziona più fino al ricaricamento dell'immagine
  (RIPORTATO, specifica della shell). Le misure partono dalle piccole; dopo un errore si ricarica l'immagine.
- R3: M5-M7 usano l'orologio della CPU: c'è il rumore della macchina virtuale. Per questo 5 ripetizioni e la mediana.
- R4: la matrice 8 × 8 completa (N3, prima riga) chiede il FNX-IR del 64 core, che non è su questa macchina
  (rigenerarlo: `installa-rocket.sh`, circa 2 g). Oggi si usano il totale (34.865 parole) e la coppia più carica
  (2.545): R_i sta fra il medio (34.865 × 2 B / 8 = 8,7 KB) e 7 × 2.545 × 2 B = 35,6 KB. Basta per il conto con
  l'intervallo; la matrice vera si aggiunge quando il FNX-IR c'è.
- R5: lr10 non ha FNX-IR (fase 2): i suoi byte scambiati si stimano dal 64 core in proporzione, come fa già la fase 2.

## 8. Cosa serve da Mirco

1. Niente fino alla fine della parte gratis.
2. Poi un sì alla corsa su f2.6xlarge (2,27 € tipici, tetto 5,10 €), con i comandi da incollare in CloudShell.
````

### Appendice B. Sonda della revisione (`/tmp/sonda-atg/sonda.cpp`, sha256 750a58f68d1eda2b)

Build (Verilator 5.054, `/home/claude/strumenti/ambiente.sh`; `A=/home/claude/ext/aws-fpga/hdk`):
`verilator --cc --exe --build -j 4 -O2 -Wno-fatal +define+NO_XILINX_XPM_RAM --top-module cl_tst --Mdir obj2
$A/cl/examples/cl_dram_hbm_dma/design/cl_tst.sv $A/common/lib/flop_fifo.sv $A/common/lib/bram_2rw.sv
$A/common/lib/bram_1w1r.sv sonda.cpp` → rc=0. La sonda è stata fatta girare con tre sequenze di `prova(...)` nel
`main` (il file qui sotto ha l'ultima; le prime due erano: [M2 1 giro, M2 1 giro, M1 1 giro, M1 1.000, M1 1.000 n=64,
M2 1 giro, M2 1.000, M2 1.000 n=64, M4 1.000, M2 1 giro, M2 1 giro] e, con `awready = (ciclo % 3 != 0)` in
`sonda_aw.cpp`, [M2 1.000]). Uscite (LW = LR = 200 cicli; colonne ridotte, righe complete nella sezione 4.1):

```
M2 1 giro, appena acceso           giri      1 n  1: rd_timer       410  errore 0
M1 solo letture                    giri      1 n  1: rd_timer       206
M1 solo letture                    giri   1000 n  1: rd_timer    206999  per giro 207.0
M1 solo letture, 4 KB              giri   1000 n 64: rd_timer    269999  per giro 270.0
M2 sync 1000 giri                  giri   1000 n  1: rd_timer    207203  per giro 207.2  errore 0
M2 sync 1000 giri, 4 KB            giri   1000 n 64: rd_timer    270266  per giro 270.3  errore 0
-- sequenza 2 --
M1 solo letture, 1 giro            giri      1 n  1: rd_timer       206
M4 solo scritture, 1000 giri       giri   1000 n  1: wr_timer      2000
M2 1 giro dopo M4                  giri      1 n  1: rd_timer       206  errore 0   <-- lettura in anticipo, non vista
M2 1 giro, ancora                  giri      1 n  1: rd_timer       410  errore 0
-- sequenza 3 (awready basso 1 ciclo su 3) --
M2 sync 1000 giri                  giri   1000 n  1: per giro 207.2; AW accettati senza dati: 1000
```

```cpp
// Sonda della revisione (non fa parte del piano): cl_tst di AWS non modificato, memoria host finta con latenza fissa.
// Domanda: in sync mode con N giri, rd_timer/N e' scrittura+conferma+lettura, o solo la lettura?
#include "Vcl_tst.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <deque>
#include <map>
#include <array>

static Vcl_tst* m;
static uint64_t ciclo = 0;
static int LW = 200, LR = 200;            // cicli: scrittura -> bresp, lettura -> primo dato
struct Ar { uint32_t id; uint64_t addr; uint32_t len; uint64_t pronto; };
struct Bq { uint32_t id; uint64_t pronto; };
static std::deque<Ar> rq; static std::deque<Bq> bq;
static std::map<uint64_t, std::array<uint32_t,16>> mem;
static bool w_attivo = false; static uint64_t w_addr = 0; static uint32_t w_id = 0; static uint32_t r_beat = 0;
static std::deque<std::pair<uint64_t,uint32_t>> aw_q;
static long aw_persi = 0;

static void fronte() {
  // uscite della memoria, decise prima del fronte
  m->awready = 1; m->wready = 1; m->arready = 1;
  m->bvalid = 0; m->rvalid = 0; m->rlast = 0; m->bresp = 0; m->rresp = 0;
  bool dai_b = !bq.empty() && bq.front().pronto <= ciclo;
  if (dai_b) { m->bvalid = 1; m->bid = bq.front().id; }
  bool dai_r = !rq.empty() && rq.front().pronto <= ciclo;
  if (dai_r) {
    Ar& a = rq.front(); m->rvalid = 1; m->rid = a.id; m->rlast = (r_beat == a.len);
    auto& d = mem[a.addr + 64ull * r_beat]; for (int i = 0; i < 16; i++) m->rdata[i] = d[i];
  }
  m->clk = 0; m->eval();
  // campiona gli ingressi della memoria (uscite del generatore) prima del fronte
  bool aw = m->awvalid && m->awready, w = m->wvalid && m->wready, ar = m->arvalid && m->arready;
  uint64_t awa = m->awaddr; uint32_t awl = m->awlen, awi = m->awid;
  uint64_t ara = m->araddr; uint32_t arl = m->arlen, ari = m->arid;
  std::array<uint32_t,16> wd; for (int i = 0; i < 16; i++) wd[i] = m->wdata[i];
  bool wl = m->wlast;
  m->clk = 1; m->eval(); ciclo++;
  if (dai_b) bq.pop_front();
  if (dai_r) { if (m->rlast) { rq.pop_front(); r_beat = 0; } else r_beat++; }
  if (aw) aw_q.push_back({awa, awi});
  if (w) {
    if (!w_attivo) { if (aw_q.empty()) { aw_persi++; } else { w_addr = aw_q.front().first; w_id = aw_q.front().second; aw_q.pop_front(); w_attivo = true; } }
    mem[w_addr] = wd; w_addr += 64;
    if (wl) { bq.push_back({w_id, ciclo + LW}); w_attivo = false; }
  }
  if (ar) rq.push_back({ari, ara, arl, ciclo + LR});
}
static void scrivi(uint32_t a, uint32_t v) {
  m->cfg_addr = a; m->cfg_wdata = v; m->cfg_wr = 1; fronte(); m->cfg_wr = 0;
  for (int i = 0; i < 50 && !m->tst_cfg_ack; i++) fronte();
  fronte(); fronte();
}
static uint32_t leggi(uint32_t a) {
  m->cfg_addr = a; m->cfg_rd = 1; fronte(); m->cfg_rd = 0;
  for (int i = 0; i < 50 && !m->tst_cfg_ack; i++) fronte();
  fronte(); fronte(); return m->tst_cfg_rdata;
}
static uint64_t leggi64(uint32_t a) { uint64_t lo = leggi(a); return lo | ((uint64_t)leggi(a + 4) << 32); }

// go: 1 = solo scritture, 2 = solo letture, 3 = scrittura + lettura in sync mode con confronto
static void prova(const char* nome, int go, uint64_t giri, uint32_t n, uint32_t letture_in_volo) {
  rq.clear(); bq.clear(); aw_q.clear(); w_attivo = false; r_beat = 0;
  uint32_t modo = (1u << 26) | (1u << 24) | (1u << 5);   // incr AWID, incr ID, iteration mode (come AWS + bit 5)
  if (go == 3) modo |= (1u << 4) | (1u << 3);              // sync + confronto (come AWS quando scrive e legge)
  scrivi(0x30, 1); scrivi(0xb0, 1); scrivi(0x00, modo); scrivi(0x14, letture_in_volo - 1);
  uint64_t base = 0x123400000ull;
  scrivi(0x1c, 0); scrivi(0x20, (uint32_t)base); scrivi(0x24, base >> 32); scrivi(0x28, 0x6c93af50); scrivi(0x2c, n - 1);
  scrivi(0x3c, 0); scrivi(0x40, (uint32_t)base); scrivi(0x44, base >> 32); scrivi(0x48, 0x6c93af50); scrivi(0x4c, n - 1);
  scrivi(0x10, 0); scrivi(0xc0, (uint32_t)giri); scrivi(0xc4, 0); scrivi(0xc8, (uint32_t)giri); scrivi(0xcc, 0);
  if (go == 2) { // prepara la memoria con i dati attesi (solo letture)
    for (uint32_t b = 0; b < n; b++) { std::array<uint32_t,16> d; for (int i = 0; i < 16; i++) d[i] = 0x6c93af50 + 16*b + i; mem[base + 64*b] = d; }
  }
  scrivi(0x08, go);
  uint64_t t0 = ciclo; while ((leggi(0x08) & 7) && ciclo - t0 < 50000000ull) {}
  uint64_t rt = leggi64(0xf8), wt = leggi64(0xf0), rr = leggi64(0xa0); uint32_t err = leggi(0xb0);
  printf("%-34s giri %6lu n %2u in_volo %2u: rd_timer %9lu  rd_timer/giri %8.1f  wr_timer %8lu  risposte %lu  errore %u  aw_persi %ld\n",
         nome, (unsigned long)giri, n, letture_in_volo, (unsigned long)rt, (double)rt / giri, (unsigned long)wt, (unsigned long)rr, err, aw_persi);
}

int main(int argc, char** argv) {
  Verilated::commandArgs(argc, argv);
  m = new Vcl_tst; m->rst_n = 0; m->cfg_wr = 0; m->cfg_rd = 0;
  for (int i = 0; i < 10; i++) fronte();
  m->rst_n = 1; for (int i = 0; i < 10; i++) fronte();
  printf("latenza finta: scrittura->bresp LW=%d cicli, lettura->dato LR=%d cicli\n", LW, LR);
  prova("M1 solo letture, 1 giro", 2, 1, 1, 1);
  prova("M4 solo scritture, 1000 giri", 1, 1000, 1, 1);
  prova("M2 1 giro dopo M4 (scritture > letture)", 3, 1, 1, 1);
  prova("M2 1 giro, ancora", 3, 1, 1, 1);
  delete m; return 0;
}
```

### Appendice C. Piano dei test per `/qa` (non persistito)

Percorso previsto: `~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261221-123000.md`
(non scritto: il chiamante permette solo questo rapporto).

```markdown
# Test Plan
Generated by /plan-eng-review on 2026-12-21
Branch: claude/agenti
Branch-Source: git-raw
Repo: Mircoguidetti/fenvix

## Affected Pages/Routes
- nessuna pagina: script CloudShell (lancia.sh, raccogli.sh) e programma sulla macchina (misura.c)

## Key Interactions to Verify
- Mirco incolla lancia.sh in CloudShell → FNX|INIZIO entro 15 min, se no la macchina si termina
- Mirco incolla raccogli.sh → righe FNX (≤ 40) + riga di controllo, macchina terminata, 0 macchine e 0 dischi

## Edge Cases
- M2 subito dopo una corsa di sole scritture → ERRORE, non 206 cicli
  Value: protects=lettura in anticipo visibile; fails_when=dati fissi o pulizia tolta; why_new=G4 non lo ha; seam=none; no_claim=shell vera (memoria finta)
- BusMaster- dopo il caricamento → setpci, poi PCIM funziona; se no ERRORE
  Value: protects=niente corsa sprecata; fails_when=setpci tolto; why_new=piano non lo nomina; seam=lspci finto; no_claim=comportamento vero della F2
- indirizzo fisico 0 → ERRORE prima di programmare il generatore
  Value: protects=nessuna scrittura all'indirizzo 0; fails_when=controllo tolto; why_new=nuovo; seam=none; no_claim=valore vero della F2
- 0xc0/0xc8 = 0 in iteration mode → tempo massimo, ERRORE
  Value: protects=nessuna attesa infinita; fails_when=attesa senza limite; why_new=nuovo; seam=none; no_claim=none beyond protects
- un tetto diverso in uno dei tre script → la prova fallisce
  Value: protects=un solo tetto; fails_when=uno script tiene 100 o 115; why_new=Q1; seam=none; no_claim=spegnimento vero (provato 19/12)

## Critical Paths
- M2 a 1 giro con LW = LR = 200 → ≈ 410 cicli; M1 → ≈ 206
  Value: protects=M2 misura scrittura+lettura; fails_when=si torna a N giri; why_new=nessuna prova di M2; seam=none; no_claim=latenze della F2
- misura.c M1-M9 completo sulla piattaforma finta
  Value: protects=M6/M7/M8/M9 non si rompono alla prima corsa; fails_when=errori di file, grandezze, conti; why_new=T1; seam=piattaforma finta; no_claim=velocità vere
- otto.py = otto.awk con scrittore più lento ≠ lettore più carico
  Value: protects=formula A4; fails_when=max_i(W_i+R_i) o T_attesa mancante; why_new=G6 prova solo l'uguaglianza; seam=none; no_claim=k e Δs

## Tests to Retire
- none

## Pending Decisions
- none
```

## Suppressed findings

- (confidence 4/10) Il lancio può fallire se la zona della VPC predefinita non offre f2.6xlarge (`lancia.sh` r. 53
  non sceglie la sottorete). Non verificato quali zone di us-east-1 la offrono; costo 0 € se succede (il lancio
  fallisce). Controllo possibile prima: `aws ec2 describe-instance-type-offerings --location-type availability-zone
  --filters Name=instance-type,Values=f2.6xlarge`.
- (confidence 4/10) Lo script `install_xdma_driver.sh` prende i sorgenti dal ramo `master` di Xilinx al momento
  (`XDMA_Install.md` passo 3): la corsa non è riproducibile al bit; c'è già il ripiego al commit `a918c51` dentro lo
  script, e C3 se fallisce.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), automatico dopo la eng review | Independent 2nd opinion | 0 | unavailable | Codex non installato; nessuno strumento Agent per il ripiego |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non persistito) | ISSUES OPEN | 16 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, fase plan-review, unavailable (non installato), nessun ripiego completato: nessuna
  copertura esterna. Per `CLAUDE.md` il giro resta aperto finché un'altra istanza di Claude non lo rivede.
- **VERDICT:** nessuna revisione CLEAR; eng review required (rilievi aperti come lavoro da fare: tutti con rimedio
  accettato da Claude, da rivedere).

NO UNRESOLVED DECISIONS

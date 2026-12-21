# Fase 3a: plan-eng-review di `PIANO-3a.md` versione 2 (gstack, giro 2, 21/12/2026)

- **Bersaglio (fisso):** `docs/rtl-fpga/fase3a/PIANO-3a.md`, versione 2 (211 righe, sha256 `b7d03e2c3b7a1495`, non
  ancora nel repository: `git status` → `??`). Scelta C del cancello della skill ("file indicato" dal chiamante).
- **Chi:** sessione Claude avviata da un'altra sessione (coordinatore). Skill gstack `plan-eng-review` completa, al
  commit `c2a5f2a` (non modificata). Ai punti di approvazione ho preso la raccomandazione: ogni scelta qui sotto è
  **deciso da Claude, da rivedere**.
- **Repository:** ramo `claude/agenti`, commit `7a7fb637`. **Codice AWS:** `/home/claude/ext/aws-fpga`, commit
  `c067141` (16/12/2026).
- **Regole del compito:** nessun file cambiato tranne questo rapporto; niente AWS, niente spesa, niente pacchetti di
  sistema. Prove solo in `/tmp/giro2/` (fuori dal repository).
- **Prove fatte da me:** Verilator 5.054 (`/home/claude/strumenti/ambiente.sh`) compila i 4 file AWS non modificati
  (rc=0, 4,4 s). Tre sonde in C++ (`sonda2.cpp`, `sonda3.cpp`, `sonda4.cpp`, sorgenti e uscite in appendice B) fanno
  girare il generatore di AWS (`cl_tst.sv`, sha256 `8d3fa9185094bf6d`) contro una memoria finta. Sono prove di questa
  revisione, **non** il banco G1 del piano.

## 0. In breve (per Mirco)

**Le correzioni del giro 1 ci sono quasi tutte e sono giuste (20 su 22 complete, controllate una per una nella
sezione 2).** Il costo torna (2,27 € tipico, 5,10 € tetto: rifatto con `costo.py` e `costo.awk`). La parte con il
CRITICO del giro 1 (M2 a un giro) è corretta.

**Prima di costruire vanno sistemate 3 cose ALTE e 2 MEDIE. Sono tutte piccole (circa 2-3 h in più, STIMATO):**
1. **ALTO (N1).** La "corsa di pulizia" non basta contro la lettura in anticipo di M2. Le conferme (bresp) di una
   corsa di sole scritture possono arrivare **dopo** che il generatore dice "finito": entrano nella corsa dopo e la
   rovinano. Sonda: pulizia 486 cicli invece di 810, poi M2 = 206 invece di 810, e l'errore si ripete. Anche i "dati
   nuovi" non lo scoprono se la memoria rispetta l'ordine "scrittura prima della lettura" (sonda: 206 cicli,
   errore 0). Rimedio sicuro e gratis: leggere i contatori 0x80 e 0x88 del generatore.
2. **ALTO (N3).** M3 e M4 "con indirizzo che cresce" a 1.000 giri da 4 KB escono dal buffer da 2 MiB: 4.096.000
   byte contro 2.097.152. Sonda: le scritture arrivano a `base + 0x3E7000`, la fine del buffer è `base + 0x200000`:
   488 scritture da 4 KB vanno nella memoria della macchina che non è nostra. Rimedio: al più 512 giri per corsa.
3. **ALTO (N4).** La formula del "modo con l'host" non conta il tempo in cui la FPGA scrive le sue uscite in memoria
   host (W_j / B_w). Con i numeri del piano mancano da 0,6 a 2,5 µs (a 14 GB/s), fino a 8,9 µs (a 4 GB/s): è della
   stessa grandezza dei 2-10 µs che si vogliono confrontare.
4. **MEDIO (N2).** Il controllo "M2 almeno 10 cicli più di M1" non ha una base: nel banco M2 − M1 = LW + 4 cicli,
   quindi la taratura G3 del piano stesso (LW = 0) viene segnata ERRORE.
5. **MEDIO (N6).** "Dati nuovi (0x28, 0x48)": scrivere solo 0x28 e 0x48 non cambia niente; i dati entrano solo
   riscrivendo l'istruzione intera (0x1c ... 0x2c). Sonda: dato rimasto 0x1000.

Più 3 BASSI (sezione 5). **Il piano non è ancora pronto per essere costruito**: dopo queste correzioni (testo del
piano, nessuna misura nuova, 0 €) serve un giro 3. Il revisore esterno di questo giro manca (sezione 10): lo deve
lanciare la sessione che mi ha avviato.

## 1. Startup della skill (cosa ha funzionato e cosa no)

| Passo | Esito |
| --- | --- |
| Cancello del bersaglio | file indicato dal chiamante → scelta C, senza domanda (eccezione 2 della skill) |
| `gstack-skill-start` | **non eseguito**: lo script scrive stato in `~/.gstack` (`touch "$_GH/sessions/..."` r. 117, `>> analytics/skill-usage.jsonl` r. 288), e il chiamante vieta le scritture di stato fuori dal rapporto. Uso il "modo ridotto" della skill (valori sicuri, nessun messaggio di avvio). Sessione trattata come **avviata da un'altra** (lo dice il chiamante) |
| Contesto del "brain" (`gstack-brain-cache get`) | **non eseguito**: può scrivere la cache (`writeFileSync`, r. 209 dello script). Contesto freddo; nel giro 1 era "brain unreachable" |
| Ricerca web (Aside / WebSearch) | non serve: nessun pattern di architettura nuovo; tutte le prove sono codice AWS e sonde locali |
| Documento di progetto (`gstack-design-doc-find`) | non eseguito (chiede `gstack-slug`, che può creare cartelle, r. 961); nel giro 1: nessuno trovato. Offerta di `/office-hours` saltata (sessione avviata da un'altra) |
| Learnings | `gstack-config get cross_project_learnings` → vuoto (non impostato) → D1 sotto, risposta **non scritta** in config. `gstack-learnings-search --limit 10` → nessun learning |
| Storia dei file | `PIANO-3a.md` e `lab/rtl-fpga/fase3a/` non sono nel repository (`??`): nessuna storia. `git log --since=2026-12-20`: nessun commit su fase 3a o PCIM |
| `TODOS.md` | non esiste nel repository |
| Voce esterna | `CODEX_MODE: not_installed` (`command -v codex` vuoto; `codex_reviews` = `unset`, non `disabled`). Ripiego interno: in questa sessione non c'è lo strumento Agent → **non disponibile** (sezione 10) |
| File di stato (piano dei test, task JSONL, review log, decision log, learnings) | **non scritti** (permesso solo questo rapporto). Il contenuto è qui dentro, segnato "non persistito" |

## 2. Le correzioni del giro 1 sono giuste e complete?

Controllo una per una: rilievo del giro 1 → riga della versione 2 → esito (con prova).

| Giro 1 | Cosa chiedeva | Versione 2 | Esito |
| --- | --- | --- | --- |
| A1 CRITICO | M2 a un giro, ripetuto dall'host; L_w = M2 − M1 | r. 68 (`0xc0 = 0xc8 = 1`, 10.000 campioni), r. 126 | **giusta**. Sonda: M2 1 giro = 410 con LW = LR = 200 (`cl_tst.sv` r. 689 `wr_inst_done` con 1 giro esce dopo un passaggio) |
| A2 ALTO | dati e indirizzo nuovi, corsa di pulizia, controllo M2 > M1 + 10 | r. 68, r. 82-84 | **incompleta**: rilievi nuovi N1, N2, N6 (sezione 5) |
| A3 ALTO | bus master (`setpci`) | r. 55-56, 78, 172 | giusta (`cl_sde/software/src/README.md` r. 131-133 riletto) |
| A4 ALTO | attesa attiva e massimi separati nella formula PCIM | r. 121-131 | giusta per il modo PCIM; **non applicata al modo con l'host** (N4); T_att con un estremo basso discutibile (N5) |
| A5 MEDIO | contatori della shell | r. 86-87 | giusta (`How_To_Detect_Shell_Timeout.md`: `--metrics` esiste con quei contatori) |
| A6 MEDIO | `awready` alto nel banco, bande per ultime | r. 62-63, 96 | giusta |
| S1 MEDIO | `flop_fifo.sv` e `NO_XILINX_XPM_RAM` | r. 96 | giusta (build rc=0 rifatto da me). Ma il piano B di G1 (r. 153) cita "il 5.020 del revisore": vedi N8 |
| S2 MEDIO | C1 con `cl_sde` a 0x1100 | r. 43-44, 166-167 | giusta (`cl_sde/README.md` tabella OCL "0x0000_1100 ... AXI4 Automatic Traffic Generator") |
| S3 MEDIO | pagine grandi, root, pa ≠ 0 | r. 52-54, 78-79 | giusta |
| Q1 MEDIO | un solo tetto | r. 100 | giusta |
| Q2 MEDIO | ≤ 40 righe + riga di controllo | r. 100 | giusta |
| Q3 BASSO | etichetta di Paderborn | r. 30-31 | giusta |
| Q4 BASSO | valori del registro 0x14 | r. 50, 69 | giusta (`cl_tst.sv` r. 306, 397) |
| Q5 BASSO | ripiego senza `numactl` | r. 75 | giusta |
| attesa senza fine | tempo massimo | r. 85 | giusta in parte: manca come si ferma il generatore (N7) |
| T1 ALTO | piattaforma finta per M1-M9 | r. 97 | giusta |
| T2 MEDIO | guasti in più | r. 99 (6 guasti) | giusta come elenco; il guasto "lettura in anticipo" dipende dal modello di memoria (N1) |
| T3 BASSO | G3 più piccolo | r. 98, 155 (3 × 3 punti, 1 h) | giusta |
| P1 BASSO | indirizzo che cresce in M3/M4 | r. 69-70 | applicata, ma con 1.000 giri esce dal buffer (N3) |
| P2 BASSO | M8 con thread fissati | r. 74 | giusta |
| D2 (struttura) | banco in un solo C++ | r. 96 ("Banco Verilator in C++") | giusta |
| R21 (TODO) | matrice 8 × 8 dopo il FNX-IR | r. 183-186 (R4) | giusta (rinvio con motivo) |

Il piano dice anche che il revisore esterno del giro 1 ha dato 1 CRITICO, 3 MEDI, 3 BASSI (r. 202-203): il suo
rapporto non è nel repository (`ls docs/rtl-fpga/fase3a/gstack/` → solo `01-plan-eng-review.md`), quindi quelle
correzioni non le ho potute controllare una per una. Il CRITICO è lo stesso di A1 (r. 203-204), e quello è corretto.

## 3. Scope Challenge (Step 0)

### A. Cosa c'è già, minimo indispensabile, complessità

**Cosa esiste già:** come nel giro 1 (generatore `cl_tst` nell'immagine pubblica, `cl_sde` come seconda immagine,
`fpga_dma_mem_map_huge`, contatori della shell, script di `vivado-licenza`, `costo.py`/`costo.awk`). Riverificato da
me nelle righe citate dal piano (tabella delle premesse sotto). Fatto nuovo trovato qui: il generatore ha già due
contatori che dicono in modo esatto se la prossima lettura di M2 aspetterà la sua scrittura:
`0x80` = numero di bresp arrivate (`wr_cyc_count`, r. 666-671 e r. 494) e `0x88` = numero di letture partite
(`rd_cyc_count`, r. 1018-1025 e r. 496). Si usano in N1.

**Minimo per lo scopo:** invariato rispetto al giro 1 (M1, M2, M3, M4, M5, M9 e G6; M6-M8 per il modo con l'host e
il confronto chiesto da N3).

**Conto della complessità (file proposti dalla versione 2, STIMATO dal testo r. 96-101):** banco (`banco/`, 1-2
file), `misura/misura.c`, `piattaforma.h`, `piattaforma_vera.c`, `piattaforma_finta.cpp`, `atg_registri.h`,
`aws/lancia.sh`, `aws/sulla_macchina.sh`, `aws/raccogli.sh`, prova con AWS finto, `conto/otto.py`,
`conto/otto.awk` = **12-13 file**, nessuna classe o servizio nuovo. 12 ≥ 8: il cancello scatta (B).

**Ricerca:** nessun pattern nuovo di architettura, infrastruttura o concorrenza: nessuna ricerca web fatta.

**TODOS:** `TODOS.md` non esiste. La voce TODO del giro 1 (rigenerare il FNX-IR, matrice 8 × 8) resta valida e il
piano la scrive come R4.

**Distribuzione:** nessun programma da pubblicare; script a un commit fissato (come `vivado-licenza`).

### Righe di realtà (obbligatorie)

Tabella delle premesse (affermazioni di fatto nuove o cambiate nella versione 2):

| Premessa | Affermazione (riga) | Prova | Esito |
| --- | --- | --- | --- |
| P1 | `rd_timer` conta da "via" all'ultima risposta (r. 46) | `cl_tst.sv` r. 1031-1035 | VERO |
| P2 | sync mode: la lettura k aspetta la bresp k (r. 47) | r. 668-671, 998-1009 | VERO solo se le bresp contate sono della stessa corsa: le bresp vecchie contano anche loro (N1, sonda3) |
| P3 | i dati dipendono solo dall'istruzione (r. 48-49) | r. 768, 1101 | VERO |
| P4 | 0x14 = letture in volo − 1, partenza 31 (r. 50) | r. 306, 397 | VERO |
| P5 | M2 a un giro: 0xc0 = 0xc8 = 1 (r. 68) | r. 689 e sonda2 (410 cicli) | VERO |
| P6 | dati nuovi scrivendo 0x28, 0x48 (r. 68) | r. 403-404, 442, 450-452; sonda4 | **FALSO** come scritto (N6) |
| P7 | una lettura in anticipo diventa ERRORE con dati nuovi (r. 99, G4) | sonda2: MODO_MEM 0 errore 0, MODO_MEM 1 errore 1 | **dipende dal modello di memoria** (N1) |
| P8 | la pulizia rimette a posto il generatore (r. 82) | sonda3: pulizia 486 invece di 810 | **FALSO** se ci sono bresp in ritardo (N1) |
| P9 | M2 − M1 ≥ 10 cicli se tutto va bene (r. 84) | sonda2: M2 − M1 = LW + 4 | non ha base (N2) |
| P10 | buffer da 2 MiB (r. 52) | `fpga_dma_mem.c` r. 123 `2 * 1024 * 1024` | VERO |
| P11 | indirizzo che cresce, 4 KB, 1.000 giri (r. 69-70) | r. 700, 728, 1234, 1238 (OR); sonda2 | **esce dal buffer** (N3) |
| P12 | bus master: SLVERR se spento (r. 55) | spec r. 287-289 | VERO |
| P13 | `fpga-describe-local-image -S 0 --metrics` (r. 86) | `How_To_Detect_Shell_Timeout.md` | VERO |
| P14 | `fpga_pci_write_burst` per BAR4 (r. 72) | `fpga_pci.h` r. 141; spec r. 128 (BAR4 128 GiB, prefetchable) | VERO |
| P15 | `/dev/xdma0_h2c_0`, `/dev/xdma0_c2h_0` (r. 73) | `XDMA_Install.md` r. 82-89 | VERO (il numero del dispositivo non è sempre lo slot, r. 89) |
| P16 | ripiego del driver al commit `a918c51` (r. 192) | `XDMA_Install.md` r. 45 | VERO |
| P17 | AMI 1.19.5 `ami-00a9175da40155cbe` (r. 105-106) | `User_Guide_AWS_EC2_FPGA_Development_Kit.md` tabella; `vivado-licenza/lancia.sh` r. 10 | VERO |
| P18 | 250 MHz (r. 46) | `Clock_Recipes_User_Guide.md` r. 18 e tabella (A0, A1, A2: clk_main_a0 = 250); `cl_dram_hbm_dma.sv` r. 293 | VERO |
| P19 | costo 2,27 € e 5,10 € (r. 112) | `python3 -I costo.py` e `awk -f costo.awk`: 2,27 e 5,10 | VERO (STIMATO) |
| P20 | 0,906 €/h in `PIANO-v4.md` r. 695 (r. 170) | `grep -n "0,906" PIANO-v4.md` → niente; prezzo in `PIANO-v3.md` r. 67 (0,8064 $/h, 0,91 €/h) | **citazione sbagliata** (N8) |
| P21 | 34.865 parole, coppia (3, 6) 2.545; 8,7 KB e 35,6 KB (r. 36-37, 185) | `t8-64core-k80-sposta.txt` r. 5; 34.865 × 2 / 8 = 8.716; 7 × 2.545 × 2 = 35.630 | VERO |
| P22 | 140 KB → 14 GB/s a 10 µs (r. 133-134) | 2 × 69.730 B / 10 µs = 13,9 GB/s | VERO |
| P23 | budget 14,68 µs, margini 1,40-1,65 e 1,07-1,26 (r. 143-144) | `PIANO-v3.md` r. 57; `RISULTATI-fase2.md` r. 32 | VERO |
| P24 | ISA §5: "l'host consegna" (r. 71, 139) | `ISA.md` v2 §5 r. 154 ("L'host consegna tutti i valori fra due Vcycle") | VERO anche dopo il passaggio alla v2 (il banco diviso non tocca il §5) |
| P25 | "Richiesta: Mirco, 21/12/2026 12:07 UTC" (r. 3) | il testo che mi è arrivato dal coordinatore ha quella frase con "autore non stabilito" | **non verificabile da qui** |
| P26 | k da 1,0 a 1,5 (r. 135) | nessuna fonte; dichiarato STIMATO | non verificabile ora (come giro 1) |
| P27 | `numactl` sull'AMI (r. 75) | l'AMI non si apre da qui; c'è il ripiego | non verificabile (come giro 1) |

`unverified=3` (P25, P26, P27).

```
REALITY: premise-table finding 27 premesse, 4 false o incomplete (P6, P8, P11, P20), 2 dipendono dal modello (P2, P7), 1 senza base (P9), unverified=3 docs/rtl-fpga/fase3a/PIANO-3a.md:68
REALITY: already-done pass nessun commit su fase3a/PCIM (git log --since=2026-12-20 e --all --grep "3a|PCIM": nessuno su questi file; i file del piano sono ??) docs/rtl-fpga/fase3a/PIANO-3a.md:4
REALITY: surface-check pass fpga-describe-local-image --metrics, fpga_pci_write_burst, fpga_dma_mem_map_huge, setpci 4.w=6, /dev/xdma0_* esistono nelle fonti AWS (/home/claude/ext/aws-fpga, commit c067141, fuori dal repository) e il piano li nomina docs/rtl-fpga/fase3a/PIANO-3a.md:72
REALITY: binding-decisions pass decision log non letto (gstack-decision-search scrive stato: non eseguito); nel piano nessuna "Binding decisions"; il sì di Mirco prima della corsa è chiesto (r. 103, 197) come vuole il coordinatore docs/rtl-fpga/fase3a/PIANO-3a.md:197
REALITY: numbers finding costo 2,27/5,10 EUR rifatto in due modi lab/rtl-fpga/fase3a/costo.py:14; 8,7 KB e 35,6 KB rifatti da lab/rtl-fpga/fase2/risultati/t8-64core-k80-sposta.txt:5; 14 GB/s rifatto da docs/rtl-fpga/fase3a/PIANO-3a.md:133; 0,906 EUR/h citato da una riga sbagliata docs/rtl-fpga/fase3a/PIANO-3a.md:170 (prezzo in docs/rtl-fpga/PIANO-v3.md:67); 1.000 giri x 4 KB oltre il buffer docs/rtl-fpga/fase3a/PIANO-3a.md:69
REALITY: deferred-asks pass N3 chiede matrice 8x8 (k 80 e k 96) e attesa attiva: la matrice e' rinviata con motivo (R4), l'attesa attiva c'e' nel modo PCIM docs/rtl-fpga/controllo-piano/CONTROLLO.md:242
REALITY: pr-count pass nessun .gstack/ship-policy.json; un solo lavoro, nessun PR previsto dal piano docs/rtl-fpga/fase3a/PIANO-3a.md:4
```

### B. Selettori di complessità (12-13 file ≥ 8)

Tagli di funzione: **nessuno proposto** (ogni misura costa minuti nella stessa corsa; nessun danno concreto da
evitare tagliandole).

Domanda della struttura (`plan-eng-review-structure`), D2 nel registro:
- *Original arrangement:* 12-13 file (sopra).
- *Smaller arrangement:* non ne trovo una che tenga gli stessi contratti. Unire `atg_registri.h` dentro
  `piattaforma.h` legherebbe il banco Verilator alla piattaforma vera; unire `otto.py` e `otto.awk` toglierebbe il
  secondo modo del conto, che è una regola del progetto. Quindi: conferma della disposizione originale.
- Pending remedies not decided here: R1-R8.

**Risposta (deciso da Claude, da rivedere):** A, Original arrangement.

Registro dello scopo: `feature answers: nessun taglio proposto; structure: A (D2, deciso da Claude); accepted scope:
M1-M9 e G1-G6 come nella versione 2; pending remedies: nessuno (R1-R8 decisi sotto da Claude)`.

### C. Rilievi della Scope Challenge

Nessun rilievo nuovo sullo scopo (i rilievi tecnici sono nella sezione 5). Risultato: **scope accepted as-is**.

## 4. Disegni (ASCII)

Un campione di M2 come deve essere (con il rimedio N1 e N6):

```
host                                   cl_tst (FPGA)                      memoria host
 |  0x1c=0,0x20,0x24,0x28=d_k,0x2c        |                                    |
 |  0x3c=0,0x40,0x44,0x48=d_k,0x4c  --->  | istruzioni con dato d_k, ind. a_k  |
 |  leggi 0x80 (W) e 0x88 (R): R >= W ?   |  (se no: ERRORE, niente "via")     |
 |  0x08 = 3 (via)  ------------------->  | AW+W(a_k,d_k) -------------------> | scrive
 |                                        |   <------------------------ bresp  |
 |                                        | (0x80 = 1) -> AR(a_k) ----------->  | legge
 |                                        |   <------------------------ R d_k  |
 |  leggi 0x08 finche' 0                  |                                    |
 |  leggi 0x80 finche' = 1 (tempo max)    |  tutte le bresp arrivate           |
 |  leggi 0xf8 (rd_timer), 0xb0 (errore)  |                                    |
```

Il buco che N1 chiude (sonda3, LW = 600, LR = 200):

```
M4 (100 scritture)  "finito" (0x08 = 0) ma 0x80 = 0: 100 bresp ancora in viaggio
pulizia (M2)        via -> 0x80 azzerato -> arriva una bresp di M4 -> lettura parte subito  => 486 invece di 810
misura M2           prima: 0x80 = 100 > 0x88 = 1 -> lettura in anticipo                      => 206 invece di 810
misura M2 dopo      la bresp della misura prima arriva qui -> di nuovo in anticipo           => 486
```

M3/M4 con indirizzo che cresce (N3), buffer da 2 MiB allineato a 2 MiB:

```
indirizzo = base | (giro << 12)
giro   0 ... 511  -> base + 0x000000 ... base + 0x1FF000   dentro il buffer
giro 512 ... 999  -> base + 0x200000 ... base + 0x3E7000   FUORI (se il bit 21 di base e' 0)
```

## 5. Revisione per sezioni

Formato: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga — descrizione`, più il voto chiesto dal chiamante.

### 5.1 Architettura

1. **N1 — ALTO** `[CRITICAL] (confidence: 9/10 nel banco; 5/10 sulla F2) PIANO-3a.md:82-84` — "una corsa di
   pulizia prima di ogni gruppo ... dopo una corsa di sole scritture la prima lettura di M2 parte senza aspettare"
   e r. 68 "dati (0x28, 0x48) e indirizzo nuovi a ogni campione". Il rimedio del giro 1 non basta, per due motivi
   provati:
   - **Bresp in ritardo.** Il generatore dice "finito" (0x08 bit 0 = 0) quando ha mandato l'ultimo dato W, non
     quando sono arrivate le bresp: `assign wr_inp = (wr_state!=WR_IDLE);` (r. 818) e nessun bit di 0x08 guarda le
     bresp (r. 468 `tst_cfg_rdata <= {rd_resp_pend, rd_inp, wr_inp}`). Al "via" dopo, `wr_cyc_count` torna a 0
     (r. 668-669) e ogni bresp vecchia che arriva lo fa salire (r. 670-671 `else if (bvalid && bready)
     wr_cyc_count <= wr_cyc_count + 1;`): la lettura parte prima della sua scrittura (r. 1002, 1009). **Sonda3**
     (LW = 600, LR = 200, bresp vecchie non buttate): dopo M4 da 100 scritture "finito" con 0x80 = 0; pulizia
     **486** cicli invece di 810; misura M2 **206** (prima del via: 0x80 = 100, 0x88 = 1); misura dopo **486**: il
     difetto si porta avanti da solo, errore di confronto sempre 0.
   - **I dati nuovi non sempre lo vedono.** Se la memoria fa vedere a una lettura la scrittura già partita (è la
     regola PCIe "una lettura non sorpassa una scrittura già mandata"; sulla F2 se la shell la rispetta anche fra i
     canali AW/W e AR di AXI non si sa da qui), la lettura in anticipo rilegge il dato nuovo. **Sonda2**: M2 dopo
     M4, dati nuovi: MODO_MEM 0 (scrittura visibile all'arrivo del dato) → 206 cicli, **errore 0**; MODO_MEM 1
     (scrittura visibile alla bresp) → 206 cicli, errore 1. Quindi il guasto G4 "lettura in anticipo → ERRORE"
     (r. 99) passa o fallisce a seconda di come si scrive la memoria finta, e sulla F2 non è garantito.
   - **Sulla F2:** succede solo se una bresp arriva dopo il "via" successivo; fra due corse l'host fa una decina di
     accessi OCL, quindi è poco probabile ma non escluso (latenza vera delle bresp: non si sa). **Nel banco (G2,
     G3, G4) succede di sicuro** con LW grande (G3 usa LW = 1.000).
   - **Rimedio (esatto, gratis, 4 letture OCL per campione):** (a) dopo ogni corsa con scritture, aspettare che
     0x80 sia uguale al numero di scritture mandate (giri × istruzioni), con tempo massimo → se no ERRORE; (b) prima
     di ogni "via" di M2, controllare 0x88 ≥ 0x80 (così `rd_cyc_holdoff` vale 1, r. 1002) → se no ERRORE. Nelle mie
     sonde la condizione (b) separa sempre i casi giusti (0x80 ≤ 0x88 → 410/810) da quelli sbagliati (0x80 > 0x88
     → 206), e (a) toglie il caso della pulizia rovinata (0x80 = 0 invece di 100). La corsa di pulizia diventa
     inutile; i dati nuovi restano come controllo in più. G4: il guasto "lettura in anticipo" si prova con **tutti e
     due** i modelli di memoria, e deve dare ERRORE in tutti e due grazie a (a)+(b).
2. **N3 — ALTO** `[CRITICAL] (confidence: 9/10) PIANO-3a.md:69-70` — "M3 | ... 4 KB per lettura, indirizzo fisso e
   indirizzo che cresce | generatore, 1.000 giri" e "M4 | ... 4 KB per scrittura, indirizzo fisso e che cresce |
   ... su 1.000 giri". Il buffer è una pagina da 2 MiB (`fpga_dma_mem.c` r. 123 `size_t default_hugepage_bytes = 2 *
   1024 * 1024;`). Il generatore mette il contatore dei giri in **OR** sull'indirizzo (r. 700 `wr_loop_addr_adj =
   (cfg_loop_addr_mode)? wr_loop_count << cfg_wr_loop_addr_shift: 0;`, r. 728 `awaddr <= inst_wr_rdata[63:0] |
   wr_loop_addr_adj;`; per le letture r. 1234 e 1238). Per non sovrapporre blocchi da 4 KB lo spostamento deve essere
   ≥ 12, quindi 1.000 giri coprono 1.000 × 4.096 = 4.096.000 byte, contro 2.097.152 del buffer. **Sonda2** (shift
   12, base allineata a 2 MiB con bit 21 = 0): scritture da `0x123400000` a `0x1237e7000`, fine del buffer
   `0x123600000`: i giri 512-999 (488 scritture da 4 KB, 1,95 MiB) vanno **fuori**, nella memoria della macchina
   che appartiene ad altri (kernel o altri programmi): la corsa può bloccarsi o dare numeri sbagliati in silenzio
   (la shell dà SLVERR solo per indirizzi che la macchina non ha, spec r. 294, non per memoria di altri). Se il
   bit 21 della base è 1, l'OR non cambia niente e i giri 512-999 riscrivono l'inizio del buffer: allora
   "indirizzo che cresce" non è vero. La stessa cosa vale in piccolo per M1/M2 "indirizzo nuovo a ogni campione"
   (10.000 campioni × fino a 4 KB = 40 MB): l'host deve girare dentro il buffer.
   Rimedio: per corsa al più 2 MiB / dimensione giri (512 con 4 KB e shift 12; si ripete la corsa per avere più
   dati); in `misura.c` un controllo prima di ogni "via": base + (giri − 1) × passo + dimensione ≤ pa + 2 MiB, e
   offset della base dentro il buffer con zeri nei bit dove cade il contatore; guasto G4 nuovo "indirizzo fuori dal
   buffer → ERRORE prima del via".
3. **N4 — ALTO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:139` — "t_x(8) = max_i [ M5 + R_i / B_mmio ] + M8 +
   Δ_s". Nel modo con l'host la FPGA j deve prima scrivere le sue uscite W_j nella memoria host (con PCIM, come M5
   e M4), poi l'host le consegna. La formula non ha il termine W_j / B_w e mette insieme scrittore e lettore nello
   stesso `max_i`, cioè lo stesso errore che il giro 1 ha corretto nel modo PCIM (A4b, r. 127-128: "Chi legge
   aspetta lo scrittore più lento, per questo i due massimi sono separati"). Conto con i numeri del piano: W_j fra
   8,7 KB (medio) e 35,6 KB (coppia più carica × 7); con 14 GB/s (r. 134) mancano 8.716 / 14·10⁹ = **0,62 µs** e
   35.630 / 14·10⁹ = **2,5 µs**; con 4 GB/s (il "prudente" di `RISULTATI-BANDA-HOST.md` r. 56) 2,2 e **8,9 µs**.
   Sono della stessa grandezza dei due punti 2 µs e 10 µs da sostituire (r. 143): la formula darebbe al modo con
   l'host un vantaggio che non ha. Rimedio: t_x(8) = max_j [ M5 + W_j / B_w ] + max_i [ R_i / B_mmio ] + M8 + Δ_s
   (M5 con n = 1, B_w da M4), in `otto.py` e `otto.awk`, con la stessa prova "scrittore più lento diverso dal
   lettore più carico" di G6.
4. **N5 — BASSO** `[INFORMATIONAL] (confidence: 7/10) PIANO-3a.md:130-131` — "T_att ... fra 1 e 2 letture da 64 B
   (L_r, M1), perché la bandierina arriva in media a metà di un giro di lettura e serve un giro che la trovi". Conto:
   chi legge manda letture una dopo l'altra, ognuna dura L_r e "guarda" la memoria a una frazione α del suo viaggio
   (andata della richiesta). La bandierina arriva a un istante a caso: l'attesa è u + (1 − α)·L_r con u fra 0 e
   L_r, quindi fra (1 − α)·L_r e (2 − α)·L_r. "1-2" vale solo con α = 0 (la lettura guarda la memoria nell'istante
   in cui parte), che è il caso peggiore; con α = 0,5 è 0,5-1,5 L_r. È dalla parte prudente (t_x più grande), per
   questo BASSO. Inoltre il piano non dice dove stanno le 7 bandierine: se in 7 righe da 64 B diverse servono 7
   letture per giro. Rimedio: scrivere l'ipotesi (α = 0, caso peggiore) e l'intervallo 0,5-2 L_r; bandierine dei 7
   scrittori in una sola riga da 64 B (byte diversi), così basta una lettura.

**Due forme:** il confine nuovo (`piattaforma.h`) è quello scelto nel giro 1 (forma B, D12 del giro 1); la versione
2 lo applica. Niente di nuovo da confrontare.

**Bandierine rosse (le otto della skill):** (8) **lista copiata a mano**: la sequenza "programma un'istruzione"
(0x1c, 0x20, 0x24, 0x28, 0x2c) servirà a M1, M2, M3, M4, M5, alla prova dell'indirizzo e alla pulizia: se ognuna
la scrive da sé, basta dimenticare un registro (N6). Rimedio: una sola funzione in `misura.c` sopra
`atg_registri.h`. Le altre sette: non trovate.

**Sicurezza e danni concreti:** l'unico danno concreto nuovo è N3 (la FPGA scrive memoria della macchina che non è
nostra). Nessuna chiave, nessun dato di clienti.

**Guasto realistico per percorso:** M2 → N1; M3/M4 → N3; G6 modo con l'host → N4.

Disposizioni: N1, N3, N4, N5 accettati (D3, D4, D5, D6), **deciso da Claude, da rivedere**.

### 5.2 Qualità del codice

1. **N6 — MEDIO** `[INFORMATIONAL] (confidence: 9/10) PIANO-3a.md:68` — "dati (0x28, 0x48) e indirizzo nuovi a ogni
   campione". Scrivere 0x28 (o 0x20/0x24) cambia solo un registro di appoggio (r. 403-404 `else if
   (cfg_addr_q==8'h28) cfg_write_data <= cfg_wdata_q;`); l'istruzione che il generatore esegue sta in una RAM che
   si scrive **solo** con 0x2c (r. 442 `assign cfg_write_inst_ram_wr = (cfg_wr_stretch && (cfg_addr_q==8'h2c));`,
   r. 554 `.da({cfg_write_user, cfg_write_last_length, cfg_write_length, cfg_write_data, cfg_write_address})`),
   all'indice corrente, che dopo ogni 0x2c sale di 1 (r. 450-452). Per le letture lo stesso con 0x40-0x4c e 0x3c.
   **Sonda4:** istruzione con dato 0x1000; poi scritti solo 0x28 = 0x48 = 0xBEEF0000 e "via": in memoria resta
   **0x1000**, errore 0; e 0x28 riletto dà 0x1000 (la lettura di 0x28 mostra la RAM, r. 476, non il registro).
   Chi scrive il codice seguendo la riga 68 avrebbe dati sempre uguali, cioè la difesa del giro 1 spenta senza
   accorgersene. Rimedio: nel piano "a ogni campione si riscrive l'istruzione intera: 0x1c = 0, 0x20, 0x24, 0x28,
   0x2c (e 0x3c = 0, 0x40, 0x44, 0x48, 0x4c)", in una sola funzione (bandierina 8 sopra); prova del banco "due
   campioni con dati diversi → la memoria finta vede i due dati".
2. **N7 — BASSO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:85` — "tempo massimo per ogni attesa (il
   generatore con 0xc0 = 0 gira senza fine)". Il piano dice di dare ERRORE, non di fermare il generatore: senza
   fermarlo continua a fare traffico PCIM durante le misure dopo (con 0xc0 = 0, 2^64 giri, r. 689). Il modo c'è:
   0x08 con bit 0/1 a zero ferma scritture e letture (r. 428-429 `cfg_wr_stop`, `cfg_rd_stop`; r. 686 e 912
   `wr_stop_pend`, `rd_stop_pend`); 0x0c bit 1 rimette a posto le etichette di lettura (r. 432 `cfg_read_reset`,
   r. 984-986). Rimedio: dopo un tempo massimo scaduto, 0x08 = 0, attesa di 0x08 = 0 e di 0x80/0xa0 fermi, poi
   0x0c = 2; se non si ferma, ricaricare l'immagine (come per i contatori della shell).
3. **N8 — BASSO** `[INFORMATIONAL] (confidence: 9/10) PIANO-3a.md:153, 168-170` — tre frasi sbagliate o
   incomplete: (a) "1,81 € STIMATO (0,906 € l'ora, `PIANO-v4.md` r. 695)": `grep -n "0,906" PIANO-v4.md` non trova
   niente e la r. 695 è il punto 9 delle decisioni (UVM); il prezzo è in `PIANO-v3.md` r. 67 (m7i.4xlarge 0,8064 $/h,
   0,91 €/h); il conto 2 h × 0,906 = 1,81 € torna. (b) C2 dice "sintesi e immagine su m7i.4xlarge": per creare
   un'immagine AWS serve anche un bucket S3 (`AWS_CLI_FPGA_Commands.md` r. 80 "the developer passes a pointer to an
   S3 bucket"; `Amazon_FPGA_Images_Afis_Guide.md` r. 65-74), cioè una risorsa nuova nell'account di Mirco: va
   scritto nel sì di C2. (c) Piano B di G1 (r. 153): "se Verilator 5.054 non lo accetta come il 5.020 del
   revisore": il revisore gstack del giro 1 ha compilato con **5.054** (`/tmp/sonda-atg/build.txt`: "Verilator
   5.054"), e io ho rifatto il build con 5.054 (rc = 0, 4,4 s): il rischio di G1 è già chiuso; la frase va
   corretta. Il 5.020 l'ha installato con `apt` il revisore esterno (r. 210-211).

Errori e casi limite non coperti: oltre a N1, N6, N7, la prova dell'indirizzo fisico (r. 80-81) legge il buffer
quando il generatore dice "finito", ma le bresp (e quindi i dati in memoria) possono arrivare dopo (stesso motivo di
N1): la rilettura va fatta dopo 0x80 = numero di scritture, o in un ciclo con tempo massimo. Lo metto dentro N1.

Disposizioni: N6, N7, N8 accettati (D7, D8, D9), **deciso da Claude, da rivedere**.

### 5.3 Prove

Quadro: nessun framework di prova nel repository per questa cartella (niente `## Testing` in `CLAUDE.md`); il
progetto usa script shell e prove Python/awk (come `vivado-licenza/test_*.sh`). Nessun framework nuovo proposto.

```
PERCORSI DEL CODICE (proposti)                       FLUSSI (Mirco, CloudShell)
[+] banco + cl_tst (G1)                              [+] lancia.sh
  ├── [GAP]  OCL scrivi/leggi (impulso cfg_wr)         ├── [★★ già provato] AWS finto: lancio, abbonamento (vivado-licenza)
  ├── [GAP]  memoria MODO 0 e MODO 1 (N1)              └── [GAP] tetto unico in tutti gli script (Q1 giro 1)
  └── [GAP]  bresp in ritardo, LW grande (N1)        [+] sulla_macchina.sh
[+] misura.c (G2)                                      ├── [GAP] BusMaster- → setpci
  ├── programma_istruzione()                           ├── [GAP] pagine grandi assenti / pa = 0
  │   └── [GAP] dati diversi fra campioni (N6)         ├── [GAP] immagine non caricata → C1 (0x1100)
  ├── fine corsa: 0x08 = 0 E 0x80 = atteso (N1)        └── [GAP] driver XDMA assente → M7 saltata
  │   └── [GAP] tempo massimo → stop + 0x0c (N7)     [+] raccogli.sh
  ├── prima del via: 0x88 >= 0x80 (N1)                 └── [★★ già provato] prova non finita, stato non letto
  ├── limiti del buffer (N3)                         [+] otto.py / otto.awk (G6)
  │   └── [GAP] indirizzo fuori → ERRORE prima           ├── [GAP] modo PCIM: scrittore lento ≠ lettore carico
  ├── M1-M5 con piattaforma finta [GAP]                  └── [GAP] modo host con W_j / B_w (N4)
  ├── M6/M7 con piattaforma finta [GAP]
  ├── M8, M9 veri in locale [GAP]
  └── controllo M2 − M1 (N2) [GAP] taratura a LW = 0

COPERTURA: 2/24 percorsi con prova (8%) | codice 0/16 | flussi 2/8
QUALITÀ: ★★:2 | GAP: 22 (0 E2E, 0 eval)
```
Legenda: ★★★ comportamento + bordi + errori | ★★ caso normale | ★ esiste e basta.
(Le prove ★★ sono di `vivado-licenza/test_aws_finto.sh`, da copiare: il piano ancora non ha codice.)

Rilievi:
1. **N2 — MEDIO** `[INFORMATIONAL] (confidence: 8/10) PIANO-3a.md:84` — "Controllo: M2 deve superare M1 di almeno 10
   cicli". Il numero 10 non ha una base scritta. **Sonda2** (LR = 200, n = 1): M1 = 206; M2 = 210 con LW = 0, 214
   con LW = 4, 218 con LW = 8, cioè **M2 − M1 = LW + 4**. Quindi la taratura G3 del piano stesso (r. 98, LW = 0)
   viene segnata ERRORE dal controllo di r. 84 se `misura.c` lo applica sempre (G2: "tutto M1-M9 gira qui"). Sulla
   F2, se la shell dà la bresp entro 6 cicli (24 ns) da quando ha il dato, ogni M2 giusta diventa ERRORE e si perde
   la misura principale; quanto è veloce la bresp della shell non si sa da qui (cercato nella spec, sezione PCIM
   r. 245-304: non c'è). Rimedio: l'ERRORE lo dà il controllo esatto di N1; "M2 − M1 < 4 + 2 cicli" resta come riga
   di avviso `FNX|avviso|...`, con il 4 preso dalla taratura G3 (a' − a).
2. **Prove da aggiungere (con la carta del valore):**
   - banco, "bresp in ritardo dopo sole scritture" — Value: protects=M2 non legge prima della sua scrittura anche con
     bresp vecchie; fails_when=si toglie l'attesa di 0x80 o il controllo 0x88 ≥ 0x80; why_new=G4 ha solo "dopo sole
     scritture" senza ritardo delle bresp; seam=none; no_claim=latenza vera delle bresp sulla F2 (memoria finta).
   - banco, "lettura in anticipo, due modelli di memoria" — Value: protects=ERRORE in MODO 0 e MODO 1;
     fails_when=il controllo si basa solo sui dati; why_new=sonda2 mostra che i dati da soli non bastano in MODO 0;
     seam=none; no_claim=ordine vero fra AW/W e AR nella shell.
   - banco, "due campioni con dati diversi" — Value: protects=l'istruzione si riscrive intera; fails_when=si scrive
     solo 0x28/0x48; why_new=nessuna prova lo guarda; seam=none; no_claim=none beyond protects.
   - `misura.c` con piattaforma finta, "indirizzo fuori dal buffer" — Value: protects=nessun via con un indirizzo
     oltre pa + 2 MiB; fails_when=giri × passo > 2 MiB passa; why_new=G4 non ha il caso; seam=piattaforma finta (la
     stessa interfaccia della vera); no_claim=che l'indirizzo fisico sia giusto (lo prova il disegno riletto).
   - `misura.c`, "tempo massimo scaduto" — Value: protects=il generatore si ferma prima della misura dopo;
     fails_when=dopo il tempo massimo 0x08 resta 1; why_new=G4 "giri infiniti" controlla solo la riga ERRORE;
     seam=none; no_claim=che la shell non vada in timeout.
   - `otto.py` contro `otto.awk`, modo con l'host — Value: protects=termine W_j / B_w e massimi separati;
     fails_when=si torna a max_i [M5 + R_i / B_mmio]; why_new=G6 prova i massimi solo nel modo PCIM; seam=none;
     no_claim=k e Δ_s (STIMATI).
   - taratura G3 con LW = 0 — Value: protects=il controllo di N2 non segna ERRORE un valore giusto; fails_when=la
     soglia torna a 10 fissa; why_new=G3 oggi non guarda i controlli; seam=none; no_claim=bresp vera della F2.

Prove rese inutili da questo piano: nessuna. Regola di regressione: come nel giro 1, gli script di `vivado-licenza`
si copiano e non si toccano là; `test_aws_finto.sh` copiato deve passare con la f2.6xlarge.

Piano dei test (artefatto per `/qa`): **non persistito** (la cartella di stato di gstack non è permessa). Contenuto
nell'appendice C.

Disposizioni: N2 e le 7 prove accettati (D10), **deciso da Claude, da rivedere**.

### 5.4 Prestazioni

Nessun problema nuovo provato. Conti:
- Tempo delle misure sulla F2: M1 e M2 = 7 lunghezze × 10.000 campioni × 5 ripetizioni = 700.000 campioni; con il
  rimedio N1/N6 ogni campione fa circa 10 scritture OCL e 6-8 letture OCL. A 1-2 µs per lettura (STIMATO, nessuna
  misura su F2) sono circa 10-20 µs per campione, cioè 7-14 s in tutto: dentro i 20 min di misure del piano (r. 161).
- Il banco: la sonda fa ~1,5 milioni di cicli in 0,12 s (`time ./obj/Vcl_tst`): G1-G4 sono veloci.
- N3 è anche un tema di prestazioni (la cache dell'host): con 512 giri da 4 KB si coprono comunque 2 MiB, più dei
  32-48 KB di cache L1 e dentro la L2/L3: il numero "senza cache" resta una stima, come già scrive il piano.

Disposizioni: nessuna scelta nuova.

## 6. Cosa NON è nello scopo

- Matrice 8 × 8 completa (N3, prima riga): resta rinviata finché il FNX-IR del 64 core non c'è (R4 del piano).
- Circuito di misura nostro (C2): solo se il generatore di AWS non basta; con N1, N3, N6 il generatore basta.
- Misura vera fra due socket e con 8 FPGA: chiede la f2.48xlarge (fase 4 o quota più alta).
- Misurare quanto è veloce la bresp della shell prima della corsa: non si può senza la F2 (per questo N2 la rende
  un avviso e non un errore).

## 7. Cosa esiste già

Come nel giro 1 (sezione 2.A di quel rapporto), più: i contatori 0x80/0x88 del generatore per il controllo esatto di
N1, e lo stop 0x08/0x0c per N7. Riuso: tutto. Ricostruito: solo banco, programma delle misure e conto. Nessuna
estrazione di codice comune proposta oltre alla funzione "programma un'istruzione" dentro `misura.c` (stesso file,
nessun modulo nuovo).

## 8. Modi di guasto

| Percorso | Guasto realistico | Prova o gestione (dopo i rimedi) | Si vede? |
| --- | --- | --- | --- |
| M2 | bresp vecchie: lettura in anticipo, numero metà del vero (N1) | attesa 0x80 + controllo 0x88 ≥ 0x80 + prova nei due modelli | oggi **no, silenzioso** nel modello MODO 0 → ERRORE dopo il rimedio |
| M2 | dati sempre uguali perché si scrive solo 0x28 (N6) | funzione unica + prova | oggi **no, silenzioso** → prova dopo il rimedio |
| M2 | soglia 10 cicli: M2 giuste segnate ERRORE (N2) | avviso al posto di errore | sì (ERRORE), ma misura persa |
| M3/M4 | scritture fuori dal buffer (N3) | limite dei giri + controllo prima del via | oggi **no, silenzioso o macchina bloccata** → ERRORE prima del via |
| G6 | modo con l'host troppo ottimista (N4) | formula corretta + prova | oggi **no, silenzioso** → prova dopo il rimedio |
| tempo massimo | generatore che continua dopo l'ERRORE (N7) | stop + reset + ricaricamento | sì |

**Buchi critici** (nessuna prova, nessuna gestione, silenzioso): **4** oggi (N1, N3, N4, N6); 0 dopo i rimedi.

## 9. Parallelismo

| Passo | Moduli | Dipende da |
| --- | --- | --- |
| Banco + generatore (G1, G3, G4) | `lab/rtl-fpga/fase3a/banco/` | — |
| Programma e piattaforme (G2) | `lab/rtl-fpga/fase3a/misura/` | `atg_registri.h`, `piattaforma.h` |
| Script AWS (G5) | `lab/rtl-fpga/fase3a/aws/` | — |
| Conto a 8 FPGA (G6) | `lab/rtl-fpga/fase3a/conto/` | — |

Corsie: A: G1 → G2 (il banco serve a provare `misura.c`); B: G5; C: G6. Ordine: A, B e C insieme; G2 dopo G1; la
corsa solo dopo A+B+C, un giro di revisione pulito e il sì di Mirco. Conflitti: `atg_registri.h` e `piattaforma.h`
comuni ad A (scriverli per primi). Invariato rispetto al giro 1.

## 10. Voce esterna

Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`.

Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`) e il ripiego interno chiede l'agente
"Plan" dello strumento Agent, che in questa sessione non c'è. Fix: il revisore esterno lo lancia la sessione che mi
ha avviato, con solo i file (`PIANO-3a.md`, il codice AWS al commit `c067141`) e la domanda, non le mie conclusioni.
Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

Il prompt per il revisore è pronto (testo della skill, sezione "Construct the plan review prompt", con il piano
versione 2 come THE PLAN); non l'ho mandato a nessuno.

Per `CLAUDE.md` (sezione gstack): **questo giro non è finito** finché un'altra istanza di Claude non rivede il
piano. Giri: 2. Giro 1: 1 CRITICO, 4 ALTI, 8 MEDI, 6 BASSI (skill) + revisore esterno 1 CRITICO, 3 MEDI, 3 BASSI.
Giro 2 (questa skill): 0 CRITICI, 3 ALTI (N1, N3, N4), 2 MEDI (N2, N6), 3 BASSI (N5, N7, N8). Esito: **non pulito**.

Persistenza del risultato della voce esterna: **non persistito**. Comando da far girare a chi può scrivere lo stato:
`gstack-review-log '{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered","phase":"plan-review","commit":"7a7fb637"}'`.

## 11. Registro delle decisioni

Tutte le risposte: **deciso da Claude, da rivedere** (sessione avviata da un'altra, regola del chiamante).
Riferimento della risposta: "auto, 21/12/2026, giro 2". Nessuna raccomandazione rientra nei casi 1-5
dell'autorizzazione di `CLAUDE.md` (sono testo del piano e codice gratis); la corsa a pagamento resta dietro il sì di
Mirco (piano r. 197).

## Decision ledger

### D1 (selettore, non è un rimedio): learnings fra progetti
Domanda: abilitare la ricerca dei learnings degli altri progetti su questa macchina? A) Enable cross-project
learnings (recommended) B) Keep learnings project-scoped only. Risposta: A, deciso da Claude, da rivedere. **Non
scritta** in `gstack-config` (scrittura vietata). Ricerca fatta solo nel progetto: nessun learning.

### D2 (selettore della struttura, `plan-eng-review-structure`)
Domanda D2: il piano propone 12-13 file; c'è una disposizione più piccola con gli stessi contratti? A) Original
arrangement (12-13 file) (recommended) B) Smaller arrangement: nessuna trovata che tenga il secondo modo del conto e
il banco separato dalla piattaforma vera. Pending remedies not decided here: R1-R8. Risposta: A, deciso da Claude,
da rivedere.

Per i rimedi: ogni riga ha A (applica, raccomandata) e B (lascia come nel piano). Griglia per tutte: "valore
attuale = testo del piano alla riga citata; A = rimedio del rilievo; B = nessun cambio; le altre righe restano come
approvate o pendenti". Ogni scelta cambia solo la sua riga.

### R1: controllo esatto della lettura in anticipo (N1)
Finding: N1, ALTO, 9/10 nel banco, PIANO-3a.md:82-84 e 68, revisore Claude (skill).
Plan baseline: corsa di pulizia + dati nuovi + M2 > M1 + 10 (versione 2, dal giro 1 R5).
Runtime evidence: sonda3 (486 / 206 / 486 invece di 810), sonda2 (MODO 0: 206, errore 0).
Comparison grid: | R1 | attuale: pulizia + dati | A: attesa 0x80 = atteso dopo ogni corsa con scritture, 0x88 ≥ 0x80 prima di ogni via, prova nei due modelli di memoria | B: come piano |
Question D3: usare i contatori 0x80/0x88 come controllo che dà ERRORE? Recommendation: A because è esatto, costa 4
letture OCL per campione e la sonda mostra che pulizia e dati non bastano. Header: M2 controllo
Options:
A) Applica (recommended) — G2 +0,5-1 h, G4 +0,5 h; nessun rischio nuovo; meno codice (la pulizia non serve più).
B) Lascia — nel banco il guasto esce di sicuro con LW grande; sulla F2 è poco probabile ma silenzioso.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: rimedio N1 per intero (attesa di 0x80, controllo prima del via, rilettura del disegno dopo 0x80, prova nei due modelli).
History: nessuna (riapre R5 del giro 1 per prova nuova: sonda3 e sonda2).

### R2: soglia M2 − M1 (N2)
Finding: N2, MEDIO, 8/10, PIANO-3a.md:84.
Plan baseline: ERRORE se M2 < M1 + 10.
Runtime evidence: sonda2, M2 − M1 = LW + 4.
Comparison grid: | R2 | attuale: ERRORE sotto 10 | A: avviso sotto 4 + 2 (4 da G3), l'ERRORE lo dà R1 | B: come piano |
Question D4: trasformare la soglia in un avviso? Recommendation: A because con LW = 0 la taratura G3 del piano
fallisce e sulla F2 la soglia può buttare M2 giuste. Header: Soglia M2
Options:
A) Applica (recommended) — 10 minuti; dipende da R1 approvato.
B) Lascia — rischio di perdere M2 nella corsa a pagamento.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: riapre la parte "M2 > M1 + 10" di R5 del giro 1.

### R3: limite del buffer in M3/M4 e M1/M2 (N3)
Finding: N3, ALTO, 9/10, PIANO-3a.md:69-70.
Plan baseline: 1.000 giri da 4 KB con indirizzo che cresce.
Runtime evidence: sonda2, AW fino a base + 0x3E7000, buffer fino a base + 0x200000.
Comparison grid: | R3 | attuale: 1.000 giri | A: ≤ 512 giri per corsa (2 MiB / 4 KB), corse ripetute, controllo prima del via, guasto G4 nuovo | B: come piano |
Question D5: limitare i giri e controllare l'indirizzo massimo? Recommendation: A because senza, metà delle
scritture va nella memoria di altri. Header: Limite buffer
Options:
A) Applica (recommended) — 20-30 minuti; stessi dati con più corse.
B) Lascia — rischio di bloccare la macchina o numeri sbagliati in silenzio.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A, anche per "indirizzo nuovo" di M1/M2 (gira dentro il buffer).
History: completa R19 del giro 1.

### R4: formula del modo con l'host (N4)
Finding: N4, ALTO, 8/10, PIANO-3a.md:139.
Plan baseline: max_i [M5 + R_i / B_mmio] + M8 + Δ_s.
Runtime evidence: conto, mancano 0,62-2,5 µs a 14 GB/s, 2,2-8,9 µs a 4 GB/s.
Comparison grid: | R4 | attuale: senza W_j | A: max_j [M5 + W_j / B_w] + max_i [R_i / B_mmio] + M8 + Δ_s, prova in G6 | B: come piano |
Question D6: correggere la formula? Recommendation: A because è lo stesso errore già corretto nel modo PCIM e vale
quanto i punti da confrontare. Header: Formula host
Options:
A) Applica (recommended) — G6 +0,5 h.
B) Lascia — confronto fra i due modi falsato a favore dell'host.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R5: T_att e posto delle bandierine (N5)
Finding: N5, BASSO, 7/10, PIANO-3a.md:130-131.
Plan baseline: T_att fra 1 e 2 L_r.
Runtime evidence: conto (1 − α)·L_r ... (2 − α)·L_r.
Comparison grid: | R5 | attuale: 1-2 L_r, bandierine non dette | A: ipotesi α scritta, intervallo 0,5-2 L_r, bandierine in una riga da 64 B | B: come piano |
Question D7: scrivere l'ipotesi e il posto delle bandierine? Recommendation: A because è testo e toglie un'ipotesi
nascosta. Header: Attesa attiva
Options:
A) Applica (recommended) — 10 minuti.
B) Lascia — stima un po' pessimista, nessun danno.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R6: riscrivere l'istruzione intera (N6)
Finding: N6, MEDIO, 9/10, PIANO-3a.md:68.
Plan baseline: "dati (0x28, 0x48) nuovi".
Runtime evidence: sonda4, dato rimasto 0x1000.
Comparison grid: | R6 | attuale: 0x28, 0x48 | A: 0x1c/0x3c = 0 poi 0x20-0x2c e 0x40-0x4c, una sola funzione, prova del banco | B: come piano |
Question D8: scrivere nel piano la sequenza intera e una funzione sola? Recommendation: A because altrimenti la
difesa dei dati nuovi è spenta senza saperlo. Header: Istruzione intera
Options:
A) Applica (recommended) — 15 minuti.
B) Lascia — dipende da chi scrive il codice.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R7: fermare il generatore dopo il tempo massimo (N7)
Finding: N7, BASSO, 8/10, PIANO-3a.md:85.
Comparison grid: | R7 | attuale: solo ERRORE | A: 0x08 = 0, attesa, 0x0c = 2, se no ricaricare | B: come piano |
Question D9: aggiungere lo stop? Recommendation: A because costa righe e protegge le misure dopo. Header: Stop
generatore
Options:
A) Applica (recommended) — 15 minuti + una prova.
B) Lascia — traffico PCIM residuo possibile dopo un ERRORE.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A.
History: nessuna.

### R8: citazioni e C2 (N8)
Finding: N8, BASSO, 9/10, PIANO-3a.md:153, 168-170.
Comparison grid: | R8 | attuale: r. 695, niente S3, "5.020 del revisore" | A: `PIANO-v3.md` r. 67; S3 nel sì di C2; G1 già provato con 5.054 | B: come piano |
Question D10: correggere le tre frasi? Recommendation: A because sono fatti verificati. Header: Citazioni
Options:
A) Applica (recommended) — 5 minuti.
B) Lascia.
State: approved
Actual answer: A, auto 21/12 giro 2 (deciso da Claude, da rivedere)
Accepted scope: come A. Nota: le 7 prove della sezione 5.3 vanno con R1-R7 (stesso comportamento, prova necessaria).
History: nessuna.

### TODO
Nessuna voce TODO nuova. La voce del giro 1 (rigenerare il FNX-IR del 64 core, k 80 e k 96, per la matrice 8 × 8)
resta: risposta del giro 1 "A, aggiungi" (auto), **non persistita** (`TODOS.md` non esiste e non è permesso).

Approval readiness: PASS — D3-D10 (R1-R8) controllati, ognuno con risposta "auto 21/12 giro 2 (deciso da Claude, da
rivedere)"; nessun rimedio senza risposta; la regola di regressione (script copiati da `vivado-licenza`) è quella
del giro 1, portata avanti.

## 12. Piano di lavoro con le correzioni (proposto; `PIANO-3a.md` non è stato toccato)

| Lavoro | Versione 2 | Con le correzioni del giro 2 (STIMATO) |
| --- | --- | --- |
| G1 banco | 2-3 h | 2-3 h (+ memoria in due modelli e bresp in ritardo: dentro G4) |
| G2 programma | 7-9 h | 8-10 h (R1, R3, R6, R7) |
| G3 taratura | 1 h | 1 h (con la riga di avviso R2) |
| G4 guasti | 3 h | 3,5-4 h (3 casi nuovi) |
| G5 script | 4,5-5,5 h | invariato |
| G6 conto | 4 h | 4,5 h (R4) |
| gstack e revisori | 6-8 h | invariato |
| **Totale gratis** | **31,5-37,5 h** (4 h già fatte comprese) | **circa 34-40 h** |

Corsa: stessi 2,27 € tipici e 5,10 € di tetto (le letture in più costano secondi; M3/M4 in 2 corse da 512 giri al
posto di una da 1.000: stesso tempo).

## Implementation Tasks
Synthesized from this review's findings. Each task derives from a specific finding above. Run with Claude Code or
Codex; checkbox as you ship. Rapporto fra ore umane e CC: prove ~50x, codice ~30x, testo ~10x (supposto).
Prima lista (giro 1): non letta con `gstack-tasks prior` (lo script scrive in `.gstack/tmp/` e `info/exclude`,
r. 62-63: vietato); le T1-T13 del giro 1 restano, queste si aggiungono.

- [ ] **T14 (P1, human: ~3h / CC: ~20min)** — misura — fine corsa con 0x80 = atteso, controllo 0x88 ≥ 0x80 prima del via
  - Surfaced by: Architettura — N1 (`PIANO-3a.md:82-84`)
  - Files: `lab/rtl-fpga/fase3a/misura/misura.c`, `misura/atg_registri.h`
  - Verify: banco "M4 con LW = 600, poi M2" → ERRORE (oggi 206 / 486), nei modelli di memoria 0 e 1
- [ ] **T15 (P1, human: ~1h / CC: ~10min)** — misura — limite dei giri e controllo dell'indirizzo massimo
  - Surfaced by: Architettura — N3 (`PIANO-3a.md:69-70`)
  - Files: `misura/misura.c`
  - Verify: piattaforma finta con 1.000 giri da 4 KB → ERRORE prima del via; 512 giri → AW massimo < pa + 2 MiB
- [ ] **T16 (P1, human: ~1h / CC: ~15min)** — conto — modo con l'host con W_j / B_w e massimi separati
  - Surfaced by: Architettura — N4 (`PIANO-3a.md:139`)
  - Files: `conto/otto.py`, `conto/otto.awk`
  - Verify: stessi numeri nei due; caso con scrittore più lento ≠ lettore più carico
- [ ] **T17 (P1, human: ~1h / CC: ~10min)** — misura — una funzione "programma istruzione" usata da tutte le misure
  - Surfaced by: Qualità — N6 (`PIANO-3a.md:68`)
  - Files: `misura/misura.c`
  - Verify: banco, due campioni con dati diversi → la memoria finta vede i due dati
- [ ] **T18 (P2, human: ~30min / CC: ~5min)** — misura — soglia M2 − M1 come avviso, con il valore di G3
  - Surfaced by: Prove — N2 (`PIANO-3a.md:84`)
  - Files: `misura/misura.c`, `banco/`
  - Verify: G3 con LW = 0 → nessun ERRORE, una riga `FNX|avviso`
- [ ] **T19 (P2, human: ~30min / CC: ~5min)** — misura — stop e reset del generatore dopo il tempo massimo
  - Surfaced by: Qualità — N7 (`PIANO-3a.md:85`)
  - Files: `misura/misura.c`
  - Verify: banco con 0xc0 = 0 → ERRORE, poi 0x08 = 0 e la misura dopo è giusta
- [ ] **T20 (P2, human: ~20min / CC: ~5min)** — piano — testo: T_att e bandierine, citazione del prezzo, S3 in C2, G1 con 5.054
  - Surfaced by: Architettura — N5; Qualità — N8
  - Files: `docs/rtl-fpga/fase3a/PIANO-3a.md`
  - Verify: rilettura del revisore del giro 3

Task JSONL per `/autoplan`: **non persistito** (scrittura in `.gstack/tmp/` vietata dal chiamante); le righe sono la
lista sopra.

## Unresolved decisions

Unresolved decisions that may bite you later: nessuna senza risposta. Tutte le 10 risposte sono di Claude
("deciso da Claude, da rivedere"): Mirco può cambiarle una per una. Restano aperti, ma non sono scelte: il revisore
esterno di questo giro (sezione 10) e l'autore della frase citata a r. 3 (P25, non verificabile da qui).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY`: appendice D), 3 unverified premises
- Architecture Review: 4 issues found (N1, N3, N4, N5)
- Code Quality Review: 3 issues found (N6, N7, N8)
- Test Review: diagram produced, 22 gaps identified (1 rilievo, N2, e 7 prove proposte)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user (1 del giro 1 portata avanti, non persistita)
- Failure modes: 4 critical gaps flagged (N1, N3, N4, N6; chiusi dai rimedi accettati)
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; ripiego interno senza strumento Agent)
- Parallelization: 3 lanes, 3 parallel / 1 sequential (G1 → G2)
- Lake Score: 8/8 = risposte che prendono l'opzione completa / risposte valutate

Review log (**non persistito**: la scrittura dello stato di gstack è vietata dal chiamante). Comando da far girare:
`gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T13:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":4,"issues_found":8,"mode":"FULL_REVIEW","commit":"7a7fb637"}'`
(`issues_found` = 4 architettura (N1, N3, N4, N5) + 3 qualità (N6, N7, N8) + 0 prestazioni + 1 prove (N2) = 8.)

## Appendici

### Appendice A. Copia non modificata del piano (`PIANO-3a.md` versione 2, sha256 b7d03e2c3b7a1495)

````markdown
# Fase 3a, parte gratis e N3: misura dello scambio FPGA → memoria host → FPGA (piano, 21/12/2026, versione 2)

Richiesta: Mirco, 21/12/2026 12:07 UTC ("Thread 2 va bene così", nel progetto). Quota F di oggi: 32 vCPU, quindi una
sola f2.6xlarge (1 FPGA). Cartelle di questo lavoro: `lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/`.
Versione 2: corretta dopo il giro 1 di revisione (sezione 9).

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
(catena C2), se quello di AWS non bastasse.

## 1. Cosa esiste già (cercato prima di proporre)

Nel repository:
- `docs/rtl-fpga/PIANO-v4.md` §6 fase 3a (r. 337-360) e §11 N3; `controllo-piano/CONTROLLO.md` §N3 (r. 234-246):
  cosa misurare, due modi (con il driver; PCIM con attesa attiva), catena.
- `docs/rtl-fpga/FASE0-crediti-quota.md` §3.2 voce C: con 24 vCPU si misura FPGA → memoria host → stessa FPGA su
  f2.6xlarge. È questo lavoro.
- `docs/rtl-fpga/idee-fable/RISULTATI-BANDA-HOST.md`: regole di PCIM (scritture da 512 bit, niente confine di 4 KB,
  8 µs per canale), tetto teorico della PCIe; dice "XDMA non supportato": **superato**, oggi la shell XDMA c'è (sotto).
- `docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` r. 67-71: misurare anche lo scambio avviato dalla FPGA (sotto
  3 µs) e non solo quello lanciato dall'host (circa 30 µs per il lancio di un kernel, RIPORTATO su FPGA di Paderborn).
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
  solo us-east-1 (RIPORTATO). `hdk/cl/examples/cl_sde/README.md` r. 89-91: seconda immagine pubblica
  `agfi-0925b211f5a81b071` con lo stesso generatore a OCL 0x1100.
- `design/cl_tst.sv` (il generatore, "ATG"): registri a OCL 0x000-0x0FF; `rd_timer` conta i cicli di `clk_main_a0`
  (250 MHz, 4 ns) da "via" fino all'ultima risposta di lettura (r. 1031-1035); in "sync mode" la lettura k parte solo
  dopo la risposta (bresp) della scrittura k (r. 668-671, 1002-1009); le scritture non aspettano niente (r. 818,
  `bready = 1` r. 821); confronto dei dati letti con quelli attesi (bit 3), ma **i dati dipendono solo
  dall'istruzione, non dal giro** (r. 768): il confronto non prova che i dati siano nuovi; numero di giri (bit 5,
  0xc0 e 0xc8); 0x14 = letture in volo **meno 1** (r. 306, 397), valore di partenza 31.
- `verif/tests/cl_dram_hbm_dma_utils.svh` r. 206-300: la sequenza di registri che usa AWS per il generatore PCIM.
- `sdk/userspace/include/fpga_dma_mem.h` r. 57-65: `fpga_dma_mem_map_huge` dà un buffer da 2 MiB con il suo indirizzo
  fisico; chiede pagine grandi già riservate e gira solo da root (legge `/proc/<pid>/pagemap`, `fpga_dma_mem.c`
  r. 22-56, 117-131). AWS la usa con PCIM in `cl_sde/software/src/sde_c2h_user_buffers.c` r. 78.
- `hdk/docs/AWS_Shell_Interface_Specification.md` r. 287-289: con il bus master spento ogni accesso PCIM dà SLVERR;
  `cl_sde/software/src/README.md` r. 131-133: si accende con `setpci -s <DBDF> 4.w=6`.
- `hdk/docs/XDMA_Install.md`: driver XDMA, scaricato da GitHub al momento.
- Numeri pubblici di latenza PCIM su F2: cercati, non trovati (come nel file della banda).

## 2. Cosa si misura (tutto sulla stessa f2.6xlarge, in una corsa)

Ogni numero di questa tabella sarà MISURATO; oggi non c'è. Ordine della corsa: M9, M8, M5, M6, M1, M2, M7, M3, M4
(le bande per ultime: se rompono PCIM, le latenze sono già prese).

| # | Misura | Come | Cosa dice |
| --- | --- | --- | --- |
| M1 | Lettura dalla memoria host, n × 64 B, n = 1, 2, 4, 8, 16, 32, 64, una alla volta (0x14 = 0) | generatore, solo letture, **1 giro per campione**, 10.000 campioni ripetuti dal programma host | L_r(n): latenza FPGA → memoria host → FPGA di una lettura |
| M2 | Scrittura + rilettura degli stessi byte, stessi n | generatore, sync mode + confronto, **1 giro per campione** (0xc0 = 0xc8 = 1), 10.000 campioni; dati (0x28, 0x48) e indirizzo nuovi a ogni campione | **il viaggio intero**: scrive, aspetta la conferma, rilegge. L_w = M2 − M1 |
| M3 | Banda in lettura con 1, 4, 16, 32 letture in volo (0x14 = 0, 3, 15, 31), 4 KB per lettura, indirizzo fisso e indirizzo che cresce | generatore, 1.000 giri | banda della lettura (con e senza cache dell'host) |
| M4 | Banda in scrittura, 4 KB per scrittura, indirizzo fisso e che cresce | `wr_timer` (tempo di emissione) su 1.000 giri | banda della scrittura |
| M5 | Il modo con l'host: la FPGA scrive, l'host se ne accorge | l'host scrive "via" (OCL) e legge la memoria finché vede i dati nuovi; orologio della CPU | tempo del modo "l'host consegna" (ISA §5) |
| M6 | Host → FPGA: scrittura nella memoria della scheda da BAR4 (write combining) e lettura OCL | `fpga_pci_write_burst` + `peek`; orologio della CPU | l'altra metà del modo con l'host |
| M7 | Driver XDMA, 64 B - 1 MiB, nei due versi | `/dev/xdma0_h2c_0`, `/dev/xdma0_c2h_0` | il modo "una chiamata al driver" |
| M8 | Barriera fra 8 thread dell'host, fissati a 8 core | 8 thread, 100.000 barriere | il costo di mettere d'accordo 8 FPGA dall'host (su un solo socket: valore basso) |
| M9 | Topologia | `lscpu`, `/sys/devices/system/node/`, `lspci -vv` (nodo NUMA e bus master della FPGA); `numactl` se c'è | se la f2.6xlarge vede uno o due nodi di memoria |

**Controlli su ogni misura** (se uno fallisce: riga `FNX|ERRORE`, niente numero):
- prima di tutto: bus master acceso (`lspci`, se `BusMaster-` allora `setpci`), pagine grandi riservate, indirizzo
  fisico diverso da 0;
- prova dell'indirizzo fisico: il buffer si azzera, il generatore scrive un disegno, l'host lo rilegge e lo trova
  all'indirizzo giusto (il confronto del generatore da solo non lo prova);
- una corsa di pulizia prima di ogni gruppo: il generatore, al "via", guarda ancora i contatori della corsa prima
  (r. 998-1002), e dopo una corsa di sole scritture la prima lettura di M2 parte senza aspettare (provato in Verilator
  dal revisore: 206 cicli invece di 410). Controllo: M2 deve superare M1 di almeno 10 cicli;
- tempo massimo per ogni attesa (il generatore con 0xc0 = 0 gira senza fine);
- contatori della shell (`fpga-describe-local-image --metrics`) prima e dopo ogni misura: se un contatore di errore
  sale, ERRORE e immagine ricaricata (dopo un timeout PCIM il bus non funziona più, RIPORTATO).

Ogni misura si ripete 5 volte; si danno minimo, mediana e massimo. Se M9 trova due nodi NUMA, M1-M2 si rifanno con il
buffer sull'altro nodo (attraversamento del socket misurato gratis); se ne trova uno (atteso), resta STIMATO.

## 3. Cosa si fa gratis su questa macchina

| Lavoro | Cosa | Prova che deve passare |
| --- | --- | --- |
| G1 | Banco Verilator in C++ (`banco/`): `cl_tst.sv`, `flop_fifo.sv`, `bram_2rw.sv`, `bram_1w1r.sv` di AWS al commit fissato, **non modificati** (controllo sha256), con `+define+NO_XILINX_XPM_RAM`; memoria host finta con latenze di scrittura e lettura scelte, `awready` sempre alto (il generatore non regge un `awready` basso, provato dal revisore); bus OCL finto con l'impulso di `cfg_wr` come `cl_ocl_slv.sv` | Verilator v5.054 (quello di `installa.sh`) compila i file di AWS senza toccarli |
| G2 | Programma delle misure in C (`misura/misura.c`), sopra un livello "piattaforma" (`piattaforma.h`: registri OCL, BAR4, buffer host con indirizzo fisico, driver DMA, contatori della shell, orologio). Due versioni: `piattaforma_vera.c` (SDK AWS, sulla F2) e `piattaforma_finta.cpp` (qui: il generatore in Verilator, BAR4 e DMA in memoria, contatori finti). Indirizzi dei registri in un solo file, `atg_registri.h` | tutto M1-M9 gira qui con la piattaforma finta |
| G3 | Taratura: memoria finta con latenza nota (LW, LR = 0, 200, 1.000 cicli), n = 1, 8, 64: `rd_timer = a + LR + c·n` per M1, `a' + LW + LR + c·n` per M2 | i numeri tornano (oggi, dalla prova del revisore: a = 6-7 cicli, c = 1 ciclo per 64 B); sulla F2 si sottrae a |
| G4 | Guasti: memoria che cambia un bit; SLVERR (bus master spento); indirizzo fisico 0; scritture buttate via (buffer non toccato); lettura in anticipo dopo sole scritture; giri infiniti (tempo massimo) | ognuno dà `FNX|ERRORE`, non un numero |
| G5 | Script AWS (`aws/lancia.sh`, `aws/sulla_macchina.sh`, `aws/raccogli.sh`) presi da `vivado-licenza/` e cambiati per la f2.6xlarge; **un solo valore del tetto** (120 min) letto da tutti; riassunto calcolato sulla macchina in al più 40 righe `FNX|` più una riga di controllo; prova con AWS finto | tetto unico, spegnimento che cancella la macchina, controllo finale "0 macchine, 0 dischi", riga di controllo che scopre una riga cambiata |
| G6 | Conto a 8 FPGA (`conto/otto.py`, rifatto in `conto/otto.awk`) dai numeri di M1-M8 | stesso risultato nei due modi, anche con lo scrittore più lento diverso dal lettore più carico |

## 4. La corsa su f2.6xlarge (a pagamento: prima il sì di Mirco)

Mirco lancia `lancia.sh` da CloudShell (us-east-1), come per la prova di Vivado. La macchina: FPGA Developer AMI
1.19.5 (`ami-00a9175da40155cbe`, già abbonata), si cancella da sola allo spegnimento, `shutdown` a 120 min dal suo
avvio. Sulla macchina, da root: clona `aws/aws-fpga` al commit fissato, `sdk_setup.sh`, riserva le pagine grandi,
carica l'immagine pubblica, accende il bus master se serve, prova il driver XDMA (se non si installa, M7 si salta e il
resto va avanti), compila e lancia le misure, scrive le righe `FNX|...` sulla console e si spegne subito.
`raccogli.sh` legge la console, stampa le righe, controlla la riga di controllo e che non resti niente acceso.

Costo (STIMATO, `costo.py` e `costo.awk`, stesso risultato): **2,27 € tipico** (60 min), **tetto 5,10 €** (135 min:
120 di tetto + 15 di avvio, disco da 300 GB). Quota: 24 vCPU su 32. Le quattro protezioni del piano (spegnimento
automatico, allarme, script nel repo, budget) sono quelle già usate per Vivado.

## 5. Da 1 FPGA a 8 FPGA: come si stima (G6)

Cosa resta stimato dopo la corsa: solo quello che con una FPGA non esiste, cioè (a) 8 FPGA che usano la memoria
insieme e (b) il passaggio da un socket all'altro. Il resto è misurato.

**Modo PCIM diretto** (ogni FPGA scrive le sue uscite in memoria host e poi una bandierina; chi legge aspetta le
bandierine con attesa attiva e poi legge):

t_x(8) = [ L_w + max_j W_j / B_w ] + T_att + [ L_r + max_i R_i / B_r ], poi × k, + Δ_s

- L_w = M2 − M1 con n = 1 (MISURATO dopo la corsa, meno la taratura G3); L_r = M1 con n = 1;
- W_j, R_i = byte che la FPGA j scrive e la FPGA i legge per ciclo, in blocchi da 64 B per destinazione. Chi legge
  aspetta lo scrittore più lento, per questo i due massimi sono separati. Dati dalla fase 2: Rocket a 64 core, 34.865
  parole da 16 bit, coppia più carica 2.545; la matrice 8 × 8 completa chiede il FNX-IR del 64 core (rischio R4);
- T_att = attesa attiva sulle bandierine: fra 1 e 2 letture da 64 B (L_r, M1), perché la bandierina arriva in media a
  metà di un giro di lettura e serve un giro che la trovi;
- B_w, B_r = bande di M4 e M3 (MISURATE);
- k = rallentamento con 8 FPGA insieme (STIMATO): il traffico totale per ciclo è circa 2 × 70 KB = 140 KB; a un ciclo
  ogni 10 µs sono 14 GB/s, piccoli rispetto alla memoria di un host a due socket. Si scrive con un intervallo
  dichiarato (k da 1,0 a 1,5) e la catena lo misura nella fase 4;
- Δ_s = costo dell'altro socket (STIMATO se M9 vede un solo nodo). Regola di disegno che lo riduce: ogni FPGA scrive
  nella memoria del socket di chi legge, così le letture e le bandierine restano sul socket proprio.

**Modo con l'host** (come ISA §5 lo descrive oggi): t_x(8) = max_i [ M5 + R_i / B_mmio ] + M8 + Δ_s, con B_mmio da
M6. M8 su f2.6xlarge è un solo socket: con 8 FPGA su due socket la barriera costa di più, ed è dentro Δ_s.

Uscita: t_x(8) con il suo intervallo, messo in `soglia.py` della fase 2 (dall'esterno, senza toccarlo) per dare la
velocità su lr10 con t_x misurato al posto dei due punti 2 µs e 10 µs. Confronto: il budget di 14,68 µs per ciclo
(piano v3) e i margini 1,40-1,65 (2 µs) e 1,07-1,26 (10 µs) di `fase2/RISULTATI-fase2.md`.

## 6. Stima da senior, lavoro per lavoro, e piano B

Stime STIMATE da me, in ore di lavoro. Motivo scritto per ognuna. Rifatte dopo il giro 1 di revisione.

| Lavoro | Stima | Motivo | Piano B |
| --- | --- | --- | --- |
| Ricerca e piano, giro 1 di revisione | 4 h (fatto) | letti piano, fase 0, fase 2, codice AWS | - |
| G1 banco Verilator attorno al generatore | 2-3 h | il revisore l'ha già compilato con i 4 file e la define (4,4 s): resta il banco nostro | se Verilator 5.054 non lo accetta come il 5.020 del revisore: opzioni di Verilator, mai modifiche ai file AWS |
| G2 programma delle misure e piattaforma finta | 7-9 h | 9 misure, piattaforma vera e finta, controlli della sezione 2 | se `fpga_dma_mem_map_huge` dà un indirizzo che la scheda non vede (la prova del disegno fallisce), B: buffer del driver XDMA come memoria di destinazione |
| G3 taratura | 1 h | 3 latenze × 3 lunghezze, la prova del revisore dà già la forma | se non torna, si sottrae il valore misurato a latenza 0 per ogni n |
| G4 guasti | 3 h | 6 guasti nel modello | - |
| G5 script AWS e prova con AWS finto | 4,5-5,5 h | 3 script già provati da riprendere; nuovi: f2.6xlarge, SDK, pagine grandi, bus master, driver, contatori, riassunto | se il clone da GitHub sulla macchina non va: i file dell'SDK necessari nel carico (limite 16 KB del user-data; oltre, S3 con il sì di Mirco) |
| G6 conto a 8 FPGA, due modi | 4 h | formula sezione 5, intervalli, prova con scrittore e lettore diversi | - |
| gstack e revisore esterno (codice e risultati) | 6-8 h | le fasi passate hanno chiesto 3-6 giri per lavoro | - |
| **Totale gratis** | **31,5-37,5 h, circa 4-5 giorni** | il piano v4 dava 2 g (circuito) + 1,5-2 g (N3) = 3,5-4 g | - |
| Corsa su f2.6xlarge | 1 h di macchina, tetto 2 h 15 min | avvio 5 min, SDK e driver 15, immagine 2, misure 20, margine 18 (STIMATO) | sotto |

Se una parte finisce fuori dal ±30% della sua stima, si rilegge da capo (regola del piano v4 §5).

**Catena se la corsa va male (dalla meno cara):**
- C1: l'immagine pubblica non si carica o il generatore non risponde: si prova `agfi-0925b211f5a81b071` (`cl_sde`,
  stesso generatore a OCL 0x1100) nella stessa corsa; 0 € in più;
- C2: il generatore di AWS non basta: circuito nostro (lettore che aspetta un numero di sequenza), provato in Verilator
  con lo stesso banco, poi sintesi e immagine su m7i.4xlarge (quota Standard 64 vCPU, approvata): circa 2 h di m7i,
  1,81 € STIMATO (0,906 € l'ora, `PIANO-v4.md` r. 695), più una seconda corsa su f2.6xlarge; + 2-3 g;
- C3: il driver XDMA non si installa: M7 si salta; il modo PCIM e il modo con l'host via OCL e BAR4 non usano il
  driver (il bus master si accende con `setpci`);
- C4: si continua con le fasi gratis (regola dei 4 mesi), con t_x come intervallo.

## 7. Rischi

- R1: indirizzo fisico del buffer. Se l'indirizzo dell'SDK non è quello che vede la scheda, la prova del disegno
  (sezione 2) lo scopre prima delle misure e la corsa passa al piano B di G2. Basso: AWS usa la stessa funzione con
  PCIM (`sde_c2h_user_buffers.c` r. 78). NON verificato su F2 prima della corsa.
- R2: timeout di 8 µs su PCIM: dopo un timeout il bus non funziona più fino al ricaricamento dell'immagine
  (RIPORTATO, specifica della shell). Le misure partono dalle piccole; contatori della shell dopo ogni misura.
- R3: M5-M8 usano l'orologio della CPU: c'è il rumore della macchina virtuale. Per questo 5 ripetizioni e la mediana.
- R4: la matrice 8 × 8 completa (N3, prima riga) chiede il FNX-IR del 64 core, che non è su questa macchina
  (rigenerarlo: `installa-rocket.sh`, circa 2 g). Oggi si usano il totale (34.865 parole) e la coppia più carica
  (2.545): R_i sta fra il medio (34.865 × 2 B / 8 = 8,7 KB) e 7 × 2.545 × 2 B = 35,6 KB. Basta per il conto con
  l'intervallo; la matrice vera si aggiunge quando il FNX-IR c'è.
- R5: lr10 non ha FNX-IR (fase 2): i suoi byte scambiati si stimano dal 64 core in proporzione, come fa già la fase 2.
- R6: che l'immagine pubblica sia fatta da questo stesso `cl_tst.sv` non si può sapere (il README non dà il commit):
  la taratura G3 vale solo se è uguale. Controllo sulla macchina: la sequenza di registri e il valore di partenza di
  0x14 (31) letti dalla scheda devono essere quelli del codice.
- R7: il driver XDMA si scarica dal ramo `master` di Xilinx al momento: non riproducibile al bit (c'è il ripiego al
  commit `a918c51` dentro lo script di AWS, e C3).

## 8. Cosa serve da Mirco

1. Niente fino alla fine della parte gratis.
2. Poi un sì alla corsa su f2.6xlarge (2,27 € tipici, tetto 5,10 €), con i comandi da incollare in CloudShell.

## 9. Revisione del piano

Giro 1 (versione 1): skill gstack `plan-eng-review` completa (istanza di Claude separata, rapporto
`gstack/01-plan-eng-review.md`): 1 CRITICO, 4 ALTI, 8 MEDI, 6 BASSI. Revisore esterno (istanza nuova, solo file e
domanda): NON PULITO, 1 CRITICO, 3 MEDI, 3 BASSI. Il critico è lo stesso per tutti e due, provato in Verilator: M2 con
10.000 giri misura solo la lettura (207 cicli per giro contro 410 a un giro). Tutti corretti in questa versione:
M2 e M1 a un giro per campione; dati e indirizzo nuovi; corsa di pulizia e controllo M2 > M1 + 10; prova
dell'indirizzo fisico con il disegno riletto dall'host; bus master; pagine grandi, root, indirizzo ≠ 0; contatori
della shell; bande per ultime e con indirizzo che cresce; formula a 8 FPGA con attesa attiva e massimi separati;
Δ_s anche nel modo con l'host; piattaforma finta per M1-M9; file e define di G1; 0x14 che conta da 0; tetto unico;
riassunto ≤ 40 righe; C1 con `cl_sde`; etichetta di Paderborn; ripiego senza `numactl`; costo di C2 (1,81 €).
Nota del giro 1: il revisore esterno ha installato con `apt` i pacchetti `verilator` 5.020 e `iverilog` su questa
macchina, senza chiedere. Questo lavoro usa solo il Verilator v5.054 di `installa.sh`.
````

### Appendice B. Sonde della revisione (`/tmp/giro2/`, fuori dal repository)

Build (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`; `A=/home/claude/ext/aws-fpga/hdk`), uguale per le tre sonde:
`verilator --cc --exe --build -j 4 -O2 -Wno-fatal +define+NO_XILINX_XPM_RAM --top-module cl_tst --Mdir obj
$A/cl/examples/cl_dram_hbm_dma/design/cl_tst.sv $A/common/lib/flop_fifo.sv $A/common/lib/bram_2rw.sv $A/common/lib/bram_1w1r.sv sonda2.cpp`
→ rc=0, 4,4 s. File AWS non modificati (`cl_tst.sv` sha256 8d3fa9185094bf6d).

**sonda2.cpp** (sha256 7d4cd675be467317): uscita
```
== MODO_MEM 0, LW=200 LR=200
M2 1 giro (pulizia)                      prima: wr_cyc=0 rd_cyc=0 | giri    1 n  1: rd_timer     410 wr_timer       2 errore 0
M4 sole scritture 1000 giri              prima: wr_cyc=1 rd_cyc=1 | giri 1000 n  1: rd_timer     410 wr_timer    2000 errore 0
M2 1 giro DOPO M4, dati NUOVI            prima: wr_cyc=910 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 0
M2 1 giro, dati nuovi                    prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     410 wr_timer       2 errore 0
== MODO_MEM 1, LW=200 LR=200
M2 1 giro (pulizia)                      prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     410 wr_timer       2 errore 0
M4 sole scritture 1000 giri              prima: wr_cyc=1 rd_cyc=1 | giri 1000 n  1: rd_timer     410 wr_timer    2000 errore 0
M2 1 giro DOPO M4, dati NUOVI            prima: wr_cyc=910 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 1
M2 1 giro, dati nuovi                    prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     410 wr_timer       2 errore 0
== taratura G3: LW=0 LR=200 n=1
M1 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     210 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     210 wr_timer       2 errore 0
== taratura G3: LW=4 LR=200 n=1
M1 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     214 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     214 wr_timer       2 errore 0
== taratura G3: LW=8 LR=200 n=1
M1 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     218 wr_timer       2 errore 0
M2 1 giro                                prima: wr_cyc=1 rd_cyc=1 | giri    1 n  1: rd_timer     218 wr_timer       2 errore 0
== M3/M4 con indirizzo che cresce: 4 KB (n=64), shift 12, 1000 giri, buffer da 2 MiB
M4 4KB x 1000 giri, shift 12             prima: wr_cyc=1 rd_cyc=1 | giri 1000 n 64: rd_timer     218 wr_timer   65000 errore 0 | AW 0x123400000..0x1237e7000 AR 0xffffffffffffffff..0 (base 0x123400000, fine buffer 0x123600000)
M3 4KB x 1000 giri, shift 12             prima: wr_cyc=997 rd_cyc=1 | giri 1000 n 64: rd_timer  269999 wr_timer   65000 errore 0 | AW 0xffffffffffffffff..0 AR 0x123400000..0x1237e7000 (base 0x123400000, fine buffer 0x123600000)
```
Nota: in sonda2 ogni `prova()` butta le bresp ancora in viaggio della corsa prima (`bq.clear()`): per questo dopo M4 si legge 0x80 = 910 e non 1000. sonda3 non le butta.

```cpp
// Sonda del giro 2 (non fa parte del piano). cl_tst di AWS non modificato, memoria finta.
// MODO_MEM 0: la scrittura entra in memoria quando arriva il dato W; la lettura prende i dati alla risposta
//             (come una PCIe dove la lettura non sorpassa la scrittura gia' partita).
// MODO_MEM 1: la scrittura entra in memoria solo alla bresp (LW); la lettura prende i dati quando arriva AR.
#include "Vcl_tst.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <deque>
#include <map>
#include <array>
static Vcl_tst* m; static uint64_t ciclo = 0; static int LW = 200, LR = 200, MODO_MEM = 0;
struct Ar { uint32_t id; uint64_t addr; uint32_t len; uint64_t pronto; std::array<std::array<uint32_t,16>,64> snap; };
struct Bq { uint32_t id; uint64_t pronto; uint64_t addr; std::array<std::array<uint32_t,16>,64> d; uint32_t nb; };
static std::deque<Ar> rq; static std::deque<Bq> bq;
static std::map<uint64_t, std::array<uint32_t,16>> mem;
static bool w_attivo=false; static uint64_t w_addr=0, w_base=0; static uint32_t w_id=0, r_beat=0, w_nb=0;
static std::array<std::array<uint32_t,16>,64> w_buf;
static std::deque<std::pair<uint64_t,uint32_t>> aw_q;
static uint64_t aw_min=~0ull, aw_max=0, ar_min=~0ull, ar_max=0;
static void fronte() {
  m->awready=1; m->wready=1; m->arready=1; m->bvalid=0; m->rvalid=0; m->rlast=0; m->bresp=0; m->rresp=0;
  bool dai_b = !bq.empty() && bq.front().pronto <= ciclo;
  if (dai_b) { m->bvalid=1; m->bid=bq.front().id; }
  bool dai_r = !rq.empty() && rq.front().pronto <= ciclo;
  if (dai_r) { Ar& a=rq.front(); m->rvalid=1; m->rid=a.id; m->rlast=(r_beat==a.len);
    std::array<uint32_t,16> d = MODO_MEM ? a.snap[r_beat] : mem[a.addr+64ull*r_beat];
    for (int i=0;i<16;i++) m->rdata[i]=d[i]; }
  m->clk=0; m->eval();
  bool aw=m->awvalid&&m->awready, w=m->wvalid&&m->wready, ar=m->arvalid&&m->arready;
  uint64_t awa=m->awaddr; uint32_t awi=m->awid; uint64_t ara=m->araddr; uint32_t arl=m->arlen, ari=m->arid;
  std::array<uint32_t,16> wd; for (int i=0;i<16;i++) wd[i]=m->wdata[i]; bool wl=m->wlast;
  m->clk=1; m->eval(); ciclo++;
  if (dai_b) { Bq& b=bq.front(); if (MODO_MEM) for (uint32_t k=0;k<b.nb;k++) mem[b.addr+64ull*k]=b.d[k]; bq.pop_front(); }
  if (dai_r) { if (m->rlast) { rq.pop_front(); r_beat=0; } else r_beat++; }
  if (aw) { aw_q.push_back({awa,awi}); if (awa<aw_min) aw_min=awa; if (awa>aw_max) aw_max=awa; }
  if (w) { if (!w_attivo && !aw_q.empty()) { w_base=w_addr=aw_q.front().first; w_id=aw_q.front().second; aw_q.pop_front(); w_attivo=true; w_nb=0; }
    if (!MODO_MEM) mem[w_addr]=wd; w_buf[w_nb++ & 63]=wd; w_addr+=64;
    if (wl) { Bq b; b.id=w_id; b.pronto=ciclo+LW; b.addr=w_base; b.d=w_buf; b.nb=w_nb; bq.push_back(b); w_attivo=false; } }
  if (ar) { Ar a; a.id=ari; a.addr=ara; a.len=arl; a.pronto=ciclo+LR; for (uint32_t k=0;k<=arl && k<64;k++) a.snap[k]=mem[ara+64ull*k]; rq.push_back(a);
    if (ara<ar_min) ar_min=ara; if (ara>ar_max) ar_max=ara; }
}
static void scrivi(uint32_t a, uint32_t v){ m->cfg_addr=a; m->cfg_wdata=v; m->cfg_wr=1; fronte(); m->cfg_wr=0; for(int i=0;i<50&&!m->tst_cfg_ack;i++) fronte(); fronte(); fronte(); }
static uint32_t leggi(uint32_t a){ m->cfg_addr=a; m->cfg_rd=1; fronte(); m->cfg_rd=0; for(int i=0;i<50&&!m->tst_cfg_ack;i++) fronte(); fronte(); fronte(); return m->tst_cfg_rdata; }
static uint64_t leggi64(uint32_t a){ uint64_t lo=leggi(a); return lo|((uint64_t)leggi(a+4)<<32); }
// go: 1 sole scritture, 2 sole letture, 3 scrittura+lettura sync+confronto. passo: 0 = indirizzo fisso, altrimenti shift (bit 6)
static void prova(const char* nome, int go, uint64_t giri, uint32_t n, uint64_t base, uint32_t dato, int shift) {
  rq.clear(); bq.clear(); aw_q.clear(); w_attivo=false; r_beat=0; aw_min=ar_min=~0ull; aw_max=ar_max=0;
  uint32_t modo=(1u<<26)|(1u<<24)|(1u<<5);
  if (go==3) modo|=(1u<<4)|(1u<<3);
  if (shift) modo|=(1u<<6)|((uint32_t)shift<<8)|((uint32_t)shift<<16);
  uint64_t wc=leggi64(0x80), rc=leggi64(0x88);
  scrivi(0x30,1); scrivi(0xb0,1); scrivi(0x00,modo); scrivi(0x14,0);
  scrivi(0x1c,0); scrivi(0x20,(uint32_t)base); scrivi(0x24,base>>32); scrivi(0x28,dato); scrivi(0x2c,n-1);
  scrivi(0x3c,0); scrivi(0x40,(uint32_t)base); scrivi(0x44,base>>32); scrivi(0x48,dato); scrivi(0x4c,n-1);
  scrivi(0x10,0); scrivi(0xc0,(uint32_t)giri); scrivi(0xc4,0); scrivi(0xc8,(uint32_t)giri); scrivi(0xcc,0);
  if (go==2) for (uint32_t b=0;b<n;b++){ std::array<uint32_t,16> d; for(int i=0;i<16;i++) d[i]=dato+16*b+i; mem[base+64*b]=d; }
  scrivi(0x08,go);
  uint64_t t0=ciclo; while ((leggi(0x08)&7) && ciclo-t0<50000000ull) {}
  uint64_t rt=leggi64(0xf8), wt=leggi64(0xf0); uint32_t err=leggi(0xb0);
  printf("%-40s prima: wr_cyc=%lu rd_cyc=%lu | giri %4lu n %2u: rd_timer %7lu wr_timer %7lu errore %u",
    nome,(unsigned long)wc,(unsigned long)rc,(unsigned long)giri,n,(unsigned long)rt,(unsigned long)wt,err);
  if (shift) printf(" | AW %#lx..%#lx AR %#lx..%#lx (base %#lx, fine buffer %#lx)",
    (unsigned long)aw_min,(unsigned long)aw_max,(unsigned long)ar_min,(unsigned long)ar_max,(unsigned long)base,(unsigned long)(base+0x200000));
  printf("\n");
}
int main(int argc,char**argv){
  Verilated::commandArgs(argc,argv);
  m=new Vcl_tst; m->rst_n=0; m->cfg_wr=0; m->cfg_rd=0; for(int i=0;i<10;i++) fronte(); m->rst_n=1; for(int i=0;i<10;i++) fronte();
  const uint64_t B=0x123400000ull;   // allineato a 2 MiB, bit 21 = 0
  for (MODO_MEM=0; MODO_MEM<2; MODO_MEM++) {
    printf("== MODO_MEM %d, LW=%d LR=%d\n", MODO_MEM, LW, LR);
    prova("M2 1 giro (pulizia)",3,1,1,B,0x1000,0);
    prova("M4 sole scritture 1000 giri",1,1000,1,B,0x2000,0);
    prova("M2 1 giro DOPO M4, dati NUOVI",3,1,1,B,0x3000,0);
    prova("M2 1 giro, dati nuovi",3,1,1,B,0x4000,0);
  }
  MODO_MEM=0;
  for (int lw : {0, 4, 8}) { LW=lw; printf("== taratura G3: LW=%d LR=%d n=1\n",LW,LR);
    prova("M1 1 giro",2,1,1,B+0x1000,0x5000+lw,0); prova("M2 1 giro",3,1,1,B+0x2000,0x6000+lw,0); prova("M2 1 giro",3,1,1,B+0x3000,0x7000+lw,0); }
  LW=200; printf("== M3/M4 con indirizzo che cresce: 4 KB (n=64), shift 12, 1000 giri, buffer da 2 MiB\n");
  prova("M4 4KB x 1000 giri, shift 12",1,1000,64,B,0x8000,12);
  prova("M3 4KB x 1000 giri, shift 12",2,1000,64,B,0x9000,12);
  delete m; return 0;
}
```

**sonda3.cpp** (sha256 6d52b10d8035ae5f): come sonda2, ma `prova()` non butta le bresp della corsa prima (`sed 's/rq.clear(); bq.clear(); aw_q.clear();/rq.clear(); aw_q.clear();/'`) e questo `main`:
```cpp
int main(int argc,char**argv){
  Verilated::commandArgs(argc,argv);
  m=new Vcl_tst; m->rst_n=0; m->cfg_wr=0; m->cfg_rd=0; for(int i=0;i<10;i++) fronte(); m->rst_n=1; for(int i=0;i<10;i++) fronte();
  const uint64_t B=0x123400000ull; MODO_MEM=0; LW=600; LR=200;
  printf("== bresp in ritardo (le risposte della corsa prima NON si buttano), LW=%d LR=%d\n",LW,LR);
  prova("M2 1 giro",3,1,1,B,0x1000,0);
  prova("M4 sole scritture 100 giri",1,100,1,B,0x2000,0);
  printf("   subito dopo la fine (0x08=0): 0x80 wr_cyc=%lu (scritture fatte 100)\n",(unsigned long)leggi64(0x80));
  prova("M2 1 giro = corsa di pulizia",3,1,1,B,0x3000,0);
  prova("M2 1 giro, misura",3,1,1,B,0x4000,0);
  prova("M2 1 giro, misura",3,1,1,B,0x5000,0);
  delete m; return 0;
}
```
Uscita:
```
== bresp in ritardo (le risposte della corsa prima NON si buttano), LW=600 LR=200
M2 1 giro                                prima: wr_cyc=0 rd_cyc=0 | giri    1 n  1: rd_timer     810 wr_timer       2 errore 0
M4 sole scritture 100 giri               prima: wr_cyc=1 rd_cyc=1 | giri  100 n  1: rd_timer     810 wr_timer     200 errore 0
   subito dopo la fine (0x08=0): 0x80 wr_cyc=0 (scritture fatte 100)
M2 1 giro = corsa di pulizia             prima: wr_cyc=0 rd_cyc=1 | giri    1 n  1: rd_timer     486 wr_timer       2 errore 0
M2 1 giro, misura                        prima: wr_cyc=100 rd_cyc=1 | giri    1 n  1: rd_timer     206 wr_timer       2 errore 0
M2 1 giro, misura                        prima: wr_cyc=0 rd_cyc=1 | giri    1 n  1: rd_timer     486 wr_timer       2 errore 0
```

**sonda4.cpp** (sha256 cb6fcdde9e4615d8): come sonda2 con questo `main`:
```cpp
int main(int argc,char**argv){
  Verilated::commandArgs(argc,argv);
  m=new Vcl_tst; m->rst_n=0; m->cfg_wr=0; m->cfg_rd=0; for(int i=0;i<10;i++) fronte(); m->rst_n=1; for(int i=0;i<10;i++) fronte();
  const uint64_t B=0x123400000ull; MODO_MEM=0;
  prova("M2 1 giro, istruzione con dato 0x1000",3,1,1,B,0x1000,0);
  printf("   memoria[B] DW0 = %#x\n", mem[B][0]);
  // campione dopo: solo 0x28 e 0x48 riscritti (come dice il testo del piano), istruzioni NON riscritte
  scrivi(0x28,0xBEEF0000); scrivi(0x48,0xBEEF0000); scrivi(0x08,3);
  { uint64_t t0=ciclo; while ((leggi(0x08)&7) && ciclo-t0<5000000ull) {} }
  printf("   dopo aver scritto solo 0x28=0x48=0xBEEF0000 e 'via': memoria[B] DW0 = %#x, errore %u\n", mem[B][0], leggi(0xb0));
  scrivi(0x1c,0); printf("   lettura 0x28 (dal RAM delle istruzioni, indice 0) = %#x\n", leggi(0x28));
  delete m; return 0;
}
```
Uscita:
```
M2 1 giro, istruzione con dato 0x1000    prima: wr_cyc=0 rd_cyc=0 | giri    1 n  1: rd_timer     410 wr_timer       2 errore 0
   memoria[B] DW0 = 0x1000
   dopo aver scritto solo 0x28=0x48=0xBEEF0000 e 'via': memoria[B] DW0 = 0x1000, errore 0
   lettura 0x28 (dal RAM delle istruzioni, indice 0) = 0x1000
```

### Appendice C. Piano dei test per `/qa` (non persistito)

Destinazione della skill: `$GSTACK_STATE_ROOT/projects/<slug>/<user>-claude-agenti-eng-review-test-plan-<data>.md`
(non scritto: il chiamante permette solo questo rapporto).

```markdown
# Test Plan
Generated by /plan-eng-review on 2026-12-21
Branch: claude/agenti
Branch-Source: git-raw
Repo: Mircoguidetti/fenvix

## Affected Pages/Routes
- nessuna pagina: banco Verilator (`lab/rtl-fpga/fase3a/banco/`), programma `misura/misura.c`, script `aws/`, conto `conto/`

## Key Interactions to Verify
- un campione di M2 riscrive l'istruzione intera e controlla 0x80/0x88 (banco e piattaforma finta)
- fine di ogni corsa con scritture: 0x80 = numero di scritture, con tempo massimo
- M3/M4 non escono dal buffer da 2 MiB

## Edge Cases
- bresp in ritardo dopo sole scritture (LW = 600), memoria in MODO 0 e MODO 1 → ERRORE
  Value: protects=M2 non legge prima della sua scrittura; fails_when=si toglie l'attesa di 0x80 o il controllo 0x88 >= 0x80; why_new=G4 non ha il ritardo delle bresp; seam=none; no_claim=latenza vera delle bresp sulla F2 (memoria finta)
- due campioni con dati diversi → la memoria vede i due dati
  Value: protects=istruzione riscritta intera; fails_when=si scrive solo 0x28/0x48; why_new=nessuna prova lo guarda; seam=none; no_claim=none beyond protects
- 1.000 giri da 4 KB con indirizzo che cresce → ERRORE prima del via
  Value: protects=nessuna scrittura oltre pa + 2 MiB; fails_when=il controllo dei limiti manca; why_new=G4 non ha il caso; seam=piattaforma finta; no_claim=che pa sia giusto (lo prova il disegno)
- tempo massimo scaduto (0xc0 = 0) → ERRORE e generatore fermo
  Value: protects=nessun traffico PCIM nelle misure dopo; fails_when=0x08 resta 1; why_new=G4 controlla solo la riga; seam=none; no_claim=timeout della shell
- taratura G3 con LW = 0 → nessun ERRORE, riga di avviso
  Value: protects=la soglia non butta M2 giuste; fails_when=soglia fissa a 10; why_new=G3 non guarda i controlli; seam=none; no_claim=bresp vera della F2

## Critical Paths
- M2 un giro × 10.000 campioni con i controlli esatti (banco, poi F2)
  Value: protects=L_w = M2 − M1 giusto; fails_when=una qualunque delle tre difese manca; why_new=giro 2 N1, N6; seam=none; no_claim=numeri veri della F2
- conto a 8 FPGA nei due modi, con scrittore lento ≠ lettore carico
  Value: protects=formula PCIM e formula host con W_j / B_w; fails_when=si torna a max_i [M5 + R_i/B_mmio]; why_new=giro 2 N4; seam=none; no_claim=k e Δ_s (STIMATI)

## Tests to Retire
- none

## Pending Decisions
- none
```

## Suppressed findings

- (confidence 4/10) `setpci -s <DBDF> 4.w=6` scrive tutta la parola COMMAND (anche il bit 10, INTx disable); se il
  driver XDMA è già legato e usa MSI-X il cambio è innocuo nella pratica. Forma più pulita: `COMMAND=0x0006:0x0006`
  (solo i due bit). Non provato sulla F2.
- (confidence 4/10) "contatori della shell prima e dopo ogni misura" (r. 86): se "misura" vuol dire ogni campione,
  700.000 chiamate a `fpga-describe-local-image` non stanno nei 20 min; per gruppo (circa 300 gruppi) sì. Il tempo di
  una chiamata non si sa da qui. Da scrivere: "per gruppo".
- (confidence 4/10) Se M9 trova due nodi NUMA (r. 89-90), per mettere la pagina grande sull'altro nodo serve una
  politica di memoria (`numactl --membind` o `set_mempolicy`): il ripiego senza `numactl` non lo copre. Atteso un
  solo nodo, quindi basso.
- (confidence 4/10) Il tempo `a` della taratura (6 cicli nel banco) non comprende la `axi_register_slice` di
  `cl_pcim_mstr.sv` r. 89 (non è nel banco): sulla F2 sottrarre `a` lascia dentro 1-2 cicli in più (4-8 ns).
  Trascurabile rispetto a una latenza PCIe, non misurato.

### Appendice D. Uscita di `gstack-plan-reality check --phase eng` su questo rapporto

Primo controllo: `verdict=repair` (riga numbers con un solo riferimento per più numeri). Riparato una volta
(un riferimento per ogni numero; surface-check con una riga del repository). Secondo controllo:

```
PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=3 verdict=complete
RECEIPT_UNVERIFIABLE: surface-check c067141 no root repository has this commit (shallow or another repository)
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), automatico dopo la eng review | Independent 2nd opinion | 0 (giro 1: 0) | unavailable | Codex non installato; nessuno strumento Agent per il ripiego; non persistito |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (giro 1 e questo; tutti e due non persistiti) | ISSUES OPEN | 8 issues, 4 critical gaps (giro 2) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, fase plan-review, unavailable (non installato), nessun ripiego completato: nessuna
  copertura esterna in questo giro. Per `CLAUDE.md` il giro resta aperto finché un'altra istanza di Claude non
  rivede il piano con solo i file e la domanda. `gstack-review-read` non eseguito (chiama `gstack-slug`, che può
  scrivere stato): voci precedenti non lette; il giro 1 non era persistito.
- **VERDICT:** nessuna revisione CLEAR; eng review required (3 ALTI e 2 MEDI aperti come lavoro da fare, tutti con
  rimedio accettato da Claude, da rivedere). PERSISTED: no. PERSIST: `gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-21T13:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":4,"issues_found":8,"mode":"FULL_REVIEW","commit":"7a7fb637"}'`

NO UNRESOLVED DECISIONS

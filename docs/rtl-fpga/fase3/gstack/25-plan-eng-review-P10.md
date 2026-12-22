# gstack plan-eng-review del piano P10 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`, ramo `claude/agenti`, commit `a4e5cffc`
(sha256 del file `ea740307cc8eb4f7…`). Revisore: istanza Claude lanciata dal coordinatore, che ha ricevuto solo i file e
la domanda. Nessun comando verso AWS, nessuna spesa. Prove fatte in `/tmp/gstack-p10-piano/`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato leggendo il kit AWS al commit `c0671419`** (`/home/claude/ext/aws-fpga-hdk`) e i file del repo:
- i comandi e le opzioni del piano esistono: `create_new_cl.py --new_cl_name`, `aws_build_dcp_from_cl.py -c -m xdma_shell -f -p -o -r -t --no-encrypt`, il bersaglio `make fnx_cl_f2_base_test`;
- `clk_main_a0` a 250 MHz con la ricetta predefinita A1 (`aws_gen_clk_constraints.tcl:33-35`, periodo 4 ns);
- le funzioni del banco AWS citate nel §5 (`sh_dpi_tasks.svh`, `common_base_test.svh`, `sh_bfm.sv`);
- il motore DMA di `sh_bfm` spezza ai confini di 4 KB (`sh_bfm.sv:1863-1876`);
- il nome dei DCP della build, i rapporti che la build scrive e la zona della CL (`pblock_CL`).

**MISURATO qui (gratis):**
- `create_new_cl.py` vero, `generate_sim_file_list.py` vero con i nostri file e `make -n fnx_cl_f2_base_test` vero vanno su una copia del clone di prova `/tmp/p10/af`;
- `timeout` uccide anche il Vivado figlio di `aws_build_dcp_from_cl.py`: prova con `python3 subprocess.run(shell=True)`, figlio terminato;
- Yosys 0.72 su `fnx_macchina` 2 × 2 (core più rete): 22.055 LUT, 1.882 FF, 80 BRAM36.

**Riportato da fonti pubbliche:**
- limite degli allarmi CloudWatch: un giorno per periodi sotto un'ora (AWS, PutMetricAlarm);
- diritti della cifratura di Vivado (AMD UG1118).

**NON verificato:**
- XSIM e Vivado veri, perché qui non ci sono;
- spazio libero sul disco dell'immagine;
- memoria e posti di licenza con due Vivado insieme;
- valore predefinito di `xilinx_schematic_visibility`;
- BRAM disponibili dentro `pblock_CL`.

Sono nei punti aperti.

## Skill ed esito

- Skill: gstack `plan-eng-review`, eseguita per intero: preambolo, Scope Challenge con righe di realtà, sezioni 1-4,
  voce esterna, uscite e registro.
- Voce esterna: **non c'è stata**. Codex non è installato (`CODEX_MODE: not_installed`). La riserva nativa della skill
  chiede l'Agent con tipo `Plan`, che in questa sessione di revisore non esiste. Esito della skill:
  `OUTSIDE_VOICE_UNAVAILABLE`, registrato. La seconda opinione indipendente la deve lanciare il coordinatore.
- Decisioni dentro la skill (domanda sulla complessità, rimedi): prese da Claude, **da rivedere** (registro in fondo).
- **Esito: PULITO** (0 critici, 0 alti; 3 medi, 3 bassi).

## Rilievi

### 1. MEDIO: con il timing non chiuso il DCP finale ha un altro nome

- Dove: piano §3 (riga di `rapporti.tcl`), §4 passo 6 e §6.2.
- Prova:
  - la build di AWS scrive `${CL}.${TAG}.post_route.VIOLATED.dcp` quando c'è slack negativo, altrimenti `.post_route.dcp` (`hdk/cl/examples/CL_TEMPLATE/build/scripts/build_level_1_cl.tcl:139-144`);
  - lo conferma `hdk/README.md` (avviso "the post-route DCP file name will be marked with `.VIOLATED`").
- Perché conta: non reggere 250 MHz è un esito atteso (§7, "Non regge 250 MHz") ed è la domanda principale della corsa.
  Se `rapporti.tcl` apre solo `*.post_route.dcp`, proprio in quel caso mancano `FNX|tempi` e `FNX|percorso` di post_route.
- Correzione:
  - `rapporti.tcl` apre il file che c'è dei due e scrive quale ha aperto;
  - `test_macchina.sh` ha un caso con il Vivado finto che scrive solo `.VIOLATED.dcp`.

### 2. MEDIO: il "quanto manca" non si legge da post_synth

- Dove: piano r. 25 ("lo dice la sintesi") e §7 ("la riga `FNX|util` di post_synth dice quanto manca").
- Prova:
  - la sintesi della CL è fuori contesto (`synth_CL_TEMPLATE.tcl`: `synth_design -mode out_of_context`). I suoi rapporti contano sui totali del chip: nella prova licenza la riga è `CLB LUTs | 36 | … | 1303680` (`lab/rtl-fpga/vivado-licenza/risultati/righe-fnx.txt`);
  - la zona della CL è `pblock_CL` (`hdk/common/shell_stable/build/constraints/xdma_shell_level_1_fp_cl.xdc:28-52`): solo una parte del chip;
  - quel vincolo si legge solo dopo il collegamento con la shell (`build_level_1_cl.tcl:51`), quindi c'è in post_opt (`build_level_1_cl.tcl:77`) e non in post_synth né in post_link (`:40`).
- Perché conta: la scelta fra B (4 × 8) e C (URAM) del §7 dipende da quanto manca nella zona della CL, non nel chip.
  Il rapporto per zona serve anche se il piazzamento fallisce, e post_opt si scrive prima del piazzamento.
- Correzione: `rapporti.tcl` scrive anche `report_utilization -pblocks pblock_CL` su post_opt (riga `FNX|util_cl`). Il testo di r. 25 e §7 va cambiato di conseguenza.

### 3. MEDIO: le prove gratis fingono strumenti del kit che qui girano veri

- Dove: piano §6.2 ("finti `vivado`, `make`, `git` e `create_new_cl.py`").
- Prova, eseguita su una copia di `/tmp/p10/af`:
  - `python3 hdk/cl/examples/create_new_cl.py --new_cl_name fnx_cl_f2` crea `design/fnx_cl_f2.sv`, `verif/tests/fnx_cl_f2_base_test.sv` e il bersaglio `fnx_cl_f2_base_test` in `Makefile.tests`;
  - `generate_sim_file_list.py` vero, con i nostri 7 file in `design/`, scrive in `top.xsim.f` i 6 file `.sv`/`.v` giusti;
  - `make -n fnx_cl_f2_base_test`, con le variabili HDK impostate a mano, gira fino a `copy_xsim_ini`.
- Cosa i finti non vedono, e il kit invece controlla:
  - il modulo del test si deve chiamare `fnx_cl_f2_base_test`, come il file: `Makefile.header.inc` (`TEST_NAME = $(CL_DIR)/verif/tests/$(TEST).sv`) e `Makefile.xsim.inc` (`xelab … xil_defaultlib.$(TEST)`). Il §3 lo chiama `kit/fnx_kit_test.sv`;
  - `CL_DIR` deve stare dentro la cartella corrente: `Makefile.header.inc`, e `aws_build_dcp_from_cl.py` ("$CL_DIR path is not in current build dir");
  - `hdk_setup.sh` va eseguito con `source` dalla radice del clone: `set_common_env_vars.sh` usa `git rev-parse --show-toplevel`, e `hdk_setup.sh` usa `git submodule` e `git -C hdk/common/ip` relativi alla cartella corrente.
- Correzione: in `test_macchina.sh` restano finti solo i programmi Xilinx (`vivado`, `xsc`, `xvlog`, `xelab`, `xsim`) e la rete. `create_new_cl.py`, `generate_sim_file_list.py`, `make` e `hdk_setup.sh -s` (senza scaricare) girano veri sul clone di prova.

### 4. BASSO: due numeri diversi per la LUT come memoria

- Dove: piano r. 21 e r. 24.
- Prova:
  - r. 21 dice "2.990 LUT come memoria"; `lab/rtl-fpga/fase3/aws/risultati/stima-yosys.txt` dice "LUT memoria 3045";
  - il conto: 368 RAM64M8 × 8 + 7 RAM32M16 × 8 + 45 SRL16E = 3.045. La r. 24 usa già 3.045.
- Correzione: 3.045 anche in r. 21.

### 5. BASSO: la stima Yosys conta solo i core, non la rete

- Dove: piano r. 22.
- Prova (`/tmp/gstack-p10-piano/ys/m.stat`, stesso Yosys e stesse opzioni di `stima_yosys.sh`, `fnx_macchina` con NX = NY = 2):
  - LUT di logica 9.875 + LUT come memoria 12.180 = 22.055, cioè 5.514 a core contro i 5.333 del core da solo (+3,4%);
  - FF 470 a core contro 356 (+32%);
  - BRAM uguali (20 a core).
- Effetto: 64 × 5.514 = 352.896 LUT, il 27,1% di 1.303.680, contro il 26,2% del piano. La conclusione resta.
- Limite: i ponti di `fnx_cl.sv` non sono contati, perché Yosys non legge `fnx_cl.sv:118` (`function automatic logic`).
- Correzione: scrivere "circa 353.000 con la rete" oppure dire che la rete non è contata.

### 6. BASSO: il "caso tipico" è più stretto della somma dei tempi attesi

- Dove: piano §4, righe "Tempo atteso" e "Costo".
- Prova (somma della colonna "Tempo atteso", passi 0-6):
  - minimo: 1 + 1 + 5 + 1 + 30 + 300 + 10 = 348 min (5,8 h);
  - massimo: 5 + 1 + 15 + 1 + 120 + 660 + 20 = 822 min (13,7 h);
  - il piano scrive "8-12 h, 7,3-10,9 €"; al massimo atteso il conto è 13,7 × 0,91 = 12,5 €, più l'attesa di `raccogli.sh`.
- Il tetto è giusto: 1.027 + 15 = 1.042 ≤ 1.080 min, e 18,08 h × 0,91 = 16,5 €.
- Correzione: caso tipico 6-14 h, 5,3-12,5 €, oppure dire da dove vengono 8-12 h.

### Conteggio per voto

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 3 | 3 |

**Esito: PULITO** (zero critici, zero alti). I medi e i bassi vanno corretti, oppure scritti con il motivo, e la
correzione ripassa da un revisore nuovo (regola del progetto).

## Punti confermati (con la prova)

- **Comandi e opzioni.**
  - `-c` deve essere uguale al nome della cartella di `CL_DIR`;
  - `-m xdma_shell` è nell'elenco `SUPPORTED_SHELLS`;
  - la build gira in primo piano (`subprocess.run(..., check=True)`), quindi il tempo massimo del passo 5 ha senso.
- **`create_new_cl.py`** rinomina file e testi `CL_TEMPLATE` → `fnx_cl_f2` (provato).
- **Sintesi e cifratura.** Leggono tutti i `.sv` e `.v` di `design/` (`encrypt.tcl`: glob `*.{v,sv,vh,svh,inc}`; `synth_CL_TEMPLATE.tcl`: `read_verilog -sv [glob …/*.{s,}v]`), quindi `rf_diviso_rete256_lutram.v` entra. Il top deve chiamarsi come la CL (`-top ${CL}`), e `fnx_cl_f2.sv` ha `module fnx_cl_f2`.
- **Simulazione.** `fpga.sv` crea la CL con `` `CL_NAME CL(.*) `` con i parametri predefiniti (8 × 8). `top.xsim.f` del modello definisce `CL_NAME` e dopo la copia diventa `fnx_cl_f2`.
- **Clock.** `clk_main_a0` è a 250 MHz sia nella build (A1, 4 ns) sia in `sh_bfm.power_up` (2 ns di mezzo periodo con ogni ricetta).
- **DMA di `sh_bfm`.**
  - Spezza a 4 KB.
  - Va in `$fatal` con un indirizzo CL non allineato a 64 B (`sh_bfm.sv:1849`, `:2007`). La traccia del §5 non lo tocca: le chiamate XDMA dell'host partono da `A_CORE(c, sp, 0)` a passi di 8 KB (`host/fnx_host.c:67-84`, `fnx_cl_mappa.h:49`).
- **Esito del test.** `report_pass_fail_status()` esiste (`common_base_test.svh:44`) e include il controllo di protocollo AXI (`tb.chk_prot_err_stat()`).
- **`+timeout=1ms` di `Makefile.common.inc`** non ferma il test: la macro `anp_base_test_timeout` non è usata da nessuna parte (ricerca nel kit).
- **Taglia del test.**
  - Memoria: 64 × 16.384 × 8 B = 8 MiB. Registri: 64 × 2.048 × 8 B = 1 MiB.
  - 18 MiB / 64 B = 294.912 battute; × 8-10 cicli = 2,4-2,9 milioni ("circa 2,5 milioni").
- **Tetto e allarme.**
  - 1.080 / 5 = 216 periodi × 300 s = 64.800 s ≤ 86.400 s, il limite AWS per periodi sotto un'ora.
  - 0,91 €/h = 0,8064 $ / 1,0855 × 1,22 (`PIANO-v3.md` r. 67).
- **"Le 2 h di attesa non superano il tetto".** Vale anche se il secondo `shutdown -h +120` sposta lo spegnimento programmato, perché `poweroff -f` dopo TETTO_MIN e l'allarme esterno restano (`fase3a/aws/sulla_macchina.sh:13-14`, `lancia.sh:104-107`).
- **Memoria della macchina.** La m7i.4xlarge ha 64 GiB, sopra i 32 GiB che AWS consiglia (`User_Guide_AWS_EC2_FPGA_Development_Kit.md:228`).
- **`timeout`** ferma anche Vivado (provato sopra).

## Punti aperti (non provati; da guardare, non contati nei voti)

1. **"Fatto" del DMA nel banco AWS.** `sh_bfm` dà il DMA verso la CL per finito quando la CL prende l'ultimo dato, senza aspettare la risposta B (`sh_bfm.sv:703-705`). La CL finisce circa 9 cicli dopo (`fnx_cl.sv`, stati `P_WCORSIE` → `P_BRESP`). Un avvio arrivato in quella finestra si rifiuta (`CLE_AVVIO`) e darebbe una differenza falsa. Prima dell'avvio l'host fa una lettura OCL (`fnxh_avvia`), che probabilmente basta: da controllare con `test_kit.sh` usando nel `tb` finto la stessa regola di "fatto".
2. **Cifratura.** La chiave di AWS mette `xilinx_configuration_visible = "false"` e non dice niente di `xilinx_schematic_visibility`. Secondo UG1118, con quel diritto a `false` nomi e percorsi escono come `<hidden>`, ma il valore predefinito non è scritto. In questa corsa non si fa l'AFI e il tarball si perde, quindi `--no-encrypt` (opzione della build) toglie il dubbio sui nomi del percorso peggiore senza costi.
3. **Disco.** 120 GB è la misura dell'immagine (3a); lo spazio libero non è mai stato misurato. Proposta: una riga `FNX|disco` con `df` all'inizio e dopo la build. Se lo spazio è poco, `VolumeSize` è già controllato da `lancia.sh` (≤ 300 GB).
4. **Due Vivado insieme** (rapporti su post_synth mentre la build va): memoria e posti della licenza non noti. Inoltre post_synth "appena esiste" può essere letto a metà scrittura. È più sicuro aspettare la riga `Start linking customer design` del log (`build_level_1_cl.tcl:27`), che esce dopo la scrittura di post_synth (`synth_cl_footer.tcl:25`).
5. **Licenza.** Il modello provato (`vivado-licenza/sulla_macchina.sh:29`) lancia Vivado con `bash -lc`. Conviene tenerlo anche per `hdk_setup.sh`, `make` e la build.
6. **BRAM nella zona della CL.** 1.280 BRAM sono il 63% del chip. Contando le regioni di clock di `pblock_CL` (69 di 96, circa il 72%) e supponendo BRAM uniformi, sarebbero circa 1.450, quindi circa l'88% della zona (STIMATO). Lo dirà il rilievo 2.
7. Velocità di XSIM e durata della compilazione delle IP (`compile_cl_ips.py` compila tutte le IP di `cl_ip`): non note, come dice il piano.

---

## Esecuzione della skill (dettaglio)

### Scope gate
Bersaglio indicato dal chiamante con il percorso: eccezione 2 (bersaglio nominato dall'utente), opzione B (piano).

### Preambolo e contesto
- `gstack-skill-start`: `SESSION_KIND: interactive` (sessione lanciata da un agente: le domande le decide Claude, come chiede il chiamante).
- Brain context: nessun riassunto. Aside: `NEEDS_ASIDE`; ricerche fatte con WebSearch/WebFetch.
- Design doc: nessuno; piano CEO: nessuno. Offerta di `/office-hours`: saltata, decisa da Claude, da rivedere: è un piano tecnico dentro un lavoro già approvato (PIANO-v4 fase 3).
- Learnings: 8 caricati. Applicati:
  - "Prior learning applied: [p9-avvio-solo-tre-condizioni] (confidence 9/10, from 2026-12-22)", per il punto aperto 1;
  - "Prior learning applied: [p9-durante-battute-allineamento] (confidence 9/10, from 2026-12-22)", per l'allineamento del DMA.

### Step 0: Scope Challenge
A. Valutazione:
- **Cosa c'è già.** I modelli della 3a (lancia, raccogli, tetto, sulla_macchina, test) e della prova licenza; il kit AWS (create_new_cl, Makefile, build); il banco di P9 (`rtl_cl.Macchina`, `piattaforma_cl.cpp`). Il piano li riusa.
- **Minimo.** Una macchina sola e due comandi (§2) sono già la forma più piccola. Simulazione e build in parallelo farebbero risparmiare 30-120 min, ma porterebbero due grossi carichi insieme sui 64 GiB (punto aperto 4): non proposto.
- **Complessità.** 13 file proposti (tetto, lancia, raccogli, sulla_macchina, rapporti.tcl, 3 file `kit/` più la traccia, stima_yosys già fatto, 3 test), quindi la soglia di 8 file scatta.
  - Domanda `plan-eng-review-structure`: "Original arrangement" (13 file) contro "Smaller arrangement" (unire `test_kit.sh` a `test_macchina.sh`: 12 file).
  - **Decisione di Claude, da rivedere: Original arrangement.** I test provano cose diverse: script della macchina contro traccia e test SV. I modelli della 3a restano copiati e non toccati, come chiede il piano.
  - Tagli di funzioni: nessuno proposto.
  - Rimedi in sospeso: R1-R6, decisi qui sotto.
- **Ricerca.** C'è un precedente nel repo (3a, licenza). Fatte ricerche solo su punti nuovi: limite CloudWatch, diritti della cifratura, `shutdown`.
- **TODOS.md:** non esiste.
- **Completezza:** vedi Test review.
- **Distribuzione:** i file arrivano alla macchina da `raw.githubusercontent.com` al commit, con sha256 (repo pubblico dal 15/12).

Righe di realtà:
- REALITY: premise-table finding 31 affermazioni controllate, 2 sbagliate (rilievi 4, 6), 1 imprecisa (rilievo 2), unverified=6 (XSIM, durata build, 250 MHz, LFS sulla macchina, disco, BRAM della zona) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:21
- REALITY: already-done pass nessun commit dopo a4e5cffc tocca lab/rtl-fpga/fase3/aws (git log); `kit/` non esiste ancora lab/rtl-fpga/fase3/aws
- REALITY: surface-check pass comandi del piano (create_new_cl.py --new_cl_name, aws_build_dcp_from_cl.py -c -m -f, make fnx_cl_f2_base_test) presenti nel kit al commit c0671419 e provati veri qui su /tmp/p10/af docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:88
- REALITY: binding-decisions pass il piano rispetta il tetto di Mirco (5 sintesi, circa 75 €; questa corsa al più 16,5 €) e la regola "non lancio niente su AWS" docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:3
- REALITY: numbers finding 341.312 LUT [measured: lab/rtl-fpga/fase3/aws/risultati/stima-yosys.txt:21] giusto; 2.990 sbagliato docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:21; tetto 1.027 min giusto docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:93; caso tipico 8-12 h sbagliato [estimated] docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:103
- REALITY: deferred-asks pass la richiesta (comando per CloudShell, simulazione poi sintesi, tetto di 5 sintesi) è coperta; AFI dichiarata fuori, con sì a parte docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:196
- REALITY: pr-count pass nessuna PR (si lavora su claude/agenti, nessun .gstack/ship-policy.json) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:56

Esito dello Scope Challenge: **scope accepted as-is**.

### 1. Architecture review
- [INFORMATIONAL] (confidence: 9/10) build_level_1_cl.tcl:139-144 — rilievo 1 (DCP `.VIOLATED`).
- [INFORMATIONAL] (confidence: 9/10) xdma_shell_level_1_fp_cl.xdc:28 — rilievo 2 (util della zona CL su post_opt).
- Confini e flusso: CloudShell → user-data → la macchina scarica i file con sha256 → kit AWS → righe `FNX|` sulla console → `raccogli.sh`. I freni sono indipendenti: `shutdown`, `poweroff -f` e l'allarme esterno.
- Sicurezza: niente chiavi né bucket; il repo è pubblico e i file si controllano con sha256. Nessun danno concreto nuovo.
- Design-twice: il piano non crea un modulo con un'interfaccia usata da altro codice (sono script di una corsa). Non si applica.
- Guasto realistico per percorso nuovo: build con timing non chiuso (rilievo 1); disco pieno (aperto 3).

Dispositions: R1 accepted (deciso da Claude, da rivedere), R2 accepted (idem).

```
CloudShell: lancia.sh ──run-instances──▶ m7i.4xlarge (user-data = sulla_macchina.sh)
   │                                         │ 0 freni: shutdown +TETTO, poweroff -f, FNX|INIZIO
   │ allarme CPU≥0 × 216 periodi            │ 1 file al commit (sha256)
   │                                         │ 2 clone aws-fpga + source hdk_setup.sh (S3, LFS)
   │                                         │ 3 create_new_cl.py + nostri file in design/ + test
   │                                         │ 4 make fnx_cl_f2_base_test (XSIM) ── errore? ──┐
   │                                         │ 5 aws_build_dcp_from_cl.py (timeout 780 min) ◀─┘ (parte comunque)
   │                                         │    post_synth ─▶ rapporti.tcl (parallelo)
   │                                         │    post_opt   ─▶ [R2] util pblock_CL
   │                                         │    post_route.dcp | post_route.VIOLATED.dcp ─▶ [R1] rapporti.tcl
   │                                         │ 7 FNX|FINE|righe=|errori= ; shutdown +120
CloudShell: raccogli.sh ◀──get-console-output── console (righe FNX)
```

### 2. Code quality review
- [INFORMATIONAL] (confidence: 9/10) P10-kit-sintesi-piano.md:21 — rilievo 4 (2.990 contro 3.045).
- [INFORMATIONAL] (confidence: 8/10) P10-kit-sintesi-piano.md:22 — rilievo 5 (rete non contata).
- [INFORMATIONAL] (confidence: 9/10) P10-kit-sintesi-piano.md:65 — nome del test (`kit/fnx_kit_test.sv` contro `fnx_cl_f2_base_test`), dentro il rilievo 3.
- Codice in comune: lancia/raccogli/tetto sono copie della 3a con cambi dichiarati. Il piano sceglie di non toccare i modelli, e la scelta è giusta: la 3a è chiusa e provata. Nessuna estrazione proposta.

Dispositions: R4, R5 accepted (deciso da Claude, da rivedere).

### 3. Test review
Framework: script bash con finti (3a); Verilator per il banco. CLAUDE.md non ha una sezione Testing.

```
CODE PATHS (proposti)                                   FLUSSI (Mirco in CloudShell)
[+] lancia.sh                                           [+] comando 1
  ├── [★★★ 3a] zone, quota, allarme, avvio mancato        ├── [★★★ 3a] nessuna zona → esce senza spendere
  ├── [GAP→piano §6.1] tetto oltre 1 giorno               └── [★★★ 3a] prova non partita → termina
  └── [GAP→piano §6.1] user-data < 16 KB                [+] comando 2
[+] sulla_macchina.sh                                     ├── [★★★ 3a] non finita → "rilancia"
  ├── [GAP→§6.2] sim fallisce → build parte               └── [★★★ 3a] console troncata → CONTROLLO
  ├── [GAP→§6.2] post_synth letto durante la build
  ├── [GAP R1] post_route.VIOLATED.dcp
  ├── [GAP R2] util pblock_CL su post_opt
  ├── [GAP R3] create_new_cl / file list / make veri
  └── [GAP→§6.2] timeout 780 min → restano le righe post_synth
[+] kit/ (traccia + test SV)
  ├── [GAP→§6.3] traccia con altro seme → uguale
  ├── [GAP→§6.3] valore cambiato → FAIL
  └── [GAP aperto 1] "fatto" del DMA all'ultimo dato
COVERAGE (proposta): tutti i percorsi hanno una prova nel piano o in R1-R3
```

Il piano copre già la maggior parte dei percorsi (§6). Mancanti: R1, R2, R3 (con le schede di valore nel Test Plan
Artifact). Il Test Plan Artifact è salvato in
`/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261222-123743.md`.

Dispositions: R3 accepted (deciso da Claude, da rivedere).

### 4. Performance review
- Velocità di XSIM non nota; il piano scrive una riga ogni 5% (va bene).
- La memoria host di `sh_bfm` è un array associativo da 32 bit (`tb.sv:28`): 18 MiB fanno circa 4,7 milioni di voci, una scala ragionevole.
- [INFORMATIONAL] (confidence: 8/10) P10-kit-sintesi-piano.md:103 — rilievo 6 (caso tipico).

Dispositions: R6 accepted (deciso da Claude, da rivedere).

### Voce esterna
"Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`."
Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`) e riserva nativa non avviabile (Plan
agent type not offered: in questa sessione non c'è il tool Agent). Fix: farla lanciare dal coordinatore con un'istanza
Claude nuova. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)

### NOT in scope
- AFI e bucket S3: fuori, con un sì a parte (piano §7).
- Simulazione e build in parallelo: possibile risparmio di 30-120 min, non proposto per la memoria (aperto 4).

### What already exists
Modelli `fase3a/aws/*`, `vivado-licenza/*`, kit AWS (`create_new_cl.py`, `Makefile*`, `aws_build_dcp_from_cl.py`),
banco P9. Il piano li riusa. R3 chiede di usare veri anche nelle prove gli strumenti del kit che girano gratis.

### Failure modes
| Percorso | Guasto realistico | Prova / gestione | L'utente lo vede? |
| --- | --- | --- | --- |
| build | timing non chiuso, DCP `.VIOLATED` | R1 | sì, dopo R1 (prima: righe mancanti, ma `FNX|ERRORE|<passo>` esce) |
| build | disco pieno | `FNX|ERRORE|<passo>` con le ultime righe del log (§6) | sì |
| sim | XSIM non compila | `FNX|ERRORE`, la build parte comunque | sì |
| rapporti | DCP letto a metà | aperto 4 | sì (errore Vivado in FNX) |
Critical gaps (nessuna prova, nessuna gestione e silenzioso): 0.

### Worktree parallelization strategy
Sequential implementation, no parallelization opportunity.

## Implementation Tasks
Synthesized from this review's findings. Each task derives from a specific
finding above. Run with Claude Code or Codex; checkbox as you ship.

- [ ] **T1 (P2, human: ~1h / CC: ~10min)** — rapporti.tcl — aprire post_route.dcp o post_route.VIOLATED.dcp
  - Surfaced by: Architecture — rilievo 1, build_level_1_cl.tcl:139-144
  - Files: lab/rtl-fpga/fase3/aws/rapporti.tcl, test_macchina.sh
  - Verify: caso del Vivado finto che scrive solo `.VIOLATED.dcp`
- [ ] **T2 (P2, human: ~1h / CC: ~10min)** — rapporti.tcl — util di pblock_CL su post_opt
  - Surfaced by: Architecture — rilievo 2, xdma_shell_level_1_fp_cl.xdc:28
  - Files: lab/rtl-fpga/fase3/aws/rapporti.tcl, P10-kit-sintesi-piano.md r. 25 e §7
  - Verify: riga `FNX|util_cl` nel test finto
- [ ] **T3 (P2, human: ~3h / CC: ~30min)** — test_macchina.sh — strumenti del kit veri, finti solo i programmi Xilinx
  - Surfaced by: Test review — rilievo 3
  - Files: lab/rtl-fpga/fase3/aws/test_macchina.sh
  - Verify: `create_new_cl.py`, `generate_sim_file_list.py`, `make -n` e `hdk_setup.sh -s` veri sul clone di prova
- [ ] **T4 (P3, human: ~10min / CC: ~2min)** — piano — 3.045, rete nella stima, caso tipico
  - Surfaced by: Code quality / Performance — rilievi 4, 5, 6
  - Files: docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md
  - Verify: rilettura

Artefatto JSONL: **not persisted** (il chiamante vieta di scrivere nel repo oltre a questo rapporto; `.gstack/tmp` è
nel repo). I quattro compiti sopra sono la lista completa. Le liste precedenti del ramo (`gstack-tasks prior`, T6-T9 di
P9) non riguardano questo piano: restano come sono.

### Unresolved decisions
Nessuna senza risposta: R1-R6 decise da Claude come chiede il chiamante, **da rivedere**.

### Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=6 verdict=complete`), 6 unverified premises
- Architecture Review: 2 issues found
- Code Quality Review: 2 issues found
- Test Review: diagram produced, 1 gaps identified (R3; R1 e R2 contati in Architecture)
- Performance Review: 1 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not_installed; riserva nativa senza tool Agent)
- Parallelization: 1 lanes, 0 parallel / 1 sequential
- Lake Score: N/A (Y=0)

## Decision ledger

### R1: nome del DCP post_route
Finding: 1, MEDIO, confidence 9/10, build_level_1_cl.tcl:139-144, revisore Claude
Plan baseline: proposta originale "post_route" (§3, §4 passo 6)
Runtime evidence: la build scrive `.post_route.VIOLATED.dcp` se lo slack è negativo (letto nel kit)
Comparison grid: | R1 | attuale: solo post_route | A: tutti e due i nomi più il test finto | B: niente |
Question D1: Rapporti anche con il timing non chiuso? Recommendation: A, perché è il caso principale della corsa.
Header: DCP VIOLATED
Options:
A) Tutti e due i nomi — rapporti.tcl apre quello che c'è; test finto con `.VIOLATED`
B) Lascia così — rischio di perdere le righe di post_route
State: approved
Actual answer: A, deciso da Claude, da rivedere
Accepted scope: T1
History: nessuna

### R2: util della zona della CL
Finding: 2, MEDIO, confidence 9/10, xdma_shell_level_1_fp_cl.xdc:28, revisore Claude
Plan baseline: "la riga FNX|util di post_synth dice quanto manca"
Runtime evidence: post_synth fuori contesto con i totali del chip; pblock letto a build_level_1_cl.tcl:51
Comparison grid: | R2 | attuale: post_synth | A: più pblock_CL su post_opt | B: niente |
Question D2: Dove si legge quanto manca? Recommendation: A.
Header: Util zona CL
Options:
A) pblock su post_opt — `report_utilization -pblocks pblock_CL`
B) Lascia così — numeri del chip intero
State: approved
Actual answer: A, deciso da Claude, da rivedere
Accepted scope: T2
History: nessuna

### R3: strumenti del kit veri nelle prove gratis
Finding: 3, MEDIO, confidence 9/10, piano §6.2, revisore Claude
Plan baseline: finti `make`, `git`, `create_new_cl.py`
Runtime evidence: veri provati qui (create_new_cl.py, generate_sim_file_list.py, make -n)
Comparison grid: | R3 | attuale: finti | A: veri (finti solo i programmi Xilinx) | B: finti |
Question D3: Prove con il kit vero? Recommendation: A, costa poco e prende errori di nomi e cartelle.
Header: Kit vero nei test
Options:
A) Kit vero — finti solo vivado/xsc/xvlog/xelab/xsim
B) Lascia finti — meno copertura
State: approved
Actual answer: A, deciso da Claude, da rivedere
Accepted scope: T3
History: nessuna

### R4-R6: correzioni del testo (rilievi 4, 5, 6)
Finding: 4, 5, 6, BASSO, revisore Claude
Plan baseline: testo del piano
Runtime evidence: conti sopra
Comparison grid: | R4-R6 | attuale: testo | A: correggere | B: lasciare |
Question D4: Correggere i tre numeri? Recommendation: A.
Header: Numeri del piano
Options:
A) Correggere — T4
B) Lasciare — con motivo scritto
State: approved
Actual answer: A, deciso da Claude, da rivedere
Accepted scope: T4
History: nessuna

Approval readiness: PASS (R1 D1, R2 D2, R3 D3, R4-R6 D4: decisioni di Claude autorizzate dal chiamante, da rivedere)

## Suppressed findings
- (confidence 4/10) cifratura e nomi `<hidden>`: punto aperto 2.
- (confidence 4/10) "fatto" del DMA di `sh_bfm` contro il CLE_AVVIO: punto aperto 1.

## Appendice: copia del piano revisionato (senza modifiche, commit a4e5cffc)

````markdown
# Fase 3, P10: comandi AWS per la simulazione con il kit e la prima sintesi (piano, 22/12/2026)

Richiesta: coordinatore, 22/12 12:06 UTC, con i messaggi di Mirco del 22/12 10:30 ("Tu il sì alla spesa ce l'hai
sempre"; "Va benissimo, domani quando sei pronto mi mandi il comando e io lo mando", sul tetto di 5 sintesi, circa
75 €). Lavoro di `PIANO-v4.md` fase 3, righe "Simulazione della CL con il kit AWS" e "30 sintesi": qui solo la prima.
Io preparo e provo i comandi; **non lancio niente su AWS**: li incolla Mirco in CloudShell, come per la 3a.

## Cosa ha verificato / cosa NON ha verificato

- Verificato leggendo il kit AWS al commit `c0671419` (lo stesso di P9, clone in `/home/claude/ext/aws-fpga-hdk`):
  - il flusso della simulazione (`verif/scripts/Makefile`, `Makefile.common.inc`, `Makefile.xsim.inc`, `sh_dpi_tasks.svh`);
  - il flusso della build (`aws_build_dcp_from_cl.py`, `build_all.tcl`, `build_level_1_cl.tcl`, `synth_CL_TEMPLATE.tcl`,
    `encrypt.tcl`, `create_new_cl.py`);
  - cosa scarica `hdk_setup.sh` (file della shell da S3, IP da `aws/aws-fpga-resources` con git LFS).
- MISURATO qui, gratis (`/tmp/p10/prova_git.log`):
  - il clone di `aws-fpga` al commit e il sottomodulo delle IP vanno;
  - la punta del ramo `Vivado_2025.2-hdk/common/ip` oggi è `6d32be97`, lo stesso commit fissato nel sottomodulo;
  - i file LFS sono 1.631. Qui non si scaricano (il proxy di questa macchina blocca quel repo); sulla macchina AWS sì,
    perché è pubblico (non provato, lo dice la riga `FNX|kit`).
- STIMATO con Yosys 0.72 (`lab/rtl-fpga/fase3/aws/stima_yosys.sh`, non Vivado):
  - un core = circa 2.300 LUT di logica, 2.990 LUT come memoria, 356 FF, 20 BRAM da 36 Kb, 1 DSP;
  - 64 core = circa 341.000 LUT (26% dei 1.303.680 della VU47P) e 1.280 BRAM (63% di 2.016). I totali della VU47P sono
    RIPORTATI: 1.304K LUT, 2.016 BRAM e 960 URAM (AMD DS978, citato in `provider/CONFRONTO-PROVIDER-FPGA.md`). Il conto è
    in `risultati/stima-yosys.txt`, rifatto a mano: (2.288 + 3.045) × 64 = 341.312;
  - quindi 8 × 8 dovrebbe stare nella CL. La parte della VU47P presa dalla shell non è contata: lo dice la sintesi.
- NON verificato, e non si può gratis:
  - che XSIM compili il nostro RTL e il test;
  - quanto va veloce XSIM su 64 core;
  - quanto dura la build di Vivado;
  - se la CL sta in 250 MHz.
  Lo dicono le righe `FNX|` della corsa.

## 1. Perché a pagamento

XSIM, Vivado e la licenza per la VU47P ci sono solo sulla FPGA Developer AMI. Questa macchina non ha Vivado.
- La licenza su una macchina normale è MISURATA (`docs/rtl-fpga/vivado-licenza/RISULTATI.md`: sintesi e
  implementazione su m7i.4xlarge con la stessa immagine, Vivado 2025.2).
- Il kit supporta 2025.2 (`supported_vivado_versions.txt`).

## 2. Una macchina sola, due comandi per Mirco

Una sola m7i.4xlarge fa le due cose, nell'ordine chiesto: **prima la simulazione con il kit, poi la sintesi**.
Una macchina sola costa un avvio e una preparazione del kit invece di due, e Mirco incolla 2 comandi invece di 4.

| # | Comando di Mirco (CloudShell) | Cosa fa |
| --- | --- | --- |
| 1 | `export FNX_SHA=<commit>; curl -fsSL .../lab/rtl-fpga/fase3/aws/lancia.sh \| bash` | come la 3a: controlli, macchina che si cancella da sola, allarme che la termina da fuori, attesa di `FNX\|INIZIO` |
| 2 | `curl -fsSL .../raccogli.sh \| bash` (dopo l'ora di fine che stampa il comando 1; se la corsa non è finita lo dice e si rilancia) | salva la console, termina, cancella l'allarme, controlla che non resti niente, stampa le righe `FNX\|` da incollare in chat |

La sintesi parte anche se la simulazione trova un errore. È una scelta "decisa da Claude, da rivedere":
- la frequenza e il posto non dipendono da un errore di protocollo del ponte, e sono la domanda principale;
- fermarsi costerebbe un altro avvio, cioè un'altra corsa.

La simulazione ha un tempo massimo suo (§4), così non mangia il tempo della sintesi.

## 3. File (tutti nuovi, in `lab/rtl-fpga/fase3/aws/`; i modelli della 3a non si toccano)

| File | Da dove | Cambi |
| --- | --- | --- |
| `tetto.sh` | `fase3a/aws/tetto.sh` | tempi della §4 |
| `lancia.sh` | `fase3a/aws/lancia.sh` | tipo m7i.4xlarge; etichetta `fase3-p10`; allarme `fnx-p10-<id>`; elenco dei file; messaggio di quota Standard (16 vCPU su 64); controllo che il tetto stia sotto il limite degli allarmi CloudWatch (periodi × 300 s ≤ 1 giorno) |
| `raccogli.sh` | `fase3a/aws/raccogli.sh` | etichetta, allarme, cartella; stampa anche le ultime righe di avanzamento |
| `sulla_macchina.sh` | `fase3a/aws/sulla_macchina.sh` + la ricerca di Vivado di `vivado-licenza/sulla_macchina.sh` | passi della §4 |
| `rapporti.tcl` | nuovo | apre i DCP della build (post_synth, post_route) e scrive tempi e risorse: la build di AWS scrive solo i 10 percorsi peggiori |
| `kit/fnx_kit_test.sv` | nuovo | il test della simulazione (§5) |
| `kit/registra.cpp`, `kit/fai_traccia.py` | nuovi | registrano le chiamate dell'host nel banco di P9 e scrivono la traccia (§5) |
| `kit/traccia.txt.gz` | generato e messo nel repo | la traccia |
| `stima_yosys.sh` | nuovo | la stima delle risorse qui sopra |
| `test_aws_finto.sh`, `test_macchina.sh`, `test_kit.sh` | dai test della 3a, più il test del test SV | prove gratis (§6) |

Il top della CL è `f2/fnx_cl_f2.sv` di P9, così com'è: 8 × 8 core, L = 14, W = 16.384.
- Sulla macchina il kit crea la cartella della CL con `create_new_cl.py --new_cl_name fnx_cl_f2`, il suo strumento.
- Si mettono in `design/` i nostri file al posto di quelli copiati dal modello:
  - `fnx_cl_f2.sv`, `fnx_cl_f2_defines.vh`, `fnx_cl.sv`, `fnx_macchina.sv`, `fnx_nodo.sv`, `fnx_core.sv`;
  - `rf_diviso_rete256_lutram.v`;
  - `cl_id_defines.vh`, che resta quello di AWS.
- Si cambiano solo le copie nella cartella nuova, mai i file del kit.

## 4. Cosa fa la macchina (`sulla_macchina.sh`) e quanto dura (STIMATO)

| Passo | Cosa | Tempo massimo nello script | Tempo atteso | Motivo della stima |
| --- | --- | --- | --- | --- |
| 0 | freni: `shutdown -h +TETTO`, `poweroff -f`; `FNX\|INIZIO` | — | 1-5 min | 3a: 1 min |
| 1 | file al commit, controllati con sha256 | 5 min | 1 min | come 3a |
| 2 | Vivado (`settings64.sh`); `aws-fpga` al commit (hdk, shared, sdk/userspace); `source hdk_setup.sh` (file della shell da S3, IP con LFS); commit delle IP e versione di Vivado in `FNX\|kit` | 30 min | 5-15 min | clone qui: pochi secondi; LFS e file della shell sono centinaia di MB (non misurato) |
| 3 | CL nuova con `create_new_cl.py`, nostri file in `design/`, test in `verif/tests/` | 2 min | 1 min | copie |
| 4 | **simulazione**: `make fnx_cl_f2_base_test` con XSIM (prima volta: compila le IP della CL per XSIM) | 180 min | 30-120 min | compilazione delle IP non pubblicata; il test fa circa 2,5 milioni di cicli (§5) a una velocità di XSIM non nota |
| 5 | **build**: `aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell` (ricette di clock predefinite: `clk_main_a0` = 250 MHz) | 780 min (13 h) | 5-11 h | `PIANO-v4.md`: 11 h per sintesi; la CL è il 26% delle LUT |
| 6 | `rapporti.tcl` su post_synth (appena esiste, mentre la build va avanti) e su post_route; righe `FNX\|util`, `FNX\|tempi`, `FNX\|percorso` | 30 min | 10-20 min | apertura di un DCP |
| 7 | `FNX\|FINE\|righe=\|errori=`; spegnimento DOPO_FINE_MIN dopo | — | — | — |

Tempi in `tetto.sh`:
- `TETTO_MIN=1080` (18 h dall'avvio). È la somma dei massimi dei passi 1-6 (1.027 min) più l'avvio.
- `AVVIO_MIN=15`.
- `TIPICO_MIN=600`.
- `DOPO_FINE_MIN=120`. Dopo `FNX|FINE` la macchina aspetta 2 h, così Mirco ha tempo di lanciare `raccogli.sh`. Non è
  documentato che la console resti leggibile dopo la cancellazione: nella 3a `raccogli.sh` l'ha letta con la macchina
  in spegnimento (`fase3a/RISULTATI.md`).

Il tetto vale dall'avvio. Le 2 h di attesa non lo superano mai: se la corsa finisce tardi, si spegne al tetto.

**Costo (STIMATO, 0,91 €/h con IVA, `PIANO-v3.md` r. 67):**
- caso tipico: 8-12 h, cioè 7,3-10,9 €;
- tetto: 18 h più al più 5 min dell'allarme, circa 16,5 €.

Il disco gp3 (120 GB nella 3a) costa centesimi. È dentro il tetto di Mirco di 5 sintesi e circa 75 €: questa corsa
ne usa al più il 22%.

## 5. Il test della simulazione

Lo scopo è provare la CL con il modello della shell di AWS (`sh_bfm`) invece della shell finta di P9:
- canali AXI come li guida AWS;
- DMA spezzati a 4 KB come fa il suo motore;
- XSIM al posto di Verilator, compresi i valori X all'accensione, che Verilator mette a 0.

**Traccia registrata, rigiocata in XSIM.**
- `fai_traccia.py` corre un programma di `genera.py` per 8 × 8, L = 14, W = 16.384 con il banco di P9
  (`rtl_cl.Macchina`):
  - carica tutti i core con XDMA;
  - fa 4 Vcycle;
  - alla fine legge tutto lo stato con XDMA; il banco lo confronta con il modello.
- `registra.cpp` sta fra l'host e la shell finta, senza cambiare i file di P9: `piattaforma_cl.cpp` si compila con
  `-Dpf_...=vero_pf_...`. Scrive ogni chiamata `pf_*` con i dati e, per le letture, il valore avuto.
- Un'attesa attiva dell'host (letture fra due `pf_rilassa`) diventa un gruppo "rileggi finché i valori sono quelli
  finali". In XSIM il numero di letture cambia, il valore finale no.
- Le zone di zeri sono compresse (la memoria azzerata è 8 MB).

`fnx_cl_f2_base_test.sv` (nome che si aspetta il `Makefile.tests` della cartella nuova) legge la traccia con `$fscanf`
e la rigioca con le funzioni del banco di AWS:

| Chiamata registrata | Funzione di AWS |
| --- | --- |
| OCL | `tb.poke_ocl`, `tb.peek_ocl` |
| XDMA | `tb.que_buffer_to_cl` / `tb.que_cl_to_buffer`, `tb.start_que_*`, `tb.is_dma_*_done`, con la memoria host del banco (`hm_put_byte` / `hm_get_byte`) |
| BAR4 | `tb.poke_pcis_wc`, `tb.peek_pcis` |

- Ogni lettura si confronta con quella registrata.
- Scrive una riga ogni 5% delle operazioni (cicli simulati, minuti veri): così si vede la velocità di XSIM anche se
  scade il tempo.
- Le prime 20 differenze vanno nel log, e `report_pass_fail_status()` dà l'esito.
- La macchina copia sulla console l'esito, le prime 6 differenze e la velocità.

Taglia (STIMATA):
- caricamento circa 9 MB in scrittura (8 MB di zeri della memoria, 1 MB di registri, programmi);
- lettura finale circa 9 MB;
- più 4 Vcycle;
- totale circa 2,5 milioni di cicli a 8-10 cicli per battuta (P9 §3).

## 6. Prove gratis prima di mandare i comandi

1. `test_aws_finto.sh`: `lancia.sh` e `raccogli.sh` con un `aws` finto. Prende i casi della 3a: zona senza posto,
   quota, allarme che fallisce, prova che non parte, macchina che non si termina, console troncata. In più: tetto
   oltre il limite dell'allarme e user-data sotto 16 KB.
2. `test_macchina.sh`: `sulla_macchina.sh` qui, con finti `vivado`, `make`, `git` e `create_new_cl.py` che scrivono
   rapporti finti. Controlla:
   - le righe `FNX|` e i tempi massimi;
   - che la sintesi parta anche se la simulazione fallisce;
   - che post_synth sia letto mentre la build va avanti;
   - la riga di controllo `righe=`.
3. `test_kit.sh`:
   - la traccia si rigioca in Verilator sulla CL di P9 con un altro seme della shell finta (altri tempi) e torna uguale;
   - `fnx_cl_f2_base_test.sv` passa il lint di Verilator con un `tb` finto con le stesse firme di `sh_dpi_tasks.svh`
     (copiate dal commit);
   - lo stesso `tb` finto in Verilator `--timing` risponde con i valori registrati. Il test deve dare PASS, e FAIL se
     si cambia un valore.
4. Lint e controllo di `rapporti.tcl` a mano (qui non c'è Vivado): i comandi sono quelli già usati da
   `vivado-licenza/prova.tcl`, corsa il 19/12.

Resta non provato fino alla corsa: XSIM e Vivado veri, il kit sulla macchina. Ogni passo che fallisce scrive
`FNX|ERRORE|<passo>` con le ultime righe del suo log, e si va al passo dopo quando ha senso.

## 7. Catena se va male (dalla meno cara)

- **XSIM non compila il nostro RTL o il test:**
  - la sintesi parte comunque;
  - si corregge qui e la prossima corsa rifà solo la simulazione: circa 2 h, circa 1,8 € (STIMATO), con lo stesso
    `lancia.sh` e la build spenta da una variabile;
  - B: test più semplice, solo OCL e un DMA, senza traccia: +0,5 g.
- **La CL non sta nella VU47P:**
  - la riga `FNX|util` di post_synth dice quanto manca;
  - B: 4 × 8 core, parametro del top, +0,5 g, una sintesi (circa 15 €);
  - C: programma e memoria nelle URAM (`ram_style`), +1 g;
  - D: W più piccolo per i core che non lo usano (O8).
- **Non regge 250 MHz:**
  - WNS e il percorso peggiore dicono la frequenza vera;
  - B: un registro sul percorso peggiore (di solito la rete del toro fra due SLR), +1-2 g, una sintesi;
  - C: clock più lento con `aws_clk_gen` o MMCM nella CL e FIFO fra ponti e macchina (`P9-shell-F2-piano.md` r. 197),
    +3 g;
  - D: catena di `PIANO-v4.md` fase 3.
- **La build supera 13 h:**
  - restano le righe di post_synth;
  - B: `-f SynthCL` più `ImplCL` con direttive `Default` invece di `AggressiveExplore` (opzioni dello strumento).
- **Nessuna zona ha posto per la m7i.4xlarge:** `lancia.sh` prova tutte le zone. B: r7a.2xlarge (8 vCPU, 64 GiB,
  0,6086 $/h, `PIANO-v4.md` r. 218), più lenta.

Fuori da questa corsa:
- l'AFI. Serve il tarball in un bucket S3, cioè un ruolo IAM per la macchina: risorsa nuova nell'account, sì di Mirco
  a parte;
- le prove sulla F2.

## 8. Stima del mio lavoro (da senior)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| lancia, raccogli, tetto, sulla_macchina adattati | 0,5 g | il grosso c'è già nella 3a e nella prova licenza |
| traccia, generatore, test SV e `test_kit.sh` | 1 g | 3 file nuovi e un `tb` finto |
| `rapporti.tcl` e righe della build | 0,25 g | comandi già usati il 19/12 |
| prove finte della macchina e di AWS | 0,5 g | si adattano quelle della 3a |
| gstack e revisore esterno | 0,5 g | 2-3 giri |
| **Totale** | **2,75 g** | `PIANO-v4.md` dà 1 g alla simulazione con il kit; la differenza sono i comandi e le prove gratis, che il piano metteva nelle 30 sintesi |
````

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`), native fallback | Independent 2nd opinion | 5 | unavailable | nessun revisore completato (Codex non installato, nessun tool Agent) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 7 | ISSUES OPEN | 6 issues, 0 critical gaps (0 critici, 0 alti, 3 medi, 3 bassi: per la regola del progetto PULITO) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; riserva nativa non avviabile in questa sessione): nessuna copertura esterna; la seconda opinione va lanciata dal coordinatore.
- **VERDICT:** nessuna revisione CLEAR per gstack (Eng Review ISSUES OPEN per 3 medi e 3 bassi) — eng review required; per la regola del progetto il giro è PULITO (0 critici, 0 alti).

NO UNRESOLVED DECISIONS

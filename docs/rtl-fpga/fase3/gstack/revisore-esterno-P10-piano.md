# Revisore esterno: piano P10 (kit AWS, simulazione e prima sintesi), commit a4e5cffc (22/12/2026)

Domanda: il piano `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md` è corretto e realizzabile? Ci sono errori seri che
farebbero fallire la corsa su AWS, la renderebbero inutile o farebbero spendere più del previsto?
Revisore indipendente: ho ricevuto solo i file e la domanda. Ho lavorato in `/tmp/revisore-p10-piano/`. Niente AWS,
niente spese. Ho cambiato un solo file del repo: questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo il kit AWS** al commit `c0671419` (`/home/claude/ext/aws-fpga-hdk`):
  - flusso XSIM: `Makefile`, `Makefile.tests`, `Makefile.common.inc`, `Makefile.xsim.inc`, `generate_sim_file_list.py`, `top.xsim.f`, `waves.tcl`;
  - modello della shell: `sh_bfm.sv`, `axil_bfm.sv`, `sh_dpi_tasks.svh`, `common_base_test.svh`, `fpga.sv`, `fpga_ddr.svh`;
  - flusso della build: `aws_build_dcp_from_cl.py`, `build_all.tcl`, `build_level_1_cl.tcl`, `synth_CL_TEMPLATE.tcl`, `synth_cl_footer.tcl`, `encrypt.tcl`, `vivado_keyfile.txt`, `xdma_shell_level_1_fp_cl.xdc`;
  - preparazione: `create_new_cl.py`, `hdk_setup.sh`, `supported_vivado_versions.txt`, `Clock_Recipes_User_Guide.md`.
- **Rifatto qui (MISURATO):**
  - la stima Yosys di un core: stessi numeri di `risultati/stima-yosys.txt`;
  - Yosys su `fnx_macchina` con 2 × 2 core, per vedere quanto pesano la rete e la macchina, che il piano non conta;
  - `create_new_cl.py` lanciato da un'altra cartella git.
- **Fonti web lette:**
  - AMD UG1118, diritti delle IP cifrate;
  - AWS, limite dello user-data;
  - AWS, finestra degli allarmi CloudWatch;
  - note di rilascio del kit F2.
- **NON verificato (non si può senza la corsa o senza i file LFS):**
  - che Vivado 2025.2 sintetizzi il nostro RTL;
  - la velocità di XSIM;
  - la durata e la memoria della build;
  - la versione di Python sull'immagine Rocky 8.10;
  - lo spazio libero sul disco dell'immagine;
  - il numero esatto di BRAM nel pblock della CL. Ho fatto un conto a mano, DEDOTTO, sotto A3.
  - Non ho letto `sulla_macchina.sh`, `rapporti.tcl` e il test SV: non esistono ancora. Ho rivisto il piano, non il codice.

## Confermati (controllati, giusti)

1. **Nomi e flusso della simulazione.**
   - `create_new_cl.py` sostituisce `CL_TEMPLATE` nei nomi e nel testo (r. 46-61). Quindi esistono il bersaglio `fnx_cl_f2_base_test` di `Makefile.tests` (r. 21-22 del modello) e `synth_fnx_cl_f2.tcl`.
   - La lista dei file per XSIM si rifà da sola con tutti i file di `design/`, tranne quelli che finiscono in `h` o `md` (`generate_sim_file_list.py`).
   - La sintesi legge `*.sv` e `*.v` (`synth_CL_TEMPLATE.tcl` r. 31). Quindi entra anche `rf_diviso_rete256_lutram.v`.
   - `fpga.sv` r. 42 istanzia `` `CL_NAME CL(.*) ``, e `top.xsim.f` diventa `-define CL_NAME=fnx_cl_f2`.
2. **Funzioni del banco AWS.** Esistono con le firme dette nel piano (`sh_dpi_tasks.svh`):
   - `hm_put_byte` r. 88 e `hm_get_byte` r. 106;
   - `que_buffer_to_cl` r. 189, `que_cl_to_buffer` r. 193, `start_que_*` r. 197-201;
   - `poke_pcis_wc` r. 410, `peek_pcis` r. 454, `poke_ocl` r. 509, `peek_ocl` r. 527;
   - `is_dma_*_done` r. 575-583;
   - `report_pass_fail_status` è in `common_base_test.svh`.
3. **DMA spezzati a 4 KB dal modello.** Vero: `sh_bfm.sv` r. 1865, 1878 (H2C) e r. 2021, 2035 (C2H).
4. **Nessun timeout nascosto.** `+timeout=1ms` (`Makefile.common.inc` r. 86) è usato solo dalla macro `anp_base_test_timeout`, che nessun file chiama (grep).
5. **Orologio.** `aws_build_dcp_from_cl.py` usa la ricetta A1 se non si dice altro (r. 203), e A1 dà `clk_main_a0` = 250 MHz (`Clock_Recipes_User_Guide.md` r. 29, r. 73). Le opzioni `-c`, `-m xdma_shell` e `-f SynthCL/ImplCL` esistono (r. 175-190). Le direttive di default sono `SSI_SpreadLogic_high` e `AggressiveExplore` (r. 232-250).
6. **La build scrive solo i 10 percorsi peggiori e nessun report delle risorse.** `max_paths 10` in `build_level_1_cl.tcl` r. 81, 103, 123, 148, e nessun `report_utilization` negli script della shell (grep). Quindi `rapporti.tcl` serve davvero.
7. **Preparazione del kit.** `hdk_setup.sh` scarica i file della shell da un URL https pubblico con `wget` (r. 200-208, senza credenziali) e fa `git lfs pull` del sottomodulo (r. 232-235). Il sottomodulo è fissato a `6d32be97` (`git ls-tree`). I file LFS sono 1.631 (`/tmp/p10/prova_git.log` r. 48). Vivado 2025.2 è supportato.
8. **Stima Yosys rifatta.** Stessi numeri: 2.288 LUT di logica, 3.045 LUT di memoria, 356 FF, 20 BRAM36, 1 DSP.
   - 64 core = 341.312 LUT (26,2% di 1.303.680) e 1.280 BRAM (63,5% di 2.016).
   - La griglia RAMB36 del pblock arriva a X13 e Y143: 14 × 144 = 2.016. Torna con il totale della VU47P.
   - Il piano non conta la rete, la macchina e i ponti. Con 2 × 2 core (MISURATO, `/tmp/revisore-p10-piano/cl22.stat`) ci sono 9.875 LUT di logica invece di 4 × 2.288 = 9.152, cioè +723 per 4 core, circa +180 per core. I FF sono 1.882 invece di 1.424. Le LUT di memoria e i BRAM sono identici.
   - Estrapolato a 64 core: circa 352.000 LUT, cioè 27% invece di 26%. La conclusione "8 × 8 dovrebbe starci" non cambia.
9. **Tempi e conti dei soldi.**
   - Somma dei massimi dei passi: 5 + 30 + 2 + 180 + 780 + 30 = 1.027 min. Più 15 di avvio fa 1.042, sotto 1.080.
   - Allarme: 1.080 / 5 = 216 periodi × 300 s = 18 h, meno di 1 giorno.
   - Costi: 8 h × 0,91 = 7,3 €; 12 h × 0,91 = 10,9 €; 18,08 h × 0,91 = 16,5 €. 16,5 / 75 = 22%.
   - m7i.4xlarge a 0,8064 $/h (`PIANO-v3.md` r. 67).
10. **Limite dello user-data di 16 KB.** Giusto: "User data is limited to 16 KB, in raw form, before it is base64-encoded" ([AWS, user data](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide//user-data.html)).
11. **Verilator mette a 0 i valori X.** Giusto: `--x-assign 0 --x-initial 0` in `banco/rtl_cl.py` r. 49. Quindi la prova in XSIM aggiunge davvero qualcosa.
12. **Registrare le chiamate `pf_*` basta.** Anche BAR4 passa da funzioni (`pf_bar4_scrivi`, `pf_bar4_leggi32` in `host/piattaforma.h`), non da puntatori. Quindi `registra.cpp` vede tutto.
13. **Numero di cicli.** 9 MB / 64 B = 140.625 battute. 140.625 × 8,2 + 140.625 × 10,1 = 2,57 milioni di cicli, coerente con "circa 2,5 milioni".

## Rilievi (errori provati)

### R1. MEDIO: la sintesi non può dire quanto della VU47P prende la shell, né "quanto manca"

- **Cosa dice il piano:** "La parte della VU47P presa dalla shell non è contata: lo dice la sintesi" (sezione in cima), e §7: "la riga `FNX|util` di post_synth dice quanto manca".
- **Prova:**
  - La sintesi della CL è fuori contesto: `synth_CL_TEMPLATE.tcl` r. 107, `synth_design -mode out_of_context`. Il DCP post_synth contiene solo la CL. Le percentuali di `report_utilization` sono quindi sulla VU47P intera: niente shell e niente pblock.
  - Il confine della CL (`pblock_CL`) entra solo dopo il collegamento: `build_level_1_cl.tcl` r. 53 legge `xdma_shell_level_1_fp_cl.xdc` (r. 28-104, con `IS_SOFT 0`) subito prima di `opt_design` (r. 67).
  - Il pblock non prende tutta la VU47P. Per esempio in SLR2 ha solo le colonne di regioni di clock X0-X5 su X0-X7 (r. 31), più pezzi.
  - Un 63% dei BRAM "del chip" in post_synth non dice se ci stanno nel pblock.
- **Correzione (gratis):** in `rapporti.tcl`, `open_checkpoint` di `${CL}.${TAG}.post_opt.dcp` (r. 77, scritto prima di `place_design`), poi `report_utilization -pblocks [get_pblocks pblock_CL]`. Dà usati e disponibili nel pblock, per BRAM, LUT, LUTRAM e URAM. Se il piazzamento fallisce, questa è l'unica riga che dice davvero quanto manca.

### R2. MEDIO: la build parte con la cifratura del sorgente accesa, e il nostro RTL non è mai passato dalla sintesi di Vivado

- **Prova:**
  - Il comando del passo 5 è `aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell`, senza `--no-encrypt`.
  - La cifratura è accesa di default: `aws_build_dcp_from_cl.py` r. 264-268 (`default=True`), e `build_all.tcl` r. 227-230 imposta `ENCRYPT=1`.
  - `encrypt.tcl` cifra tutti i nostri `.sv` e `.v` prima di `read_verilog`.
  - La guida del kit lo dice: "Encryption, enabled by default, may impede debugging as errors from encrypted envelope do not provide meaningful information" (`hdk/README.md` r. 113).
  - Il nostro RTL (`fnx_core`, `fnx_cl`, `fnx_macchina`) è passato solo da Yosys e Verilator. La prova Vivado del 19/12 ha sintetizzato solo gli involucri del banco dei registri (`vivado-licenza/RISULTATI.md` §3).
  - Un errore di sintassi o di elaborazione alla prima sintesi Vivado è quindi un caso realistico. Con la cifratura, il messaggio non dice in quale file e in quale riga, e serve un'altra corsa per capirlo.
  - In più, la chiave di AWS (`vivado_keyfile.txt` r. 17-19) non dà `xilinx_schematic_visibility`. Per AMD UG1118 ([AMD Tool Rights](https://docs.amd.com/r/en-US/ug1118-vivado-creating-packaging-custom-ip/AMD-Tool-Rights)), se il diritto manca Vivado nasconde i nomi dei moduli dentro la parte cifrata.
  - Che questo tolga i nomi anche da `report_timing` in 2025.2 NON è provato: UG1118 dice che `<hidden>` nei report arriva dal 2026.2. Ma il rischio è proprio su `FNX|percorso`, che serve alla voce B di §7 ("un registro sul percorso peggiore").
- **Correzione (gratis):** aggiungere `--no-encrypt`. L'AFI è fuori da questa corsa (§7). Se poi serve un DCP cifrato per l'AFI, si rifà con la cifratura dopo che la sintesi è passata.

### R3. BASSO: `create_new_cl.py` va lanciato dalla cartella di `aws-fpga`, altrimenti sbaglia posto

- **Prova:**
  - `create_new_cl.py` r. 28-44: `get_git_root()` usa `os.getcwd()`, non la cartella dello script.
  - L'ho lanciato da una cartella git qualsiasi (`/tmp/revisore-p10-piano/fakegit`). Risultato: `FileNotFoundError: ... /tmp/revisore-p10-piano/fakegit/hdk/cl/examples/CL_TEMPLATE`.
  - Se `sulla_macchina.sh` lo lancia dal clone del nostro repo (che è anch'esso git), cerca il modello nel posto sbagliato.
  - `test_macchina.sh` usa un `create_new_cl.py` finto e non lo vede.
- **Correzione:** `cd "$AWS_FPGA_REPO_DIR"` prima di lanciarlo, e una riga nel test finto che controlli la cartella corrente.

### R4. BASSO: se i tempi non tornano, il DCP finale si chiama `post_route.VIOLATED.dcp`

- **Prova:** `build_level_1_cl.tcl` r. 139-144. Con un percorso che non rispetta i tempi scrive `${CL}.${TAG}.post_route.VIOLATED.dcp`, non `post_route.dcp`.
- **Perché conta:** "non regge 250 MHz" è proprio una delle domande della corsa (§7). Se `rapporti.tcl` cerca solo `post_route.dcp`, perde `FNX|tempi` e `FNX|percorso` nel caso in cui servono di più.
- **Correzione:** cercare tutti e due i nomi, e provarlo in `test_macchina.sh` con un report finto "VIOLATED".

### R5. BASSO: un numero del piano non torna con il suo file

- **Prova:** il piano dice "2.990 LUT come memoria". `risultati/stima-yosys.txt` e il calcolo rifatto qui danno 3.045: 368 RAM64M8 × 8 + 7 RAM32M16 × 8 + 45 SRL16E = 3.045.
- Il totale del piano usa già 3.045 ("(2.288 + 3.045) × 64 = 341.312"). Va corretta solo la riga di testo.

## Aperti (non decidibili senza una misura)

- **A1. Velocità di XSIM.**
  - Verilator fa circa 88-96 mila cicli al secondo sugli 8 × 8 core. Il conto: 191.886.448 cicli in 24.000 Vcycle, a 11-12 Vcycle/s (`P9-shell-F2-risultati.md` r. 50).
  - 2,57 milioni di cicli stanno nei 180 min del passo 4 se XSIM è al più circa 300 volte più lento di Verilator. Restano circa 140 min, cioè 8.400 s, contando una compilazione delle IP da circa 40 min (non misurata): 2,57e6 / 8.400 = 306 cicli/s.
  - Non so se lo è. `xelab --debug typical` (`Makefile.xsim.inc` r. 52) rallenta. Il modello della DDR4 è istanziato se non c'è `NO_DDR` (`fpga_ddr.svh` r. 54), e `NO_DDR` arriva solo con `AXI_MEMORY_MODEL=1` (`Makefile.common.inc`).
  - Le righe ogni 5% del piano bastano a misurarla anche se il tempo scade.
- **A2. Python sull'immagine.**
  - `compile_cl_ips.py` si ferma se `python3` è più vecchio di 3.10 (`check_python_version`).
  - `aws_build_dcp_from_cl.py` usa `capture_output`, che chiede Python 3.7 o più nuovo.
  - L'immagine è Rocky 8.10 (`vivado-licenza/lancia.sh` r. 10). Non ho trovato quale `python3` ha.
  - Proposta: stampare `python3 --version` nella riga `FNX|kit`, e se è sotto 3.10 usare `python3.11`, se c'è.
- **A3. BRAM nel pblock.**
  - Conto a mano dal file `xdma_shell_level_1_fp_cl.xdc`, DEDOTTO. Ho supposto le colonne BRAM per regione di clock: X0-X3 due colonne ciascuna, X4 = 8-9, X5 = 10, X6 = 11, X7 = 12-13. Gli intervalli parziali del file tornano con questa ipotesi.
  - Risultato: circa 1.776 BRAM36 nel pblock (576, 576 e 624 per SLR). I nostri 1.280 sarebbero circa il 72%.
  - La riga di R1 lo misura.
- **A4. Durata e memoria della build sulla m7i.4xlarge (64 GiB).**
  - Il pericolo è un secondo Vivado aperto su post_synth mentre la build va avanti: memoria, ed eventualmente un secondo posto di licenza. Non ho trovato una fonte sul numero di posti della licenza dell'immagine.
  - Il piano gestisce già il caso con il tempo massimo e con le righe di post_route.
- **A5. Spazio su disco.** `lancia.sh` della 3a tiene la dimensione del disco dell'immagine (r. 45, 81) senza aggiungere spazio. I DCP di una build VU47P più il kit e le IP compilate non sono misurati. Proposta: `df -h /` nella riga `FNX|kit`.
- **A6. Il modello AWS segna "fatto" prima che la scrittura sia finita, e lascia risposte vecchie in coda.**
  - Un DMA H2C risulta "fatto" quando passa l'ultima battuta W, non quando arriva la risposta B (`sh_bfm.sv` r. 703-705).
  - Le risposte B dei DMA si accumulano in `cl_sh_b_resps` (r. 728) e le toglie solo `poke`/`poke_pcis`/`poke_pcis_wc` (r. 1535-1539, 1579-1583, 1663-1667). Un `poke_pcis_wc` dopo un DMA torna quindi subito, con una B vecchia.
  - Per BAR4 il nostro host aspetta comunque il contatore delle parole (`fnx_host.c` r. 87-113), quindi va bene.
  - Fra la fine di un DMA e l'OCL di avvio (`fnxh_avvia`) non ho provato una corsa vera: l'OCL del modello impiega almeno circa 40 ns (`axil_bfm.sv`, attese `#20ns`), il ponte circa 32 ns per battuta.
  - Proposta gratis: dopo ogni DMA H2C il test aspetta tante B quanti sono i burst (`tb.card.fpga.sh.cl_sh_b_resps.size()`) e le toglie.
- **Note di esecuzione (non sono errori del piano):**
  - In questo flusso i `PLUSARGS` diventano `--define` alla compilazione (`Makefile.xsim.inc` r. 34-35), e `xsim` non riceve argomenti `+` (r. 57-62). Il percorso della traccia va quindi messo con un define o come percorso assoluto, non con `$value$plusargs`.
  - `traccia.txt.gz` va decompressa prima, perché `$fscanf` legge solo testo.

## Conteggio ed esito

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 2 | R1, R2 |
| BASSO | 3 | R3, R4, R5 |

**Esito: PULITO** (zero critici, zero alti). I due medi si correggono gratis, prima della corsa:
- R1: una riga `report_utilization -pblocks` su post_opt;
- R2: `--no-encrypt`.

Nessun rilievo fa spendere più del tetto: il tetto di 18 h e i freni restano giusti.

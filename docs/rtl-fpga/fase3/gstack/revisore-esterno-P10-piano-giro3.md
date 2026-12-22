# Revisore esterno, giro 3: piano P10 (kit AWS, simulazione e prima sintesi), commit 96ec844b (22/12/2026)

Domanda: il piano `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md` è corretto e realizzabile? Ci sono errori seri che
farebbero fallire la corsa su AWS, la renderebbero inutile o farebbero spendere più del previsto?
Revisore indipendente: ho ricevuto solo i file e la domanda. Ho lavorato in `/tmp/revisore-p10-piano3/` (copia del kit
al commit `c0671419` in `/tmp/revisore-p10-piano3/af`). Niente AWS, niente spese. Nel repo ho scritto solo questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo il kit AWS** al commit `c0671419`:
  - build: `aws_build_dcp_from_cl.py` (opzioni, controlli, ricette di clock, `subprocess.run`), `build_all.tcl`
    (variabili d'ambiente richieste), `build_level_1_cl.tcl` (tutti i DCP e i rapporti che scrive), `synth_cl_header.tcl`,
    `synth_fnx_cl_f2.tcl` generato, `aws_gen_clk_constraints.tcl`, `check_ddr_bram.tcl`, `xdma_shell_level_1_fp_cl.xdc`
    (regioni di `pblock_CL`), i 4 `.xdc` del modello (vuoti);
  - simulazione: `Makefile`, `Makefile.tests`, `Makefile.header.inc`, `Makefile.common.inc`, `Makefile.xsim.inc`,
    `waves.tcl`, `compile_cl_ips.py`, `sh_dpi_tasks.svh`, `sh_bfm.sv` (DMA H2C, code delle risposte B, `peek_pcis`),
    `fpga.sv`, `card.sv`, `tb.sv` (gerarchia `tb.card.fpga.sh`);
  - preparazione: `hdk_setup.sh`, `set_common_env_vars.sh`, `set_common_functions.sh`, `create_new_cl.py`,
    `supported_vivado_versions.txt`, guida utente (Python 3.10), `hdk/README.md` (cifratura).
- **Provato qui (MISURATO):**
  - `create_new_cl.py --new_cl_name fnx_cl_f2` dentro la copia del clone: crea `design/fnx_cl_f2.sv`,
    `design/fnx_cl_f2_defines.vh`, `verif/tests/fnx_cl_f2_base_test.sv` (gli stessi nomi che il piano sostituisce) e
    `Makefile.tests` con il bersaglio `fnx_cl_f2_base_test`;
  - `generate_sim_file_list.py` con i 7 file del piano in `design/`: mette in `top.xsim.f` i 6 file `.sv`/`.v`;
    i `.vh` si trovano con `-include $CL_DIR/design/`;
  - grammatica Python 3.6 (`ast.parse(..., feature_version=(3,6))`) di `aws_build_dcp_from_cl.py` e
    `create_new_cl.py`: passa, quindi la build e la creazione della CL partono anche senza Python 3.10;
  - import di tutti gli script Python del kit usati: solo libreria standard (Python 3.11 di Rocky va bene);
  - conti del piano (tempi, periodi, costi, percentuali): rifatti a mano, tornano.
- **Fonti web lette:** AWS, API `PutMetricAlarm` (limite `Period × EvaluationPeriods`); pagina Marketplace della
  FPGA Developer AMI (Rocky Linux 8.10, gratis).
- **NON verificato (non si può senza la corsa o senza Vivado):** XSIM e Vivado veri; velocità di XSIM; durata della
  compilazione delle 36 IP; durata della build; quante BRAM ci sono davvero in `pblock_CL`; se Vivado deduce le memorie
  del core come Yosys; spazio libero sul disco dell'immagine; se l'immagine ha `wget`; quale `python3` resta primo nel
  PATH dopo `bash -lc` e `settings64.sh`. Non ho letto `sulla_macchina.sh`, `lancia.sh`, `raccogli.sh`, `rapporti.tcl`
  e il test SV di P10: non esistono ancora. Ho rivisto il piano, non il codice.

## Confermati (controllati, giusti)

1. **Limite dell'allarme.** AWS: "For alarms with a period of less than one hour (3,600 seconds), the total evaluation
   period can't be longer than one day (86,400 seconds)"
   ([PutMetricAlarm](https://docs.aws.amazon.com/de_de/AmazonCloudWatch/latest/APIReference/API_PutMetricAlarm.md)).
   1.260 / 5 = 252 periodi × 300 s = 75.600 s ≤ 86.400.
2. **Somme e costi.** 5 + 30 + 2 + 180 + 960 + 40 = 1.217 min; + 15 = 1.232; margine 28. 6-14 h × 0,91 = 5,5-12,7 €;
   21,08 h × 0,91 = 19,2 €; 19,2 / 75 = 25,6%. Yosys: (2.288 + 3.045) × 64 = 341.312 = 26,2% di 1.303.680;
   1.280 / 2.016 = 63,5%; 194.880 / 600.960 = 32,4% (`risultati/stima-yosys.txt`).
3. **Comando della build.** `-c`, `-m xdma_shell`, `--no-encrypt` esistono (`aws_build_dcp_from_cl.py` r. 175, 178,
   264); senza `--aws_clk_gen` le ricette restano quelle predefinite (A1, r. 203) e `clk_main_a0` è 4 ns = 250 MHz
   (`aws_gen_clk_constraints.tcl`, ramo "A1"; `Clock_Recipes_User_Guide.md` r. 29 e 60). Il controllo `-c` = nome della
   cartella di `CL_DIR` (r. 324-327) torna con `create_new_cl.py --new_cl_name fnx_cl_f2`.
4. **Python 3.6 non ferma la build.** Grammatica 3.6 provata; `capture_output` (3.7) è usato solo in
   `get_cmd_output` (r. 92), chiamato dopo Vivado (r. 145-154). `compile_cl_ips.py` invece si ferma sotto 3.10
   (`check_python_version`): come dice il piano, si perde solo la simulazione.
5. **I `+...` diventano `--define` in XSIM** (`Makefile.xsim.inc`, `XSIM_PLUSARGS`), e `xsim` non riceve argomenti:
   il nome fisso della traccia nel test è la scelta giusta. Il `+timeout=1ms` predefinito (`Makefile.common.inc`) è
   letto solo dalla macro UVM `anp_base_test_timeout` (`anp_base_macros.svh` r. 86-99): non tocca un test non UVM.
6. **I vincoli del modello sono vuoti** (i 4 `.xdc` copiati da `create_new_cl.py` non hanno righe attive): nessun
   vincolo punta a celle che non esistono nella nostra CL.
7. **La CL del modello si sostituisce per nome:** `fpga.sv` r. 42 istanzia `` `CL_NAME CL(.*) `` e il nostro
   `fnx_cl_f2_defines.vh` definisce `CL_NAME fnx_cl_f2`; la sintesi usa `-top ${CL}` (`synth_fnx_cl_f2.tcl`).
8. **DMA spezzati a 4 KB nel modello:** `sh_bfm.sv` taglia le raffiche al confine di 4 KB (blocco H2C, `axi_cmd.len =
   ((4096 - addr[11:0])/64) - 1`). Le risposte B dei DMA H2C vanno in `cl_sh_b_resps` (r. 724-728), la stessa coda da
   cui `poke_pcis`/`poke_pcis_wc` tolgono una risposta (r. 1535-1539, 1583, 1667): il problema che il piano previene
   esiste davvero.

## Rilievi (errori provati)

### R1. MEDIO: se la build si ferma per il tempo massimo durante il routing, il piano butta i tempi di post_place e post_phys_opt, che sono già sul disco

- **Cosa dice il piano:** `rapporti.tcl` apre "post_synth, post_opt, post_route o `post_route.VIOLATED`" (§3 riga
  `rapporti.tcl`, §4 passo 6); §7, "La build supera 16 h": "restano le righe di post_synth e post_opt".
- **Prova (file del kit):** `build_level_1_cl.tcl` del modello scrive anche
  `${CL}.${TAG}.post_place.dcp` (r. 99) con il rapporto `post_place_timing.rpt` (r. 109) e
  `${CL}.${TAG}.post_phys_opt.dcp` (r. 119) con `post_phy_opt_timing.rpt` (r. 129), **prima** di `route_design`
  (r. 135, con `-directive AggressiveExplore -tns_cleanup`). post_synth e post_opt non danno un WNS utile (prima
  del piazzamento non ci sono ritardi di filo).
- **Perché conta:** il caso "build oltre 16 h" capita soprattutto quando il routing fatica, cioè quando la frequenza è
  il problema. Proprio lì il piano resta senza nessun WNS e senza il percorso peggiore, che sono la domanda principale
  della corsa e il dato che serve alla catena "Non regge 250 MHz" (§7: "WNS e il percorso peggiore dicono la frequenza
  vera"). Si rifarebbe una corsa da circa 15 € per avere un numero che era già scritto su disco.
- **Correzione (gratis):** quando manca post_route, `rapporti.tcl` apre l'ultimo fra `post_phys_opt` e `post_place`
  (stessi comandi di post_route); oppure, senza Vivado, `sulla_macchina.sh` copia sulla console la riga `Slack` e il
  percorso del primo cammino di `post_phy_opt_timing.rpt` / `post_place_timing.rpt`. Scrivere nel §7 che nel caso
  "oltre 16 h" resta il WNS dopo il piazzamento.

### R2. BASSO: nel caso lento la finestra per `raccogli.sh` è di circa 43 min, e il tetto potrebbe essere più lungo

- **Prova (conto):** il tetto sulla macchina parte dall'inizio dello script (`shutdown -h +TETTO_MIN` al passo 0, come
  in `fase3a/aws/sulla_macchina.sh` r. 13). Con i passi ai loro massimi, `FNX|FINE` arriva a 5 + 30 + 2 + 180 + 960 + 40
  = 1.217 min dall'inizio, lo spegnimento a 1.260: restano 43 min. Le righe di `rapporti.tcl` (frequenza e posto) sono
  le ultime a uscire, quindi sono proprio quelle che si perdono se Mirco arriva tardi.
- **Margine disponibile:** il limite AWS è 86.400 s (Confermato 1). Con `TETTO_MIN=1435`: 287 periodi × 300 s =
  86.100 s ≤ 86.400; la finestra nel caso lento sale a 218 min; il costo massimo sale di (1.435 − 1.260) / 60 × 0,91 =
  2,7 € (tetto circa 21,9 €, 29% dei 75 €). Il costo atteso non cambia, perché `raccogli.sh` termina la macchina appena
  la trova finita.
- **Correzione:** o alzare il tetto (scelta di costo, da decidere), o scrivere in `lancia.sh` e nel piano che, se a
  13 h la build non è finita, `raccogli.sh` va lanciato nell'ultima ora prima del tetto.

## Aperti (non decidibili senza la corsa; prevenzioni gratis)

- **A1. Spazio sul disco.** Il disco è quello dell'immagine (`lancia.sh` della 3a non dà `VolumeSize`; 120 GB nella 3a)
  con dentro Vivado, Vitis e Vitis HLS (`XILINX_VITIS`, `XILINX_HLS` in `vivado-licenza/risultati/righe-fnx.txt`
  r. 11-13). Lo spazio libero non è misurato. Il piano lo scrive in `FNX|kit` ma non fa niente se è poco; la build
  scrive 6 DCP del chip intero (post_link, post_opt, post_place, post_phys_opt, post_route, più post_synth). Un
  `VolumeSize` di +100 GB costa circa 100 × 0,08 $ / 730 h × 21 h = 0,23 $ (prezzo gp3 us-east-1, non riletto oggi).
- **A2. `wget`.** `hdk_setup.sh` scarica i file della shell con `wget` (r. 203, 208). Se manca, esce con `return 2`
  **prima** di esportare `HDK_IP_SRC_DIR`, `HDK_BD_SRC_DIR`, `HDK_BD_GEN_DIR` (r. 257-259), che `build_all.tcl` vuole
  (r. 192-211: `exit` se mancano) e senza `cl_bb_routed.xdma_shell.dcp`: si perderebbero
  simulazione **e** build. La 3a e la prova licenza non usavano `wget`, quindi non è provato che ci sia. Prevenzione:
  `command -v wget || dnf -y install wget`, come il piano fa per Python.
- **A3. Accesso alla coda B nel test.** La coda `cl_sh_b_resps` sta in `sh_bfm` (r. 54), cioè in
  `tb.card.fpga.sh` (`tb.sv` r. 51, `card.sv` r. 23, `fpga.sv` r. 33), non in `sh_dpi_tasks.svh`. Il `tb` finto di
  `test_kit.sh` copia solo le firme di `sh_dpi_tasks.svh` (§6 punto 3): un nome gerarchico sbagliato si vedrebbe solo a
  `xelab`, sulla macchina. Prevenzione: il `tb` finto ha anche `card.fpga.sh.cl_sh_b_resps` con lo stesso tipo.
  Il numero di risposte B da aspettare per DMA dipende dai tagli a 4 KB e dall'ultima battuta parziale (blocco H2C di
  `sh_bfm.sv`): se il conto è sbagliato il test aspetta fino al tempo massimo.
- **A4. `python3` dopo `bash -lc`.** Il collegamento a Python 3.11 deve restare primo nel PATH anche dopo
  `/etc/profile`, `settings64.sh` e `hdk_setup.sh` (che a sua volta mette `shared/bin/scripts` davanti,
  `set_common_env_vars.sh`). Prevenzione: `python3 --version` in `FNX|kit` letto nella stessa shell che lancia `make`.
- **A5. Taglia della traccia.** 2 × 147.456 battute (9 MiB / 64 B) × 8-10 cicli = 2,4-2,9 milioni di cicli: "circa 2,5
  milioni" è il basso della forchetta. Non cambia il piano (le righe ogni 5% danno la velocità).
- **A6. BRAM nella zona della CL.** `pblock_CL` prende circa 72 delle 96 regioni di clock (conto mio sulle righe
  `resize_pblock ... CLOCKREGION_...` di `xdma_shell_level_1_fp_cl.xdc` r. 31-64, senza le aggiunte a pezzi): con BRAM
  distribuite in modo uniforme sarebbero circa 1.500, e i 1.280 dei 64 core ne sarebbero l'85%. È una stima (le colonne
  BRAM non sono uniformi): il numero vero lo dà `FNX|util_cl` su post_opt, come dice il piano.

## Conteggio ed esito

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 1 | R1 |
| BASSO | 1 | R2 |

**Esito: PULITO** (zero critici e zero alti provati). Restano un medio (R1) e un basso (R2) da correggere o da
motivare per scritto, e i punti aperti A1-A4 come prevenzioni gratis.

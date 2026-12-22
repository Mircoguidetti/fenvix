# Revisore esterno, giro 4: piano P10 (kit AWS, simulazione e prima sintesi), commit 85471a0c (22/12/2026)

Domanda: il piano `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md` è corretto e realizzabile? Ci sono errori seri che
farebbero fallire la corsa su AWS, la renderebbero inutile o farebbero spendere più del previsto?
Revisore indipendente: ho ricevuto solo i file e la domanda. Ho lavorato in `/tmp/revisore-p10-piano4/`, con una copia
del kit al commit `c0671419` in `/tmp/revisore-p10-piano4/af`. Niente AWS, niente spese. Nel repo ho scritto solo
questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo il kit AWS** al commit `c0671419`:
  - build: `aws_build_dcp_from_cl.py` (opzioni r. 173-275, controlli r. 291-327, Vivado lanciato in primo piano con
    `subprocess.run` r. 372), `synth_CL_TEMPLATE.tcl` (legge `*.sv` e `*.v` della cartella, r. 31; nessuna IP),
    `synth_cl_header.tcl`, `encrypt.tcl` (copia `design/*.{v,sv,vh,svh,inc}`, r. 28), `build_level_1_cl.tcl` (DCP e
    rapporti, r. 99-144), `ddr_io_train.tcl`, `check_ddr_bram.tcl`, `xdma_shell_level_1_fp_cl.xdc` (`pblock_CL`, r. 28);
  - simulazione: `Makefile`, `Makefile.tests`, `Makefile.header.inc`, `Makefile.common.inc`, `Makefile.xsim.inc`,
    `tb.xsim.f`, `tb.sv`, `card.sv`, `fpga_ddr.svh`, `sh_dpi_tasks.svh`, `compile_cl_ips.py`, `waves.tcl`;
  - preparazione: `hdk_setup.sh` (opzione `-s`, controlli, download, export), `set_common_env_vars.sh`,
    `check_vivado_version`, `supported_vivado_versions.txt`, `.gitmodules`, guida utente (Python 3.10, r. 199-205).
- **Provato qui (MISURATO):**
  - `create_new_cl.py --new_cl_name fnx_cl_f2` nella copia: crea `design/` con `fnx_cl_f2.sv`, `fnx_cl_f2_defines.vh`,
    `cl_id_defines.vh`; `verif/tests/fnx_cl_f2_base_test.sv`; `Makefile.tests` con il bersaglio `fnx_cl_f2_base_test`;
  - `timeout -k 2s 3s bash -lc "python3 figlio.py"`, dove `figlio.py` lancia `sleep 300` con `subprocess.run(...,
    shell=True)` come fa `aws_build_dcp_from_cl.py`: esce con 124 e non resta nessun `sleep` (anche il nipote muore).
    Quindi il tempo massimo della build ferma anche Vivado;
  - nomi dei moduli: i nostri (`fnx_*`, `rf_diviso_rete256_lutram`, `copia_bram_256`, `copia_lr_256`) non collidono
    con quelli di `hdk/common/lib` letti dalla sintesi e dalla simulazione;
  - parametri: `fnx_cl_f2` ha per default NX = NY = 8, L = 14, W = 16.384 (`f2/fnx_cl_f2.sv` r. 31-33), e `fpga.sv`
    lo istanzia senza parametri: XSIM e la sintesi usano 8 × 8, come la traccia;
  - conti del piano rifatti a mano: 5 + 30 + 2 + 180 + 960 + 40 = 1.217 min; 252 × 300 s = 75.600 s ≤ 86.400;
    tempi attesi 1 + 1 + 5 + 1 + 30 + 300 + 15 = 353 min (5,9 h) e 5 + 1 + 15 + 1 + 120 + 660 + 30 = 832 min (13,9 h);
    (2.288 + 3.045) × 64 = 341.312 (`risultati/stima-yosys.txt`: 368 RAM64M8 × 8 + 7 RAM32M16 × 8 + 45 SRL16E = 3.045).
- **Fonti web lette:** pagina dei prezzi EBS di AWS (esempio gp3 a 0,08 $/GB-mese); testo dell'API `GetConsoleOutput`
  (pagina AWS di oggi e la copia della libreria Amazonka 2.0).
- **NON verificato (non si può senza la corsa o senza Vivado):** XSIM e Vivado veri; velocità di XSIM; durata di
  `compile_cl_ips.py`; durata della build; BRAM vere in `pblock_CL`; se 64 GiB bastano a Vivado per la VU47P (la pagina
  AMD con i numeri per dispositivo non l'ho trovata in forma leggibile); se il file system dell'immagine cresce da solo
  a 200 GB. Il codice di P10 (`sulla_macchina.sh`, `lancia.sh`, `raccogli.sh`, `rapporti.tcl`, test SV) non esiste
  ancora: ho rivisto il piano, non il codice.

## Confermati (controllati, giusti)

1. **Il tempo massimo della build funziona.** Vivado parte in primo piano (`subprocess.run(cmd, shell=True,
   check=True)`, `aws_build_dcp_from_cl.py` r. 372), e `timeout` ferma tutto il gruppo di processi (prova sopra).
2. **`hdk_setup.sh -s` esiste** (r. 110-111) e salta solo download e sottomoduli (r. 173, 226, 278): il controllo di
   Vivado (r. 136-148), di `VIVADO_VERSION` (r. 242-248) e gli `export` di `HDK_IP_SRC_DIR`, `HDK_BD_SRC_DIR`,
   `HDK_BD_GEN_DIR` (r. 257-259), che `build_all.tcl` vuole (r. 192-211), si fanno comunque.
3. **La sintesi legge i nostri 7 file:** `encrypt.tcl` r. 28 copia tutti i `.v/.sv/.vh` di `design/`, e
   `synth_fnx_cl_f2.tcl` r. 31 legge `*.{s,}v` con `read_verilog -sv`; nessuna IP da leggere.
4. **DCP e nomi:** `post_place` (r. 99), `post_phys_opt` (r. 119), `route_design` (r. 135), `post_route.VIOLATED` /
   `post_route` (r. 141/143) in `build_level_1_cl.tcl`; `pblock_CL` è creato in `xdma_shell_level_1_fp_cl.xdc` r. 28 e
   letto prima di `opt_design`, quindi c'è nel DCP post_opt.
5. **Simulazione:** XSIM è il simulatore di default (`Makefile.common.inc` r. 64); il bersaglio
   `fnx_cl_f2_base_test` imposta `TEST` e chiama `all` (`Makefile.tests`); il test è elaborato come
   `xil_defaultlib.$(TEST)` (`Makefile.xsim.inc` r. 52); le funzioni della tabella del §5 esistono con quei nomi in
   `sh_dpi_tasks.svh` (`que_buffer_to_cl` r. 189, `que_cl_to_buffer` r. 193, `start_que_*` r. 197-201,
   `is_dma_*_done` r. 575/583, `poke_pcis_wc` r. 410, `peek_pcis` r. 454, `poke_ocl`/`peek_ocl` r. 509/527,
   `hm_put_byte`/`hm_get_byte` r. 88/106; memoria host in SV di default, `tb.sv` r. 29).
6. **`make -C` non va:** `Makefile.header.inc` r. 30-33 controlla `$(PWD)`, che `make -C` non cambia.
7. **Conti del piano** (tempi, periodi, costi della macchina, percentuali): tornano (sopra).

## Rilievi (errori provati)

### R1. BASSO: l'"ora limite" stampata cade prima della fine nel caso più lento, e l'allarme conta dall'accensione

- **Prova (numeri del piano):** §4, "Nel caso più lento ... `FNX|FINE` arriva a 1.217 min"; "`lancia.sh` stampa come
  ora limite il tetto meno 45 min", cioè 1.260 − 45 = **1.215 min**: 2 min **prima** della fine più lenta. La regola
  per Mirco ("se all'avvio + 14 h `raccogli.sh` dice che non è finita, rilanciarlo prima dell'ora limite") in quel caso
  lo fa arrivare quando la corsa non è ancora finita, e non dice di tornare dopo.
- **Prova (codice della 3a che il piano copia):** l'allarme si crea subito dopo `run-instances` e scatta dopo
  `TETTO_MIN/5` punti di CPU da 5 min contati **dall'accensione** (`fase3a/aws/lancia.sh` r. 101-110); lo spegnimento
  interno parte invece dall'inizio dello script (`shutdown -h +TETTO` al passo 0) e l'ora stampata dalla 3a è presa
  quando si vede `FNX|INIZIO` (r. 121-122). Con un avvio di b minuti (fino a `AVVIO_MIN` = 15) la macchina può essere
  terminata fino a b minuti prima dell'ora stampata: la finestra del caso lento scende da 43 a circa 28 min, come dice
  lo stesso piano poco sopra ("con l'avvio ... fa 1.232; restano 28 min di margine").
- **Testo non coerente:** r. 52 e r. 114-116 dicono che la seconda ora stampata è "il tetto"; r. 109 dice "il tetto
  meno 45 min".
- **Perché solo BASSO:** serve che tutti i passi arrivino al massimo insieme; nella 3a l'avvio è stato di 1 min.
- **Correzione (gratis):** prendere l'ora limite dall'accensione (`run-instances`) e non da `FNX|INIZIO`, e scrivere
  una regola che copra anche il caso lento (per esempio: "se all'ora limite non è finita, rilancia `raccogli.sh` ogni
  10 min fino al tetto"), oppure togliere dal massimo di un passo i minuti che mancano. Un'ora sola, con lo stesso nome,
  in tutto il testo.

### R2. BASSO: il costo del disco non è nel totale, e il disco da 200 GB manca nell'elenco dei cambi di `lancia.sh`

- **Prova (conto):** "circa 0,18 $ per la corsa" (§4) è solo l'aggiunta di 80 GB ai 120 della 3a:
  80 × 0,08 $ × 21 h / 730 h = 0,18 $. Il disco intero costa 200 × 0,08 × 21,08 / 730 = **0,46 $ = 0,52 €** con IVA
  (÷ 1,0855 × 1,22, come `PIANO-v3.md` r. 62). Il prezzo di 0,08 $/GB-mese è l'esempio gp3 della
  [pagina dei prezzi EBS](https://aws.amazon.com/ebs/pricing). Il tetto passa da 19,2 € a circa **19,7 €** (26,3% dei
  75 €, invece del 26%); il caso atteso aumenta di circa 0,15-0,35 €.
- **Prova (file):** la riga `lancia.sh` della tabella del §3 elenca i cambi (tipo, etichetta, allarme, file, quota,
  controllo del tetto), ma non `VolumeSize: 200`. La 3a non lo imposta (`fase3a/aws/lancia.sh` r. 81: solo
  `DeleteOnTermination` e `VolumeType`). Se si segue la tabella, il disco resta quello dell'immagine.
- **Correzione:** aggiungere `"VolumeSize":200` alla riga del §3 (e un caso in `test_aws_finto.sh` che lo controlli) e
  mettere il disco nel costo massimo. Utile anche: `df` in `FNX|kit` dice se il file system è cresciuto davvero.

## Aperti (non decidibili senza la corsa; prevenzioni gratis)

- **A1. Modelli DDR4 nella simulazione.** Di default il kit mette nel banco i modelli DDR4 RDIMM (`fpga_ddr.svh` r. 54:
  `ifndef NO_DDR`, con un clock da 100 MHz e il modello `ddr4_rdimm_wrapper`). `NO_DDR` si accende solo con
  `AXI_MEMORY_MODEL=1` (`Makefile.common.inc` r. 99-103), che cambia anche la cartella della simulazione in `_sv_fast`.
  La nostra CL ha `EN_DDR = 0`. Non ho misurato quanto rallentano XSIM. Se le righe di avanzamento della corsa dicono
  che XSIM è lento, `make ... AXI_MEMORY_MODEL=1` è una prova gratis da tenere pronta per la corsa dopo (il percorso
  della cartella cambia: il codice che legge il file di avanzamento deve saperlo).
- **A2. Il fallimento di LFS non deve fermare la build.** La build non legge file delle IP: la sintesi non ha
  `read_ip` (`synth_fnx_cl_f2.tcl` r. 39-81, tutto commentato), `ddr_io_train.tcl` si salta senza DDR, e gli `export`
  che `build_all.tcl` vuole si fanno anche se `git lfs pull` fallisce (`hdk_setup.sh` non ne controlla l'esito,
  r. 235). Il piano dice "IP rimaste puntatori LFS (errore chiaro)" ma non dice che allora si salta solo la
  simulazione. Va scritto, perché altrimenti un problema di LFS costerebbe anche la sintesi.
- **A3. `head -150` di `raccogli.sh`.** La 3a stampa al più 150 righe `FNX|` (`fase3a/aws/raccogli.sh` r. 51 e 64) e le
  righe della sintesi (frequenza, posto) sono le ultime. La mia stima per P10 nel caso brutto (simulazione con
  differenze, build con 15 `ERROR`/`CRITICAL WARNING` e coda del log): circa 110-140 righe. Il controllo `righe=`
  conta le righe del file e non quelle stampate, quindi non avviserebbe se il taglio togliesse le ultime righe.
  Prevenzione: alzare il limite, o stampare prima le righe dei risultati.
- **A4. Console dopo la cancellazione.** Il testo vecchio dell'API `GetConsoleOutput` (copiato nella libreria
  [Amazonka 2.0](https://hackage.haskell.org/package/amazonka-ec2-2.0/docs/Amazonka-EC2-GetConsoleOutput.html))
  diceva che l'uscita salvata dopo un cambio di stato (anche terminate) resta leggibile "for at least one hour". La
  [pagina AWS di oggi](https://docs.aws.amazon.com/AWSEC2/latest/APIReference/API_GetConsoleOutput.html) non lo dice
  più: la frase del piano ("AWS non documenta") è giusta per oggi. Prevenzione gratis: se la macchina è già cancellata,
  `raccogli.sh` prova anche senza `--latest` prima di dire che le righe sono perse.
- **A5. DCP troncato.** Se il tempo massimo ferma Vivado mentre scrive `post_route*.dcp`, il file può restare a metà.
  `rapporti.tcl` dovrebbe passare al DCP seguente nell'ordine (`post_phys_opt`, `post_place`) se `open_checkpoint`
  fallisce, invece di fermarsi.
- **A6. IP alla punta del ramo.** `hdk_setup.sh` fa `git pull origin <ramo>` (r. 234): usa la punta del ramo al momento
  della corsa, non il commit fissato. Il piano lo sa e scrive il commit in `FNX|kit`; va solo confrontato con
  `6d32be97` quando arrivano le righe.

## Conteggio ed esito

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 0 | — |
| MEDIO | 0 | — |
| BASSO | 2 | R1, R2 |

**Esito: PULITO** (zero critici e zero alti provati). Restano due bassi (R1 ora limite e allarme; R2 disco nel costo e
nella tabella) da correggere o da motivare per scritto, e i punti aperti A1-A6 come prevenzioni gratis.

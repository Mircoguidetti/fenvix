# Fase 3a, giro 3: revisore esterno (istanza nuova di Claude, solo file e domanda)

- Commit del repository rivisto: `38bc419741481a8f5a8fe0cd79da49b509ed2bc7` (ramo `claude/agenti`)
- Codice di AWS usato come fonte: `aws/aws-fpga` commit `c0671419010779e0ebcc136987ba2c8fd167b063` (`/home/claude/ext/aws-fpga`)
- Conteggio per voto: **CRITICO 0, ALTO 3, MEDIO 0, BASSO 1**
- Giudizio: **NON PULITO**

Tutte le prove sono state fatte su copie in `/tmp/giro3-esterno/` (nessun file del repository cambiato, tranne
questo rapporto). Niente AWS, niente pacchetti installati, `sulla_macchina.sh` lanciato solo dal suo test.

## 1. Confermati (provati, vanno bene)

- `banco/prove.sh` (sulla copia in `/tmp/giro3-esterno/fase3a`): **19 su 19 passano**, in 36 s. Taratura uguale a
  quella del repo (1:5/3 2:6/4 4:8/6 8:12/10 16:20/18 32:36/34 64:68/66).
- `aws/test_aws_finto.sh`: OK. `aws/test_macchina.sh`: OK (nessun processo `sleep …; poweroff -f` rimasto dopo,
  controllato con `pgrep`). `conto/prova_otto.sh`: OK.
- `costo.py` e `costo.awk` danno lo stesso: tipico 60 min 2,0179 $ = 2,27 €; tetto 135 min 4,5402 $ = 5,10 €.
- `misura.c` + `piattaforma_vera.c` compilano e si collegano contro l'SDK al commit con gcc 13 e `-Werror`
  (anche con `-Wformat-truncation=2 -Wformat-overflow=2`); `libfpga_mgmt.a` contiene `fpga_dma_mem.o`, quindi il
  collegamento statico non chiede `LD_LIBRARY_PATH` (`ldd misura`: solo libc). Senza FPGA: "piattaforma non aperta", rc 1.
- Registri del generatore controllati su `cl_tst.sv`: 0x08 = {rd_resp_pend, rd_inp, wr_inp} (r. 468); 0x80 =
  `wr_cyc_count`, che conta i bresp (r. 667-671); `rd_timer` conta da `cfg_rd_go` finché `rd_inp || rd_resp_pend`
  (r. 1031-1035); sync mode `rd_cyc_count >= wr_cyc_count` (r. 1002-1009); indirizzo dei giri in OR,
  `wr_loop_count << shift` (r. 700, 728); dati = parola j della raffica = dato + j (r. 768, 785-788), come
  `disegno_giusto`; giri: con `cfg_wr_loop_iter = N` escono N scritture e N letture.
- Frequenza: `clk_main_a0` è fissa a 250 MHz su F2 (`hdk/docs/Clock_Recipes_User_Guide.md` r. 18 e 83), quindi
  `CICLO_NS = 4.0` è giusto.
- Formati letti dagli script: riga `AFI   0   agfi-…  loaded` (`fpga_local_cmd.c` r. 283) e `AFIDEVICE  0  0x1d0f  0xf001  DBDF`
  (r. 85-87) tornano con le regex/awk di `carica()`; DeviceId 0xF001 (`cl_dram_hbm_dma/design/cl_id_defines.vh`) e
  0xF002 (`cl_sde`); `fpga-load-local-image` è sincrono senza `-A` (`fpga_local_cmd_parse.c` r. 154); finestra HBM
  0x10_0000_0000 e registro 0x300 bit 2:1 (`cl_dram_hbm_dma/README.md` r. 73, 90).
- La sequenza `git init` + `git sparse-checkout set sdk shared developer_resources/runtime_ami_builder` + `fetch --depth 1`
  di un commit + `checkout FETCH_HEAD` funziona su un repo vuoto (git 2.43, provato con un repo locale): porta anche i
  file della radice (`release_version.txt`, che `mkall_fpga_mgmt_tools.sh` legge).
- Dati della fase 2 usati dal conto (34.865 parole; FPGA 3 manda 2.539-2.545 parole a ognuna delle altre 7) controllati
  in `fase2/risultati/a2-contatori-k96.txt` r. 4 (uguali in `k80`).
- Formula di `otto.py` e `otto.awk`: stessa formula del piano §5 (controllata a mano sul caso di `prova_otto.sh`).

## 2. Errori provati

### A1 — ALTO — gli strumenti dell'SDK compilati non girano: l'immagine FPGA non si carica, la corsa non misura niente

File: `lab/rtl-fpga/fase3a/aws/sulla_macchina.sh` r. 47-50 e 61-63; `misura/piattaforma_vera.c` r. 85.

`mkall_fpga_mgmt_tools.sh` compila ma **non installa** (lo fa `install_fpga_mgmt_tools.sh`, chiamato da
`sdk_setup.sh` → `sdk/sdk_install.sh` r. 58). In `fpga_mgmt_tools/src/` i comandi `fpga-load-local-image`,
`fpga-describe-local-image`, `fpga-clear-local-image` sono script di una riga che chiamano `fpga-local-cmd` **per nome,
dal PATH** (`fpga-load-local-image` r. 18: `fpga-local-cmd LoadFpgaImage "$@"`), e `fpga-local-cmd` è collegato in modo
dinamico a `libfpga_mgmt.so.1`, che sta in `sdk/userspace/lib/so/` (Makefile: `LDFLAGS_SHARED = -L$(LIB_SO_PATH)`).
`sulla_macchina.sh` non mette nel PATH `$STR` e non imposta `LD_LIBRARY_PATH`.

Prova (strumenti al commit c0671419, compilati con il loro script):
```
$ env -i PATH=/usr/bin:/bin ./fpga-describe-local-image -S 0 -H        → fpga-local-cmd: command not found   rc=127
$ env -i PATH=$PWD:/usr/bin:/bin ./fpga-describe-local-image -S 0 -H   → libfpga_mgmt.so.1: cannot open shared object file  rc=127
$ env -i PATH=$PWD:/usr/bin:/bin LD_LIBRARY_PATH=$PWD/../../lib/so ./fpga-describe-local-image -S 0 -H
                                                                      → Error: (20) pci-device-missing (cioè lo strumento gira)
```
E la funzione `carica()` vera, estratta da `sulla_macchina.sh` e lanciata con `STR` = cartella vera e PATH di sistema
(`/tmp/giro3-esterno/sonda1/h.sh`): `rc=1`, console `FNX|ERRORE|immagine agfi-09d63a981b83fa3ea non caricata:`,
`carica.log`: `fpga-load-local-image: line 18: fpga-local-cmd: command not found`.

Conseguenza sulla F2: tentativi 1 e 2 falliscono in `carica`, XDMA e M7 saltati ("tempo o immagine"), C1 fallisce allo
stesso modo, `FNX|FINE|…|pcim=no`: si paga la macchina (circa 30-40 min, ~1,3 € STIMATO) senza nessun numero. Lo stesso
difetto spegne il controllo dei contatori della shell: `pf_metriche` lancia `fpga-describe-local-image` per nome
(`piattaforma_vera.c` r. 85) e `sulla_macchina.sh` non imposta `FNX_CLI`, quindi ogni misura dà solo
`AVVISO|…contatori della shell non letti` e il controllo "contatore di errore salito → ERRORE" del piano §2 non scatta mai.
Unico caso in cui non succede: se la FPGA Developer AMI 1.19.5 avesse già `fpga-local-cmd` e la libreria installati nel
PATH. Non l'ho potuto verificare senza la macchina; la documentazione di AWS dice di usare `sdk_setup.sh` (che installa)
e una risposta AWS su re:Post (F1) dà "fpga-clear-local-image: command not found" finché non si fa `source sdk_setup.sh`.
I test non lo vedono perché `test_macchina.sh` usa strumenti finti (`FNX_STRUMENTI`) e un `misura` finto (`FNX_MISURA`).

Correzione: dopo r. 50, `export PATH=$STR:$PATH LD_LIBRARY_PATH=$A/sdk/userspace/lib/so${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}`
e `export FNX_CLI=$STR/fpga-describe-local-image` (oppure usare `static-fpga-local-cmd`, che viene compilato anche lui);
in `test_macchina.sh` un caso che esegue i veri script di `$STR` con il PATH di sistema e si aspetta
`pci-device-missing` (rc 20), non rc 127; un controllo in `sulla_macchina.sh` che si fermi con `ERRORE` se
`$STR/fpga-describe-local-image -S 0 -H` dà rc 127.

### A2 — ALTO — il conto a 8 FPGA prende i numeri di una corsa fallita, e python e awk danno risultati diversi

File: `lab/rtl-fpga/fase3a/conto/otto.py` r. 42-46 (`p50` prende la **prima** riga) e r. 56-60; `conto/otto.awk`
r. 11-14 (prende l'**ultima** riga); `aws/sulla_macchina.sh` r. 85-89 (dopo un errore rifà tutte le misure);
`misura/misura.c` r. 187-196 e 212-223.

`sulla_macchina.sh`, se il primo tentativo ha anche un solo `ERRORE`, rifà tutte le misure: sulla console ci sono due
serie di righe `FNX|M1|beat=1|…`, `FNX|M2|…`. `misura.c` stampa i numeri anche quando la misura è fallita: dopo un
errore a metà, `break` e poi `stampa(...)` con i campioni presi fino a lì; `metriche_ok` scrive l'`ERRORE` dei contatori
della shell **dopo** la riga del numero. Il piano §2 dice "se uno fallisce: riga FNX|ERRORE, niente numero": il numero
invece c'è, e `otto.py` / `otto.awk` ignorano le righe `ERRORE` e il campo `n=`.

Prova (controesempio, file `/tmp/giro3-esterno/otto/a.txt`: tentativo 1 con M1 250 e M2 503 cicli e una riga ERRORE,
`riprova`, tentativo 2 con M1 200 e M2 400, poi M3 e M4):
```
python3 conto/otto.py a.txt risultati/taratura.txt → M1 250 cicli, M2 503 … PCIM diretto: t_x(8) fra 7.87 e 17.78 µs
awk -f conto/otto.awk risultati/taratura.txt a.txt → PCIM diretto: t_x(8) fra 7.26 e 16.56 µs
```
Python usa il tentativo fallito, awk quello buono; nessuno dei due se ne accorge, e il "secondo modo indipendente" non
torna proprio nel caso per cui esiste la riprova. Vale anche per le righe di C1 (stessi nomi M1..M4).

Correzione: `misura.c` non stampa la riga del numero se in quella misura c'è stato un errore (o la marca, es.
`FNX|M1_SCARTATA|…`); `sulla_macchina.sh` mette un segno di tentativo nelle righe (come già fa con `_ALTRO`, es.
`FNX|M1|t2|…` o una riga `FNX|TENTATIVO|2`); `otto.py` e `otto.awk` usano solo l'ultimo tentativo finito senza
errori e si fermano (uscita 2) se trovano `ERRORE` nella serie usata o `n` diverso dai campioni chiesti; una prova in
`prova_otto.sh` con due tentativi.

### A3 — ALTO — il tetto si regge solo su programmi dentro la macchina: le protezioni esterne dichiarate dal piano non ci sono

File: `docs/rtl-fpga/fase3a/PIANO-3a.md` r. 142-143; `lab/rtl-fpga/fase3a/aws/lancia.sh` (tutto); `aws/sulla_macchina.sh`
r. 13-14.

Il piano dice: "Le quattro protezioni del piano (spegnimento automatico, allarme, script nel repo, budget) sono quelle
già usate per Vivado". Le quattro protezioni sono definite in `docs/rtl-fpga/PIANO-v3.md` r. 92: spegnimento
dall'interno; **allarme CloudWatch che la termina dopo le ore previste**; **script che vieta l'accensione se speso +
ore × prezzo supera il tetto**; **budget con azione al 100% che vieta nuove macchine**. Prova:
`grep -n -i "alarm\|cloudwatch\|allarme" lab/rtl-fpga/vivado-licenza/lancia.sh lab/rtl-fpga/fase3a/aws/*.sh` → nessuna
riga; `lancia.sh` non legge la spesa (nessuna chiamata `ce`); il budget è facoltativo (solo con `FNX_EMAIL`) e manda solo
email all'80% e al 100% (`--notifications-with-subscribers`, nessuna azione). Quindi oggi c'è una sola protezione: i due
freni `shutdown -h +120` e `poweroff -f`, tutti e due **programmi del sistema operativo della macchina**. Se il
sistema della macchina si blocca (per esempio un kernel panic o un blocco nel driver XDMA, che la corsa compila dal ramo
`master` di Xilinx e carica nel kernel, rischio R7 del piano), nessuno dei due parte e la f2.6xlarge resta accesa a
1,98 $/h finché Mirco non lancia `raccogli.sh` dopo 135 min (che la termina: `OLTRE`). Che il blocco avvenga non è
provato; è provato che la protezione esterna promessa dal piano manca e che la frase del piano è falsa.

Correzione (crea risorse nell'account: chiede il sì di Mirco): in `lancia.sh`, subito dopo l'accensione, un allarme
CloudWatch sull'istanza con azione `arn:aws:automate:us-east-1:ec2:terminate`, per esempio su
`StatusCheckFailed_Instance` (copre il blocco del sistema) e/o su `CPUUtilization` con periodo che scade al tetto;
`raccogli.sh` lo cancella nel controllo finale. Oppure correggere la frase del piano e dichiarare il rischio residuo.

### A4 — BASSO — M4: il piano promette il tempo fino all'ultima conferma in cicli, il codice non lo misura

File: `docs/rtl-fpga/fase3a/PIANO-3a.md` §2 tabella, riga M4 ("`wr_timer` … e il tempo fino all'ultima conferma
(0x80)"); `misura/misura.c` r. 246-250. Il codice stampa solo `wr_timer` (tempo di emissione, r. 674-678 di
`cl_tst.sv`: conta solo con `wr_inp`) e `ns_host` (orologio dell'host, con dentro le letture OCL dell'attesa). Il conto
usa `wr_timer`, quindi la banda di scrittura è quella di emissione; nessun numero è sbagliato, ma il punto del piano
non è fatto. Correzione: scrivere nel piano che il tempo fino all'ultima conferma è `ns_host` (orologio dell'host), o
misurarlo.

## 3. Aperti (da chiudere con un test; senza prova non sono rilievi)

- M6, BAR4 con write combining: fra le scritture (`fpga_pci_write_burst`, semplice ciclo di store,
  `fpga_pci.c` r. 435-452) e la rilettura non c'è `sfence`. Se il processore (AMD Milan) non svuota i buffer WC
  prima della lettura, il tempo dei 4 KB può essere più corto del vero e B_mmio più alta (conto "con l'host" ottimista).
  Il confronto del valore riletto copre solo l'ultima riga. Test: sulla F2, M6 con e senza `_mm_sfence()` prima della
  rilettura; consiglio di aggiungerlo comunque.
- gcc della Rocky 8.10 (8.5) con `-Werror -Wall -Wextra`: provato solo con gcc 13 (qui non c'è un gcc 8). Un avviso nuovo
  ferma la corsa (`fine gcc`). Test: compilare con gcc 8 (container Rocky 8), o togliere `-Werror` sulla macchina.
- Se la AMI ha già gli strumenti dell'SDK nel PATH, A1 non scatta (vedi A1). Test: sulla F2, `command -v fpga-local-cmd`.
- L_w = M2 − M1 − b(1) misura una conferma locale della shell, non il tempo in cui la scrittura arriva in memoria; il
  caso α = 0 di T_att lo compensa circa (mezzo viaggio di lettura in più), ma non è provato. Test: misura diretta di
  una FPGA che scrive e un'altra che legge (fase 4).
- Due nodi NUMA: con `numactl --membind=ALTRO` le pagine grandi riservate con `sysctl vm.nr_hugepages=8` possono essere
  tutte sul nodo 0 e `MAP_HUGETLB` fallisce (dà ERRORE, non un numero sbagliato). Atteso un solo nodo su f2.6xlarge.
- `FNX_SHA` corto: non ho verificato che `raw.githubusercontent.com` accetti un SHA abbreviato; usare l'SHA intero.

## Fonti

- Codice AWS al commit c0671419: `sdk/userspace/mkall_fpga_mgmt_tools.sh`, `install_fpga_mgmt_tools.sh`,
  `sdk/sdk_install.sh` r. 49-61, `fpga_mgmt_tools/src/Makefile`, `fpga_mgmt_tools/src/fpga-load-local-image` r. 18,
  `fpga_local_cmd.c` r. 85-87, 177-184, 283, `fpga_libs/fpga_dma/fpga_dma_mem.c` r. 62-131,
  `hdk/cl/examples/cl_dram_hbm_dma/design/cl_tst.sv`, `cl_dram_hbm_dma/README.md`, `hdk/docs/Clock_Recipes_User_Guide.md`,
  `hdk/docs/AWS_Shell_Interface_Specification.md` r. 245-304.
- [AWS re:Post: "help fpga-clear-local-image not found"](https://repost.aws/questions/QU15xukl_tSM6XAyVc-5m2mA/help-fpga-clear-local-image-not-found)
- [F2 SDK, documentazione: AFI Management Tools](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/sdk/userspace/fpga_mgmt_tools/README.html)

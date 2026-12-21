# Fase 3a, giro 5: revisore esterno (istanza nuova, solo file e domanda)

- Commit rivisto: `9c9541d3` (ramo `claude/agenti`), file `lab/rtl-fpga/fase3a/{misura,banco,aws,conto}/`, `costo.py`,
  `costo.awk`, `docs/rtl-fpga/fase3a/PIANO-3a.md`. Fonti: aws-fpga `c0671419` in `/home/claude/ext/aws-fpga`.
- Rilievi provati: **CRITICI 0, ALTI 0, MEDI 0, BASSI 2**. Aperti (senza prova): 5.
- Giudizio: **PULITO** (zero CRITICI e zero ALTI provati).
- La cartella `gstack/` non è stata letta prima di finire. Nessun file del repository è stato modificato, tranne questo
  rapporto. Prove fatte solo in `/tmp/giro5-esterno/`, su una copia, una alla volta.

## Prove rifatte (MISURATO su questa macchina, sulla copia)

| Prova | Esito |
| --- | --- |
| `banco/prove.sh` (output del build spostato in `/tmp/giro5-esterno/`) | 22 su 22, 28 s |
| `conto/prova_otto.sh` | `PROVA OTTO: OK` |
| `aws/test_aws_finto.sh` | `TEST AWS FINTO: OK` |
| `aws/test_macchina.sh` | `TEST MACCHINA: OK`; dopo, nessun `sleep …; poweroff -f` rimasto (`pgrep` vuoto) |
| I comandi git di `sulla_macchina.sh` r. 40-42, rifatti uguali contro GitHub (git 2.43.0) | rc 0, HEAD = `c0671419…`, cone mode, `release_version.txt` presente |
| `mkall_fpga_mgmt_tools.sh` in quel checkout sparso | rc 0, `lib/libfpga_mgmt.a` e `lib/so/` creati |
| `misura.c` + `piattaforma_vera.c` collegati con la riga gcc di `sulla_macchina.sh` r. 61-62 | collegato; `libfpga_mgmt.a` contiene `fpga_dma_mem_map_huge`, `fpga_pci_attach`, `fpga_pci_write_burst` (`nm`) |

## Confermati (controllati e giusti)

- **Registri del generatore** (`atg_registri.h`) contro `cl_tst.sv`: 0x08 bit 2:0 = `{rd_resp_pend, rd_inp, wr_inp}`
  (r. 468); 0x80 = `wr_cyc_count` che sale con `bvalid && bready` (r. 676-680); 0x88 = letture mandate; 0xa0 = raffiche
  di risposta finite (`rd_tag_free`); 0xf0 = cicli con `wr_inp`; 0xf8 = cicli con `rd_inp || rd_resp_pend` dal "via"
  (r. 1030-1035); 0x0c bit 1 = `cfg_read_reset` (r. 432); 0x14 col limite `NUM_RD_TAG` = 512 (r. 19, 397); il
  decodificatore guarda solo 8 bit di indirizzo (r. 349), e `cl_ocl_slv.sv` manda 0x000-0x0FF al generatore PCIM
  (`slv_sel = addr[24:8]`), 0x300 allo stato HBM (README r. 90, `cl_dram_hbm_dma.sv` r. 343).
- **Giri e indirizzi** di M3/M4: in modo giri le scritture finiscono a `wr_loop_count == 0xc0` (r. 699-703), le letture a
  `rd_loop_count + 1 == 0xc8` (r. 921-923): 512 raffiche; l'OR più alto è 511 << 12, quindi l'ultima raffica finisce
  esattamente a PA + 2 MiB (`nel_buffer`, r. 90-95). Conteggio in GB/s: byte / (cicli × 4 ns) = byte/ns, giusto.
- **Disegno dei dati**: parola j della raffica = dato + j (r. 768, 785: `+ i`, poi `+ DATA_DW` per beat), come
  `disegno_giusto`.
- **Orologio**: `clk_main_a0` fisso a 250 MHz su F2 (`hdk/docs/Clock_Recipes_User_Guide.md` r. 18 e 83), quindi
  `CICLO_NS = 4.0` è giusto per l'immagine pubblica; `cl_pcim_mstr` è su `clk_main_a0` (`cl_dram_hbm_dma.sv` r. 293).
- **Strumenti di AWS**: il formato delle righe `AFI` e `AFIDEVICE` (`fpga_local_cmd.c` r. 85, 279-283) è quello che
  leggono `grep`/`awk` di `carica()`; su F2 `-M` stampa le 4 chiavi lette da `pf_metriche` (`print_f2_metrics`,
  r. 217-224); il caricamento è sincrono per difetto (`fpga_local_cmd_parse.c` r. 155); `install_xdma_driver.sh -d 0xf001`
  accetta l'ID (regex `^0x[0-9A-Fa-f]{4}$`) e `set_common_env_vars.sh` non fallisce senza `hdk/` (`export` di una
  sostituzione fallita esce con 0).
- **Freno esterno**: con `--treat-missing-data notBreaching` e 24 punti su 24, la guida CloudWatch ("Configuring how
  CloudWatch alarms treat missing data") dice che, se nell'intervallo di valutazione ci sono almeno tanti punti veri
  quanti i periodi, i punti mancanti (anche gli ultimi, in ritardo) si ignorano: l'allarme scatta quando i 24 punti veri
  ci sono, circa 120-130 min dopo l'accensione. `notBreaching` è giusto per non scattare subito.
- **Costo**: f2.6xlarge 1,980 $/h on-demand Linux (vantage.sh, letto oggi), come in `costo.py`; `costo.py` e `costo.awk`
  leggono gli stessi tempi da `tetto.sh`. Il tetto di 135 min copre il caso peggiore (user-data partito a 15 min, freni
  interni a +120 dall'inizio dello user-data).
- **Conto a 8 FPGA**: scrittore più carico = FPGA 3, 17.788 parole su 34.865 (`fase2/risultati/a2-contatori-k96.txt`
  r. 4: coppie (3,x) fra 2.539 e 2.545), le altre insieme 17.077 < 17.788, quindi `W_MAX = 7 × 5.120 B` è giusto; il
  lettore più carico sta fra la media e 7 × la coppia massima; unità (B / (B/ns) = ns) giuste; la formula del margine
  `f × (periodo − t_x) / VCPL` è la stessa di `soglia.py` (`ammessa`, r. 46-47). python e awk danno lo stesso numero.

## Errori provati

### B1 (BASSO) — `conto/otto.py` r. 110 e `conto/otto.awk` r. 31: L_w negativo usato senza fermarsi

- Prova: righe con M1 p50 = 300 cicli e M2 p50 = 290 (cioè quello che `misura.c` r. 215-216 segnala solo con un
  AVVISO). Comando: `python3 conto/otto.py neg.txt risultati/taratura.txt` → `L_w -52 ns`, `PCIM diretto: t_x(8) fra
  6.80 e 16.48 µs`; `otto.awk` dà lo stesso. Il conto va avanti con un tempo di scrittura negativo.
- Peso: −52 ns su 6,80 µs (meno dell'1%) in questo esempio; il valore negativo è stampato nella riga "Ingressi", quindi
  si vede. Per questo BASSO.
- Correzione: se `m2 − m1 − b1 < 0`, scrivere `AVVISO` e usare L_w = 0 (o fermarsi con codice 2), nei due modi.

### B2 (BASSO) — `aws/sulla_macchina.sh` r. 103-107 con `misura/misura.c` r. 69, 398-399: AVVISO falso con due nodi NUMA

- Prova (lettura del codice): la chiamata `--solo M5,M1,M2,M3,M4` finisce con M4, che scrive 0x14 = 0
  (`prepara(…, 1, …)`, r. 82 e 233). La chiamata `M1_ALTRO/M2_ALTRO` (r. 107) parte senza ricaricare l'immagine, quindi
  `misura` legge 0x14 = 0 e stampa "0x14 alla partenza = 0 invece di 31: il generatore potrebbe non essere quello del
  commit c0671419". È falso. Nessun numero sbagliato: `volo_prima = 32` fa fare la lettura da buttare, che è prudente.
- Solo se M9 vede due nodi (atteso uno).
- Correzione: stampare l'AVVISO solo quando l'immagine è stata appena caricata (per esempio con un'opzione
  `--appena-caricata`), oppure chiamare `carica` prima della corsa sull'altro nodo.

## Aperti (senza prova: da chiudere con un test o con la corsa)

1. **Versione di git sull'AMI.** `mkall_fpga_mgmt_tools.sh` r. 64 fa `source "$TOP/../../release_version.txt"`, un
   file nella radice del repository. `git sparse-checkout set` lo porta solo in cone mode, che è il modo per difetto da
   git 2.37. Con git 2.43 (qui) funziona (provato); EL 8.10 ha git 2.43.5 (AlmaLinux ALSA-2024:4084). Ma la versione di
   git dentro l'AMI 1.19.5 non l'ho potuta vedere. Con git < 2.37 l'SDK non si compila e la corsa finisce con
   `ERRORE|strumenti SDK non compilati` (circa 10 min pagati, nessun numero). Chiusura a costo zero: `git sparse-checkout
   set --cone …` (oppure controllare `release_version.txt` dopo il checkout e scrivere ERRORE chiaro).
2. **M1 e M2 non leggono dati nello stesso stato di cache.** M1 legge una riga appena scritta dalla CPU
   (`scrivi_disegno`, r. 184, ancora nella cache della CPU); la lettura dentro M2 legge una riga scritta dalla scheda.
   Se le due letture costano diverso, L_w = M2 − M1 − b(1) esce più grande o più piccolo del vero (vedi B1). Anche L_r
   (da M1) rappresenta il caso "dato scritto dalla CPU", mentre nel modo PCIM diretto il dato lo scrive un'altra FPGA.
   Test sulla corsa: una variante di M1 che legge una riga scritta prima dalla scheda (una corsa di sola scrittura,
   poi una di sola lettura).
3. **`awready` basso della shell vera** (il generatore passa a WR_DAT su `awready`, non su `awvalid && awready`,
   `cl_tst.sv` r. 584-590, 727-732): già scritto come aperto nel piano; si chiude solo sulla F2 (M4 controlla che 0x80
   arrivi a 512).
4. **M7 non guarda se l'HBM è pronta** prima del DMA a 0x10_0000_0000 (`misura.c` r. 338), mentre M6 lo fa (r. 287). Se
   non lo è, il DMA può andare in timeout e lasciare il bus PCIS fermo. Tocca solo M7 (poi C1 ricarica un'altra
   immagine). Correzione semplice: lo stesso controllo di 0x300 di M6.
5. **Console dopo la cancellazione**: se `raccogli.sh` arriva più di 15 min dopo `FNX|FINE|`, la macchina è già
   cancellata; per quanto `get-console-output` resti leggibile non è documentato (già aperto nel piano).

## Cosa NON ho verificato

- Niente su AWS vero (vietato): versione di git e di gcc dell'AMI, posti liberi, ora vera dell'allarme, formato vero
  della console.
- Il modello della shell PCIM (`awready`, buffer, ordine delle risposte): non c'è in Verilator.
- `install_xdma_driver.sh` non è stato eseguito (fa `sudo make install`).

Fonti: [vantage.sh f2.6xlarge](https://instances.vantage.sh/aws/ec2/f2.6xlarge);
[CloudWatch, missing data](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/alarms-and-missing-data.html);
[AlmaLinux ALSA-2024:4084 (git 2.43.5 el8_10)](https://errata.almalinux.org/8/ALSA-2024-4084.html).

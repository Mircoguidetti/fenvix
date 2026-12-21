# Fase 3a, giro 4: revisore esterno (istanza nuova, solo file e domanda)

- **Commit rivisto:** `0bb2d7f4` (`lab/rtl-fpga/fase3a/` e `docs/rtl-fpga/fase3a/PIANO-3a.md`).
- **Conteggio per voto (errori provati):** CRITICO 0, ALTO 2, MEDIO 0, BASSO 0.
- **Giudizio: NON PULITO** (2 ALTI provati).
- Prove tutte in `/tmp/giro4-esterno/`, a 0 €. Nessun file del repository cambiato tranne questo. Niente AWS, niente
  pacchetti, niente FPGA. I rapporti di `gstack/` li ho letti solo alla fine. Così ho visto che l'ALTO 2 l'aveva già
  trovato anche `04-review-giro4.md` (il suo ALTO 1). L'ho riprovato da solo con un test mio, qui sotto. L'ALTO 1 lì
  non c'è.

## Errori provati

### ALTO 1. `raccogli.sh` scambia `FNX|FINE_MISURA` per la fine della prova e termina la macchina mentre misura ancora

- **Dove:** `lab/rtl-fpga/fase3a/aws/raccogli.sh` r. 30 (`grep -q 'FNX|FINE' <<<"$C" && break`) e r. 46
  (`! grep -q 'FNX|FINE' $W/console-$ID.txt`).
- **Perché:** `misura.c` r. 433 stampa `FNX|FINE_MISURA|errori=...` alla fine di **ogni** chiamata di misura.
  `sulla_macchina.sh` fa più chiamate: le misure PCIM (r. 95, fino a 2 tentativi), poi `ALTRO`, M7 e C1. La riga
  `FNX|FINE|...` dice che la prova è finita, ma esce solo alla fine (r. 22). `'FNX|FINE'` è anche l'inizio di
  `'FNX|FINE_MISURA'`. Quindi `raccogli.sh` vede "finita" appena termina la prima chiamata, e va dritto a
  `terminate-instances` (r. 53-55).
- **Prova (comando eseguito):** ho usato un `aws` finto (`/tmp/giro4-esterno/prova-fine/bin/aws`), con la macchina
  accesa da 25 min. La console, come sarebbe dopo la chiamata PCIM e con l'installazione di XDMA in corso:
  `FNX|INIZIO|...`, `FNX|M1|beat=1|...`, `FNX|FINE_MISURA|errori=0`, `FNX|M9|...` (nessun `FNX|FINE|`). Uscita del
  vero `raccogli.sh`:
  ```
  == termino i-0finto
  shutting-down
  terminata
  ...
  CONTROLLO: riga FNX|FINE assente: la prova non è arrivata alla fine
  ```
  e nel registro delle chiamate c'è `ec2 terminate-instances --instance-ids i-0finto`. Con la correzione qui sotto
  (copia in `/tmp/giro4-esterno/prova-fine/fix/`), la stessa console dà `== NON ANCORA FINITA: rilancia raccogli.sh
  fra 10 min` e 0 terminazioni.
- **Effetto sulla corsa vera:** `lancia.sh` r. 120 dice a Mirco di lanciare `raccogli.sh` "fra circa 25 min", cioè
  proprio mentre gira la chiamata PCIM o XDMA/M7. Poi `raccogli.sh` aspetta fino a 10 min e controlla ogni 30 s. Basta
  che una qualsiasi `FINE_MISURA` arrivi prima della fine vera, e la macchina viene terminata:
  - M7 (il driver XDMA) va perso;
  - C1 non parte;
  - se il tentativo 1 di PCIM è fallito, il tentativo 2 si interrompe a metà, e non resta nessun numero di M1-M5.
  Non è un numero sbagliato in silenzio: la riga di controllo dice "assente". Ma la corsa pagata va persa, in parte o
  tutta, e va rifatta. I test non lo vedono: in `test_aws_finto.sh` (r. 70, 80) nessuna console contiene
  `FINE_MISURA`.
- **Correzione:** cercare la riga intera, con la barra dopo: `grep -qF 'FNX|FINE|'` alle r. 30 e 46, come fa già la
  r. 62. Aggiungere un caso in `test_aws_finto.sh` con `FNX|FINE_MISURA|errori=0` e senza `FNX|FINE|`: lì la
  macchina **non** deve essere terminata.

### ALTO 2. Se la terminazione fallisce, il freno esterno viene cancellato lo stesso

- **Dove:** `aws/raccogli.sh` r. 54-58 e `aws/lancia.sh` r. 125-128.
- **Perché:** dopo `terminate-instances`, `raccogli.sh` cancella l'allarme `fnx-fase3a-$ID` **senza controllare** che
  la terminazione sia riuscita (anche `wait instance-terminated` può fallire). `lancia.sh` fa lo stesso dopo "la prova
  non è partita in 15 min": stampa "terminazione NON riuscita" e poi cancella l'allarme. Questo è proprio il caso in
  cui lo user-data non è partito, quindi `shutdown` e `poweroff -f` non ci sono. L'allarme è l'unico freno rimasto, e
  viene tolto. Una macchina da 1,98 $/h resta accesa senza limite (piano sez. 4, punto 2: il freno esterno deve
  reggere anche se la macchina è bloccata).
- **Prova (comando eseguito):** con l'`aws` finto, `terminate-instances` risponde `RequestLimitExceeded` (codice 254)
  e `wait instance-terminated` 255. La console ha `FNX|FINE|`. Uscita del vero `raccogli.sh`: `== termino i-0finto`,
  `allarme fnx-fase3a-i-0finto cancellato`, `macchine della prova non terminate: 1`. Nel registro del finto c'è
  `delete-alarms` (riga `cancellato` in `/tmp/giro4-esterno/prova-fine/allarme.log`). Per `lancia.sh` l'ho letto nel
  codice: r. 125-126 terminazione con `|| echo`, poi r. 128 `delete-alarms` senza condizione.
- **Perché ALTO:** basta un solo errore passeggero dell'API, nel ramo "prova mai partita", per finire senza nessun
  freno. Si spende oltre il tetto di 5,10 € senza limite, e lo dice solo un messaggio a schermo.
- **Correzione:** cancellare l'allarme solo se lo stato letto dopo è `terminated` (o se
  `wait instance-terminated` riesce). Altrimenti lasciarlo e scrivere "allarme lasciato: la terminerà da fuori". Un
  caso in `test_aws_finto.sh` con la terminazione che fallisce: l'allarme deve restare.

## Confermati (con la prova)

- `banco/prove.sh` su una copia: **22 su 22 PASSA** (28 s), taratura `1:5/3 … 64:68/66`, uguale a
  `risultati/taratura.txt`. `aws/test_aws_finto.sh`: OK. `aws/test_macchina.sh`: OK, user-data 9.685 byte. Nessun
  `sleep …; poweroff -f` rimasto acceso dopo il test (`pgrep`). `conto/prova_otto.sh`: OK.
- **Il ramo che i test saltano (`FNX_AWS_FPGA` vuoto), rifatto davvero:** sono gli stessi comandi di
  `sulla_macchina.sh` r. 40-42, da GitHub, con git 2.43.0. Lo sparse checkout scarica il commit `c0671419…`, con
  `release_version.txt` alla radice (lo chiede `mkall_fpga_mgmt_tools.sh`). `mkall_fpga_mgmt_tools.sh` finisce con
  codice 0 sull'albero ridotto. `misura.c` e `piattaforma_vera.c` si compilano e si collegano con i flag della r. 61-62
  (`libfpga_mgmt.a` contiene `fpga_dma_mem_map_huge`, `fpga_pci_write_burst`, `fpga_pci_peek`, `fpga_mgmt_init`).
  Senza FPGA il programma si ferma con `FNX|ERRORE|piattaforma non aperta`.
- `install_xdma_driver.sh` sull'albero ridotto: `set_common_env_vars.sh` usa `realpath -s hdk/common/shell_stable`,
  una cartella che non c'è. Provato: `realpath -s` risponde con codice 0, quindi non si ferma lì.
- Il formato degli strumenti di AWS corrisponde a quello che leggono gli script:
  - righe `AFI` e `AFIDEVICE` (`fpga_local_cmd.c` r. 39, 85, 283-287);
  - righe `pcim-write-count=`, `pcim-read-count=`, `pcim-range-error-count=`, `pcim-axi-protocol-error-count=` di
    `-M` sulla F2 (r. 217-224). `pcim-range-error=` (r. 108) non viene confuso, perché dopo `error` viene `=` e non
    `-count`.
- `cl_dram_hbm_dma`, come lo usa `misura.c`:
  - il generatore PCIM è a OCL 0x000-0x0FF (`cl_ocl_slv.sv` r. 163, 308);
  - 0x300 bit 2:1 = "HBM pronta" (`cl_hbm_wrapper.sv` r. 236-252);
  - HBM a 0x10_0000_0000 di BAR4 (README r. 72-73);
  - DeviceId 0xF001, e 0xF002 per `cl_sde`.
- Il generatore (`cl_tst.sv`):
  - `rd_timer` si azzera al "via" e conta finché le letture sono in corso o in attesa (r. 1031-1035);
  - `wr_cyc_count` conta le `bresp` (r. 666-671);
  - il modo con l'ID che sale è sempre acceso (r. 928), con i tag che girano fino a 0x14 (r. 940), quindi le letture
    in volo restano limitate.
- **Allarme CloudWatch:** con `notBreaching` e 24 punti su 24, l'allarme scatta appena ci sono 24 punti veri. La guida
  AWS ("Configuring how CloudWatch alarms treat missing data") dice: se nell'intervallo valutato ci sono almeno N punti
  veri, il modo di trattare i punti mancanti "is ignored". Quindi il ritardo dell'ultimo punto non lo blocca. ARN
  `ec2:terminate` e ruolo `AWSServiceRoleForCloudWatchEvents` con il comando giusto (guida "Stop, terminate, reboot,
  or recover an EC2 instance").
- **Costo** (`costo.py`): 60 min × 2,0179 $/h = 2,27 €; 135 min = 5,10 €. Rifatto a mano: torna.
- **Conto a 8 FPGA** (`otto.py`/`otto.awk`):
  - unità giuste (GB/s = byte/ns);
  - L_w + L_r = M2 − b(1), quindi la somma non dipende da M1;
  - W_MAX = 7 × 5.120 B è davvero lo scrittore più carico. Dati di `a2-contatori-k96.txt` (uguali in k80): la FPGA 3
    manda 17.788 parole; tutte le altre insieme ne mandano 34.865 − 17.788 = 17.077, cioè meno;
  - R fra la media (8.716 B) e 7 × 5.120 B: limiti validi;
  - il margine `f·(periodo − t_x)/VCPL` dà 1,40 a 2 µs con k80 a 250 MHz, come la fase 2.

## Aperti, da chiudere con un test (non provati: senza voto)

1. **`awready` basso dalla shell.** Nel generatore `awvalid` va in un registro (r. 761) mentre lo stato cambia già su
   `awready` (r. 613-618). Con `awready` basso al momento sbagliato, l'AW può partire due volte o sparire. Fra il
   generatore e la shell c'è un `axi_register_slice` (`cl_pcim_mstr.sv` r. 89). Se la shell lo riempie, M4 e M2
   possono rompere PCIM. Si vedrebbe (contatori ed ERRORE), ma M4 è un ingresso obbligatorio del conto, e C1 usa lo
   stesso generatore. Si chiude solo sulla F2, oppure con un banco che modelli la fetta di registri.
2. **M1 legge righe sporche nella cache della CPU** (scritte da `scrivi_disegno`); M2 legge righe scritte dalla
   scheda. Lo stato della cache è diverso, quindi T_att (che usa L_r = M1) può essere un po' sbagliata. La somma
   L_w + L_r no. Si chiude sulla F2, con una variante di M1 su righe scritte prima dalla scheda.
3. **Console dopo la cancellazione:** non ho trovato una fonte che dica per quanto tempo `get-console-output` risponde
   per una macchina già terminata. Se Mirco lancia `raccogli.sh` molto dopo lo spegnimento da solo (`FINE` + 15 min),
   le righe potrebbero non esserci più.
4. **Ritardo dell'allarme:** con il monitoraggio base, il 24° punto arriva qualche minuto dopo la fine del suo
   periodo. Se si somma l'allineamento ai 5 min, lo scatto può cadere verso i 125-136 min. Non l'ho misurato.
5. R6 del piano (che l'immagine pubblica sia fatta con questo `cl_tst.sv`): resta aperto come scritto.

## Giudizio

**NON PULITO**: 0 CRITICI, 2 ALTI provati (ALTO 1 nuovo; ALTO 2 trovato anche da `04-review-giro4.md`).
Correzioni: pochi caratteri in `raccogli.sh` (ALTO 1) e una condizione prima di `delete-alarms` in `raccogli.sh` e
`lancia.sh` (ALTO 2), ognuna con il suo caso in `test_aws_finto.sh`. Le correzioni vanno a un revisore nuovo.

Fonti web: [CloudWatch, azioni EC2](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/UsingAlarmActions.html),
[CloudWatch, dati mancanti](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/alarms-and-missing-data.html),
[get-console-output](https://docs.aws.amazon.com/cli/latest/reference/ec2/get-console-output.html).

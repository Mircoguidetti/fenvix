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
  - un core = circa 2.300 LUT di logica, 3.045 LUT come memoria, 356 FF, 20 BRAM da 36 Kb, 1 DSP;
  - 64 core = circa 341.000 LUT (26% dei 1.303.680 della VU47P) e 1.280 BRAM (63% di 2.016). I totali della VU47P sono
    MISURATI da Vivado su `xcvu47p` nella prova licenza (`vivado-licenza/risultati/righe-fnx.txt`: 1.303.680 LUT, di cui
    600.960 usabili come memoria, 2.016 BRAM, 960 URAM); le LUT come memoria dei 64 core sono 194.880, il 32%. Il conto è
    in `risultati/stima-yosys.txt`, rifatto a mano: (2.288 + 3.045) × 64 = 341.312;
  - la rete e la macchina (non contate da questa stima) aggiungono circa 180 LUT per core, misurato dai revisori con
    `fnx_macchina` 2 × 2: circa 353.000 LUT, il 27%;
  - quindi 8 × 8 dovrebbe stare nella CL. La parte presa dalla shell non è contata: la zona della CL (`pblock_CL`) si
    legge solo dopo il collegamento con la shell, quindi la dice `rapporti.tcl` su post_opt (§4 passo 6).
- NON verificato, e non si può gratis:
  - che XSIM compili il nostro RTL e il test;
  - quanto va veloce XSIM su 64 core;
  - quanto dura la build di Vivado;
  - se la CL sta in 250 MHz.
  Lo dicono le righe `FNX|` della corsa.

## 1. Perché a pagamento

XSIM, Vivado e la licenza per la VU47P ci sono solo sulla FPGA Developer AMI. Questa macchina non ha Vivado.
- La licenza su una macchina normale (`docs/rtl-fpga/vivado-licenza/RISULTATI.md`, m7i.4xlarge con la stessa immagine,
  Vivado 2025.2): MISURATA per la sintesi, DEDOTTA con forza per l'implementazione (report finali scritti dopo il
  collegamento, r. 8-10 di quel file).
- Il kit supporta 2025.2 (`supported_vivado_versions.txt`).

## 2. Una macchina sola, due comandi per Mirco

Una sola m7i.4xlarge fa le due cose, nell'ordine chiesto: **prima la simulazione con il kit, poi la sintesi**.
Una macchina sola costa un avvio e una preparazione del kit invece di due, e Mirco incolla 2 comandi invece di 4.

| # | Comando di Mirco (CloudShell) | Cosa fa |
| --- | --- | --- |
| 1 | `export FNX_SHA=<commit>; curl -fsSL .../lab/rtl-fpga/fase3/aws/lancia.sh \| bash` | come la 3a: controlli, macchina che si cancella da sola, allarme che la termina da fuori, attesa di `FNX\|INIZIO` |
| 2 | `export FNX_SHA=<commit>; curl -fsSL .../raccogli.sh \| bash` (con `export`, perché si incolla ore dopo in una sessione CloudShell nuova; quando si vuole fra le ore che stampa il comando 1 (fine più presto, controllo a 2 h, ora limite, tetto: §4); se la corsa non è finita lo dice, mostra a che punto è e si rilancia più tardi) | salva la console, termina, cancella l'allarme, controlla che non resti niente, stampa le righe `FNX\|` da incollare in chat |

La sintesi parte anche se la simulazione trova un errore. È una scelta "decisa da Claude, da rivedere":
- la frequenza e il posto non dipendono da un errore di protocollo del ponte, e sono la domanda principale;
- fermarsi costerebbe un altro avvio, cioè un'altra corsa.

La simulazione ha un tempo massimo suo (§4), così non mangia il tempo della sintesi.

## 3. File (tutti nuovi, in `lab/rtl-fpga/fase3/aws/`; i modelli della 3a non si toccano)

| File | Da dove | Cambi |
| --- | --- | --- |
| `tetto.sh` | `fase3a/aws/tetto.sh` | tempi della §4 |
| `lancia.sh` | `fase3a/aws/lancia.sh` | tipo m7i.4xlarge; disco gp3 da 200 GB (`VolumeSize`, che la 3a non passava); user-data piccolo che scarica `sulla_macchina.sh` al commit e ne controlla lo sha256, così il limite di 16 KB non conta più; le ore per `raccogli.sh` contate dall'accensione (`LaunchTime`), come l'allarme; etichetta `fase3-p10`; allarme `fnx-p10-<id>`; elenco dei file; messaggio di quota Standard (16 vCPU su 64); controllo che il tetto stia sotto il limite degli allarmi CloudWatch (periodi × 300 s ≤ 1 giorno) |
| `raccogli.sh` | `fase3a/aws/raccogli.sh` | etichetta, allarme, cartella; stampa anche le ultime righe di avanzamento; il riassunto non si taglia più a 150 righe (le ultime sono i risultati); se la macchina è già cancellata prova a leggere la console anche senza `--latest` prima di dire che le righe sono perse |
| `sulla_macchina.sh` | `fase3a/aws/sulla_macchina.sh` + la ricerca di Vivado di `vivado-licenza/sulla_macchina.sh` | passi della §4 |
| `rapporti.tcl` | nuovo | apre i DCP della build e scrive tempi e risorse (la build di AWS scrive solo i 10 percorsi peggiori): post_synth (risorse sul chip intero), post_opt (risorse dentro `pblock_CL`, cioè quanto resta alla CL), per i tempi l'ultimo che c'è fra post_route, `post_route.VIOLATED` (il nome che la build usa quando i tempi non tornano, `build_level_1_cl.tcl` r. 139-144), post_phys_opt e post_place; se un DCP non si apre (scritto a metà quando il tempo massimo ha fermato Vivado) passa al seguente |
| `kit/fnx_cl_f2_base_test.sv` | nuovo | il test della simulazione (§5); il nome è quello che si aspetta il `Makefile.tests` della cartella creata da `create_new_cl.py` |
| `kit/registra.cpp`, `kit/fai_traccia.py` | nuovi | registrano le chiamate dell'host nel banco di P9 e scrivono la traccia (§5) |
| `kit/traccia.txt.gz` | generato e messo nel repo | la traccia |
| `stima_yosys.sh` | nuovo | la stima delle risorse qui sopra |
| `costo.py`, `costo.awk` | dalla 3a | il costo (§4), due modi, tempi letti da `tetto.sh` |
| `test_aws_finto.sh`, `test_macchina.sh`, `kit/test_kit.sh` (con `kit/tb_finto.sv` e `kit/prova_test.py`) | dai test della 3a, più il test del test SV | prove gratis (§6) |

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
| 2 | Vivado (`settings64.sh`, con `bash -lc` come nella prova licenza); Python ≥ 3.10, che gli script del kit chiedono (`User_Guide_AWS_EC2_FPGA_Development_Kit.md` r. 201-205): se `python3` è più vecchio si cerca `python3.12`, `3.11`, `3.10` e lo si mette primo nel PATH con un collegamento in una nostra cartella; se non c'è nessuno, `dnf -y install python3.11` (AppStream di Rocky 8, come fa `hdk_setup.sh` per `git-lfs`, r. 75-87); se anche così manca, la simulazione si salta e la build va avanti (parte con Python 3.6; sotto 3.7 il suo pacchetto finale esce con un errore dopo Vivado, quindi l'esito del passo 5 si giudica dai DCP che ci sono, non dal codice di uscita); i file delle IP rimasti puntatori LFS fanno saltare solo la simulazione, perché la build non li legge; se invece manca `hdk/common/ip/VIVADO_VERSION` o non dice 2025.2, `hdk_setup.sh` esce (r. 242-249) prima di esportare `HDK_IP_SRC_DIR` e `HDK_BD_*` (r. 257-259), che `build_all.tcl` vuole: la corsa si ferma lì (rilievo R3 del revisore esterno, giro 1 del codice); `aws-fpga` al commit (hdk, shared, sdk/userspace); `source hdk_setup.sh` dalla radice del clone (file della shell da S3, 9 MB; IP con LFS 0,670 GB e HLx 0,087 GB, circa 0,76 GB: misurati dai revisori dei giri 2 e 3; `wget`, che `hdk_setup.sh` usa (r. 203, 208), si controlla prima e, se manca, `dnf -y install wget`, perché senza `hdk_setup.sh` esce prima di esportare le variabili che la build vuole; `hdk_setup.sh` non controlla l'esito di `git lfs pull`, quindi lo script controlla da sé che `hdk/common/ip/VIVADO_VERSION` dica 2025.2 e che i file delle IP non siano puntatori LFS); in `FNX\|kit`: commit delle IP, versione di Vivado e di Python (letta nella stessa shell che lancia `make`, dopo `settings64.sh` e `hdk_setup.sh`), spazio libero sul disco (`df`). `hdk_setup.sh` vale solo con `source`: ogni passo lungo è un `bash -lc` sotto `timeout` che rifà `source settings64.sh` e `source hdk_setup.sh -s` (senza download) | 30 min, per tutto il passo: `dnf`, clone e `hdk_setup.sh` prendono ognuno al più quello che resta | 5-15 min | clone qui: pochi secondi; LFS e file della shell sono centinaia di MB (non misurato) |
| 3 | CL nuova con `create_new_cl.py`, lanciato dentro il clone di `aws-fpga` (cerca il modello dalla radice git della cartella corrente, r. 28-44), nostri file in `design/`, test in `verif/tests/`, traccia decompressa; `CL_DIR` esportata; `make` lanciato da `$CL_DIR/verif/scripts` e la build da `$CL_DIR/build/scripts` (`aws_build_dcp_from_cl.py` controlla che la cartella corrente stia dentro `CL_DIR`, r. 321, e poi Vivado legge `build_all.tcl` dalla cartella corrente: lanciata da `$CL_DIR` la build muore, provato dai revisori del giro 2 con un Vivado finto) | 2 min | 1 min | copie |
| 4 | **simulazione**: `make fnx_cl_f2_base_test` con XSIM (prima volta: compila le IP della CL per XSIM) | 180 min | 30-120 min | compilazione delle IP non pubblicata; il test fa circa 1,5 milioni di cicli (§5, MISURATO sul banco finto) a una velocità di XSIM non nota |
| 5 | **build**: `aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell --no-encrypt -t fnx` (etichetta fissa `fnx`, così i DCP si chiamano `fnx_cl_f2.fnx.<passo>.dcp`; ricette di clock predefinite: `clk_main_a0` = 250 MHz). Senza cifratura perché con la cifratura gli errori di sintesi "do not provide meaningful information" (`hdk/README.md` r. 113) e il nostro RTL non è mai passato da Vivado; l'AFI, che vuole la cifratura, non è in questa corsa | 960 min (16 h) | 5-11 h | `PIANO-v4.md` r. 379-381: 11 h per sintesi, tetto 16 h; la CL è il 27% delle LUT |
| 6 | `rapporti.tcl`, dopo la fine della build (anche se finisce per il tempo massimo), sui DCP che ci sono: post_synth, post_opt e, per i tempi, l'ultimo che c'è nell'ordine post_route, `post_route.VIOLATED`, `post_phys_opt`, `post_place` (`build_level_1_cl.tcl` r. 99-144: se il tempo massimo scade durante il routing, i tempi di prima del routing restano); in più sulla console la riga `Slack` di ogni `*_timing.rpt` che la build ha scritto; righe `FNX\|util`, `FNX\|util_cl`, `FNX\|tempi`, `FNX\|percorso`. Mai due Vivado insieme (memoria e licenza) | 35 min | 15-30 min | apertura di tre DCP |
| 7 | `FNX\|FINE\|righe=\|errori=`; poi resta accesa fino al tetto (o fino a `raccogli.sh`) | — | — | — |

Tempi in `tetto.sh`:
- `TETTO_MIN=1260` (21 h dall'avvio). La somma dei massimi dei passi 1-6 è 5 + 30 + 2 + 180 + 960 + 35 = 1.212 min
  (ogni `dnf` e il clone stanno dentro i 30 min del passo 2, il passo 1 dentro i suoi 5); con i minuti che
  `timeout -k` concede (2 ai passi 2, 4, 5, 6 e 1 al passo 3) fa 1.221; con l'avvio (fino a 15 min, `AVVIO_MIN`)
  1.236; restano 24 min di margine (rilievi bassi del giro 1 del codice: prima il conto lasciava fuori i `dnf`).
  Il passo 1 e lo scaricamento di `sulla_macchina.sh` nello user-data hanno ognuno un `timeout` esterno di 5 min
  (`curl -m` vale per ogni tentativo, non per la somma: rilievo B2 di gstack e nota del revisore esterno, giro 3); lo
  scaricamento dello user-data sta dentro l'avvio (`AVVIO_MIN`), e lo spegnimento conta dallo user-data, quindi il
  caso più lento finisce 5 + 1.221 = 1.226 min dopo l'inizio dello user-data, e lo spegnimento programmato è a 1.260. L'allarme CloudWatch a 252 periodi da 300 s fa 75.600 s, sotto il
  limite di un giorno (86.400 s).
- `AVVIO_MIN=15`.
- `TIPICO_MIN=600`.
- Dopo `FNX|FINE` la macchina **resta accesa fino al tetto**, come nella prova licenza (`vivado-licenza/sulla_macchina.sh`,
  ultima riga): niente `DOPO_FINE_MIN`. Il motivo: la fine attesa cade in una finestra di circa 8 h (6-14 h) e i
  risultati sono solo sulla console; AWS non documenta che la console resti leggibile dopo la cancellazione (nella 3a
  `raccogli.sh` l'ha letta con la macchina in spegnimento, `fase3a/RISULTATI.md`). Con un'attesa breve i risultati si
  perderebbero se Mirco arriva tardi (rilievo alto del giro 2). `raccogli.sh` la termina appena la trova finita.

Nel caso più lento (tutti i passi al massimo, più i minuti che `timeout -k` concede) `FNX|FINE` arriva
verso 1.221 min dall'inizio dello script e lo spegnimento a 1.260; l'allarme conta dall'accensione, che è al più 15 min
prima. Le ore che `lancia.sh` stampa sono contate dall'accensione (`tetto.sh`):
- `PRESTO_MIN=360`: da quando ha senso lanciare `raccogli.sh` se va tutto bene (la fine attesa più presto);
- un controllo a 120 min: se qualcosa si ferma presto (XSIM o la sintesi che non compilano) `FNX|FINE` arriva prima e
  la macchina resta accesa senza lavoro fino a `raccogli.sh`; `lancia.sh` lo dice e stampa l'ora del controllo, che
  non tocca niente se la corsa non è finita (rilievo R1, MEDIO, del revisore esterno, giro 1 del codice);
- `LIMITE_MIN=1215`: ora limite;
- la regola per Mirco: se a 14 h dall'accensione `raccogli.sh` dice che non è finita, lo si rilancia all'ora limite
  e, se ancora non è finita, subito di nuovo ogni volta che finisce (aspetta 10 min per volta) fino al tetto
  (accensione + 1.275 min, cioè avvio + tetto, l'ora che `lancia.sh` stampa): la macchina è nel caso più lento e le righe arrivano negli ultimi minuti. Alzare il tetto al
massimo dell'allarme (1.440 min, 288 periodi da 300 s = 86.400 s) darebbe 219 min di finestra (1.440 − 1.221) ma 2,8 € in più (180 min a 0,94 €/h): non lo faccio, perché il caso lento è
quello in cui tutti i passi arrivano al loro massimo insieme. Deciso da Claude, da rivedere.

Il tetto vale dall'avvio: niente supera le 21 h. Se `raccogli.sh` non arriva entro il tetto, la macchina si cancella
da sola e le righe si perdono.

**Costo (STIMATO, `costo.py`, rifatto in `costo.awk`, stesso risultato):** macchina 0,8064 $/h, disco gp3 da 200 GB,
IPv4, cambio 1,0855 e IVA 22%, cioè circa 0,94 €/h:
- fine più presto (6 h) con `raccogli.sh` subito dopo: 5,62 €;
- tipico (10 h): 9,37 €; la somma dei tempi attesi dei passi 0-6 dà 6-14 h, cioè fino a circa 13 €; ogni ora in più
  prima di `raccogli.sh` costa 0,94 €;
- tetto (21 h più i 15 min dell'avvio, se `raccogli.sh` arriva solo alla fine): 19,90 €.

Il disco gp3 si porta a 200 GB (nella 3a era 120 GB; lo spazio libero dell'immagine non è noto e una build della VU47P
scrive molti GB); `FNX|kit` dice con `df` se il file system è cresciuto davvero. È dentro il tetto di Mirco di 5
sintesi e circa 75 €: questa corsa ne usa al più il 26,5%.

## 5. Il test della simulazione

Lo scopo è provare la CL con il modello della shell di AWS (`sh_bfm`) invece della shell finta di P9:
- canali AXI come li guida AWS;
- DMA spezzati a 4 KB come fa il suo motore;
- XSIM al posto di Verilator, compresi i valori X all'accensione, che Verilator mette a 0: si vedono nelle letture
  OCL e BAR4 (a 4 stati), non nei DMA dalla CL, perché il modello della shell passa ogni byte da `hm_put_byte(..., byte d)`
  (`sh_dpi_tasks.svh` r. 88), a 2 stati, dove una X diventa 0 (rilievo B1 di gstack, giro 3 del codice). Sulla FPGA
  lo stato iniziale è 0, come in Verilator, quindi non cambia l'esito.

**Traccia registrata, rigiocata in XSIM.**
- `fai_traccia.py` corre un programma di `genera.py` per 8 × 8, L = 14, W = 16.384 con il banco di P9
  (`rtl_cl.Macchina`):
  - carica tutti i core con XDMA;
  - fa 3 Vcycle (VCPL 202);
  - alla fine legge tutto lo stato con XDMA; il banco lo confronta con il modello.
- `registra.cpp` sta fra l'host e la shell finta, senza cambiare i file di P9: `piattaforma_cl.cpp` si compila con
  `-Dpf_...=vero_pf_...`. Scrive ogni chiamata `pf_*` con i dati e, per le letture, il valore avuto.
- Un'attesa attiva dell'host (letture fra due `pf_rilassa`) diventa un gruppo "rileggi finché i valori sono quelli
  finali". In XSIM il numero di letture cambia, il valore finale no.
- La simulazione si lancia con `AXI_MEMORY_MODEL=1` (opzione del kit, `Makefile.common.inc`: niente modelli DDR4, che
  la CL non usa; la cartella della simulazione diventa `_sv_fast`). La traccia si legge con un percorso assoluto,
  perché XSIM gira nella cartella della simulazione. L'esito si prende dal file del test, non dal codice di `make`
  (`xsim` sta in una pipe).
- Il `waves.tcl` copiato dal modello fa `add_wave /`, cioè registra tutti i segnali dei 64 core: si sostituisce, nella
  copia della nostra cartella, con `run -all; quit`.
- Il test scrive l'avanzamento in un suo file con `$fflush`, e la macchina legge quel file: se XSIM viene fermato dal
  tempo massimo, l'uscita che passa dai filtri del kit (`xsim | grep | sed`) perde le ultime righe (provato dai
  revisori del giro 3). `make` si lancia con `cd`, mai con `make -C` (il kit controlla `$(PWD)`).
- Le zone di zeri sono compresse (la memoria azzerata è 8 MB). La macchina decomprime la traccia prima della
  simulazione (`$fscanf` legge solo testo). Il nome del file è fisso nel test: nel kit gli argomenti `+...` diventano
  `define` di compilazione, quindi `$value$plusargs` non serve.
- Il modello della shell dà un DMA per finito all'ultima battuta, prima della risposta B (`sh_bfm.sv`, letto dai
  revisori del giro 1): dopo ogni DMA il test aspetta che le risposte siano arrivate, prima dell'operazione dopo.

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

Taglia (MISURATA con `fai_traccia.py` e con il banco finto di `kit/test_kit.sh`, 22/12):
- 8.077 operazioni (6.004 scritture OCL, 406 letture OCL, 5 attese, 1.280 DMA verso la CL, 379 DMA dalla CL, 2
  scritture e 1 lettura BAR4), 1.389.638 parole da 64 bit nei DMA (10,6 MiB), 79.579 byte compressi;
- 5,95 ms simulati, cioè circa 1,49 milioni di cicli a 250 MHz (prima STIMATI 2,5 milioni); in Verilator 14 s veri.

## 6. Prove gratis prima di mandare i comandi

1. `test_aws_finto.sh`: `lancia.sh` e `raccogli.sh` con un `aws` finto. Prende i casi della 3a: zona senza posto,
   quota, allarme che fallisce, prova che non parte, macchina che non si termina, console troncata. In più: tetto
   oltre il limite dell'allarme, user-data sotto 16 KB, macchina già cancellata quando parte `raccogli.sh` (deve dire
   che le righe sono perse, senza errori falsi, anche quando resta solo la console salvata da un `raccogli.sh` di prima), le ore stampate da `lancia.sh`, avvisi del CLI su stderr, tutti i parametri dell'allarme.
2. `test_macchina.sh`: `sulla_macchina.sh` qui, sul clone vero del kit al commit, con gli strumenti veri del kit
   dove girano senza Vivado (`create_new_cl.py`, `generate_sim_file_list.py`, `make -n fnx_cl_f2_base_test`) e finti
   solo `vivado` (che controlla che il file di `-source` esista nella cartella corrente), `xsc`, `xvlog`/`xelab`/`xsim`, i download di `hdk_setup.sh` e il clone (al posto della rete). I finti
   scrivono rapporti finti. Controlla:
   - che il test, `CL_DIR` e le cartelle siano quelli che il kit vuole (nome del modulo del test, cartella corrente dentro
     `CL_DIR`);
   - le righe `FNX|` e i tempi massimi;
   - che la sintesi parta anche se la simulazione fallisce;
   - che i rapporti si facciano anche con `post_route.VIOLATED.dcp` e anche quando la build è fermata dal tempo massimo;
   - che dopo `FNX|FINE` non parta un altro spegnimento (la macchina resta accesa fino al tetto);
   - i tre casi di Python (collegamento, `dnf`, nessuno: simulazione saltata, build avanti) e `wget` mancante;
   - le IP rimaste puntatori LFS (errore chiaro);
   - una simulazione che passa e una che fallisce: `compile_cl_ips.py` è fra i finti, perché qui le IP sono puntatori
     LFS;
   - i tempi presi da post_phys_opt quando post_route manca;
   - la riga di controllo `righe=`.
3. `test_kit.sh`:
   - la traccia del repo è uguale a quella che `fai_traccia.py` rifà oggi;
   - la traccia si rigioca in Verilator sulla CL di P9 con altri tempi: al posto di un altro seme della shell finta di P9
     (che rigioca lo stesso host) il banco finto `tb_finto.sv` ha un suo maestro AXI con pause a caso (semi 0, 7,
     12345), quindi tempi e canali diversi da quelli della registrazione (deciso da Claude, da rivedere);
   - `fnx_cl_f2_base_test.sv` passa il lint di Verilator con un `tb` finto con le stesse firme di `sh_dpi_tasks.svh`
     (copiate dal commit);
   - il `tb` finto ha la stessa gerarchia del vero per la coda delle risposte B (`tb.card.fpga.sh.cl_sh_b_resps`);
   - lo stesso `tb` finto in Verilator `--timing` risponde con i valori registrati. Il test deve dare PASS, e FAIL se
     si cambia un valore (una lettura OCL, un'attesa, una lettura BAR4, un DMA dalla CL, una scrittura BAR4, una parola
     di DMA che viene riletta, la riga finale tolta);
   - le firme: ogni `tb.<funzione>(.argomento(...))` del test esiste in `sh_dpi_tasks.svh` con quegli argomenti e ogni
     segnale della shell guardato esiste in `sh_bfm.sv` o fra le porte di `cl_ports.vh` (`kit/prova_test.py`).
4. `rapporti.tcl` gira davvero in `test_macchina.sh`, in tclsh 8.6 (compilato qui da `tcltk/tcl` `core-8-6-15`) con i
   comandi di Vivado finti: DCP che mancano, DCP rotti, post_route.VIOLATED, solo post_phys_opt o post_place. I comandi
   di Vivado sono quelli già usati da `vivado-licenza/prova.tcl`, corsa il 19/12, più `report_utilization -pblocks`.

Ogni passo lungo gira con `timeout -k 2m <massimo>`, così anche un Vivado che non esce viene fermato. Sulla console
vanno le righe `ERROR` e `CRITICAL WARNING` di Vivado (al più 15 per passo, come nella prova licenza), più le ultime
righe del log solo se il passo non è uscito con 0. Il test della simulazione toglie dalla coda le risposte B di ogni
DMA prima dell'operazione dopo, e non usa `compare_data` del kit (scrive una riga per ogni confronto).

Resta non provato fino alla corsa: XSIM e Vivado veri, il kit sulla macchina. Ogni passo che fallisce scrive
`FNX|ERRORE|<passo>` con le ultime righe del suo log, e si va al passo dopo quando ha senso.

## 7. Catena se va male (dalla meno cara)

- **XSIM non compila il nostro RTL o il test:**
  - la sintesi parte comunque;
  - si corregge qui e la prossima corsa rifà solo la simulazione: circa 2 h, circa 1,8 € (STIMATO), con lo stesso
    `lancia.sh` e la build spenta da una variabile;
  - B: test più semplice, solo OCL e un DMA, senza traccia: +0,5 g.
- **XSIM troppo lento (la traccia non finisce in 180 min):**
  - le righe di avanzamento dicono quanta parte è passata e a che velocità; la parte iniziale (identità, registri
    OCL, primi DMA, caricamento del core 0) è già una prova del protocollo;
  - B: traccia corta (un core caricato e letto, gli altri fermi), dallo stesso `fai_traccia.py` con un'opzione, nella
    corsa dopo: 0 g di codice nuovo, circa 1,8 €;
  - non si allunga la simulazione oltre i 180 min: `PIANO-v4.md` r. 373 dava 10 h, ma 10 h più la build supererebbero
    il giorno dell'allarme CloudWatch.
- **La CL non sta nella VU47P:**
  - la riga `FNX|util_cl` di post_opt dice quanto manca dentro `pblock_CL` (se la build arriva a post_opt; se si ferma prima, `FNX|util` di post_synth sul chip intero);
  - B: 4 × 8 core, parametro del top, +0,5 g, una sintesi (circa 15 €);
  - C: programma e memoria nelle URAM (`ram_style`), +1 g;
  - D: W più piccolo per i core che non lo usano (O8).
- **Non regge 250 MHz:**
  - WNS e il percorso peggiore dicono la frequenza vera;
  - B: un registro sul percorso peggiore (di solito la rete del toro fra due SLR), +1-2 g, una sintesi;
  - C: clock più lento con `aws_clk_gen` o MMCM nella CL e FIFO fra ponti e macchina (`P9-shell-F2-piano.md` r. 197),
    +3 g;
  - D: catena di `PIANO-v4.md` fase 3.
- **La build supera 16 h:**
  - restano le risorse di post_synth e post_opt e i tempi dell'ultimo DCP prima del routing (post_phys_opt o post_place),
    che danno già una stima della frequenza;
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

## 9. Revisioni del piano

| Giro | gstack `plan-eng-review` (C/A/M/B) | Revisore esterno (C/A/M/B) | Esito |
| --- | --- | --- | --- |
| 1 (commit `a4e5cffc`) | 0/0/3/3 (`gstack/25-plan-eng-review-P10.md`; voce esterna della skill non disponibile: Codex assente, agente `Plan` assente) | 0/0/2/3 (`gstack/revisore-esterno-P10-piano.md`) | pulito per tutti e due, ma con medi: si corregge e si rifà il giro |
| 2 (commit `c0ca576d`) | 0/0/2/4 (`gstack/26-plan-eng-review-P10-giro2.md`; voce esterna della skill non disponibile) | 0/1/1/2 (`gstack/revisore-esterno-P10-piano-giro2.md`) | **non pulito** (un alto): si corregge e si rifà il giro |
| 3 (commit `96ec844b`) | 0/0/1/4 (`gstack/27-plan-eng-review-P10-giro3.md`; voce esterna della skill non disponibile) | 0/0/1/1 (`gstack/revisore-esterno-P10-piano-giro3.md`) | pulito per tutti e due, con un medio: si corregge e si rifà il giro |
| 4 (commit `85471a0c`) | 0/0/1/5 (`gstack/28-plan-eng-review-P10-giro4.md`; voce esterna della skill non disponibile) | 0/0/0/2 (`gstack/revisore-esterno-P10-piano-giro4.md`) | pulito per tutti e due; un medio (costo fatto a mano): corretto con `costo.py` e `costo.awk`, che si rileggono nel giro 5 insieme al codice |

Correzioni del giro 1 (tutte nel testo sopra):
- post_route con i tempi violati si chiama `post_route.VIOLATED.dcp`: `rapporti.tcl` cerca tutti e due (gstack 1, esterno R4);
- la sintesi è fuori contesto, quindi le risorse dentro la CL si leggono su post_opt con `-pblocks pblock_CL`
  (gstack 2, esterno R1);
- `create_new_cl.py` dentro il clone, cartella corrente dentro `CL_DIR`, `hdk_setup.sh` dalla radice, nome del test
  `fnx_cl_f2_base_test.sv`; `test_macchina.sh` usa gli strumenti veri del kit dove girano senza Vivado (gstack 3,
  esterno R3);
- build con `--no-encrypt` (esterno R2);
- 3.045 LUT come memoria, rete e macchina in più (+180 LUT a core, 27%), caso atteso 6-14 h (gstack 4-6, esterno R5);
- punti aperti presi come prevenzione: Python ≥ 3.10, `df`, mai due Vivado insieme, DMA che aspetta la risposta B,
  traccia decompressa.

Correzioni del giro 2 (tutte nel testo sopra):
- ALTO (esterno R1) e MEDIO (gstack 1): con 2 h di attesa dopo la fine i risultati si perdevano se Mirco arrivava
  tardi (fine attesa in una finestra di circa 8 h). Ora la macchina resta accesa fino al tetto e `lancia.sh` stampa
  la finestra per `raccogli.sh`; costo massimo 19,2 €;
- MEDIO (tutti e due): cartelle esatte, `verif/scripts` per `make` e `build/scripts` per la build; il Vivado finto
  controlla `-source`;
- BASSO: build fino a 16 h come `PIANO-v4.md`, tetto 21 h; somma dei tempi giusta; costo con l'attesa; totali della
  VU47P MISURATI dalla prova licenza e LUT come memoria al 32%; voce "XSIM troppo lento" nel §7;
- note e punti aperti presi come prevenzione: nessun Python ≥ 3.10 (installazione o simulazione saltata), controllo
  delle IP scaricate con LFS, `timeout -k`, righe `ERROR` di Vivado sulla console, risposte B dei DMA tolte dalla coda,
  niente `compare_data`, `xsc` fra i finti, prova "macchina già cancellata".

Correzioni del giro 3 (tutte nel testo sopra):
- MEDIO (tutti e due): se il tempo massimo ferma la build durante il routing, i tempi si prendono da post_phys_opt o
  post_place e dalle righe `Slack` dei rapporti della build;
- BASSO: finestra di 43 min nel caso più lento (ora limite stampata e regola per Mirco); `export FNX_SHA` anche nel
  comando 2; HLx misurato a parte; prove in più in `test_macchina.sh` (nessuno spegnimento dopo la fine, Python, LFS,
  `compile_cl_ips.py` finto);
- punti aperti presi come prevenzione: `wget`, disco a 200 GB, Python letto nella shell di `make`, `source hdk_setup.sh
  -s` in ogni passo, avanzamento del test in un file con `$fflush`, niente `make -C`, `waves.tcl` senza `add_wave /`.

Correzioni del giro 4 (tutte nel testo sopra):
- MEDIO (gstack 1): costo con `costo.py` e `costo.awk`, disco e IPv4 compresi: 19,90 € al tetto;
- BASSO: ore per `raccogli.sh` dall'accensione e regola per il caso più lento; disco a 200 GB nella riga di
  `lancia.sh`; ordine dei DCP nella riga di `rapporti.tcl`; licenza di implementazione DEDOTTA; esito della build dai
  DCP (Python < 3.7); riassunto di `raccogli.sh` non tagliato;
- punti aperti presi come prevenzione: user-data piccolo che scarica `sulla_macchina.sh`, coda B con la gerarchia vera
  nel `tb` finto, traccia con percorso assoluto, esito dal file del test, `AXI_MEMORY_MODEL=1`, LFS che salta solo la
  simulazione, console senza `--latest`, DCP scritto a metà, commit delle IP confrontato con `6d32be97` nella riga
  `FNX|kit`.

### Giri sul codice (con il piano riletto insieme: per il piano è il giro 5)

| Giro | gstack `review` completa (C/A/M/B) | Revisore esterno (C/A/M/B) | Esito |
| --- | --- | --- | --- |
| 1 (commit `04e69c98`) | 0/0/0/3 (`gstack/29-review-P10-codice-giro1.md`; specialisti fatti in linea perché l'istanza non aveva lo strumento Agent; voce esterna della skill non disponibile: Codex assente) | 0/0/1/3 (`gstack/revisore-esterno-P10-codice-giro1.md`) | pulito per tutti e due, con un medio: si corregge e si rifà il giro |
| 2 (commit `0c9d0253`) | 0/0/1/1 (`gstack/30-review-P10-codice-giro2.md`; specialisti in linea, Codex assente) | 0/0/1/3 (`gstack/revisore-esterno-P10-codice-giro2.md`) | pulito per tutti e due, con un medio a testa: si corregge e si rifà il giro |
| 3 (commit `352d2d48`) | 0/0/0/3 (`gstack/31-review-P10-codice-giro3.md`; specialisti in linea, Codex assente) | 0/0/1/1 (`gstack/revisore-esterno-P10-codice-giro3.md`) | pulito per tutti e due, con un medio: si corregge e si rifà il giro |
| 4 (commit `4dc1c3cf`) | 0/0/0/2 (`gstack/32-review-P10-codice-giro4.md`; specialisti in linea, Codex assente) | 0/0/0/4 (`gstack/revisore-esterno-P10-codice-giro4.md`) | **pulito per tutti e due, solo bassi**: corretti, prove automatiche rifatte, chiuso senza un altro giro (regola del 22/12) |

Correzioni del giro 1 del codice:
- MEDIO (esterno R1): `lancia.sh` diceva "prima la corsa non può essere finita": falso se XSIM o la sintesi si fermano
  presto. Ora dice da quando finisce se va tutto bene e chiede un controllo a 2 h, che non tocca niente se la corsa
  non è finita;
- BASSO (gstack 1, esterno R2): `FILE_MAX_MIN` non era usato e i due `dnf` e il clone stavano fuori dai 30 min del
  passo 2. Ora il passo 1 ha 5 min in tutto e il passo 2 30 min in tutto (ogni comando prende al più quello che
  resta); conto del caso più lento rifatto (24 min di margine); `test_macchina.sh` caso `kit_tempo`;
- BASSO (gstack 2): passo 6 a 35 min nel piano come in `tetto.sh`;
- BASSO (gstack 3, esterno R3): senza `VIVADO_VERSION` delle IP la build non può partire: ora la corsa si ferma lì con
  un errore chiaro; `test_macchina.sh` caso `ip_assenti`;
- BASSO (esterno R4): una macchina che AWS non conosce più (`InvalidInstanceID.NotFound`) ora vale come terminata e
  l'allarme si cancella; `test_aws_finto.sh` caso 20;
- osservazione senza voto (gstack): nel modello della shell ogni `poke_pcis_wc` toglie 1 al contatore del DMA del
  canale 0; il banco finto ora lo imita e il test, se una traccia ha un DMA verso la CL dopo una scrittura BAR4, lo
  dice invece di aspettare (`test_kit.sh`, alterazione "DW dopo BW");
- aperto preso come prevenzione (esterno): le righe dei rapporti di utilizzo sulla console sono al più 12 invece di 8.

Correzioni del giro 2 del codice:
- MEDIO (gstack M1): `stato()` in `raccogli.sh` leggeva anche lo stderr del CLI: un avviso avrebbe fatto terminare una
  build a metà. Ora lo stderr va a parte e vale solo uno stato EC2 noto (altrimenti "stato non letto", che non tocca
  niente); `test_aws_finto.sh` caso 21. Stessa forma in `lancia.sh` per il nome della macchina (aperto 1 di gstack):
  sistemata, e un nome che non ha la forma `i-...` ferma `lancia.sh` con l'istruzione di terminarla a mano; caso 22;
- MEDIO (esterno R1): con la macchina sparita e solo la console salvata da un `raccogli.sh` di prima (corsa a metà),
  `raccogli.sh` diceva "la corsa non è arrivata alla fine". Ora dice che quelle sono righe vecchie e che le righe dopo
  sono perse, non un errore della corsa (si rifà la corsa, §7, contando nel tetto delle 5 sintesi); caso 23;
- BASSO (gstack B1): `test_macchina.sh` uccideva ogni `sleep 600` della macchina; ora solo i processi finti che la
  prova ha acceso (elenco dei pid), e uno che resta acceso viene trovato (provato con `setsid`);
- BASSO (esterno R2): `test_aws_finto.sh` controlla ora tutta la riga dell'allarme (metrica, macchina, periodo 300,
  soglia 0, confronto); `--period 60` viene trovato;
- BASSO (esterno R3): `test_macchina.sh` controlla ora che la build parta con `SHELL_MODE=xdma_shell`, `ENCRYPT=0`,
  `CL=fnx_cl_f2` (variabili che `aws_build_dcp_from_cl.py` r. 329-332 passa a Vivado); `-m small_shell` viene trovato;
- BASSO (esterno R4): 214 min invece di 218, e "le ore" invece di "le due ore";
- aperto 3 di gstack, preso come prevenzione: le due letture delle versioni (`amb`) hanno un tempo massimo dentro i
  30 min del passo 2.

Aperti che solo la corsa vera dice (nessun test gratis li può provare), con la risposta già pronta:
- righe `FNX|` fuori dagli ultimi 64 KB della console: la stima del revisore è al più circa 54 KB; se succede, il
  controllo `righe=` di `raccogli.sh` lo dice; le righe più vecchie sono perse, tranne quelle che un `raccogli.sh` di
  prima ha salvato in `console-<id>-prima.txt` (che `raccogli.sh` nomina);
- allarme in ritardo se a CloudWatch manca un punto: lo spegnimento sulla macchina (`shutdown` a 1.260 min, provato
  nella 3a) resta il primo freno;
- `raccogli.sh` lanciato da una CloudShell in un'altra regione: lo script fissa `us-east-1` da sé (r. 12).

Correzioni del giro 3 del codice:
- MEDIO (esterno M1): se `get-console-output --latest` falliva, `raccogli.sh` prendeva la console senza `--latest`,
  che a macchina accesa può essere quella dell'accensione, la scriveva sopra quella salvata e terminava come "mai
  partita" una corsa viva. Ora la console senza `--latest` non sostituisce una salvata con più righe `FNX|`; "mai
  partita" vale solo se in quel giro `--latest` ha risposto e se non si è mai vista una riga `FNX|` di quella macchina
  (anche quando `FNX|INIZIO` esce poi dagli ultimi 64 KB: aperto del revisore); `test_aws_finto.sh` casi 24 e 25, che
  con il codice di prima falliscono;
- BASSO (gstack B2, nota dell'esterno): tempo massimo esterno agli scaricamenti (passo 1 e user-data);
  `test_macchina.sh` caso `file_tempo`;
- BASSO (gstack B1): le X dei DMA dalla CL non si vedono nel modello della shell: scritto nel §5;
- BASSO (gstack B3, esterno B1): riga del giro 2 spostata nella tabella dei giri sul codice;
- prevenzione: `test_macchina.sh` ferma solo il proprio secondo freno finto, non ogni `sleep 100000`.

Correzioni del giro 4 del codice (solo bassi: si chiude senza un altro giro):
- gstack B1: una console senza `--latest` che ha `FNX|FINE|` si tiene sempre, anche con meno righe di quella salvata;
  `test_aws_finto.sh` caso 26;
- gstack B2: il piano dice accensione + 1.275 min come `lancia.sh`;
- esterno B1: `test_aws_finto.sh` controlla il ritardo del secondo freno (`sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}`);
  la mutazione a `$TETTO_MIN` viene trovata;
- esterno B2: `test_macchina.sh` caso `rapporti_tempo`: il passo 6 resta nel suo massimo; senza il `timeout` viene
  trovato;
- esterno B3: quando la console perde righe oltre i 64 KB, `raccogli.sh` lo dice con la causa e tiene a parte la
  console salvata prima con più righe (`console-<id>-prima.txt`); caso 26;
- esterno B4: niente errore `InvalidInstanceID.NotFound` nel riassunto di una macchina sparita; caso 20;
- nota dell'esterno: massimo dell'allarme 1.440 min, non 1.435.


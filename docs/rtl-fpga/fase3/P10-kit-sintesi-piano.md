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
    RIPORTATI: 1.304K LUT, 2.016 BRAM e 960 URAM (AMD DS978, citato in `provider/CONFRONTO-PROVIDER-FPGA.md`). Il conto è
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
| `rapporti.tcl` | nuovo | apre i DCP della build e scrive tempi e risorse (la build di AWS scrive solo i 10 percorsi peggiori): post_synth (risorse sul chip intero), post_opt (risorse dentro `pblock_CL`, cioè quanto resta alla CL), post_route oppure `post_route.VIOLATED` (il nome che la build usa quando i tempi non tornano, `build_level_1_cl.tcl` r. 139-144) |
| `kit/fnx_cl_f2_base_test.sv` | nuovo | il test della simulazione (§5); il nome è quello che si aspetta il `Makefile.tests` della cartella creata da `create_new_cl.py` |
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
| 2 | Vivado (`settings64.sh`, con `bash -lc` come nella prova licenza); Python ≥ 3.10, che gli script del kit chiedono (`User_Guide_AWS_EC2_FPGA_Development_Kit.md` r. 201-205): se `python3` è più vecchio si cerca `python3.12`, `3.11`, `3.10` e lo si mette primo nel PATH con un collegamento in una nostra cartella, senza toccare il sistema; `aws-fpga` al commit (hdk, shared, sdk/userspace); `source hdk_setup.sh` dalla radice del clone (file della shell da S3, IP con LFS); in `FNX\|kit`: commit delle IP, versione di Vivado e di Python, spazio libero sul disco (`df`) | 30 min | 5-15 min | clone qui: pochi secondi; LFS e file della shell sono centinaia di MB (non misurato) |
| 3 | CL nuova con `create_new_cl.py`, lanciato dentro il clone di `aws-fpga` (cerca il modello dalla radice git della cartella corrente, r. 28-44), nostri file in `design/`, test in `verif/tests/`, traccia decompressa; `CL_DIR` esportata e ogni `make` e build lanciati da dentro `CL_DIR` (il kit lo controlla) | 2 min | 1 min | copie |
| 4 | **simulazione**: `make fnx_cl_f2_base_test` con XSIM (prima volta: compila le IP della CL per XSIM) | 180 min | 30-120 min | compilazione delle IP non pubblicata; il test fa circa 2,5 milioni di cicli (§5) a una velocità di XSIM non nota |
| 5 | **build**: `aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell --no-encrypt` (ricette di clock predefinite: `clk_main_a0` = 250 MHz). Senza cifratura perché con la cifratura gli errori di sintesi "do not provide meaningful information" (`hdk/README.md` r. 113) e il nostro RTL non è mai passato da Vivado; l'AFI, che vuole la cifratura, non è in questa corsa | 780 min (13 h) | 5-11 h | `PIANO-v4.md`: 11 h per sintesi; la CL è il 26% delle LUT |
| 6 | `rapporti.tcl`, dopo la fine della build (anche se finisce per il tempo massimo), sui DCP che ci sono: post_synth, post_opt, post_route o `post_route.VIOLATED`; righe `FNX\|util`, `FNX\|util_cl`, `FNX\|tempi`, `FNX\|percorso`. Mai due Vivado insieme (memoria e licenza) | 40 min | 15-30 min | apertura di tre DCP |
| 7 | `FNX\|FINE\|righe=\|errori=`; spegnimento DOPO_FINE_MIN dopo | — | — | — |

Tempi in `tetto.sh`:
- `TETTO_MIN=1080` (18 h dall'avvio). È la somma dei massimi dei passi 1-6 (1.037 min) più l'avvio.
- `AVVIO_MIN=15`.
- `TIPICO_MIN=600`.
- `DOPO_FINE_MIN=120`. Dopo `FNX|FINE` la macchina aspetta 2 h, così Mirco ha tempo di lanciare `raccogli.sh`. Non è
  documentato che la console resti leggibile dopo la cancellazione: nella 3a `raccogli.sh` l'ha letta con la macchina
  in spegnimento (`fase3a/RISULTATI.md`).

Il tetto vale dall'avvio. Le 2 h di attesa non lo superano mai: se la corsa finisce tardi, si spegne al tetto.

**Costo (STIMATO, 0,91 €/h con IVA, `PIANO-v3.md` r. 67):**
- caso atteso: la somma dei tempi attesi del passo 0-6 è 6-14 h, cioè 5,5-12,7 €;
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

Taglia (STIMATA):
- caricamento circa 9 MB in scrittura (8 MB di zeri della memoria, 1 MB di registri, programmi);
- lettura finale circa 9 MB;
- più 4 Vcycle;
- totale circa 2,5 milioni di cicli a 8-10 cicli per battuta (P9 §3).

## 6. Prove gratis prima di mandare i comandi

1. `test_aws_finto.sh`: `lancia.sh` e `raccogli.sh` con un `aws` finto. Prende i casi della 3a: zona senza posto,
   quota, allarme che fallisce, prova che non parte, macchina che non si termina, console troncata. In più: tetto
   oltre il limite dell'allarme e user-data sotto 16 KB.
2. `test_macchina.sh`: `sulla_macchina.sh` qui, sul clone vero del kit al commit, con gli strumenti veri del kit
   dove girano senza Vivado (`create_new_cl.py`, `generate_sim_file_list.py`, `make -n fnx_cl_f2_base_test`) e finti
   solo `vivado`, `xvlog`/`xelab`/`xsim`, i download di `hdk_setup.sh` e il clone (al posto della rete). I finti
   scrivono rapporti finti. Controlla:
   - che il test, `CL_DIR` e le cartelle siano quelli che il kit vuole (nome del modulo del test, `CL_DIR` dentro la
     cartella corrente);
   - le righe `FNX|` e i tempi massimi;
   - che la sintesi parta anche se la simulazione fallisce;
   - che i rapporti si facciano anche con `post_route.VIOLATED.dcp` e anche quando la build è fermata dal tempo massimo;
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
- **La build supera 13 h:**
  - restano le righe di post_synth e post_opt;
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

Correzioni del giro 1 (tutte nel testo sopra):
- post_route con i tempi violati si chiama `post_route.VIOLATED.dcp`: `rapporti.tcl` cerca tutti e due (gstack 1, esterno R4);
- la sintesi è fuori contesto, quindi le risorse dentro la CL si leggono su post_opt con `-pblocks pblock_CL`
  (gstack 2, esterno R1);
- `create_new_cl.py` dentro il clone, `CL_DIR` dentro la cartella corrente, `hdk_setup.sh` dalla radice, nome del test
  `fnx_cl_f2_base_test.sv`; `test_macchina.sh` usa gli strumenti veri del kit dove girano senza Vivado (gstack 3,
  esterno R3);
- build con `--no-encrypt` (esterno R2);
- 3.045 LUT come memoria, rete e macchina in più (+180 LUT a core, 27%), caso atteso 6-14 h (gstack 4-6, esterno R5);
- punti aperti presi come prevenzione: Python ≥ 3.10, `df`, mai due Vivado insieme, DMA che aspetta la risposta B,
  traccia decompressa.

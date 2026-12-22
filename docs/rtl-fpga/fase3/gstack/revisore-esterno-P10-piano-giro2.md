# Revisore esterno, giro 2: piano P10 (kit AWS, simulazione e prima sintesi), commit c0ca576d (22/12/2026)

Domanda: il piano `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md` è corretto e realizzabile? Ci sono errori seri che
farebbero fallire la corsa su AWS, la renderebbero inutile o farebbero spendere più del previsto?
Revisore indipendente: ho ricevuto solo i file e la domanda. Ho lavorato in `/tmp/revisore-p10-piano2/`. Niente AWS,
niente spese. Nel repo ho scritto solo questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo il kit AWS** al commit `c0671419` (clone di `/tmp/p10/af`, copiato in `/tmp/revisore-p10-piano2/af`):
  - build: `aws_build_dcp_from_cl.py`, `build_all.tcl`, `build_level_1_cl.tcl`, `encrypt.tcl`, `synth_cl_header.tcl`,
    `synth_cl_footer.tcl`, `check_ddr_bram.tcl`, `xdma_shell_level_1_fp_cl.xdc`, i vincoli del modello;
  - simulazione: `Makefile.header.inc`, `Makefile.common.inc`, `Makefile.xsim.inc`, `compile_cl_ips.py`, `tb.xsim.f`,
    `waves.tcl`, `sh_bfm.sv` (DMA H2C e C2H, `power_up`), `fpga_ddr.svh`;
  - preparazione: `hdk_setup.sh`, `set_common_env_vars.sh`, `create_new_cl.py`, `ERRATA.md`, guida utente (Python).
- **Provato qui (MISURATO):**
  - `create_new_cl.py --new_cl_name fnx_cl_f2` lanciato dentro il clone: crea `Makefile.tests` con
    `fnx_cl_f2_base_test`, `synth_fnx_cl_f2.tcl` e le copie (file veri, non collegamenti) degli script di build;
  - `make -n fnx_cl_f2_base_test` con le variabili del kit: il flusso è cl_ports_gen, compile_cl_ips (36 IP), xsc,
    xvlog, xelab, xsim. `xsc` compila `sdk/userspace/utils/sh_dpi_tasks.c`: serve `sdk/userspace` nel clone (il piano
    lo prende);
  - `generate_sim_file_list.py` con i nostri 6 file in `design/`: li mette tutti nella lista di XSIM;
  - `aws_build_dcp_from_cl.py` con un `vivado` finto, da due cartelle (rilievo R2);
  - dimensioni dei file della shell su S3 (richiesta HEAD, pubblica): `cl_bb_routed.xdma_shell.dcp` 9.248.907 byte;
  - dimensione dei file LFS delle IP (somma di `git lfs ls-files -s`): circa 0,67 GB;
  - finestra di raccolta (rilievo R1): `/tmp/revisore-p10-piano2/finestra.py`, rifatto in awk.
- **Fonti web lette:** guida EC2 "Instance console output" e "How instance termination works"; AWS F2 ERRATA e note
  di rilascio; AMD UG973 (memoria: la pagina non dà numeri).
- **NON verificato (non si può senza la corsa):** XSIM e Vivado veri; velocità di XSIM; durata della compilazione delle
  36 IP; durata della build; quale Python c'è sull'immagine 1.19.5; se `git-lfs` c'è sull'immagine; se la console di
  una macchina terminata si legge ancora, e per quanto tempo. Non ho letto `sulla_macchina.sh`, `lancia.sh`,
  `raccogli.sh`, `rapporti.tcl` e il test SV di P10: non esistono ancora. Ho rivisto il piano, non il codice.

## Confermati (controllati, giusti)

1. **Le correzioni del giro 1 ci sono e sono giuste.** `--no-encrypt` esiste (`aws_build_dcp_from_cl.py` r. 264);
   `post_route.VIOLATED.dcp` (`build_level_1_cl.tcl` r. 141); `post_opt.dcp` scritto dopo la lettura del pblock
   (r. 53, 77) e il pblock si chiama `pblock_CL` (`xdma_shell_level_1_fp_cl.xdc` r. 28, 126); il numero 3.045 LUT torna
   con `risultati/stima-yosys.txt`.
2. **La build gira in primo piano.** `subprocess.run(cmd, shell=True, check=True)` (r. 372): lo script aspetta Vivado,
   quindi il tempo massimo del passo 5 e il passo 6 dopo la build hanno senso.
3. **Con `--no-encrypt` i sorgenti entrano lo stesso.** `encrypt.tcl` r. 28-30 copia `design/*.{v,sv,vh,svh,inc}` in
   `src_post_encryption` sempre; la cifratura è solo dentro `if {$ENCRYPT}` (r. 36). Il modello legge `*.{s,}v` da lì.
   Gli `include` dei `.vh` funzionano come negli esempi di AWS (`cl_dram_hbm_dma` usa lo stesso schema).
4. **I DMA del nostro host rispettano il modello AWS.** `sh_bfm.sv` r. 1849 e 2007 fermano la simulazione
   (`$fatal`) se l'indirizzo nella CL non è allineato a 64 byte. Il nostro host manda DMA solo da inizi di zona e a
   passi di 8 KB (`fnx_host.c` r. 66-84, `XDMA_MAX_BYTE` 8192, `A_CORE` allineato): allineati. La tabella da 33 parole
   (264 byte, non multiplo di 64) è gestita dal modello con l'ultima battuta parziale (r. 1852-1854, DEDOTTO dal codice).
5. **Niente valanga di avvisi da `unique case` con valori X.** Tutti i `unique case` di `fnx_core`, `fnx_cl`,
   `fnx_macchina` hanno `default` (grep).
6. **Orologio della simulazione.** `power_up` dà 250 MHz a `clk_main_a0` con A0, A1 e A2 (`sh_bfm.sv` r. 1226-1238),
   come la build (A1).
7. **La build non usa IP del sottomodulo LFS.** Il modello della sintesi ha tutte le `read_ip` commentate e
   `synth_cl_header.tcl` legge solo file della shell: se le IP LFS non arrivano, la build va lo stesso (la simulazione no).
8. **Disco per i file della shell:** 9 MB (S3) e circa 0,67 GB di IP LFS: non è un problema.
9. **Prezzi:** 0,8064 $/h ÷ 1,0855 × 1,22 = 0,906 €/h (`PIANO-v3.md` r. 60-67). Tetto 18,08 h × 0,91 = 16,5 €; 22% di 75 €.
10. **Allarme:** 216 periodi × 300 s = 64.800 s, sotto 86.400.
11. **Somme dei tempi:** attesi 353-832 min (5,9-13,9 h), massimi 1.037 min + avvio (`finestra.py`).

## Rilievi (errori provati)

### R1. ALTO: la macchina aspetta 2 h dopo la fine, ma la fine attesa può cadere in un intervallo di 8 h; i risultati sono solo sulla console

- **Cosa dice il piano:** `DOPO_FINE_MIN=120` (r. 99); `TIPICO_MIN=600` (r. 98); Mirco lancia `raccogli.sh` "dopo l'ora
  di fine che stampa il comando 1; se la corsa non è finita lo dice e si rilancia" (r. 51); caso atteso 6-14 h (r. 106).
- **Prova (conto, `finestra.py`, rifatto in awk):**
  - la fine attesa (`FNX|FINE`) cade fra 353 e 832 min: 479 min di ampiezza; la macchina resta accesa solo 120 min dopo;
  - se l'ora stampata è quella di `TIPICO_MIN` (600 min): con fine fra 353 e 480 min la macchina è già spenta quando
    Mirco arriva, cioè il 27% del caso atteso;
  - se l'ora stampata è il tetto (come nella 3a, che stampa "comunque al tetto (HH:MM)"): la macchina è già spenta nel
    100% del caso atteso;
  - per non perdere mai la finestra Mirco deve arrivare entro 473 min e poi rilanciare fino a 832 min (6 h).
- **Perché conta:** i risultati (`FNX|util`, `FNX|tempi`, `FNX|percorso`, esito della simulazione) esistono solo sulla
  console seriale: il disco si cancella con la macchina. AWS dice che una macchina terminata "remains visible in the
  console for a short time, then the entry is automatically deleted"
  ([How instance termination works](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/how-ec2-instance-termination-works.html)),
  e che l'uscita più recente si legge "during the instance lifecycle"
  ([Instance console output](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-console.html)). Il piano
  stesso dice che non è documentato che la console resti leggibile dopo la cancellazione (r. 99-101). Inoltre
  `raccogli.sh` della 3a, da cui si copia, legge solo con `--latest`, e con lo stato non letto (macchina già sparita)
  dice "non tocco niente, rilancia" senza fine. Quindi con una corsa che finisce presto (il caso buono) si può perdere
  tutto: fino a 12,7 € e una corsa da rifare.
- **Correzione (gratis, una a scelta):**
  - `lancia.sh` stampa l'ora più presto (circa avvio + 6 h) e la regola "da lì, `raccogli.sh` almeno ogni 2 h";
  - oppure dopo `FNX|FINE` la macchina resta accesa fino al tetto (il tetto non cambia, quindi il costo massimo resta
    16,5 €; il costo atteso sale di al più (1.080 − 353) / 60 × 0,91 = 11 €), e Mirco arriva quando vuole prima del tetto;
  - in tutti e due i casi, scrivere nel piano quale ora stampa `lancia.sh`.

### R2. MEDIO: "da dentro `CL_DIR`" non basta per la build, e il controllo del kit non lo vede

- **Cosa dice il piano:** "`CL_DIR` esportata e ogni `make` e build lanciati da dentro `CL_DIR` (il kit lo controlla)"
  (§4 passo 3).
- **Prova:**
  - il controllo del kit (`aws_build_dcp_from_cl.py` r. 321) chiede solo che `CL_DIR` sia un prefisso della cartella
    corrente;
  - poi lancia `vivado -mode batch -source build_all.tcl` con il nome relativo, e `build_all.tcl` usa `[pwd]` come
    cartella degli script (r. 239-240): serve `$CL_DIR/build/scripts`;
  - provato con un `vivado` finto che controlla solo se trova `build_all.tcl`: lanciato da `$CL_DIR` il controllo del
    kit passa e la build muore subito ("build_all.tcl NON trovato", "ERROR: Vivado exited with status 1"); da
    `$CL_DIR/build/scripts` va.
  - Il `vivado` finto di `test_macchina.sh`, come è descritto (§6 punto 2: "I finti scrivono rapporti finti"), non se ne
    accorgerebbe. Per `make` invece il test usa `make -n` vero, che serve da `$CL_DIR/verif/scripts` e lo vede.
- **Perché conta:** si perde la build, cioè la domanda principale della corsa (frequenza e posto), e serve un'altra corsa.
- **Correzione (gratis):** scrivere le due cartelle esatte (`$CL_DIR/verif/scripts` per `make`, `$CL_DIR/build/scripts`
  per la build) e far controllare al `vivado` finto che `build_all.tcl` sia nella cartella corrente.

### R3. BASSO: il tempo massimo della build (13 h) è sotto il caso peggiore di `PIANO-v4.md` (16 h)

- **Prova:** P10 §4 passo 5: massimo 780 min, "motivo: `PIANO-v4.md`: 11 h per sintesi". `PIANO-v4.md` r. 379: "sintesi a
  11 h, tetto a 16 h", e r. 381 conta le sintesi "a 16 h come il tetto"; `PIANO-v3.md` r. 96: "6-16 ore l'una".
- **Effetto:** una build fra 13 e 16 h (dentro la stima del piano generale) viene fermata e non dà `FNX|tempi`.
  §7 ha già la voce "La build supera 13 h", quindi la corsa non è inutile (restano post_synth e post_opt).
- **Costo di alzarlo a 16 h (conto):** 5 + 30 + 2 + 180 + 960 + 40 + 15 = 1.232 min (20,5 h; 247 periodi × 300 s =
  74.100 s, sotto il giorno); tetto 20,6 h × 0,91 = 18,8 €, il 25% dei 75 €. Basso perché gli esempi del kit si fanno in
  30-90 min (`hdk/README.md` r. 123-124) e la CL è il 27% delle LUT: va scritto il motivo della scelta dei 13 h.

### R4. BASSO: il costo atteso non conta l'attesa dopo la fine

- **Prova:** r. 106 somma solo i passi 0-6 (6-14 h, 5,5-12,7 €); dopo `FNX|FINE` la macchina resta accesa fino a
  `raccogli.sh`, al più 120 min (r. 99): fino a 2 × 0,91 = 1,82 € in più nel caso atteso. Il tetto (16,5 €) resta giusto.
  Con la seconda correzione di R1 l'attesa può arrivare a 12 h: il costo atteso va riscritto insieme a R1.

## Aperti (non decidibili senza la corsa)

- **A1. Python ≥ 3.10 sull'immagine.** La guida chiede 3.10 "under `/usr/bin/env python3`" (r. 201-205); il piano mette
  `python3.12/3.11/3.10` primo nel PATH se c'è, ma non dice cosa fa se non c'è nessuno dei tre. In quel caso si perde la
  simulazione (`compile_cl_ips.py` si ferma); la build va comunque, perché `capture_output` (3.7+) è usato solo dopo
  Vivado, nel pacchetto finale. Il kit stesso, per `git-lfs`, installa con `dnf` (`hdk_setup.sh`, `check_git_lfs`):
  una riga uguale per `python3.11` sarebbe la via B, da decidere.
- **A2. LFS non controllato.** `hdk_setup.sh` non guarda l'esito di `git lfs pull` e stampa comunque "AWS HDK setup
  PASSED". Proposta gratis: in `FNX|kit` dire se un file LFS noto (per esempio uno degli script in
  `cl_ip.ip_user_files/sim_scripts`) è ancora un puntatore LFS (prima riga `version https://git-lfs...`).
- **A3. Velocità di XSIM e compilazione delle 36 IP** (comprese DDR4 e HBM): non misurabili qui. Le righe ogni 5% del
  test bastano a saperlo anche se scade il tempo.
- **A4. Errori di Vivado sulla console.** Il piano copia "le ultime righe del suo log". Dopo un errore di sintesi Vivado
  scrive ancora diverse righe (rilascio licenza, riassunto, uscita), quindi la riga con file e numero può restare
  fuori. La prova licenza filtrava già `^(ERROR|CRITICAL WARNING)` (`vivado-licenza/sulla_macchina.sh`): meglio
  quella. Non provato senza un log vero di Vivado.
- **A5. `timeout` e Vivado.** `timeout` (coreutils) senza `--foreground` manda il segnale a tutto il gruppo di processi,
  quindi anche a Vivado; se Vivado non esce con SIGTERM, il passo 6 aprirebbe un secondo Vivado. `timeout -k 5m` lo
  evita, gratis.

## Conteggio ed esito

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | — |
| ALTO | 1 | R1 |
| MEDIO | 1 | R2 |
| BASSO | 2 | R3, R4 |

**Esito: NON PULITO** (un alto). R1 e R2 si correggono gratis nel piano, prima di scrivere gli script; R3 e R4 vanno
corretti o scritti con il motivo.

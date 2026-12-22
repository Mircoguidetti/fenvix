# gstack plan-eng-review del piano P10, giro 4 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`, ramo `claude/agenti`, commit `85471a0c`
(sha256 del file `c36425ed…d506eeb1`). Revisore: istanza Claude lanciata dal coordinatore, che ha ricevuto i file e la
domanda. Nessun comando verso AWS, nessuna spesa. Prove in `/tmp/gstack-p10-piano4/`; il kit in
`/home/claude/ext/aws-fpga-hdk` (commit `c0671419`) è stato solo letto. Nel repo ho scritto solo questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

**Verificato leggendo il kit AWS al commit `c0671419`:**
- build: `aws_build_dcp_from_cl.py` (opzioni r. 175-271; Vivado lanciato in primo piano con `subprocess.run`, r. 366-372;
  pacchetto dopo Vivado con `get_cmd_output`, r. 91-93 e 123-170), `build_all.tcl` (variabili r. 180-231, cartelle
  r. 239-252, `encrypt.tcl`), `encrypt.tcl` (copia anche i `.vh`), `synth_CL_TEMPLATE.tcl` (`read_verilog -sv` dei
  `*.{s,}v`, `synth_design -mode out_of_context`), `synth_cl_header.tcl`, `synth_cl_footer.tcl`, `check_ddr_bram.tcl`,
  `build_level_1_cl.tcl` (tutti i checkpoint e i rapporti), i vincoli `xdma_shell_*` (`pblock_CL` r. 28);
- simulazione: `Makefile`, `Makefile.tests`, `waves.tcl` della CL; `Makefile.header.inc`, `Makefile.common.inc`,
  `Makefile.xsim.inc` (`xsim` lanciato con `cd $(SIM_DIR)` e in una pipe, r. 62), `sh_dpi_tasks.svh`,
  `common_base_test.svh` (`report_pass_fail_status`), `sh_bfm.sv` (motore DMA, coda delle risposte B r. 54 e 720-730),
  gerarchia `tb.card.fpga.sh`;
- preparazione: `hdk_setup.sh` (opzione `-s` r. 110, `wget` r. 203-210, sottomoduli IP e HLx r. 225-290),
  `create_new_cl.py` (`--new_cl_name` r. 65), guida utente r. 201-205, `hdk/README.md` r. 113.

**MISURATO qui (gratis):**
- `timeout -k 2 3 bash -lc 'python3 … subprocess.run("sleep 77")'`: esce con 124 e non resta nessun `sleep 77`
  (il segnale arriva anche ai nipoti, come serve per fermare Vivado lanciato da Python);
- conti rifatti con un programma (comando sotto, rilievo 1).

**Riportato da fonti pubbliche:**
- documentazione Python di `subprocess.run`: "Changed in version 3.7: … Added the *capture_output* parameter"
  ([docs.python.org](https://docs.python.org/3/library/subprocess.html));
- vecchia documentazione dell'API `GetConsoleOutput` (copiata nella libreria amazonka 1.6.0): "returns up to 64 KB of
  console output" ([hackage](https://hackage.haskell.org/package/amazonka-ec2-1.6.0/docs/Network-AWS-EC2-GetConsoleOutput.html));
  le pagine AWS di oggi non danno un limite
  ([API](https://docs.aws.amazon.com/AWSEC2/latest/APIReference/API_GetConsoleOutput.html),
  [guida](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-console.html)). Resta un punto aperto (A6).

**NON verificato (non si può qui):** XSIM e Vivado veri; velocità di XSIM; durata di `compile_cl_ips.py`; se
`dnf install python3.11` va sull'immagine; se il file system della radice cresce davvero a 200 GB (dipende da
cloud-init dell'immagine); quanto è lungo `sulla_macchina.sh` scritto (limite di 16 KB dello user-data); quante righe
scrive davvero la console in 21 h. Gli script di P10 non esistono ancora: ho rivisto il piano, non il codice.

## Skill ed esito

- Skill: gstack `plan-eng-review`, eseguita per intero: scope gate (bersaglio dato dal coordinatore), preambolo
  (`SESSION_KIND: interactive`, decisioni prese da me perché sono un revisore lanciato da un altro agente), contesto
  (brain non raggiungibile, Aside assente, nessun design doc, nessun `TODOS.md`), learnings (3 del P10 applicati),
  Step 0 con righe di realtà, sezioni 1-4, voce esterna, uscite, registro, cruscotto.
- Voce esterna della skill: **non c'è stata.** Codex non è installato; la riserva nativa chiede l'agente `Plan` con
  attività in sottofondo, e in questa sessione di revisore non c'è lo strumento Agent. Esito
  `OUTSIDE_VOICE_UNAVAILABLE`, registrato. Per la regola del progetto la seconda opinione indipendente la deve
  lanciare il coordinatore.
- Decisioni dentro la skill: tutte "deciso da Claude, da rivedere" (registro in fondo).
- **Esito: PULITO** (0 critici, 0 alti; 1 medio, 5 bassi).

## Correzioni dei giri 1-3: controllo

| Correzione (piano §9) | Esito | Prova |
| --- | --- | --- |
| giro 1: `post_route.VIOLATED.dcp` | giusta | `build_level_1_cl.tcl` r. 139-144 |
| giro 1: risorse della CL su post_opt con `pblock_CL` | giusta | `xdma_shell_level_1_fp_cl.xdc` r. 28; floorplan letto prima di `opt_design` |
| giro 1: `create_new_cl.py`, cartelle, nome del test | giuste | `create_new_cl.py` r. 65; `Makefile.header.inc` r. 29-34; `xelab … xil_defaultlib.$(TEST)` (`Makefile.xsim.inc` r. 52) |
| giro 1: `--no-encrypt` | giusta | `aws_build_dcp_from_cl.py` r. 263-269; con `ENCRYPT=0` i file (anche `.vh`) sono solo copiati (`encrypt.tcl`) |
| giro 1: 3.045 LUT, +180 a core, 27%, 6-14 h | giuste | `stima-yosys.txt`; (2.288 + 3.045 + 180) × 64 = 352.832 = 27,1%; 353-832 min |
| giro 2 ALTO: accesa fino al tetto | giusta nel testo e nelle prove (r. 102-106, 191) | — |
| giro 2: cartelle `verif/scripts` e `build/scripts` | giusta | `aws_build_dcp_from_cl.py` r. 321 e 367 |
| giro 2: Python ≥ 3.10 con tre rami | giusta per la simulazione; **il ramo "nessuno" lascia un errore falso** | rilievo 5 |
| giro 3 MEDIO: tempi da post_phys_opt / post_place | giusta in §4 r. 93, §6 r. 196, §7 r. 240-242; **non riportata in §3 r. 68** | rilievo 3 |
| giro 3: ora limite e regola per Mirco | **l'ora limite cade prima della fine nel caso lento, e §2 / §4 r. 114-116 dicono ancora "entro il tetto"** | rilievo 2 |
| giro 3: `export FNX_SHA` nel comando 2 | giusta | r. 52 |
| giro 3: HLx misurato a parte | giusta | r. 89 |
| giro 3: prove in più in `test_macchina.sh` | presenti | r. 191-195 |
| giro 3 aperti: `wget`, `$fflush`, niente `make -C`, `waves.tcl`, Python nella shell di `make`, `-s` | presenti | r. 89, 144-148 |
| giro 3 aperti: disco a 200 GB | nel testo (r. 123); **manca fra i cambi di `lancia.sh` in §3 e nelle prove** | rilievo 3 |
| giro 3 aperto A3 dell'esterno (coda B nel `tb` finto) | non preso e non motivato in §9 (era un aperto, non un rilievo) | punto aperto A3 |
| righe del §9 (commit e conteggi) | giuste | `c0ca576d` e `96ec844b` sono merge con lo stesso file dei commit di correzione (sha256 uguali); conteggi uguali ai rapporti 25-27 |

## Rilievi

### 1. MEDIO: il costo è fatto a mano, senza il programma che la regola chiede, e lascia fuori disco e IPv4

- Dove: piano §4 r. 118-125 ("Costo (STIMATO, 0,91 €/h …)", "tetto … circa 19,2 €", "disco … circa 0,18 $",
  "ne usa al più il 26%"); §3 (tabella dei file, r. 62-73): nessun programma del costo.
- Regola: `CLAUDE.md`, "Calcoli e mercato": "Ogni calcolo: scritto cosa si conta, fatto da un programma salvato con i
  dati, rifatto in un secondo modo indipendente." Le due corse di prima lo fanno: `vivado-licenza/costo.py` r. 10 e
  `fase3a/costo.py` r. 19 contano macchina, disco gp3 (0,08 $/GB-mese) e IPv4 (0,005 $/h), e hanno la copia
  `costo.awk`; `fase3a/aws/tetto.sh` r. 1 dice "Lo leggono lancia.sh, raccogli.sh, costo.py e costo.awk".
- Prova (comando eseguito, stessi prezzi e cambio dei programmi di prima, 21 h + 5 min):
  ```
  python3 -c "h=21+5/60; usd=h*(0.8064+200*0.08/730+0.005); print(usd, usd/1.0855*1.22)"
  → 17,569 $ → 19,75 € (solo macchina 19,11 €); disco da 200 GB 0,462 $ (0,18 $ è solo l'aumento di 80 GB); 26,3% di 75 €
  ```
- Effetto: il tetto vero è circa 0,6 € sopra quello scritto; la percentuale resta "circa 26%". Il numero cambia poco,
  ma il piano non rispetta la regola, e la regola avrebbe preso proprio questa dimenticanza.
- Correzione: in §3 `costo.py` e `costo.awk` (copie della 3a), che leggono `tetto.sh` e contano macchina, disco da
  200 GB e IPv4; in §4 i numeri presi da lì (tetto circa 19,8 €, caso atteso con disco e IPv4), e "0,46 $ per il
  disco" al posto di "0,18 $".

### 2. BASSO: l'ora limite per `raccogli.sh` cade prima della fine nel caso lento, e il piano la scrive in due modi

- Dove: §4 r. 108-110: "FNX|FINE arriva a 1.217 min … Per questo `lancia.sh` stampa come ora limite il tetto meno
  45 min" e la regola "rilanciarlo prima dell'ora limite"; §2 r. 52: "fra le due ore che stampa il comando 1: avvio +
  6 h e tetto"; §4 r. 114-116: "stampa due ore: … e il tetto (entro cui lanciarlo …)".
- Prova (conto): tetto meno 45 = 1.260 − 45 = **1.215 min**, prima dei **1.217** della fine nel caso lento. In più
  ogni passo gira con `timeout -k 2m` (§6 r. 207), cioè può durare fino a 2 min oltre il suo massimo (provato qui:
  `timeout` manda TERM alla scadenza e KILL solo dopo il `-k`): con i passi 1, 2, 4, 5, 6 la fine nel caso lento arriva
  fino a 1.227 min. A 1.215 min la corsa può non essere finita, e la regola non dice cosa fare dopo l'ora limite.
  Le due frasi di r. 52 e r. 114-116 ("entro il tetto") contraddicono r. 109.
- Effetto: solo nel caso lento; se Mirco segue alla lettera l'ora limite e non rilancia dopo, le righe si perdono.
- Correzione: `lancia.sh` stampa due ore, una sola volta nel piano: "fine sicura" = inizio + somma dei massimi +
  2 min per passo (circa 1.227 min) e "ora limite" = tetto meno il tempo di `raccogli.sh` (che aspetta al più 10 min,
  `fase3a/aws/raccogli.sh` r. 26-33) con margine, per esempio tetto − 15 min = 1.245. La regola: dopo la fine sicura
  `raccogli.sh` trova sempre la corsa finita; prima dell'ora limite c'è sempre tempo. Correggere anche r. 52 e
  r. 114-116.

### 3. BASSO: la tabella dei file (§3) non ha due correzioni del giro 3

- Dove e prova:
  - §3 r. 68 (`rapporti.tcl`): "post_synth …, post_opt …, post_route oppure `post_route.VIOLATED`"; §4 r. 93 (dopo
    il giro 3) dice "l'ultimo che c'è nell'ordine post_route, `post_route.VIOLATED`, `post_phys_opt`, `post_place`"
    più le righe `Slack`. Chi scrive `rapporti.tcl` dalla tabella fa la versione del giro 2.
  - §3 r. 65 (`lancia.sh`): i cambi elencati non hanno il disco; §4 r. 123 dice "Il disco gp3 si porta a 200 GB".
    Il modello `fase3a/aws/lancia.sh` r. 81 non dà `VolumeSize` (il disco è quello dell'immagine, 120 GB nella 3a) e
    r. 45-49 controlla la dimensione dell'immagine, non quella chiesta. §6.1 non prova che `run-instances` riceva
    `VolumeSize: 200`.
- Effetto: senza il cambio il disco resta 120 GB e il piano lo crede 200; i tempi dopo il piazzamento si perdono
  di nuovo (il medio del giro 3).
- Correzione: §3 r. 65 aggiunge "disco gp3 200 GB (`VolumeSize`) e il controllo usa 200 GB"; §3 r. 68 copia l'ordine di
  §4 r. 93; §6.1 un caso che legge gli argomenti di `run-instances` nell'`aws` finto.

### 4. BASSO: §1 chiama MISURATA la licenza di implementazione, che il rapporto della prova dice DEDOTTA

- Dove: §1 r. 40-41: "La licenza su una macchina normale è MISURATA (`docs/rtl-fpga/vivado-licenza/RISULTATI.md`:
  sintesi e implementazione su m7i.4xlarge …)".
- Prova: `docs/rtl-fpga/vivado-licenza/RISULTATI.md` r. 8-10: "per la sintesi (MISURATO: riga "Got license ...
  'Synthesis'") e per l'implementazione (DEDOTTO: riga tagliata più report finali scritti dopo il collegamento …)";
  `risultati/righe-fnx.txt`: per l'implementazione si legge solo "...'Implementation' and/or device 'xcvu47p'".
- Effetto: nessuno sulla corsa (i tempi dopo il routing della prova licenza ci sono, quindi l'implementazione è
  girata); l'etichetta è sbagliata, e la regola del progetto la vuole giusta.
- Correzione: "sintesi MISURATA, implementazione DEDOTTA (riga tagliata, report dopo il routing scritti)".

### 5. BASSO: nel ramo "nessun Python ≥ 3.10" la build finisce con un errore falso

- Dove: §4 r. 89: "se anche così manca, la simulazione si salta e la build (che parte anche con Python 3.6) va
  avanti"; §6 r. 213: "Ogni passo che fallisce scrive `FNX|ERRORE|<passo>`"; §6.2 r. 192 (prova "nessuno: build
  avanti").
- Prova: dopo Vivado, con il flusso `BuildAll`, `aws_build_dcp_from_cl.py` chiama `generate_dcp_tarball`
  (chiamata a r. 377), che usa `get_cmd_output` per lo sha256 della DCP e per `vivado -version` (r. 145-154);
  `get_cmd_output` è `subprocess.run(cmd, shell=True, capture_output=True, text=True)` (r. 92), e `capture_output` e
  `text` esistono da Python 3.7 (documentazione Python, sopra). Con il Python 3.6 di Rocky 8 lo script esce con un
  traceback e un codice diverso da 0 dopo una build buona. La prova di §6.2 non lo vede: qui `python3` è 3.11 o più.
- Effetto: le DCP e i rapporti ci sono (passo 6 parte comunque), ma la console dice `FNX|ERRORE|build` con un
  traceback: si legge come una build fallita.
- Correzione: il passo 5 si giudica dalle DCP presenti (`post_route*.dcp`, o l'ultima che c'è) e scrive "pacchetto non
  fatto (Python < 3.7)" invece di `ERRORE` quando Vivado è uscito con 0; nella prova, un `python3` finto 3.6 per lo
  script della build, o un `aws_build_dcp_from_cl.py` che esce con 1 dopo aver scritto le DCP.

### 6. BASSO: `raccogli.sh` taglia il riassunto a 150 righe, e le righe più importanti escono per ultime

- Dove: §3 r. 66 (`raccogli.sh`: "etichetta, allarme, cartella; stampa anche le ultime righe di avanzamento");
  §4 r. 93-94 (righe `FNX|util`, `util_cl`, `tempi`, `percorso` dal passo 6, poi `FINE`).
- Prova: il modello `fase3a/aws/raccogli.sh` r. 64 stampa il riassunto da incollare con `… | head -150` (anche r. 51).
  Con i limiti scritti nel piano le righe possono superare 150: simulazione 20 righe di avanzamento + esito + 6
  differenze + velocità = 28; `ERROR`/`CRITICAL WARNING` "al più 15 per passo" (§6 r. 208) per build e rapporti = 30;
  "ultime righe del log" per ogni passo che non esce con 0, 15 come nella prova licenza
  (`vivado-licenza/sulla_macchina.sh` r. 34), fino a 6 passi = 90; totale 148 prima di `INIZIO`, kit, file, `util`,
  `tempi`, `Slack` e `FINE`. In una corsa tipica sono circa 100, quindi capita solo quando molti passi falliscono.
- Effetto: quando capita, le righe tagliate sono proprio le ultime: risorse dentro `pblock_CL`, WNS e percorso, cioè
  la domanda principale. Il file intero resta in CloudShell, ma nella prova licenza Mirco non è riuscito a scaricarlo
  dal telefono (`vivado-licenza/RISULTATI.md` r. 30).
- Correzione: `raccogli.sh` stampa prima le righe `FNX|(util|util_cl|tempi|percorso|FINE|ERRORE)` e poi le altre, oppure
  alza il taglio con la riga di controllo `righe=`; in §6.1 un caso con 200 righe.

### Conteggio per voto

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 1 | 5 |

## Punti confermati (controllati, giusti)

1. **Vivado della build in primo piano:** `subprocess.run(cmd, shell=True, check=True)` (`aws_build_dcp_from_cl.py`
   r. 372): il passo 5 finisce quando finisce Vivado, quindi "mai due Vivado insieme" regge; e `timeout` ferma anche
   Vivado (prova qui sopra).
2. **File della CL nella sintesi:** `encrypt.tcl` copia `*.{v,sv,vh,svh,inc}` di `design/` in `src_post_encryption`
   e la sintesi legge `*.{s,}v` con `-sv`: entrano i 6 file del piano; i `.vh` si trovano accanto. Vincoli
   `xdma_shell_cl_pnr_user.xdc`, `cl_synth_user.xdc`, `cl_timing_user.xdc` presenti nel modello.
3. **`pblock_CL`:** creato in `xdma_shell_level_1_fp_cl.xdc` r. 28, letto prima di `opt_design`: la util su post_opt
   con `-pblocks pblock_CL` è possibile.
4. **`waves.tcl` della nostra cartella:** `SCRIPTS_DIR` è la cartella del primo Makefile (`Makefile.header.inc`
   r. 45), cioè `$CL_DIR/verif/scripts`: cambiare la copia basta, senza toccare il kit.
5. **Funzioni del banco AWS della tabella §5:** tutte in `sh_dpi_tasks.svh` (r. 189-201, 410, 454, 509, 527, 575,
   583); `report_pass_fail_status` in `common_base_test.svh` r. 44.
6. **Coda delle risposte B:** il DMA H2C del modello dà "finito" all'ultima battuta (`sh_bfm.sv` r. 705) e le
   risposte B vanno in `cl_sh_b_resps` (r. 720-730), da cui `poke_pcis*` tolgono una risposta (r. 1535-1583): il
   problema che il piano previene esiste. Il modello manda una battuta ogni 2 cicli (`wvalid` si spegne dopo ogni
   presa, r. 694).
7. **Ricette di clock:** senza `--aws_clk_gen` le ricette restano predefinite (A1); `-f`, `-p`, `-o`, `-r` esistono per
   la voce B "build oltre 16 h".
8. **Sottomodulo delle IP:** `hdk_setup.sh` prende la punta del ramo `Vivado_2025.2-hdk/common/ip`, non il commit
   fissato (r. 233-235): il piano scrive il commit delle IP in `FNX|kit`, che è la cosa giusta.
9. **Conti dei tempi:** 5 + 30 + 2 + 180 + 960 + 40 = 1.217; con l'avvio 1.232; 252 × 300 = 75.600 s ≤ 86.400; atteso
   353-832 min. Yosys: 341.312 LUT (26,2%), 194.880 / 600.960 = 32,4%, 1.280 / 2.016 = 63,5%.

## Punti aperti (prevenzioni gratis, non rilievi)

- **A1. User-data sotto 16 KB.** Il modello della 3a è già 9.819 byte (`wc -c fase3a/aws/sulla_macchina.sh`) e P10
  aggiunge Python, `dnf`, kit, simulazione, build, rapporti. La prova di §6.1 lo vede prima di spendere, ma il piano
  non dice cosa fare se supera: la via semplice è uno user-data piccolo che scarica `sulla_macchina.sh` al commit con
  il suo sha256.
- **A2. Disco da 200 GB.** Il volume più grande serve solo se cloud-init dell'immagine allarga partizione e file system;
  non verificato. `df` in `FNX|kit` lo dice; si può aggiungere che sotto una soglia (per esempio 80 GB liberi) la build
  scrive un avviso.
- **A3. Coda B nel `tb` finto** (aperto A3 del giro 3, non preso né motivato in §9). Percorso verificato:
  `tb.card.fpga.sh.cl_sh_b_resps` (`tb.sv` r. 51, `card.sv` r. 23, `fpga.sv` r. 33, `sh_bfm.sv` r. 54). Il numero di
  risposte per DMA dipende dai tagli a 4 KB del modello.
- **A4. Cartella corrente di XSIM.** `xsim` gira con `cd $(SIM_DIR)` = `$CL_DIR/verif/sim/xsim/fnx_cl_f2_base_test_sv`
  (`Makefile.common.inc` r. 133, `Makefile.xsim.inc` r. 62): il nome fisso della traccia deve essere assoluto o la
  traccia va messa lì.
- **A5. Codice di uscita di `make`.** `xsim … | grep | sed` (r. 62): `make` esce con il codice di `sed`, quindi 0 anche
  se il test fallisce; l'esito va preso solo dal test (come il piano fa).
- **A6. Console.** La vecchia documentazione AWS dava al più 64 KB di console; `raccogli.sh` sovrascrive il file salvato
  a ogni lettura (`fase3a/aws/raccogli.sh` r. 29). In 21 h le righe `FNX` più il boot possono avvicinarsi; la riga
  `righe=` lo segnala.

## Step 0: Scope Challenge

- Cosa c'è già: `fase3a/aws/*` (lancia, raccogli, tetto, prove finte), `vivado-licenza/*` (Vivado su m7i, righe
  `ERROR`, resta accesa fino al tetto), il kit AWS (creazione della CL, Makefile della simulazione, build), il banco di
  P9 (`rtl_cl.Macchina`). Il piano riusa tutto; i file nuovi sono test SV, registratore, traccia, `rapporti.tcl`.
- Complessità: 12 file nuovi in §3 (più di 8) → domanda di struttura. Decisione (deciso da Claude, da rivedere):
  **struttura originale**; una più piccola toglierebbe prove (§6) o il registratore, cioè impegni già approvati.
  Nessun taglio. Risultato: `scope accepted as-is`.
- Ricerca: precedente del repo già provato (3a, prova licenza) → nessuna ricerca generale; fonti mirate sopra.
- TODOS: non c'è `TODOS.md`.

Righe di realtà (`gstack-plan-reality rows --phase eng`):
- premise-table: 14 premesse del piano controllate con riga di file; 1 falsa (licenza di implementazione MISURATA,
  rilievo 4); unverified=4 (velocità XSIM, durata build, crescita del disco, dimensione dello user-data).
- already-done: `git log` del piano: 4 commit di P10 (`a4e5cffc`, `d0857575`, `a79b7a76`, `85471a0c`), nessun revert;
  gli script di P10 non esistono ancora.
- surface-check: `--new_cl_name`, `-c/-m/--no-encrypt/-f/-p/-o/-r/--aws_clk_gen`, `hdk_setup.sh -s`, `make
  fnx_cl_f2_base_test`, `timeout -k` verificati; `report_utilization -pblocks` è di Vivado, non provato qui.
- binding-decisions: `gstack-decision-search` dà i giri 1-3 di P10; il piano non le contraddice.
- numbers: rifatti (sopra); costo senza disco e IPv4 (rilievo 1).
- deferred-asks: nessun issue collegato: pass.
- pr-count: nessuna PR in questo passo (solo piano): pass.

REALITY: premise-table finding 1 falsa, unverified=4 docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:40
REALITY: already-done pass nessun lavoro già fatto sugli script di P10 docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:60
REALITY: surface-check pass comandi e opzioni del kit esistono docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:92
REALITY: binding-decisions pass decisioni dei giri 1-3 rispettate docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:263
REALITY: numbers finding costo senza disco e IPv4 docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:121
REALITY: deferred-asks pass nessun issue collegato docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:3
REALITY: pr-count pass nessuna PR in questo passo docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:6

## Sezione 1: Architettura

```
CloudShell (Mirco)                         m7i.4xlarge (user-data, root)
 lancia.sh ── run-instances + allarme ──►  0 freni (shutdown +1260, poweroff -f)  FNX|INIZIO
     │                                     1 file al commit (sha256)
     │ stampa: fine sicura / ora limite    2 Vivado, Python>=3.10?, wget, aws-fpga, hdk_setup (LFS controllato)
     │                                     3 create_new_cl.py, design/, test, traccia
     │                                     4 make fnx_cl_f2_base_test (XSIM)   ── errore? si va avanti
     │                                     5 aws_build_dcp_from_cl.py (Vivado, 16 h) ── tempo? si va avanti
     │                                     6 rapporti.tcl (ultima DCP dei tempi)
     │                                     7 FNX|FINE, resta accesa fino al tetto
 raccogli.sh ◄── get-console-output ─────  console seriale (righe FNX)
     └─ termina, cancella allarme, controlla che non resti niente
```
- Rilievi: 2 (ora limite), 3 (disco in `lancia.sh`), 6 (taglio del riassunto).
- Due forme: il piano non crea un modulo con interfaccia pubblica (script di una corsa): non serve.
- Guasto realistico per strada nuova: console che perde righe (A6, rilievo 6); disco che non cresce (A2).
- Disposizioni: 2, 3, 6 → correggere (deciso da Claude, da rivedere).

## Sezione 2: Qualità

- Rilievi: 1 (calcolo a mano contro la regola), 4 (etichetta di verifica), 5 (errore falso nel ramo Python 3.6).
- Errori gestiti: ogni passo con `timeout -k`, `FNX|ERRORE|<passo>`, controllo LFS, `wget`: bene.
- Disposizioni: 1, 4, 5 → correggere.

## Sezione 3: Prove

Framework: script bash di prova come nella 3a (`test_aws_finto.sh`, `test_macchina.sh`) e Verilator 5.054 per il test SV.

```
STRADE DEL CODICE                                   FLUSSI DI MIRCO
[+] lancia.sh                                       [+] comando 1
  ├── [★★★ PREVISTO] zona, quota, allarme, prova   ├── [★★ PREVISTO] due ore stampate
  ├── [GAP] VolumeSize 200 GB (rilievo 3)          └── [GAP] ora limite ≥ fine sicura (rilievo 2)
  └── [★★ PREVISTO] user-data < 16 KB              [+] comando 2
[+] sulla_macchina.sh                                 ├── [★★★ PREVISTO] macchina già cancellata
  ├── [★★★ PREVISTO] Python: collegamento/dnf/nessuno├── [★★ PREVISTO] non ancora finita
  ├── [GAP] build buona con Python 3.6 (rilievo 5) └── [GAP] più di 150 righe FNX (rilievo 6)
  ├── [★★★ PREVISTO] LFS, wget, cartelle, tempi max
  ├── [★★★ PREVISTO] VIOLATED, post_phys_opt, tempo scaduto
  └── [★★ PREVISTO] nessuno spegnimento dopo FINE
[+] fnx_cl_f2_base_test.sv
  ├── [★★★ PREVISTO] PASS e FAIL con tb finto
  └── [GAP] coda B con il nome gerarchico vero (A3)
[+] costo.py / costo.awk
  └── [GAP] non previsti (rilievo 1)
COPERTURA: 13/18 strade previste (72%) | GAP: 5
```
Test da aggiungere (con la loro scheda nel Test Plan): VolumeSize nell'`aws` finto; ore stampate contro i massimi;
`python3` 3.6 finto per lo script della build; 200 righe FNX in `raccogli.sh`; `costo.py` = `costo.awk`.
Test Plan salvato in `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261222-132659.md`.

## Sezione 4: Prestazioni

- XSIM: velocità non nota; il piano ha il tempo massimo, l'avanzamento ogni 5% e la traccia corta come B: bene.
- Memoria: XSIM e Vivado uno dopo l'altro su 64 GiB (la guida AWS chiede almeno 32 GiB, r. 228): bene.
- Nessun rilievo.

## Voce esterna

Outside voice unavailable: Codex non installato (`CODEX_MODE: not_installed`) e agente `Plan` non offerto (nessuno
strumento Agent in questa sessione). Fix: il coordinatore lancia un revisore esterno con solo file e domanda.
(OUTSIDE_VOICE_UNAVAILABLE)

## Decision ledger

### R1-R6: correzioni dei rilievi 1-6
Finding: rilievi 1 (MEDIO) e 2-6 (BASSO), confidenza 9/10, righe citate sopra, revisore gstack giro 4
Plan baseline: piano al commit `85471a0c`
Runtime evidence: righe del kit e dei modelli citate; conto del costo eseguito; prova di `timeout`
Comparison grid: A) correggere come scritto nel rilievo; B) lasciare com'è
Question D1: correggere i rilievi 1-6 come scritto? Recommendation: A, perché sono gratis e tolgono errori provati.
Header: Correzioni giro 4
Options:
A) Correggere
Correzioni di testo e due prove in più, circa 0,25 g.
B) Lasciare
Il piano resta con i difetti descritti.

State: approved
Actual answer: A, deciso da Claude, da rivedere (revisore lanciato da un altro agente)
Accepted scope: correzioni dei rilievi 1-6 nel piano; nessun codice in questo passo
History: —

### S1: struttura
Question D0 (plan-eng-review-structure): struttura originale o più piccola? Recommendation: originale.
State: approved
Actual answer: Original arrangement, deciso da Claude, da rivedere
Accepted scope: struttura del piano invariata

Approval readiness: PASS (S1, R1-R6: decisioni di Claude, da rivedere)

## NOT in scope

- AFI e prove sulla F2: fuori dalla corsa come dice il piano (ruolo IAM, sì di Mirco a parte).
- Alzare il tetto a 1.435 min: già deciso nel giro 3 di non farlo.

## What already exists

- `fase3a/aws/*` e `vivado-licenza/*`: si copiano e si cambiano (piano §3).
- Kit AWS: `create_new_cl.py`, Makefile della simulazione, build: usati così come sono.
- Banco di P9: registra la traccia senza cambiare i file di P9.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Si vede? |
| --- | --- | --- | --- |
| ora per `raccogli.sh` | caso lento, Mirco rispetta l'ora limite | rilievo 2 | sì (dice "non finita"), ma la regola è sbagliata |
| disco | resta 120 GB | rilievo 3, A2 | sì (`df` in `FNX|kit`) |
| build con Python 3.6 | errore falso | rilievo 5 | sì, ma ingannevole |
| riassunto | righe dei rapporti tagliate | rilievo 6 | sì (`righe=`), file in CloudShell |
| user-data | oltre 16 KB | prova §6.1 | sì, prima di spendere |

Nessun guasto senza prova, senza gestione e silenzioso: 0 buchi critici.

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity.

## Implementation Tasks

- [ ] **T1 (P2, human: ~1h / CC: ~10min)** — costo — `costo.py` e `costo.awk` con disco e IPv4; numeri del §4
  - Surfaced by: Qualità — rilievo 1
  - Files: `lab/rtl-fpga/fase3/aws/costo.py`, `costo.awk`, piano §3-§4
  - Verify: i due programmi danno lo stesso tetto (circa 19,8 €)
- [ ] **T2 (P2, human: ~30min / CC: ~5min)** — `lancia.sh` — fine sicura e ora limite coerenti; §2 e §4 allineati
  - Surfaced by: Architettura — rilievo 2
  - Files: piano §2 r. 52, §4 r. 108-116
  - Verify: caso in `test_aws_finto.sh` che confronta le ore stampate con i massimi
- [ ] **T3 (P2, human: ~20min / CC: ~3min)** — §3 — `VolumeSize` 200 GB e ordine delle DCP in `rapporti.tcl`
  - Surfaced by: Architettura — rilievo 3
  - Files: piano §3 r. 65 e 68, §6.1
  - Verify: l'`aws` finto vede `VolumeSize: 200`
- [ ] **T4 (P3, human: ~5min / CC: ~1min)** — §1 — etichetta DEDOTTA per l'implementazione
  - Surfaced by: Qualità — rilievo 4
  - Files: piano §1 r. 40-41
  - Verify: lettura
- [ ] **T5 (P3, human: ~30min / CC: ~5min)** — passo 5 giudicato dalle DCP
  - Surfaced by: Qualità — rilievo 5
  - Files: piano §4 r. 89 e 92, §6.2
  - Verify: prova con uno script della build che esce con 1 dopo aver scritto le DCP
- [ ] **T6 (P3, human: ~30min / CC: ~5min)** — `raccogli.sh` mostra prima le righe dei rapporti
  - Surfaced by: Architettura — rilievo 6
  - Files: piano §3 r. 66, §6.1
  - Verify: caso con 200 righe FNX

Lista JSONL per `/autoplan`: **non scritta** (il compito vieta di scrivere nel repo oltre al rapporto; la lista di
prima, di P9, resta com'è).

## Unresolved decisions

Nessuna.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 4 unverified premises
- Architecture Review: 3 issues found
- Code Quality Review: 3 issues found
- Test Review: diagram produced, 5 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; agente Plan non offerto)
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 1/1

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/plan-eng-review` outside voice) | Independent 2nd opinion | 4 | unavailable | nessuna (non disponibile) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | issues_open | 6 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto), nessun rilievo.
- **VERDICT:** nessuna revisione CLEAR in senso gstack (6 rilievi aperti, 0 critici e 0 alti: PULITO per la regola del progetto); eng review required

NO UNRESOLVED DECISIONS

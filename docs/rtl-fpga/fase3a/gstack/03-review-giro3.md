# Fase 3a, giro 3: revisione del codice con la skill gstack `review` (full review, `--all-specialists`)

- **Skill:** gstack `review` (`/root/.claude/skills/gstack/review/SKILL.md`, versione 1.0.0 della skill), gstack al commit
  `c2a5f2ad6` (file VERSION: 1.111.7.0). Lette per intero: SKILL.md, `sections/` (preamble, plan-completion,
  full-workflow, review-army, edge-case-audit, shared-code-reuse), `checklist.md`, `references/` (blocker-gate,
  secondary-flows, specialist-dispatch), `greptile-triage.md`, tutti gli `specialists/`, `design-checklist.md`, e le
  sezioni QA richiamate (`qa/sections/exploratory.md`, `scope.md`, `system-functional.md`, template del rapporto).
- **Repository rivisto:** `/home/claude/fenvix`, ramo `claude/agenti`, HEAD `38bc4197`. Diff rivisto:
  `git diff eb215b96^ HEAD -- lab/rtl-fpga/fase3a docs/rtl-fpga/fase3a/PIANO-3a.md` (base `7a7fb637`, commit
  `eb215b96`, `cfac6d1a`, `0ba193ef`; 22 file, 2.077 righe aggiunte). Codice AWS di confronto: `/home/claude/ext/aws-fpga`
  al commit `c0671419` (HEAD verificato).
- **Specialisti eseguiti:** la selezione della skill (`gstack-review-precision select --all-specialists`) ha dato 10
  specialisti: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting. **Deviazione dalla skill:** in questa sessione non c'è lo strumento Agent e il
  comando `claude` non è autenticato (`claude -p` → "Authentication error"), quindi gli specialisti e l'audit dei casi
  limite sono stati fatti **in questa stessa sessione, uno dopo l'altro, con la loro lista**, non come sottoagenti
  separati. Design: saltato per la sua regola (nessun file di interfaccia nel diff). Revisore esterno della skill
  (Codex): non installato (`CODEX_MODE: not_installed`); come chiesto, nessun altro revisore lanciato.
- **Conteggio dei rilievi (provati):** CRITICO 0, ALTO 2, MEDIO 1, BASSO 4.
- **Decisioni ai punti di approvazione della skill (deciso da Claude, da rivedere):** aggiornamento di gstack
  rifiutato (non si installa niente); ricerca delle esperienze passate solo nel progetto (nessuna trovata), impostazione
  di gstack non cambiata; nessun piano legato al ramo nei `docs/designs/`, quindi il piano usato è
  `docs/rtl-fpga/fase3a/PIANO-3a.md` (bersaglio dato); "Fix-First": niente correzioni (questa revisione non tocca i
  file del repository), tutti i rilievi restano aperti per l'autore.

Tutte le prove e le sonde sono state fatte in `/tmp/giro3-review/` su una copia dei file (`git archive` di HEAD).
Nella copia ho cambiato solo i percorsi `/tmp/fnx-3a*` → `/tmp/giro3-review/out/...` e `prendi_aws.sh` (solo il
controllo sha256, senza `git fetch/checkout` sul clone di AWS), perché `prove.sh` scrive in `risultati/` del
repository.

## Prove esistenti, rifatte (MISURATO qui, 21/12/2026 13:40 UTC)

| Prova | Esito |
| --- | --- |
| `banco/prove.sh` | 19 su 19 PASSA, 40 s; taratura uguale a `risultati/taratura.txt` (1:5/3 … 64:68/66) |
| `aws/test_macchina.sh` | `TEST MACCHINA: OK` |
| `aws/test_aws_finto.sh` | `TEST AWS FINTO: OK` |
| `conto/prova_otto.sh` | `PROVA OTTO: OK` |
| `misura.c` + `piattaforma_vera.c` compilati con `-Wall -Wextra -Werror` contro l'SDK, lanciati senza FPGA | `attach BAR0 (OCL) fallito`, `FNX|ERRORE|piattaforma non aperta`, codice 1 (come dice il piano §10) |

## Rilievi corretti (da correggere, con la prova)

### ALTO 1 — Se la prova dell'indirizzo fisico fallisce, il programma non si ferma e scrive 2 MiB fuori dal buffer

- **File e riga:** `lab/rtl-fpga/fase3a/misura/misura.c:402-406` (riscaldamento) e `:411-417` (il giro delle misure
  parte comunque); scritture in `misura_m5` (r. 268), `misura_m2` (r. 212), `misura_banda(0)` (r. 241).
- **Cosa succede:** il riscaldamento legge `posto(0)` con il confronto; se l'indirizzo fisico è sbagliato il confronto
  fallisce e c'è una riga `ERRORE`, ma `main` va avanti con tutte le misure. M5, M2 e M4 fanno scrivere il generatore
  all'indirizzo non verificato; M3 e M4 stampano righe con numeri (M3 senza nessuna riga di errore sua). Il piano dice
  il contrario: §2 "prima di tutto … prova dell'indirizzo fisico", "se uno fallisce: riga FNX|ERRORE, niente numero";
  §7 R1 "la prova del disegno lo scopre prima delle misure e la corsa passa al piano B di G2". Sulla F2 un indirizzo
  sbagliato vuol dire scritture PCIM in memoria di un'altra parte della macchina (può bloccarla e far perdere il resto
  della corsa, M7 e la riga `FNX|FINE`); `sulla_macchina.sh` poi riprova (r. 91-95) e ripete le stesse scritture.
- **Prova (sonda):** copia di `piattaforma_finta.cpp` in cui `pf_buffer` dà `PA + 2 MiB` mentre la memoria finta resta
  a `PA` (indirizzo sbagliato ma allineato, il caso R1). Comando:
  `FNX_PA_SBAGLIATO=1 FNX_TRACCIA=1 misura_finta --campioni 20 --solo M8,M5,M6,M1,M2,M3,M4`. Risultato: codice 1,
  `FNX|ERRORE|confronto dei dati fallito (0xb0), indirizzo 0x400200000` già nel riscaldamento, poi **521 scritture AW,
  513 da 4 KB**, tutte fuori dal buffer, e queste righe stampate:
  `FNX|M3|in_volo=32|indirizzo=cresce|…|GB/s=15.80|…` (8 righe M3) e `FNX|M4|in_volo=1|indirizzo=fisso|…|GB/s=15.75|…`.
  La prova G4 esistente copre solo l'indirizzo 0 (`FNX_PA=0`), non un indirizzo diverso da 0 ma sbagliato.
- **Correzione proposta:** nel riscaldamento fare la prova completa (scrittura del generatore + `disegno_giusto` letto
  dall'host + lettura con confronto) e, se fallisce, `ERRORE` e uscita con codice 1 **prima** di ogni misura con PCIM;
  in `sulla_macchina.sh` riconoscere questo errore (per esempio codice di uscita 3) e non riprovare sulla stessa
  immagine. Aggiungere a `prove.sh` il guasto "indirizzo sbagliato diverso da 0" (variabile della finta come nella
  sonda) che controlla: nessuna AW fuori dal buffer, nessuna riga `FNX|M3`/`FNX|M4`.

### ALTO 2 — Sulla F2 il controllo dei contatori della shell non gira: diventa un AVVISO

- **File e riga:** `lab/rtl-fpga/fase3a/misura/piattaforma_vera.c:85` (`fpga-describe-local-image` cercato nel `PATH`
  se manca `FNX_CLI`); `lab/rtl-fpga/fase3a/aws/sulla_macchina.sh:52-56` e `:82` (gli strumenti si compilano in `$STR`
  e si chiamano sempre col percorso intero; `misura` parte senza `FNX_CLI` e senza `$STR` nel `PATH`).
- **Cosa succede:** `pf_metriche` lancia `fpga-describe-local-image -S 0 -M` dal `PATH`. `sulla_macchina.sh` non
  installa gli strumenti (scelta del piano: "senza installare niente") e non imposta `FNX_CLI`
  (`grep -n "FNX_CLI\|PATH=" aws/sulla_macchina.sh` → nessuna riga). Se l'immagine della macchina non ha già gli
  strumenti nel `PATH`, `pf_metriche` torna 1, `metriche_ok` (misura.c r. 143) stampa solo
  `FNX|AVVISO|…: contatori della shell non letti` e il controllo del piano §2 ("contatori della shell prima e dopo
  ogni misura: se un contatore di errore sale, ERRORE e immagine ricaricata") non c'è più, senza errore; anche
  `contatore_shell` di M3/M4 esce 0.
- **Prova:** (1) sonda: `pf_metriche` di `piattaforma_vera.c` compilata contro l'SDK e chiamata con
  `PATH=/usr/bin:/bin` senza `FNX_CLI` → `pf_metriche=1 write=0`. (2) La documentazione pubblica di AWS per F2 mette
  gli strumenti nel `PATH` con `source sdk_setup.sh` (che chiama `install_fpga_mgmt_tools.sh`, `cp -f … fpga-*
  $BASE_PATH/bin`, r. 50 nel codice AWS a c0671419): [SDK README F2](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/sdk/README.html);
  una domanda su re:Post mostra gli strumenti "not found" finché non si fa `source sdk_setup.sh`:
  [re:Post](https://repost.aws/questions/QU15xukl_tSM6XAyVc-5m2mA/help-fpga-clear-local-image-not-found).
  Che l'AMI FPGA Developer 1.19.5 li abbia già nel `PATH` non l'ho trovato scritto da nessuna parte (cercato nel repo e
  nelle due pagine sopra). (3) `test_macchina.sh` non può scoprirlo: usa la piattaforma finta, la cui `pf_metriche`
  non chiama niente.
- **Correzione proposta:** in `sulla_macchina.sh`, prima delle chiamate a `misura`,
  `export FNX_CLI=$STR/fpga-describe-local-image`; in `misura.c`, se `pf_metriche` fallisce sulla piattaforma vera,
  `ERRORE` (non AVVISO), o almeno un controllo all'avvio. In `test_macchina.sh`, controllare che `misura` riceva
  `FNX_CLI` uguale a `$STR/fpga-describe-local-image`.

### MEDIO 1 — Con la riprova, `otto.py` e `otto.awk` leggono righe diverse e danno t_x diversi

- **File e riga:** `lab/rtl-fpga/fase3a/conto/otto.py:42-46` (prende la **prima** riga M1/M2/M3), `:91` (M4 fra le
  prime due); `lab/rtl-fpga/fase3a/conto/otto.awk:46-49` (prende l'**ultima**). Nessuno dei due guarda le righe
  `FNX|ERRORE` o `FNX|riprova`.
- **Cosa succede:** `sulla_macchina.sh` (r. 91-95) rifà tutte le misure se il primo tentativo ha un errore, e mette le
  righe di tutti e due i tentativi sulla console (più quelle del piano C1). Il piano mette le bande per ultime proprio
  perché possono rompere PCIM (§2, R2): il caso "tentativo 1 fallisce in M3, tentativo 2 va bene" è quello atteso.
  Allora `otto.py` usa i numeri del tentativo fallito e `otto.awk` quelli del tentativo buono, e la regola del progetto
  "rifatto in un secondo modo indipendente" dà due risultati diversi senza dirlo. `prova_otto.sh` prova l'uguaglianza
  solo su righe di una corsa sola.
- **Prova:** file con due tentativi (M1 p50 250 e 300, M2 503 e 600, M3 10 e 12 GB/s, in mezzo
  `FNX|ERRORE|M3: …` e `FNX|riprova|tentativo 1 fallito`), comandi `python3 conto/otto.py due.txt risultati/taratura.txt`
  e `awk -f conto/otto.awk risultati/taratura.txt due.txt`: python `PCIM diretto: t_x(8) fra 7.87 e 17.78 µs`, awk
  `PCIM diretto: t_x(8) fra 8.31 e 18.07 µs`.
- **Correzione proposta:** in tutti e due, usare solo le righe dopo l'ultima `FNX|INIZIO_MISURA` (o dopo l'ultimo
  `FNX|riprova`) del tentativo riuscito, oppure fermarsi con codice 2 se una misura compare più di una volta; aggiungere
  a `prova_otto.sh` il caso con due tentativi.

### BASSO 1 — `raccogli.sh` lascia un file in /tmp a ogni chiamata

- **File e riga:** `lab/rtl-fpga/fase3a/aws/raccogli.sh:13` (`TT=$(mktemp)`, mai cancellato).
- **Prova:** dopo una sola corsa di `test_aws_finto.sh` in /tmp c'erano 39 file `tmp.*` nuovi da 275 byte, tutti copie
  di `tetto.sh` (prima riga "Fase 3a: l'unico posto dei tempi"); li ho tolti io (erano della mia prova).
- **Correzione:** `trap 'rm -f "$TT"' EXIT` dopo `mktemp`.

### BASSO 2 — Il piano C1 (`--base 0x1100`) non è mai provato con un generatore che risponde

- **File e riga:** `lab/rtl-fpga/fase3a/banco/piattaforma_finta.cpp:113` (ogni indirizzo OCL ≥ 0x100 risponde
  `0xdeadbeef`, quindi la base di `cl_sde` non arriva mai al generatore); `aws/test_macchina.sh:92-96` prova C1 solo con
  `FNX_GUASTO=slverr`.
- **Prova:** `misura_finta --base 0x1100 --campioni 2 --solo M1` → `FNX|AVVISO|0x14 alla partenza = 3735928559 …` e
  `FNX|ERRORE|tempo massimo: il generatore non finisce (via 2)`. Il codice di `cl_sde.sv` (r. 875-876: 0x1100-0x11fc al
  generatore, r. 1044 `cfg_addr = cfg_tst_addr[7:0]`) dice che gli indirizzi di `misura` stanno nella finestra giusta,
  ma nessuna prova lo esegue.
- **Correzione:** nella finta, una variabile (per esempio `FNX_BASE`) che toglie la base prima di passare l'indirizzo
  al generatore, e un caso C1 senza guasti in `test_macchina.sh`.

### BASSO 3 — Il piano dice "M2 − M1 = LW + 4 con n = 1", la taratura e il conto usano 3

- **File e riga:** `docs/rtl-fpga/fase3a/PIANO-3a.md:92` contro `risultati/taratura.txt` (riga `1 5 3`), PIANO §5
  ("b(1) = 3 cicli") e `conto/otto.py:89`.
- **Prova:** `taratura.txt` misurata di nuovo qui: `1 5 3`. La differenza nasce dal modo di contare LW (nella finta
  LW ≥ 1); vale 4 ns su L_w.
- **Correzione:** scrivere nel piano la stessa definizione della finta ("LW = cicli fra l'ultimo dato e bresp, almeno
  1") e "LW + 3".

### BASSO 4 — Commento di `misura.c` con un ordine che non è quello del piano

- **File e riga:** `lab/rtl-fpga/fase3a/misura/misura.c:408-410`: "ordine del piano: M8, M5, M6, M1, M2, M7, M3, M4";
  il piano §2 dice M9, M8, M5, M6, M1, M2, M3, M4 e poi M7 in una seconda chiamata (come fa davvero
  `sulla_macchina.sh` r. 93 e 111). L'ordine predefinito mette M7 prima delle bande.
- **Prova:** lettura delle righe citate; `test_macchina.sh` conferma gli argomenti `--solo M8,M5,M6,M1,M2,M3,M4` e poi
  `--solo M7`. Sulla F2 l'ordine predefinito non si usa, quindi nessun numero cambia.
- **Correzione:** allineare l'ordine predefinito e il commento al piano.

## Confermati (controllati e giusti)

- Registri di `atg_registri.h` contro `cl_tst.sv` (r. 162-257, mux di lettura r. 460-530): 0x80 = conferme bresp
  (`wr_cyc_count`, r. 667-671), 0x88 = letture mandate, 0xa0 = raffiche di risposta, 0xf0/0xf8 timer, bit 13:8 e 21:16
  degli spostamenti, 0x14 meno 1 con tetto `NUM_RD_TAG` (r. 397). Il generatore in `cl_pcim_mstr.sv` ha gli stessi
  parametri del banco (`DATA_WIDTH=512`, `NUM_RD_TAG` predefinito 512).
- Regola (b) della lettura in anticipo: `rd_cyc_holdoff <= (rd_cyc_count >= wr_cyc_count)` è registrato (r. 1000-1004),
  quindi al primo ciclo dopo il "via" vale il confronto dei contatori vecchi: la `pulizia()` (0x88 ≥ 0x80 prima del via)
  è la regola giusta; anche dopo la lettura da buttare dentro `prepara` la pulizia si ricontrolla (fino a 3 volte).
- `OCL 0x300` di M6: `slv_sel = addr[24:8]` = 3 → `hbm_stat_cfg_bus` (`cl_dram_hbm_dma.sv` r. 343), bit 2:1 =
  HBM pronta (`cl_hbm_wrapper.sv` r. 238-252): il controllo `((st >> 1) & 3) == 3` è giusto. Finestra HBM
  0x10_0000_0000 (README r. 73) giusta per BAR4 e per XDMA.
- Uscita di `fpga-describe-local-image -M` su F2 (`fpga_local_cmd.c` r. 216-224): i quattro nomi letti da
  `pf_metriche` esistono e lo `sscanf` non confonde `…-error-addr` con `…-error-count`.
- Righe `AFI` e `AFIDEVICE` lette da `carica()` (formato in `fpga_local_cmd.c` r. 70-91 e 283-289); DeviceId 0xF001
  e 0xF002 dai README; caricamento sincrono per default (`fpga_local_cmd_parse.c` r. 154-157).
- `fpga_dma_mem_map_huge`: 2 MiB fissi, `mlockall`, indirizzo fisico da `/proc/<pid>/pagemap` (0 senza root, e
  `misura` si ferma con 0); `fpga_dma_mem_unmap(&buf_va, BUFFER_BYTE)` coerente. Collegamento statico (`lib/*.a`, gli
  `.so` stanno in `lib/so/`): nessun problema di librerie a runtime.
- `nel_buffer`: con 512 giri e spostamento 12 l'ultimo indirizzo è `PA | 511<<12` + 4 KB = `PA + 2 MiB`, giusto
  solo perché `PA` è allineato a 2 MiB, che `main` controlla (r. 397).
- `install_xdma_driver.sh -d` esiste ed è il parametro giusto; il ripiego `a918c51` è dentro lo script.
- Formule di `otto.py` e `otto.awk` contro il piano §5 (PCIM diretto con T_att 1-2 L_r, k solo nel modo PCIM, Δ_s in
  tutti e due i modi), byte della fase 2 (5.090 B → 80 blocchi da 64 B = 5.120 B), margine come `soglia.py` della fase 2.
- Costo: `costo.py` 2,27 € / 5,10 €, `costo.awk` uguale (con `-F=`, come dice il suo commento).
- Freni: `shutdown -h +120` (con systemd `-h` = spegnimento) e il secondo freno `poweroff -f`; il `shutdown -h +15` di
  `fine()` sostituisce quello a 120 min, ma il secondo freno resta a 120 min, quindi il tetto regge.
- User-data 8.651 byte, sotto i 16 KB.

## Aperti, da chiudere con un test (non provati: non contano come rilievi)

- Che l'AMI FPGA Developer 1.19.5 abbia (o no) `fpga-describe-local-image` nel `PATH` di root: decide se ALTO 2 succede
  davvero o resta solo un rischio. Si chiude con `export FNX_CLI=…` senza bisogno di saperlo.
- L_w misura la conferma locale della shell, non l'arrivo dei dati nella memoria dell'host: nel conto a 8 FPGA il
  tempo di volo della scrittura è coperto solo se T_att (1-2 L_r con α = 0) lo contiene. Si chiude solo con la corsa
  (o con un confronto M5 contro L_w + L_r).
- HBM forse non ancora pronta pochi secondi dopo il caricamento, quando parte M6 (in quel caso B_mmio manca e il modo
  con l'host via BAR4 non si calcola). Si chiude sulla F2.
- `curl` all'IMDS senza token in `FNX|INIZIO`: con IMDSv2 obbligatorio il tipo di macchina esce `?` (solo estetica).
- Una riga del kernel sulla console seriale in mezzo a una riga `FNX|` potrebbe falsare il conteggio di `raccogli.sh`.

## Passi della skill (riassunto)

- PR type: mixed (scripts/tooling + application C/C++/Python + docs). Base: `7a7fb637` (data dal compito).
- Scope Check: DRIFT DETECTED (lieve). Intento: piano §2-§4. Consegnato: G1-G6 come §10. Diff letto: tutto
  (22 file). Voci del piano: G1, G2, G3, G5, G6 DONE; G4 PARTIAL (manca il guasto "indirizzo sbagliato diverso da 0",
  vedi ALTO 1); M4 "tempo fino all'ultima conferma (0x80)" CHANGED (orologio dell'host, `ns_host`); controllo dei
  contatori della shell PARTIAL sulla F2 (ALTO 2); piano B di G2 (buffer XDMA) NOT DONE, ed è il seguito di ALTO 1.
  Comportamenti non dichiarati: dopo un errore della prova dell'indirizzo le misure continuano (ALTO 1).
- Gate edits: none detected (17 listed, 17 read; tutti in altri lavori del ramo, nessuno in `fase3a`; patterns:
  RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp). I test di `fase3a` sono tutti nuovi e
  ognuno ha un caso che deve fallire (le prove "senza la regola" di `prove.sh` r. 70-90).
- Approval classes: non lette (`APPROVAL_SOURCE_UNAVAILABLE`, nessun `origin/<base>`). Banned terms: nessuna lista.
- Specialisti (in questa sessione, vedi deviazione in cima): security NO FINDINGS (nessun segreto; file scaricati a
  commit fissato e controllati con sha256; il driver XDMA da `master` è già R7 del piano); data-migration,
  api-contract, state-machines NO FINDINGS (niente database, API o macchine di approvazione); performance NO FINDINGS;
  testing → BASSO 2 e la parte di test di ALTO 1, ALTO 2, MEDIO 1; maintainability → BASSO 4; simplification:
  già snello, niente da togliere; cross-cutting → ALTO 1 (il confine fra la prova dell'indirizzo e le misure).
- Edge-case audit (in questa sessione): ALTO 1, MEDIO 1, BASSO 1. Codex: non installato, nessuna copertura esterna.
- `gstack-review-precision gate` sui due rilievi bloccanti: tutti e due confermati `[CRITICAL]` nella scala della skill
  (difetto di comportamento verificato), qui ALTO perché il danno è sulla macchina di prova, che si cancella: una corsa
  da rifare (2-5 €), nessun dato del progetto perso.
- Registro gstack scritto (`gstack-review-log`, review e edge-case-audit) con `completed:false`: gli specialisti non
  sono stati sottoagenti separati e il revisore esterno della skill non c'era.

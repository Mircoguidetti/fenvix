# gstack plan-eng-review del piano P10, giro 3 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`, ramo `claude/agenti`, commit `96ec844b`
(sha256 del file `099e1634…49cfbdd8`). Revisore: istanza Claude lanciata dal coordinatore, che ha ricevuto i file e la
domanda. Nessun comando verso AWS, nessuna spesa. Prove in `/tmp/gstack-p10-piano3/`; il kit in
`/home/claude/ext/aws-fpga-hdk` (commit `c0671419`) è stato solo letto.

## Cosa ha verificato / cosa NON ha verificato

**Verificato leggendo il kit AWS al commit `c0671419`:**
- build: `aws_build_dcp_from_cl.py` (opzioni, controllo di `CL_DIR` r. 321, `-c` uguale al nome della cartella r. 324-327,
  `capture_output` solo nel pacchetto dopo Vivado r. 92, 145-148), `build_level_1_cl.tcl` (checkpoint post_link,
  post_opt, post_place, post_phys_opt, post_route/VIOLATED, r. 40, 77, 99, 119, 139-144, e i rapporti dei 10 percorsi
  peggiori dopo ognuno), `synth_CL_TEMPLATE.tcl` (legge `*.{s,}v` con `-sv`, nessuna IP);
- preparazione: `hdk_setup.sh` (va solo con `source`, r. 20-24; `-s` salta i download, r. 110; `git lfs pull` senza
  controllo, r. 235 e 287; versione delle IP, r. 242-249), `set_common_env_vars.sh`, `create_new_cl.py` (gira anche con
  Python 3.6: annotazione `list[str]` solo su una variabile locale, r. 39);
- simulazione: `Makefile.header.inc` (controllo con `$(PWD)`, r. 29-34), `Makefile.common.inc` (compile_cl_ips.py se
  manca `done`, r. 218-223), `Makefile.xsim.inc` (`xsim … | grep | sed`, `+…` diventano `--define`), `waves.tcl`,
  `fpga.sv` (`` `CL_NAME CL(.*) ``: parametri di default, 8 × 8), `sh_dpi_tasks.svh` (tutte le funzioni della tabella §5
  esistono con quei nomi), `sh_bfm.sv`;
- documenti: guida utente r. 201-205 (Python 3.10), `hdk/README.md` r. 113 (`--no-encrypt`) e r. 123 (30-90 min),
  `supported_vivado_versions.txt` (2025.2 c'è).

**MISURATO qui (gratis):**
- LFS di HLx (`aws-fpga-resources`, ramo `Hlx_1.0-hdk/common/shell_stable/hlx`, commit `2383c2b6`, lo stesso fissato
  nel kit): 112 file, 0,087 GB; LFS delle IP rifatto: 1.631 file, 0,670 GB (rilievo 3);
- `make` con un ambiente vuoto (`env -i`): con `cd` la variabile `PWD` è giusta, con `make -C` no (nota 4);
- una pipe `programma | grep | sed` fermata da `timeout`: 30 righe scritte, 0 arrivate (nota 1).

**Riportato da fonti pubbliche:** guida AWS CloudShell "Service quotas and restrictions": la sessione finisce dopo
20-30 min senza tasti, e solo `$HOME` resta fra una sessione e l'altra (rilievo 2).

**Conti rifatti:** somma dei massimi 5 + 30 + 2 + 180 + 960 + 40 = 1.217 min, con l'avvio 1.232, margine 28 min; allarme
252 × 300 = 75.600 s ≤ 86.400; fine attesa 353-832 min; tetto 21 h × 0,91 = 19,1 €, il 25,6% di 75 €; Yosys
(210 + 263 + 259 + 986 + 570 = 2.288; 7 × 8 + 368 × 8 + 45 = 3.045; × 64 = 341.312, 26,2%; 194.880 / 600.960 = 32,4%;
1.280 / 2.016 = 63,5%).

**NON verificato (non si può qui):** XSIM e Vivado veri; velocità di XSIM; quanto rallenta `waves.tcl`
(`add_wave /` con `--debug typical`); quale `python3` c'è sull'immagine e se `settings64.sh` mette un suo Python prima
del nostro; spazio libero sul disco da 120 GB dell'immagine; se la console si legge dopo la terminazione; se il registro
di `xsim -log` resta completo quando XSIM è fermato da `timeout`.

## Skill ed esito

- Skill: gstack `plan-eng-review`, eseguita per intero (preambolo, scope gate con bersaglio dato, contesto, Step 0 con
  righe di realtà, sezioni 1-4, voce esterna, uscite, registro, cruscotto).
- Voce esterna: **non c'è stata.** Codex non è installato (`CODEX_MODE: not_installed`). La riserva nativa della skill
  chiede l'Agent di tipo `Plan`: in questa sessione di revisore non c'è lo strumento Agent, quindi non si può lanciare.
  Esito della skill: `OUTSIDE_VOICE_UNAVAILABLE`, registrato. Per la regola del progetto la seconda opinione
  indipendente la deve lanciare il coordinatore.
- Decisioni dentro la skill: prese da Claude, **da rivedere** (registro in fondo).
- **Esito: PULITO** (0 critici, 0 alti; 1 medio, 4 bassi).

## Correzioni dei giri 1 e 2: controllo

| Correzione (piano §9) | Esito | Prova |
| --- | --- | --- |
| giro 1: `post_route.VIOLATED.dcp` | giusta | `build_level_1_cl.tcl:139-144`; piano r. 68, 93, 178 |
| giro 1: risorse della CL su post_opt con `pblock_CL` | giusta | floorplan a r. 53, `post_opt` a r. 77 |
| giro 1: `create_new_cl.py` nel clone, `hdk_setup.sh` dalla radice, nome del test | giuste | `create_new_cl.py:38-44`; `hdk_setup.sh:231-235` (percorsi relativi alla radice) |
| giro 1: `--no-encrypt` | giusta | `aws_build_dcp_from_cl.py:263-269` |
| giro 1: 3.045 LUT, +180 a core, 27%, 6-14 h | giuste | conti rifatti sopra |
| giro 2 ALTO + MEDIO: resta accesa fino al tetto, due ore stampate | giusta nel piano (r. 102-110, 52); **nessuna prova la tiene** | rilievo 4 |
| giro 2 MEDIO: cartelle `verif/scripts` e `build/scripts`, Vivado finto che guarda `-source` | giusta | r. 90, 172; `aws_build_dcp_from_cl.py:367`, `build_all.tcl:239`. La frase di r. 175 ("`CL_DIR` dentro la cartella corrente") resta scritta al contrario, ma ora le cartelle esatte sono scritte (r. 90): nessun effetto |
| giro 2 BASSO: build 16 h, tetto 21 h, somme, costo con l'attesa, totali MISURATI, LUT come memoria 32%, voce "XSIM troppo lento" | giuste | conti sopra; `vivado-licenza/risultati/righe-fnx.txt` |
| giro 2 note: Python ≥ 3.10 con i tre rami | giusta | `compile_cl_ips.py:46-48`; script con `#!/usr/bin/env python3` (PATH vale); `create_new_cl.py` e la build vanno con 3.6 |
| giro 2 note: controllo LFS, `timeout -k`, righe `ERROR`, risposte B, niente `compare_data`, `xsc` fra i finti, prova "macchina già cancellata" | presenti | r. 89, 189-192, 172, 168 |
| giro 2 nota 1, seconda metà: `compile_cl_ips.py` da fingere o `done` | **non presa** | rilievo 5 |
| piano r. 89: "IP e HLx … 0,67 GB: misurati" | **HLx non era misurato** | rilievo 3 |

## Rilievi

### 1. MEDIO: se il routing non finisce, la corsa butta la stima della frequenza che la build ha già scritto

- Dove: piano §3 r. 68 e §4 r. 93 (`rapporti.tcl` apre solo post_synth, post_opt, post_route o `post_route.VIOLATED`);
  §7 r. 222-223 ("La build supera 16 h: restano le righe di post_synth e post_opt").
- Prova: `build_level_1_cl.tcl` scrive anche `post_place.dcp` (r. 99) e `post_phys_opt.dcp` (r. 119), e dopo ognuno il
  rapporto dei 10 percorsi peggiori (`post_place_timing.rpt` r. 101-109, `post_phy_opt_timing.rpt` r. 121-129). Se il
  tempo massimo di 960 min arriva durante `route_design` (r. 135), sul disco c'è già un progetto piazzato con i suoi
  tempi.
- Perché conta: la frequenza è "la domanda principale" della corsa (piano r. 55). Con le regole di ora, una build che
  non finisce il routing dà solo le risorse, e la frequenza si perde anche se Vivado l'ha già stimata. Serve un'altra
  corsa (circa 15-19 €) per un numero che c'era.
- Correzione (gratis): `rapporti.tcl` apre l'ultimo checkpoint dei tempi che c'è, in quest'ordine: post_route,
  `post_route.VIOLATED`, post_phys_opt, post_place; la riga `FNX|tempi` dice quale (piazzato o instradato). Restano 3
  aperture, quindi i 40 min non cambiano. In §7 la voce "La build supera 16 h" dice che resta anche la stima dei tempi
  dopo il piazzamento. In `test_macchina.sh` un caso "fermata durante il routing" con solo post_phys_opt.

### 2. BASSO: il comando 2 non ha `export FNX_SHA`, ma si incolla in una sessione CloudShell nuova

- Dove: piano §2 r. 51-52: il comando 1 ha `export FNX_SHA=<commit>;`, il comando 2 no; si lancia fra avvio + 6 h e il
  tetto (r. 108-110).
- Prova: `raccogli.sh` della 3a, da cui si copia, ha `${FNX_SHA:?manca FNX_SHA}` (r. 15) e l'indirizzo del comando
  contiene il commit. La guida AWS CloudShell dice che la sessione finisce dopo 20-30 min senza tasti e che fra una
  sessione e l'altra resta solo `$HOME` ([Service quotas and restrictions](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html));
  lo dice anche `fase3a/aws/raccogli.sh` r. 5. Dopo 6 h la variabile non c'è più: `curl` chiede
  `…/fenvix//lab/…` e fallisce.
- Effetto: niente si rompe e niente si spende in più subito, ma Mirco vede un errore e deve chiedere; intanto la
  macchina resta accesa (0,91 €/h).
- Correzione: il comando 2 del piano e quello che stampa `lancia.sh` sono interi: `export FNX_SHA=<commit>; curl …`.

### 3. BASSO: "IP e HLx con LFS, circa 0,67 GB: misurati dai revisori del giro 2" non è vero per HLx

- Dove: piano r. 89.
- Prova: il revisore esterno del giro 2 ha misurato solo le IP ("dimensione dei file LFS delle IP … circa 0,67 GB",
  `revisore-esterno-P10-piano-giro2.md` r. 25); il gstack del giro 2 mette fra i NON verificati "quanto è grande l'LFS
  di HLx" (`26-plan-eng-review-P10-giro2.md` r. 35). Misurato ora: HLx 112 file, 0,087 GB (commit `2383c2b6`); IP 1.631
  file, 0,670 GB; insieme circa 0,76 GB.
- Effetto: nessuno sui tempi (30 min bastano); è un'etichetta di verifica sbagliata, che la regola del progetto vuole
  giusta.
- Correzione: "IP 0,67 GB (revisore esterno del giro 2) e HLx 0,09 GB (gstack del giro 3), MISURATI".

### 4. BASSO: le prove gratis non tengono i comportamenti aggiunti nel giro 2

- Dove: piano §6.2 r. 170-179 (cosa controlla `test_macchina.sh`) contro §4 r. 89 (tre rami di Python, controllo dei
  puntatori LFS) e r. 102-106 (resta accesa fino al tetto).
- Prova:
  - il modello da copiare spegne la macchina dopo la fine: `fase3a/aws/sulla_macchina.sh:23`
    (`shutdown -h +$DOPO_FINE_MIN`, che sostituisce lo spegnimento del tetto), e `fase3a/aws/lancia.sh:36` vuole
    `__DOPO__` una volta nel file, r. 122 stampa "si spegne … DOPO_FINE_MIN dopo la fine". Il rimedio dell'alto del giro 2
    vive tutto nel cambiare queste tre righe, e §6.2 non ha una prova "dopo `FNX|FINE` nessuno spegnimento prima del
    tetto";
  - i rami "collegamento a `python3.1x`", "`dnf install python3.11`", "nessun Python: simulazione saltata, build avanti"
    e il controllo dei puntatori LFS non sono nella lista di §6.2.
- Effetto: un errore in questi rami si vede solo sulla macchina; per lo spegnimento si torna al caso dell'alto del
  giro 2 (risultati persi).
- Correzione: in `test_macchina.sh` quattro casi: `shutdown` finto che registra gli argomenti e controllo che dopo
  `FNX|FINE` non ci sia un altro spegnimento; `python3` finto vecchio con e senza `python3.11` (e `dnf` finto che
  fallisce); un file delle IP lasciato come puntatore LFS, che deve dare `FNX|ERRORE`.

### 5. BASSO: `compile_cl_ips.py` non è fra i finti, ma qui gira sui puntatori LFS

- Dove: piano §6.2 r. 170-172 (veri `create_new_cl.py`, `generate_sim_file_list.py`, `make -n`; finti solo `vivado`,
  `xsc`, `xvlog`/`xelab`/`xsim`, i download e il clone).
- Prova: `Makefile.common.inc:218-223` lancia `compile_cl_ips.py` ogni volta che manca
  `$(COMPILE_CL_IP_DIR)/done`; lo script compila gli script `*.sh` delle IP (`compile_cl_ips.py:247-257, 294-321`),
  che qui sono puntatori LFS (il proxy blocca `aws-fpga-resources`, `/tmp/p10/prova_git.log`: `lfs rc=2`). È la nota 1
  del giro 2; §9 ha preso solo `xsc`.
- Effetto: nella prova il passo 4 vero (`make` senza `-n`) fallisce sempre prima di `xsc`, quindi il caso "simulazione
  che passa" (esito, prime differenze e velocità copiate sulla console, §5 r. 156) non si prova mai.
- Correzione: in `test_macchina.sh` creare `$(COMPILE_CL_IP_DIR)/done` prima di `make` (il Makefile lo salta), oppure
  un `compile_cl_ips.py` finto nel clone di prova.

### Conteggio per voto

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 1 | 4 |

**Esito: PULITO** (zero critici, zero alti). Il medio e i bassi vanno corretti o scritti con il motivo, e la correzione
ripassa da un revisore nuovo (regola del progetto).

## Note (non contate: piccole, o da tenere quando si scrive il codice)

1. Il bersaglio `run` del kit fa `xsim … | grep -v … | sed …` (`Makefile.xsim.inc`). Con `timeout` la pipe perde ciò che
   `grep` e `sed` tengono nel buffer (prova qui: 30 righe scritte, 0 arrivate). Nella simulazione vera il danno è
   piccolo, perché `sh_bfm.sv:1876` stampa "Address is going to cross 4K boundary" a ogni DMA e svuota il buffer, ma le
   ultime righe di avanzamento sono proprio quelle che servono se XSIM è lento: meglio che il test scriva l'avanzamento
   in un suo file con `$fdisplay` e `$fflush`, e che la macchina legga quello.
2. `hdk_setup.sh` va solo con `source` (r. 20-24), quindi non può stare sotto `timeout` nella shell principale. Se ogni
   passo gira in un `bash -lc` suo (come nella prova licenza, per la licenza nell'ambiente di login), ogni passo deve
   rifare `source settings64.sh` e `source hdk_setup.sh -s` (r. 110: salta i download). `test_macchina.sh` con il
   `hdk_setup.sh` vero se ne accorge.
3. Il collegamento a `python3.1x` va messo primo nel PATH dopo `settings64.sh` e `hdk_setup.sh` (tutti e due cambiano il
   PATH), e la riga `FNX|kit` deve leggere la versione con lo stesso PATH di `make`.
4. `make` va lanciato dopo `cd`, non con `make -C`: il kit guarda `$(PWD)` (`Makefile.header.inc:30`), che con `-C` resta
   la cartella di prima (prova qui con `env -i`).
5. `waves.tcl` fa `add_wave /` e il kit elabora con `--debug typical`: può rallentare XSIM; non misurabile qui. Se la
   corsa dice che XSIM è lento, la prima prova è un `waves.tcl` con solo `run -all`.
6. Il disco dell'immagine è 120 GB (3a) con Vivado e Vitis dentro: lo spazio libero non è noto. Il piano lo legge con
   `df` ma non fa niente se è poco. Alzare il disco in `lancia.sh` (per esempio 200 GB) costa circa 80 × 0,08 $ × 21 / 730 =
   0,18 $.
7. La riga `FNX|kit` potrebbe dire anche il commit di HLx (nota 2 del giro 2).

## Punti confermati (con la prova)

- `-c fnx_cl_f2` va con la cartella `hdk/cl/examples/fnx_cl_f2` (`aws_build_dcp_from_cl.py:324-327`, `create_new_cl.py:48`).
- Il top si simula 8 × 8: `fpga.sv:42` istanzia `` `CL_NAME CL(.*) `` con i parametri di default.
- Nessun `package` nel nostro RTL: l'ordine dei file nella lista di XSIM non conta.
- `rf_diviso_rete256_lutram.v` è letto come SV sia dalla sintesi (`read_verilog -sv`) sia da XSIM (`xvlog --sv`), come
  già nel lint di Verilator.
- I registri della CL che l'host legge dipendono dal numero di parole o dallo stato, non dal tempo
  (`contratti/CL.md` r. 72-82); e `test_kit.sh` rigioca la traccia con un altro seme della shell finta, che lo prova.
- La memoria host del modello è un array associativo SV (`sh_dpi_tasks.svh:88-120`): 9 MB ci stanno.
- Le ricette di default non chiedono `--aws_clk_gen` (r. 341-345: l'errore scatta solo se si passa `clock_recipe`).
- Python: tutti gli script del kit partono con `#!/usr/bin/env python3`, quindi il PATH decide.

## Esecuzione della skill (dettaglio)

### Scope gate
Bersaglio dato dal chiamante con il percorso: eccezione 2, nessuna domanda.

### Preambolo e contesto
`gstack-skill-start`: `SKILL_START_PROTO: 1`, sessione `406-1797944422-69957df9`. Cervello: nessun riassunto. Aside
non c'è (`NEEDS_ASIDE`); ricerca con WebSearch/WebFetch, una domanda senza dati del progetto. Nessun documento di
design né piano CEO: offerta di `/office-hours` non fatta (lavoro già concordato, revisore lanciato; deciso da Claude,
da rivedere). Lezioni passate: 10 caricate; applicate `f2-build-cartella-scripts` e `f2-build-violated-e-pblock`
(confidenza 9/10, 22/12). Storia: `git log` sui file nominati, nessun revert.

### Step 0: Scope Challenge
- Cosa c'è già: modelli della 3a e della prova licenza (lancia, raccogli, tetto, sulla_macchina, prove finte), banco
  di P9, strumenti del kit. Il piano li riusa; i file nuovi sono 7 più le prove.
- Complessità: 12 file nuovi (sopra 8) ma nessun servizio nuovo. Domanda di struttura: tenere l'organizzazione del piano
  (un solo `sulla_macchina.sh`, più `rapporti.tcl` e i file del test) — non c'è una forma più piccola che tenga gli
  stessi comportamenti. **Deciso da Claude, da rivedere: A) Original arrangement.**
- Righe di realtà:
  - `REALITY: premise-table pass 42 affermazioni controllate, 0 false, 1 etichetta sbagliata (rilievo 3), unverified=6 (le voci NON verificate in cima) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:8-35`
  - `REALITY: already-done pass nessuno script P10 esiste ancora (solo stima_yosys.sh e risultati) lab/rtl-fpga/fase3/aws/stima_yosys.sh:1`
  - `REALITY: surface-check pass opzioni -c -m --no-encrypt -f, hdk_setup -s, make target e cartelle controllati sul codice del kit hdk/common/shell_stable/build/scripts/aws_build_dcp_from_cl.py:174-275 (clone in /home/claude/ext/aws-fpga-hdk)`
  - `REALITY: binding-decisions pass il piano segue le decisioni di Mirco (sì alla spesa, tetto 5 sintesi e 75 €) e quelle del giro 2 (accesa fino al tetto) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:3-5`
  - `REALITY: numbers pass tutti i conti rifatti (sopra); HLx misurato ora docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:97-118`
  - `REALITY: deferred-asks pass nessun issue collegato; l'AFI fuori corsa è scritta con il motivo docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:228-231`
  - `REALITY: pr-count pass nessuna PR in questo lavoro (push sul ramo claude/agenti) CLAUDE.md:34`
- Esito: **scope accepted as-is**.

### 1. Architecture review
Confini: CloudShell (lancia/raccogli) ↔ macchina (user-data) ↔ kit AWS; unico canale dei risultati la console. Il
guasto realistico per ogni percorso nuovo è nella tabella "Failure modes". Rilievo 1 (MEDIO). Design twice: il piano non
introduce un modulo con interfaccia pubblica, quindi non si applica. Bandiere rosse: nessuna (una sola fonte dei tempi,
`tetto.sh`).

```
CloudShell                       m7i.4xlarge (user-data, root)                         console seriale
lancia.sh ──run-instances──▶ passo 0 freni ─▶ 1 file+sha ─▶ 2 Vivado/Python/kit ─▶ 3 CL nuova
   │ allarme 252×5 min                     │                                          │
   │                                       ▼                                          ▼
   │                         4 XSIM (≤180 min) ──▶ 5 build (≤960 min) ──▶ 6 rapporti.tcl ──▶ FNX|FINE
   │                                (anche se 4 fallisce)        post_synth/opt/(route|phys_opt|place)
   ▼                                                                           │
raccogli.sh (avvio+6 h … tetto) ◀──get-console-output --latest──────────────────┘ ─▶ termina, cancella allarme
```

### 2. Code quality review
Rilievi 2 e 3 (BASSO). Le note 2-4 sono cose da tenere nel codice. Nessuna occasione di codice comune nuova: il piano
copia i modelli della 3a, che è la scelta giusta (deployment isolati: CloudShell e macchina).

### 3. Test review
Framework: script bash con finti (come 3a), Verilator per `test_kit.sh`. Diagramma:

```
CODE PATHS                                              USER FLOWS
[+] lancia.sh                                           [+] Mirco incolla il comando 1
  ├── [★★ TESTED] zone, quota, allarme, avvio (3a)        └── [★★ TESTED] due ore stampate (§6.1)
  └── [★★ TESTED] tetto vs limite allarme, user-data 16 KB
[+] raccogli.sh                                         [+] Mirco incolla il comando 2 ore dopo
  ├── [★★ TESTED] finita / non finita / già cancellata    └── [GAP] sessione nuova senza FNX_SHA (rilievo 2)
[+] sulla_macchina.sh
  ├── [GAP] dopo FINE nessuno spegnimento prima del tetto (rilievo 4)
  ├── [GAP] Python: collegamento / dnf / niente (rilievo 4)
  ├── [GAP] IP rimaste puntatori LFS (rilievo 4)
  ├── [GAP] simulazione che passa: compile_cl_ips.py vero sui puntatori (rilievo 5)
  ├── [★★ TESTED] sintesi anche se la simulazione fallisce
  ├── [★★ TESTED] rapporti con post_route.VIOLATED e con build fermata
  └── [GAP] build fermata durante il routing → post_phys_opt (rilievo 1)
[+] fnx_cl_f2_base_test.sv
  └── [★★★ TESTED] lint, PASS e FAIL con tb finto, traccia con altro seme (§6.3)

COVERAGE: 9/15 percorsi (60%) | QUALITY: ★★★:1 ★★:8 | GAPS: 6
```

Prove da aggiungere: quelle dei rilievi 1, 2, 4, 5 (artefatto `root-claude-agenti-eng-review-test-plan-20261222-131136.md`
in `~/.gstack/projects/Mircoguidetti-fenvix/`). Nessuna prova da togliere.

### 4. Performance review
Nessun rilievo nuovo. Note 5 e 6 (onda di `waves.tcl`, disco) restano aperte: non misurabili qui. Memoria: 64 GiB
sopra i 32 GiB della guida (`User_Guide…md:228`); mai due Vivado insieme (r. 93).

### Voce esterna
`CODEX_MODE: not_installed`; Agent `Plan` non offerto in questa sessione → `OUTSIDE_VOICE_UNAVAILABLE`, registrato con
`gstack-review-log` (status unavailable).

### TODOS.md
Nessuno (`None`): non c'è `TODOS.md` nel repo e nessun rinvio da tracciare.

## Decision ledger

Tutte le scelte sono "deciso da Claude, da rivedere" (revisore lanciato, regola del progetto). Nessuna rientra nei casi
1-5 dell'autorizzazione (sono correzioni gratis del piano).

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | struttura (Step 0) | A) tenere l'organizzazione del piano | approvata da Claude, da rivedere |
| D2 | 1 MEDIO | A) `rapporti.tcl` usa post_phys_opt / post_place se manca post_route; §7 e prova aggiornati | approvata da Claude, da rivedere |
| D3 | 2 BASSO | A) comando 2 intero con `export FNX_SHA` | approvata da Claude, da rivedere |
| D4 | 3 BASSO | A) etichetta HLx corretta con il numero misurato | approvata da Claude, da rivedere |
| D5 | 4 e 5 BASSO | A) quattro casi in `test_macchina.sh` e `done` (o finto) per `compile_cl_ips.py` | approvata da Claude, da rivedere |

Approval readiness: PASS (D1-D5, risposte: decisioni di Claude in sessione lanciata).

## NOT in scope
- AFI e prove sulla F2 (il piano le tiene fuori: serve un ruolo IAM, sì di Mirco a parte).
- Cambiare il disco o `waves.tcl` subito: sono note da decidere solo se la corsa lo chiede.

## What already exists
`fase3a/aws/*` e `vivado-licenza/*` (riusati), banco di P9 (riusato con `registra.cpp` sopra), strumenti del kit
(`create_new_cl.py`, `generate_sim_file_list.py`, `aws_build_dcp_from_cl.py`, usati così come sono).

## Failure modes

| Percorso | Guasto realistico | Coperto? | Si vede? |
| --- | --- | --- | --- |
| passo 2 kit | `git lfs pull` fallisce in silenzio | controllo dei puntatori (non provato, rilievo 4) | sì, `FNX|ERRORE` |
| passo 4 XSIM | troppo lento, fermato a 180 min | righe di avanzamento (nota 1) | sì, in parte |
| passo 5 build | oltre 16 h durante il routing | **no** oggi (rilievo 1) | sì, ma senza frequenza |
| dopo FINE | spegnimento copiato dalla 3a | **no** prova (rilievo 4) | no: righe perse in silenzio se Mirco arriva tardi |
| comando 2 | `FNX_SHA` mancante | no (rilievo 2) | sì, errore di curl |

Nessun "critical gap": l'unico guasto che sarebbe muto (spegnimento dopo FINE) ha una correzione già scritta nel piano;
manca solo la prova (rilievo 4).

## Worktree parallelization strategy
Sequential implementation, no parallelization opportunity.

## Implementation Tasks
Sintetizzati dai rilievi di questo giro.

- [ ] **T1 (P2, human: ~30min / CC: ~5min)** — piano §3, §4, §7, §6.2 — `rapporti.tcl` con post_phys_opt / post_place
  - Surfaced by: Architecture — rilievo 1
  - Files: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`
  - Verify: rilettura del revisore nuovo
- [ ] **T2 (P3, human: ~5min / CC: ~1min)** — piano §2 — comando 2 con `export FNX_SHA`
  - Surfaced by: Code quality — rilievo 2
  - Files: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`
  - Verify: rilettura
- [ ] **T3 (P3, human: ~5min / CC: ~1min)** — piano §4 r. 89 — HLx 0,09 GB MISURATO
  - Surfaced by: Code quality — rilievo 3
  - Files: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`
  - Verify: rilettura
- [ ] **T4 (P2, human: ~20min / CC: ~3min)** — piano §6.2 — casi spegnimento, Python, LFS, `compile_cl_ips.py`
  - Surfaced by: Test review — rilievi 4 e 5
  - Files: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`
  - Verify: rilettura

I 9 compiti della lista precedente di questo ramo (`tasks-eng-review-claude-agenti-20261222-074819.jsonl`) sono del
piano P9, non di P10: non toccati. Il file JSONL di questo giro non è scritto (il chiamante permette di scrivere solo
questo rapporto): **not persisted**.

## Unresolved decisions
Nessuna.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=6 verdict=complete`), 6 unverified premises
- Architecture Review: 1 issues found
- Code Quality Review: 2 issues found
- Test Review: diagram produced, 6 gaps identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not_installed; riserva nativa Plan non offerta)
- Parallelization: 1 lanes, 0 parallel / 1 sequential
- Lake Score: 5/5

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`codex-plan-review`) | Independent 2nd opinion | 3 | unavailable | not_installed; Plan agent non offerto |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | issues_open | 5 issues (1 medio, 4 bassi), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; riserva nativa Plan non offerta). Il revisore
  esterno della regola del progetto lo lancia il coordinatore.
- **VERDICT:** nessuna revisione CLEAR in senso gstack (issues_open per il medio e i bassi); per la regola del progetto
  il giro è PULITO (zero critici, zero alti). eng review required
NO UNRESOLVED DECISIONS

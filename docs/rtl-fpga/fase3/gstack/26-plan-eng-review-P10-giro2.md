# gstack plan-eng-review del piano P10, giro 2 (22/12/2026)

Bersaglio fisso: `docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md`, ramo `claude/agenti`, commit `c0ca576d`
(sha256 del file `c8e53808…e6ca4b8`). Revisore: istanza Claude lanciata dal coordinatore, che ha ricevuto i file e la
domanda. Nessun comando verso AWS, nessuna spesa. Prove fatte in `/tmp/gstack-p10-piano2/` (copia del clone di prova
`/tmp/p10/af`; il kit in `/home/claude/ext/aws-fpga-hdk` non è stato toccato).

## Cosa ha verificato / cosa NON ha verificato

**Verificato leggendo il kit AWS al commit `c0671419`:**
- le correzioni del giro 1 contro il codice del kit: nome `post_route.VIOLATED.dcp` (`build_level_1_cl.tcl:139-144`);
  floorplan letto prima di `opt_design` e scritto in post_opt (`build_level_1_cl.tcl:53, 67, 77`), con il nome
  `pblock_CL` (`xdma_shell_level_1_fp_cl.xdc:28`); `--no-encrypt` (`aws_build_dcp_from_cl.py:263-269`, `encrypt.tcl:36-42`);
  Python 3.10 (`User_Guide_AWS_EC2_FPGA_Development_Kit.md:201`, `compile_cl_ips.py:46-48`);
- il controllo della cartella: `aws_build_dcp_from_cl.py:321` e `Makefile.header.inc:30` vogliono la cartella
  corrente DENTRO `CL_DIR`; `aws_build_dcp_from_cl.py:367` lancia `vivado -source build_all.tcl` con un nome relativo e
  `build_all.tcl:239` usa `[pwd]` come cartella degli script;
- il modello della shell (`sh_bfm.sv`): DMA, risposte B, `poke_pcis_wc`, `peek_pcis`, memoria host (`sh_dpi_tasks.svh:88-120`);
- `hdk_setup.sh`: scarica anche il sottomodulo HLx con LFS (r. 278-288), oltre alle IP.

**MISURATO qui (gratis):**
- `create_new_cl.py` vero dentro la copia del clone: crea `verif/tests/fnx_cl_f2_base_test.sv` con
  `module fnx_cl_f2_base_test` e il bersaglio in `Makefile.tests` (r. 20-21);
- `generate_sim_file_list.py` vero con i nostri 7 file: `top.xsim.f` con i 6 file `.sv`/`.v`;
- `aws_build_dcp_from_cl.py` vero con un `vivado` finto che controlla il file di `-source`: lanciato da `CL_DIR` passa
  il controllo del kit e poi fallisce (`couldn't read file "build_all.tcl"`); da `CL_DIR/build/scripts` va (rilievo 2);
- le punte dei rami `Vivado_2025.2-hdk/common/ip` (`6d32be97`) e `Hlx_1.0-hdk/common/shell_stable/hlx` (`2383c2b6`) oggi
  sono uguali ai commit fissati nel kit (`git ls-remote`).

**Riportato da fonti pubbliche:** la guida EC2 sulla terminazione dice solo che la macchina "remains visible in the
console for a short time"; né lei né la pagina dell'API `GetConsoleOutput` dicono se la console si legge dopo la
terminazione (rilievo 1).

**NON verificato (non si può qui):** XSIM e Vivado veri; velocità di XSIM; quale `python3` c'è sull'immagine; spazio
libero sul disco; se la console resta leggibile dopo la terminazione; quanto è grande l'LFS di HLx.

## Skill ed esito

- Skill: gstack `plan-eng-review`, eseguita per intero (preambolo, Scope Challenge con righe di realtà, sezioni 1-4,
  voce esterna, uscite, registro).
- Voce esterna: **non c'è stata.** Codex non è installato (`CODEX_MODE: not_installed`). La riserva nativa della
  skill chiede l'Agent di tipo `Plan`, TaskStop e i comandi in background: in questa sessione di revisore non c'è lo
  strumento Agent, quindi non si può lanciare. Esito della skill: `OUTSIDE_VOICE_UNAVAILABLE`, registrato. Per la
  regola del progetto la seconda opinione indipendente la deve lanciare il coordinatore.
- Decisioni dentro la skill: prese da Claude, **da rivedere** (registro in fondo).
- **Esito: PULITO** (0 critici, 0 alti; 2 medi, 4 bassi).

## Correzioni del giro 1: controllo

| Correzione (piano §9) | Esito | Prova |
| --- | --- | --- |
| `rapporti.tcl` cerca `post_route.dcp` e `post_route.VIOLATED.dcp` | giusta e completa | piano r. 67, 92, 169; `build_level_1_cl.tcl:139-144` |
| risorse della CL su post_opt con `-pblocks pblock_CL` | giusta | piano r. 27-28, 67, 191; il floorplan entra a r. 53, prima di `write_checkpoint … post_opt` a r. 77 |
| `create_new_cl.py` dentro il clone | giusta | piano r. 89; `create_new_cl.py:38-44` (cwd); provato |
| `CL_DIR` e cartella corrente | **in parte**: r. 89 è giusta ("lanciati da dentro `CL_DIR`"), r. 166 e r. 233 dicono il contrario ("`CL_DIR` dentro la cartella corrente"), e manca la cartella esatta | rilievo 2 |
| `hdk_setup.sh` dalla radice | giusta | `hdk_setup.sh:231-235, 299` |
| nome del test `fnx_cl_f2_base_test.sv` | giusta | provato con `create_new_cl.py` |
| strumenti veri del kit in `test_macchina.sh` | giusta; nella lista dei finti manca `xsc` (nota 1) | `Makefile.xsim.inc:50` |
| `--no-encrypt` | giusta | `aws_build_dcp_from_cl.py:263-269, 332` |
| 3.045 LUT come memoria | giusta | `risultati/stima-yosys.txt` |
| rete e macchina: +180 LUT a core, circa 353.000, 27% | giusta | 64 × (5.333 + 180) = 352.832 = 27,06% di 1.303.680 |
| caso atteso 6-14 h, 5,5-12,7 € | aritmetica giusta (353-832 min); **manca l'attesa di `raccogli.sh`** che il giro 1 chiedeva | rilievo 4 |
| Python ≥ 3.10, `df`, mai due Vivado, attesa della B, traccia decompressa | presenti | piano r. 88, 92, 129-133 |

## Rilievi

### 1. MEDIO: nessuna ora di raccolta copre la finestra di fine, e i risultati sono solo sulla console

- Dove: piano §2 r. 51 ("dopo l'ora di fine che stampa il comando 1"), §4 r. 99-101 e la colonna "Tempo atteso".
- Prova:
  - i tempi attesi del piano danno la fine fra 353 min (1 + 1 + 5 + 1 + 30 + 300 + 15) e 832 min
    (5 + 1 + 15 + 1 + 120 + 660 + 30) dall'avvio: una finestra di 479 min;
  - dopo `FNX|FINE` la macchina resta accesa solo `DOPO_FINE_MIN=120` (r. 99), poi si spegne e si cancella
    (`InstanceInitiatedShutdownBehavior=terminate`, `fase3a/aws/lancia.sh:80`): il disco si perde, restano solo le righe
    sulla console;
  - 479 > 120: qualunque ora stampi `lancia.sh`, per una parte delle fini attese la macchina è già cancellata quando
    Mirco lancia `raccogli.sh`. Con `TIPICO_MIN=600` (r. 98), ogni fine prima di 480 min è persa;
  - la fine anticipata è proprio il caso probabile che il piano stesso indica: un errore alla prima sintesi Vivado
    (r. 91, "il nostro RTL non è mai passato da Vivado") chiude la corsa dopo circa 3-4 h;
  - il piano scrive che "non è documentato che la console resti leggibile dopo la cancellazione" (r. 99-101), e le
    pagine AWS lette non lo dicono. Nella 3a `raccogli.sh` l'ha letta con la macchina ancora in spegnimento
    (`lab/rtl-fpga/fase3a/RISULTATI.md:34-35`), non ore dopo.
- Effetto: si può perdere l'unico rapporto della corsa (l'errore di sintesi o la riga di XSIM) e doverla rifare.
- Correzione (gratis, nei file della corsa):
  - `lancia.sh` stampa la finestra (dalla prima fine possibile al tetto) e la regola "lancia `raccogli.sh` dalla prima
    ora e poi ogni ≤ 90 min fino a `FNX|FINE`"; oppure
  - `DOPO_FINE_MIN` più lungo, al più fino al tetto: il costo massimo resta quello del tetto (16,5 €), già accettato;
  - in ogni caso `test_aws_finto.sh` ha il caso "macchina già terminata quando parte `raccogli.sh`" (oggi
    `raccogli.sh:29` tiene la console salvata solo se l'ha già letta prima).
- Nota sulla posizione del piano: il piano ha già visto il dubbio (r. 99-101) ma non l'ha chiuso; la correzione è
  piccola.

### 2. MEDIO: la cartella da cui partono build e `make` non è scritta, e il test finto non la controlla

- Dove: piano §4 r. 89 ("ogni `make` e build lanciati da dentro `CL_DIR`"), §6.2 r. 166 e §9 r. 233 ("`CL_DIR`
  dentro la cartella corrente").
- Prova:
  - il kit controlla solo che la cartella corrente stia dentro `CL_DIR` (`aws_build_dcp_from_cl.py:321`,
    `Makefile.header.inc:30`): r. 166 e r. 233 dicono il contrario di r. 89;
  - la build lancia `vivado -mode batch -source build_all.tcl` con un nome relativo
    (`aws_build_dcp_from_cl.py:367`) e `build_all.tcl:239` prende `[pwd]` come cartella degli script: si deve partire
    da `$CL_DIR/build/scripts` (così anche `hdk/README.md`, esempio con `cd build/scripts`); `make` da
    `$CL_DIR/verif/scripts` (il `Makefile` e `include Makefile.tests` sono lì);
  - provato qui con il vero `aws_build_dcp_from_cl.py` e un `vivado` finto che controlla il file di `-source`:
    - da `CL_DIR`: il controllo del kit passa, poi `ERROR: couldn't read file "build_all.tcl"` e
      `ERROR: Vivado exited with status 1. Build terminated`;
    - da `CL_DIR/build/scripts`: Vivado parte.
  - Il `vivado` finto del §6.2 "scrive rapporti finti": se non controlla la cartella, l'errore passa tutte le prove
    gratis e si scopre solo sulla macchina, dove fa perdere tutta la parte di sintesi della corsa.
- Correzione: scrivere le due cartelle esatte nel piano; r. 166 e r. 233 come r. 89; il `vivado` finto di
  `test_macchina.sh` fallisce se il file di `-source` non c'è nella cartella corrente (come quello usato qui,
  `/tmp/gstack-p10-piano2/finti/vivado`).

### 3. BASSO: il tetto non è "la somma dei massimi più l'avvio"

- Dove: piano r. 96.
- Prova: 5 + 30 + 2 + 180 + 780 + 40 = 1.037 min; più `AVVIO_MIN=15` fa 1.052, non 1.080. Il tetto è giusto (sta sopra,
  con 28 min di margine, e 216 periodi × 300 s = 64.800 s ≤ 86.400 s), ma la frase è sbagliata.
- Correzione: "1.037 min dei passi + 15 di avvio + circa 28 di margine (passo 0 e attesa di `raccogli.sh`)".

### 4. BASSO: il costo del caso atteso non conta l'attesa di `raccogli.sh` (correzione del giro 1 non completa)

- Dove: piano r. 106.
- Prova: il giro 1 (`gstack/25-plan-eng-review-P10.md`, rilievo 6) chiedeva "più l'attesa di `raccogli.sh`". Il
  piano conta solo i passi 0-6. La macchina resta accesa fino a `raccogli.sh` o fino a `DOPO_FINE_MIN=120` min dopo la
  fine: al più +2 h, cioè +1,8 € (2 × 0,91). Il caso atteso diventa circa 5,5-14,5 €. Il tetto (16,5 €) non cambia.
- Correzione: scrivere la forbice con l'attesa, o dire che non è contata.

### 5. BASSO: i totali della VU47P sono misurati, non "riportati da DS978", e manca il conto delle LUT come memoria

- Dove: piano r. 22-24.
- Prova:
  - DS978 è la scheda della U55C (`provider/CONFRONTO-PROVIDER-FPGA.md:118`); la riga della VU47P in quel file non
    ha le LUT ("-", r. 115);
  - gli stessi totali li ha MISURATI Vivado su `xcvu47p` il 19/12 (`lab/rtl-fpga/vivado-licenza/risultati/righe-fnx.txt`:
    `CLB LUTs … 1303680`, `Block RAM Tile … 2016`, `URAM … 960`);
  - lo stesso file dà anche `LUT as Memory … 600960`. Le LUT come memoria hanno un limite loro (solo le SLICEM):
    64 × 3.045 = 194.880, il 32,4% del chip. Il piano non lo dice. La conclusione "8 × 8 dovrebbe stare" non cambia.
- Correzione: fonte "MISURATO da Vivado, `righe-fnx.txt`", e una riga con 194.880 su 600.960 (32%); `FNX|util_cl`
  deve stampare anche la riga `LUT as Memory`.

### 6. BASSO: la catena del §7 non dice cosa fare se XSIM è troppo lento

- Dove: piano §4 r. 90 (simulazione al più 180 min) e §7 r. 185-189.
- Prova:
  - `PIANO-v4.md:373` dava a questa simulazione 10 h di m7i.4xlarge (e r. 346 ne dava 5); P10 la ferma a 3 h, comprese
    la compilazione delle IP e l'elaborazione;
  - P10 stesso dice che la velocità di XSIM non è nota (r. 32, 90); il conto del revisore esterno del giro 1 dice che
    servono almeno circa 306 cicli/s (`gstack/revisore-esterno-P10-piano.md`, A1);
  - il §7 ha solo "XSIM non compila"; se il test non arriva in fondo in 180 min, il piano non dice la mossa dopo.
  - La scelta di 180 min ha un motivo: con 10 h il tetto supererebbe il giorno dell'allarme CloudWatch
    (5 + 30 + 2 + 600 + 780 + 40 + 15 = 1.472 min > 1.440). Il punto è solo la catena.
- Correzione (gratis): mettere in cima alla traccia una parte corta (lettura dell'ID OCL, un DMA scritto e riletto,
  un pezzo BAR4) che dà un esito di protocollo nei primi minuti; nel §7 una voce "XSIM troppo lento": B corsa di sola
  simulazione più lunga (la riga ogni 5% dice quanto serve), C top 2 × 2 per XSIM con una traccia sua.

### Conteggio per voto

| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 2 | 4 |

**Esito: PULITO** (zero critici, zero alti). I medi e i bassi vanno corretti o scritti con il motivo, e la correzione
ripassa da un revisore nuovo (regola del progetto).

## Note (non contate: piccole o da guardare quando si scrive il codice)

1. La lista dei finti del §6.2 (r. 163) non ha `xsc`, che `make` chiama per primo (`Makefile.xsim.inc:50`). In più,
   qui i file delle IP sono puntatori LFS: `compile_cl_ips.py` nel test va finto anche lui o va saltato con
   `$(COMPILE_CL_IP_DIR)/done`.
2. `hdk_setup.sh` scarica anche HLx con LFS (r. 278-288) e non controlla l'esito di `git lfs pull`: il piano r. 14 e r. 88
   citano solo le IP. Rientra nei 30 min del passo 2, ma la riga `FNX|kit` dovrebbe dire anche il commit di HLx.
3. Le risposte B dei DMA restano in `cl_sh_b_resps` finché un `poke` le toglie (`sh_bfm.sv:728, 1535-1539, 1663-1667`):
   il test, dopo averle aspettate, le deve anche togliere, altrimenti il `poke_pcis_wc` dopo torna con una B vecchia.
   Il `tb` finto di `test_kit.sh` deve avere anche quel percorso gerarchico.
4. `compare_data` di `common_base_test.svh` stampa una riga per ogni confronto giusto: su circa un milione di letture
   il log diventa enorme. Il test conti da sé (`error_count++`) e stampi solo le differenze.
5. `hm_get_byte` dà `0xff` per gli indirizzi mai scritti (`sh_dpi_tasks.svh:106-120`): il test deve scrivere ogni byte
   del buffer prima di un DMA verso la CL (il piano lo fa già con `hm_put_byte`).
6. Se sull'immagine non c'è nessun Python ≥ 3.10, il piano non dice cosa fa: `compile_cl_ips.py` si ferma (simulazione
   persa), la build parte lo stesso (`aws_build_dcp_from_cl.py` usa `capture_output` solo dopo Vivado). Scriverlo in
   `FNX|ERRORE|python`.

## Punti confermati (con la prova)

- Il flusso della simulazione col kit: nome del test, bersaglio di `make`, lista dei file (provati).
- `sh_bfm` forza `AWBURST`/`ARBURST` INCR (`sh_bfm.sv:620, 636`) e `AxSIZE` 6 (r. 661, 744): la CL li vuole così
  (`fnx_cl.sv:88-89, 190, 194`), quindi niente `p_cattivo` falso.
- I DMA dell'host partono allineati a 8 KB (`fnx_host.c:67-84`): niente `$fatal` di allineamento in `sh_bfm`.
- `poke_pcis_wc` accetta indirizzi allineati a 8 byte con al più 4 KB (`sh_bfm.sv:1599-1630`): basta per i pezzi da
  64 byte di `fnxh_scrivi_bar4` (`fnx_host.c:93-97`).
- `registra.cpp` con `-Dpf_…=vero_pf_…` è fattibile: l'host è compilato a parte (`rtl_cl.py:57-60`) e nessun altro file
  del banco chiama `pf_*` (grep su `banco_cl.cpp`). Serve una compilazione di `piattaforma_cl.cpp` separata da quella
  di `rtl_cl.costruisci` (oggi un solo `g++`, r. 63-65).
- I file di vincoli del modello sono vuoti (`build/constraints/*.xdc`): niente vincoli su celle che non esistono.
- La sintesi legge `sh_ddr` dall'intestazione della shell (`synth_cl_header.tcl`), come per il modello.
- `--no-encrypt` copia comunque i file in `src_post_encryption` (`encrypt.tcl:28-30`), che la sintesi legge.
- Le regole CloudWatch e i conti del tetto (vedi rilievo 3) sono giusti.

---

## Esecuzione della skill (dettaglio)

### Scope gate
Bersaglio indicato dal chiamante con il percorso: eccezione 2, opzione B (piano).

### Preambolo e contesto
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` (sessione lanciata da un agente: le
  domande le decide Claude, come chiede il chiamante), `GSTACK_PLAN_MODE: inactive`.
- Brain context: nessun riassunto. Aside: non presente; ricerche con WebSearch/WebFetch (2 pagine AWS).
- Design doc e piano CEO: nessuno. Offerta di `/office-hours`: saltata, **decisa da Claude, da rivedere**: piano tecnico
  dentro un lavoro già approvato (`PIANO-v4.md` fase 3).
- Learnings: 9 caricati. "Prior learning applied: [f2-build-violated-e-pblock] (confidence 9/10, from 2026-12-22)" per
  il controllo delle correzioni 1-2.
- Storia: `git log` sui percorsi del piano: `a4e5cffc` (piano), `d0857575` (correzioni del giro 1); nessun revert.

### Step 0: Scope Challenge
- Cosa c'è già: modelli 3a e prova licenza, kit AWS, banco di P9. Il piano li riusa.
- Minimo: una macchina e due comandi restano la forma più piccola.
- Complessità: 13 file proposti (come al giro 1), soglia di 8 superata. Domanda `plan-eng-review-structure`:
  "Original arrangement" (13 file) contro "Smaller arrangement" (12, `test_kit.sh` dentro `test_macchina.sh`).
  **Deciso da Claude, da rivedere: Original arrangement** (i due test provano cose diverse). Tagli: nessuno.
  Rimedi in sospeso: R1-R6.
- Ricerca: precedente nel repo; ricerca web solo sulla console dopo la terminazione.
- TODOS.md: non esiste. Distribuzione: file da `raw.githubusercontent.com` al commit, con sha256.

Righe di realtà:
- REALITY: premise-table finding 34 affermazioni controllate, 3 sbagliate (r. 96, r. 166/233, fonte di r. 23), 2 incomplete (r. 106, r. 14), unverified=5 (XSIM, durata build, 250 MHz, Python dell'immagine, console dopo la terminazione) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:96
- REALITY: already-done pass dopo d0857575 nessun commit tocca il piano o lab/rtl-fpga/fase3/aws; `kit/` non esiste ancora lab/rtl-fpga/fase3/aws
- REALITY: surface-check finding `aws_build_dcp_from_cl.py` da `CL_DIR` passa il controllo ma Vivado non trova `build_all.tcl` (provato) hdk/cl/examples/CL_TEMPLATE/build/scripts/aws_build_dcp_from_cl.py:367
- REALITY: binding-decisions pass tetto di Mirco (5 sintesi, circa 75 €; questa corsa al più 16,5 €) e "non lancio niente su AWS" rispettati docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:3
- REALITY: numbers finding 1.037 [measured: somma della tabella] giusto, "più l'avvio = 1.080" sbagliato docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:96; 352.832 LUT, 27% [estimated] giusto docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:25
- REALITY: deferred-asks pass la richiesta (comandi per CloudShell, simulazione poi sintesi, tetto) è coperta; AFI fuori con sì a parte docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:208
- REALITY: pr-count pass nessuna PR (ramo claude/agenti, nessun .gstack/ship-policy.json) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:59

Esito dello Scope Challenge: **scope accepted as-is**.

### 1. Architecture review
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:99 — rilievo 1 (finestra di raccolta).
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:89 — rilievo 2 (cartelle).
- Flusso: CloudShell → user-data → file al commit con sha256 → kit → `FNX|` sulla console → `raccogli.sh`. Freni
  indipendenti: `shutdown`, `poweroff -f`, allarme esterno. Punto unico di guasto: la console è l'unica uscita
  (rilievo 1).
- Sicurezza: niente chiavi né bucket; nessun danno concreto nuovo.
- Design-twice: non si applica (script di una corsa, nessuna interfaccia usata da altro codice).
- Dispositions: R1 accettato (deciso da Claude, da rivedere), R2 accettato (idem).

### 2. Code quality review
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:96 — rilievo 3.
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:23 — rilievo 5.
- Codice condiviso: i nuovi script sono copie adattate dei modelli 3a, che il piano non tocca: scelta voluta, nessuna
  estrazione proposta.
- Dispositions: R3, R5 accettati (deciso da Claude, da rivedere).

### 3. Test review
Framework: non c'è una sezione `## Testing` in CLAUDE.md; le prove sono script bash e Python (come la 3a).

```
CODE PATHS                                              USER FLOWS
[+] lancia.sh                                           [+] Mirco incolla il comando 1
  ├── [★★ piano] zona senza posto, quota, allarme ko      ├── [★★ piano] prova non parte → terminata
  └── [★★ piano] tetto oltre l'allarme, user-data 16 KB   └── [GAP] fine prima dell'ora stampata (R1)
[+] raccogli.sh                                         [+] Mirco incolla il comando 2
  ├── [★★ piano] non finita → rilancia                    ├── [★★ piano] console troncata
  └── [GAP] macchina già cancellata, console persa (R1)   └── [GAP] [→E2E] (headless) raccolta più volte
[+] sulla_macchina.sh
  ├── [★★ piano] sintesi anche se la simulazione fallisce
  ├── [★★ piano] rapporti con .VIOLATED e con build fermata
  ├── [GAP] build lanciata dalla cartella sbagliata (R2)
  └── [GAP] nessun Python ≥ 3.10 (nota 6)
[+] fnx_cl_f2_base_test.sv
  ├── [★★★ piano] PASS con i valori registrati, FAIL se se ne cambia uno
  └── [GAP] B vecchie in coda dopo un DMA (nota 3)

COVERAGE (piano): 8/13 percorsi con una prova proposta  |  GAPS: 5 (1 E2E)
```

Prove da aggiungere (value card):
- Value: protects=raccogli.sh con la macchina già cancellata; fails_when=la console non salvata si perde senza avviso; why_new=test_aws_finto.sh copre solo la console troncata; seam=none; no_claim=comportamento vero di AWS dopo la terminazione
- Value: protects=build lanciata da CL_DIR/build/scripts; fails_when=sulla_macchina.sh parte da CL_DIR; why_new=il vivado finto non guarda -source; seam=none; no_claim=Vivado vero
- Value: protects=le B dei DMA tolte dalla coda; fails_when=il test le aspetta senza toglierle; why_new=il tb finto non ha cl_sh_b_resps; seam=none; no_claim=sh_bfm vero

Dispositions: R4, R6 accettati (deciso da Claude, da rivedere). Test Plan salvato in
`/root/.gstack/projects/Mircoguidetti-fenvix/` (fuori dal repo).

### 4. Performance review
- [INFORMATIONAL] (confidence: 6/10) docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md:90 — rilievo 6 (velocità di XSIM
  non nota, nessuna voce nella catena). Medium confidence: la velocità vera si sa solo con la corsa.
- Memoria: `sv_host_memory` è un array associativo da 4 byte per voce; con un buffer da 8 KB riusato resta piccolo.
- Nota 4 (log enorme con `compare_data`).

### Voce esterna
`CODEX_MODE: not_installed`. Riserva nativa non disponibile: lo strumento Agent (tipo `Plan`) non è offerto in questa
sessione. "Outside voice unavailable: Plan agent type not offered. Fix: il coordinatore lancia un revisore esterno
nuovo (altra istanza di Claude, solo file e domanda). Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)"

### TODOS.md
None.

## Decision ledger

Tutte le scelte: **decise da Claude, da rivedere** (sessione lanciata da un agente, nessuna domanda possibile).

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| struttura | 13 file contro 12 | A) Original arrangement | approved (Claude) |
| R1 | finestra di raccolta | A) finestra stampata + raccolta ripetuta, prova con la macchina già cancellata | approved (Claude) |
| R2 | cartelle di build e make | A) cartelle esatte nel piano + `vivado` finto che controlla `-source` | approved (Claude) |
| R3 | frase del tetto | A) correggere la frase | approved (Claude) |
| R4 | costo con l'attesa | A) forbice con l'attesa | approved (Claude) |
| R5 | fonte dei totali e LUT come memoria | A) fonte misurata + riga LUTRAM | approved (Claude) |
| R6 | XSIM troppo lento | A) parte corta in cima alla traccia + voce nel §7 | approved (Claude) |

Approval readiness: PASS (struttura, R1-R6; risposte: decisione di Claude, da rivedere).

## NOT in scope
- L'AFI e le prove sulla F2 (il piano le mette fuori, con un sì a parte).
- Simulazione e sintesi in parallelo sulla stessa macchina (memoria e licenza non note).

## What already exists
Modelli `fase3a/aws/*` e `vivado-licenza/*` (riuso per copia), kit AWS (riuso diretto), banco di P9 (riuso con
`registra.cpp`).

## Failure modes
| Percorso | Guasto realistico | Prova | Visibile? |
| --- | --- | --- | --- |
| raccolta | macchina cancellata prima di `raccogli.sh` | GAP (R1) | silenzioso se la console non c'è più |
| build | partita dalla cartella sbagliata | GAP (R2) | `FNX|ERRORE` sulla console (si vede, ma la corsa è persa) |
| simulazione | XSIM troppo lento | righe ogni 5% | visibile |
| kit | Python < 3.10 | `FNX|kit` stampa la versione | visibile |

Critical gaps: 0 (il caso R1 ha una gestione parziale: `raccogli.sh:29` tiene la console già salvata).

## Implementation Tasks
- [ ] **T1 (P1, human: ~1h / CC: ~10min)** — lancia/raccogli — finestra di raccolta e prova "macchina già cancellata" (rilievo 1)
- [ ] **T2 (P1, human: ~30min / CC: ~5min)** — sulla_macchina/test_macchina — cartelle esatte e `vivado` finto che controlla `-source` (rilievo 2)
- [ ] **T3 (P2, human: ~15min / CC: ~3min)** — piano — frase del tetto, costo con l'attesa, fonte dei totali e riga LUTRAM (rilievi 3-5)
- [ ] **T4 (P2, human: ~1h / CC: ~10min)** — traccia e §7 — parte corta in cima e voce "XSIM troppo lento" (rilievo 6)

JSONL dei task: non scritto (non persisted): il chiamante vieta di scrivere nel repo oltre a questo rapporto.

## Unresolved decisions
Nessuna (tutte decise da Claude, da rivedere).

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 5 unverified premises
- Architecture Review: 2 issues found
- Code Quality Review: 2 issues found
- Test Review: diagram produced, 5 gaps identified
- Performance Review: 1 issue found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: None
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not_installed; Plan agent type not offered)
- Parallelization: Sequential implementation, no parallelization opportunity.
- Lake Score: N/A (Y=0)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex, `/plan-eng-review` outside voice | Independent 2nd opinion | 2 | unavailable | nessuna voce esterna completata |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN | 6 issues (2 medi, 4 bassi), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; riserva nativa Plan non offerta). Il revisore
  esterno indipendente lo lancia il coordinatore.
- **VERDICT:** nessuna revisione CLEAR in senso gstack (issues_open per medi e bassi); per la regola del progetto
  l'esito è PULITO (0 critici, 0 alti). eng review required

NO UNRESOLVED DECISIONS

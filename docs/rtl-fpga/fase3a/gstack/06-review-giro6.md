# Fase 3a, giro 6: revisione gstack `review` delle correzioni del giro 5

- **Skill:** gstack `review` v1.0.0 (gstack 1.111.7.0, preambolo e9d45b034bd7), modalità "full review" con
  `--all-specialists`, completa: Step 0-1 (aiuti di gstack), 1.5 (portata), 2 (checklist, blocker-gate,
  secondary-flows), 2.5 (nessuna PR: niente commenti di bot), 3 (diff completo), 3.4-3.6 (coda versioni,
  gate scan, termini vietati, approval classes, learnings, ricerca web), 4 (passo critico, Pass 1 e Pass 2),
  4.5-4.6 (Review Army), 4.7 (QA esplorativa, superficie funzionale), 4.8 (edge-case audit), 5.0 (dedup con le
  revisioni precedenti), 5.8 (registro).
- **Commit rivisto:** `git diff 9c9541d3 d5f04c65 -- lab/rtl-fpga/fase3a docs/rtl-fpga/fase3a/PIANO-3a.md`
  (9 file, +47 −15), giudicato dentro i file completi di `lab/rtl-fpga/fase3a/` a `d5f04c65` (HEAD, albero pulito).
  Codice AWS a c0671419 in `/home/claude/ext/aws-fpga`. `docs/rtl-fpga/fase3a/gstack/` non letto.
- **Specialisti e come:** il selettore di gstack (`gstack-review-precision select --all-specialists`) ne ha
  scelti 10: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting. Questa sessione **non ha lo strumento Agent**: i 10
  specialisti e l'edge-case audit non sono stati lanciati come sotto-agenti ma fatti **da me, in linea, uno dopo
  l'altro**, leggendo ognuno la sua checklist in `review/specialists/` (design: `design-checklist.md`). Quindi
  non sono indipendenti fra loro né da me. Nessun altro revisore lanciato, come chiesto. Revisore esterno di
  gstack (Codex): `CODEX_MODE: not_installed`, passo esterno non fatto.
- **Conteggio:** CRITICO 0, ALTO 0, MEDIO 0, BASSO 4 (+1 consiglio senza voto).

## Esito in breve

Le 7 correzioni del giro 5 fanno quello che dicono: provato con le 4 prove (tutte OK) e con 6 sonde mie, fra cui
la versione vecchia di ogni correzione rimessa al suo posto in una copia (le prove nuove la prendono, tranne il
ricaricamento NUMA, che non ha una prova). Nessun errore critico, alto o medio. 4 bassi: due prove che mancano e
due frasi del piano più forti del vero.

## Prove (una alla volta, su una copia in `/tmp/giro6-review/repo` fatta con `git archive d5f04c65 lab/rtl-fpga`)

Nella copia ho cambiato solo le cartelle di costruzione fisse (`/tmp/fnx-3a-*` → `/tmp/giro6-review/build-*`),
così tutto resta in `/tmp/giro6-review/`; `TMPDIR=/tmp/giro6-review/tmp`.

| Prova | Esito |
| --- | --- |
| `banco/prove.sh` | codice 0, **23 su 23**; `risultati/prove.txt` e `taratura.txt` della copia uguali a quelli del commit (a parte la data) |
| `aws/test_macchina.sh` | `TEST MACCHINA: OK`, codice 0; nessun freno `poweroff -f` rimasto acceso |
| `aws/test_aws_finto.sh` | `TEST AWS FINTO: OK`, codice 0 |
| `conto/prova_otto.sh` | `PROVA OTTO: OK`, codice 0 (awk di questa macchina: mawk 1.3.4) |

## Confermati (le correzioni sono giuste, con la prova)

1. **`otto.awk` r. 13 e 23, M4 dell'ultima chiamata buona.** Rimesso l'`otto.awk` di 9c9541d3 nella copia:
   `prova_otto.sh` dice `ERRATO (awk): M4 non dell'ultima chiamata` → la prova nuova (2c) prende l'errore del
   giro 5. Con il nuovo passa. Guardata a mano anche la regola: `nuovo4 = 1` a ogni `FINE_MISURA|errori=0`, la
   prima riga M4 `in_volo=1` di quella chiamata sostituisce `bw`, le altre fanno il minimo; è la regola di
   `otto.py` (`m.update(blocco)` sostituisce tutta la lista `M4`, poi il minimo fra `cresce` e `fisso`).
   Python e awk confrontati anche su tutte le 11 console di `test_macchina.sh` (normale, riprova, c1, numa,
   freno e i casi senza misure): stessi `t_x` dove ci sono i numeri; dove mancano escono tutti e due con 2.
2. **L_w sotto zero → 0 (`otto.py` r. 111-113, `otto.awk` r. 32).** Tolto il limite solo da awk: la prova
   (2d) dice `DIVERSI python e awk con L_w sotto zero`; tolto solo da python: `MANCA: avviso L_w sotto zero` e
   `DIVERSI`. Con il codice del commit: python stampa `AVVISO: M2 - M1 - b(1) = -12 ns, ... L_w messo a 0` e
   i due danno `PCIM diretto: t_x(8) fra 6.87 e 16.28 µs`.
3. **M7 guarda l'HBM (`misura.c` r. 330-331).** Tolte le due righe nella copia: `banco/prove.sh` si ferma con
   `NON PASSA: guasto HBM non pronta per M7`. Il registro è giusto: OCL 0x300 → `slv_sel = addr[24:8] = 3`
   (`cl_ocl_slv.sv` r. 163) → `ddrc_tst_cfg_bus`, collegato a `hbm_stat_cfg_bus` (`cl_dram_hbm_dma.sv` r. 343);
   la lettura dà `{0, hbm_ready_q, cfg_hbm_reset}` con `hbm_ready_q` in bit 2:1 = `apb_complete` delle due pile
   (`cl_hbm_wrapper.sv` r. 249-252, 803); il README dice lo stesso (r. 90). L'indirizzo del DMA 0x10_0000_0000 è
   l'HBM (README r. 73). Si esce prima di `posix_memalign`, quindi niente memoria persa.
4. **`raccogli.sh` r. 29, console "None".** Sonda con un `aws` finto che risponde `None`, macchina già
   terminata e console buona già salvata: con il file di 9c9541d3 il file diventa `None` e il riassunto dice
   `CONTROLLO: riga FNX|FINE assente`; con il nuovo restano le 3 righe e `CONTROLLO: righe FNX arrivate 3 di 3:
   complete`.
5. **Ricaricamento prima della chiamata NUMA (`sulla_macchina.sh` r. 106-109).** Nel caso `numa` di
   `test_macchina.sh` i caricamenti passano da 2 (vecchio) a 3 (nuovo); le righe `M1_ALTRO`/`M2_ALTRO` non
   toccano M1/M2 nei due conti (python usa la chiave `M2_ALTRO`, awk guarda solo `M1`/`M2`). Se il
   caricamento fallisce si scrive `salto|...` e il passo 6 ricarica da solo: nessun passo dopo dipende da questo.
6. **`git sparse-checkout set --cone` (`sulla_macchina.sh` r. 41).** Rifatta qui la stessa sequenza (init,
   remote, sparse-checkout, fetch `--depth 1` di un commit, checkout) contro un repository locale, con git
   2.43.0: con e senza `--cone` codice 0 e gli stessi file (`sdk/`, `shared/`, `developer_resources/runtime_ami_builder/`
   e i file in radice). Rocky 8.10 ha git 2.43.x (sorgenti di Rocky 8 AppStream: git-2.43.0 … 2.43.7, el8_10,
   https://mirrors.mit.edu/rocky/8/AppStream/source/tree/Packages/g). Nota sotto, BASSO 4.
7. **Testi del piano e del commento.** M2 "0xc0 = 0xc8 = 0 e bit 5 di 0x00 spento": `misura_m2` chiama
   `prepara(ATG_MODO_CONFRONTO | ATG_MODO_SYNC, 1, 0, 0)` (r. 209) e `prepara` scrive 0 in 0xc0 e 0xc8
   (r. 84-85); in `cl_tst.sv` il bit 5 è `cfg_iter_mode` (r. 376) e senza di esso e senza `cfg_cont_mode` la
   scrittura finisce quando l'indice torna a 0 (r. 689-691). M5 e M6 "al più 2.000": r. 257 e 284; M6 a 4 KB 200:
   r. 306. Il commento di `misura.c` r. 402-403 corrisponde alle tre chiamate di `sulla_macchina.sh` r. 97, 98, 117.
   "23 su 23" corrisponde a `prove.txt`.

## Corretti

Nessuno: la regola di questo giro vieta di cambiare i file del repository (tranne questo rapporto). Fix-First
di gstack: nessuna modifica; tutti i rilievi restano "aperti per l'autore" (deciso da Claude, da rivedere).

## Rilievi (tutti BASSI)

**B1. BASSO — il ricaricamento NUMA non ha una prova** (`aws/test_macchina.sh` r. 121-128; codice in
`aws/sulla_macchina.sh` r. 107).
Prova: copia con il `sulla_macchina.sh` di 9c9541d3 (senza ricaricamento): `TEST MACCHINA: OK` lo stesso
(sonda: `caricamenti=2`, con il nuovo `caricamenti=3`). Anche il ramo "immagine non ricaricata" non è provato.
La correzione è giusta (punto 5), ma tornerebbe indietro senza che una prova se ne accorga. La finta non può
mostrare lo stato rimasto del generatore (ogni chiamata parte da un modello Verilator nuovo: 0 avvisi 0x14 anche
con il vecchio), quindi si prova il comando, non l'effetto.
Correzione: nel caso `numa`, `[ $(grep -c 'STUB load -S 0 -I agfi-09d63a981b83fa3ea' $T/stub.log) = 3 ]` (3 =
misure, NUMA, M7) e un caso con il caricamento che fallisce solo la seconda volta → `salto|altro nodo|...` e
nessuna riga `M1_ALTRO`.

**B2. BASSO — la console "None" non ha una prova nel repository** (`aws/test_aws_finto.sh` r. 37; codice in
`aws/raccogli.sh` r. 29).
Prova: `grep -n None aws/test_aws_finto.sh` trova solo VPC e zone; il finto `get-console-output` fa solo
`cat $T/console`. La mia sonda (punto 4) mostra che vecchio e nuovo si comportano in modo diverso, quindi una
prova li separerebbe.
Correzione: in `test_aws_finto.sh`, dopo il caso 5, un caso con console salvata buona e `echo None > $T/console`
→ `controlla "$O" "righe FNX arrivate 3 di 3: complete"`.

**B3. BASSO — il piano dice "con un avviso, nei due modi", ma awk non avvisa** (`docs/rtl-fpga/fase3a/PIANO-3a.md`
r. 362; `conto/otto.awk` r. 32).
Prova: sulle stesse righe con M2 = M1 = 250 cicli, `awk -f conto/otto.awk` stampa solo
`PCIM diretto: t_x(8) fra 6.87 e 16.28 µs`; l'avviso lo stampa solo `otto.py`. Va bene così (awk stampa apposta
solo le righe dei t_x, r. 4), ma la frase va scritta giusta.
Correzione: "L_w sotto zero va a 0 nei due modi; `otto.py` lo dice con un avviso".

**B4. BASSO — "`--cone` non dipende dalla versione di git" è più forte del vero** (`PIANO-3a.md` r. 364;
`sulla_macchina.sh` r. 41).
Prova: le note di git 2.35.0 dicono che "init" e "set" di `git sparse-checkout` sono stati unificati (da lì
`set` accetta `--cone`; https://code.googlesource.com/git/+/HEAD/Documentation/RelNotes/2.35.0.txt). Quindi
serve git ≥ 2.35; con un git più vecchio la riga fallisce e la corsa finisce con `fine rete`. Sulla macchina
della corsa non succede: Rocky 8.10 ha git 2.43.x (fonte al punto 6), e qui con 2.43.0 funziona. Non ho
verificato quale git c'è davvero nell'immagine "FPGA Developer AMI 1.19.5" (si vede solo accendendola).
Correzione: scrivere "serve git ≥ 2.35; Rocky 8.10 ha 2.43"; se si vuole anche la riprova a basso costo:
`git sparse-checkout set --cone ... || git sparse-checkout set ...`.

**Consiglio (senza voto, simplification):** `conto/prova_otto.sh` r. 52, la seconda sostituzione
`s/GB\/s=10.00|ns_host=1|contatore_shell=512$/&/` non cambia niente (rimette lo stesso testo). Non toglie forza
alla prova (punto 1), si può togliere.

## Aperti (senza prova, quindi senza voto)

- Se l'HBM non è ancora pronta quando parte M7 (dopo il caricamento e l'installazione del driver), M7 si salta
  con un avviso invece di aspettare. Nel codice AWS a c0671419 non ho trovato un tempo di attesa documentato per
  `apb_complete`; si vede solo nella corsa (riga `FNX|AVVISO|M7: HBM non pronta`).
- Con due nodi NUMA il caricamento in più (fino a 5 min di `timeout`) può spingere il passo 6 oltre
  `TETTO_MIN-40` e far saltare M7. Atteso un solo nodo sulla f2.6xlarge; non provato.

## Note sulla skill (deciso da Claude, da rivedere)

- Avviso di aggiornamento di gstack (1.111.7.0 → 1.113.1.0): non aggiornato (vietato installare).
- Domanda sulla telemetria: non fatta e niente cambiato (manderebbe dati fuori; senza utente si resta com'è).
- Learnings fra progetti (`cross_project_learnings` non impostato): non attivati, ricerca solo nel progetto
  (0 learnings). Aggiunto 1 learning in `~/.gstack` (fuori dal repo): `gstack-gate-diff` non riconosce come prove
  `prove.sh`, `prova_otto.sh` e `risultati/prove.txt`.
- Step 1.5: nessun piano in `docs/designs/`, nessuna PR (GraphQL di `gh` non disponibile qui). Intento preso dal
  messaggio del commit e dalla sezione "Giro 5" di `PIANO-3a.md`. Scope Check: CLEAN; Diff read: full (9 file);
  cambi di comportamento non dichiarati: nessuno (tutti e 7 sono scritti nel piano, r. 357-367).
- Gli aiuti di gstack misurano il diff contro 9c9541d3 su tutto il ramo (345 righe, compresi i file di
  `gstack/`); il bersaglio vero è 62 righe. Ho tenuto i 10 specialisti forzati da `--all-specialists`,
  cross-cutting compreso.
- Gate scan: `GATE_SUMMARY: listed=0 ... unmatched=11 languages_unlisted=c`. Lo strumento non vede le prove di
  questo progetto, quindi le ho lette a mano: righe aggiunte in `prove.sh` (1 prova) e `prova_otto.sh`
  (2 prove), e `prove.txt` aggiornato insieme alla sua prova (22 → 23). Niente tolto e nessuna soglia
  allentata. **Gate edits: none detected (letti a mano: 3 pezzi; lo strumento ne ha elencati 0)**.
- Termini vietati: nessuna lista. Approval classes: non lette (`origin/9c9541d3` non esiste). Ricerca web:
  Aside assente, usato WebSearch senza nomi del progetto.
- Revisioni precedenti (`gstack-review-read`): nessun rilievo "skipped", quindi niente da nascondere.
- Specialisti senza rilievi: security, performance, data-migration, api-contract, state-machines (nessuna
  macchina a stati: `SCOPE_STATE_MACHINE=false`), design (nessuna interfaccia grafica), cross-cutting.
  Testing: B1, B2. Maintainability: B3, B4. Simplification: il consiglio. PR Quality Score 8.0/10.
- Edge-case audit (in linea, come ingegnere di sicurezza difensiva e del caos): nessun rilievo nuovo oltre a
  B1-B4 e agli aperti. Controllati: quoting di `$C`, `nuovo4` con chiamate buone senza M4, M4 di C1 dopo una
  PCIM fallita, memoria persa in M7, DBDF dopo un caricamento fallito.
- `gstack-review-precision gate`: non serve (0 critici). Registri di gstack scritti in `~/.gstack`.
- **Pre-Landing Review: 4 issues (0 critical, 4 informational)**, COMPLETED, nessuna modifica.

## Pulizia

Gli aiuti di gstack non hanno creato `.gstack/` nel repository (controllato con `git status --ignored`). Le copie,
le costruzioni e le sonde restano in `/tmp/giro6-review/`. In `docs/rtl-fpga/fase3a/gstack/` c'è un file non
tracciato, `06b-revisore-esterno-giro6.md`, scritto da un'altra sessione: non l'ho aperto né toccato.

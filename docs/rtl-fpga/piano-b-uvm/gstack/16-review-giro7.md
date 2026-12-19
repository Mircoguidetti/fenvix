# review (full, --all-specialists), giro 7: `esegui.sh` dopo i casi limite del giro 6 (commit 8dbd55c, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): `git show 8dbd55c -- lab/rtl-fpga/mercato/uvm` (2 file):
- `esegui.sh` (+7 −2): `unset CDPATH`, argomento obbligatorio, `cd -- "$1"`, uscita 2 se la cartella di lavoro ha spazi,
  `cd "$W" || exit 2`, `rm -f obj_*.log` prima delle corse;
- `RISULTATI-UVM.md` (+1 −1): la citazione del Piano B detta come testo del 18/12.

In più, come chiesto: `docs/rtl-fpga/PIANO-v4.md` r. 478 ("U5c, parte 1") confrontata con lo script. `prova1.sh` non cambia
ed è letto per intero perché la revisione è "full". Rilievi precedenti letti: `15-review-giro6.md` e la sezione "Giro 6"
di `revisore-esterno.md`. HEAD del repo è `f9ea291`; fra `8dbd55c` e HEAD `lab/rtl-fpga/mercato/uvm`, `PIANO-v4.md` e
`docs/rtl-fpga/piano-b-uvm` non cambiano (`git diff 8dbd55c HEAD --stat -- ...` vuoto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €):** copia del banco `/tmp/gp7/W` (`cp -a /home/claude/uvmprova`, tolte `obj_*`, `diag1`,
  `prova1.sh`), script presi da `8dbd55c` (`cmp` con `git show 8dbd55c:...`), Verilator 5.054 di `ambiente.sh`, bash
  5.2.21, utente root. Memoria usata al massimo 8888 MB su 16087 (55%).
- **Verificato (uso normale, cattura `qa16/001`, 158 s):** da `/tmp/gp7`, `LOG=logA
  FNX_VERILATOR_DIR=../../home/claude/strumenti/inst/bin bash esegui.sh W` (tre cartelle relative): uscita 0,
  `versione.txt` = "Verilator 5.054 2026-11-01 rev v5.054", 29/26/3 errori, `obj_v1` 34 righe, `UVM_ERROR : 0`. I 5
  riassunti (`obj_core`, `obj_12a`, `obj_12b`, `obj_v1`, `obj_ex_run`) sono uguali a quelli in `mercato/uvm/log/` tolti
  i percorsi e i secondi e ordinate le righe (`cmp`, 5 su 5 uguali).
- **Verificato (casi limite, catture `qa16s/001-012`):** tabella QA sotto. Tutti i casi chiusi dal giro 6 escono con 2
  senza cancellare nulla.
- **Verificato (PIANO-v4 r. 478):** ogni frase sullo script è vera (dettaglio nella passata critica); ultimo tag di
  Verilator ancora `v5.054` (`git ls-remote --tags https://github.com/verilator/verilator`, 19/12).
- **Verificato (RISULTATI-UVM r. 115):** il testo citato è quello della r. 498 di `PIANO-v4.md` il 18/12 (`git show
  95f13e0` e `095fea0`, r. 498-499) ed era ancora lì il 19/12 mattina (`1320013`); è stato riscritto il 19/12 (`2dbad82`,
  paragrafo "Piano B (UVM), anticipato", oggi r. 516).
- **Verificato (rimedio su una copia, `/tmp/gp7/fix/esegui.sh`, non nel repo):** con il rimedio i due casi nuovi escono
  con 2; l'uso normale con il `verilator` finto fa ancora 6 chiamate e scrive i riassunti.
- **NON verificato:** il caso "LOG non creabile" eseguito da root (scriverebbe nella radice `/` della macchina): provato
  come utente `nobody`, che mostra dove lo script scrive; che da root quelle scritture riescano è dedotto da `[ -w / ]`
  (vero), non eseguito. Il rimedio provato solo con il `verilator` finto, non con il Verilator vero. Altre shell che bash
  5.2.21.
- **Nota sulla copia:** `uart_abs.f` (fatto da `prepara.sh`) ha percorsi assoluti a `/home/claude/uvmprova/ot/...`,
  quindi la copia compila i file di OpenTitan del banco originale (solo lettura; si vede nei messaggi d'errore di
  `logA`). I risultati non cambiano (stessi riassunti); vale anche per le prove dei giri prima.

## Skill e modo

- gstack `review` 1.0.0 (`~/.claude/skills/gstack/review`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, i 12 file di
  `specialists/`, l'inizio di `design-checklist.md` e `greptile-triage.md`, e da QA `sections/exploratory.md`,
  `sections/scope.md`, `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review` con `GSTACK_SESSION_KIND=spawned`, `GSTACK_HOME=/tmp/gp7/gstate`: `SKILL_START_PROTO:
  1`, `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_ID: 514-1797680406-eb550886`. Sessione "spawned": nessuna
  domanda; raccomandazioni prese e segnate "deciso da Claude, da rivedere". Nessuna configurazione cambiata (anche
  `cross_project_learnings` lasciata vuota: ricerca solo nel progetto, 0 risultati).
- Per non toccare il repo, gli strumenti gstack sono girati su un clone in `/tmp/gp7/repo` con `8dbd55c` estratto, base
  `76496e8` (genitore di `8dbd55c`). Nessun `git fetch`: **Base coverage: stale at 76496e8**.
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists --diff-lines 12
  --prod-diff-lines 12 --paths <i 2 file>`: "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting.", `reviewMode: multi-agent`,
  `edgeCaseAuditMode: subagent` (uguale sul commit intero, 573 righe). `gstack-diff-scope`: solo `SCOPE_DOCS=true`;
  `gstack-state-matrix`: `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni.
- `gstack-review-log --start review`: `337c13dd-3173-4667-85c7-6b693aae0940`; `--start edge-case-audit`:
  `b3cbbd43-a58f-4e57-8496-86ca25a00277`. `gstack-contributor-mode detect`: `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`). `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (serve `origin/<base>`).
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è. I 10 specialisti e l'edge-case audit sono
  applicati **dentro questa istanza**, uno per uno, con i loro file; non sono istanze separate. Per la skill è copertura
  mancante: `COMPLETED: false` nel record. Codex: non installato (e `GSTACK_OFFLINE=1`): nessuna voce esterna della skill.
- File scritti nel repo: solo questo. **Nessuna correzione applicata** (il compito vieta di modificare altri file): il
  Fix-First diventa un elenco di raccomandazioni.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `8dbd55c` e il rimedio del giro 6 (`15-review-giro6.md`, Step 5: `[ -n "${1:-}" ]`,
`CDPATH= cd --`, uscita 2 con spazi, `cd "$W" || exit 2`, `rm -f obj_*.log`).

```
Scope Check: CLEAN
Intent: chiudere i casi limite del giro 6 (argomento, CDPATH, spazi, log vecchi); RISULTATI-UVM con il testo del 18/12
Plan: nessun file di piano legato (fonti: messaggio del commit e rimedio del giro 6)
Delivered: esegui.sh r. 6-9, 18-19; RISULTATI-UVM r. 115
Plan items: 6 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (2 file, 3 hunk)
Undeclared behavior changes: none (il rimedio usa `unset CDPATH` invece di `CDPATH=` davanti a ogni cd: stesso effetto, anche per QUI, LOG e FNX_VERILATOR_DIR)
```

## Step 2-3.6. Checklist, diff e scansioni

`PR type: mixed` (`esegui.sh` è scripts/tooling, `RISULTATI-UVM.md` è testo). Categorie fatte tutte; quelle senza oggetto
(SQL, corse, LLM, shell injection Python, enum, async, colonne, prompt, finestre di tempo, test a tempo, tastiera, tipi,
frontend, distribuzione/CI) non hanno nulla da guardare: nessun rilievo.

- Gate scan (sul commit intero): `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=5 coverage=RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16 languages_unlisted=none candidate=76496e890357+76401ca6c29f`.
- Banned terms: `BANNED_TERMS: none`. Slop scan: non disponibile (nessun `package.json`). Bot: nessuna PR.
- Learnings: 0. Ricerca: `NEEDS_ASIDE: Linux`; nessuna ricerca web serve (comportamento di bash provato a mano).

## Step 4. Passata critica (core)

Controlli prima di dire "pulito": sentinelle (argomento vuoto, assente, `-`: catture 001, 002, 010); effetti collaterali
(`CDPATH` ereditata: catture 005-006; `unset` vale anche per i figli, perché toglie la variabile dall'ambiente); ordine
(r. 7-9 prima di `mkdir -p "$LOG"` alla r. 10 e prima di ogni `rm`: cattura 003, `LOG` non creata); guardie allargate o
ristrette (r. 9: rifiuta solo gli spazi, **R1**; r. 10 non cambiata nel testo ma spostata nel diff: **R2**).

- **R1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:9` (also: `:27-28`, `:33-35`, `:45`,
  `prova1.sh:11`) — il controllo nuovo rifiuta solo gli spazi; i caratteri jolly (`[ ] * ?`) passano e `$W/...` non fra
  virgolette viene espanso: con una cartella di lavoro `W[1]` e una cartella sorella `W1`, si compila la libreria UVM di
  `W1`, con uscita 0.** Voto del progetto: **BASSO** (stessa causa di R3 del giro 6, chiusa solo per gli spazi). Riga:
  `case "$W" in *[[:space:]]*) echo "la cartella di lavoro non può contenere spazi: $W"; exit 2;; esac`. Traccia (prova
  con il `verilator` finto, fuori dal limite di 12 prove della smoke, senza cattura): `mkdir -p '/tmp/gp7/g/W[1]'
  /tmp/gp7/g/W1/uvmcore; cd /tmp/gp7/g; LOG=/tmp/gp7/logG FNX_VERILATOR_DIR=/tmp/gp7/finto/bin bash esegui.sh 'W[1]'` →
  r. 8 `W=/tmp/gp7/g/W[1]` → r. 9 passa → r. 33 `bash prova1.sh $W/uvmcore` diventa `/tmp/gp7/g/W1/uvmcore` → il
  `verilator` finto registra `+incdir+/tmp/gp7/g/W1/uvmcore/src` → "USCITA 0". Guardie lette: nessun altro controllo su
  `W`; in `prova1.sh` `$UVM` e `$OUT` non sono fra virgolette. **Perché BASSO:** serve un nome di cartella con `[`, `*` o
  `?` **e** una cartella vicina che combacia; l'uso scritto (`/home/claude/uvmprova`) non li ha. Il danno è un dato
  sbagliato in silenzio, non una perdita.
- **R2. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:10` (also: `:21`, `:24`, `:31`) — se `LOG`
  non si può creare (per esempio è il nome di un file che esiste), `mkdir -p` e `cd` falliscono senza fermare lo script,
  `LOG` diventa vuoto e i riassunti vanno in `/versione.txt`, `/obj_ex_run.txt`, `/obj_core.txt` ... nella radice.** Voto
  del progetto: **BASSO** (preesistente: stesso testo alla r. 6 di `76496e8`; nel diff la riga è spostata). Riga: `QUI=$(cd
  "$(dirname "$0")" && pwd); LOG=${LOG:-$QUI/log}; mkdir -p "$LOG"; LOG=$(cd "$LOG" && pwd)`. Traccia (cattura 012, come
  utente `nobody` per non scrivere in `/`): `LOG=unfile` (file esistente) → "mkdir: cannot create directory 'unfile':
  File exists" → "line 10: cd: unfile: Not a directory" → "line 24: /versione.txt: Permission denied", "line 31:
  /obj_ex_run.txt", "line 21: /obj_core.txt", `/obj_12a.txt`, `/obj_12b.txt`, `/obj_v1.txt`. Da root (l'utente di
  questa macchina, `[ -w / ]` vero) quelle scritture riescono e l'ultima riga esce con 0 (dedotto, non eseguito). Guardie
  lette: nessun controllo su `LOG` dopo la r. 10; quello di `FNX_VERILATOR_DIR` alla r. 14 c'è. **Perché BASSO:** serve un
  errore di battitura fuori dall'uso scritto (`LOG=/cartella/nuova`); `mkdir` e `cd` stampano l'errore; non si perde
  nulla, i riassunti finiscono nel posto sbagliato. Il PIANO non promette l'uscita 2 per questo caso (vedi sotto).

`gstack-review-precision gate --read-only --diff-base 76496e8` sui due candidati (`/tmp/gp7/cand.jsonl`): "Pre-Landing
Review: 2 issues (2 critical, 0 informational)", tutti e due "blocking: yes" (regola gstack "exit 0 on err / wrong
output"). Per la regola del progetto il voto è BASSO, per i motivi scritti sopra.

Sweep di lato: lo schema `X=$(cd ... && pwd)` senza `||` resta anche per `QUI` (r. 10): fallisce solo se lo script è letto
da stdin (`bash < esegui.sh`), fuori uso; non lo conto. `FNX_VERILATOR_DIR` (r. 14) ha il suo `|| exit 2`. `$W` non fra
virgolette: r. 27-28, 33-35, 45 e `prova1.sh` r. 11-13 (stessa causa di R1, un rilievo).

**PIANO-v4.md r. 478 ("U5c, parte 1") contro lo script — nessun rilievo, ogni frase è vera:**
- "passato con `LOG=<cartella nuova> FNX_VERILATOR_DIR=<cartella>/bin`" e "la cartella va davanti nel PATH dopo
  `ambiente.sh`": `esegui.sh` r. 24 e 26, `prova1.sh` r. 6-7.
- "se la cartella non c'è o non contiene `verilator`, o se la cartella di lavoro non c'è, lo script esce con 2 prima di
  compilare": r. 8, 14, 15; catture 003 (cartella di lavoro che non c'è, uscita 2) e, al giro 6, la cartella senza
  `verilator`. Il caso di R2 (`LOG` non creabile) non è fra quelli promessi.
- "le cartelle possono essere relative e la versione usata finisce in `versione.txt` dentro `LOG`": cattura `qa16/001`.
- "provato ... con un `verilator` finto, che viene usato da tutte e 5 le compilazioni": rifatto, 6 chiamate per una
  corsa completa (1 `--version` + 5 compilazioni, cartella `Wv`).
- "stessi esiti 29/26/3 e `UVM_ERROR 0`": cattura `qa16/001`.
- "se l'ultimo tag è ancora 5.054 (oggi sì)": `git ls-remote --tags` il 19/12, ultimo `v5.054`.
- La riga non nomina i casi nuovi (argomento mancante, spazi): non è falsa, solo meno completa dello script.

**RISULTATI-UVM.md r. 112-115 — nessun rilievo:** "aveva il 18/12 il **Piano B (UVM)** (testo del 18/12, riscritto il
19/12)" e la citazione sono veri (vedi in cima). Nota di forma: "il 18/12" è detto due volte nella stessa frase.

Shared-code (core): nessuna estrazione utile (righe dello stesso script). Nessuna proposta.

Documentazione: `RISULTATI-UVM.md` r. 49-54 e il commento della r. 2 restano giusti; il messaggio di `revisore-esterno.md`
del giro 6 ("senza argomento, argomento vuoto, CDPATH esportata e spazi escono con 2 senza cancellare nulla; l'uso normale
con cartella relativa dà ancora 29/26/3 e UVM_ERROR 0") è vero (catture 001, 002, 005, 007, 008 e `qa16/001`).

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 3 findings (0 critical, 3 informational) from 10 specialists

[INFORMATIONAL] (confidence: 8/10, specialist: testing) lab/rtl-fpga/mercato/uvm/esegui.sh:9 — nessuna prova per caratteri jolly nel percorso e per LOG non creabile (stessa causa di R1-R2)
  Fix: rifare le prove di R1 e R2 dopo il rimedio
[INFORMATIONAL] (confidence: 8/10, specialist: cross-cutting) lab/rtl-fpga/mercato/uvm/esegui.sh:10 — LOG non creabile: riassunti nella radice (è R2)
  Fix: mkdir -p -- "$LOG" && LOG=$(cd -- "$LOG" && pwd) || exit 2
[INFORMATIONAL] (confidence: 7/10, specialist: maintainability) lab/rtl-fpga/mercato/uvm/esegui.sh:9 — con l'argomento "-" (`cd -` va in OLDPWD e lo stampa) W ha due righe e il messaggio dice "non può contenere spazi"; l'uscita 2 è giusta, il testo inganna
  Fix: si chiude da solo con il rimedio di R1 se il messaggio dice "caratteri non ammessi"

PR Quality Score: 8.5/10
```
- security: NO FINDINGS come rilievo a sé (nessun segreto, nessun input esterno; la scrittura in `/` è R2).
- data-migration, api-contract, design, state-machines, performance: NO FINDINGS (fuori ambito).
- simplification: NO FINDINGS. `Simplification: lean already — nothing to cut.`
- testing e cross-cutting si fondono con R1-R2 (stessa causa); contano una volta. Il messaggio del caso "-" (cattura 010)
  è solo testo: uscita 2 e nulla cancellato; per il progetto non è un rilievo.

Attività degli specialisti (per il record): `{"security":{"dispatched":true,"findings":0,"critical":0,"informational":0},"data-migration":{"dispatched":true,"findings":0,"critical":0,"informational":0},"api-contract":{"dispatched":true,"findings":0,"critical":0,"informational":0},"design":{"dispatched":true,"findings":0,"critical":0,"informational":0},"performance":{"dispatched":true,"findings":0,"critical":0,"informational":0},"state-machines":{"dispatched":true,"findings":0,"critical":0,"informational":0},"testing":{"dispatched":true,"findings":1,"critical":0,"informational":1},"maintainability":{"dispatched":true,"findings":1,"critical":0,"informational":1},"simplification":{"dispatched":true,"findings":0,"critical":0,"informational":0},"cross-cutting":{"dispatched":true,"findings":1,"critical":0,"informational":1}}`
("dispatched" vuol dire applicato in questa istanza: nessun agente separato).

## Step 4.7. Exploratory QA and Verification Results

Charter: CLI `esegui.sh` (cambiato) e `prova1.sh` (adiacente); contratti dal commento della r. 2, da `RISULTATI-UVM.md`
r. 49-54 e da `PIANO-v4.md` r. 478; isolamento: solo cartelle in `/tmp/gp7`, banco originale solo letto; uscita: ogni caso
chiuso dal giro 6 rifatto più i casi nuovi che il rimedio può aver lasciato aperti.

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / 8dbd55c (script da `git show`, clone in `/tmp/gp7/repo`) |
| Caller / authority / depth | review; scritture solo in `/tmp/gp7`; smoke 300 s e 12 prove, più la prova del piano |
| Surfaces / scope | CLI `esegui.sh` e `prova1.sh` |
| Runtime / native tools | bash 5.2.21, Verilator 5.054 (`ambiente.sh`), `verilator` finto `/tmp/gp7/finto/bin`, `gstack-qa-evidence`, `gstack-qa-deadline` |
| Fixture ownership / destinations | `/tmp/gp7/{W,Wv,cv,cc,cc2,cdp,cd3,g,nb,"con spazio","W v"}`; banco originale solo letto |
| Probe budget / guarded command time / stop reason | 300 s e 12 prove (smoke, usate tutte) + prova del piano 158 s; completo |

| Contract and source | Exact probe / evidence | Expected → observed | Outcome |
|---|---|---|---|
| uso normale, cartelle relative (PIANO r. 478) | `qa16/001` `probe.sh A` | 29/26/3, UVM_ERROR 0, 5 riassunti uguali → uguale | pass |
| nessun argomento (r. 7) | `qa16s/001` `noarg` | uscita 2, `obj_ex` intatta → uguale | pass |
| argomento vuoto (r. 7) | 002 `vuoto` | uscita 2, `obj_ex` intatta → uguale | pass |
| cartella che non c'è (r. 8) | 003 `inesistente` | uscita 2, `LOG` non creata → uguale | pass |
| percorso a un file (r. 8) | 004 `file` | uscita 2 → uguale | pass |
| relativa solo in `CDPATH` (r. 6) | 005 `cdpath` | uscita 2, `obj_ex` intatta → uguale | pass |
| relativa in `CDPATH` e qui (r. 6) | 006 `cdpath2` | usa la cartella corrente → uguale, quella di `CDPATH` intatta | pass |
| spazio nel nome (r. 9) | 007 `spazi` | uscita 2 → uguale | pass |
| relativa senza spazi, assoluta con spazi (r. 9) | 008 `spazi2` | uscita 2 → uguale | pass |
| cartella `-x` (r. 8, `cd --`) | 009 `trattino` | lavora in `-x` → uguale (5 chiamate al finto) | pass |
| argomento `-` | 010 `meno` | uscita 2 → uscita 2, messaggio "spazi" fuorviante | pass (nota) |
| log vecchio nella cartella (r. 19) | 011 `vecchi` | riassunto dal log nuovo → "%Error: finto", non "VECCHIO" | pass |
| `LOG` non creabile (r. 10) | 012 `logfile.sh` (utente `nobody`) | uscita 2 → scrive in `/versione.txt`, `/obj_*.txt` | fail (R2) |
| caratteri jolly nel nome (r. 9) | senza cattura (13ª prova, oltre il limite) | uscita 2 o la sua libreria → libreria di `W1`, uscita 0 | fail (R1) |

Catture in `/tmp/gp7/qa16/.qa-evidence/001` e `/tmp/gp7/qa16s/.qa-evidence/001-012` (fuori dal repo; 002-012 pubblicate
con `capture --after`). Script delle prove: `/tmp/gp7/bin/probe.sh`, `/tmp/gp7/bin/logfile.sh`. Rimedio provato su una
copia: R1 e R2 → uscita 2; spazi → uscita 2; uso normale con il finto → 6 chiamate e riassunti scritti. Limiti: nessun
Verilator più nuovo (non esiste); `materialize` non eseguito (il rapporto è questo file); il rimedio non è stato rifatto
con il Verilator vero. Pulizia: solo cartelle in `/tmp/gp7`; nulla scritto in `/` (`ls /versione.txt /obj_*` vuoto).

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (in questa istanza; la skill chiede un agente separato per `--all-specialists`, che qui non c'è):
- Caratteri jolly nel percorso → R1 (Severity: Low per il progetto, Blocks: no, FIXABLE).
- `LOG` non creabile → R2 (Low, Blocks: no, FIXABLE).
- Argomento `-` → messaggio fuorviante, uscita giusta (nota). Due corse insieme nella stessa cartella: `rm -f obj_*.log`
  di una cancella i log dell'altra; fuori uso (una corsa alla volta), non provato, non contato.
- Banco copiato: legge i file di OpenTitan del banco da cui è stato fatto `prepara.sh` (`uart_abs.f` assoluto);
  preesistente, fuori dal diff, l'uso scritto prepara e compila la stessa cartella. Nota, non rilievo.
- Recommendation: Fix `esegui.sh:9` e `:10` because sono le uniche strade provate che danno un dato sbagliato o fuori
  posto con uscita 0, e il rimedio è di 2 righe.

Codex: `CODEX_MODE: offline` / non installato — "Codex passes skipped (GSTACK_OFFLINE); outside coverage unavailable."
Revisione strutturata Codex: saltata (Codex assente).

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 9 lines):
  High confidence (found by multiple sources): R2 (core + cross-cutting + edge-case); R1 (core + testing + edge-case)
  Unique to the parent checklist/specialists: messaggio del caso "-" (maintainability)
  Unique to Claude edge-case audit: corse parallele, banco copiato (note)
  Unique to Codex: — (non installato)
  Review sources: parent checklist/specialists ✓ (stessa istanza)  Claude edge-case audit ✓ (stessa istanza)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- ASK (CRITICAL per gstack), sessione spawned: raccomandazione presa, "deciso da Claude, da rivedere"; non applicata qui.
  Rimedio provato su `/tmp/gp7/fix/esegui.sh`:
  - r. 9: `case "$W" in *[!A-Za-z0-9/._+-]*) echo "la cartella di lavoro può contenere solo lettere, cifre e / . _ + -:
    $W"; exit 2;; esac` (chiude spazi, caratteri jolly e il messaggio del caso "-");
  - r. 10: `mkdir -p -- "$LOG" && LOG=$(cd -- "$LOG" && pwd) || { echo "cartella LOG $LOG non creabile"; exit 2; }`.
- Gate findings: nessuno.

## Riepilogo

```
Pre-Landing Review: 2 issues (2 critical, 0 informational) — INCOMPLETE per la skill (specialisti ed edge-case audit non in agenti separati)

**NEEDS INPUT:**
- [esegui.sh:9] caratteri jolly nel percorso → $W espanso, si compila la libreria di un'altra cartella, uscita 0
  Recommended fix: ammettere solo [A-Za-z0-9/._+-] nel percorso
- [esegui.sh:10] LOG non creabile → riassunti nella radice /, uscita 0 da root (preesistente)
  Recommended fix: mkdir -p -- "$LOG" && LOG=$(cd -- "$LOG" && pwd) || exit 2
```
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| # | gstack | Voto del progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO (stessa causa di R3 del giro 6, chiusa solo per gli spazi) | prova `W[1]` con il finto; rimedio provato |
| R2 | CRITICAL | BASSO (preesistente) | cattura 012; rimedio provato |
| PIANO-v4 r. 478 | — | nessun rilievo | catture `qa16/001`, 003; 6 chiamate al finto; `git ls-remote` |
| RISULTATI-UVM r. 112-115 | — | nessun rilievo | `git show 95f13e0`, `095fea0`, `1320013`, `2dbad82` |

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2** → **PULITO** (0 critici e 0 alti provati). I
"CRITICAL" di gstack sono la regola meccanica "uscita 0 su errore / dato sbagliato"; per il progetto il voto è BASSO
perché servono input fuori dall'uso scritto (un nome di cartella con `[`, `*` o `?` e una cartella vicina che combacia;
`LOG` che nomina un file) e non si perde nulla. Tutti i casi chiusi dal giro 6 sono chiusi davvero (catture 001-011). I
due bassi vanno corretti (o scritti con il motivo) e la correzione ripassa da un revisore nuovo.

## Step 5.8. Record

Salvato nello stato gstack in `/tmp/gp7/gstate` (fuori dal repo):
`gstack-review-log '{"skill":"review",...,"status":"issues_found","issues_found":2,"critical":2,"informational":0,"quality_score":8.5,"specialists":<oggetto sopra>,"findings":[{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:9:reliability","severity":"CRITICAL","action":"open"},{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:10:reliability","severity":"CRITICAL","action":"open"}],"commit":"8dbd55c","completed":false,"converged":false,"cycles":0}' --finish 337c13dd-3173-4667-85c7-6b693aae0940`

`gstack-review-log '{"skill":"edge-case-audit",...,"status":"issues_found","source":"in-host","outside_status":"unavailable","phase":"edge-case","gate":"informational","commit":"8dbd55c","completed":false,"converged":false}' --finish b3cbbd43-a58f-4e57-8496-86ca25a00277`

`completed:false` perché gli specialisti e l'edge-case audit non sono stati agenti separati (Agent assente). Il revisore
esterno chiesto da CLAUDE.md va lanciato dalla sessione principale.

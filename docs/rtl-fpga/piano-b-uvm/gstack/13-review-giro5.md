# review (full, --all-specialists), giro 5: script UVM del "Piano B UVM anticipato" (commit 000847e, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): `lab/rtl-fpga/mercato/uvm/esegui.sh` e `prova1.sh` dopo `000847e` (controllo
`-x` della cartella di `FNX_VERILATOR_DIR`, `--version ... 2>&1`, `cd "$W"` controllato, commenti con `$LOG`), con
`PIANO-v4.md` r. 478 e `RISULTATI-UVM.md` r. 51-54 come contratto scritto. Diff: `git diff f40c67a 000847e --
lab/rtl-fpga/mercato/uvm` (1 file, +5 −4; `prova1.sh` non cambia nel commit ed è letto per intero perché la revisione è
"full"). `000847e` è HEAD.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €, copia del banco `cp -a /home/claude/uvmprova /tmp/gp5/W` senza `obj_*`, script da
  `git archive 000847e`, Verilator 5.054 di `ambiente.sh`, memoria massima 48%):** prova A (uso scritto, Verilator vero
  in una cartella relativa `vb/` che registra ogni chiamata, `LOG=logA` relativo): 6 chiamate da `vb`, 29/26/3 errori,
  `UVM_ERROR : 0`, uscita 0, 141 s; i 5 riassunti uguali a quelli di `mercato/uvm/log/` tolti percorsi e secondi (`cmp`).
- **Verificato (catture QA con `gstack-qa-evidence`, `/tmp/gp5/qa13/.qa-evidence/001-006`):** vedi la sezione QA sotto.
- **Verificato (fonte):** `bin/verilator` r. 219-225 del 5.054 installato: usa `verilator_bin` accanto a sé, altrimenti
  lo cerca nel PATH; guida di Verilator ([environment](https://veripool.org/guide/latest/environment.html)).
- **NON verificato:** un Verilator più nuovo di 5.054 (ultimo tag `v5.054`, `git ls-remote --tags`); percorsi con spazi
  (l'uso scritto non ne ha).

## Skill e modo

- gstack `review` 1.0.0 (`~/.claude/skills/gstack/review`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, i 12 file di
  `specialists/`, e da QA `sections/exploratory.md`, `sections/scope.md`, `sections/system-functional.md`,
  `templates/functional-report-template.md`. `gstack-skill-start --skill review` con `GSTACK_SESSION_KIND=spawned`,
  `GSTACK_HOME=/tmp/gp5/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_ID:
  514-1797678729-25035409`; nessuna domanda, nessun consenso, nessuna configurazione cambiata.
- Modo: **full review con `--all-specialists`** (compito e CLAUDE.md). `gstack-review-precision select --all-specialists
  --diff-lines 9 --prod-diff-lines 9` sui due file: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.",
  `reviewMode: multi-agent`, `edgeCaseAuditMode: subagent`. `gstack-diff-scope f40c67a`: `SCOPE_BACKEND=true`,
  `SCOPE_DOCS=true`, gli altri `false`; `gstack-state-matrix`: `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`:
  0 revisioni (nessuno "gated").
- Step 0-1: nessuna PR; nessun `git fetch` (vietato): **Base coverage: stale at f40c67a** (base data dal chiamante).
  `gstack-review-log --start review`: `39937536-b38d-47e8-95ca-e3c5406df6b1`; `--start edge-case-audit`:
  `307cd909-0dec-4e9b-aeda-82900e32799e` (stato in `/tmp/gp5/gstate`, non nel repo). `gstack-contributor-mode detect`:
  `CONTRIBUTOR_MODE: off` (`CONTRIBUTOR_SOURCE_UNAVAILABLE`). `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`
  (serve `origin/<base>`, nessun fetch).
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è. I 10 specialisti e l'edge-case audit sono
  applicati **dentro questa istanza**, uno per uno, con i loro file; non sono istanze separate. Per la skill è copertura
  mancante: `COMPLETED: false` nel record (sotto).
- File scritti nel repo: solo questo rapporto (e `11`, `12`). **Nessuna correzione applicata** (il compito vieta di
  modificare altri file): il Fix-First diventa un elenco di raccomandazioni.

## Step 1.5. Scope drift e piano

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `000847e` ("controlli in esegui.sh") e i rimedi approvati del giro 4 per lo script
(R27, R29, R30 in `08`; C19, C21, C22 in `09`; rilievi 1-3 di `10`).

```
Scope Check: CLEAN
Intent: controllo che la cartella contenga verilator (uscita 2), --version 2>&1, cd "$W" controllato, commenti con $LOG
Plan: nessun file di piano legato (fonti: messaggio del commit e rimedi R27, R29, R30 del giro 4)
Delivered: esegui.sh r. 5, 11, 14, 18, 19 come chiesto
Plan items: 4 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (1 file, 3 hunks)
Undeclared behavior changes: none (le uscite 2 nuove sono dichiarate nel commit e nel piano r. 478)
```

## Step 2-3.5. Checklist, diff e scansioni

`PR type: scripts/tooling` (solo `*.sh`). Categorie sempre fatte: Gate Integrity, Shell Injection, Completeness Gaps,
Distribution & CI/CD Pipeline, Repo Conventions & Platform Fit. `Not applicable (PR type: scripts/tooling): SQL & Data
Safety, Race Conditions, LLM Output Trust Boundary, Enum & Value Completeness, Async/Sync Mixing, Column/Field Name
Safety, LLM Prompt Issues, Time Window Safety, Timing-Dependent Tests, Keyboard-Count Test Loops, Type Coercion,
View/Frontend, Approval Classes`.

- Gate scan: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=12 coverage=RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16 languages_unlisted=none candidate=f40c67a423e5+b8676721ed5f`.
- Banned terms: `BANNED_TERMS: none`. Slop scan: non disponibile (nessun `package.json`). Bot: nessuna PR.
- Learnings: nessuno. Ricerca: `NEEDS_ASIDE: Linux`; WebSearch sul comportamento di `verilator`/`verilator_bin` (sopra).

## Step 4. Passata critica (core)

Le 5 righe nuove fanno quello che il commit dichiara (catture 001-004, 006, prova A). Controlli prima di dire "pulito":
sentinelle (`FNX_VERILATOR_DIR=""` vale come non data, `-n`: comportamento documentato); effetti collaterali
(`export FNX_VERILATOR_DIR` solo dopo i controlli, r. 12); ordine (i controlli e il `cd` precedono ogni scrittura in
`W`, r. 10-15; `mkdir -p "$LOG"` della r. 6 viene prima, ma crea solo la cartella dei riassunti richiesta); guardie
allargate (nessuna: `-x` è più stretto di prima).

- **1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:6` (also: `:14`, `:28`) — `W` relativo non
  reso assoluto: dopo `cd "$W"` i percorsi `$W/uvmcore`, `$W/uvm12`, `$W/uvmv` non esistono; riassunti "Cannot find
  file" e uscita 0.** Voto del progetto: **BASSO** (preesistente). Riga: `set -u; W=$1; QUI=$(cd "$(dirname "$0")" &&
  pwd); LOG=${LOG:-$QUI/log}; mkdir -p "$LOG"; LOG=$(cd "$LOG" && pwd)` — `LOG` e (r. 10) `FNX_VERILATOR_DIR` sono resi
  assoluti, `W` no. Traccia (cattura 005): `bash esegui.sh Wv` da `/tmp/gp5` → r. 14 `cd Wv` → r. 28 `bash prova1.sh
  Wv/uvmcore obj_core` dentro `Wv` → `%Error: Cannot find file containing module: 'Wv/uvmcore/src/uvm_pkg.sv'` →
  riassunto scritto, uscita 0. Guardie lette: nessun altro controllo su `W` (r. 14 controlla solo che esista).
  `gstack-review-precision gate --read-only` sulla candidata JSONL: "[CRITICAL] (confidence: 9/10, blocking: yes)" (la
  regola gstack "exit 0 on err" la rende CRITICAL). **Perché BASSO per il progetto:** c'era prima del commit (r. 6
  invariata), l'uso scritto è assoluto (r. 2; `RISULTATI-UVM.md`), l'errore è rumoroso nei riassunti e non si confonde
  con 29/26/3; il giro 4 l'aveva lasciato "NON verificato", ora è provato. Fix: `W=$(cd "$1" && pwd) || { echo "cartella
  di lavoro $1 non trovata"; exit 2; }` alla r. 6 (sostituisce anche il controllo della r. 14). Sweep di lato: stesso
  schema in `prova1.sh` r. 5 (`UVM=$1`, `OUT=$2`): lì sono passati da `esegui.sh` già dentro `W`, con `$W/...`; la causa
  è una sola (r. 6), un solo rilievo.
- **2. [INFORMATIONAL] (confidence: 9/10) `docs/rtl-fpga/PIANO-v4.md:478` — documento del contratto rimescolato.**
  Voto del progetto: **BASSO**. "se non c'è o non contiene `verilator` lo script esce con 2 dopo `ambiente.sh`": i
  controlli sono alle r. 10-11, prima del primo `source ambiente.sh` (r. 19); la frase di prima ("la cartella va davanti
  nel PATH dopo `ambiente.sh`", ancora in `RISULTATI-UVM.md:52`) è stata spezzata. Catture 001-002 escono in 24 ms senza
  scrivere `versione.txt`. Fix: rimettere la frase in ordine (B10 in `11`). Controllo dei documenti: `RISULTATI-UVM.md`
  r. 51-54 resta giusto ma non dice delle uscite 2 nuove; non è un errore (il comando e la cartella `bin` sono scritti).

**Nota, non rilievo (provata):** una cartella con il solo script `verilator` senza `verilator_bin` passa il `-x` e fa
girare il 5.054 del PATH; `versione.txt` scrive "Verilator 5.054", quindi il dato è visibile. `prova1.sh` lanciato da
solo non controlla la cartella; nessun documento chiede di lanciarlo da solo.

Shared-code (core): le tre righe "cartella davanti nel PATH" (`esegui.sh:19`, `:21`, `prova1.sh:7`) usano un valore
controllato una volta; nessuna estrazione utile (risparmio < 3 righe, script di una prova). Nessuna proposta.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 1 finding (0 critical, 1 informational) from 10 specialists

[INFORMATIONAL] (confidence: 8/10, specialist: testing) lab/rtl-fpga/mercato/uvm/esegui.sh:6 — nessuna prova copre W relativo (stessa causa del rilievo 1)
  Fix: cattura 005 rifatta dopo il fix di W

PR Quality Score: 9.5/10
```
- security: NO FINDINGS (nessun input esterno non fidato; variabili quotate nelle righe nuove; nessun segreto).
- data-migration, api-contract, design, state-machines: NO FINDINGS (fuori ambito: nessuno schema, API, UI, macchina a
  stati).
- performance: NO FINDINGS (`-x` e `cd` costano nulla; la ricompilazione è voluta).
- maintainability: NO FINDINGS (commenti aggiornati a `$LOG`, r. 5 e 18; nessun codice morto).
- simplification: NO FINDINGS. `Simplification: lean already — nothing to cut.`
- cross-cutting (attivato da `--all-specialists`; nessun CRITICAL degli specialisti): "Cross-cutting defensive review:
  no additional issues found." (copre: cartella con il solo script `verilator`, nota sopra; percorso a un file, cattura
  006 → uscita 2).
- Testing: il rilievo sopra si fonde con il rilievo 1 (stessa causa); conta una volta.

Attività degli specialisti (per il record): `{"security":{"dispatched":true,"findings":0,"critical":0,"informational":0},"data-migration":{"dispatched":true,"findings":0,"critical":0,"informational":0},"api-contract":{"dispatched":true,"findings":0,"critical":0,"informational":0},"design":{"dispatched":true,"findings":0,"critical":0,"informational":0},"performance":{"dispatched":true,"findings":0,"critical":0,"informational":0},"state-machines":{"dispatched":true,"findings":0,"critical":0,"informational":0},"testing":{"dispatched":true,"findings":1,"critical":0,"informational":1},"maintainability":{"dispatched":true,"findings":0,"critical":0,"informational":0},"simplification":{"dispatched":true,"findings":0,"critical":0,"informational":0},"cross-cutting":{"dispatched":true,"findings":0,"critical":0,"informational":0}}`
("dispatched" vuol dire applicato in questa istanza: nessun agente separato).

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / 000847e (albero pulito) |
| Caller / authority / depth | review; scritture solo in `/tmp/gp5`; smoke 12 prove al massimo |
| Surfaces / scope | CLI `esegui.sh` (cambiato) e `prova1.sh` (adiacente) |
| Runtime / native tools | bash, Verilator 5.054 (`ambiente.sh`), `gstack-qa-evidence` |
| Fixture ownership / destinations | `/tmp/gp5/W`, `/tmp/gp5/Wv`, `/tmp/gp5/cwdprova`, `/tmp/gp5/qa`; banco originale solo letto |
| Probe budget / stop reason | 6 catture + prova A; completo |

| Contract and source | Exact probe / evidence | Expected → observed | Outcome |
|---|---|---|---|
| uso scritto (PIANO r. 478) | prova A, `/tmp/gp5/provaA.out`, `chiamate.txt`, `logA/` | 29/26/3, UVM_ERROR 0, 6 chiamate → uguale | pass |
| cartella assente (`esegui.sh:10`) | 001 `FNX_VERILATOR_DIR=/tmp/gp5/nonesiste` | uscita 2 + messaggio → uguale | pass |
| cartella senza `verilator` (`:11`) | 002 prefisso `inst` | uscita 2 + messaggio → uguale | pass |
| errore in `versione.txt` (`:19`) | 003 `vrotto/verilator` | messaggio nel file → "verilator rotto: libreria mancante" | pass |
| `cd` controllato (`:14`) | 004 da `cwdprova` con `obj_ex/importante.txt` | uscita 2, nulla cancellato → uguale | pass |
| `W` relativo (`:6`) | 005 `bash esegui.sh Wv` | percorsi giusti → "Cannot find file", uscita 0 | fail (rilievo 1, preesistente) |
| percorso a un file (`:10`) | 006 `FNX_VERILATOR_DIR=.../vb/verilator` | uscita 2 → uguale | pass |

Catture in `/tmp/gp5/qa13/.qa-evidence/001-006` (fuori dal repo; i checkpoint 002-006 sono stati pubblicati da
`capture --after`). Limiti: nessun Verilator più nuovo; materializzazione del rapporto QA non eseguita (il rapporto è
questo file). Pulizia: solo cartelle create in `/tmp/gp5`.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (in questa istanza; la skill chiede un agente separato per `--all-specialists`, che qui non c'è):
- `FNX_VERILATOR_DIR` vuota → 5.054 come da documento (non un difetto). Cartella senza permesso di esecuzione su
  `verilator` → `-x` falso → uscita 2 (giusto). Nessun argomento → `$1: unbound variable`, uscita 1 (preesistente,
  rumoroso). `W` relativo → rilievo 1 (Severity: Low per il progetto, Blocks: no). Nessuna corsa, nessuna perdita di
  dati: il nuovo `cd` controllato chiude la cancellazione fuori da `W` del giro 4.
- Recommendation: Fix `esegui.sh:6` because `W` relativo è l'unica strada provata che dà riassunti sbagliati con uscita 0.

Codex: `CODEX_MODE: not_installed` — "Codex not installed; outside coverage unavailable." Revisione strutturata Codex:
saltata (diff < 200 righe e Codex assente).

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 9 lines):
  High confidence (found by multiple sources): W relativo (core + testing + edge-case)
  Unique to the parent checklist/specialists: frase del piano r. 478 (documento)
  Unique to Claude edge-case audit: nessuno
  Unique to Codex: — (non installato)
  Review sources: parent checklist/specialists ✓ (stessa istanza)  Claude edge-case audit ✓ (stessa istanza)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- ASK (CRITICAL per gstack): rilievo 1 → A) Fix come raccomandato (sessione spawned: raccomandazione presa, "deciso da
  Claude, da rivedere"; non applicato qui).
- AUTO-FIX (documento): rilievo 2 → frase in ordine (non applicato qui).
- Gate findings: nessuno.

## Riepilogo

```
Pre-Landing Review: 2 issues (1 critical, 1 informational) — INCOMPLETE per la skill (specialisti ed edge-case audit non in agenti separati)

**NEEDS INPUT:**
- [esegui.sh:6] W relativo → riassunti "Cannot find file", uscita 0 (preesistente)
  Recommended fix: W=$(cd "$1" && pwd) || exit 2
**AUTO-FIX (raccomandato, non applicato):**
- [PIANO-v4.md:478] frase dell'uscita 2 rimescolata → rimetterla in ordine
```
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| # | gstack | Voto del progetto | Prova |
|---|---|---|---|
| 1 | CRITICAL | BASSO (preesistente) | cattura 005; gate di `gstack-review-precision` |
| 2 | INFORMATIONAL | BASSO | `esegui.sh:10-11` contro `:19`; catture 001-002; `RISULTATI-UVM.md:52` |

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2** → **PULITO** (0 critici e 0 alti provati). Il "CRITICAL"
di gstack è la regola meccanica "uscita 0 su errore"; per la regola del progetto il voto è BASSO per i motivi scritti al
rilievo 1. I due bassi vanno corretti (o scritti con il motivo) e la correzione ripassa da un revisore nuovo.

## Step 5.8. Record (non salvato: il compito vieta altre scritture fuori da `/tmp`)

`gstack-review-log '{"skill":"review","timestamp":"2026-12-19T11:50:00Z","status":"issues_found","issues_found":2,"critical":1,"informational":1,"quality_score":9.5,"specialists":<oggetto sopra>,"findings":[{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:6:reliability","severity":"CRITICAL","action":"open"},{"fingerprint":"docs/rtl-fpga/PIANO-v4.md:478:docs","severity":"INFORMATIONAL","action":"open"}],"commit":"000847e","completed":false,"converged":false,"cycles":0}' --finish 39937536-b38d-47e8-95ca-e3c5406df6b1`

`gstack-review-log '{"skill":"edge-case-audit","status":"issues_found","source":"in-host","host":"claude","outside_provider":"codex","outside_status":"unavailable","phase":"edge-case","tier":"always","gate":"informational","commit":"000847e","completed":false,"converged":false}' --finish 307cd909-0dec-4e9b-aeda-82900e32799e`

`completed:false` perché gli specialisti e l'edge-case audit non sono stati agenti separati (Agent assente). Il revisore
esterno chiesto da CLAUDE.md va lanciato dalla sessione principale.

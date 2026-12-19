# review (full, --all-specialists), giro 11: commit cba68ad, parte `lab/` (`prepara.sh` controlla l'origine prima di cancellare; una frase in `esegui.sh` e in `RISULTATI-UVM.md`), 19/12/2026

Bersaglio (fisso, nominato dal chiamante): `git show cba68ad -- lab/`, 3 file:
- `lab/rtl-fpga/mercato/uvm/prepara.sh` (+4 −1): r. 16-17 commento; r. 21-22, prima di `rm -rf` (r. 23) controlla che
  `git config --get remote.origin.url` sia uguale all'indirizzo `$u` che mette lo script, altrimenti esce con 2;
- `lab/rtl-fpga/mercato/uvm/esegui.sh` (r. 35): "solo un avviso" → "solo avvisi di Verilator: "execvp(z3)", "SAT solver"";
- `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md` (r. 11): "solo un avviso" → "solo avvisi".

Letti per intero: `prepara.sh` (58 righe), il diff, `19-review-giro10.md` (rilievi precedenti).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €):** copia del banco in `/tmp/gp11/W` (`cp -a /home/claude/uvmprova`; prima riga degli
  script di `venvot/bin` cambiata perché puntino alla copia). Script presi da `cba68ad` (`cmp` con i file del repo:
  uguali). git 2.43.0, bash, utente root. Rete bloccata (`GIT_ALLOW_PROTOCOL=file`, `PIP_NO_INDEX=1`); `ex` scaricato
  da un mirror locale (`/tmp/gp11/mirror/ex.git`) con `insteadOf` in un `GIT_CONFIG_GLOBAL` di prova. Si altera solo `W/ex`.
- **Verificato (catture `qa/001-012`):** la tabella degli stati sotto. La correzione del R1 del giro 10 funziona: un repo
  dell'utente senza commit (senza origine o con un'altra origine) non viene più cancellato (uscita 2, il file resta).
  Gli scaricamenti interrotti dopo `remote add` e dopo `fetch` si rifanno (uscita 0, HEAD `e2c9b49`), anche con
  `insteadOf` attivo. Uno scaricamento da zero di `ex` con lo script del commit dà gli stessi file dell'originale
  (`diff -r` senza `.git`: uguali); `uart_abs.f` di 268 righe in ogni corsa.
- **Verificato (frase su z3):** l'eseguibile dell'esempio (copia di `obj_ex`) lanciato senza z3 nel PATH: uscita 0,
  `UVM_ERROR : 0`, `UVM_FATAL : 0`. Il registro ha tre righe di Verilator: `VlRProcess::open: execvp(z3): No such file
  or directory` (r. 1, senza `%Warning`), `%Warning: Subprocess command `z3 --in' failed: exit status 127` (r. 23),
  `%Warning: Unable to communicate with SAT solver ...` (r. 24). "Solo avvisi di Verilator" è giusto.
- **Verificato:** `bash -n` su `prepara.sh` ed `esegui.sh`: sintassi giusta.
- **NON verificato:** `prepara.sh` con la rete vera; i casi degli altri 4 repo (`ot`, `uvm12`, `uvmcore`, `uvmv`: il
  codice di `prendi()` è lo stesso); altre shell che bash; un altro utente o un'altra versione di git; `shellcheck` (non
  installato). Non ho rifatto la corsa intera di `esegui.sh` (il diff tocca solo un commento lì).
- Nulla scritto in `/home/claude/uvmprova` (`find -newer` vuoto). Nel repo: solo questo file (`git status`).

## Skill e modo

- gstack `review` 1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`,
  `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  l'inizio di `greptile-triage.md`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, gli specialisti (`security`, `state-machines`,
  `cross-cutting`, `testing`, `maintainability`, `simplification`, `performance`, `api-contract`, `data-migration`,
  l'inizio di `design-checklist.md`); da QA `sections/exploratory.md`, `sections/scope.md`,
  `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_ID: 514-1797683502-7a3bdc67`.
  Strumenti con `GSTACK_HOME=/tmp/gp11/gstate` e `GSTACK_OFFLINE=1` su un clone in `/tmp/gp11/repo`: `ec6999c`
  (genitore) più un commit con i soli file `lab/` di `cba68ad`. **Base coverage: stale at ec6999c** (nessun `git fetch`).
- Punti di approvazione, tutti **deciso da Claude, da rivedere**: aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0
  1.113.1.0`) non fatto (il compito lo vieta); telemetria non chiesta (`TELEMETRY: off` resta); `cross_project_learnings`
  lasciato vuoto (ricerca solo nel progetto: 0 risultati); nessun piano (nessun candidato in `docs/designs/`); Fix-First:
  raccomandazione per R1 scritta sotto, non applicata (il compito vieta di modificare i file).
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists`: "Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting.", `REVIEW_MODE: multi-agent (--all-specialists)`, `edgeCaseAuditMode: subagent`,
  DIFF_LINES 9. `gstack-diff-scope`: solo `SCOPE_DOCS=true`; `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`:
  0 revisioni.
- **Limite dello strumento:** lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching deferred tools
  found") e `claude -p` risponde "Claude Code isn't signed in inside this container". I 10 specialisti e l'edge-case
  audit sono applicati **dentro questa istanza**, uno per uno: per la skill è copertura mancante (`completed: false`).
  Codex non installato (`command -v codex` vuoto; con `GSTACK_OFFLINE` la sonda dice `CODEX_MODE: offline`): "Codex
  passes skipped (GSTACK_OFFLINE); outside coverage unavailable."
- `gstack-review-log --start review`: `f16c618e-0c5d-4706-abea-16105ef8d116`; `--start edge-case-audit`:
  `9704c5a2-3d84-4858-aa59-e2ab751c97de`. `gstack-contributor-mode`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
  `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`. `gstack-review-bots`: skip (gh non collegato).
  `gstack-banned-terms`: none. `gstack-review-read`: `NO_REVIEWS`. `gstack-next-version`: offline (riga saltata).
  `slop:diff`: non c'è. Ricerca web: non servita.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

```
Scope Check: CLEAN
Intent: prepara.sh cancella solo scaricamenti di questo script (R1 del giro 10); frasi "avvisi di Verilator" (nota del giro 10)
Delivered: le due cose
Plan items: n/a (nessun piano)
Diff read: full (3 file, 3 hunk)
Undeclared behavior changes: uno scaricamento interrotto fra `git init` e `git remote add` ora fa uscire con 2 (prima
  si rifaceva): il messaggio del commit non lo dice (vedi nota N1)
```

## Step 2-3.6. Checklist, diff e scansioni

PR type: mixed (scripts/tooling + un `.md` sotto `lab/`).

`GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=3` → Gate edits: none detected (0 listed,
0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none). Shell Injection: `$d` e `$u`
sono nomi e indirizzi fissi dello script; nessun rilievo. Completeness Gaps: R1. Distribution & CI/CD, Repo
Conventions: nessun rilievo (bash come gli altri script; nessuna CI). `Not applicable (PR type: mixed): SQL & Data
Safety, Race Conditions, LLM Output Trust Boundary, Enum Completeness, Async/Sync, Column/Field Names, LLM Prompt,
Time Window, Timing-Dependent Tests, Keyboard-Count, Type Coercion, View/Frontend`.

## Step 4. Passata critica (core)

Controlli prima di "pulito": nessun valore sentinella; con `set -e` il `$(git config --get ...)` dentro `[ ]` che
fallisce (chiave assente, uscita 1) non fa uscire lo script, si arriva al messaggio e all'uscita 2 (provato: `qa/002`);
nessuna variabile globale nuova; la guardia è più stretta di `ec6999c` (giusto), ma resta un caso cancellato: R1.

- **R1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/prepara.sh:23`** (also: `prepara.sh:22`) — il
  commento di r. 16-17 dice "si cancella solo uno scaricamento interrotto di questo script ... qualsiasi altra cosa non
  si tocca", ma la regola "git lo legge, nessun HEAD, origine = `$u`" non distingue uno scaricamento interrotto da un
  repo che ha la stessa origine e un HEAD senza commit, con file dell'utente dentro. Quella cartella viene cancellata.
  ```
  22    [ "$(git -C "$d" config --get remote.origin.url)" = "$u" ] || { echo "$d non viene da $u: non lo tocco"; exit 2; }
  23    rm -rf -- "$d"
  ```
  - Prova 1 (`qa/010`): `W/ex` = scaricamento completo dello script; l'utente fa `git checkout --orphan mio` e scrive
    `mio.txt`; `bash prepara.sh W` → uscita 0, `mio.txt` **assente**, `ex` riscaricato a `e2c9b49`.
  - Prova 2 (`qa/008`, replay identico `qa/009`): `git init W/ex; git remote add origin <indirizzo di ex>;
    echo "lavoro mio" > W/ex/mio.txt` → uscita 0, `mio.txt` **assente**.
  - Rimedio provato su una copia (`/tmp/gp11/S2/prepara.sh`, non nel repo): un segno che lo script mette subito dopo
    `git init` e toglie dopo il `checkout`, e si cancella solo se il segno c'è:
    ```
    git init -q "$d"; : > "$d/.git/prepara-in-corso"; git -C "$d" remote add origin "$u"   # r. 25
    [ -f "$d/.git/prepara-in-corso" ] || { echo "$d non è uno scaricamento in corso di questo script: non lo tocco"; exit 2; }   # dopo r. 22
    rm -f -- "$d/.git/prepara-in-corso"   # dopo il checkout, r. 28
    ```
    Risultati: pronta → 0; repo utente senza commit → 2, file resta; stessa origine con file → 2, file resta; ramo
    orfano con file → 2, file resta; senza `.git` → 2; interrotto dopo `remote add` e dopo `fetch` (col segno) → 0,
    rifatto; da zero → 0, segno tolto alla fine. Uno scaricamento interrotto lasciato da una versione vecchia dello
    script (senza segno) darebbe uscita 2: si cancella a mano.
  - Sideways sweep: l'unico altro `rm -rf` dei tre script è `esegui.sh:29` (`rm -rf obj_ex`, nome fisso prodotto dallo
    script): nessun problema.
  - Per gstack è CRITICAL (perdita di dati, regola "forced-CRITICAL"; `gstack-review-precision gate`: "1 issues (1
    critical, 0 informational) ... blocking: yes"). **Voto per il progetto: BASSO**: serve, nella cartella di lavoro
    della prova, una cartella con uno dei 5 nomi che ha come origine proprio l'indirizzo che usa lo script, nessun
    commit sotto HEAD (repo creato a mano, o ramo orfano dentro lo scaricamento) e file dell'utente dentro. Oggi una
    cartella così non esiste dove lo script si usa, e il caso è più stretto del R1 del giro 10 (anch'esso BASSO).

Note senza voto (non sono errori con un danno):
- **N1.** Uno scaricamento interrotto fra `git init` e `git remote add` (r. 25, pochi millisecondi) ora fa uscire con 2 e
  il messaggio "ex non viene da ...: non lo tocco" (`qa/006`); con lo script di `ec6999c` si rifaceva (`qa/011`, uscita
  0). Nessun dato perso: la cartella va tolta a mano. Accettare anche un'origine vuota riaprirebbe il R1 del giro 10
  (repo dell'utente senza commit e senza origine, `qa/012`): è una scelta, non un errore. Il rimedio a segno sopra ha
  lo stesso limite (finestra fra `git init` e la scrittura del segno).
- **N2.** `esegui.sh:35` chiama "avvisi" sia `execvp(z3)` sia "SAT solver": nel registro la riga `execvp(z3)` non ha
  `%Warning` (è un messaggio di `VlRProcess`), mentre le righe `%Warning` sono due ("z3 --in failed" e "SAT solver").
  Sono tutte di Verilator e il `grep` di r. 38 le mostra; il senso è giusto.
- **N3.** `git config --get` legge anche la configurazione globale e di sistema dell'utente: un `remote.origin.url`
  messo lì (nessuno lo fa) cambierebbe il confronto. Non provato con un danno; solo da sapere.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 2 findings (1 critical, 1 informational) from 10 specialists
[CRITICAL] (confidence: 10/10, specialist: state-machines + security) lab/rtl-fpga/mercato/uvm/prepara.sh:23 — è R1
  MULTI-SPECIALIST CONFIRMED (state-machines + security)
[INFORMATIONAL] (confidence: 7/10, specialist: testing) lab/rtl-fpga/mercato/uvm/prepara.sh:18 — nessuna prova
  scritta nel repo per gli stati della cartella di destinazione (stessa causa di R1)
PR Quality Score: 7.5/10
Simplification: lean already — nothing to cut.
```
- state-machines (stato della cartella `ex` × `prendi` di `cba68ad`):

  | stato della cartella | atteso | ottenuto | prova |
  |---|---|---|---|
  | pronta (HEAD c'è) | salta | salta, uscita 0 | `qa/001` |
  | repo dell'utente senza commit, senza origine, con un file | non toccare | uscita 2, file resta | `qa/002`, `qa/012` |
  | repo dell'utente senza commit, altra origine, con un file | non toccare | uscita 2, file resta | `qa/003` |
  | interrotto dopo `remote add` (con `insteadOf`) | rifà | rifà, uscita 0, HEAD `e2c9b49` | `qa/004` |
  | interrotto dopo `fetch` | rifà | rifà, uscita 0 | `qa/005` |
  | interrotto fra `init` e `remote add` | rifà (commento r. 15) | uscita 2, nulla perso (N1) | `qa/006`; vecchio: `qa/011` |
  | senza `.git`, con un file | non toccare | uscita 2, file resta | `qa/007` |
  | repo dell'utente senza commit, **stessa origine**, con un file | non toccare | **cancellata**, uscita 0 | `qa/008-009` (R1) |
  | scaricamento portato su **ramo orfano**, con un file | non toccare | **cancellata**, uscita 0 | `qa/010` (R1) |
- security: stessa causa (R1). data-migration, api-contract, design, performance, maintainability, simplification,
  cross-cutting: NO FINDINGS.

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / cba68ad (script copiati, `cmp` uguali) |
| Caller / authority / depth | review; scrittura solo in `/tmp/gp11`; smoke 5 min / 12 prove |
| Surfaces / scope | CLI: `prepara.sh` (cambiato); `esegui.sh` solo commento (non rieseguito) |
| Runtime / native tools | bash, git 2.43.0; eseguibile dell'esempio già compilato con Verilator 5.054 |
| Fixture ownership / destinations | `/tmp/gp11/{W,S,S2,mirror,gitconfig}`; rete bloccata |
| Probe budget / stop reason | 300 s; 12 catture; fermato al limite delle 12 prove, contratti coperti |

| Contratto | Prova / cattura | Atteso → ottenuto | Esito |
|---|---|---|---|
| tutto pronto si salta | `qa/001` | uscita 0 → uguale | pass |
| R1 giro 10: repo utente senza commit non si tocca | `qa/002` (superata da `qa/012`) | uscita 2, file resta → uguale | pass |
| repo utente con altra origine non si tocca | `qa/003` | uscita 2, file resta → uguale | pass |
| interrotto dopo `remote add` si rifà (insteadOf) | `qa/004` | uscita 0 → uguale | pass |
| interrotto dopo `fetch` si rifà | `qa/005` | uscita 0 → uguale | pass |
| finestra `init`→`remote add` | `qa/006`, confronto `qa/011` | uscita 2 (scelta) → uguale | pass (N1) |
| senza `.git` non si tocca | `qa/007` | uscita 2 → uguale | pass |
| stessa origine, file dell'utente, nessun commit: non si tocca (commento r. 16-17) | `qa/008`, replay `qa/009` | resta → cancellato | **fail (R1)** |
| ramo orfano dentro lo scaricamento: non si tocca | `qa/010` | resta → cancellato | **fail (R1)** |
| rimedio R1 | fuori dal registratore, `/tmp/gp11/S2` | 0/2/2/2/2/0/0/0 → uguale | pass |
| frase "solo avvisi di Verilator" | fuori dal registratore, `/tmp/gp11/noz3.log` | 0 errori UVM, solo righe di Verilator → uguale | pass |

Checkpoint: [checkpoint 002](/tmp/gp11/qa/exploration-002.json), [checkpoint 003](/tmp/gp11/qa/exploration-003.json),
[checkpoint 004](/tmp/gp11/qa/exploration-004.json), [checkpoint 005](/tmp/gp11/qa/exploration-005.json),
[checkpoint 006](/tmp/gp11/qa/exploration-006.json), [checkpoint 007](/tmp/gp11/qa/exploration-007.json),
[checkpoint 008](/tmp/gp11/qa/exploration-008.json), [checkpoint 009](/tmp/gp11/qa/exploration-009.json),
[checkpoint 010](/tmp/gp11/qa/exploration-010.json), [checkpoint 011](/tmp/gp11/qa/exploration-011.json),
[checkpoint 012](/tmp/gp11/qa/exploration-012.json) (fuori dal repo). `gstack-qa-evidence materialize`: verdetto
**fail** (per R1). Limiti: solo il repo `ex` (mirror locale); il banco di prova `caso.sh` è stato ampliato dopo
`qa/008` (casi "orfano" e segno), per questo `qa/002` è stata rifatta come `qa/012`. Lasciati in `/tmp/gp11`: copie,
mirror, registri.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline, perché manca lo strumento Agent; la skill chiede un subagente: copertura mancante):
- `rm -rf` su una cartella con la stessa origine, senza commit sotto HEAD, con file dell'utente → R1 (FIXABLE;
  Severity: Low per il progetto; Blocks: no).
- Interruzione fra `git init` e `git remote add` → uscita 2 invece di rifare (N1; INVESTIGATE; Severity: Low; Blocks: no).
- `.git` o `ex` come collegamento simbolico: `rm -rf -- "$d"` toglie il collegamento, non segue la destinazione (non è
  un rilievo).
- Recommendation: Fix `prepara.sh:23` with the marker file because è l'unico punto dove lo script può ancora cancellare
  file che non ha creato (stessa origine senza commit, o ramo orfano).

Codex: offline/non installato → "Codex passes skipped (GSTACK_OFFLINE); outside coverage unavailable."

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 9 lines):
  High confidence (found by multiple sources): R1 (core + state-machines + security + edge-case)
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (inline)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- R1: ASK (perdita di dati). Raccomandazione: il segno `.git/prepara-in-corso` sopra, provato su copia.
  **Deciso da Claude, da rivedere**; non applicata.

## Riepilogo

Pre-Landing Review: 1 issues (1 critical, 0 informational) — INCOMPLETE per la skill (specialisti ed edge-case audit
non in istanze separate, Codex assente).
`[CRITICAL] (9/10) lab/rtl-fpga/mercato/uvm/prepara.sh:23 - rm -rf anche su una cartella con la stessa origine e senza commit sotto HEAD, con file dell'utente`
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| Rilievo | gstack | Voto per il progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO (serve una cartella con uno dei 5 nomi, origine uguale a quella dello script, nessun commit sotto HEAD e file dell'utente; oggi non ce ne sono) | catture `qa/008`, `qa/009`, `qa/010`; rimedio provato su `/tmp/gp11/S2` |

Controllate e giuste: la correzione del R1 del giro 10 (repo dell'utente senza commit, senza origine o con altra
origine: uscita 2 e nulla toccato), la ripresa degli scaricamenti interrotti dopo `remote add` e dopo `fetch` anche con
`insteadOf`, uno scaricamento da zero, la frase "solo avvisi di Verilator" in `esegui.sh` e `RISULTATI-UVM.md`.

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1** → **PULITO** (0 critici e 0 alti provati).

## Step 5.8. Record

`gstack-review-log` (in `GSTACK_HOME=/tmp/gp11/gstate`): `edge-case-audit` con `status: issues_found`,
`source: in-host`, `outside_status: unavailable`, `completed: false`; `review` con `status: issues_found`, `critical: 1`,
`completed: false`, `cycles: 0`. `gstack-skill-end`: outcome success.

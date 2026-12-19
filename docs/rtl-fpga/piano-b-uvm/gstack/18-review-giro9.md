# review (full, --all-specialists), giro 9: commit 67c75ca (z3 per l'esempio Antmicro, controlli `-ef` e `:`, `prepara.sh` che riprende uno scaricamento interrotto), 19/12/2026

Bersaglio (fisso, nominato dal chiamante): `git show 67c75ca`, 8 file:
- `lab/rtl-fpga/mercato/uvm/esegui.sh` (+10 −6): r. 8, 11, 16 controllo `[ A -ef B ]` dopo `$(cd ... && pwd)`; r. 17
  stesso controllo dei caratteri anche per `FNX_VERILATOR_DIR`; r. 21 uscita 2 se manca `z3`; r. 36 `z3` nel PATH per
  l'esempio di Antmicro; r. 37-38 riassunto con le righe "SAT solver"/"execvp" e il numero di confronti;
- `lab/rtl-fpga/mercato/uvm/prepara.sh` (+4 −2): r. 10 controllo `-ef`; r. 15-17 una cartella è pronta solo se `HEAD`
  esiste, se no `rm -rf` e nuovo scaricamento;
- `lab/rtl-fpga/mercato/uvm/log/obj_ex_run.txt` (+1 riga: "confronti uguali dello scoreboard: 10");
- frasi cambiate in `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md`, `docs/rtl-fpga/mercato/MERCATO.md` (r. 215-216),
  `docs/rtl-fpga/PIANO-v4.md` (riga "U5c, parte 1", r. 478), `docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md`
  (sezione "Giro 8");
- `docs/rtl-fpga/piano-b-uvm/gstack/17-review-giro8.md` (nuovo): letto come rilievi precedenti, non rivisto riga per riga.

Letti per intero: `esegui.sh`, `prepara.sh`, `prova1.sh`, `RISULTATI-UVM.md` (parte alta e tabelle), `17-review-giro8.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €):** copia del banco in `/tmp/gp9/W` (`cp -a /home/claude/uvmprova`, tolte `obj_*`,
  `diag1`, `prova1.sh`; nella copia ho cambiato la prima riga degli script di `venvot/bin` perché puntassero alla copia e
  non all'originale). Script presi da `67c75ca` (`cmp` con `git show`: uguali). Verilator 5.054 di `ambiente.sh`, git
  2.43.0, bash, utente root.
- **Verificato:** `prepara.sh W` (cartella relativa) sulla copia, senza rete (`PIP_NO_INDEX=1`,
  `GIT_ALLOW_PROTOCOL=file`): uscita 0 in 3 s, `uart_abs.f` con 268 righe `/tmp/gp9/W/...`, 0 con `uvmprova`, uguale a
  quella originale a meno del percorso.
- **Verificato (corsa vera, 124 s):** `LOG=/tmp/gp9/logA bash esegui.sh W`: uscita 0; `versione.txt` = "Verilator 5.054
  2026-11-01 rev v5.054"; "Exiting due to 29 / 26 / 3 error(s)"; `obj_ex_run.txt` = UVM_ERROR 0, UVM_FATAL 0, uscita 0,
  **10 confronti**; i 5 riassunti uguali a quelli nel repo tolti percorso (nel repo è `/home/claude/uvmprova2`) e secondi
  (5 su 5). Memoria massima vista (campione ogni 5 s): 5124 MB su 16087 (32%).
- **Verificato (80 lanci dell'esempio, 8 alla volta):** con `z3` nel PATH 40 su 40 escono con 0 e hanno 10 confronti;
  senza `z3` 0 confronti in 40 su 40, fine a 95 ps, "UVM_INFO : 4", e 9 lanci su 40 escono con 141 (il registro del giro 8
  dice 11 su 40: è un caso, stessa cosa). Senza `z3` il registro ha le righe `execvp(z3)` e "Unable to communicate with SAT
  solver", che il nuovo riassunto riporta.
- **Verificato (casi limite con un `verilator` finto, catture `qa/001-009`):** tabella QA sotto.
- **Verificato:** il rimedio proposto per R1 su una copia (`/tmp/gp9/S3/prepara.sh`, non nel repo), catture `qa/006-008`.
- **NON verificato:** un Verilator più nuovo di 5.054 (non c'è; il suo risolutore predefinito potrebbe chiamarsi in
  altro modo); il tempo di 94 s scritto nel registro del giro 8 (io ho misurato 124 s sulla copia); altre shell che bash;
  `prepara.sh` con la rete vera (gli scaricamenti nelle prove vengono da un mirror locale di `ex` con `insteadOf`).
- Nulla scritto in `/home/claude/uvmprova` (`find -newer` vuoto) né nel repo, salvo questo file.

## Skill e modo

- gstack `review` 1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`, `references/specialist-dispatch.md`, `sections/plan-completion.md`,
  `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`,
  i file di `specialists/` usati, l'inizio di `greptile-triage.md`; da QA `sections/exploratory.md`, `sections/scope.md`,
  `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_ID: 514-1797681972-be709133`.
  La prima chiamata è partita senza `GSTACK_HOME` (ha scritto lo stato di sessione in `/root/.gstack`, fuori dal repo);
  gli altri strumenti girano con `GSTACK_HOME=/tmp/gp9/gstate` e `GSTACK_OFFLINE=1` su un clone in `/tmp/gp9/repo` con
  `67c75ca` estratto, base `f48feaa` (genitore). **Base coverage: stale at f48feaa** (nessun `git fetch`).
- Punti di approvazione, tutti **deciso da Claude, da rivedere**: aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0
  1.113.1.0`) non fatto (il compito lo vieta); domanda sulla telemetria non fatta (`TELEMETRY: off` resta, nessuna
  configurazione cambiata); `cross_project_learnings` lasciato vuoto (ricerca solo nel progetto: 0 risultati); nessun
  piano scelto (nessun candidato); Fix-First: raccomandazione "correggere R1", non applicata (il compito vieta di
  modificare i file).
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists`: "Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting.", `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`, DIFF_LINES 347.
  `gstack-diff-scope`: solo `SCOPE_DOCS=true`; `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni.
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching
  deferred tools found"). I 10 specialisti e l'edge-case audit sono applicati **dentro questa istanza**, uno per uno; per
  la skill è copertura mancante (`completed: false` nel record). Codex: `CODEX_MODE: not_installed`, nessuna voce esterna
  della skill. Il revisore esterno chiesto da `CLAUDE.md` lo lancia la sessione principale.
- `gstack-review-log --start review`: `ed744981-c086-4ce2-b134-980c116d7737`; `--start edge-case-audit`:
  `f458567c-5827-4cc4-99a2-07cfad1897f3`. `gstack-contributor-mode`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
  `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`. `gstack-review-bots`: skip (gh non collegato).
  `gstack-banned-terms`: none. `gstack-review-read`: `NO_REVIEWS`. Ricerca web: Aside assente, non servita.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `67c75ca` e i rilievi del giro 8 (M1, B1 del revisore esterno; R1, R2 di
`17-review-giro8.md`).

```
Scope Check: DRIFT DETECTED
Intent: z3 per l'esempio Antmicro; controlli -ef e ':' negli script; prepara.sh riprende uno scaricamento interrotto
Delivered: tutto questo, più i testi in RISULTATI-UVM, MERCATO §10, PIANO-v4 r. 478 e il registro
Plan items: n/a (nessun piano)
Diff read: full (8 file, 12 hunk)
Undeclared behavior changes: prepara.sh ora cancella (rm -rf) anche una cartella di destinazione che non è uno
  scaricamento (niente .git) e un checkout pronto che git non vuole leggere (proprietario diverso): il messaggio dice
  solo "riprende uno scaricamento interrotto" (R1)
```

## Step 2-3.6. Checklist, diff e scansioni

PR type: mixed (scripts/tooling + docs-only + un riassunto `.txt`).

`GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=8` → Gate edits: none (nessun test, CI o
soglia nel diff). Shell Injection: i percorsi usati senza virgolette (`$W`, `$(pwd)`, `FNX_VERILATOR_DIR`) passano tutti
dal controllo dei caratteri; `LOG` è sempre fra virgolette; nessun rilievo. Completeness Gaps: R1. Distribution & CI/CD,
Repo Conventions: nessun rilievo (bash come gli altri script; nessuna CI). `Not applicable (PR type: mixed): SQL & Data
Safety, Race Conditions, LLM Output Trust Boundary, Enum Completeness, Async/Sync, Column/Field Names, LLM Prompt,
Time Window, Timing-Dependent Tests, Keyboard-Count, Type Coercion, View/Frontend`.

## Step 4. Passata critica (core)

Controlli prima di "pulito": nessun valore sentinella; nessuna variabile globale cambiata oltre a `PATH` solo per il
comando di r. 36; ordine: i controlli che escono con 2 (r. 7-21) vengono tutti prima di `cd "$W"` e della prima
compilazione (provato, `qa/002`); guardie: r. 8, 11, 16 più strette (giusto), **r. 16-17 di `prepara.sh` più larga**
(prima `[ -d "$d/.git" ] && return 0`, ora ogni cartella che non supera `rev-parse` viene cancellata): R1.

- **R1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/prepara.sh:17`** — `prendi()` cancella con
  `rm -rf -- "$d"` ogni cartella di destinazione che non risulta un checkout pronto, non solo uno scaricamento
  interrotto:
  ```
  16    [ -d "$d/.git" ] && git -C "$d" rev-parse -q --verify HEAD >/dev/null && return 0
  17    rm -rf -- "$d"
  ```
  - cartella `ex` (o `ot`, `uvm12`, `uvmcore`, `uvmv`) **senza `.git`**, con un file dell'utente: cancellata, uscita 0
    (cattura `qa/003`, replay identico `qa/004`: "mio.txt" prima, poi "No such file or directory");
  - checkout **pronto** ma di un altro utente: git rifiuta ("detected dubious ownership", uscita 128), lo script lo
    cancella e lo scarica di nuovo (cattura `qa/005`: `segno.txt` sparito, proprietario da 65534 a 0); senza rete il
    checkout resta cancellato e lo script si ferma.
  - Rimedio provato su una copia (`/tmp/gp9/S3/prepara.sh`):
    ```
    if [ -d "$d/.git" ]; then
      git -C "$d" rev-parse -q --verify HEAD >/dev/null && return 0
      git -C "$d" rev-parse --git-dir >/dev/null || { echo "git non legge $d: non lo tocco"; exit 2; }
      rm -rf -- "$d"
    elif [ -e "$d" ]; then echo "$d esiste e non è uno scaricamento: non lo tocco"; exit 2; fi
    ```
    cartella senza `.git` → uscita 2 e `mio.txt` resta (`qa/006`); checkout di altro utente → uscita 2 e `segno.txt`
    resta (`qa/007`); scaricamento interrotto (solo `git init`) → si rifà, uscita 0, HEAD `e2c9b49` (`qa/008`). Anche il
    caso "fetch fatto, checkout no" si rifà con lo script del commit (provato senza cattura, uscita 0).
  - Sideways sweep: l'unico altro `rm -rf` dei tre script è `esegui.sh:29` (`rm -rf obj_ex`, nome fisso, cartella
    prodotta dallo script stesso): nessun problema. Cercate cartelle con quei 5 nomi in `/home/claude`, `/root`, `/tmp`,
    `/home/user`, nel repo e in `lab/rtl-fpga/mercato/uvm`: nessuna.
  - Per gstack è CRITICAL (perdita di dati, regola "forced-CRITICAL"). **Voto per il progetto: BASSO**: serve una cartella
    di lavoro che contenga già una cartella con uno di quei 5 nomi che non è uno scaricamento, oppure file di un altro
    utente; l'uso scritto è una cartella nuova fuori dal repo, e oggi nessuna cartella simile esiste dove lo script si usa.
    `gstack-review-precision gate`: "1 issues (1 critical, 0 informational) ... blocking: yes".

Note senza voto (non sono errori provati con un danno):
- `RISULTATI-UVM.md` r. 10 e il registro dicono che senza z3 `randomize()` "falliva in silenzio": in realtà il registro ha
  un `%Warning: Unable to communicate with SAT solver`; è "in silenzio" solo per UVM (UVM_ERROR 0, uscita 0). Il nuovo
  riassunto riporta quella riga, quindi il controllo ora la vede.
- "confronti uguali" conta le righe "are the same"; lo scoreboard dell'esempio la stampa anche quando il confronto fallisce
  (`sig_scoreboard.svh`: `uvm_info` dopo l'`assert ... else uvm_error`). Va bene solo insieme a UVM_ERROR 0, che il
  riassunto riporta accanto: oggi il numero è giusto.
- `esegui.sh:8` scrive "non trovata" anche quando la cartella c'è ma il controllo `-ef` fallisce (a-capo finale): solo il
  testo del messaggio.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 2 findings (1 critical, 1 informational) from 10 specialists
[CRITICAL] (confidence: 9/10, specialist: state-machines + security) lab/rtl-fpga/mercato/uvm/prepara.sh:17 — è R1
  MULTI-SPECIALIST CONFIRMED (state-machines + security)
[INFORMATIONAL] (confidence: 7/10, specialist: testing) lab/rtl-fpga/mercato/uvm/prepara.sh:16 — nessuna prova scritta nel
  repo per i casi "cartella senza .git" e "checkout di altro utente" (stessa causa di R1)
PR Quality Score: 7.5/10
Simplification: lean already — nothing to cut.
```
- state-machines (matrice dello stato di una cartella di destinazione × `prendi`):

  | stato della cartella | atteso | ottenuto con 67c75ca | prova |
  |---|---|---|---|
  | non c'è | scarica | scarica | `qa/008` (via rimedio), prove a/b |
  | solo `git init` (+ remote) | rifà | rifà, uscita 0 | prova a, `qa/008` |
  | fetch fatto, checkout no | rifà | rifà, uscita 0 | prova b |
  | pronta (HEAD c'è) | salta | salta, uscita 0 | prova c, `diff -r` uguale |
  | cartella senza `.git` | non toccare | **cancellata** | `qa/003-004` (R1) |
  | pronta, di altro utente | non toccare | **cancellata** | `qa/005` (R1) |
- security: stessa causa (R1). data-migration, api-contract, design, performance, maintainability, simplification:
  NO FINDINGS. cross-cutting: nessun rilievo in più (concorrenza di due corse sulla stessa cartella: preesistente, non
  toccata da questo commit).

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / 67c75ca (script copiati, `cmp` uguali) |
| Caller / authority / depth | review; scrittura solo in `/tmp/gp9`; smoke 5 min / 12 prove |
| Surfaces / scope | CLI: `esegui.sh`, `prepara.sh` |
| Runtime / native tools | bash, git 2.43.0, Verilator 5.054, `verilator` finto in `/tmp/gp9/finto/bin` |
| Fixture ownership / destinations | `/tmp/gp9/{W,P,S,S2,S3,mirror,t}`; rete bloccata (`GIT_ALLOW_PROTOCOL=file`, `PIP_NO_INDEX=1`) |
| Probe budget / stop reason | 300 s; 9 catture; fermato con 251 s rimasti: contratti coperti |

| Contratto | Prova / cattura | Atteso → ottenuto | Esito |
|---|---|---|---|
| uso normale (finto) | `qa/001` | 6 chiamate, uscita 0 → uguale | pass |
| z3 manca → uscita 2 prima di compilare (PIANO r. 478) | `qa/002` (copia con percorso di z3 inesistente) | uscita 2, 0 chiamate → uguale | pass |
| a-capo finale, `LOG=-`, `dp:x`, cartella con `/` finale, link simbolico, percorsi relativi | prove senza cattura | 2/2/2/0/0/0 → uguale | pass |
| `prepara.sh -` e a-capo finale | prove senza cattura | uscita 2 (1 se `OLDPWD` manca), nessuno scaricamento | pass |
| scaricamento interrotto si rifà (B1 del giro 8) | prove a, b | rifatto, uscita 0 → uguale | pass |
| una cartella che non è uno scaricamento non si cancella | `qa/003`, replay `qa/004` | resta → cancellata | **fail (R1)** |
| un checkout pronto non si cancella | `qa/005` | resta → cancellato | **fail (R1)** |
| rimedio R1 | `qa/006-008` | 2 / 2 / 0 → uguale | pass |
| corsa vera e 80 lanci (riassunti uguali, 10 confronti) | `qa/009` (legge i file della corsa) | 5 uguali, 40/40 con 10 → uguale | pass |

Checkpoint: [checkpoint 002](/tmp/gp9/qa/exploration-002.json) ... [checkpoint 009](/tmp/gp9/qa/exploration-009.json)
(fuori dal repo, in `/tmp/gp9/qa`). Limite: la corsa vera e gli 80 lanci sono fuori dal registratore; `qa/009` legge i loro
file. Verdetto del registratore: fail (per R1). Lasciati in `/tmp/gp9`: copie, cartelle vuote `-`, `W\n`, `dp:x`.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline, perché manca lo strumento Agent; la skill chiede un subagente: copertura mancante):
- `rm -rf` su cartelle che non sono scaricamenti o che git non legge → R1 (FIXABLE; Severity: Low per il progetto,
  Blocks: no).
- `z3` presente ma che non parte, o `VERILATOR_SOLVER` già impostato da chi lancia: il riassunto mostrerebbe la riga
  "SAT solver" e 0 confronti; nessuna perdita, nessun numero falso. Non è un rilievo.
- Recommendation: correggere `prepara.sh:17` because è l'unico punto dove lo script può cancellare dati che non ha creato.

Codex: `CODEX_MODE: not_installed` → "Codex not installed; outside coverage unavailable."

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 347 lines):
  High confidence (found by multiple sources): R1 (core + state-machines + security + edge-case)
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (inline)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- R1: ASK (perdita di dati). Raccomandazione: il rimedio sopra (5 righe), provato in `qa/006-008`. **Deciso da Claude, da
  rivedere**; non applicato.

## Riepilogo

Pre-Landing Review: 1 issues (1 critical, 0 informational)
`[CRITICAL] (9/10) lab/rtl-fpga/mercato/uvm/prepara.sh:17 - rm -rf anche su cartelle che non sono scaricamenti e su checkout che git non legge`
Gate edits: none: nessun test, CI o soglia nel diff (GATE_SUMMARY listed=0).

| Rilievo | gstack | Voto per il progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO (serve una cartella con quel nome che non è uno scaricamento, o di un altro utente; oggi non ce ne sono) | catture `qa/003`, `qa/004`, `qa/005`; rimedio `qa/006-008` |

Controllate e giuste: i 10 confronti con z3 (40 su 40), i 141 senza z3 (9 su 40), "fine a 95, 4 UVM_INFO", i conteggi
29/26/3/33 che non cambiano, i 5 riassunti uguali, l'uscita 2 se manca z3 prima di compilare, i controlli `-ef` e `:`,
la ripresa dello scaricamento interrotto, le frasi di RISULTATI-UVM, MERCATO r. 215-216, PIANO-v4 r. 478 e del registro.

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1** → **PULITO** (0 critici e 0 alti provati).
Per la skill la revisione è **incompleta**: specialisti ed edge-case audit non in istanze separate, Codex assente.

## Step 5.8. Record

`gstack-review-log` (in `GSTACK_HOME=/tmp/gp9/gstate`): `edge-case-audit` con `status: issues_found`,
`source: in-host`, `outside_status: unavailable`, `completed: false`; `review` con `status: issues_found`, `critical: 1`,
`completed: false`. `gstack-skill-end`: outcome success.

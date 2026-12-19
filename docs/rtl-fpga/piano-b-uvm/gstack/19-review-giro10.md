# review (full, --all-specialists), giro 10: commit ec6999c, parte `lab/` (riassunto con confronti diversi, `prepara.sh` che non cancella cartelle che non sono scaricamenti, frasi su z3), 19/12/2026

Bersaglio (fisso, nominato dal chiamante): `git show ec6999c -- lab/`, 4 file:
- `lab/rtl-fpga/mercato/uvm/esegui.sh` (+5 −3): r. 8 messaggio "non trovata o non utilizzabile"; r. 35-36 commento su
  z3; r. 39-40 il riassunto scrive "confronti dello scoreboard: N, diversi: D";
- `lab/rtl-fpga/mercato/uvm/prepara.sh` (+6 −2): r. 16-21, `prendi()` cancella solo una cartella che git legge e che
  non ha HEAD; esce con 2 se git non la legge o se la cartella c'è senza `.git`;
- `lab/rtl-fpga/mercato/uvm/log/obj_ex_run.txt` (1 riga: "confronti dello scoreboard: 10, diversi: 0");
- `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md` (r. 11 e r. 70).

Letti per intero: `esegui.sh`, `prepara.sh`, `prova1.sh`; `RISULTATI-UVM.md` (parte alta, tabella, r. 92-94);
`ex/sig_scoreboard.svh` dell'esempio Antmicro; rilievi precedenti: `18-review-giro9.md` e la sezione "Giro 9" di
`revisore-esterno.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €):** copia del banco in `/tmp/gp10/W` (`cp -a /home/claude/uvmprova`, tolte `obj_*`,
  `diag1`, `prova1.sh`; prima riga degli script di `venvot/bin` cambiata perché puntino alla copia). Script presi da
  `ec6999c` (`cmp` con i file del repo: uguali). Verilator 5.054 di `ambiente.sh`, git 2.43.0, bash, utente root.
- **Verificato:** `prepara.sh /tmp/gp10/W` senza rete (`PIP_NO_INDEX=1`, `GIT_ALLOW_PROTOCOL=file`): uscita 0 in 1 s,
  `uart_abs.f` di 268 righe tutte `/tmp/gp10/W/...`, uguale all'originale a meno del percorso.
- **Verificato (corsa vera, 189 s):** `LOG=/tmp/gp10/logA bash esegui.sh /tmp/gp10/W`: uscita 0; `versione.txt` =
  "Verilator 5.054 2026-11-01 rev v5.054"; "Exiting due to 29 / 26 / 3 error(s)"; `obj_ex_run.txt` = UVM_ERROR 0,
  UVM_FATAL 0, uscita 0, "confronti dello scoreboard: 10, diversi: 0", **uguale riga per riga a quello del commit**;
  `obj_core`, `obj_12a`, `obj_12b`, `obj_v1` uguali a quelli del repo tolti percorso e secondi (4 su 4). Memoria usata
  massima (campione ogni 5 s, tutta la macchina): 9679 MB su 16087 (60%).
- **Verificato (correzione M1 del giro 9):** copia `/tmp/gp10/W2` con il confronto dello scoreboard rotto a mano
  (`==` → `!=` in `sig_scoreboard.svh`, r. 24), corsa intera (104 s, uscita 0): il nuovo riassunto scrive
  `UVM_ERROR : 10` e "confronti dello scoreboard: 10, diversi: 10". Il vecchio riassunto avrebbe scritto "10 uguali".
- **Verificato (frase su z3):** 3 lanci dell'esempio senza z3 nel PATH: uscita 0, UVM_ERROR 0, 0 confronti; il
  registro ha `execvp(z3)` e **due** righe `%Warning` (comando `z3 --in` fallito, "Unable to communicate with SAT
  solver"). "Senza errori UVM" è giusto.
- **Verificato (`prepara.sh`, catture `qa/001-008` e prove a mano):** tabella degli stati sotto; rimedio del rilievo R1
  provato su una copia (`/tmp/gp10/S2/prepara.sh`, non nel repo).
- **NON verificato:** un Verilator più nuovo di 5.054 (non c'è); `prepara.sh` con la rete vera (gli scaricamenti delle
  prove vengono da un mirror locale di `ex` con `insteadOf`); altre shell che bash; il caso "interrotto fra `git init`
  e `git remote add`" (finestra di pochi millisecondi).
- Nulla scritto in `/home/claude/uvmprova` (`find -newer` vuoto). Nel repo: solo questo file. Al primo comando della
  corsa vera un `cd` finito in un sottoprocesso ha creato due file miei nella radice del repo (`mem.pid`, `runA.out`,
  contenuto: un numero di processo e un errore "No such file"); li ho cancellati subito, `git status` è tornato pulito.

## Skill e modo

- gstack `review` 1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`, `references/specialist-dispatch.md`, `sections/plan-completion.md`,
  `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`,
  l'inizio di `greptile-triage.md`, le liste di `specialists/`; da QA `sections/exploratory.md`, `sections/scope.md`,
  `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_ID: 514-1797682786-b6f3235d`.
  Gli altri strumenti girano con `GSTACK_HOME=/tmp/gp10/gstate` e `GSTACK_OFFLINE=1` su un clone in `/tmp/gp10/repo`:
  `67c75ca` (genitore) più un commit con i soli file `lab/` di `ec6999c`. **Base coverage: stale at 67c75ca** (nessun
  `git fetch`).
- Punti di approvazione, tutti **deciso da Claude, da rivedere**: aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0
  1.113.1.0`) non fatto (il compito lo vieta); domanda sulla telemetria non fatta (`TELEMETRY: off` resta);
  `cross_project_learnings` lasciato vuoto (ricerca solo nel progetto: 0 risultati); nessun piano scelto (nessun
  candidato); Fix-First: raccomandazione "correggere R1", non applicata (il compito vieta di modificare i file).
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists`: "Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting.", `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`, DIFF_LINES 22.
  `gstack-diff-scope`: solo `SCOPE_DOCS=true`; `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni.
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching
  deferred tools found") e `claude -p` risponde "Claude Code isn't signed in inside this container". I 10 specialisti e
  l'edge-case audit sono applicati **dentro questa istanza**, uno per uno; per la skill è copertura mancante
  (`completed: false` nel record). Codex: non installato (`command -v codex` vuoto; con `GSTACK_OFFLINE` la sonda dice
  `CODEX_MODE: offline`): "Codex not installed; outside coverage unavailable."
- `gstack-review-log --start review`: `43a7931c-db28-4b0f-9a15-db6fbd568acf`; `--start edge-case-audit`:
  `1bc8e23d-0c51-427e-93ee-e7ad969e6e63`. `gstack-contributor-mode`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
  `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`. `gstack-review-bots`: skip (gh non collegato).
  `gstack-banned-terms`: none. `gstack-review-read`: `NO_REVIEWS`. Ricerca web: Aside assente, non servita.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `ec6999c` e i rilievi del giro 9 (M1, B1 del revisore esterno; R1 e note di
`18-review-giro9.md`).

```
Scope Check: CLEAN
Intent: riassunto con confronti diversi (M1), prepara.sh non cancella cartelle che non sono scaricamenti (R1), frasi su z3 (B1)
Delivered: le tre cose, più il messaggio "non trovata o non utilizzabile" (nota del giro 9)
Plan items: n/a (nessun piano)
Diff read: full (4 file, 6 hunk)
Undeclared behavior changes: prepara.sh ora esce con 2 (prima cancellava e riscaricava) quando trova una cartella con
  uno dei 5 nomi senza .git o che git non legge: è la correzione dichiarata (R1 del giro 9), non un cambio nascosto
```

## Step 2-3.6. Checklist, diff e scansioni

PR type: mixed (scripts/tooling + docs-only + un riassunto `.txt`).

`GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=4` → Gate edits: none (nessun test, CI o
soglia nel diff). Shell Injection: `$d` e `$u` in `prendi()` sono nomi e indirizzi fissi dello script; `D` in
`esegui.sh:40` viene da `grep -c`; nessun rilievo. Completeness Gaps: R1. Distribution & CI/CD, Repo Conventions:
nessun rilievo (bash come gli altri script; nessuna CI). `Not applicable (PR type: mixed): SQL & Data Safety, Race
Conditions, LLM Output Trust Boundary, Enum Completeness, Async/Sync, Column/Field Names, LLM Prompt, Time Window,
Timing-Dependent Tests, Keyboard-Count, Type Coercion, View/Frontend`.

## Step 4. Passata critica (core)

Controlli prima di "pulito": nessun valore sentinella; nessuna variabile globale nuova (`D` in `esegui.sh` non è usata
altrove: `DIAG` è un altro nome); ordine: con `set -e` in `prepara.sh` le righe 18 e 19 sono in liste `&&`/`||`, quindi
un `git` che fallisce non fa uscire lo script (provato: `qa/004-007`); guardie: `prepara.sh` r. 17-21 più stretta di
`67c75ca` (giusto), ma resta un caso cancellato: R1.

- **R1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/prepara.sh:20`** — `prendi()` cancella con
  `rm -rf -- "$d"` anche un **repo git dell'utente senza commit** che ha uno dei 5 nomi (`ot`, `uvm12`, `uvmcore`,
  `uvmv`, `ex`), con i suoi file non salvati. Il commento di r. 16 dice "qualsiasi altra cosa non si tocca", ma la regola
  "git lo legge ma senza HEAD" non distingue un repo appena creato dall'utente da uno scaricamento interrotto.
  ```
  18      git -C "$d" rev-parse -q --verify HEAD >/dev/null && return 0
  19      git -C "$d" rev-parse --git-dir >/dev/null || { echo "git non legge $d: non lo tocco"; exit 2; }
  20      rm -rf -- "$d"
  ```
  - Prova: `git init -q P/ex && echo "lavoro mio" > P/ex/mio.txt`, poi `prepara.sh /tmp/gp10/P` (rete bloccata, `ex`
    dal mirror): uscita 0, `ls P/ex/mio.txt` → "No such file or directory", `ex` riscaricato a `e2c9b49` (cattura
    `qa/002`, replay identico `qa/003`).
  - Rimedio provato su una copia (`/tmp/gp10/S2/prepara.sh`), una riga dopo la r. 19:
    ```
    [ "$(git -C "$d" config --get remote.origin.url)" = "$u" ] || { echo "$d non viene da $u: non lo tocco"; exit 2; }
    ```
    (uno scaricamento interrotto di `prendi()` ha sempre `origin` = `$u` subito dopo `git init`). Risultati: repo
    dell'utente senza commit → uscita 2, `mio.txt` resta; interrotto dopo `git init` + `remote add` → rifatto, uscita 0,
    HEAD `e2c9b49`; interrotto dopo il `fetch` → rifatto, uscita 0; tutto pronto → uscita 0; senza `.git` → uscita 2;
    altro utente → uscita 2. Attenzione: va letto `config --get remote.origin.url`, non `remote get-url`, che applica
    `insteadOf` (provato: con `remote get-url` il caso interrotto esce con 2).
  - Sideways sweep: l'unico altro `rm -rf` dei tre script è `esegui.sh:29` (`rm -rf obj_ex`, nome fisso prodotto dallo
    script): nessun problema.
  - Per gstack è CRITICAL (perdita di dati, regola "forced-CRITICAL"; `gstack-review-precision gate`: "1 issues (1
    critical, 0 informational) ... blocking: yes"). **Voto per il progetto: BASSO**: serve, nella cartella di lavoro,
    un repo git **senza nessun commit** con uno di quei 5 nomi e file dentro; l'uso scritto è una cartella nuova fuori
    dal repo e oggi una cartella così non esiste dove lo script si usa (stesso ragionamento del R1 del giro 9, caso più
    stretto).

Note senza voto (non sono errori provati con un danno):
- `RISULTATI-UVM.md` r. 11 e `esegui.sh` r. 35 dicono "solo un avviso di Verilator": nel registro senza z3 le righe
  `%Warning` sono due (comando `z3 --in` fallito e "Unable to communicate with SAT solver"), per lo stesso fatto. Il
  senso ("nessun errore UVM, solo avvisi di Verilator") è giusto.
- Una cartella con uno dei 5 nomi che è un repo git **con** un commit qualsiasi (altro repo o altro commit) viene presa
  per pronta (uscita 0, provato): il banco userebbe quei file. Il comportamento c'era già prima di `ec6999c` e non lo
  tocca questo commit.
- `log/` nel repo non ha `versione.txt`, che `esegui.sh` scrive in `LOG` (r. 28): i riassunti salvati non portano con
  sé la versione di Verilator. Anche questo è precedente a `ec6999c` e fuori dal diff.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 2 findings (1 critical, 1 informational) from 10 specialists
[CRITICAL] (confidence: 9/10, specialist: state-machines + security) lab/rtl-fpga/mercato/uvm/prepara.sh:20 — è R1
  MULTI-SPECIALIST CONFIRMED (state-machines + security)
[INFORMATIONAL] (confidence: 7/10, specialist: testing) lab/rtl-fpga/mercato/uvm/prepara.sh:17 — nessuna prova scritta nel
  repo per gli stati della cartella di destinazione (stessa causa di R1)
PR Quality Score: 7.5/10
Simplification: lean already — nothing to cut.
```
- state-machines (stato della cartella di destinazione × `prendi` di `ec6999c`):

  | stato della cartella | atteso | ottenuto | prova |
  |---|---|---|---|
  | pronta (HEAD c'è) | salta | salta, uscita 0 | `qa/001` |
  | solo `git init` + remote (interrotto) | rifà | rifà, uscita 0, HEAD `e2c9b49`, contenuto uguale | `qa/006` |
  | fetch fatto, checkout no | rifà | rifà, uscita 0 | prova a mano |
  | senza `.git`, con un file | non toccare | uscita 2, file resta | `qa/004` |
  | pronta, di altro utente | non toccare | uscita 2, file resta | `qa/005` |
  | `.git` vuota (rotta), con un file | non toccare | uscita 2, file resta | `qa/007` |
  | repo dell'utente senza commit, con un file | non toccare | **cancellata**, uscita 0 | `qa/002-003` (R1) |
  | repo dell'utente con un commit | non toccare | non toccata, presa per pronta | prova a mano (nota) |
- security: stessa causa (R1). data-migration, api-contract, design, performance, maintainability, simplification:
  NO FINDINGS. cross-cutting: nessun rilievo in più (due `prepara.sh` insieme sulla stessa cartella: non è un uso
  scritto e il caso non nasce in questo commit).

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / ec6999c (script copiati, `cmp` uguali) |
| Caller / authority / depth | review; scrittura solo in `/tmp/gp10`; smoke 5 min / 12 prove |
| Surfaces / scope | CLI: `esegui.sh`, `prepara.sh` |
| Runtime / native tools | bash, git 2.43.0, Verilator 5.054 |
| Fixture ownership / destinations | `/tmp/gp10/{W,W2,P,S,S2,mirror}`; rete bloccata (`GIT_ALLOW_PROTOCOL=file`, `PIP_NO_INDEX=1`) |
| Probe budget / stop reason | 300 s; 8 catture; fermato prima della scadenza: contratti coperti |

| Contratto | Prova / cattura | Atteso → ottenuto | Esito |
|---|---|---|---|
| tutto pronto si salta | `qa/001` | uscita 0 → uguale | pass |
| un repo dell'utente senza commit non si tocca (commento r. 16) | `qa/002`, replay `qa/003` | resta → cancellato | **fail (R1)** |
| cartella senza `.git` non si tocca (R1 giro 9) | `qa/004` | uscita 2, file resta → uguale | pass |
| checkout di altro utente non si tocca (R1 giro 9) | `qa/005` | uscita 2, file resta → uguale | pass |
| scaricamento interrotto si rifà | `qa/006` | uscita 0, `e2c9b49` → uguale | pass |
| `.git` rotta non si tocca | `qa/007` | uscita 2, file resta → uguale | pass |
| `esegui.sh` cartella che non c'è (r. 8) | `qa/008` | uscita 2, "non trovata o non utilizzabile" → uguale | pass |
| corsa vera (riassunti uguali, "10, diversi: 0") | fuori dal registratore | uguale → uguale | pass |
| scoreboard rotto → "diversi: 10" (M1 giro 9) | fuori dal registratore | 10 / 10 → uguale | pass |
| rimedio R1 | fuori dal registratore, `/tmp/gp10/S2` | 2 / 0 / 0 / 0 / 2 / 2 → uguale | pass |

Checkpoint: [checkpoint 002](/tmp/gp10/qa/exploration-002.json) ... [checkpoint 008](/tmp/gp10/qa/exploration-008.json)
(fuori dal repo). `gstack-qa-evidence materialize`: verdetto fail (per R1). Lasciati in `/tmp/gp10`: copie, mirror,
registri.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline, perché manca lo strumento Agent; la skill chiede un subagente: copertura mancante):
- `rm -rf` su un repo git dell'utente senza commit → R1 (FIXABLE; Severity: Low per il progetto, Blocks: no).
- Taglia del confronto: se le due code dello scoreboard hanno lunghezze diverse, l'esempio stampa solo "Received is not
  equal sent!" (un `uvm_error`) e nessun confronto: il riassunto scrive "0, diversi: 0" accanto a `UVM_ERROR : 1`. Il
  numero d'errori lo mostra; non è un risultato falso. Non è un rilievo.
- Recommendation: correggere `prepara.sh:20` because è l'unico punto dove lo script può ancora cancellare file che non ha
  creato (repo dell'utente senza commit).

Codex: non installato → "Codex not installed; outside coverage unavailable."

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 22 lines):
  High confidence (found by multiple sources): R1 (core + state-machines + security + edge-case)
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (inline)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- R1: ASK (perdita di dati). Raccomandazione: la riga sopra (controllo di `remote.origin.url`), provata su copia.
  **Deciso da Claude, da rivedere**; non applicata.

## Riepilogo

Pre-Landing Review: 1 issues (1 critical, 0 informational)
`[CRITICAL] (9/10) lab/rtl-fpga/mercato/uvm/prepara.sh:20 - rm -rf anche su un repo git dell'utente senza commit`
Gate edits: none: nessun test, CI o soglia nel diff (GATE_SUMMARY listed=0).

| Rilievo | gstack | Voto per il progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO (serve un repo git senza commit con uno dei 5 nomi nella cartella di lavoro; oggi non ce ne sono) | catture `qa/002`, `qa/003`; rimedio provato su `/tmp/gp10/S2` |

Controllate e giuste: la correzione M1 (riassunto "10, diversi: 0" con il confronto giusto, "10, diversi: 10" con il
confronto rotto), la correzione R1 del giro 9 (senza `.git`, altro utente, `.git` rotta: uscita 2 e nulla toccato), la
ripresa dello scaricamento interrotto, i 4 riassunti di OpenTitan e quello dell'esempio uguali a quelli del commit, la
frase "senza errori UVM", il nuovo messaggio di `esegui.sh:8`, la riga 70 di RISULTATI-UVM.

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1** → **PULITO** (0 critici e 0 alti provati).
Per la skill la revisione è **incompleta**: specialisti ed edge-case audit non in istanze separate, Codex assente.

## Step 5.8. Record

`gstack-review-log` (in `GSTACK_HOME=/tmp/gp10/gstate`): `edge-case-audit` con `status: issues_found`,
`source: in-host`, `outside_status: unavailable`, `completed: false`; `review` con `status: issues_found`, `critical: 1`,
`completed: false`. `gstack-skill-end`: outcome success.

# review (full, --all-specialists), giro 12: commit 408bd23, parte `lab/` (`prepara.sh`: `prendi()` non cancella più nulla), 19/12/2026

Bersaglio (fisso, nominato dal chiamante): `git show 408bd23 -- lab/`, 1 file:
- `lab/rtl-fpga/mercato/uvm/prepara.sh` (+6 −10): in `prendi()` sparisce `rm -rf`. R. 17: se `$d/.git` è una cartella e
  `git rev-parse --verify HEAD` riesce, la cartella è pronta (`return 0`). R. 18-20: se `$d` c'è (anche come collegamento
  simbolico) e non è pronta, lo script esce con 2 e chiede di toglierla a mano. Se no, scarica (r. 21-24, invariate).

Letti per intero: `prepara.sh` (54 righe), il diff, `20-review-giro11.md` (rilievi precedenti).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (prova, 0 €):** copia del banco in `/tmp/gp12/W` (`cp -a /home/claude/uvmprova`; la prima riga degli
  script di `venvot/bin` è stata cambiata perché puntino alla copia). Lo script è preso da `408bd23` (`cmp` con il file
  del repo: uguali). git 2.43.0, bash, utente root. Rete bloccata (`GIT_ALLOW_PROTOCOL=file`, `PIP_NO_INDEX=1`). `ex`
  si scarica da un mirror locale (`/tmp/gp12/mirror/ex.git`, copia di quello del giro 11) con `insteadOf` in un
  `GIT_CONFIG_GLOBAL` di prova. Si altera solo `W/ex`.
- **Verificato (catture `qa/001-012`):** la tabella degli stati sotto. In tutti gli 11 stati con qualcosa al posto di `ex`
  nulla viene cancellato. I due casi del R1 del giro 11 (stessa origine senza commit; ramo orfano), entrambi con un file
  dell'utente, ora escono con 2 e il file resta. Uno scaricamento da zero dà gli stessi file dell'originale
  (`diff -r -x .git`: uguali) e un `uart_abs.f` di 268 righe.
- **Verificato (strace):** la frase del commento "git scrive HEAD per ultimo" è giusta per `git checkout -q FETCH_HEAD`.
  L'ordine è questo: file di lavoro, poi `rename index.lock → index`, e solo alla fine `rename HEAD.lock → HEAD`
  (`/tmp/gp12/st.trace`, righe 358-374).
- **Verificato:** `bash -n` su `prepara.sh` non segnala errori. Nel file non ci sono più `rm`, `rmdir` né `unlink`
  (`grep`). Restano due `>` che riscrivono `uart.f` e `uart_abs.f` (r. 47 e 53): sono uscite dello script, c'erano già
  prima e non sono cartelle scaricate.
- **Verificato (controesempio, fuori dal registratore):** il caso del rilievo R1 qui sotto, e il rimedio provato su una
  copia (`/tmp/gp12/S2/prepara.sh`).
- **NON verificato:** `prepara.sh` con la rete vera; gli altri 4 repo (`ot`, `uvm12`, `uvmcore`, `uvmv`: il codice di
  `prendi()` è lo stesso); shell diverse da bash; un altro utente o un'altra versione di git; `shellcheck` (non
  installato). `esegui.sh` non è stato rieseguito, perché il diff non lo tocca.
- Nulla è stato scritto in `/home/claude/uvmprova` (`find -newer` vuoto). Nel repo c'è solo questo file. Il repo git
  temporaneo creato in `/tmp/gp12` per la prova R1 è stato tolto subito dopo.

## Skill e modo

- gstack `review` 1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`,
  `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`. Specialisti: `security`,
  `state-machines`, `cross-cutting`, `testing`, `maintainability`, `simplification`, `performance`, `api-contract`,
  `data-migration`, più l'inizio di `design-checklist.md`. Da QA: `sections/exploratory.md`, `sections/scope.md`,
  `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_ID: 514-1797683875-a266146a`.
  Gli strumenti girano con `GSTACK_HOME=/tmp/gp12/gstate` e `GSTACK_OFFLINE=1` su un clone in `/tmp/gp12/repo`:
  `cba68ad` (il genitore) più un commit con i soli file `lab/` di `408bd23`. **Base coverage: stale at cba68ad**
  (nessun `git fetch`).
- Punti di approvazione, tutti **deciso da Claude, da rivedere**:
  - aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`): non fatto, il compito lo vieta;
  - telemetria: non chiesta, `TELEMETRY: off` resta;
  - `cross_project_learnings`: lasciato vuoto, ricerca solo nel progetto (0 risultati);
  - piano: nessuno (nessun candidato in `docs/designs/`);
  - Fix-First: la raccomandazione per R1 è scritta sotto ma non applicata, perché il compito vieta di modificare i file.
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists` ha dato:
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting.", `REVIEW_MODE: multi-agent (--all-specialists)`,
  `edgeCaseAuditMode: subagent`, DIFF_LINES 16. Altri strumenti: `gstack-diff-scope` tutto `false`
  (`SCOPE_ERROR=unmatched`); `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni.
- **Limite dello strumento:** lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching deferred tools
  found"). `claude -p` risponde "Claude Code isn't signed in inside this container". Per questo i 10 specialisti e
  l'edge-case audit sono applicati **dentro questa istanza**, uno per uno: per la skill è copertura mancante
  (`completed: false`). Codex non è installato e con `GSTACK_OFFLINE` la sonda dà `CODEX_MODE: offline`: "Codex passes
  skipped (GSTACK_OFFLINE); outside coverage unavailable."
- Registri e controlli:
  - `gstack-review-log --start review`: `b110254e-be02-4763-b68a-dfd4be9228bc`; `--start edge-case-audit`:
    `6773f19f-73b3-4ce0-bedd-db12c4fc6834`;
  - `gstack-contributor-mode`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`); `gstack-approval-classes`:
    `APPROVAL_SOURCE_UNAVAILABLE`;
  - `gstack-banned-terms`: none; `gstack-review-read`: `NO_REVIEWS`; review bot: nessuna PR;
  - non disponibili o non servite: `slop:diff` non c'è, la ricerca web non è servita, `TODOS.md` non esiste.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

```
Scope Check: CLEAN
Intent: prepara.sh non cancella più nulla; si ferma su cartelle non pronte (R1 del giro 11)
Delivered: tolto rm -rf da prendi(); ogni cartella presente e non pronta → messaggio e uscita 2
Plan items: n/a (nessun piano)
Diff read: full (1 file, 1 hunk)
Undeclared behavior changes: none (anche lo scaricamento interrotto ora si toglie a mano: lo dice il commit)
```

## Step 2-3.6. Checklist, diff e scansioni

PR type: scripts/tooling.

`GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=1` → Gate edits: none detected (0 listed,
0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).
- Shell Injection: `$d` e `$u` sono nomi fissi dello script; nessun rilievo.
- Completeness Gaps: R1.
- Distribution & CI/CD e Repo Conventions: nessun rilievo (bash come gli altri script; nessuna CI).
- `Not applicable (PR type: scripts/tooling): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum
  Completeness, Async/Sync, Column/Field Names, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard-Count, Type
  Coercion, View/Frontend, Dead Code (version)`.

## Step 4. Passata critica (core)

Controlli prima di "pulito":
- nessun valore sentinella;
- con `set -e`, il `git rev-parse` dentro `if` che fallisce non fa uscire lo script (provato: `qa/002-011` arrivano al
  messaggio);
- nessuna variabile globale nuova;
- guardie: quella che cancellava non c'è più (giusto); quella che dice "pronta" (r. 17) ha un caso falso, cioè R1.

- **R1. [CRITICAL per gstack] (confidence: 8/10) `lab/rtl-fpga/mercato/uvm/prepara.sh:17`.** `prendi()` dice "pronta"
  (`return 0`) per una cartella **vuota** in un caso preciso: `$d/.git` è una cartella non valida (vuota o
  incompleta) e la cartella di lavoro sta dentro un altro repo git con almeno un commit. Allora `git -C "$d"` non trova
  un repo valido in `$d/.git`, sale al repo padre, e `rev-parse --verify HEAD` riesce con il commit del padre.
  ```
  17    if [ -d "$d/.git" ] && git -C "$d" rev-parse -q --verify HEAD >/dev/null; then return 0; fi
  ```
  - Controesempio (`/tmp/gp12/out.padre`): `git init /tmp/gp12` con un commit vuoto, `rm -rf W/ex; mkdir -p W/ex/.git`,
    poi `bash prepara.sh /tmp/gp12/W` dà **uscita 0**. `W/ex` contiene solo `.git` vuoto, nessun file dell'esempio. Prova
    isolata della condizione: "considerata PRONTA (HEAD del repo padre: a3f25df)".
  - Danno: nessun dato perso. Lo script dice "tutto pronto" quando manca il contenuto. Con `ex` l'errore esce solo dopo,
    in `esegui.sh` (compilazione dell'esempio senza file). Con `ot` fallirebbe subito `regtool` (r. 42).
  - C'era già: `cba68ad` r. 18-19 aveva lo stesso controllo. Ma la riga è stata riscritta in questo diff, e il commento
    nuovo (r. 15) dice "già pronta solo se il checkout è finito", che in questo caso non è vero.
  - Rimedio provato su una copia (`/tmp/gp12/S2/prepara.sh`, non nel repo): fidarsi di HEAD solo se la cima del repo è
    `$d` stessa.
    ```
    if [ -d "$d/.git" ] && [ "$(git -C "$d" rev-parse --show-toplevel 2>/dev/null)" -ef "$d" ] && git -C "$d" rev-parse -q --verify HEAD >/dev/null; then return 0; fi
    ```
    Risultati: `.git` vuoto dentro un repo padre → 2; pronta dentro un repo padre → 0; pronta → 0; collegamento a una
    cartella pronta → 0; assente → 0, scaricata a `e2c9b49`. In alternativa: `GIT_CEILING_DIRECTORIES="$W"`.
  - Sideways sweep: `esegui.sh` e `prova1.sh` non usano `rev-parse` per decidere se una cartella è pronta (`grep`).
  - `gstack-review-precision gate`: "1 issues (1 critical, 0 informational) ... blocking: yes".
  - **Voto per il progetto: BASSO.** Servono insieme due condizioni:
    1. la cartella di lavoro dentro un repo git con commit, mentre lo script dice di usarla fuori dal repo (r. 2) e
       l'uso documentato, `/home/claude/uvmprova`, non è dentro nessun repo (`git -C /home/claude rev-parse`: "not a git
       repository");
    2. un `.git` vuoto o rotto, cosa che succede solo se `git init` si interrompe nei primi millisecondi o se qualcuno lo
       crea a mano.

    Il danno è un errore che esce un passo dopo, non dati persi.

Note senza voto (non sono errori con un danno provato):
- **N1.** Il messaggio di r. 19 nomina la cartella con il nome relativo (`ex`), non con il percorso intero (`$W/ex`). Chi
  la toglie a mano da un'altra cartella deve sapere che è dentro la cartella di lavoro. Scrivere `$W/$d` lo renderebbe
  esplicito.
- **N2.** Il commento di r. 15 dice "Lo script non cancella mai nulla". È vero per le cartelle. `uart.f`, `uart_abs.f` e
  i due file in `gen/` vengono però riscritti a ogni corsa (r. 42-53): sono uscite dello script, e succedeva anche prima.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 1 findings (1 critical, 0 informational) from 10 specialists
[CRITICAL] (confidence: 8/10, specialist: state-machines + cross-cutting) lab/rtl-fpga/mercato/uvm/prepara.sh:17 — è R1
  MULTI-SPECIALIST CONFIRMED (state-machines + cross-cutting)
PR Quality Score: 8.0/10
Simplification: lean already — nothing to cut.
```
- state-machines (stato della cartella `ex` × `prendi` di `408bd23`):

  | stato della cartella | atteso | ottenuto | prova |
  |---|---|---|---|
  | pronta (HEAD c'è) | salta | salta, uscita 0 | `qa/001` |
  | repo dell'utente, stessa origine, senza commit, con un file (R1 giro 11) | non toccare | uscita 2, file resta | `qa/002` |
  | scaricamento portato su ramo orfano, con un file (R1 giro 11) | non toccare | uscita 2, file resta | `qa/003` |
  | interrotto dopo `fetch` | fermarsi | uscita 2, nulla toccato | `qa/004` |
  | interrotto dopo `remote add` | fermarsi | uscita 2 | `qa/005` |
  | interrotto dopo `git init` | fermarsi | uscita 2 | `qa/006` |
  | senza `.git`, con un file | non toccare | uscita 2, file resta | `qa/007` |
  | file normale di nome `ex` | non toccare | uscita 2, contenuto resta | `qa/008` |
  | collegamento simbolico pendente | non toccare | uscita 2, collegamento resta | `qa/009` |
  | collegamento a uno scaricamento pronto | salta | uscita 0 | `qa/010` |
  | repo dell'utente senza commit né origine, con un file | non toccare | uscita 2, file resta | `qa/011` |
  | assente | scarica | uscita 0, HEAD `e2c9b49`, file uguali all'originale | `qa/012` |
  | `.git` vuoto, cartella di lavoro dentro un repo con commit | fermarsi | **uscita 0, `ex` vuota** | `out.padre` (R1) |
- cross-cutting: stessa causa (R1, git che sale al repo padre).
- security, data-migration, api-contract, design, performance, testing, maintainability, simplification: NO FINDINGS.

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / 408bd23 (script copiato, `cmp` uguale) |
| Caller / authority / depth | review; scrittura solo in `/tmp/gp12`; smoke 5 min / 12 prove |
| Surfaces / scope | CLI: `prepara.sh`, funzione `prendi()` |
| Runtime / native tools | bash, git 2.43.0, strace |
| Fixture ownership / destinations | `/tmp/gp12/{W,S,S2,mirror,gitconfig,ex.orig}`; rete bloccata |
| Probe budget / stop reason | 300 s (usati circa 12 s); 12 catture; fermato al limite delle 12 prove |

| Contratto | Prova / cattura | Atteso → ottenuto | Esito |
|---|---|---|---|
| tutto pronto si salta | `qa/001` | uscita 0 → uguale | pass |
| R1 giro 11: stessa origine senza commit non si cancella | `qa/002` | uscita 2, file resta → uguale | pass |
| R1 giro 11: ramo orfano non si cancella | `qa/003` | uscita 2, file resta → uguale | pass |
| interrotto (fetch / remote / init): ci si ferma | `qa/004-006` | uscita 2 → uguale | pass |
| senza `.git`, file, collegamento pendente: non si toccano | `qa/007-009` | uscita 2, nulla cambia → uguale | pass |
| collegamento a una cartella pronta | `qa/010` | uscita 0 → uguale | pass |
| repo dell'utente senza commit né origine | `qa/011` | uscita 2, file resta → uguale | pass |
| da zero | `qa/012` + `diff -r` | uscita 0, file uguali → uguale | pass |
| "HEAD per ultimo" (commento r. 15) | strace, fuori dal registratore | HEAD rinominato dopo i file e l'indice → uguale | pass |
| `.git` vuoto dentro un repo padre: non "pronta" | fuori dal registratore (`out.padre`, dopo il limite delle 12) | uscita 2 → **uscita 0** | **fail (R1)** |
| rimedio R1 | fuori dal registratore, `/tmp/gp12/S2` | 2/0/0/0/0 → uguale | pass |

Checkpoint: [checkpoint 002](/tmp/gp12/qa/exploration-002.json) … [checkpoint 012](/tmp/gp12/qa/exploration-012.json)
(fuori dal repo). `gstack-qa-evidence materialize`: verdetto **pass** sulle 12 catture. Il fallimento di R1 è fuori dal
registratore, perché è stato trovato dopo il limite delle 12 prove. Limiti: solo il repo `ex`, da un mirror locale.
Lasciati in `/tmp/gp12`: copie, mirror, registri.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline, perché manca lo strumento Agent; la skill chiede un subagente, quindi la copertura manca):
- `.git` non valido e repo padre: git sale al padre e la cartella risulta "pronta" → R1 (FIXABLE; Severity: Low per il
  progetto; Blocks: no).
- Due `prepara.sh` lanciati insieme sulla stessa cartella: il secondo `git remote add` fallisce e `set -e` esce. Nessun
  dato perso; non è un rilievo.
- `.git` come file (worktree): `[ -d ]` è falso, quindi uscita 2. È prudente; non è un rilievo.
- Recommendation: Fix `prepara.sh:17` with the show-toplevel check because è l'unico stato trovato in cui lo script dice
  "pronta" e la cartella non ha il contenuto.

Codex: offline/non installato → "Codex passes skipped (GSTACK_OFFLINE); outside coverage unavailable."

```
EDGE-CASE AUDIT SYNTHESIS (always-on):
  High confidence (found by multiple sources): R1 (core + state-machines + cross-cutting + edge-case)
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (inline)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

- R1: ASK. Raccomandazione: il controllo `rev-parse --show-toplevel` sopra, provato su una copia. **Deciso da Claude, da
  rivedere**; non applicato.
- N1 (percorso intero nel messaggio): facoltativo.

## Riepilogo

Pre-Landing Review: 1 issues (1 critical, 0 informational). Per la skill è INCOMPLETE: specialisti ed edge-case audit
non sono girati in istanze separate e Codex manca.
`[CRITICAL] (8/10) lab/rtl-fpga/mercato/uvm/prepara.sh:17 - "pronta" quando .git è vuoto e la cartella di lavoro è dentro un altro repo git`
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| Rilievo | gstack | Voto per il progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO: servono una cartella di lavoro dentro un repo con commit (lo script dice di usarla fuori) e un `.git` vuoto; nessun dato perso, l'errore esce un passo dopo; c'era già in `cba68ad` | `/tmp/gp12/out.padre`; rimedio provato su `/tmp/gp12/S2` |

Controllato e giusto: l'obiettivo del commit. In 11 stati diversi di `ex` lo script non cancella nulla e si ferma con
uscita 2. I due casi del R1 del giro 11 sono chiusi. Lo scaricamento da zero e il salto di una cartella pronta (anche
tramite collegamento) funzionano. La frase "git scrive HEAD per ultimo" è confermata con strace.

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 1** → **PULITO** (0 critici e 0 alti provati).

## Step 5.8. Record

`gstack-review-log` (in `GSTACK_HOME=/tmp/gp12/gstate`):
- `edge-case-audit`: `status: issues_found`, `source: in-host`, `outside_status: unavailable`, `completed: false`;
- `review`: `status: issues_found`, `critical: 1`, `completed: false`, `cycles: 0`.

`gstack-skill-end`: outcome success.

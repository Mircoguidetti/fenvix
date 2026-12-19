# review (full, --all-specialists), giro 13: commit 9261a5e, parte `lab/` (`prepara.sh`: condizione "pronta" di `prendi()`), 19/12/2026

Bersaglio (fisso, nominato dal chiamante): `git show 9261a5e -- lab/`, 1 file:
- `lab/rtl-fpga/mercato/uvm/prepara.sh` (+4 −2). R. 17-19: una cartella è "pronta" (`return 0`) solo se `$d/.git` è
  una cartella, la cima del repo (`rev-parse --show-toplevel`) è proprio `$d` (`-ef`) e HEAD è il commit fissato `$c`.
  R. 21: il messaggio ora dà il percorso intero (`$W/$d`) e il commit atteso.

Letti per intero: `prepara.sh` (56 righe), il diff, `21-review-giro12.md` (rilievi precedenti: R1 BASSO e le note N1, N2).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (prova, 0 €):** copia del banco in `/tmp/gr13.DUhPv8/W` (`cp -a /home/claude/uvmprova`); la prima riga
  degli script di `venvot/bin` è stata cambiata perché puntino alla copia. Seconda copia in `/tmp/gr13.DUhPv8/P/W`,
  dentro un repo git di prova con un commit (`961d11a`), per i casi "repo padre". Lo script è preso da `9261a5e`
  (`cmp` con il file del repo: uguali). git 2.43.0, bash, utente root. Rete bloccata (`GIT_ALLOW_PROTOCOL=file`,
  `PIP_NO_INDEX=1`); `ex` si scarica da un mirror locale (`/tmp/gr13.DUhPv8/mirror/ex.git`, fatto dalla copia) con
  `insteadOf` in un `GIT_CONFIG_GLOBAL` di prova. Si altera solo `ex`.
- **Verificato (12 catture `qa/001-012`, tabella sotto):** il R1 del giro 12 è chiuso (`.git` vuoto o incompleto dentro
  un repo padre → uscita 2, il file dell'utente resta). Una cartella pronta (anche dentro un repo padre, anche tramite
  collegamento simbolico, anche su un ramo locale che punta al commit fissato) dà 0. Un commit dell'utente sopra quello
  fissato, un `.git` file (worktree), un `core.bare=true`, uno scaricamento interrotto dopo `fetch` danno 2 e nulla viene
  toccato. Da zero: uscita 0, HEAD `e2c9b49`, file uguali all'originale (`diff -r -x .git`: uguali), `uart_abs.f` di 268
  righe. `gstack-qa-evidence materialize`: verdetto **pass**.
- **Verificato:** `bash -n` senza errori; nel file nessun `rm`, `rmdir`, `unlink` (`grep`). La lista dei percorsi
  sparsi e i 5 commit non sono mai cambiati dalla prima versione (`git log -p`): una cartella fatta con una versione
  vecchia dello script resta "pronta". Il banco documentato `/home/claude/uvmprova` ha i 5 repo esattamente ai commit
  fissati e con cima uguale alla cartella (controllato): con questo diff resta "pronto" (cattura 001 sulla copia).
- **NON verificato:** `prepara.sh` con la rete vera; gli altri 4 repo (`ot`, `uvm12`, `uvmcore`, `uvmv`: il codice di
  `prendi()` è lo stesso); shell diverse da bash; un altro utente (caso "dubious ownership" di git) o un'altra versione
  di git; variabili `GIT_DIR`/`GIT_WORK_TREE` impostate da chi lancia; `shellcheck` (non installato). `esegui.sh` non è
  stato rieseguito, perché il diff non lo tocca.
- Nulla è stato scritto in `/home/claude/uvmprova` (`find -newer`: vuoto). Nel repo c'è solo questo file. Lo strumento
  `gstack-state-matrix outfile` ha creato `.gstack/tmp/` nel repo: usato per il controllo (`STATE_MATRIX_CHECK: ok
  machines=0`) e tolto subito (`git status --ignored`: nessuna traccia).

## Skill e modo

- gstack `review` 1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`,
  `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`, `greptile-triage.md` (inizio),
  `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`.
  Specialisti: `security`, `state-machines`, `cross-cutting`, `testing`, `maintainability`, `simplification`,
  `performance`, `api-contract`, `data-migration`, più l'inizio di `design-checklist.md`. Da QA: `sections/exploratory.md`,
  `sections/scope.md`, `sections/system-functional.md`, `templates/functional-report-template.md`.
- `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_ID: 514-1797684208-d57d02e3`.
  Base del diff: `9261a5e^` (= `408bd23`), fissata dal chiamante; nessun `git fetch`.
- Punti di approvazione, tutti **deciso da Claude, da rivedere**:
  - aggiornamento di gstack (`UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`): non fatto, il compito lo vieta;
  - telemetria: non chiesta (nessun utente da interrogare), `TELEMETRY: off` resta;
  - `cross_project_learnings`: lasciato vuoto, ricerca solo nel progetto (0 risultati);
  - piano: nessuno (nessun candidato in `docs/designs/`);
  - Fix-First: niente da correggere.
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists`:
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting.", `REVIEW_MODE: multi-agent (--all-specialists; prod diff >= 100
  lines)`, `edgeCaseAuditMode: subagent`. (DIFF_LINES 268 conta anche i due file `docs/` del commit; la parte `lab/` è
  di 6 righe.) `gstack-diff-scope`: solo `SCOPE_DOCS=true`; `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`:
  0 revisioni.
- **Limite dello strumento:** lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching deferred tools
  found"); `claude -p` risponde "Claude Code isn't signed in inside this container". Per questo i 10 specialisti e
  l'edge-case audit sono applicati **dentro questa istanza**, uno per uno: per la skill è copertura mancante
  (`completed: false`). Codex: `CODEX_MODE: not_installed` → "Codex not installed; outside coverage unavailable."
- Registri e controlli: `gstack-review-log --start review` `f9977392-…`, `--start edge-case-audit` `21091f02-…`;
  `gstack-contributor-mode`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`); `gstack-approval-classes`:
  `APPROVAL_SOURCE_UNAVAILABLE`; `gstack-banned-terms`: none; `gstack-review-read`: `NO_REVIEWS`; review bot: skip (gh
  non collegato); `slop:diff` non c'è; `TODOS.md` non esiste; ricerca web non servita.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

```
Scope Check: CLEAN
Intent: correggere R1 del giro 12 (pronta solo se il repo è $d stesso) e mettere il percorso intero nel messaggio (N1)
Delivered: condizione "pronta" = .git cartella + show-toplevel -ef $d + HEAD = commit fissato; messaggio con $W/$d e $c
Plan items: n/a (nessun piano)
Diff read: full (1 file lab/, 2 hunk)
Undeclared behavior changes: none (il controllo "HEAD = commit fissato" è nel titolo del commit: una cartella a un altro commit ora dà uscita 2)
```

## Step 2-3.6. Checklist, diff e scansioni

PR type: scripts/tooling (parte `lab/`).

`GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=3` → Gate edits: none detected (0 listed,
0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).
- Shell Injection: `$d`, `$u`, `$c` sono valori fissi dello script; `$W` è già filtrato a r. 11. Nessun rilievo.
- Gate Integrity: nessun test o soglia toccati.
- Completeness Gaps: nessun rilievo (vedi nota N-a).
- Distribution & CI/CD e Repo Conventions: nessun rilievo (bash come gli altri script; nessuna CI).
- `Not applicable (PR type: scripts/tooling): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum
  Completeness, Async/Sync, Column/Field Names, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard-Count, Type
  Coercion, View/Frontend, Dead Code (version)`.

## Step 4. Passata critica (core)

Controlli prima di "pulito":
1. valori sentinella: `$(…)` vuoto (git fallisce) → `[ "" -ef "ex" ]` è falso, quindi "non pronta" (provato: 002, 003,
   009, 012 arrivano al messaggio con uscita 2);
2. effetti collaterali: nessuna variabile globale nuova; `2>/dev/null` solo sui due `rev-parse` del controllo;
3. ordine delle chiamate: con `set -e`, i comandi falliti dentro `[ ]` e `if` non fanno uscire lo script (provato);
4. guardie allargate o ristrette: la guardia "pronta" è più stretta (giusto: è lo scopo). Il caso che ora esce con 2 e
   prima dava 0 è "repo in `$d` a un commit diverso da `$c`" (cattura 004), dichiarato nel titolo del commit.

Sideways sweep: `grep rev-parse` in `lab/`: oltre a `prepara.sh` c'è solo `lab/rtl-fpga/installa.sh:48`, che è un
`test` dopo il clone, non una condizione per saltare lo scaricamento: con un `.git` rotto confronterebbe l'HEAD del
padre con il commit fissato e fallirebbe (prudente). Fuori dal diff; nessun rilievo.

**Nessun rilievo provato.**

Note senza voto (non sono errori con un danno provato):
- **N-a.** "Pronta" non guarda i file di lavoro: con HEAD al commit fissato e i file tolti a mano lo script dà 0
  (cattura 011). È il contratto scritto a r. 17 ("Pronta = il repo è proprio `$d` e HEAD è il commit fissato"); lo
  script da solo non può arrivare a quello stato, perché git scrive HEAD per ultimo (verificato con strace nel giro 12).
  Serve un intervento a mano dell'utente; c'era anche prima.
- **N2 del giro 12** (il commento "non cancella mai nulla" vale per le cartelle; `uart.f`, `uart_abs.f` e `gen/` si
  riscrivono): invariata, non toccata dal diff.

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 0 findings (0 critical, 0 informational) from 10 specialists
PR Quality Score: 10/10
Simplification: lean already — nothing to cut.
Cross-cutting defensive review: no additional issues found.
```
- state-machines: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false`; nessuna macchina proposta/attesa/
  approvazione → `NO FINDINGS`; `gstack-state-matrix check`: `STATE_MATRIX_CHECK: ok machines=0`. Tabella degli stati
  della cartella `ex` (non è una macchina di quel tipo, ma è il contratto del diff) nello Step 4.7.
- security: nessun input dall'esterno nella condizione; NO FINDINGS.
- api-contract: codici di uscita 0/2 invariati; il messaggio di r. 21 va su stdout come prima; NO FINDINGS.
- testing: il repo non ha test per gli script di `lab/`; le prove sono le catture qui sotto; NO FINDINGS.
- maintainability: i commenti di r. 15-17 descrivono il codice nuovo; NO FINDINGS.
- data-migration, design, performance (due `git rev-parse` in più per repo), simplification, cross-cutting: NO FINDINGS.

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / 9261a5e (script copiato, `cmp` uguale) |
| Caller / authority / depth | review; scrittura solo in `/tmp/gr13.DUhPv8`; smoke 5 min / 12 prove |
| Surfaces / scope | CLI: `prepara.sh`, funzione `prendi()` |
| Runtime / native tools | bash, git 2.43.0 |
| Fixture ownership / destinations | `/tmp/gr13.DUhPv8/{W,P,S,mirror,ex.orig,gitconfig,caso.sh}`; rete bloccata |
| Probe budget / guarded command time / stop reason | 300 s / circa 28 s / fermato al limite delle 12 prove |

| Contratto | Cattura | Atteso → ottenuto | Esito |
|---|---|---|---|
| pronta si salta | 001 | 0 → 0 | pass |
| R1 giro 12: `.git` vuoto, cartella di lavoro dentro un repo padre | 002 | 2 → 2 (prima: 0) | pass |
| `.git` incompleto dentro repo padre, con un file dell'utente | 003 | 2, file resta → uguale | pass |
| commit dell'utente sopra quello fissato | 004 | 2, nulla toccato → uguale | pass |
| pronta dentro un repo padre | 005 | 0 → 0 | pass |
| collegamento simbolico a una cartella pronta | 006 | 0 → 0 | pass |
| `.git` file (worktree), HEAD al commit fissato | 007 | 2 → 2 | pass |
| assente: scarica | 008 + `diff -r` | 0, HEAD `e2c9b49`, file uguali → uguale | pass |
| interrotto dopo `fetch` | 009 | 2 → 2 | pass |
| ramo locale sul commit fissato | 010 | 0 → 0 | pass |
| HEAD fissato ma file tolti a mano | 011 | 0 (contratto di r. 17) → 0 | pass (nota N-a) |
| `core.bare=true` | 012 | 2 → 2 | pass |

Checkpoint: [checkpoint 002](/tmp/gr13.DUhPv8/qa/exploration-002.json) …
[checkpoint 012](/tmp/gr13.DUhPv8/qa/exploration-012.json) (fuori dal repo). `gstack-qa-evidence materialize`: verdetto
**pass**, `open: []`. Limiti: solo il repo `ex`, da un mirror locale. Lasciati in `/tmp/gr13.DUhPv8`: copie, mirror,
catture.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline, perché manca lo strumento Agent; la skill chiede un subagente, quindi la copertura manca):
NO FINDINGS.
- `.git` non valido e repo padre: chiuso (002, 003).
- `-ef` con stringa vuota: falso, quindi prudente (002, 012).
- Due `prepara.sh` insieme sulla stessa cartella: come nel giro 12 il secondo `git remote add` fallisce e `set -e` esce;
  nessun dato perso; c'era già.
- Recommendation: Ship as-is because il caso del R1 ora esce con 2 e nessuno dei 12 stati provati dà un risultato
  diverso dal contratto di r. 17.

Codex: "Codex not installed; outside coverage unavailable."

```
EDGE-CASE AUDIT SYNTHESIS (always-on):
  High confidence (found by multiple sources): nessuno
  Review sources: parent checklist/specialists ✓ (inline)  Claude edge-case audit ✓ (inline)  Codex ✗
```

## Step 5. Fix-First

Niente da correggere.

## Riepilogo

Pre-Landing Review: No issues found. Per la skill è INCOMPLETE: specialisti ed edge-case audit non sono girati in
istanze separate e Codex manca.
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

Controllato e giusto: l'obiettivo del commit. Il R1 del giro 12 è chiuso (cattura 002: prima uscita 0, ora 2). Le
cartelle pronte restano pronte (anche dentro un repo padre, tramite collegamento, su un ramo locale); tutto il resto
esce con 2 senza toccare nulla; lo scaricamento da zero dà gli stessi file.

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 0** → **PULITO**.

## Step 5.8. Record

`gstack-review-log`:
- `edge-case-audit`: `status: clean`, `source: in-host`, `outside_status: unavailable`, `completed: false`;
- `review`: `status: clean`, `critical: 0`, `completed: false`, `cycles: 0`.

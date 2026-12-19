# review (full, --all-specialists), giro 4: script UVM del "Piano B UVM anticipato" (commit f40c67a, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): le modifiche di `f40c67a` a `lab/rtl-fpga/mercato/uvm/esegui.sh` e
`prova1.sh` (opzione `FNX_VERILATOR_DIR`, `LOG`, `rm -rf obj_ex`), con `RISULTATI-UVM.md` e `PIANO-v4.md` r. 478 come
contratto scritto, e `lab/rtl-fpga/piano-b-uvm/` (non cambiata dal commit: controllata rifacendo i conti). Diff:
`git diff 8aa7aca f40c67a -- lab/rtl-fpga/mercato/uvm lab/rtl-fpga/piano-b-uvm` (3 file, +20 −9). `git diff f40c67a
HEAD` su questi percorsi: vuoto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €, copia del banco `cp -a /home/claude/uvmprova /tmp/gp4/W` senza le cartelle `obj_*`,
  script da `git archive f40c67a`, Verilator 5.054 di `ambiente.sh`, memoria massima 52%):** prova A (uso scritto, con
  un Verilator vero in un'altra cartella relativa `vb/` che registra ogni chiamata, e `LOG=logA` relativo): 6 chiamate
  da `vb` (1 `--version`, 5 compilazioni, anche quella dopo `cd ex`), 29/26/3 errori, `UVM_ERROR : 0`, uscita 0, 155 s
  per l'esempio ricompilato da zero. Catture QA 001-004 (`/tmp/gp4/qa/.qa-evidence/`): cartella assente → uscita 2;
  cartella senza `verilator` → 5.054 in silenzio; `verilator` che non parte → `versione.txt` 0 byte; `W` sbagliato →
  `obj_ex` cancellata nella cartella di lancio.
- **Verificato (programma):** `margine.py` e `margine.awk` (`lab/rtl-fpga/piano-b-uvm/`) danno uscite identiche ai file
  salvati.
- **Verificato (fonte):** `bin/verilator` r. 219-220 del 5.054 installato legge `VERILATOR_BIN`, non `FNX_VERILATOR_DIR`;
  se `verilator_bin` non è accanto allo script lo cerca nel PATH (r. 221-225), dove c'è quello di `ambiente.sh`.
- **NON verificato:** un Verilator più nuovo di 5.054 (ultimo tag `v5.054`, `git ls-remote`); `W` relativo (preesistente,
  l'uso scritto è assoluto).

## Skill e modo

- gstack `review` 1.0.0 (`~/.claude/skills/gstack/review`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, i 12 file di
  `specialists/`, e da QA `sections/exploratory.md`, `sections/scope.md`, `sections/system-functional.md`,
  `templates/functional-report-template.md`. `gstack-skill-start --skill review` con `GSTACK_SESSION_KIND=spawned` e
  `GSTACK_HOME=/tmp/gp4/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_ID:
  514-1797677818-a5d4bebc`; nessuna domanda, nessun consenso, nessuna configurazione cambiata.
- Modo: **full review con `--all-specialists`** (compito e CLAUDE.md). `gstack-review-precision select --all-specialists`
  sui file del bersaglio (`--diff-lines 47 --prod-diff-lines 20`): "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting.", `reviewMode: multi-agent`, `edgeCaseAuditMode: subagent`. `gstack-diff-scope 8aa7aca`:
  `SCOPE_BACKEND=true`, `SCOPE_DOCS=true`, `SCOPE_TESTS=true` (dal resto del ramo), gli altri `false`;
  `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni (nessuno "gated").
- Step 0-1: nessuna PR; nessun `git fetch` (vietato dal compito): `BASE_REFRESH: stale 8aa7aca` → **Base coverage:
  stale at 8aa7aca** (base data dal chiamante). `gstack-review-log --start review`: `b463b6ac-42d7-43a3-ae69-66ef3c4fb54b`;
  `--start edge-case-audit`: `f248c5cd-346b-40e2-bcca-c3640926110a` (stato in `/tmp/gp4/gstate`, non nel repo).
  `gstack-contributor-mode detect`: `CONTRIBUTOR_MODE: off` (`CONTRIBUTOR_SOURCE_UNAVAILABLE`).
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è. I 10 specialisti e l'edge-case audit sono
  applicati **dentro questa istanza**, uno per uno, con i loro file; non sono istanze separate. Per la skill questo è
  copertura mancante: `COMPLETED: false` nel record (sotto). Lo scrivo perché non è l'indipendenza che la skill chiede.
- File scritti nel repo: solo questo rapporto (e `08`, `09`). **Nessuna correzione applicata** (il compito vieta di
  modificare altri file): il Fix-First diventa un elenco di raccomandazioni.

## Step 1.5. Scope drift e piano

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `f40c67a` ("FNX_VERILATOR_DIR al posto di VERILATOR_BIN, sonda per i fili in G5, LOG
separato") e il rimedio R16/R21 del giro 3 (`05`, `06`), che il commit dice di applicare.

```
Scope Check: REQUIREMENTS MISSING
Intent: sostituire VERILATOR_BIN con un nome che Verilator non legge, cartella assoluta e controllata, versione con 2>&1, LOG separato, prova con un Verilator vero (R16 del giro 3)
Plan: nessun piano legato (intento dal messaggio del commit e da R16 in 05-plan-eng-review-giro3.md)
Delivered: FNX_VERILATOR_DIR in esegui.sh e prova1.sh, resa assoluta con uscita 2 se la cartella manca; LOG reso assoluto; rm -rf obj_ex; istruzioni in RISULTATI-UVM.md
Plan items: 4 DONE (nome nuovo, cartella assoluta, LOG, prova con Verilator vero), 1 PARTIAL (cartella "controllata": solo l'esistenza), 1 NOT DONE (--version 2>&1)
Diff read: full (3 file, 6 hunk; più PIANO-v4.md r. 478 come contratto)
Undeclared behavior changes: rm -rf obj_ex gira anche quando cd "$W" è fallito (nella cartella di lancio)
NOT DONE: "verilator --version 2>&1" — esegui.sh:18 senza 2>&1 (cattura 003: versione.txt 0 byte); PARTIAL: "controllare che contenga un verilator eseguibile" — esegui.sh:10 controlla solo cd (cattura 002). Motivo probabile: dimenticato (nessuna traccia nei commit). IMPACT: MEDIUM.
```
Discrepanze da fonti di ripiego (messaggi, rapporti): nessuna domanda (regola della skill); riportate come rilievo 1.

## Step 2-3.5. Checklist, diff e gate

- `PR type: scripts/tooling` (due `.sh`, più Markdown come contratto). Categorie sempre eseguite per questo tipo: Gate
  Integrity, Shell Injection, Completeness Gaps, Distribution & CI/CD, Repo Conventions; le altre riportate sotto.
- Pass 1: SQL & Data Safety — niente SQL (n/a); Race Conditions — nessuna concorrenza nuova (n/a); LLM Output Trust
  Boundary — nessun LLM (n/a); Shell Injection — `PATH=$FNX_VERILATOR_DIR:$PATH` è un assegnamento, nessuna valutazione;
  `cd "$FNX_VERILATOR_DIR"` tra virgolette: nessuna iniezione; Enum & Value Completeness — l'opzione nuova è letta in 3
  punti (`esegui.sh:18`, `:20`, `prova1.sh:7`), tutti aggiornati; **ma il valore accettato si è allargato** (qualsiasi
  cartella che esiste) senza che i consumatori (`verilator` cercato nel PATH) lo reggano: rilievo 1; Gate Integrity —
  `GATE_SUMMARY: listed=1 eligible=0 inspected=0 unread=0 tagged={} unmatched=38` su tutto il ramo da `8aa7aca`; l'unica
  riga elencata è `lab/rtl-fpga/n5-clock/fnxir2/test_converti2.py` (fuori bersaglio, solo inventario); nei file del
  bersaglio 0 hunk di gate; Approval Classes — `gstack-approval-classes` non lanciato con successo senza base remota:
  **copertura mancante**, non un "passato".
- Pass 2: Async/Sync, Column/Field, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard-Count, View/Frontend,
  Type Coercion — soggetto assente; Dead Code & Consistency — nessuna versione o changelog; **Completeness Gaps —
  rilievo 1** (rimedio a metà) e **rilievo 2** (`cd` non controllato prima di un `rm -rf`); Distribution & CI/CD — nessun
  CI; script senza `set -e` (preesistente; i riassunti riportano le uscite); Repo Conventions — stesso stile degli
  script vicini.
- Termini vietati: `BANNED_TERMS: none`. Slop scan: `bun run slop:diff` non disponibile nel repo (saltato). Learnings:
  nessuno. Aside: `NEEDS_ASIDE: Linux`; fonti lette con il codice installato.
- Sweep laterale: `grep -rn "FNX_VERILATOR_DIR\|VERILATOR_BIN"` nel repo fuori dai rapporti → codice in `esegui.sh:9-11,
  18, 20` e `prova1.sh:7`; commenti `esegui.sh:3, 8, 17`, `prova1.sh:2`; testo `RISULTATI-UVM.md:51-54`,
  `PIANO-v4.md:478`. `prova1.sh` usato da solo ha lo stesso ripiego del rilievo 1 (non controlla la cartella). Altri
  `rm -rf` dopo un `cd` non controllato negli script del banco: `grep -n "rm -rf" lab/rtl-fpga/mercato/uvm/*.sh` → solo
  `esegui.sh:19`.

## Step 4. Passata critica

**Rilievo 1 — [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:10` (also: `esegui.sh:18`,
`prova1.sh:7`) — la cartella si controlla solo se esiste: senza un `verilator` dentro si usa 5.054 in silenzio; la
versione si scrive senza `2>&1`.** Voto del progetto: **MEDIO**.
```
esegui.sh:10  FNX_VERILATOR_DIR=$(cd "$FNX_VERILATOR_DIR" && pwd) || { echo "cartella FNX_VERILATOR_DIR non trovata"; exit 2; }
esegui.sh:18  ( source /home/claude/strumenti/ambiente.sh; if [ -n "${FNX_VERILATOR_DIR:-}" ]; then PATH=$FNX_VERILATOR_DIR:$PATH; fi; verilator --version > "$LOG/versione.txt" )
```
Innesco: `FNX_VERILATOR_DIR=/home/claude/strumenti/inst` (il prefisso di `make install`, che contiene `bin/` ma non
`verilator`). Traccia: r. 10 il `cd` riesce; r. 18 il PATH ha la cartella davanti ma lì non c'è `verilator`, la ricerca
prosegue fino a `/home/claude/strumenti/inst/bin` messo da `ambiente.sh`; `versione.txt` = "Verilator 5.054"; le 5
compilazioni usano 5.054; uscita 0 (cattura 002). Con un `verilator` che non parte, `versione.txt` ha 0 byte (cattura
003). Guardie lette: nessun altro controllo in `esegui.sh` o `prova1.sh`; il wrapper di Verilator non legge
`FNX_VERILATOR_DIR`. Il rimedio approvato del giro 3 (R16/R21) chiedeva la cartella "controllata" e `2>&1`.
**Perché MEDIO per il progetto:** risultato sbagliato in silenzio sulla domanda del passo (di nuovo 29/26/3), ma 0 €,
passo che oggi non si fa (ultimo tag 5.054), `versione.txt` lo mostra a chi lo legge. **Fix raccomandato:** dopo la
r. 10 `[ -x "$FNX_VERILATOR_DIR/verilator" ] || { echo "nessun verilator eseguibile in $FNX_VERILATOR_DIR"; exit 2; }`;
r. 18 `verilator --version > "$LOG/versione.txt" 2>&1`; in `prova1.sh:7` lo stesso controllo (o una nota che lo fa
`esegui.sh`); nel piano r. 478 `<cartella>/bin`.

**Rilievo 2 — [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:19` (also: `esegui.sh:13`) — `rm -rf
obj_ex` gira nella cartella di lancio quando `cd "$W"` è fallito.** Voto del progetto: **BASSO**.
```
esegui.sh:13  cd "$W"
esegui.sh:19  rm -rf obj_ex   # così il passo dopo non fa girare un eseguibile vecchio se la compilazione fallisce
```
Innesco: `bash esegui.sh /percorso/sbagliato` lanciato da una cartella che contiene `obj_ex`. Traccia: r. 13 `cd`
fallisce, lo script prosegue (solo `set -u`); r. 19 cancella `./obj_ex`. Cattura 004: `obj_ex/importante.txt`
cancellato, uscita 0. **Perché BASSO per il progetto:** si cancella solo una cartella di nome `obj_ex` (uscita di
compilazione che si rifà in 155 s) e serve un `W` sbagliato; le altre scritture nella cartella di lancio c'erano già.
**Fix raccomandato:** `cd "$W" || { echo "cartella di lavoro non trovata: $W"; exit 2; }`.

**Rilievo 3 — [INFORMATIONAL] (confidence: 9/10) `esegui.sh:17` (also: `esegui.sh:5`) — commenti rimasti a `log/`.**
"la versione va in log/versione.txt", "I riassunti degli errori vanno in log/<nome>.txt": con `LOG` vanno in `$LOG`.
Voto del progetto: **BASSO**. Fix: "in `$LOG` (per difetto `log/`)".

Controllo prima di "clean": sentinelle (variabile vuota → `-n` la spegne: giusto), effetti sull'ambiente (`export
FNX_VERILATOR_DIR` serve a `prova1.sh`, voluto), ordine delle chiamate (la cartella si risolve prima del `cd "$W"`:
giusto, prova A), guardie allargate (rilievo 1).

`gstack-review-precision gate --repo . --read-only --diff-base 8aa7aca` sui 3 candidati: "Pre-Landing Review: 3 issues
(2 critical, 1 informational)", rilievi 1 e 2 `blocking: yes` con le righe secondarie, rilievo 3 `blocking: no`.

**Shared-code (core pass):** la riga "cartella davanti nel PATH" è in 3 punti (`esegui.sh:18`, `:20`, `prova1.sh:7`);
un aiuto comune risparmierebbe ~1 riga e aggiungerebbe un file da caricare con `source`: benefici che non giustificano
l'astrazione (regola della skill). 0 proposte.

**Documentazione:** `RISULTATI-UVM.md` r. 51-54 descrive l'opzione correttamente (con `/cartella/bin`); il piano r. 478
scrive `<cartella>` (parte del fix del rilievo 1).

## Step 4.5. Review Army (10 specialisti, applicati in questa istanza)

"Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting." (stesso elenco di `gstack-review-precision select`; non sono state
istanze separate: Agent assente).

| Specialista | Esito |
|---|---|
| security | rilievo 2 (cancellazione fuori da `W`, già nel core); nessun segreto, nessuna iniezione (assegnamenti, virgolette) |
| data-migration | NO FINDINGS (nessuno schema) |
| api-contract | contratto CLI: `FNX_VERILATOR_DIR=<cartella>` accetta una cartella che non contiene il programma e lo dice solo in `versione.txt` = rilievo 1 (MULTI-SPECIALIST CONFIRMED con testing) |
| design | NO FINDINGS (nessuna interfaccia grafica) |
| performance | NO FINDINGS (155 s per l'esempio ricompilato: voluto dal commit) |
| state-machines | NO FINDINGS (nessuna macchina a stati; `gstack-state-matrix`: false) |
| testing | rilievo 1 (la prova del 19/12 copre la cartella assente e il caso giusto, non la cartella senza `verilator`); test_stub: rifare la cattura 002 e attendere uscita 2 |
| maintainability | rilievo 3 (commenti) |
| simplification | NO FINDINGS (`lines_removable` 0; nessuna struttura in più) |
| cross-cutting | `W` relativo: `$W/uvmcore` dopo `cd "$W"` punta altrove (preesistente, uso scritto assoluto: non contato) |

```
SPECIALIST REVIEW: 3 findings (2 critical, 1 informational) from 10 specialists
[CRITICAL] (confidence: 9/10, specialist: testing + api-contract) esegui.sh:10 — cartella senza verilator → 5.054 in silenzio
  Fix: -x "$FNX_VERILATOR_DIR/verilator" con uscita 2; --version 2>&1
  MULTI-SPECIALIST CONFIRMED (testing + api-contract)
[CRITICAL] (confidence: 9/10, specialist: security) esegui.sh:19 — rm -rf obj_ex dopo un cd non controllato
  Fix: cd "$W" || exit 2
[INFORMATIONAL] (confidence: 9/10, specialist: maintainability) esegui.sh:17 — commenti a log/
  Fix: $LOG
PR Quality Score: 5.5/10
Simplification: lean already — nothing to cut.
```

## Step 4.7. Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / script di `f40c67a` (uguali a HEAD `049db18`) |
| Caller / authority / depth | review, report-only; scritture solo in `/tmp/gp4/`; smoke ≤ 5 min o 12 prove più la prova A |
| Surfaces / scope | CLI: `esegui.sh` con `FNX_VERILATOR_DIR`, `LOG`, `W` |
| Runtime / native tools | bash, Verilator 5.054 (`/home/claude/strumenti/inst/bin`), Python 3 (`-I`), bun per `gstack-qa-evidence` |
| Fixture ownership / destinations | `/tmp/gp4/` (copia del banco `W`, banco vuoto `Wv`, `vb`, `vrotto`, `cwdprova`); sorgenti di OpenTitan letti da `/home/claude/uvmprova` (percorsi assoluti in `uart_abs.f`), solo lettura |
| Probe budget / guarded command time / stop reason | 4 catture (24 ms, 558 ms, ~0,5 s, ~0,5 s) più prova A (~165 s, fuori da `gstack-qa-evidence`) / COMPLETE |

| Contract and source | Exact probe / evidence | Expected → observed | Outcome |
|---|---|---|---|
| Verilator di un'altra cartella usato da tutte le compilazioni (PIANO r. 478) | prova A, `chiamate.txt`, `logA/` | 6 chiamate da `vb`, 29/26/3, UVM_ERROR 0 → uguale | pass (non catturata con `gstack-qa-evidence`) |
| cartella assente → errore (`revisore-esterno.md` giro 3) | cattura 001 | uscita 2 e messaggio → uguale | pass |
| la versione usata finisce in `versione.txt` (PIANO r. 478) | cattura 002 (prefisso `inst`) | errore o versione della cartella → 5.054, uscita 0 | fail (rilievo 1) |
| `versione.txt` dice anche l'errore (R16 `2>&1`) | cattura 003 (`vrotto`) | messaggio nel file → 0 byte | fail (rilievo 1) |
| `rm -rf obj_ex` tocca solo `W` | cattura 004 (`W` sbagliato) | nessuna scrittura fuori da `W` → `obj_ex` cancellata | fail (rilievo 2) |

Checkpoint: [checkpoint 002](/tmp/gp4/qa/exploration-002.json), [checkpoint 003](/tmp/gp4/qa/exploration-003.json),
[checkpoint 004](/tmp/gp4/qa/exploration-004.json) (ipotesi scritte prima di ogni prova; fuori dal repo). Prove proposte
(non create): catture 002-004 rifatte dopo i fix, con uscita 2 attesa. Coverage limits: la prova A non è stata
registrata con lo strumento di gstack (troppo lunga per il budget di smoke); `annotations.json`/`materialize` non
eseguiti (report fuori dal repo vietato). Pulizia: `/tmp/gp4/` lasciato per la rilettura (nessun processo attivo).

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (inline): applicato in questa istanza (Agent assente; la skill chiede un sotto-agente in modo
`--all-specialists`: copertura mancante). Risultati: cartella senza `verilator` (FIXABLE, = rilievo 1); `verilator` che
non parte (FIXABLE, = rilievo 1); `W` sbagliato con `rm -rf` (FIXABLE, = rilievo 2); `FNX_VERILATOR_DIR` con `:` nel
nome spezza il PATH (INVESTIGATE, non realistico, Blocks: no); `LOG` dentro `W` (nessun effetto: i nomi non si
scontrano); cartella con un `verilator` che è il wrapper senza `verilator_bin` accanto → il wrapper cerca `verilator_bin`
nel PATH e prende quello di 5.054 (`bin/verilator` r. 221-225; INVESTIGATE, stesso rimedio del rilievo 1 più un
controllo su `--version`, Blocks: no).

`CODEX_MODE: not_installed` — "Codex not installed; outside coverage unavailable. Install: `npm install -g
@openai/codex`." Structured review: non eseguita (Codex assente). Per CLAUDE.md il revisore esterno va lanciato dalla
sessione principale.

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 47 lines):
════════════════════════════════════════════════════════════
  High confidence (found by multiple sources): rilievo 1 (core + testing + api-contract + edge-case); rilievo 2 (core + security + edge-case)
  Unique to the parent checklist/specialists: rilievo 3 (commenti)
  Unique to Claude edge-case audit: wrapper senza verilator_bin → 5.054 dal PATH; ':' nel nome (INVESTIGATE)
  Unique to Codex: — (non installato)
  Review sources (models unknown unless reported): parent checklist/specialists ✓ (inline)  Claude edge-case audit ✓ (inline)  Codex ✗
════════════════════════════════════════════════════════════
```

## Step 5. Fix-First (report-only)

Nessuno skip precedente (`gstack-review-read`: `NO_REVIEWS`). Classificazione: rilievo 1 ASK (critico, cambia il
comportamento dell'opzione), rilievo 2 ASK (critico), rilievo 3 AUTO-FIX (commento). Sessione spawned e compito che
vieta modifiche: **nessun fix applicato**; tutte le raccomandazioni restano da fare nella sessione principale.

## Step 5.8. Record (non salvato)

`COMPLETED: false` (specialisti ed edge-case audit non come sotto-agenti; Codex assente), `CONVERGED: false`, `CYCLES:
0`, `STATUS: issues_found`. Comando per il chiamante:
`~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"review","timestamp":"2026-12-19T11:10:00Z","status":"issues_found","issues_found":3,"critical":2,"informational":1,"quality_score":5.5,"specialists":{},"findings":[{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:10:completeness","severity":"CRITICAL","action":"open"},{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:19:completeness","severity":"CRITICAL","action":"open"},{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:17:maintainability","severity":"INFORMATIONAL","action":"open"}],"commit":"049db18","completed":false,"converged":false,"cycles":0}' --finish b463b6ac-42d7-43a3-ae69-66ef3c4fb54b`

## Rapporto finale

Pre-Landing Review: 3 issues (2 critical, 1 informational) — INCOMPLETE per la skill (copertura degli specialisti e
dell'edge-case audit non da sotto-agenti; Codex assente).

**NEEDS INPUT:**
- [esegui.sh:10, :18; prova1.sh:7] cartella senza `verilator` → 5.054 in silenzio; versione senza `2>&1`
  Recommended fix: `[ -x "$FNX_VERILATOR_DIR/verilator" ] || exit 2` con messaggio; `--version ... 2>&1`; piano r. 478
  `<cartella>/bin`
- [esegui.sh:13, :19] `rm -rf obj_ex` dopo un `cd "$W"` non controllato
  Recommended fix: `cd "$W" || exit 2`

**AUTO-FIX (raccomandato, non applicato):**
- [esegui.sh:5, :17] commenti a `log/` → `$LOG`

Gate edits: none detected (1 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| Rilievo | Voto gstack | Voto del progetto | Prova |
|---|---|---|---|
| 1 | CRITICAL | MEDIO | catture 002, 003; R16 del giro 3 |
| 2 | CRITICAL | BASSO | cattura 004 |
| 3 | INFORMATIONAL | BASSO | lettura di `esegui.sh:5`, `:17` |

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 2** → **PULITO** (0 critici e 0 alti provati); il medio e i
bassi vanno corretti e la correzione ripassa da un revisore nuovo. Le correzioni del giro 3 (nome della variabile,
cartella e `LOG` assoluti, prova con un Verilator vero) sono giuste: provate dalla prova A.

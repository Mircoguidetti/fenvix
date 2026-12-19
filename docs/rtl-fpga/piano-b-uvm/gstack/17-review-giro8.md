# review (full, --all-specialists), giro 8: `esegui.sh` e `prepara.sh` dopo i bassi del giro 7 (commit f48feaa, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): `git show f48feaa -- lab/rtl-fpga/mercato/uvm` (2 file):
- `esegui.sh` (+4 −3): r. 9 ammette solo `A-Za-z0-9 / . _ + -` nel percorso della cartella di lavoro (prima rifiutava
  solo gli spazi); r. 10-11 `LOG` creata e resa assoluta con uscita 2 se non si può usare; r. 16 `-f` oltre a `-x` per
  `$FNX_VERILATOR_DIR/verilator`;
- `prepara.sh` (+5 −2): `unset CDPATH`, argomento obbligatorio, cartella resa assoluta, stesso controllo dei caratteri.

Letti per intero anche `prova1.sh`, `RISULTATI-UVM.md` e la riga "U5c, parte 1" di `docs/rtl-fpga/PIANO-v4.md` (r. 478).
Rilievi precedenti letti: `16-review-giro7.md` e la sezione "Giro 7" di `revisore-esterno.md`. HEAD del repo è `f48feaa`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €):** copia del banco in `/tmp/gp8/W` (`cp -a /home/claude/uvmprova`, tolte `obj_*`,
  `diag1`, `prova1.sh`); script presi da `f48feaa` (`git show`, `cmp` con il repo: uguali); Verilator 5.054 di
  `ambiente.sh`; bash 5.2.21 (`globasciiranges` attivo); utente root. Memoria dopo la corsa vera: 5442 MB usati su 16087
  (34%); il picco non è stato misurato.
- **Verificato (prova del piano, cattura `qa/001`):** `prepara.sh W` con cartella **relativa** sulla copia (senza rete,
  `PIP_NO_INDEX=1`): uscita 0, `uart_abs.f` ha 268 righe su 268 con `/tmp/gp8/W/...` e 0 con `uvmprova`; uguale a quella
  del banco originale a meno del percorso (`diff` vuoto), `gen/` uguale (`diff -r` vuoto). Il B3 del giro 7 è chiuso.
- **Verificato (prova del piano, cattura `qa/002`, circa 3 minuti):** da `/tmp/gp8`, `LOG=logA
  FNX_VERILATOR_DIR=../../home/claude/strumenti/inst/bin bash esegui.sh W`: uscita 0, `versione.txt` = "Verilator 5.054
  2026-11-01 rev v5.054", "Exiting due to 29 / 26 / 3 error(s)", `UVM_ERROR : 0`. I 5 riassunti (`obj_core`, `obj_12a`,
  `obj_12b`, `obj_v1`, `obj_ex_run`) sono uguali a quelli in `mercato/uvm/log/`, tolti i percorsi e i secondi e ordinate
  le righe (5 su 5). Questa volta la copia compila i **suoi** file di OpenTitan (grazie a `prepara.sh` relativo).
- **Verificato (casi limite, catture `qas/001-012`):** tabella QA sotto. I casi chiusi dal giro 7 (`LOG` = file,
  cartella `verilator`, `W[1]` con sorella `W1`, `prepara.sh` senza argomento) escono con 2. Due casi nuovi passano
  i controlli (R1, R2). Il rimedio proposto è provato su una copia (`/tmp/gp8/fix/esegui.sh`, non nel repo).
- **Verificato:** quello che `revisore-esterno.md` scrive del giro 7 (r. 98-107) è vero (catture `qa/002`, `qas/002-005`).
- **Verificato:** il controllo `*[!A-Za-z0-9/._+-]*` dà lo stesso risultato con `LC_ALL=C` e `C.UTF-8` (`é`, `~`, `@`
  rifiutati; `x-y_z.1+2` accettato).
- **NON verificato:** `prepara.sh` con un a-capo in fondo al nome (stessa causa di R1, r. 10): dedotto dal codice, non
  eseguito, perché nella cartella sorella vuota partirebbero i download. Il rimedio provato solo con il `verilator`
  finto, non con il Verilator vero. Altre shell che bash 5.2.21. Locale diverse da `C` e `C.UTF-8` (`en_US.UTF-8` non è
  installata qui).
- Nulla scritto in `/home/claude/uvmprova` (`find -newer` vuoto) né nella radice (`ls /versione.txt /obj_*.txt` vuoto).

## Skill e modo

- gstack `review` 1.0.0 (`~/.claude/skills/gstack/review`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, i 12 file di
  `specialists/`, l'inizio di `greptile-triage.md` e `design-checklist.md` (nessuna PR, nessun file grafico), e da QA
  `sections/exploratory.md`, `sections/scope.md`, `sections/system-functional.md`,
  `templates/functional-report-template.md`.
- `gstack-skill-start --skill review` con `GSTACK_SESSION_KIND=spawned`, `GSTACK_HOME=/tmp/gp8/gstate`,
  `GSTACK_OFFLINE=1`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `QUESTION_TUNING: false`, `SESSION_ID:
  514-1797681242-932d9b76`. Sessione "spawned": nessuna domanda.
- Punti di approvazione, tutti **deciso da Claude, da rivedere**: aggiornamento di gstack proposto dalla prima
  chiamata (`UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`) non fatto (cambierebbe la macchina); `cross_project_learnings`
  lasciato vuoto (ricerca solo nel progetto, 0 risultati; nessuna configurazione cambiata); nessun piano scelto (nessun
  candidato); Fix-First: raccomandazione "correggere", non applicata (il compito vieta di modificare i file).
- Strumenti gstack girati su un clone in `/tmp/gp8/repo` con `f48feaa` estratto, base `7ecb292` (genitore). Nessun
  `git fetch`: **Base coverage: stale at 7ecb292**.
- Modo: **full review con `--all-specialists`**. `gstack-review-precision select --all-specialists` (sui 2 file, 14
  righe, e sul commit intero, 312 righe): "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting.", `reviewMode: multi-agent`,
  `edgeCaseAuditMode: subagent`. `gstack-diff-scope`: solo `SCOPE_DOCS=true`; `gstack-state-matrix`:
  `SCOPE_STATE_MACHINE=false`; `gstack-specialist-stats`: 0 revisioni.
- `gstack-review-log --start review`: `17da6c21-8d8e-49c9-bbd0-9d874670a6a6`; `--start edge-case-audit`:
  `1e74ec81-0334-4f27-9a34-4da904f79d30`. `gstack-contributor-mode detect`: `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`). `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (serve `origin/<base>`).
  `gstack-review-read`: `NO_REVIEWS` (nessun rilievo saltato da riusare).
- **Limite dello strumento:** in questa istanza lo strumento Agent non c'è (`ToolSearch select:Agent`: "No matching
  deferred tools found"). I 10 specialisti e l'edge-case audit sono applicati **dentro questa istanza**, uno per uno,
  con i loro file; non sono istanze separate. Per la skill è copertura mancante: `completed: false` nel record. Codex:
  non installato e `GSTACK_OFFLINE=1`: nessuna voce esterna della skill. Il revisore esterno chiesto da `CLAUDE.md` va
  lanciato dalla sessione principale.
- File scritti nel repo: solo questo.

## Step 1.5. Scope drift

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento: messaggio di `f48feaa` e il rimedio del giro 7 (`16-review-giro7.md`, Step 5; `revisore-esterno.md`
B1-B3).

```
Scope Check: CLEAN
Intent: chiudere i bassi del giro 7 (caratteri jolly, LOG non usabile, cartella "verilator", prepara.sh relativo e senza argomento)
Plan: nessun file di piano legato (fonti: messaggio del commit e rimedi del giro 7)
Delivered: esegui.sh r. 9, 10-11, 16; prepara.sh r. 8-12
Plan items: 5 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (2 file, 2 hunk nel bersaglio; il commit ha anche 2 file di testo del giro 7)
Undeclared behavior changes: prepara.sh crea la cartella data PRIMA del controllo dei caratteri (se il nome è rifiutato resta una cartella vuota: vedi nota N1)
```

## Step 2-3.6. Checklist, diff e scansioni

`PR type: scripts/tooling` (bersaglio: due `.sh`). Categorie sempre fatte: Gate Integrity, Shell Injection, Completeness
Gaps, Distribution & CI/CD, Repo Conventions: nessun rilievo a parte (i buchi di completezza sono R1-R2). `Not applicable
(PR type: scripts/tooling): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum Completeness, Approval
Classes, Async/Sync, Column/Field, Dead Code (versioni), LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard-Count,
Type Coercion, View/Frontend`.

- Gate scan (commit intero): `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=4 coverage=RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16 languages_unlisted=none candidate=7ecb292f6b02+118251b4ea14`.
- Banned terms: `BANNED_TERMS: none`. Slop scan: non disponibile (nessun `package.json`). Bot: nessuna PR. TODOS.md: non c'è.
- Learnings: 0. Ricerca: `NEEDS_ASIDE: Linux`; nessuna ricerca web serve (comportamento di bash provato a mano).

## Step 4. Passata critica (core)

Controlli prima di dire "pulito": sentinelle (argomento vuoto, assente, `-`, a-capo: catture `qas/005`, `007`, `009`);
effetti collaterali (`unset CDPATH` in tutti e due gli script; `mkdir` prima del controllo in `prepara.sh`: nota N1);
ordine (r. 8-9 prima di `mkdir LOG`; `LOG` e `FNX_VERILATOR_DIR` prima di ogni `rm`: catture `qas/002-004`); guardie
allargate o ristrette (r. 9 ora più stretta: giusto; r. 11 e r. 16 nuove: R1 per r. 11, R2 accanto a r. 16).

- **R1. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:8` (also: `:11`, `:15`,
  `prepara.sh:10`) — `$(cd -- "$X" && pwd)` non dà sempre la cartella `X`: `$(...)` toglie gli a-capo finali, e `-` vuol
  dire "la cartella di prima" (e la stampa). Con una cartella di lavoro il cui nome finisce con un a-capo e una sorella
  senza, il controllo dei caratteri della r. 9 passa e lo script lavora nella sorella, con uscita 0.** Voto del
  progetto: **BASSO**. Riga: `W=$(cd -- "$1" 2>/dev/null && pwd) || { echo "cartella di lavoro $1 non trovata"; exit 2; }`.
  Traccia (cattura `qas/007`, `verilator` finto): `mkdir -p nl/W "nl/W"$'\n'; cd nl; LOG=/tmp/gp8/logN
  FNX_VERILATOR_DIR=/tmp/gp8/finto/bin bash esegui.sh "W"$'\n'` → r. 8 `W=/tmp/gp8/nl/W` (a-capo tolto) → r. 9 passa →
  r. 19 `cd` nella sorella → `prova1.sh`, `obj_*.log` e `diag1` scritti nella sorella, cartella data vuota, 5 chiamate
  al finto → **"USCITA 0"**. Stessa causa alla r. 11 (`LOG=-`, cattura `qas/009`): `cd -- -` va nella cartella di prima,
  `LOG` diventa "/tmp/gp8⏎/tmp/gp8", il controllo nuovo passa, le 5 compilazioni girano, nessun riassunto viene scritto
  ("No such file or directory") e l'uscita è 1, non 2 come promette il messaggio "cartella LOG non utilizzabile". Stessa
  causa alla r. 15 per `FNX_VERILATOR_DIR` e in `prepara.sh:10` (dedotto, non eseguito). Guardie lette: la r. 9 guarda
  `$W` dopo la sostituzione, non `$1`; per `LOG` non c'è controllo dei caratteri. **Perché BASSO:** serve un nome di
  cartella che finisce con un a-capo (e una sorella con lo stesso nome senza) oppure `LOG=-`; nessuno dei due capita
  scrivendo un percorso a mano; nel caso `LOG=-` l'uscita non è 0. Il danno è un dato della cartella sbagliata, non una
  perdita.
- **R2. [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:16` (also: `:25`, `:27`, `prova1.sh:7`) — se
  la cartella `FNX_VERILATOR_DIR` ha un `:` nel nome, i controlli delle r. 15-16 passano, ma in `PATH=$FNX_VERILATOR_DIR:$PATH`
  il `:` la spezza in due voci che non esistono: tutte e 6 le chiamate usano il Verilator 5.054 di `ambiente.sh`, con
  uscita 0.** Voto del progetto: **BASSO** (preesistente: r. 25, 27 e `prova1.sh:7` non cambiano; la r. 16 cambiata
  è il controllo che dovrebbe garantire quale Verilator si usa). Riga: `[ -f "$FNX_VERILATOR_DIR/verilator" ] && [ -x
  "$FNX_VERILATOR_DIR/verilator" ] || { ... exit 2; }`. Traccia (cattura `qas/008`): `mkdir 'dp:x'; cp <finto> 'dp:x/';
  LOG=/tmp/gp8/logD FNX_VERILATOR_DIR='dp:x' bash esegui.sh Wd` → r. 15 `/tmp/gp8/dp:x` → r. 16 passa → r. 25
  `versione.txt` = "Verilator 5.054 2026-11-01 rev v5.054" → **finto mai chiamato, "USCITA 0"**. La frase di
  `PIANO-v4.md` r. 478 "la cartella va davanti nel PATH" in questo caso non è vera. **Perché BASSO:** serve un `:` nel
  nome della cartella di Verilator (l'uso scritto è `<cartella>/bin`); la versione vera usata finisce in
  `versione.txt`, che è dove il PIANO dice di leggerla.

`gstack-review-precision gate --read-only --diff-base 7ecb292` sui due candidati (`/tmp/gp8/cand.jsonl`): "Pre-Landing
Review: 2 issues (2 critical, 0 informational)", tutti e due "blocking: yes" (regola gstack "uscita 0 con dato
sbagliato"). Per la regola del progetto il voto è BASSO, per i motivi scritti sopra.

Sweep di lato: lo schema `X=$(cd ... && pwd)` c'è a r. 8, 10 (`QUI`), 11, 15 e in `prepara.sh` r. 8 (`QUI`) e 10;
`QUI` viene da `dirname "$0"` (percorso dello script, non dell'utente): fuori uso, non contato. Il `PATH` con la
cartella c'è a r. 25, 27 e `prova1.sh:7`: tutti nella stessa causa di R2 (la cattura `qas/008` mostra 0 chiamate al
finto su 6).

**PIANO-v4.md r. 478 ("U5c, parte 1") contro gli script:** ogni frase è vera nell'uso scritto (catture `qa/002`,
`qas/003`, `qas/001`); "la cartella va davanti nel PATH" non vale con un `:` nel nome (R2). La riga non nomina il
controllo dei caratteri: non è falsa, solo meno completa dello script.

**RISULTATI-UVM.md:** "Come rifarla" (r. 47-54) resta giusto: `prepara.sh` e `esegui.sh` con `/home/claude/uvmprova`
passano il controllo dei caratteri; la r. 51 su `LOG` e `FNX_VERILATOR_DIR` è vera (cattura `qa/002`). Nessun rilievo.

Shared-code (core): `esegui.sh` r. 8-9 e `prepara.sh` r. 10-11 ripetono lo stesso controllo (2 righe); un aiuto comune
farebbe un terzo file per 2 righe: nessuna proposta.

Documentazione: il messaggio del giro 7 in `revisore-esterno.md` (r. 98-107) è vero (vedi in cima).

## Step 4.5-4.6. Review Army (10 specialisti, applicati in questa istanza)

```
SPECIALIST REVIEW: 3 findings (0 critical, 3 informational) from 10 specialists

[INFORMATIONAL] (confidence: 8/10, specialist: cross-cutting) lab/rtl-fpga/mercato/uvm/esegui.sh:16 — il controllo di FNX_VERILATOR_DIR non esclude ':' che spezza il PATH (è R2)
  Fix: rifiutare ':' nel nome dopo la r. 15
[INFORMATIONAL] (confidence: 8/10, specialist: testing) lab/rtl-fpga/mercato/uvm/esegui.sh:8 — nessuna prova per a-capo finale nel nome e per LOG=- (stessa causa di R1)
  Fix: rifare le catture qas/007 e qas/009 dopo il rimedio
[INFORMATIONAL] (confidence: 7/10, specialist: maintainability) lab/rtl-fpga/mercato/uvm/esegui.sh:15 — `cd "$FNX_VERILATOR_DIR"` senza `--` (le r. 8 e 11 lo hanno): una cartella relativa "-x" che contiene verilator dà "cd: -x: invalid option" e "cartella FNX_VERILATOR_DIR non trovata"; l'uscita 2 è giusta, il messaggio no
  Fix: `cd -- "$FNX_VERILATOR_DIR"`

PR Quality Score: 8.5/10
```
- security: NO FINDINGS (nessun segreto, nessun input esterno; i nomi delle cartelle li dà chi lancia lo script).
- data-migration, api-contract, design, state-machines, performance: NO FINDINGS (fuori ambito).
- simplification: NO FINDINGS. `Simplification: lean already — nothing to cut.`
- testing e cross-cutting si fondono con R1-R2 (stessa causa); contano una volta. Il caso "-x" (provato senza cattura:
  uscita 2) è solo testo del messaggio: per il progetto non è un rilievo (nota N2).

## Step 4.7. Exploratory QA and Verification Results

Charter: CLI `esegui.sh` e `prepara.sh` (cambiati) e `prova1.sh` (adiacente); contratti dai commenti degli script, da
`RISULTATI-UVM.md` r. 47-54 e da `PIANO-v4.md` r. 478; isolamento: solo cartelle in `/tmp/gp8`, banco originale solo
letto; uscita: ogni caso chiuso dal giro 7 rifatto più i casi che il nuovo controllo può non coprire.

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / f48feaa (script da `git show`, clone in `/tmp/gp8/repo`) |
| Caller / authority / depth | review; scritture solo in `/tmp/gp8`; smoke 300 s e 12 prove, più 2 prove del piano |
| Surfaces / scope | CLI `esegui.sh`, `prepara.sh`, `prova1.sh` |
| Runtime / native tools | bash 5.2.21, Verilator 5.054 (`ambiente.sh`), `verilator` finto `/tmp/gp8/finto/bin`, `gstack-qa-evidence`, `gstack-qa-deadline` |
| Fixture ownership / destinations | `/tmp/gp8/{W,Wl,Wv,Wd,Wm,g,nl,vd,"dp:x","ps p",fix}`; banco originale solo letto |
| Probe budget / guarded command time / stop reason | 300 s e 12 prove (usate tutte, 250 s rimasti) + prove del piano (circa 3 min); completo |

| Contract and source | Exact probe / evidence | Expected → observed | Outcome |
|---|---|---|---|
| `prepara.sh` relativo (giro 7 B3) | `qa/001` `probe.sh prepA` | `uart_abs.f` con `/tmp/gp8/W` → 268/268, uguale all'originale a meno del percorso | pass |
| uso normale, cartelle relative (PIANO r. 478) | `qa/002` `probe.sh normA` | 5.054, 29/26/3, UVM_ERROR 0, 5 riassunti uguali → uguale | pass |
| uso normale col finto | `qas/001` `normF` | 6 chiamate, 6 file in LOG → uguale | pass |
| `LOG` = file (r. 11, giro 7 B1) | `qas/002` `logfile` | uscita 2, nulla in `/` → uguale | pass |
| cartella `verilator` (r. 16, giro 7 B2) | `qas/003` `vdir` | uscita 2 → uguale | pass |
| `W[1]` con sorella `W1` (r. 9, giro 7 R1) | `qas/004` `jolly` | uscita 2, finto mai chiamato → uguale | pass |
| `prepara.sh` senza argomento (giro 7 B3) | `qas/005` `prepnoarg` | uscita 2 → uguale | pass |
| `prepara.sh` con spazio | `qas/006` `prepspazio` | uscita 2 → uscita 2, cartella vuota lasciata | pass (nota N1) |
| a-capo finale nel nome (r. 9) | `qas/007` `acapo` | uscita 2 → lavora nella sorella, uscita 0 | fail (R1) |
| `:` in `FNX_VERILATOR_DIR` (PIANO r. 478) | `qas/008` `duepunti` | finto usato o uscita 2 → 5.054 usato, uscita 0 | fail (R2) |
| `LOG=-` (r. 11) | `qas/009` `logmeno` | uscita 2 → compila, nessun riassunto, uscita 1 | fail (R1) |
| rimedio `-ef`, a-capo | `qas/010` (copia `fix`) | uscita 2 → uscita 2 | pass |
| rimedio `-ef`, `LOG=-` | `qas/011` (copia `fix`) | uscita 2 → uscita 2 | pass |
| rimedio, uso normale col finto | `qas/012` (copia `fix`) | 6 chiamate, 6 file → uguale | pass |

Dopo il limite della smoke, senza cattura: rimedio del `:` sulla copia `fix` (uscita 2; uso normale col finto ancora 6
chiamate; cartella `verilator` ancora uscita 2) e il caso `FNX_VERILATOR_DIR=-x` (nota N2). Catture e annotazioni in
`/tmp/gp8/qa/.qa-evidence/001-002` e `/tmp/gp8/qas/.qa-evidence/001-012` (fuori dal repo; `materialize` fatto, stato
"complete"). Script delle prove: `/tmp/gp8/bin/probe.sh`. Pulizia: solo cartelle in `/tmp/gp8`.

## Step 4.8. Edge-case audit

EDGE-CASE AUDIT (in questa istanza; la skill chiede un agente separato per `--all-specialists`, che qui non c'è):
- A-capo finale nel nome della cartella di lavoro, e `LOG=-` → R1 (Severity: Low per il progetto, Blocks: no, FIXABLE).
- `:` nel nome della cartella di Verilator → R2 (Low, Blocks: no, FIXABLE).
- `prepara.sh` con nome rifiutato lascia una cartella vuota → nota N1 (INVESTIGATE: è stata chiesta da chi lancia).
- `FNX_VERILATOR_DIR=-x` → messaggio sbagliato, uscita giusta → nota N2.
- Due corse insieme nella stessa cartella: come al giro 7, fuori uso (una corsa alla volta), non provato, non contato.
- Recommendation: Fix `esegui.sh:8` and `:16` because sono le sole strade provate che danno un dato di un'altra cartella o
  di un altro Verilator con uscita 0, e il rimedio è di 3 righe provate.

Codex: `CODEX_MODE: offline` / non installato — "Codex passes skipped (GSTACK_OFFLINE); outside coverage unavailable."
Revisione strutturata Codex: saltata (Codex assente).

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 9 lines):
  High confidence (found by multiple sources): R1 (core + testing + edge-case); R2 (core + cross-cutting + edge-case)
  Unique to the parent checklist/specialists: messaggio del caso "-x" (maintainability, nota N2)
  Unique to Claude edge-case audit: cartella vuota lasciata da prepara.sh (nota N1); corse parallele (nota)
  Unique to Codex: — (non installato)
  Review sources: parent checklist/specialists ✓ (stessa istanza)  Claude edge-case audit ✓ (stessa istanza)  Codex ✗
```

## Step 5. Fix-First (solo raccomandazioni: il compito vieta di modificare i file)

ASK (CRITICAL per gstack), sessione spawned: raccomandazione "correggere", **deciso da Claude, da rivedere**; non
applicata qui. Rimedio provato su `/tmp/gp8/fix/esegui.sh` (catture `qas/010-012` e prove senza cattura):
- dopo la r. 8: `[ "$W" -ef "$1" ] || { echo "cartella di lavoro $1 non valida"; exit 2; }` (stessa riga in
  `prepara.sh` dopo la r. 10);
- r. 11: `mkdir -p -- "$LOG" 2>/dev/null && L2=$(cd -- "$LOG" && pwd) && [ "$L2" -ef "$LOG" ] && LOG=$L2 || { ...; exit 2; }`;
- r. 15: `FNX_VERILATOR_DIR=$(cd -- "$FNX_VERILATOR_DIR" && pwd) && case "$FNX_VERILATOR_DIR" in *:*) false;; esac || { ...; exit 2; }`
  (chiude anche la nota N2).
Gate findings: nessuno.

## Riepilogo

```
Pre-Landing Review: 2 issues (2 critical, 0 informational) — INCOMPLETE per la skill (specialisti ed edge-case audit non in agenti separati)

**NEEDS INPUT:**
- [esegui.sh:8] a-capo finale nel nome (o LOG=-) → si lavora in un'altra cartella, uscita 0 (con LOG=- uscita 1)
  Recommended fix: [ "$W" -ef "$1" ] dopo la r. 8 e lo stesso per LOG alla r. 11 (e prepara.sh:10)
- [esegui.sh:16] ':' nel nome di FNX_VERILATOR_DIR → si usa il Verilator 5.054, uscita 0 (preesistente)
  Recommended fix: rifiutare ':' alla r. 15 con uscita 2
```
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

| # | gstack | Voto del progetto | Prova |
|---|---|---|---|
| R1 | CRITICAL | BASSO (nomi che non si scrivono a mano: a-capo finale, `LOG=-`) | catture `qas/007`, `qas/009`; rimedio `qas/010-011` |
| R2 | CRITICAL | BASSO (preesistente; `:` nel nome; la versione vera è in `versione.txt`) | cattura `qas/008`; rimedio provato senza cattura |
| N1 | — | nota, non rilievo: la cartella vuota l'ha chiesta chi lancia, uscita 2 giusta, nulla scaricato | cattura `qas/006` |
| N2 | — | nota, non rilievo: uscita 2 giusta, solo il messaggio è sbagliato | prova senza cattura |
| PIANO-v4 r. 478 | — | nessun rilievo a parte R2 | catture `qa/002`, `qas/003` |
| RISULTATI-UVM r. 47-54 | — | nessun rilievo | cattura `qa/002` |

Totale per il progetto: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2** → **PULITO** (0 critici e 0 alti provati). I due
"CRITICAL" di gstack sono la regola meccanica "uscita 0 con dato sbagliato"; per il progetto sono BASSI perché servono
nomi di cartella fuori dall'uso scritto e nessun dato si perde. Tutti i casi chiusi dal giro 7 sono chiusi davvero
(catture `qa/001`, `qas/002-005`). I due bassi vanno corretti (o scritti con il motivo) e la correzione ripassa da un
revisore nuovo.

## Step 5.8. Record

Salvato nello stato gstack in `/tmp/gp8/gstate` (fuori dal repo):
`gstack-review-log '{"skill":"review",...,"status":"issues_found","issues_found":2,"critical":2,"informational":0,"quality_score":8.5,...,"findings":[{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:8:reliability","severity":"CRITICAL","action":"open"},{"fingerprint":"lab/rtl-fpga/mercato/uvm/esegui.sh:16:reliability","severity":"CRITICAL","action":"open"}],"commit":"f48feaa","completed":false,"converged":false,"cycles":0}' --finish 17da6c21-8d8e-49c9-bbd0-9d874670a6a6`

`gstack-review-log '{"skill":"edge-case-audit",...,"status":"issues_found","source":"in-host","outside_status":"unavailable","phase":"edge-case","gate":"informational","commit":"f48feaa","completed":false,"converged":false}' --finish 1e74ec81-0334-4f27-9a34-4da904f79d30`

`completed:false` perché gli specialisti e l'edge-case audit non sono stati agenti separati (Agent assente).
`gstack-skill-end`: `outcome=success`, 421 s.

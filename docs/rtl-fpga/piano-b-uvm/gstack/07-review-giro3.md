PR type: mixed

# review (full review, --all-specialists), giro 3, delle modifiche al codice del commit 8aa7aca (19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): le modifiche al codice del commit `8aa7aca`:
`lab/rtl-fpga/mercato/uvm/prova1.sh` ed `esegui.sh` (opzione `VERILATOR_BIN` e `log/versione.txt`), e
`lab/rtl-fpga/piano-b-uvm/margine.py`, `margine.awk`, `margine.dati` (con le due uscite salvate). Diff letto:
`git diff 61bd6b0 8aa7aca` sui percorsi del compito (uguale a `git diff 1b6e92e 8aa7aca` su quei percorsi; con la base
`1b6e92e` entravano file di un merge che non c'entrano). Le righe del piano e di `RISULTATI-UVM.md` che descrivono
l'opzione sono lette come contratto dell'opzione. Rapporti gemelli: `05-plan-eng-review-giro3.md`,
`06-plan-ceo-review-giro3.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €, copia in `/tmp/gp3/`):** `esegui.sh` con `VERILATOR_BIN` verso un `verilator` finto
  passa (cattura 001); con `VERILATOR_BIN` verso la cartella di un Verilator vero (5.054, `/home/claude/strumenti/inst/bin`)
  ogni compilazione esce con 126, `log/versione.txt` resta di 0 byte e lo script esce con 0 (cattura 002); con una
  cartella relativa le righe 10 e 11 usano due Verilator diversi (cattura 004). Banco: copia di
  `/home/claude/uvmprova` in `/tmp/gp3/W` (96 MB, senza `obj_ex` e `venvot`), con `ulimit -v 4000000` e `timeout 120`:
  memoria ben sotto l'80% della macchina; l'originale non è stato toccato.
- **Verificato (fonte):** lo script `verilator` (il "wrapper" in Perl) legge `$ENV{VERILATOR_BIN}` come nome del
  programma da lanciare: `bin/verilator` r. 219-220 di 5.054 installato qui, e r. 219 del ramo `master` di oggi
  ([bin/verilator](https://github.com/verilator/verilator/blob/master/bin/verilator)); documentato in
  [docs/guide/environment.rst](https://github.com/verilator/verilator/blob/master/docs/guide/environment.rst)
  r. 78-82 ("VERILATOR_BIN: If set, specifies an alternative name of the verilator binary").
- **Verificato (comando):** con un nome che Verilator non legge (`FNX_VERILATOR_DIR=/home/claude/strumenti/inst/bin`,
  messo davanti nel `PATH`) `verilator --version` dà `Verilator 5.054` e `--lint-only` di un modulo di prova esce con 0.
  Senza l'opzione gli script si comportano come prima (versione 5.054).
- **Verificato (programma, tre modi):** `python3 -I margine.py`, `awk -F';' -f margine.awk margine.dati` e le uscite
  salvate sono identici (cattura 003, `TRE_UGUALI`); `bc` a mano dà gli stessi numeri (23-42 h, 2,875-5,25 g,
  11,67-21,32 g; 3,6252-7,2504 €).
- **NON verificato:** il comportamento con un Verilator più nuovo di 5.054 (non esiste ancora: ultimo tag `v5.054`,
  `git ls-remote --tags`); `bin/verilator` r. 219 è uguale in 5.054 e in `master`, quindi il guasto vale anche per il
  prossimo tag, salvo cambi futuri.

## Skill e modo

- gstack `review` (`~/.claude/skills/gstack/review`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `sections/plan-completion.md`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, gli specialisti in `specialists/`, il modello di
  rapporto `qa/templates/functional-report-template.md`. `gstack-skill-start --skill review` con
  `GSTACK_SESSION_KIND=spawned` e `GSTACK_HOME=/tmp/gp3/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`,
  `QUESTION_TUNING: false`; nessuna domanda all'utente, nessun consenso, nessuna configurazione cambiata.
- Modo: **full review con `--all-specialists`** (richiesto dal compito e da CLAUDE.md). `gstack-review-precision select
  --all-specialists --diff-base 61bd6b0`: `REVIEW_MODE: multi-agent`, `prodDiffLines 890`, `totalDiffLines 890`,
  nessun innesco ad alto rischio. `gstack-diff-scope`: `SCOPE_BACKEND=true`, `SCOPE_DOCS=true`, gli altri `false`.
  `gstack-state-matrix`: `SCOPE_STATE_MACHINE=false`. `gstack-specialist-stats`: 0 revisioni (nessun specialista
  "gated").
- Step 0, base: nessuna PR, nessun `gh`; `origin/HEAD` non risolvibile senza `git fetch` (vietato dal compito).
  Step 1: `BASE_REFRESH: stale 61bd6b0` → **Base coverage: stale at 61bd6b0** (nessun fetch). HEAD del ramo:
  `3cc9a6d` (merge che non tocca i file del bersaglio: `git diff 8aa7aca HEAD` su di essi vuoto). `git stash list`:
  vuoto. `gstack-contributor-mode detect`: `CONTRIBUTOR_MODE: off` (`CONTRIBUTOR_SOURCE_UNAVAILABLE`: nessuna PR).
- **Limite dello strumento:** in questa istanza (lanciata da un'altra) lo strumento Agent non c'è. I 10 specialisti e
  l'edge-case audit sono stati applicati **dentro questa istanza**, uno per uno, con i loro file `specialists/*.md`;
  non sono istanze separate. Lo scrivo qui perché non è la stessa indipendenza che la skill prevede.
- File scritti nel repo: solo questo rapporto (e `05`, `06`). **Nessuna correzione applicata** (il compito vieta di
  modificare altri file): il Fix-First diventa un elenco di raccomandazioni. Registro delle revisioni, learnings e
  statistiche degli specialisti: non salvati (comandi in fondo).

## Step 1.5. Scope drift e piano

Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches). Fix: add "Plan: <path>" to the PR body, or run /autoplan.

Fonti dell'intento usate al loro posto: il messaggio del commit `8aa7aca` ("VERILATOR_BIN negli script UVM") e le
righe del piano che descrivono l'opzione (`PIANO-v4.md:478`, `RISULTATI-UVM.md:51-52`).

```
Scope Check: REQUIREMENTS MISSING
Intent: far usare a prova1.sh ed esegui.sh un Verilator compilato a parte (VERILATOR_BIN=<cartella>) e scriverne la versione in log/versione.txt; aggiornare i conti del margine con G5 e U5c parte 2 a 4-8 h
Plan: nessun piano legato (intento dal messaggio del commit e da PIANO-v4.md:478, RISULTATI-UVM.md:51-52)
Delivered: tre righe "PATH=$VERILATOR_BIN:$PATH" (prova1.sh:7, esegui.sh:10, esegui.sh:11), una riga che scrive la versione; G5 4-8 h e U5c parte 2 4-8 h in margine.py e margine.dati, etichette in margine.awk, uscite rifatte
Plan items: 2 DONE (versione.txt esiste; conti del margine), 0 PARTIAL, 1 NOT DONE (un altro Verilator vero non si può usare)
Diff read: full (7 file di codice e dati, 9 hunk; più PIANO-v4.md e RISULTATI-UVM.md come contratto)
Undeclared behavior changes: con VERILATOR_BIN impostato, la variabile arriva anche al wrapper di Verilator e ne cambia il binario lanciato (non dichiarato da nessuna parte)
NOT DONE: "un altro Verilator con VERILATOR_BIN=<cartella>" — con un Verilator vero ogni chiamata esce con 126 (cattura 002); vedi rilievo 1
```

## Step 2-3.5. Checklist, diff e gate

- Checklist (PR type: mixed → tutte le categorie, nessuna saltata). Pass 1: SQL & Data Safety — niente SQL, nessun
  dato; Race Conditions — nessuna concorrenza nuova (le compilazioni restano in fila); LLM Output Trust Boundary —
  nessun LLM; Shell Injection — `PATH=$VERILATOR_BIN:$PATH` non è valutato come comando, la variabile è dell'operatore
  sulla sua macchina: nessuna iniezione; `margine.py` non chiama la shell; Enum & Value Completeness — `PIANO_B_5B`
  (py) e le righe `b5` (dati) hanno gli stessi 3 elementi (G5, U5c parte 2, P2): completo; **Gate Integrity —
  rilievo 1** (l'opzione dichiarata non fa quello che dice e lo script esce con 0); Approval Classes and Data Repairs —
  `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (base remota non risolvibile senza fetch): **copertura
  mancante, non un "passato"**. Pass 2: Async/Sync Mixing, Column/Field Name Safety, LLM Prompt Issues, Time Window
  Safety, Timing-Dependent Tests, Keyboard-Count Test Loops, View/Frontend — soggetto assente nel diff; Dead Code &
  Consistency — nessun numero di versione o changelog; Completeness Gaps — **rilievo 1** (prova solo con un finto) e
  **rilievo 2** (cartella relativa); Type Coercion at Boundaries — `margine.awk` legge i campi con `-F';'` come numeri,
  coerente con `margine.dati`; Distribution & CI/CD Pipeline — nessun CI toccato; Repo Conventions & Platform Fit —
  gli script seguono lo stile di quelli accanto (`ambiente.sh`, un riassunto per passo in `log/`).
- Step 2.5 (bot di revisione): nessuna PR, niente da leggere.
- Step 3.5 gate (`gstack-gate-diff 61bd6b0` sui percorsi del bersaglio): `GATE_SUMMARY listed=0 eligible=0
  inspected=0 unread=0 tagged={} unmatched=12`.
- Termini vietati (`gstack-banned-terms`): nessuno. Learnings (`gstack-learnings-search`): nessuno. Aside
  (`NEEDS_ASIDE: Linux`): fonti pubbliche lette con WebFetch/curl, query senza nomi del progetto.
- Sweep laterale (altri posti con lo stesso schema): `grep -rn VERILATOR_BIN lab/ docs/` → codice in `prova1.sh:7` ed
  `esegui.sh:10-11`; commenti in `prova1.sh:2`, `esegui.sh:3`, `esegui.sh:9`; testo in `RISULTATI-UVM.md:51` e
  `PIANO-v4.md:478`; poi i rapporti di revisione. Nessun altro script del repo usa quel nome; i commenti vanno
  corretti insieme al codice.

## Step 4. Passata critica

**Rilievo 1 — [CRITICAL] (confidence: 10/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:10` (anche `prova1.sh:7`,
`esegui.sh:11`) — `VERILATOR_BIN` è già la variabile che Verilator legge come nome del suo binario: con un Verilator
vero l'opzione fa fallire ogni chiamata (uscita 126) e `versione.txt` resta vuoto.** Voto del progetto: **ALTO**.

Righe citate:
```
esegui.sh:10      ( source /home/claude/strumenti/ambiente.sh; if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi; verilator --version > "$LOG/versione.txt" )
prova1.sh:7       if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi   # Verilator compilato a parte (PIANO-v4, U5c parte 1)
bin/verilator:219 my $basename = ($ENV{VERILATOR_BIN}
```
Innesco: l'uso scritto, `VERILATOR_BIN=/cartella/bin bash esegui.sh <W>` (`RISULTATI-UVM.md:51`). Traccia: la variabile
è esportata (è nell'ambiente di chi lancia); `verilator` è lo script Perl; alla r. 219 prende `VERILATOR_BIN` come nome
del binario, non trova `<sua cartella>//cartella/bin` eseguibile, ripiega sul valore così com'è e fa `exec` della
cartella → `Can't exec "/home/claude/strumenti/inst/bin": Permission denied`, `uscita 126` (cattura 002). La versione
va in `versione.txt` solo da stdout, l'errore va a schermo: 0 byte. Il riassunto dello script esce comunque con 0.
Con il percorso del binario al posto della cartella il wrapper rilancia se stesso (controllo di profondità
`VERILATOR_RUNNING`, r. 32-43). La prova scritta nel piano ("provato con un `verilator` finto") non poteva vedere il
guasto: il finto è uno script bash che non legge la variabile (cattura 001 passa).
Perché ALTO per il progetto e non CRITICO: 0 €, guasto rumoroso nei log, il passo non si fa oggi (ultimo tag 5.054),
fuori dal cammino critico, correzione di poche righe; ma la correzione del rilievo del giro 2 non lo chiude e il piano
dice "provato". Per gstack è CRITICAL: "Broken CLI/API contract (bad flag/arg, exit 0 on err)".

**Rilievo 2 — [CRITICAL] (confidence: 8/10) `lab/rtl-fpga/mercato/uvm/esegui.sh:11` — con una cartella relativa
l'esempio di controllo usa un altro Verilator.** Voto del progetto: **BASSO**.

Riga citata:
```
esegui.sh:11  ( cd ex && source /home/claude/strumenti/ambiente.sh && if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi && T0=$(date +%s) && \
```
Innesco: `VERILATOR_BIN=vb/bin` con `vb/bin` dentro `W`. Traccia: `esegui.sh:5` fa `cd "$W"`; la riga 10 risolve
`vb/bin` da `W`; la riga 11 fa prima `cd ex`, poi cerca `vb/bin` in `W/ex`, dove non c'è, e il `PATH` ripiega su
`/home/claude/strumenti/inst/bin/verilator` (cattura 004: `riga 10: vb/bin/verilator`, `riga 11:
/home/claude/strumenti/inst/bin/verilator`). Silenzioso. BASSO per il progetto perché l'uso scritto è con un percorso
assoluto (`/cartella/bin`); per gstack resta CRITICAL (difetto di comportamento verificato, mai declassato a
INFORMATIONAL). Stessa correzione del rilievo 1.

**Controllo prima del "pulito" sugli altri file:** `margine.py`, `margine.awk`, `margine.dati` e le due uscite: nessun
difetto. Sentinelle: nessuna; effetti collaterali: nessuno (stampa soltanto); ordine: invariato; le due vie hanno i
dati separati (dizionario in Python, file per awk) e danno gli stessi numeri (cattura 003). Il commento di
`margine.py` dice "dopo G4, G5, N5 e la correzione del convertitore" ma la correzione del convertitore non ha ore nei
conti: coerente con il piano, che la dà "da stimare" (la nota manca solo nella riga del totale del piano: B6 in `05`,
non è codice).

**Preesistente, non contato:** `esegui.sh` esce con 0 anche quando tutte le compilazioni falliscono (nessun `set -e`
né controllo delle uscite, già prima del commit); i riassunti in `log/` riportano le uscite.

## Step 4.5. Review Army (10 specialisti, applicati in questa istanza)

Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.

| Specialista | Esito |
|---|---|
| security | NO FINDINGS (la variabile è dell'operatore; nessun segreto, nessuna rete, nessun permesso nuovo) |
| data-migration | NO FINDINGS (nessuno schema né dato salvato) |
| api-contract | 1 rilievo: il contratto dell'opzione (`RISULTATI-UVM.md:51-52`) non regge con un Verilator vero = stessa causa del rilievo 1 |
| design | NO FINDINGS (nessuna interfaccia) |
| performance | NO FINDINGS (3 righe di shell e un conto) |
| state-machines | NO FINDINGS (`SCOPE_STATE_MACHINE=false`; nessuno stato) |
| testing | 1 rilievo: l'unica prova dell'opzione usa un finto che non legge `VERILATOR_BIN`, quindi non copre il caso vero = stessa causa del rilievo 1 |
| maintainability | 1 consiglio: la regola "cartella davanti nel PATH" ripetuta in 3 punti con 3 cartelle di lavoro diverse (causa del rilievo 2) |
| simplification | 1 consiglio: risolvere la cartella una volta all'inizio di `esegui.sh`, prima del `cd "$W"`, e passarla già assoluta a `prova1.sh` (meno righe ripetute) |
| cross-cutting | conferma che il nome della variabile si scontra con lo strumento in tutti e tre i punti; nessuna altra interazione |

```
SPECIALIST REVIEW: 1 findings (1 critical, 0 informational) from 10 specialists

[CRITICAL] (confidence: 10/10, specialist: testing) lab/rtl-fpga/mercato/uvm/esegui.sh:10 — l'opzione è provata solo con un verilator finto che non legge VERILATOR_BIN; con un Verilator vero ogni chiamata esce con 126
  Fix: rifare la prova con un Verilator vero in un'altra cartella, dopo aver cambiato il nome della variabile
  MULTI-SPECIALIST CONFIRMED (testing + api-contract + cross-cutting); stessa causa del rilievo 1 della passata critica
[ADVISORY] (confidence: 8/10, specialist: maintainability) lab/rtl-fpga/mercato/uvm/esegui.sh:10 — regola del PATH ripetuta in 3 punti (esegui.sh:10, :11, prova1.sh:7) con cartelle di lavoro diverse
  Fix: una sola risoluzione all'inizio di esegui.sh
[ADVISORY] (confidence: 7/10, specialist: simplification) lab/rtl-fpga/mercato/uvm/esegui.sh:11 — stessa logica in tre righe
  Fix: variabile resa assoluta una volta, passata a prova1.sh

PR Quality Score: 8.0/10
```
`quality_score = max(0, 10 - (1 × 2 + 0 × 0,5)) = 8,0`. Simplification: nessun `lines_removable` dichiarato.

## Step 4.7. Exploratory QA

## Exploratory QA and Verification Results

| Field | Value |
|---|---|
| Date / branch / revision | 19/12/2026 / claude/agenti / `8aa7aca` (copia in `/tmp/gp3/clone`; HEAD del ramo `3cc9a6d`, file del bersaglio uguali) |
| Caller / authority / depth | review, report-only (nessuna scrittura nel repo oltre ai 3 rapporti); 4 catture |
| Surfaces / scope | CLI: `esegui.sh` / `prova1.sh` con e senza `VERILATOR_BIN`; programma `margine.py` / `margine.awk` |
| Runtime / native tools | bash, Verilator 5.054 (`/home/claude/strumenti/inst/bin`), Python 3 (`-I`), awk, bun 1.4.4 per `gstack-qa-evidence` |
| Fixture ownership / destinations | `/tmp/gp3/` (mia: copia del banco `W`, `finto/bin/verilator`, `log*`); nessun altro processo toccato |
| Probe budget / guarded command time / stop reason | 12 prove / ~2 min (la 002 con `timeout 120` e `ulimit -v 4000000`) / COMPLETE |

### Contract outcomes

| Contract and source | Exact probe / evidence | Expected → observed | Outcome |
|---|---|---|---|
| un altro Verilator con `VERILATOR_BIN=<cartella>` (`RISULTATI-UVM.md:51`), caso finto | cattura 001: `LOG=/tmp/gp3/logQ1 VERILATOR_BIN=/tmp/gp3/finto/bin bash esegui.sh /tmp/gp3/W` | 5 chiamate al finto, versione finta → `rc=0`, `Verilator 9.999 finto`, 5 | pass (ma il finto non legge la variabile) |
| stesso contratto, Verilator vero | cattura 002: `VERILATOR_BIN=/home/claude/strumenti/inst/bin ... esegui.sh /tmp/gp3/W` | compilazione e versione → `rc=0`, `versione.txt` 0 byte, `Can't exec ... Permission denied`, `uscita 126` | **fail** |
| `margine.py` = `margine.awk` = uscite salvate | cattura 003 | `TRE_UGUALI` → `TRE_UGUALI` | pass |
| stesso Verilator alle righe 10 e 11 con cartella relativa | cattura 004 (righe 10-11 con `command -v verilator`) | stesso percorso → `vb/bin/verilator` contro `/home/claude/strumenti/inst/bin/verilator` | **fail** |

### Findings

#### ISSUE-001: l'opzione `VERILATOR_BIN` rompe il Verilator vero

- Classification / severity: PRODUCT DEFECT; CRITICAL (gstack), ALTO (progetto).
- Intended contract and source: `RISULTATI-UVM.md:51-52`, `PIANO-v4.md:478`: con `VERILATOR_BIN=/cartella/bin` gli
  script usano quel Verilator e ne scrivono la versione.
- Reproduction: `/tmp/gp3`; copia del banco in `W`; `LOG=/tmp/gp3/logQ2 VERILATOR_BIN=<cartella di un Verilator vero>
  bash esegui.sh /tmp/gp3/W`.
- Observed: `rc=0`; `versione.txt` 0 byte; `obj_core.txt` e `obj_ex.log`: `uscita 126`.
- Evidence: `/tmp/gp3/Q2.out`, `/tmp/gp3/logQ2/`; `bin/verilator` r. 219.
- Diagnosis / next action: nome della variabile già usato da Verilator; rimedio sotto (Fix-First).

#### ISSUE-002: cartella relativa risolta in due posti diversi

- Classification / severity: PRODUCT DEFECT; CRITICAL (gstack), BASSO (progetto).
- Intended contract and source: stesso Verilator in tutto il giro (`RISULTATI-UVM.md:51-52`).
- Reproduction: `VERILATOR_BIN=vb/bin` con `vb/bin` dentro `W`; righe 10 e 11 di `esegui.sh`.
- Observed: `riga 10: vb/bin/verilator`, `riga 11: /home/claude/strumenti/inst/bin/verilator`.
- Evidence: cattura 004.
- Diagnosis / next action: `cd ex` prima del `PATH=`; stessa correzione di ISSUE-001.

### Discoveries and permanent tests

- [checkpoint 002](/tmp/gp3/qa/exploration-002.json) — dopo la 001 (finto: passa) l'ipotesi "il wrapper legge
  `VERILATOR_BIN`" ha portato alla prova con il Verilator vero.
- [checkpoint 003](/tmp/gp3/qa/exploration-003.json) — dopo la 002 (fail) il controllo dei conti del margine.
- [checkpoint 004](/tmp/gp3/qa/exploration-004.json) — dopo la 003 la prova della cartella relativa.

(I checkpoint stanno fuori dal repo, in `/tmp/gp3/qa/`, perché il compito permette solo tre file nel repo; `/tmp`
non è permanente. `gstack-qa-evidence materialize`: `status complete`, verdetto `fail`.)

| Hypothesis / discovery | Native test or proposed case | Red evidence before repair | Green + original + adjacent evidence | Parent disposition |
|---|---|---|---|---|
| il wrapper legge `VERILATOR_BIN` | integrazione: `esegui.sh` con una copia di `inst/` in un'altra cartella (Verilator vero) | cattura 002: 126, 0 byte | non eseguito (nessuna correzione applicata); rimedio provato a parte: `FNX_VERILATOR_DIR` → `--version` 5.054, `--lint-only` uscita 0 | proposta (report-only) |
| cartella relativa risolta due volte | integrazione: stessa prova con cartella relativa | cattura 004 | non eseguito | proposta (report-only) |

### Coverage limits and cleanup

Nessuna compilazione con un Verilator più nuovo (non esiste). La cattura 004 replica le righe 10-11 con
`command -v` invece di lanciare `verilator`. `APPROVAL_SOURCE_UNAVAILABLE` (base remota). Lasciati in `/tmp/gp3/`: la
copia del banco, i log e i checkpoint (miei, nessun processo in corsa). Nessuna prova creata nel repo.

## Step 4.8. Edge-case audit

Preflight: `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`; nessuna passata Codex. Modo della skill con
`--all-specialists`: sottoagente; Agent assente in questa istanza → audit fatto qui (difensivo e "chaos engineer").

```
EDGE-CASE AUDIT (inline):
- [FIXABLE] esegui.sh:10, prova1.sh:7, esegui.sh:11 — variabile con lo stesso nome di quella di Verilator: ogni chiamata vera esce con 126. Severity: High  Blocks: yes
- [FIXABLE] esegui.sh:11 — cartella relativa risolta dopo `cd ex`: Verilator diverso, in silenzio. Severity: Low  Blocks: no
- [INVESTIGATE] esegui.sh:10 — `verilator --version > file` senza `2>&1`: quando il Verilator non parte il file è vuoto e l'errore va perso fra l'output a schermo. Severity: Low  Blocks: no (parte del rimedio del rilievo 1)
- [INVESTIGATE] cartella senza `verilator` dentro: il PATH ripiega su 5.054 in silenzio (nessun controllo che la cartella contenga un eseguibile). Severity: Medium  Blocks: no (parte del rimedio del rilievo 1)
Recommendation: Fix the VERILATOR_BIN name at esegui.sh:10 because with a real Verilator every call exits 126 and the documented option cannot work.
```
Per la skill i FIXABLE sono CRITICAL: coincidono con i rilievi 1 e 2 (una causa = un rilievo); i due INVESTIGATE sono
dentro il rimedio del rilievo 1, non rilievi a parte.

```
EDGE-CASE AUDIT SYNTHESIS (always-on, 6 lines):
════════════════════════════════════════════════════════════
  High confidence (found by multiple sources): rilievo 1 (passata critica + testing + api-contract + cross-cutting + edge-case)
  Unique to the parent checklist/specialists: consigli di maintainability e simplification
  Unique to Claude edge-case audit: 2>&1 mancante; cartella senza eseguibile (dentro il rimedio 1)
  Unique to Codex: — (non installato)
  Review sources (models unknown unless reported): parent checklist/specialists ✓  Claude edge-case audit ✓ (in questa istanza)  Codex ✗
════════════════════════════════════════════════════════════
```

## Confidence calibration e gate di precisione

`gstack-review-precision gate --repo /tmp/gp3/clone --read-only --format text --diff-base 61bd6b0` sui 2 candidati,
uscita copiata:
```
Pre-Landing Review: 2 issues (2 critical, 0 informational)
[CRITICAL] (confidence: 10/10, blocking: yes) lab/rtl-fpga/mercato/uvm/esegui.sh:10 (also: lab/rtl-fpga/mercato/uvm/prova1.sh:7, lab/rtl-fpga/mercato/uvm/esegui.sh:11) — VERILATOR_BIN is also the environment variable that the Verilator wrapper reads as the name of verilator_bin; set to a directory it makes every real verilator call exec the directory and fail with exit 126, and versione.txt stays empty
[CRITICAL] (confidence: 8/10, blocking: yes) lab/rtl-fpga/mercato/uvm/esegui.sh:11 — a relative VERILATOR_BIN is resolved after cd ex, so the control example uses the Verilator of installa.sh while versione.txt and prova1.sh use the other one
```
Tutti e due tenuti (confidenza ≥ 7).

## Step 5. Fix-First (raccomandazioni, non applicate)

Sessione spawned e compito "solo tre file": niente AUTO-FIX; ogni correzione è una raccomandazione per la sessione
principale (deciso da Claude, da rivedere). Step 5.0 (riuso di codice condiviso): non c'è una funzione comune da
riusare fra i due script; la risoluzione unica della cartella in `esegui.sh` è il riuso possibile.

```
Pre-Landing Review: 2 issues (2 critical, 0 informational)

**AUTO-FIXED:**
- nessuno (report-only)

**NEEDS INPUT:**
- [lab/rtl-fpga/mercato/uvm/esegui.sh:10, :11, prova1.sh:7] VERILATOR_BIN è letto da Verilator: con un Verilator vero ogni chiamata esce con 126 e versione.txt resta vuoto
  Recommended fix: un nome che Verilator non legge (es. FNX_VERILATOR_DIR); all'inizio di esegui.sh, prima del cd "$W", renderlo assoluto e controllare che contenga un verilator eseguibile (se no, uscire con errore); "verilator --version > versione.txt 2>&1"; correggere RISULTATI-UVM.md:51-52 e PIANO-v4.md:478; rifare la prova con un Verilator VERO in un'altra cartella (es. una copia di inst/), non con un finto
- [lab/rtl-fpga/mercato/uvm/esegui.sh:11] cartella relativa risolta dopo cd ex
  Recommended fix: chiuso dalla risoluzione unica della cartella sopra
```

Voto del progetto: rilievo 1 **ALTO**, rilievo 2 **BASSO**. Totale: **CRITICO 0, ALTO 1, MEDIO 0, BASSO 1** →
**NON PULITO**.

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)

## Step 5.8. Registro (non salvato)

Il compito vieta altre scritture; comando per la sessione principale:

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"review","timestamp":"2026-12-19T12:00:00Z","status":"issues_found","issues_found":2,"critical":2,"informational":0,"quality_score":8.0,"specialists":{"dispatched":["security","data-migration","api-contract","design","performance","state-machines","testing","maintainability","simplification","cross-cutting"],"inline":true},"findings":[{"path":"lab/rtl-fpga/mercato/uvm/esegui.sh","line":10,"severity":"CRITICAL","action":"open"},{"path":"lab/rtl-fpga/mercato/uvm/esegui.sh","line":11,"severity":"CRITICAL","action":"open"}],"commit":"3cc9a6d","completed":true,"converged":true,"cycles":1}'`

Edge-case audit (non salvato): `{"skill":"edge-case-audit","source":"in-host","phase":"edge-case","completed":true,"converged":true,"commit":"3cc9a6d"}`.

Learning proposto (non salvato): `{"skill":"review","type":"pitfall","key":"verilator-bin-env","insight":"VERILATOR_BIN is read by the verilator wrapper as the binary name; never use it as a custom directory variable, and test PATH overrides with a real Verilator, not a fake script","confidence":9,"source":"observed","files":["lab/rtl-fpga/mercato/uvm/esegui.sh","lab/rtl-fpga/mercato/uvm/prova1.sh"]}`.

## Revisore esterno

La skill `review` non ne lancia uno; per CLAUDE.md serve comunque un'altra istanza di Claude con solo i file e la
domanda. In questa istanza lo strumento Agent non c'è: **va lanciato dalla sessione principale**. Codex: non
installato.

## Esito

Skill `review` (full review, `--all-specialists`, specialisti ed edge-case audit applicati in questa istanza):
2 difetti verificati (CRITICAL per gstack). Voto del progetto: CRITICO 0, ALTO 1, MEDIO 0, BASSO 1. **NON PULITO.**
I file del margine (`margine.py`, `margine.awk`, `margine.dati`, uscite) sono puliti.

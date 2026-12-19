# review (full, tutti gli specialisti), giro 4, su EMULATORI.md e conti (19/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`
  (parte su dimensione del diff, Codex e audit), e gli specialisti `testing.md`, `maintainability.md`, `reliability.md`,
  `cross-cutting.md`, `targeted.md`, `simplification.md` (gli altri — api-contract, data-migration, performance,
  security, state-machines, testing-reliability — applicati con le categorie già lette ai giri 2-3, `04-…`, `06-…`).
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (182 righe) e i programmi in
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk` e le 4 uscite), HEAD
  `d69c5078`. Diff del giro: `git diff 0eed4c76 d69c5078` (12 file, +497 −66). Base scelta dal compito, non `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati dal
  compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere stato; il
  compito permette di scrivere solo i due rapporti). Agent tool assente in questa istanza: specialisti e audit dei casi
  limite fatti **in linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step
  4.7): nessuna app; al suo posto rieseguiti i comandi del documento e i conti in un terzo modo. Domande interattive
  saltate: raccomandazione scelta, **deciso da Claude, da rivedere**. Copie in `/tmp/gs4/`.
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO** (gli stessi B1 e B2 di `07-plan-ceo-review-giro4.md`).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correggere EMULATORI.md con i rilievi del giro 3 (messaggio del commit d69c5078)
Plan: rilievi del giro 3 in gstack/05, 06 e revisore-esterno.md (giro 3)
Delivered: banco_uvm.* e uscite tolti; §1 punti 2 e 4, §2, §3.1, §3.2, §4, §6 corretti; conti.py/.awk e uscite con la
           data di Rizzatti; tre rapporti del giro 3
Plan items: 1 ALTO, 1 MEDIO, 1 BASSO (gstack) + 1 ALTO, 1 MEDIO, 1 BASSO (revisore): tutti applicati
Diff read: full (12 file)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/`). Tutte le categorie della checklist girano.

## Step 4 — Passata critica (checklist)

Comandi eseguiti (copie in `/tmp/gs4/lab`):
```
$ cd /tmp/gs4/lab
$ python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c && awk -f costo_test.awk > d \
  && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d && diff c uscita_costo_test.txt \
  && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
Terzo modo, indipendente (`bc`, `/tmp/gs4/conti/rifai.sh` → `uscita_rifai.txt`): 228,31/342,47/570,78 $/h;
14,41-36,03 volte la f2; per test 0,286-1,668 (solo f2), 0,337-5,005 (f2, con hardware), 0,117-0,680 (prezzo medio),
0,137-2,041 (prezzo medio, con hardware); Mentor 177,6/247,5/490,4/391,3/58,4/273,6/290,0/269,0/170,6; Amdahl
1,67/0,56/0,20%; Etched 2,5; Metrics 2,40; capacità ZeBu 2,5-10, Palladium 20-50 M$. **Tutti uguali** a `uscita.txt`
e `uscita_costo_test.txt` e ai numeri del documento (`:39`, `:62-64`, `:98-100`, `:158`).

Pass 1 (SQL, concorrenza, uscita di LLM, shell injection, enum, gate): **non applicabile** (nessun `subprocess`,
`eval`, test, CI o soglia di gate nel diff; il diff toglie due programmi e le loro uscite, che non erano test).
Pass 2: nessun async, ORM, frontend, CI. **Completeness Gaps:** B2 (ipotesi del conto non scritte nel programma).
**Repo Conventions:** coppia `.py` + `.awk` con uscite salvate: ok. **Sideways sweep:** cercato
`banco_uvm` in tutto il repo (`grep -rn banco_uvm --include=*.md --include=*.py --include=*.awk`): compare solo nei
rapporti `gstack/0x` e in `revisore-esterno.md` (storia), nessun riferimento vivo; cercate le frasi tolte
(`almeno`, `0,68-1,70`, `tre cose`, `circa 2019`, `meno di 10`) nel documento: nessuna.

## Step 4.5 — Specialisti (in linea)

`Dispatching 0 specialists` come sotto-agenti (Agent tool assente): tutti applicati in linea.

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni) | NO FINDINGS: "non è deciso" regge in tutti i casi limite (vedi 4.8) |
| testing / testing-reliability | NO FINDINGS: ogni numero ha il secondo modo (`.awk`) e ora un terzo (`bc`) |
| maintainability | B2: correzione del giro 3 nel documento, non nel commento di `costo_test.py`; B1: etichetta mancante |
| cross-cutting | NO FINDINGS in più: §1 punto 3, §3.2 punto 1 e §4 dicono la stessa cosa sul banco |
| security | NO FINDINGS (`grep -niE "key|token|secret|password"` sui file: niente di sensibile) |
| performance, data-migration, api-contract, state-machines, design, targeted | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS (il diff toglie codice; programmi di 10-46 righe) |

## Step 4.8 — EDGE-CASE AUDIT (inline)

Casi limite sulla frase nuova "il costo per test contro l'emulatore non è deciso" (`:61-68`, `:100-101`):
(a) N = 1, banco portato: 0,12-0,68 volte noi (emulatore più economico); (b) N > 1: ancora più economico;
(c) banco che pesa tutto, emulatore e noi frenati allo stesso modo: rapporto = costi orari, 5,88-14,70 volte noi
al prezzo medio (`rifai.sh`), diviso N; (d) hardware da pagare: 0,14-2,04. Il segno cambia fra (a) e (c): "non è
deciso" è giusto, e "non è un argomento che possiamo usare" pure. (e) 2.304 utenti è il massimo di Palladium Z1 GXL
(9,2 miliardi di porte, scheda Cadence): il documento scrive "arriva a", non lo usa come N tipico. Nessun rilievo.
Codex: non lanciato (vietato) → copertura esterna mancante.

## Verifica delle citazioni (rilette in questo giro)

- Scheda Palladium Z1 (WebFetch): "supporting a single user or up to 2304 simultaneous users"; "industry-best 4MG
  job-size granularity" → `:65-66` uguale.
- DVCon Mentor (WebFetch): "demands two separate hierarchies—one synthesizable and the other untimed"; "assertions, and
  constraint-solving consume around 10% of the simulation run-time"; "prevents overall testbench acceleration speed-up
  from reaching even a factor of 10"; "you get a 5X speed-up over simulation", con "80% … design and 20% on the
  testbench" → `:158` uguale.
- SemiAnalysis: "Every Palladium system pulls $2-3M in annual software licensing…", "$3-5M annual
  software/maintenance fees per system", "The 5-7 year depreciation schedule…", "$50M of Palladium systems",
  "$1.5B+", "55-60%", "35-40%" → `:39`, `:92`, `:94`, `:100` uguali.
- Semiconductor Engineering 29/10/2020: Pippin (HPE) "You have to keep the emulator busy.", "Unless you are constantly
  feeding jobs…"; Labib (Arteris IP) "24 x 7 running regressions", "many configurations simultaneously emulating on the
  same hardware", "about a million dollars for an average starting configuration" → `:40`, `:93`, `:115` uguali.
- White paper Cadence: "peak project needs exceed available emulation capacity", "tens of thousands of small or medium
  size compute nodes may be needed", "Approximately 59%", codice "08/19" → `:47`, `:111`, `:138-139` uguali.
- Repo: `MERCATO.md:252` (5,55), `:276-282` (S_c 0,76-11,46; 1,30 con G 20,6), `:293` (1,58 e 2,43), `:301-304` (L*
  3,61-9,10; "in regressione il cliente C perde…"), `:338` (N5 5,84-7,19), `:378-379` (DSim fino al 1/9/2026);
  `uscita_costo.txt:21` (3.61), `:15` (9.10), `:60`; `ANALISI.md:50-63` (21,6-50,4; compilazione aperta sui blocchi);
  `STIMA.md:19,30` (15 su 19; 1,4-2,1 con UVM). Tutte dicono quello che dice il documento.

## Rilievi

### B1 — BASSO — `EMULATORI.md:101`: riga senza etichetta STIMATO

- **Prova:** `sed -n 101p EMULATORI.md | grep -o "MISURATO\|STIMATO\|DICHIARATO\|RIPORTATO"` → solo `DICHIARATO`
  (Palladium Z1). "il costo per test si divide per N" è un ragionamento; la colonna "Etichetta e fonte" non lo etichetta.
- **Correzione:** aggiungere "STIMATO (N lavori uguali alla stessa velocità)" nella terza colonna.

### B2 — BASSO — `lab/rtl-fpga/mercato/emulatori/costo_test.py:1-5`, `costo_test.awk:1`: ipotesi del conto non scritte

- **Prova:** `grep -n -i "tutto\|intero\|banco\|lavori\|N " costo_test.py costo_test.awk uscita_costo_test.txt`
  trova solo `costo_test.py:1` ("Costo per lo STESSO test"), `:5` (ammortamento), `:8` (ciclo sui prezzi) e
  `costo_test.awk:2` (`BEGIN {`): nessuna riga su "un test occupa tutto l'emulatore" né su "banco già portato", che il
  documento ora mette come condizione del numero (`:61-62`, `:100`).
- **Correzione:** una riga di commento in `costo_test.py` e `costo_test.awk` con le due ipotesi (STIMATO); uscite
  invariate, `diff` da rifare.

## Pre-Landing Review

```
PR type: mixed
Pre-Landing Review: 2 issues (0 critical, 2 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (B1, B2)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:101 — "si divide per N" senza etichetta STIMATO
  Recommended fix: "STIMATO" nella terza colonna
- [INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/mercato/emulatori/costo_test.py:1 — ipotesi N = 1 e banco portato non scritte nel programma
  Recommended fix: commento con le due ipotesi in .py e .awk

Gate edits: none: nessun test, CI o soglia di gate nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```
Correzioni non applicate: il compito vieta di toccare EMULATORI.md e i programmi. Registro gstack (`gstack-review-log`)
non scritto: **not persisted**. Stato: **PULITO (0 CRITICO, 0 ALTO), revisione completa in linea; copertura esterna
(Codex, sotto-agenti) mancante**.

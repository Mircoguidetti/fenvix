# review (full, tutti gli specialisti), giro 5, su EMULATORI.md e conti (19/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/manifest.json`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/plan-completion.md` (parte su scoperta del piano ed estrazione), e gli
  specialisti `api-contract.md`, `cross-cutting.md`, `data-migration.md`, `maintainability.md`, `performance.md`,
  `reliability.md`, `security.md`, `simplification.md`, `state-machines.md`, `targeted.md` (`testing.md` e
  `testing-reliability.md` applicati con le categorie lette ai giri 2-4, `04-…`, `06-…`, `08-…`).
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (184 righe) e i programmi in
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk` e le 4 uscite), HEAD
  `9b8da0d4`. Diff del giro: `git diff d69c5078 9b8da0d4` (8 file, +481 −20). Base scelta dal compito, non `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati dal
  compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere stato; il
  compito permette di scrivere solo i due rapporti). Agent tool assente in questa istanza: specialisti e audit dei casi
  limite fatti **in linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step
  4.7): nessuna app; al suo posto rieseguiti i comandi del documento e i conti in un terzo modo. Domande interattive
  saltate: raccomandazione scelta, **deciso da Claude, da rivedere**. Copie in `/tmp/gs5/`.
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO** (gli stessi M1, M2, B1 di `09-plan-ceo-review-giro5.md`).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correggere EMULATORI.md con i medi e bassi del giro 4 (messaggio del commit 9b8da0d4)
Plan: rilievi del giro 4 in gstack/07, 08 e revisore-esterno.md (giro 4)
Delivered: §1 punti 1-2, §2 (riga Spesa del mercato, caso A, caso B), §3.2, §4 webinar; costo_test.py/.awk con caso B
           e ipotesi; uscite; tre rapporti del giro 4
Plan items: revisore 2 MEDIO + 3 BASSO, gstack 2 BASSO: tutti applicati nel documento; B1 del revisore non nei programmi
Diff read: full (8 file)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

Plan completion audit: not run as plan file (nessun `Plan:` legato al ramo); fonti dell'intento: commit e rapporti del
giro 4. PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/`). Tutte le categorie della checklist girano.

## Step 4 — Passata critica (checklist)

Comandi eseguiti (copie in `/tmp/gs5/lab`):
```
$ cd /tmp/gs5/lab
$ python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c && awk -f costo_test.awk > d \
  && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d && diff c uscita_costo_test.txt \
  && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
Terzo modo, indipendente (`bc`, formula per porta-ora: costo annuo / (8760 × 1e9) × 20e6 / velocità / costo nostro;
`/tmp/gs5/rifai.sh` → `/tmp/gs5/uscita_rifai.txt`): caso B 0,005720-0,033365 e 0,006741-0,100094 (solo f2),
0,002333-0,013607 e 0,002749-0,040821 (prezzo medio). **Uguali** a `uscita_costo_test.txt:5-8` e ai numeri del
documento (`:66` "0,002-0,04", `:103` "0,0023-0,0136", "0,0027-0,041", "al massimo 0,10").

Pass 1 (SQL, concorrenza, uscita di LLM, shell injection, enum, gate): **non applicabile** (nessun `subprocess`,
`eval`, test, CI o soglia di gate nel diff). **Enum & Value Completeness**, letto come "nuovo valore attraverso ogni
consumatore": il valore nuovo è l'attribuzione "utente anonimo che stava valutando Metrics" (giro 4 B1). Consumatori
cercati con `grep -rn "cliente" lab/rtl-fpga/mercato/emulatori/` e `grep -n "Metrics" EMULATORI.md`: 4 righe nei
programmi e uscite non aggiornate, e `:161` → **B1**.
Pass 2: nessun async, ORM, frontend, CI. **Completeness Gaps:** B1. **Repo Conventions:** coppia `.py` + `.awk` con
uscite salvate: ok. **Sideways sweep:** "stessa fonte" cercato nel documento (`grep -n "stessa fonte\|stesso white\|stesso utente"`): `:96` (M2);
`:93` ("la stessa fonte usa $50M", dentro la riga SemiAnalysis, giusto); `:139` ("stesso white paper": il white paper
Cadence di `:113`, giusto); `:145` ("stesso utente", deepchip di `:136`, giusto). "nessuna fonte" cercato: `:50` (M1);
`:49` (quanto spesso si va nel cloud), `:123` e `:169` (tempo di attesa), `:151` (test spostati in simulazione): ancora
veri, la fonte nuova non dà né tempi né spostamenti verso la simulazione.

## Step 4.5 — Specialisti (in linea)

`Dispatching 0 specialists` come sotto-agenti (Agent tool assente): tutti applicati in linea.

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni) | M1: una frase del §1 ("nessuna fonte lo dice") smentita da una fonte; le conclusioni della tabella §1 reggono |
| testing / testing-reliability | NO FINDINGS: ogni numero ha il secondo modo (`.awk`) e un terzo (`bc`) |
| maintainability | B1: correzione del giro 4 nel documento, non nei commenti e nelle uscite di `conti.*` |
| cross-cutting | M2: la riga nuova `:94` è finita fra la prima riga SemiAnalysis e `:96`, che dice "stessa fonte" ma sta sotto `:95` (SemiEngineering 2020) |
| security / targeted (money, gate, auth, secret) | NO FINDINGS (`grep -niE "key|token|secret|password"` sui file: niente; nessuna spesa né gate) |
| performance, data-migration, api-contract, state-machines, design | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS (programmi di 17-46 righe; il caso B riusa le variabili del caso A) |

## Step 4.8 — EDGE-CASE AUDIT (inline)

Sulla frase nuova "sui test della nostra taglia l'emulatore costa meno di noi" (`:61-69`, `:103`):
(a) emulatore usato meno del 100%: il costo per test si divide per l'uso; il massimo del caso B (0,0408) arriva a 1
solo con uso sotto il **4,1%**; (b) "sistema" più piccolo di 1 miliardo di porte (il software SemiAnalysis è "per
system"): con l'hardware per porta invariato, il caso B arriva a 1 solo sotto **14 milioni di porte**
(`uscita_rifai.txt`: 13,99), meno del test stesso; (c) l'emulatore va più veloce su un blocco che sul SoC di Samsung
usato per 21,6-50,4: il costo scende; (d) banco UVM non portato: il documento lo scrive come non misurato.
(e) Uso dei valori minimi e massimi: `lo` prende il software basso con la velocità alta, `hi` il contrario, come nel
caso A: estremi corretti. Nessun rilievo sul conto. Codex: non lanciato (vietato) → copertura esterna mancante.

## Verifica delle citazioni (rilette in questo giro, WebFetch)

- deepchip 580-02: autore anonimo ("The Black Panther"), "are not running production projects with the simulator
  today", "being able to scale to thousands of simulations in parallel", "But as you move into heavy verification you
  may want 100's of licenses …", "Current pricing is $.04 per minute per simulation job." → `:48`, `:136`, `:145`
  uguali; programmi no (B1).
- SemiEngineering 27/05/2021: "Hardware-assisted verification spending in Q4 2018 was larger than RTL simulation,
  according to Siemens EDA."; "… RTL simulation was a bit less than $140 million per quarter …"; "… growing at a 14%
  to 15% CAGR." → `:94` uguale.
- SemiEngineering 29/10/2020: "about a million dollars for an average starting configuration", "You have to keep the
  emulator busy.", "the box can be kept busy 24 x 7 running regressions." → `:95`, `:117` uguali; "$1.5B", "55-60%",
  "35-40%": NOT PRESENT → M2.
- SemiAnalysis: "Hardware emulation alone is a $1.5B+ market."; "Cadence Palladium 55-60% share, Synopsys ZeBu 35-40%";
  "$2-3M", "$3-5M", "The 5-7 year depreciation schedule" → `:93`, `:96`, `:102` uguali.
- Webinar Synopsys: titolo "Cloud-Scale Emulation for Fast-Moving Startups"; "consumption-based model" → `:150`, `:159`.
- Scheda Palladium Z1: "industry-best 4MG job-size granularity"; per gli utenti lo strumento dà "as many as 2304" e,
  in un altro passo, "up to 2304"; massimo 9,2 miliardi di porte (GXL). Non confrontabile byte per byte; non è rilievo.
- Fonte nuova: Tech Design Forums 28/10/2021 (vedi M1).
- Repo: `MERCATO.md:252` (5,55), `:276-282` (S_c 0,76-11,46), `:301-304` (L* 3,61-9,10), `:338` (N5 5,84-7,19),
  `:378-379` (DSim 1/9/2026); `uscita_costo.txt:34,47` (0,59, 0,58), `:60` (1,58; 2,43); `ANALISI.md:50-52`
  (21,6-50,4); `PREZZI.md:135` (lr10 circa 20 M porte, §2.3), `:116` (Metrics, §2.2); `PIANO-v4.md` §9 voce 10 (P3);
  `REVISIONE.md:46,104-111` (NeuReality, Akeana, SiMa.ai). Tutte dicono quello che dice il documento.

## Rilievi

### M1 — MEDIO — `EMULATORI.md:50`: "STIMATO: nessuna fonte lo dice" è smentito

- **Prova:** [Tech Design Forums, "Emulation's scheduling challenge", 28/10/2021](https://www.techdesignforums.com/?p=10441)
  (panel DVCon Europe, RIPORTATO, clienti), WebFetch 3 volte con le stesse frasi: "Smaller jobs may be on a batch
  schedule to get on the system when they can."; "When a 5 billion-gate design comes on, it scatters the smaller
  ones," said Starr (AMD); "You need to displace the smaller jobs to make way."; Ullah (SiFive) noted, "You will never
  have enough emulators."; "A cloud or burst model is something the industry clearly needs," Starr said. Non è nel
  repo (`grep -rln techdesignforums docs/ studi/` → solo `memo-debug-v4.md:30`, articolo diverso `?p=9464`).
- **Correzione:** `:50` → RIPORTATO (AMD, SiFive, 2021) per "i lavori piccoli vanno in batch e vengono spostati dai
  grandi"; "quanto spesso" resta non misurato. Riga nuova in §3.1; in `:121-127` e `:149-152` aggiungere che anche i
  clienti chiedono emulatore "burst". Gli esiti della tabella §1 non cambiano.

### M2 — MEDIO — `EMULATORI.md:96`: "stessa fonte" punta a SemiEngineering 2020, che non ha quei numeri

- **Prova:** `:95` è SemiEngineering 29/10/2020; WebFetch di quella pagina: "$1.5B", "55-60%", "35-40%" NOT PRESENT.
  I numeri sono in SemiAnalysis (frasi sopra). Già così dal giro 1.
- **Correzione:** "RIPORTATO, SemiAnalysis (prima riga della tabella)".

### B1 — BASSO — `lab/rtl-fpga/mercato/emulatori/conti.py:45`, `conti.awk:34`, `uscita.txt:31`, `uscita_awk.txt:31`; `EMULATORI.md:161`

- **Prova:** `grep -rn "cliente" lab/rtl-fpga/mercato/emulatori/` → "(RIPORTATO da un cliente, deepchip ESNUG 580)" nelle 4
  righe; il documento dice ora "utente anonimo che stava valutando Metrics". `:161` "Metrics (migliaia di lavori)"
  attribuisce a Metrics l'obiettivo dell'utente.
- **Correzione:** "RIPORTATO da un utente anonimo che lo valutava" nei programmi; rigenerare le uscite e rifare i
  `diff`; `:161` "un utente di Metrics (migliaia di lavori, come obiettivo)".

Nota fuori bersaglio: `PREZZI.md:116` e `MERCATO.md:271` etichettano i 2,40 $/h DICHIARATO; la pagina li dà
dall'utente → RIPORTATO. Non conta nell'esito.

## Pre-Landing Review

```
PR type: mixed
Pre-Landing Review: 3 issues (0 critical, 3 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 0 ALTO, 2 MEDIO (M1, M2), 1 BASSO (B1)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:50 — "nessuna fonte lo dice" smentito da Tech Design Forums 2021 (AMD, SiFive)
  Recommended fix: RIPORTATO con le frasi; riga in §3.1
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:96 — "stessa fonte" rimanda a SemiEngineering 2020, i numeri sono di SemiAnalysis
  Recommended fix: nominare SemiAnalysis
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/emulatori/conti.py:45 — "RIPORTATO da un cliente" rimasto (anche conti.awk:34, uscita.txt:31, uscita_awk.txt:31, EMULATORI.md:161)
  Recommended fix: "utente anonimo che lo valutava"; rigenerare le uscite

Gate edits: none: nessun test, CI o soglia di gate nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```
Correzioni non applicate: il compito vieta di toccare EMULATORI.md e i programmi. Registro gstack (`gstack-review-log`)
non scritto: **not persisted**. Stato: **PULITO (0 CRITICO, 0 ALTO), revisione completa in linea; copertura esterna
(Codex, sotto-agenti) mancante**.

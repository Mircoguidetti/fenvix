# review (full, tutti gli specialisti), giro 2, su EMULATORI.md e conti (19/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti:** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md` (parte
  sull'audit nativo e sui modi di Codex), `sections/plan-completion.md`, `sections/shared-code-reuse.md`,
  `sections/manifest.json`, e i 12 file di `specialists/` (api-contract, cross-cutting, data-migration, maintainability,
  performance, reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (164 righe) e i programmi
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk`, `uscita.txt`,
  `uscita_awk.txt`, `uscita_costo_test.txt`, `uscita_costo_test_awk.txt`), HEAD `d025af93`. Diff del giro:
  `git diff ea2bb190 d025af93` (12 file, +498 −54). Base scelta dal compito, non `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit (vietati dal compito);
  `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`, `gstack-next-version`,
  `gstack-approval-classes` (possono scrivere file di stato; il compito permette di scrivere solo i due rapporti).
  Agent tool assente in questa istanza: specialisti e audit dei casi limite fatti **in linea**, uno per uno; copertura
  indipendente degli specialisti **mancante**. QA esplorativa (Step 4.7): nessuna app; al suo posto rieseguiti i comandi
  del documento. Domande interattive saltate: raccomandazione scelta, **deciso da Claude, da rivedere**.
- **Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO** (stesse cause di `03-plan-ceo-review-giro2.md`, ritrovate
  qui sul diff e sui programmi).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correggere EMULATORI.md con i rilievi del giro 1 (messaggio del commit d025af93)
Plan: rilievi del giro 1 in gstack/01, 02 e revisore-esterno.md
Delivered: documento corretto, costo_test.py/.awk con uscite, riga Rizzatti in conti.py/.awk, tre rapporti
Plan items: 7 rilievi gstack + 12 del revisore esterno; tutti applicati tranne "prezzo d'affitto" (A3 giro 1, parte) e
            l'etichetta Metrics nei programmi (B4 revisore, parte): vedi R2, R4
Diff read: full (12 file)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/`). Tutte le categorie della checklist girano.

## Step 4 — Passata critica (checklist)

Comandi eseguiti (copie in `/tmp/gs2/`):
```
$ cd lab/rtl-fpga/mercato/emulatori
$ python3 -I conti.py > /tmp/gs2/a; awk -f conti.awk > /tmp/gs2/b
$ python3 -I costo_test.py > /tmp/gs2/c; awk -f costo_test.awk > /tmp/gs2/d
$ diff a b; diff a uscita.txt; diff b uscita_awk.txt; diff c d; diff c uscita_costo_test.txt; diff d uscita_costo_test_awk.txt
TUTTI_UGUALI
```
Ingressi di `costo_test.py` controllati: 2e6/8760 = 228 e 5e6/8760 = 571 $/h (`uscita.txt:8,10`); 21,6-50,4
(`ANALISI.md:50`); 15,84 e 23 $/h "sopra i 15,84 $/h" (`PREZZI.md:37-38`); 2,5-50 M$ (`uscita.txt:2,4`). La coppia
min/max è presa giusta (min = software basso / velocità alta; max = software alto / velocità bassa).

Pass 1 (SQL, concorrenza, uscita di LLM, shell injection, enum, gate): **non applicabile** (nessun `subprocess`,
`eval`, test, CI o soglia nel diff). Pass 2: nessun async, ORM, frontend, CI. **Completeness Gaps:** il caso "stesso
banco UVM" manca dal conto per test (R1); il prezzo d'affitto manca dai punti aperti (R2). **Repo Conventions:** coppia
`.py` + `.awk` con uscite salvate, come il resto del repo: ok.

## Step 4.5 — Specialisti (in linea)

| Specialista | Esito |
|---|---|
| reliability (correttezza dei conti e delle conclusioni) | R1 (conclusione oltre il caso coperto dal conto), R3 (frase che contraddice la sua lista) |
| testing / testing-reliability | R1: nessun programma copre il caso "stesso banco" su cui poggia §1 punto 3 |
| maintainability | R4: etichetta Metrics diversa fra documento e programmi; commento di `costo_test.py:5` superato (R4) |
| cross-cutting | R2: correzione del giro 1 applicata a metà |
| security | NO FINDINGS (`grep -niE "key|token|secret|password"` sui file: niente di sensibile) |
| performance, data-migration, api-contract, state-machines, design, targeted | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS (programmi di 10-46 righe) |

`Dispatching 0 specialists` come sotto-agenti (Agent tool assente): tutti applicati in linea.

## Step 4.8 — EDGE-CASE AUDIT (inline)

Casi limite cercati sulle conclusioni: (a) il banco cambia (sintetizzabile → UVM non riscritto): trovato R1; (b)
l'emulatore è pieno e il test va in affitto: trovato R2; (c) più lavori sulla stessa macchina: già scritto nel documento
(`:85`), vale anche come limite del mio conto in R1; (d) S_c sotto 1: già scritto (`:55`). Codex: non lanciato
(vietato) → copertura esterna mancante.

## Rilievi

### R1 — ALTO — `EMULATORI.md:56-58` (e `:86`, `costo_test.py:3`): "non siamo più economici dell'emulatore sullo stesso test" vale solo col banco riscritto
- **Prova:** il conto usa 21,6-50,4, velocità del solo chip (`ANALISI.md:50-51`: Palladium Z2 600-1.400 kHz contro 27,8
  kHz). Lo stesso documento (`:142`, Mentor DVCon, riletto con WebFetch): "Unless reduced, this overhead prevents overall
  testbench acceleration speed-up from reaching even a factor of 10", rispetto alla "pure simulation". E `:59-61` vende
  i test con "un banco UVM da riscrivere per l'acceleratore". Con lo stesso banco: emulatore ≤ 10 × simulatore, noi =
  S_c × simulatore, quindi emulatore/noi per test ≥ C_emu × S_c / (10 × P). Programma `/tmp/gs2/conti/banco_uvm.py`,
  rifatto in `banco_uvm.awk` (diff vuoto):
  ```
  f2 + prezzo medio 23: S_c 0.76: emulatore/noi per test >= 0.45-1.12
  f2 + prezzo medio 23: S_c 1.58: emulatore/noi per test >= 0.93-2.32
  f2 + prezzo medio 23: S_c 2.43: emulatore/noi per test >= 1.43-3.57
  f2 + prezzo medio 23: emulatore piu' caro di noi per ogni S_c >= 1.70 (software 2 M$) / 0.68 (5 M$)
  ```
  Controesempio: a S_c = 2,43 (pareggio del gruppo C, `uscita_costo.txt:60`) l'emulatore con lo stesso banco costa almeno
  1,43 volte noi per test, quindi "Quindi non si vende 'costiamo meno dell'emulatore'" è falso per quel caso. Fratello:
  §1 non riporta che con l'hardware ammortizzato il segno non è deciso (0,14-2,04, `:86`). Limite: stesso modello di
  `costo_test.py` (sistema intero per un test); con più lavori insieme il costo dell'emulatore per test scende.
- **Correzione:** dividere il §1 punto 2 fra "banco riscritto" (0,12-0,68; 0,14-2,04 con l'hardware) e "stesso banco UVM"
  (≥ 0,45-3,57 secondo S_c; costiamo meno sopra S_c ≈ 1,7); aggiungere `banco_uvm.py/.awk` con le uscite; in §1 punto 4
  e §5 scrivere che S_c decide anche questo.
- Severità nella scala gstack: non è un difetto di codice (i programmi danno il numero giusto per il loro caso);
  nella scala del progetto è ALTO perché chiude un argomento di vendita senza dato (CLAUDE.md, "mai ritirare ... senza
  dato verificato").

### R2 — MEDIO — `EMULATORI.md:63-72` e `:147-155`: il prezzo d'affitto chiesto dal giro 1 è caduto
- **Prova:** `grep -n "affitt\|noleg" EMULATORI.md` → solo righe 41 e 42. Correzione A3 del giro 1: "e, per il costo, un
  prezzo di affitto dell'emulatore". Il documento (`:131-132`) dice che a emulatore pieno si vende emulatore in affitto;
  `PREZZI.md:32` "prezzo orario pubblico di Palladium e ZeBu" cercato e non trovato; `REVISIONE.md:198` "S3. Prezzo
  contro il noleggio".
- **Correzione:** riga in §5: "prezzo di un'ora di Palladium Cloud / ZeBu Cloud: non pubblico; resta non noto; è il
  confronto giusto quando l'emulatore del cliente è pieno".

### R3 — BASSO — `EMULATORI.md:114`: "l'emulatore pieno è solo uno [dei tre motivi], e non il più grande"
- **Prova:** i tre motivi di `:116-129` sono banco e compilazione, tipo di lavoro, picchi di licenze ("non
  sull'emulatore"); nessuno è l'emulatore pieno, e "non il più grande" non ha fonte.
- **Correzione:** "Le fonti danno tre motivi, e nessuno è l'emulatore pieno:".

### R4 — BASSO — etichette: ammortamento e Metrics
- **Prova:** `costo_test.py:5` "ammortamento 5-7 anni: ipotesi (STIMATO), non letta in una fonte" e `EMULATORI.md:86`
  "(ipotesi)", ma SemiAnalysis (WebFetch): "The 5-7 year depreciation schedule creates a financial commitment."
  `EMULATORI.md:118` "RIPORTATO da un cliente" contro `conti.py:45`, `conti.awk:34`, `uscita.txt:31`,
  `uscita_awk.txt:31` "DICHIARATO da un cliente".
- **Correzione:** "5-7 anni (RIPORTATO, SemiAnalysis)"; RIPORTATO anche nei programmi e nelle uscite.

### R5 — BASSO — `EMULATORI.md:71-72`: "la nostra compilazione è già misurata più lenta di Verilator"
- **Prova:** `ANALISI.md`: Verilator "circa 377 s per una (STIMATO)"; le nostre parti "vengono da corse diverse, quindi
  vale l'ordine di grandezza".
- **Correzione:** "stimata più lenta (5,84-7,19 volte, ordine di grandezza)".

(Conteggio: 4 BASSO, come B1-B4 del rapporto 03: R4 ammortamento = B1, R4 Metrics = B2, R3 = B3, R5 = B4.)

## Verifica delle citazioni (quelle che tornano)

Repo: 5,55 (`MERCATO.md:252`), 2,43 e 1,58 (`MERCATO.md:293`, `uscita_costo.txt:60`), 0,76-11,46 (`MERCATO.md:278-281`),
N5 (`MERCATO.md:338`), §7 punti 3 e 4 (`MERCATO.md:377-381`), DSim 1/9/2026 (`MERCATO.md:378`), 21,6-50,4 e 800 M$
(`ANALISI.md:42,50`), NeuReality, SiMa.ai, Akeana (`REVISIONE.md:46,104-110`), 23 $/h sopra f2 (`PREZZI.md:37`).
Web (WebFetch): SemiAnalysis ("$2-3M", "$3-5M", "$50M" come esempio, "5-7 year depreciation"); SemiEngineering 2020
(Pippin e Labib, frasi uguali; "about a million dollars" riferito a sistemi di emulazione); DVCon ("even a factor of
10", rispetto alla simulazione pura; il banco va diviso in HVL/HDL); PDF Wilson 2024 (le due frasi ci sono). Frasi del
giro 0 che contraddicono le correzioni: nessuna rimasta (grep "Sbagliato", "decide da solo", "almeno 228",
"differenza di costo è grande": 0).

## Pre-Landing Review

```
PR type: mixed
Pre-Landing Review: 5 issues (0 critical, 5 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 1 ALTO (R1), 1 MEDIO (R2), 4 BASSO (R3, R4 x2, R5)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:56 — costo per test valido solo col banco riscritto
  Recommended fix: dividere i due casi, aggiungere banco_uvm.py/.awk
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:147 — manca il prezzo d'affitto fra i punti aperti
  Recommended fix: riga in §5
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:114 — frase in contraddizione con la lista
- [INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/emulatori/costo_test.py:5 e conti.py:45 — etichette
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:71 — "misurata" invece di "stimata"

Gate edits: none: nessun test, CI o soglia nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```
Correzioni non applicate: il compito vieta di toccare EMULATORI.md e i programmi. Stato: **NON PULITO, revisione
completa in linea; copertura esterna (Codex, sotto-agenti) mancante**.

# review (full, tutti gli specialisti), giro 3, su EMULATORI.md e conti (19/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/plan-completion.md` (parte sulla ricerca del piano e sulle voci), e i file di `specialists/` (cross-cutting e
  testing letti in questo giro; gli altri 10 — api-contract, data-migration, maintainability, performance, reliability,
  security, simplification, state-machines, targeted, testing-reliability — applicati con le categorie già lette al giro 2,
  `04-review-giro2.md`).
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (184 righe) e i programmi in
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk`, `banco_uvm.py`,
  `banco_uvm.awk` e le 6 uscite), HEAD `0eed4c76`. Diff del giro: `git diff d025af93 0eed4c76` (13 file, +551 −28).
  Base scelta dal compito, non `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati dal
  compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere stato; il
  compito permette di scrivere solo i due rapporti). Agent tool assente in questa istanza: specialisti e audit dei casi
  limite fatti **in linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step 4.7):
  nessuna app; al suo posto rieseguiti i comandi del documento. Domande interattive saltate: raccomandazione scelta,
  **deciso da Claude, da rivedere**.
- **Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO** (stesse cause di `05-plan-ceo-review-giro3.md`, ritrovate
  qui sui programmi e sul diff).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correggere EMULATORI.md con i rilievi del giro 2 (messaggio del commit 0eed4c76)
Plan: rilievi del giro 2 in gstack/03, 04 e revisore-esterno.md (giro 2)
Delivered: documento corretto, banco_uvm.py/.awk con uscite, etichette in conti/costo_test, tre rapporti
Plan items: 2 ALTO, 3 MEDIO, 9 BASSO del giro 2; tutti applicati; Rizzatti solo in §2 (B1); banco_uvm applicato ma con
            ipotesi che non reggono (R1, R2)
Diff read: full (13 file)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/`). Tutte le categorie della checklist girano.

## Step 4 — Passata critica (checklist)

Comandi eseguiti (copie in `/tmp/gs3/lab`):
```
$ cd /tmp/gs3/lab
$ python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c && awk -f costo_test.awk > d \
  && python3 -I banco_uvm.py > e && awk -f banco_uvm.awk > f && diff a b && diff a uscita.txt && diff b uscita_awk.txt \
  && diff c d && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && diff e f \
  && diff e uscita_banco_uvm.txt && diff f uscita_banco_uvm_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
Ingressi di `banco_uvm.py` controllati: 2e6/8760 e 5e6/8760 (come `costo_test.py`); 38,84 = 15,84 + 23 (`PREZZI.md:37`);
S_c 0,76, 1,58, 2,43, 5,22, 11,46 (`MERCATO.md:276-293`); soglia = 10·P/C, che dà 1,70 e 0,68 come scritto.
L'aritmetica è giusta; i rilievi sono sulle ipotesi (R1, R2).

Pass 1 (SQL, concorrenza, uscita di LLM, shell injection, enum, gate): **non applicabile** (nessun `subprocess`, `eval`,
test, CI o soglia di gate nel diff). Pass 2: nessun async, ORM, frontend, CI. **Completeness Gaps:** il conto per test
non tiene conto dei lavori che condividono l'emulatore (R1). **Repo Conventions:** coppia `.py` + `.awk` con uscite
salvate: ok. **Sideways sweep:** la stessa ipotesi "un test = tutto il sistema" è anche in `costo_test.py` (banco
riscritto), ma lì la condivisione rende l'emulatore ancora più economico e la conclusione del documento ("non siamo più
economici") resta vera: nessun rilievo in più.

## Step 4.5 — Specialisti (in linea)

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni dai conti) | R1: soglia valida solo con un lavoro; R2: 10× usato fuori dal suo campo |
| testing / testing-reliability | R1, R2: nessun programma copre il caso condiviso né il limite di Amdahl; rifatti in `/tmp/gs3/conti` |
| maintainability | R3 (B1): correzione della data fatta in un punto su sei |
| cross-cutting | R1: il documento cita la condivisione in §3.1 e l'avvertenza a `:61-62`, ma la conclusione di `:69-70` la ignora |
| security | NO FINDINGS (`grep -niE "key|token|secret|password"` sui file: niente di sensibile) |
| performance, data-migration, api-contract, state-machines, design, targeted | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS (programmi di 5-46 righe) |

`Dispatching 0 specialists` come sotto-agenti (Agent tool assente): tutti applicati in linea.

## Step 4.8 — EDGE-CASE AUDIT (inline)

Casi limite cercati sul conto nuovo: (a) emulatore condiviso da N lavori → R1; (b) banco che pesa meno del 10% del
simulatore (S_c alto) → R2; (c) chip piccolo (lr10, 20 M porte, `PREZZI.md:135`) su un emulatore da centinaia di milioni
di porte → R1; (d) S_c sotto 1 → nel modello del repo l'emulatore con lo stesso banco non può essere più di 2,33 volte
più veloce di noi (R2), quindi con un solo lavoro resta più caro: il documento dà un limite più debole, non sbagliato;
(e) noi su f2.6xlarge invece di f2.48xlarge → P scende al massimo di 8 volte, N sale a decine o migliaia: non cambia R1.
Codex: non lanciato (vietato) → copertura esterna mancante.

## Rilievi

### R1 — ALTO — `EMULATORI.md:67-70` (e `:80`, `:103`, `banco_uvm.py:6`): la soglia "S_c sopra 0,68-1,70" vale solo se un test tiene tutto l'emulatore

- **Prova:** `banco_uvm.py:6` `C = (2e6/8760, 5e6/8760)  # $/h solo software, stesso modello di costo_test.py (sistema
  intero)`; `banco_uvm.py:2` lo dice ("se piu' lavori girano insieme sull'emulatore il suo costo per test scende").
  Le fonti dicono che più lavori girano insieme: Cadence 16/11/2015 (PR Newswire, DICHIARATO) "With the ability to
  execute up to 2304 parallel jobs with 4 million gate granularity"; pagina Cadence Palladium (DICHIARATO) "Up to 8
  concurrent users per system" (Z3 System Studio); `EMULATORI.md:114,117` (condivisi; "many configurations
  simultaneously emulating on the same hardware"); `PREZZI.md:126-127` blocchi di 32 M porte; `PREZZI.md:135` lr10 circa
  20 M porte. Programma `/tmp/gs3/conti/condiviso.py`, rifatto in `condiviso.awk` (diff vuoto):
  ```
  N 2: a S_c 2.43 emulatore/noi >= 0.7142-1.7855; emulatore piu' caro solo per S_c >= 1.36-3.40
  N 8: a S_c 2.43 emulatore/noi >= 0.1786-0.4464; emulatore piu' caro solo per S_c >= 5.44-13.61
  N 144: a S_c 2.43 emulatore/noi >= 0.0099-0.0248; emulatore piu' caro solo per S_c >= 97.99-244.97
  ```
  Controesempio: 2 lavori, software 2 M$, S_c 2,43 (> 1,70): l'emulatore costa 0,71 volte noi per test, contro
  "è più caro di noi per ogni S_c sopra 0,68-1,70" (`:68`). Con 8 utenti la soglia (5,44-13,61) supera quasi tutto
  l'intervallo 0,76-11,46 di `MERCATO.md` §6.
- **Correzione:** soglia "per un test che occupa tutto l'emulatore", moltiplicata per N con N lavori; per chip della
  taglia di lr10 l'emulatore condiviso costa meno di noi con ogni S_c del repo; "costiamo meno dell'emulatore" non è un
  argomento generale; la porta resta il tempo (giro 1). In §1 punto 4 S_c non decide più il costo contro l'emulatore.
  Aggiungere `condiviso.py/.awk` con le uscite.
- Severità nella scala gstack: non è un difetto di codice (il programma fa il conto che dice); nella scala del progetto è
  ALTO perché apre un argomento di vendita che le fonti del documento stesso smentiscono.

### R2 — MEDIO — `banco_uvm.py:3-5` e `EMULATORI.md:103`: il "meno di 10 volte" di Mentor usato dove il modello di S_c lo esclude

- **Prova:** DVCon (WebFetch): il limite viene dal banco ("foreign code, assertions, constraint solving") a circa il 10%
  del tempo di Questa. Nel modello di `MERCATO.md:259-268` (banco b = 20% o 50% di Verilator multithread, uguale nei due
  simulatori), a S_c 11,46 il banco è il 3,7% del simulatore a pagamento: Amdahl permette 26,7× , non 10×. Programma
  `/tmp/gs3/conti/amdahl.py`, rifatto in `amdahl.awk` + `amdahl2.awk` (diff vuoto):
  ```
  b 0.2 G20.6 GEM media: S_c 11.45, banco 3.7% del simulatore, Amdahl emu <= 26.7x sim; banco_uvm.py >= 6.73-16.82; Amdahl >= 2.52-6.29
  emulatore piu' caro di noi (stesso banco, prezzo medio) solo se lo condividono meno di 2.52-10.29 lavori
  ```
  Controesempio: `:103` "6,74-16,84 a S_c 11,46" come minimo; nel modello il minimo è 2,52-6,29. Negli altri 7 punti del
  modello la formula del documento dà un limite più basso di quello di Amdahl (giusto ma debole).
- **Correzione:** limite T_emu ≥ banco (Amdahl), che con un solo lavoro dà emulatore/noi ≥ 2,52-10,29 per ogni S_c;
  togliere "6,74-16,84"; scrivere che decide N, non S_c.

### R3 — BASSO — `EMULATORI.md:115`, `conti.py:12-13`, `conti.awk:10`, `uscita.txt:6`, `uscita_awk.txt:6`: Rizzatti "circa 2019"

- **Prova:** `grep -n Rizzatti`: `:99` "pubblicato il 24/02/2023" (correzione del giro 2), le altre 5 righe "circa 2019".
- **Correzione:** stessa data ovunque; uscite rigenerate.

## Verifica delle citazioni (quelle che tornano)

Repo: L* 3,61-9,10 (`MERCATO.md:301`, `uscita_costo.txt:15,21`); frase sulla regressione (`MERCATO.md:304`); 5,55
(`:252`); 0,76-11,46 (`:276-281`); 1,58 e 2,43 con w = 0,25 (`:293`, `uscita_costo.txt:60`); ESSENT e Snyder a parte
(`:298`); N5 (`:338`) e "corse diverse", "377 s (STIMATO)" (`ANALISI.md:66-68`); PIANO-v4 P3 e §9 (`:569-576`, `:667`);
PREZZI §2.2 e §2.3 (`:106`, `:123`); REVISIONE S3 (`:198`). Web: SemiAnalysis ("$2-3M", "$3-5M", "The 5-7 year
depreciation schedule"); webinar Synopsys ("consumption-based model", nessun prezzo); DVCon (10× con il banco non
ridotto). Errore massimo delle 8 righe di Mentor che tornano: Memory Controller 58,4 contro 60, 2,67% (`uscita.txt`):
"2,7%" giusto.

## Pre-Landing Review

```
PR type: mixed
Pre-Landing Review: 3 issues (0 critical, 3 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 1 ALTO (R1), 1 MEDIO (R2), 1 BASSO (R3)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:68 — soglia S_c contro l'emulatore valida solo con un lavoro sulla macchina
  Recommended fix: soglia × N; "la porta è il tempo"; condiviso.py/.awk
- [INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/mercato/emulatori/banco_uvm.py:5 — 10× di Mentor usato con banco al 3,7%
  Recommended fix: limite di Amdahl (T_emu >= banco)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:115 — data di Rizzatti non corretta qui e nei programmi

Gate edits: none: nessun test, CI o soglia di gate nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```
Correzioni non applicate: il compito vieta di toccare EMULATORI.md e i programmi. Stato: **NON PULITO, revisione
completa in linea; copertura esterna (Codex, sotto-agenti) mancante**.

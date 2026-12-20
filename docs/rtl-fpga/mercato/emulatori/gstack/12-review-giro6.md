# review (full, tutti gli specialisti), giro 6, su EMULATORI.md e conti (20/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/manifest.json`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/plan-completion.md`, `sections/shared-code-reuse.md`, e gli specialisti
  `api-contract.md`, `cross-cutting.md`, `data-migration.md`, `maintainability.md`, `performance.md`,
  `reliability.md`, `security.md`, `simplification.md`, `state-machines.md`, `targeted.md`, `testing.md`,
  `testing-reliability.md`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (190 righe) e i programmi in
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk` e le 4 uscite).
  Diff del giro: `git diff 9b8da0d4 8c2f6d47 -- docs/rtl-fpga/mercato/emulatori lab/rtl-fpga/mercato/emulatori`
  (8 file, +513 −13). HEAD del ramo `7b24fd96`, uguale a `8c2f6d47` per questi file. Base scelta dal compito, non
  `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati
  dal compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere stato;
  il compito permette di scrivere solo i due rapporti). Strumento Agent assente: specialisti e audit dei casi limite
  fatti **in linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step 4.7):
  nessuna app; al suo posto rieseguiti i comandi del documento e i conti in un terzo modo. Domande interattive
  saltate: raccomandazione scelta, **deciso da Claude, da rivedere**. Copie in `/tmp/gs6/`.
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO** (gli stessi M1, B1, B2 di `11-plan-ceo-review-giro6.md`).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correzioni del giro 5 (messaggio del commit 8c2f6d47: fonte AMD/SiFive, Olix e Fractile, attribuzioni)
Plan: rilievi del giro 5 in gstack/09, 10 e revisore-esterno.md (giro 5)
Delivered: §1 tabella righe 2 e 4, §1 punti 1-2, §2 riga mercato, §3.1 riga e "Cosa ne esce", §4 riga Metrics;
           conti.py/.awk e uscite; tre rapporti del giro 5
Plan items: revisore 1 ALTO + 1 MEDIO + 2 BASSO, gstack 2 MEDIO + 1 BASSO: tutti applicati; resti in M1, B1, B2
Diff read: full (8 file)
Undeclared behavior changes: none (nessun codice di prodotto toccato)
```

Plan completion audit: nessun `Plan:` legato al ramo; fonti dell'intento: commit e rapporti del giro 5.
PR type: **mixed** (Markdown sotto `docs/` + Python/awk sotto `lab/`). Tutte le categorie della checklist girano.

## Step 4 — Passata critica (checklist)

```
$ cd /tmp/gs6/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
Terzo modo (`/tmp/gs6/rifai.sh`, `bc`, porta-ora): caso A 0,116631-0,680350 e 0,137458-2,041052 (prezzo medio),
0,285982-1,668233 e 0,337051-5,004701 (solo f2); caso B 0,002332-0,013607 e 0,002749-0,040821 (prezzo medio),
0,005719-0,033364 e 0,006740-0,100094 (solo f2). **Uguali** a `uscita_costo_test.txt:1-8` e a `EMULATORI.md:69-71`,
`:105-106`. L* del diff (`:59-60`): `uscita_costo.txt:21` 3.61, `:15` 9.10, `:33` 58.78, `:27` 189.60: uguali.

Pass 1 (SQL, concorrenza, uscita di LLM, shell injection, gate): **non applicabile** (nessun `subprocess`, `eval`,
test, CI o soglia di gate). **Enum & Value Completeness**, letto come "valore nuovo attraverso ogni consumatore": i
valori nuovi sono la fonte AMD/SiFive e gli esempi Olix e Fractile. Consumatori cercati con
`grep -n "nessuna fonte\|stessa fonte\|da un cliente\|700\|Fractile\|Olix"`: `:52` → **M1**; `:50` → **B1**;
`:42` → **B2**; `:49`, `:129`, `:137`, `:157`, `:175` ancora veri. Etichetta "cliente" nei programmi:
`grep -rn "da un cliente" lab/rtl-fpga/mercato/emulatori/` → niente.
Pass 2: nessun async, ORM, frontend, CI. **Completeness Gaps:** B1, B2. **Repo Conventions:** coppia `.py` + `.awk`
con uscite salvate: ok. **Sideways sweep:** M1 cercato anche in §3.2 (`:137`, `:155-158`): lì il documento parla di
"spostati in simulazione", che la fonte non dice: giusto.

## Step 4.5 — Specialisti (in linea)

`Dispatching 0 specialists` come sotto-agenti (Agent assente): tutti applicati in linea.

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni) | M1: `:52` dice che nessuna fonte dice dove vanno i lavori spostati; la fonte di `:121` dice che aspettano in batch l'emulatore |
| testing / testing-reliability | NO FINDINGS: ogni numero ha il secondo modo (`.awk`) e un terzo (`bc`) |
| maintainability | NO FINDINGS (etichette nei programmi aggiornate e uscite rigenerate) |
| cross-cutting | B1 (taglia dei lavori piccoli inferita dentro una citazione), B2 (720 M$ fuori dall'intervallo 300-700) |
| security / targeted (money, gate, auth, secret) | NO FINDINGS (`grep -niE "key|token|secret|password"` sui file: niente; nessuna spesa né gate) |
| performance, data-migration, api-contract, state-machines, design | NO FINDINGS (nessun soggetto nel diff) |
| simplification | NO FINDINGS |

## Step 4.8 — EDGE-CASE AUDIT (inline)

Sulle frasi nuove del giro 5:
(a) "i lavori piccoli vengono spostati" (`:40`, `:50`): vero per la fonte; la taglia non è nella fonte (B1); dove
vanno: in coda (M1). (b) "cioè più emulatore a richiesta, non più simulazione" (`:129`): la fonte collega il "cloud or
burst model" all'emulazione ("users want burst access to cloud emulation", WebFetch): giusto. (c) L* con G 2,30
(`:59-60`): righe di sensibilità (`uscita_costo.txt:27,33`), non il caso base: il testo lo dice ("con G = 2,30 sale").
(d) Olix e Fractile: un annuncio non prova cosa c'è in casa, il testo lo dice. Ricerche contrarie (2 WebSearch su uso
percentuale e attese): nessuna fonte con numeri (SemiEngineering 26/10/2017: solo "10 to 15x better utilization",
DICHIARATO e relativo; blog Siemens 05/05/2026: niente). Codex: non lanciato (vietato) → copertura esterna mancante.

## Verifica delle citazioni (rilette in questo giro, WebFetch)

- Tech Design Forums `?p=10441` (Chris Edwards, 28/10/2021, panel DVCon Europe 26/10/2021): "Smaller jobs may be on a
  batch schedule to get on the system when they can."; "When a 5 billion-gate design comes on, it scatters the
  smaller ones"; "You need to displace the smaller jobs to make way."; "A cloud or burst model is something the
  industry clearly needs"; "You will never have enough emulators." → `:40`, `:50-51`, `:121`, `:126-129` uguali.
  Nessun tempo d'attesa, nessun passaggio in simulazione.
- SemiAnalysis: "Hardware emulation alone is a $1.5B+ market."; "Cadence Palladium 55-60% share, Synopsys ZeBu
  35-40%"; "$2-3M", "$3-5M", "The 5-7 year depreciation schedule" → `:39`, `:96`, `:99`, `:105` uguali.
- Repo: `ANALISI.md:35-36,42,105,108,199,248` (Fractile e Olix), `uscita_costo.txt` (L*), `MERCATO.md:300-301`,
  `PREZZI.md:273` (Olix DICHIARATO, Fractile RIPORTATO). Dicono quello che dice il documento.

## Rilievi

### M1 — MEDIO — `EMULATORI.md:52`: "dove vadano quei lavori nessuna fonte lo dice"

- **Prova:** la fonte citata a `:121` dice "Smaller jobs may be on a batch schedule to get on the system when they
  can." (WebFetch, 2 letture): i lavori piccoli restano in coda per l'emulatore. Non dice che vadano in simulazione.
- **Correzione:** "la fonte dice che i lavori piccoli aspettano in batch il loro turno sull'emulatore; quanto aspettano
  non è misurato, e che vadano in simulazione nessuna fonte lo dice (§3.2)". Rimando dal punto 3 (`:73-75`).

### B1 — BASSO — `EMULATORI.md:50`: "cioè della nostra taglia"

- **Prova:** la fonte dà solo "a 5 billion-gate design"; la taglia dei "smaller jobs" non c'è (WebFetch). La frase è
  dentro una citazione RIPORTATO, senza STIMATO.
- **Correzione:** "i lavori piccoli (fra cui quelli della nostra taglia, STIMATO)".

### B2 — BASSO — `EMULATORI.md:42`: Fractile 720 M$ fuori dall'intervallo non segnato

- **Prova:** riga "Le startup da 300-700 M$"; "Fractile (720 M$ di serie C)" senza nota, "Etched (800 M$, fuori
  dall'intervallo)" con nota. 720 > 700 (`ANALISI.md:42,199`).
- **Correzione:** "(720 M$ di serie C, appena sopra l'intervallo)".

## Pre-Landing Review

```
PR type: mixed
Pre-Landing Review: 3 issues (0 critical, 3 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 0 ALTO, 1 MEDIO (M1), 2 BASSO (B1, B2)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:52 — "dove vadano nessuna fonte lo dice" contro la frase AMD citata a :121 (aspettano in batch)
  Recommended fix: riscrivere come sopra
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:50 — "cioè della nostra taglia" non è nella fonte
  Recommended fix: "fra cui quelli della nostra taglia, STIMATO"
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:42 — Fractile 720 M$ fuori da 300-700 senza nota
  Recommended fix: "appena sopra l'intervallo"

Gate edits: none: nessun test, CI o soglia di gate nel diff (gstack-gate-diff non lanciato, vedi intestazione)
```

Correzioni non applicate: il compito vieta di toccare EMULATORI.md e i programmi. Registro gstack
(`gstack-review-log`): **not persisted**. Stato: **PULITO (0 CRITICO, 0 ALTO), revisione completa in linea; copertura
esterna (Codex, sotto-agenti) mancante**.

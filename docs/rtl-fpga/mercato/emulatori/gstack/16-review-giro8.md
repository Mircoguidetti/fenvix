# review (full, tutti gli specialisti), giro 8, sulle correzioni del giro 7 di EMULATORI.md (20/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/manifest.json`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/plan-completion.md`, `sections/shared-code-reuse.md`, e tutti gli
  `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance, reliability, security,
  simplification, state-machines, targeted, testing-reliability, testing).
- **Bersaglio:** `git diff d14c3d81 5b9bf4cb -- docs/rtl-fpga/mercato/emulatori`, solo il testo di `EMULATORI.md`
  (7 righe cambiate: `:25-26`, `:40`, `:43`, `:53`, `:78`, `:100`) e del registro `gstack/revisore-esterno.md` (+8,
  giro 7). Base scelta dal compito, non `origin/main`. Documento intero letto per le contraddizioni.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati dal
  compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere stato;
  il compito permette solo i due rapporti). Strumento Agent assente: specialisti e audit dei casi limite fatti **in
  linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step 4.7): nessuna app;
  al suo posto rieseguiti il comando del §6 e i conti a mano. Domande interattive saltate: raccomandazione scelta,
  **deciso da Claude, da rivedere**. Copie in `/tmp/gs8/`.
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** (lo stesso B1 di `15-plan-ceo-review-giro8.md`).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correzioni del giro 7 (commit 5b9bf4cb: "giro 7 pulito, correzioni dei bassi")
Plan: rilievi del giro 7 in gstack/13, 14 e revisore-esterno.md (giro 7)
Delivered: EMULATORI.md :25-26 (storia delle riletture), :40 e :100 (2-3 / 3-5 M$, rapporto non detto dalla fonte),
           :43 (Fractile §4.3), :53 e :78 ("possono aspettare"); revisore-esterno.md giro 7; rapporti 13 e 14
Plan items: gstack 1 BASSO + revisore 3 BASSO: 4 su 4 applicati (il primo incompleto: B1)
Diff read: full (4 file; bersaglio 2)
Undeclared behavior changes: none (nessun codice toccato)
```

Plan completion audit: nessun `Plan:` legato al ramo; fonti dell'intento: commit e rapporti del giro 7.
PR type: **docs-only** (solo Markdown sotto `docs/`). Categorie sempre eseguite: Gate Integrity (nessun test, CI o
soglia nel diff), Shell Injection (nessun codice), Completeness Gaps (B1), Distribution & CI/CD (niente), Repo
Conventions (rapporti numerati nella cartella `gstack/` come i giri prima: ok).
`Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum & Value
Completeness (letta come "valore nuovo attraverso ogni consumatore", sotto), Approval Classes, Async/Sync,
Column/Field, Dead Code, LLM Prompt, Time Window, Timing Tests, Keyboard Loops, Type Coercion, View/Frontend`.

## Step 4 — Passata critica

```
$ cd /tmp/gs8/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
Programmi non cambiati (`git diff --stat d14c3d81 5b9bf4cb -- lab` vuoto). 2-5 M$/anno resta coerente con `:100` (la
cifra alta viene da "software/maintenance") e con `:108` ("con la manutenzione nel tetto").

**Valore nuovo attraverso ogni consumatore:** (1) "la fonte non dice come le due cifre stanno insieme": consumatori di
2-3/3-5 M$ cercati con `grep -n "manutenzione\|solo software"`: `:40`, `:74`, `:100`, `:108`, `:110`: nessuno somma le
due cifre né dice che una comprende l'altra; coerenti. (2) "possono aspettare": `grep -n "aspett"`: `:53-54`, `:78`
cambiati; `:55` "Quell'attesa", `:179` (tempo non noto) coerenti; `:58`, `:77`, `:85`, `:183` usano "aspetta" in un
altro senso. (3) storia delle riletture `:25-26` → **B1**. (4) `ANALISI.md` §4.3: esiste e dice quello che `:43`
riporta (`ANALISI.md:197-203`).

**Sideways sweep** su B1: altre frasi sulla storia delle verifiche: `:185` (cadence.com e dvcon-proceedings.org, "due
istanze diverse (uguali)"): non smentita dal registro (giro 3: frasi DVCon e scheda Z1 rilette, uguali; giro 1: fonti
Cadence "giuste", `01-plan-ceo-review.md:158`). Solo `:25-26`.

## Step 4.5 — Specialisti (in linea)

`Dispatching 0 specialists` come sotto-agenti (Agent assente; con `--all-specialists` un diff docs-only di 14 righe
di testo nel bersaglio ne avrebbe mandati 0 lo stesso, salvo forzatura): tutti applicati in linea.

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni) | NO FINDINGS: le frasi nuove dicono quello che dicono le fonti (verifica sotto) |
| testing / testing-reliability | NO FINDINGS: numeri non cambiati; due modi (`.awk`) e un terzo a mano |
| maintainability | B1 (frase sulla storia delle verifiche incompleta) |
| cross-cutting | NO FINDINGS (nessuna contraddizione fra `:40`, `:100`, `:108` né fra `:53-55`, `:78-79` e §3.2) |
| security / targeted (money, gate, auth, secret) | NO FINDINGS (`grep -iE "^\+.*(api[_-]?key\|token\|secret\|password\|ghp_\|sk-)"` sul diff: 2 righe, solo il testo del comando nei rapporti del giro 7) |
| performance, data-migration, api-contract, state-machines, design, simplification | NO FINDINGS (nessun soggetto nel diff) |

## Step 4.8 — EDGE-CASE AUDIT (inline)

(a) "al giro 7 le frasi erano uguali alle fonti" (`:26`): il revisore del giro 7 ne ha rilette 4 fonti, gstack 9; le
altre principali le ho rilette io (sotto): tutte uguali, quindi la frase è vera nella sostanza; non conto un rilievo.
(b) "i revisori esterni dei giri 1-7 le hanno rilette": ogni giro del registro dice di aver riletto fonti; giusto.
(c) "possono aspettare" contro "may be": uguale nel senso. (d) B1. Codex: non lanciato (vietato) → copertura esterna
mancante.

## Verifica delle citazioni (rilette in questo giro, WebFetch)

- SemiAnalysis: "Every Palladium system pulls $2-3M in annual software licensing on top of the hardware investment.";
  "And $3-5M annual software/maintenance fees per system reinforce the vendor relationship."; lo strumento: "The
  article does not explain how the two figures relate. It never says whether the $3-5M includes the $2-3M" → `:40`,
  `:100` giusti.
- Tech Design Forums `?p=10441`: Starr (AMD) "Smaller jobs may be on a batch schedule to get on the system when they
  can."; "When a 5 billion-gate design comes on, it scatters the smaller ones,"; "You need to displace the smaller jobs
  to make way."; "A cloud or burst model is something the industry clearly needs,"; Ullah (SiFive) "You will never
  have enough emulators."; sui lavori spostati: "It does not mention simulation or FPGA prototyping as alternatives" →
  `:41`, `:51-54`, `:78`, `:125`, `:133` uguali.
- deepchip ESNUG 522 (Jim Hogan, 04/18/13): "1-5 cents-per-gate" → `:105`.
- Synopsys 26/08/2024: "To meet increasing demand for these capabilities, Synopsys is expanding the ZeBu® Cloud
  service", "3X Expansion of ZeBu Cloud Capacity" → `:126`.
- Synopsys su Etched: 16 ZeBu Server 5 "for complete Sohu chip emulation", 40 sviluppatori, più di 30 corse all'ora,
  32 server per il modello; non dice se le 16 unità lavorano insieme → `:43`, `:127`.
- PDF Wilson 2024: "We found that the Accellera UVM is currently the predominant standard for creating IC/ASIC
  testbenches."; "Notably, there is a significant increase in emulation adoption for designs exceeding 1B gates." →
  `:152-153`.
- Cadence white paper (footer "10748 08/19"): "Existing customers with on-premise emulation hardware use it when peak
  project needs exceed available emulation capacity"; "Approximately 59% of all ASICs designed today are verified
  using constrained-random simulation."; "tens of thousands of small or medium size compute nodes may be needed" →
  `:48`, `:120`, `:149-151`.
- Repo: `ANALISI.md:197-203` (Fractile §4.3: 720 M$ di serie C; cocotb, Verilator; nessun emulatore).

## Rilievi

### B1 — BASSO — `EMULATORI.md:25-26`: la storia delle riletture dimentica il giro 1

- **Prova:** `revisore-esterno.md:22` (giro 1): "B2 / gstack 7: Wilson 2024 ora punta al PDF, dove le due frasi ci
  sono"; `02-review.md:130-132` (R7): "la pagina Wilson 2024 linkata non contiene le frasi"; `01-plan-ceo-review.md:145`
  "la pagina citata per Wilson 2024 non contiene le frasi attribuite". Git: `ea2bb190` riga 112 linkava l'indice
  (`resources.sw.siemens.com/…`), `d025af93` riga 124 il PDF. La frase nuova cita solo i giri 4 e 5.
- **Correzione:** "i giri 1, 4 e 5 hanno trovato una pagina che non conteneva le frasi citate (Wilson 2024), un titolo
  non esatto e una citazione attribuita alla fonte sbagliata (corretti)".

## Pre-Landing Review

```
PR type: docs-only
Pre-Landing Review: 1 issue (0 critical, 1 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (B1)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:25 — storia delle riletture: manca il giro 1 (frasi di Wilson 2024 non presenti nella pagina linkata)
  Recommended fix: "i giri 1, 4 e 5 hanno trovato …" come sopra

Gate edits: none: nessun test, CI o soglia di gate nel diff (docs-only; gstack-gate-diff non lanciato, vedi intestazione)
```

Correzioni non applicate: il compito vieta di toccare EMULATORI.md. Registro gstack (`gstack-review-log`): **not
persisted**. Stato: **PULITO (0 CRITICO, 0 ALTO), revisione completa in linea; copertura esterna (Codex, sotto-agenti)
mancante**.

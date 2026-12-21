# review (full, tutti gli specialisti), giro 7, sulle correzioni del giro 6 di EMULATORI.md (20/12/2026)

- **Skill:** gstack `review` versione 1.0.0 (contratto v1, preambolo condiviso `e9d45b034bd7`), modalità "full review"
  con `--all-specialists`.
- **File della skill letti (non modificati):** `/root/.claude/skills/gstack/review/SKILL.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`,
  `sections/preamble.md`, `sections/manifest.json`, `sections/full-workflow.md`, `sections/review-army.md`,
  `sections/edge-case-audit.md`, `sections/plan-completion.md`, `sections/shared-code-reuse.md`, e gli specialisti
  `api-contract.md`, `cross-cutting.md`, `data-migration.md`, `maintainability.md`, `performance.md`,
  `reliability.md`, `security.md`, `simplification.md`, `state-machines.md`, `targeted.md`, `testing.md`,
  `testing-reliability.md`.
- **Bersaglio:** `git diff 8c2f6d47 d14c3d81 -- docs/rtl-fpga/mercato/emulatori` (4 file, +473 −9; testo nuovo solo in
  `EMULATORI.md` +13 −9 e `gstack/revisore-esterno.md` +13; gli altri due file sono i rapporti del giro 6), più il
  documento intero (195 righe) per le contraddizioni. HEAD `d14c3d81`. Programmi in `lab/rtl-fpga/mercato/emulatori/`
  non cambiati, rieseguiti. Base scelta dal compito, non `origin/main`.
- **NON lanciato, e perché:** `gstack-skill-start`, telemetria, `gstack-review-log --start/--finish`,
  `gstack-learnings-log`, Codex (`gstack-outside-voice`, `gstack-codex-probe`), `git fetch`, commit e push (vietati dal
  compito); `gstack-gate-diff`, `gstack-review-precision`, `gstack-banned-terms`, `gstack-specialist-stats`,
  `gstack-next-version`, `gstack-approval-classes`, `gstack-diff-scope`, `gstack-state-matrix` (possono scrivere
  stato; il compito permette solo i due rapporti). Strumento Agent assente: specialisti e audit dei casi limite fatti
  **in linea**, uno per uno; copertura indipendente degli specialisti **mancante**. QA esplorativa (Step 4.7): nessuna
  app; al suo posto rieseguiti il comando del §6 e i conti a mano. Domande interattive saltate: raccomandazione scelta,
  **deciso da Claude, da rivedere**. Copie in `/tmp/gs7/`.
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** (lo stesso B1 di `13-plan-ceo-review-giro7.md`).

## Step 1.5 — Scope Check

```
Scope Check: CLEAN
Intent: correzioni del giro 6 (commit d14c3d81: "giro 6 pulito, correzioni del medio e dei bassi")
Plan: rilievi del giro 6 in gstack/11, 12 e revisore-esterno.md (giro 6)
Delivered: EMULATORI.md :24-26 (storia delle riletture), :40 (2-3 / 3-5 M$), :43 (Fractile), :51 (STIMATO),
           :53-55 (AMD: aspettano), :78-79 (RIPORTATO/STIMATO), :100 e :108 (definizione "solo software"),
           :172 (VHDL); revisore-esterno.md giro 6; rapporti 11 e 12
Plan items: gstack 1 MEDIO + 2 BASSO, revisore 3 BASSO: 6 su 6 applicati
Diff read: full (4 file)
Undeclared behavior changes: none (nessun codice toccato)
```

Plan completion audit: nessun `Plan:` legato al ramo; fonti dell'intento: commit e rapporti del giro 6.
PR type: **docs-only** (solo Markdown sotto `docs/`). Categorie sempre eseguite: Gate Integrity (nessun test, CI o
soglia nel diff: nessun hunk), Shell Injection (nessun codice), Completeness Gaps (B1), Distribution & CI/CD (niente),
Repo Conventions (rapporti numerati nella cartella `gstack/` come i giri prima: ok).
`Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum & Value
Completeness (letta come "valore nuovo attraverso ogni consumatore", sotto), Approval Classes, Async/Sync,
Column/Field, Dead Code, LLM Prompt, Time Window, Timing Tests, Keyboard Loops, Type Coercion, View/Frontend`.

## Step 4 — Passata critica

```
$ cd /tmp/gs7/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
`conti.py:17` e `costo_test.py:10` usano 2-5 M$/anno: coerente con la definizione nuova di "solo software"
(`EMULATORI.md:100`, "software e manutenzione, senza hardware") e con `:108` ("con la manutenzione nel tetto").

**Valore nuovo attraverso ogni consumatore** (equivalente di Enum Completeness per un documento): i valori nuovi sono
(1) la definizione di "solo software", (2) "i lavori piccoli aspettano" (AMD), (3) la storia delle riletture.
Consumatori cercati con `grep -n "si contraddice\|solo software\|manutenzione\|nessuna fonte\|stessa fonte\|aspett"`:
(1) `:40`, `:74`, `:100`, `:108`, `:110`: tutti coerenti; "si contraddice" non c'è più. (2) `:41`, `:53-55`, `:78-79`,
`:133`, `:141`, `:161`, `:179`: coerenti (attesa RIPORTATA, tempo non misurato, simulazione STIMATO). (3) `:24-26` →
**B1**.

**Sideways sweep** su B1: altre frasi sulla storia delle verifiche: `:185` ("lette … da due istanze diverse (uguali)"
per cadence.com e dvcon-proceedings.org): non smentita da `revisore-esterno.md` (giro 3: frasi DVCon e scheda Z1
rilette, uguali). Solo `:24-26`.

## Step 4.5 — Specialisti (in linea)

`Dispatching 0 specialists` come sotto-agenti (Agent assente; con `--all-specialists` un diff docs-only di 26 righe di
testo nuovo ne avrebbe mandati 0 lo stesso, salvo forzatura): tutti applicati in linea.

| Specialista | Esito |
|---|---|
| reliability (correttezza delle conclusioni) | NO FINDINGS: le frasi nuove dicono quello che dicono le fonti (verifica sotto) |
| testing / testing-reliability | NO FINDINGS: ogni numero ha il secondo modo (`.awk`) e un terzo a mano |
| maintainability | B1 (frase sulla storia delle verifiche più forte dei fatti) |
| cross-cutting | NO FINDINGS (nessuna contraddizione fra `:53-55`, `:78-79` e §3.2) |
| security / targeted (money, gate, auth, secret) | NO FINDINGS (`grep -iE "api[_-]?key\|token\|secret\|password"` sul diff: 2 righe, solo il testo del comando nei rapporti del giro 6) |
| performance, data-migration, api-contract, state-machines, design, simplification | NO FINDINGS (nessun soggetto nel diff) |

## Step 4.8 — EDGE-CASE AUDIT (inline)

(a) "aspettano" (`:53`, `:78`) contro "Smaller jobs **may** be on a batch schedule": la frase esatta è citata subito
dopo (`:53-54`); non è un errore provato, non contato. (b) "3-5 M$ con la manutenzione" (`:40`): la fonte non dice se
3-5 è 2-3 più la manutenzione (WebFetch: "the page never reconciles the two ranges"); il documento non dice che si
sommano, dice che la seconda cifra comprende la manutenzione, come la sua etichetta "software/maintenance": giusto.
(c) Fractile "appena sopra l'intervallo" (720 > 700): giusto. (d) B1. Codex: non lanciato (vietato) → copertura
esterna mancante.

## Verifica delle citazioni (rilette in questo giro, WebFetch)

- Tech Design Forums `?p=10441` (Chris Edwards, October 28, 2021): "Smaller jobs may be on a batch schedule to get on
  the system when they can."; "When a 5 billion-gate design comes on, it scatters the smaller ones,"; "You need to
  displace the smaller jobs to make way."; "A cloud or burst model is something the industry clearly needs,"; "You
  will never have enough emulators." → `:41`, `:51-54`, `:125` uguali. Sui lavori spostati: "no mention of waiting,
  moving to simulation, or moving to FPGA prototyping".
- SemiAnalysis: "Every Palladium system pulls $2-3M in annual software licensing on top of the hardware investment.";
  "And $3-5M annual software/maintenance fees per system reinforce the vendor relationship."; "The 5-7 year
  depreciation schedule creates a financial commitment."; "Hardware emulation alone is a $1.5B+ market." → `:40`,
  `:100`, `:103`, `:109` uguali.
- Siemens/Altair (July 1, 2024): "It supports System Verilog and VHDL RTL for digital circuits"; "simulation as a
  service (SaaS)"; "paying only for what they use" → `:172`.
- SemiEngineering 27/05/2021, 29/10/2020; webinar Synopsys ("Cloud-Scale Emulation for Fast-Moving Startups",
  "consumption-based model"); arXiv 2604.15073 §6.1; GSA Rizzatti (24/02/2023, "below one 'penny per gate'", "queuing
  process", "for 2020"); deepchip 580 ("you must have these 100's of licenses ready to go to support your "peak"
  usage needs", "thousands of simulations in parallel", "not running production projects with the simulator today")
  → `:101-102`, `:106`, `:121-124`, `:146`, `:155`, `:160`, `:169` uguali. `curl` di deepchip.com: 403 dal proxy.
- Repo: `ANALISI.md:42,199` (Fractile 720 M$ di serie C), `:248` (Olix 312 M$).

## Rilievi

### B1 — BASSO — `EMULATORI.md:24-26`: "i revisori esterni dei giri 1-6 le hanno rilette … (uguali …)"

- **Prova:** `git show d69c5078:docs/rtl-fpga/mercato/emulatori/EMULATORI.md` righe 148 e 157 (documento del giro 4):
  `"cloud-scale emulation for startups"` e `[webinar "Cloud-Scale Emulation for Startups"]`; titolo vero (WebFetch):
  "Cloud-Scale Emulation for Fast-Moving Startups"; `revisore-esterno.md` giro 4: "B2: titolo esatto del webinar".
  `git diff 9b8da0d4 8c2f6d47`: `"$1.5B+"` con "RIPORTATO, stessa fonte" (SemiEngineering) → SemiAnalysis, rilievo del
  giro 5. Le frasi non sono risultate "uguali" in tutti i giri.
- **Correzione:** "rilette dai revisori esterni dei giri 1-6; i giri 4 e 5 hanno trovato un titolo non esatto e una
  citazione attribuita alla fonte sbagliata, corretti; al giro 7 le frasi del documento sono uguali alle fonti".

## Pre-Landing Review

```
PR type: docs-only
Pre-Landing Review: 1 issue (0 critical, 1 informational nella scala gstack)
Voti del progetto: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (B1)

NEEDS INPUT:
- [INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/emulatori/EMULATORI.md:25 — "revisori dei giri 1-6 … (uguali)": i giri 4 e 5 hanno trovato un titolo non esatto e un'attribuzione sbagliata
  Recommended fix: scrivere che i giri 4 e 5 hanno corretto due citazioni e che al giro 7 sono uguali

Gate edits: none: nessun test, CI o soglia di gate nel diff (docs-only; gstack-gate-diff non lanciato, vedi intestazione)
```

Correzioni non applicate: il compito vieta di toccare EMULATORI.md. Registro gstack (`gstack-review-log`): **not
persisted**. Stato: **PULITO (0 CRITICO, 0 ALTO), revisione completa in linea; copertura esterna (Codex, sotto-agenti)
mancante**.

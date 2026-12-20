# plan-ceo-review, giro 8, su EMULATORI.md (20/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** le correzioni del giro 7, `git diff d14c3d81 5b9bf4cb -- docs/rtl-fpga/mercato/emulatori`, solo il testo
  di `EMULATORI.md` (+7 −7: righe 25-26, 40, 43, 53, 78, 100) e del registro `gstack/revisore-esterno.md` (+8, giro 7);
  i rapporti 13 e 14 sono le prove dei rilievi, non il bersaglio. Documento intero `EMULATORI.md` (195 righe) letto per
  le contraddizioni. Ramo `claude/agenti`, HEAD `5b9bf4cb` (uguale al bersaglio), albero pulito, `git stash list` vuoto.
  Rilievi da chiudere: `13-plan-ceo-review-giro7.md` (B1), `14-review-giro7.md` (B1), `revisore-esterno.md` giro 7
  (3 BASSO: storia delle riletture, SemiAnalysis 2-3/3-5 M$, "aspettano" → "possono aspettare"; più Fractile §4.3).
- **File del repo letti:** `CLAUDE.md`; `revisore-esterno.md` (giri 1-7); `01-plan-ceo-review.md` righe 40-50 e
  100-160; `02-review.md` righe 120-140; `13-…` e `14-…` interi; `docs/rtl-fpga/aziende-ai/ANALISI.md` righe 29-42 e
  197-206 (§4.3), 244-248 (§4.6); storia git di EMULATORI.md (`git show ea2bb190:…` e `d025af93:…`, righe su Wilson).
- **Fonti web rilette in questo giro (WebFetch, che riassume):** SemiAnalysis EDA Market Primer; Tech Design Forums
  `?p=10441`; deepchip ESNUG 522; blog Synopsys 26/08/2024; blog Synopsys su Etched; PDF Wilson 2024 (Siemens); white
  paper Cadence sul cloud (08/19).
- **NON lanciato:** `gstack-skill-start`, telemetria, `gstack-*-log`, `gstack-ceo-mode-handoff`,
  `gstack-plan-reality check`, `gstack-review-read`, `gstack-brain-cache`, `gstack-tasks`, Codex (vietati dal compito);
  `git fetch`, commit, push (vietati). Lanciato solo in lettura `gstack-plan-reality rows --phase ceo`. Aside assente:
  usato WebFetch. Strumento Agent assente in questa istanza: nessun sotto-agente (né spec review 0H, né voce esterna
  nativa): **copertura esterna mancante** (il revisore esterno lo lancia il chiamante). Domande interattive saltate: a
  ogni punto di decisione presa la raccomandazione, **deciso da Claude, da rivedere**. Copie in `/tmp/gs8/`
  (`EMULATORI.md`, `diff-giro8.patch`, `lab/` con le uscite rifatte).
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.**

## Controllo del sistema (prima del passo 0)

`git log` sul documento: 8 commit (`ea2bb190` … `5b9bf4cb`, giri 0-7). Nessun documento `/office-hours`; il problema è
in testa a EMULATORI.md (domanda di Mirco). Nessuna interfaccia utente (Sezione 11 saltata). Nessun TODOS.md legato.

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): giro di controllo di correzioni di testo; il documento non si
allarga. Profondità: solo strategia. "No new approach decision was needed".

**0A. Premessa.** Il problema vero dietro la tesi di Mirco resta "il lavoro di verifica che non trova posto
sull'emulatore lo pagherebbero a noi, e a che prezzo?". Le correzioni del giro 7 non toccano conclusioni: rendono più
precise tre frasi (storia delle riletture, rapporto fra 2-3 e 3-5 M$, "may be" di AMD). Costo del non fare niente:
nessuno sulla decisione; un lettore che controlla la storia delle verifiche troverebbe una frase incompleta (B1).

**0B. Riuso.** Le correzioni riusano le fonti già citate (SemiAnalysis, Tech Design Forums) e `ANALISI.md` §4.3.

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 8)                              IDEALE A 12 MESI
  tesi in 4 pezzi con fonti; AMD: i     ---> S_c misurato su 1-2 banchi UVM veri (P3);
  lavori piccoli POSSONO aspettare           le tre misure del posto in mezzo fatte;
  (RIPORTATO), in simulazione (STIMATO)      un prezzo vero di licenza o di affitto
                                             dell'emulatore da un cliente
```

### Righe di realtà

```
REALITY: premise-table finding 6 frasi nuove controllate: 5 tornano con fonte o file (SemiAnalysis, TDF, ANALISI.md:197-203); 1 incompleta (storia delle riletture, B1) unverified=0 EMULATORI.md:25
REALITY: already-done pass HEAD = 5b9bf4cb, nessun commit dopo il bersaglio; git fetch non lanciato (vietato) EMULATORI.md:1
REALITY: surface-check pass il comando del §6 rieseguito in /tmp/gs8/lab: TUTTI_UGUALI EMULATORI.md:191
REALITY: binding-decisions pass CLAUDE.md (etichette, citazioni esatte, giri con revisore nuovo) rispettato EMULATORI.md:22
REALITY: numbers pass nessun numero cambiato; 2-5 M$/anno → 228-571 $/h rifatti (2e6/8760 = 228,3; 5e6/8760 = 570,8) [measured: /tmp/gs8/lab/a] EMULATORI.md:108
REALITY: deferred-asks pass nessuna issue legata EMULATORI.md:175
REALITY: pr-count pass nessuna PR (solo testo e rapporti) EMULATORI.md:187
```
`PLAN_REALITY`: non calcolato (`gstack-plan-reality check` non lanciato).

### Landscape check

Nessuna ricerca nuova di mercato (HOLD SCOPE). **[Livello 1]** emulatori condivisi e tenuti pieni; **[Livello 2]**
nessuna fonte nuova; **[Livello 3]** invariato: il dolore dei clienti è il tempo di attesa, non lo spostamento in
simulazione.

## Le correzioni del giro 7: giuste e complete?

| Rilievo del giro 7 | Esito | Prova |
|---|---|---|
| B1 gstack / revisore: storia delle riletture (`:25-26`) | **Giusta ma ancora incompleta** → **B1** sotto | i giri 4 e 5 sono descritti bene (`revisore-esterno.md` giro 4 "B2: titolo esatto del webinar"; giro 5 "$1.5B+ … attribuiti a SemiAnalysis"); manca il giro 1 |
| revisore: SemiAnalysis 2-3 e 3-5 M$ (`:40`, `:100`) | **Giusta** | WebFetch: "Every Palladium system pulls $2-3M in annual software licensing on top of the hardware investment."; "And $3-5M annual software/maintenance fees per system reinforce the vendor relationship."; lo strumento: "The article does not explain how the two figures relate". `:108` ("con la manutenzione nel tetto") e i programmi (2-5 M$, `conti.py`, `costo_test.py`) restano coerenti: il tetto viene dalla cifra chiamata "software/maintenance" |
| revisore: "aspettano" → "possono aspettare" (`:53`, `:78`) | **Giusta** | WebFetch: "Smaller jobs may be on a batch schedule to get on the system when they can." (Alex Starr, AMD). `:55` "Quell'attesa" e `:179` (tempo non noto) restano coerenti |
| revisore: Fractile in `ANALISI.md` §4.3 (`:43`) | **Giusta** | `ANALISI.md:197` "### 4.3 Fractile"; `:199` "720 M$ di serie C"; `:201-203` "Cocotb …, Verilator, Icarus Verilog" e "Nessun emulatore nominato" |
| registro `revisore-esterno.md` giro 7 | **Giusto** | 3 BASSO del revisore + 1 di gstack = le 4 correzioni elencate; corrispondono al diff |

Contraddizioni cercate nel documento intero (`grep -n "aspett\|manutenzione\|solo software\|uguali"`): `:58`, `:77`,
`:85`, `:183` usano "aspetta" in un altro senso (qualcuno aspetta il risultato del test); `:74`, `:108`, `:110` "solo
software" coerenti con la definizione di `:100`; `:185` (cadence.com e dvcon, "due istanze diverse (uguali)") non
smentita dal registro. Nessuna contraddizione nuova.

## Sezioni 1-10 (profondità: strategia)

- **1. Architettura (catena delle conclusioni).** Diagramma sotto. Le correzioni non cambiano nessun anello; "possono
  aspettare" rende il pezzo 2 → punto 3 fedele alla fonte. No issues.
- **2. Errori e rimedi.** Registro sotto.
- **3. Sicurezza.** `git diff d14c3d81 5b9bf4cb -- docs/rtl-fpga/mercato/emulatori | grep -iE "^\+.*(api[_-]?key|token|secret|password|ghp_|sk-)"`:
  2 righe, tutte il testo del comando di controllo nei rapporti del giro 7; nessun segreto, nessuna spesa. No issues.
- **4. Casi limite dei dati.** "al giro 7 le frasi erano uguali alle fonti" (`:26`): il revisore del giro 7 ne ha
  rilette 4 e gstack 9; io in questo giro ho riletto le altre principali (deepchip 522 "1-5 cents-per-gate", Synopsys
  2024 "To meet increasing demand", Etched "16 … for complete Sohu chip emulation" e 32 server per il modello, Wilson
  2024 le due frasi, Cadence 08/19 le tre frasi): tutte uguali. La frase è vera nella sostanza: non la conto. B1.
- **5. Qualità.** B1.
- **6. Prove.** Conti rieseguiti (sotto). No issues.
- **7. Prestazioni.** Non applicabile.
- **8. Osservabilità.** Il comando del §6 funziona. No issues.
- **9. Rilascio.** Nessun rilascio. No issues.
- **10. Traiettoria.** Reversibilità 5/5. Nessun debito nuovo.
- **11. Design.** SKIPPED (no UI scope).

## Opinione da CEO sulla tesi (giro 8, invariata)

**No, "molto vendibile" non segue dalla tesi; sì, c'è una porta precisa: il tempo.** Le correzioni del giro 7 la
rendono più onesta, non più debole: AMD dice che i lavori piccoli **possono** aspettare l'emulatore; nessuna fonte dice
che vanno in simulazione. La porta si apre solo con le misure già nel piano (S_c con P3, le tre misure del posto in
mezzo). Nessun lavoro nuovo (deciso da Claude, da rivedere).

## Rilievi (ognuno con prova)

### B1 — BASSO — `EMULATORI.md:25-26`: la storia delle riletture dimentica il giro 1

- **Frase:** "i giri 4 e 5 hanno trovato un titolo non esatto e una citazione attribuita alla fonte sbagliata
  (corretti)".
- **Prova:** al giro 1 il revisore esterno ha trovato che la pagina linkata per Wilson 2024 non conteneva le due frasi
  fra virgolette: `revisore-esterno.md:22` "B2 / gstack 7: Wilson 2024 ora punta al PDF, dove le due frasi ci sono";
  `01-plan-ceo-review.md:145-149` "la pagina citata per Wilson 2024 non contiene le frasi attribuite … 'It doesn't call
  UVM the predominant standard'"; `02-review.md:130-132` (R7, stesso rilievo). Storia git: `git show ea2bb190:…` riga
  112 linkava `resources.sw.siemens.com/…/white-paper-2024-wilson-research-group-…/` (l'indice), `git show d025af93:…`
  riga 124 il PDF. Quindi anche il giro 1 ha trovato frasi fra virgolette attribuite a una fonte (pagina) che non le
  contiene, ed è lo stesso tipo di errore del giro 5.
- **Perché conta poco:** è una frase sulla storia delle verifiche, non su un numero o una conclusione; oggi le frasi
  di Wilson 2024 sono nel PDF (riletto in questo giro: "We found that the Accellera UVM is currently the predominant
  standard for creating IC/ASIC testbenches."; "Notably, there is a significant increase in emulation adoption for
  designs exceeding 1B gates.").
- **Correzione:** "i giri 1, 4 e 5 hanno trovato una pagina che non conteneva le frasi citate (Wilson 2024), un titolo
  non esatto e una citazione attribuita alla fonte sbagliata (corretti)".

## Conti rifatti

```
$ cp -r lab/rtl-fpga/mercato/emulatori /tmp/gs8/lab && cd /tmp/gs8/lab && python3 -I conti.py > a && awk -f conti.awk > b \
  && python3 -I costo_test.py > c && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt \
  && diff c d && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
`git diff --stat d14c3d81 5b9bf4cb -- lab`: vuoto (programmi non cambiati). A mano: 2.000.000/8.760 = 228,3;
5.000.000/8.760 = 570,8; /15,84 = 14,4 e 36,0 → `EMULATORI.md:108`.

## Registri

### Error & Rescue Registry (capacità)

| Capacità | Cosa può andare storto | Difesa | Stato |
|---|---|---|---|
| Conti | numero sbagliato | due programmi + a mano | ok |
| Citazioni web | frase o attribuzione sbagliata | WebFetch di 7 fonti in questo giro | ok |
| Coerenza interna | frase nuova smentita da un'altra parte | lettura intera, grep | ok |
| Etichette | inferenza senza etichetta | legenda `:22-27`; STIMATO a `:51`, `:79` | ok |
| Storia delle verifiche | dichiarazione incompleta | revisore-esterno.md, git | B1 aperto |

### Failure Modes Registry

```
  CAPACITÀ        | GUASTO                                   | RIMEDIO? | PROVA?   | SI VEDE? | SCRITTO?
  ----------------|------------------------------------------|----------|----------|----------|---------
  intestazione    | storia delle riletture senza il giro 1   | no       | git, reg | Sì       | qui (B1)
```
Nessuna riga con RIMEDIO=N, PROVA=N e SI VEDE=Silenzioso: **0 CRITICAL GAPS**.

### Diagrammi

```
  tesi di Mirco
     +-- pezzo 1 costano milioni ------> Vero (2-3 M$ licenze; 3-5 "software/maintenance", rapporto non detto)
     +-- pezzo 2 sempre occupati -------> Vero a metà (HPE, Arteris, AMD, SiFive; nessun tempo)
     |                                     AMD: i piccoli POSSONO aspettare in batch (RIPORTATO) --+
     +-- pezzo 3 vanno in simulazione --> Vero a metà, per scelta; nessuna fonte                   |
     +-- pezzo 4 startup 300-700 M$ ----> Non deciso (Olix; Fractile §4.3 sopra; Etched fuori)    |
                         |                                                                         v
     "molto vendibile"? -> non segue                  punto 3: la porta è il TEMPO -> S_c, P3, 3 misure
```

### Stale Diagram Audit

Nessun diagramma ASCII in EMULATORI.md o nei programmi.

## NOT in scope

- Nuove ricerche di mercato o contatti con clienti: escluso dal modo HOLD SCOPE e dalla regola del progetto.
- Correggere `EMULATORI.md`: vietato dal compito (le correzioni le fa il chiamante).

## What already exists

`MERCATO.md` §6-7, `ANALISI.md` §1 e §4, `PREZZI.md` §2.2-2.3, i programmi in `lab/rtl-fpga/mercato/emulatori/`: il
documento li riusa tutti.

## Dream state delta

Dopo B1 il documento è il massimo che si può dire senza clienti; mancano le misure del piano e un prezzo vero.

## Implementation Tasks

- [ ] **T1 (P3, umano: ~5 min / CC: ~2 min)** — EMULATORI.md — aggiungere il giro 1 (Wilson 2024) a `:25-26` come in B1
  - Surfaced by: Sezione 4 — B1 · Files: `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` · Verify: rilettura con
    `revisore-esterno.md:22`

JSONL dei compiti: **not persisted** (scrittura fuori dai due rapporti vietata).

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | HEAD = 5b9bf4cb; 8 commit sul documento     |
  | Step 0               | HOLD SCOPE, nessuna nuova scelta di approccio |
  | Section 1  (Arch)    | 0 issues                                    |
  | Section 2  (Errors)  | 5 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 2 casi limite, 1 aperto (B1), 0 critici     |
  | Section 5  (Quality) | 1 issue (B1)                                |
  | Section 6  (Tests)   | conti rifatti, 0 gaps                       |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 0 gaps                                      |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 0           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 1 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: non lanciato (vietato); nativo: unavailable (Agent assente) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (catena delle conclusioni, 0C)            |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 righe, PLAN_REALITY non calcolato, 0 unverified |
  +====================================================================+
```

Decision ledger: nessuna riga nuova (HOLD SCOPE, solo rilievi). `Approval readiness: PASS` (nessun rimedio approvato
in questo giro; le correzioni le decide il chiamante).

Voti del progetto: **0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (B1). Esito: PULITO.** Registro gstack
(`gstack-review-log`, `gstack-decision-log`): **not persisted** (vietato).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 8 (giri 1-8) | clean (not persisted) | mode: HOLD_SCOPE, 0 critical gaps; 1 BASSO |
| Outside Review | Codex (non lanciato) / Claude nativo (Agent assente) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non richiesto per un documento di mercato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna UI |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vietato dal compito); voce nativa unavailable (Agent tool
  assente). Il revisore esterno del progetto lo lancia il chiamante.
- **VERDICT:** CEO CLEARED (giro 8, 0 CRITICO, 0 ALTO); eng review required (non applicabile a questo documento,
  deciso da Claude, da rivedere).

NO UNRESOLVED DECISIONS

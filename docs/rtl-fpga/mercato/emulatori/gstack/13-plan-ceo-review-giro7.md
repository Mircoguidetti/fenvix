# plan-ceo-review, giro 7, su EMULATORI.md (20/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** le correzioni del giro 6, `git diff 8c2f6d47 d14c3d81 -- docs/rtl-fpga/mercato/emulatori` (4 file:
  `EMULATORI.md` +13 −9, `gstack/revisore-esterno.md` +13, più i due rapporti del giro 6), e il documento intero
  `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (195 righe) per le contraddizioni. Ramo `claude/agenti`, HEAD
  `d14c3d81` (uguale al bersaglio). I programmi in `lab/rtl-fpga/mercato/emulatori/` non sono cambiati
  (`git diff --stat 8c2f6d47 d14c3d81 -- lab/rtl-fpga/mercato/emulatori` vuoto) ma li ho rieseguiti.
  Rilievi da chiudere: `gstack/11-plan-ceo-review-giro6.md` (M1, B1, B2), `gstack/12-review-giro6.md` (stessi),
  `gstack/revisore-esterno.md` giro 6 (3 BASSO).
- **File del repo letti per le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/aziende-ai/ANALISI.md` righe 35-42, 105-108,
  197-205, 244-248; `studi/prezzi/PREZZI.md` righe 172-190, 273; `gstack/revisore-esterno.md` (giri 1-6); storia git di
  EMULATORI.md (`git diff d69c5078 9b8da0d4`, `git diff 9b8da0d4 8c2f6d47`, `git show d69c5078:…`).
- **Fonti web rilette in questo giro (WebFetch, che riassume):** Tech Design Forums `?p=10441`; SemiAnalysis EDA Market
  Primer; comunicato Altair/Metrics sul sito Siemens; SemiEngineering 27/05/2021 e 29/10/2020; webinar Synopsys
  ZeBu Cloud; arXiv 2604.15073; GSA Rizzatti; deepchip ESNUG 580 (2 letture). `curl` di deepchip.com rifiutato dal
  proxy (403), quindi solo WebFetch.
- **NON lanciato:** `gstack-skill-start`, telemetria, `gstack-*-log`, `gstack-ceo-mode-handoff`,
  `gstack-plan-reality check`, `gstack-review-read`, `gstack-brain-cache`, Codex (vietati dal compito); `git fetch`,
  commit, push (vietati). Aside non c'è: usati WebFetch e WebSearch. Strumento Agent assente in questa istanza: nessun
  sotto-agente (né revisore 0H, né voce esterna nativa): **copertura esterna mancante** (il revisore esterno lo lancia il
  chiamante). Lanciato solo in lettura `gstack-plan-reality rows --phase ceo`. Domande interattive saltate: a ogni punto
  di decisione presa la raccomandazione, **deciso da Claude, da rivedere**. Copie in `/tmp/gs7/` (`EMULATORI.md`,
  `diff-giro7.patch`, `lab/` con le uscite rifatte).
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.**

## Controllo del sistema (prima del passo 0)

`git log` sul documento: 7 commit (`ea2bb190` … `d14c3d81`, giri 0-6). `git stash list`: vuoto. HEAD = `d14c3d81`.
Nessun documento `/office-hours`; il problema è in testa a EMULATORI.md (domanda di Mirco). Nessuna interfaccia utente
(Sezione 11 saltata).

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): giro di controllo delle correzioni del giro 6; il documento non
si allarga. Profondità: solo strategia. "No new approach decision was needed".

**0A. Premessa.** Il problema vero dietro la tesi di Mirco resta: "il lavoro di verifica che non trova posto
sull'emulatore lo pagherebbero a noi, e a che prezzo?". Le correzioni del giro 6 spostano il peso nel punto giusto:
la fonte di clienti (AMD) dice che i lavori piccoli **aspettano** l'emulatore; che intanto girino in simulazione è
STIMATO. Costo del non fare niente: vendere con "vanno in simulazione nel cloud" come fatto, quando è una stima.

**0B. Riuso.** Le correzioni riusano la fonte già in §3.1 (`EMULATORI.md:125`), `ANALISI.md:42,199` (Fractile 720 M$
di serie C) e i programmi esistenti (2-5 M$/anno, `costo_test.py:10`).

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 7)                              IDEALE A 12 MESI
  tesi in 4 pezzi con fonti; AMD: i     ---> S_c misurato su 1-2 banchi UVM veri (P3);
  lavori piccoli aspettano (RIPORTATO),      le tre misure del posto in mezzo fatte;
  in simulazione nel frattempo (STIMATO);    un prezzo vero di licenza o di affitto
  la porta è il tempo                        dell'emulatore da un cliente
```

### Righe di realtà

```
REALITY: premise-table pass ogni frase nuova del giro 6 controllata con la fonte (WebFetch) o il file del repo; una frase di storia (":24-26 i revisori dei giri 1-6 ... uguali") smentita dalla storia git (B1); unverified=1 (esito del giro 6 del revisore esterno: solo il riassunto è nel repo) EMULATORI.md:25
REALITY: already-done pass nessun commit dopo d14c3d81 (HEAD = d14c3d81); git fetch non lanciato (vietato) EMULATORI.md:1
REALITY: surface-check pass il comando del §6 rieseguito: uscite uguali (TUTTI_UGUALI) EMULATORI.md:191
REALITY: binding-decisions pass CLAUDE.md (etichette, conti in due modi, giri con revisore nuovo) rispettato; giro 7 = rilettura delle correzioni del giro 6 EMULATORI.md:22
REALITY: numbers pass 2-5 M$/anno → 228-571 $/h e 14,4-36 volte f2 rifatti (python, awk, a mano: 2e6/8760 = 228,3; 5e6/8760 = 570,8; /15,84 = 14,4 e 36,0) [measured: /tmp/gs7/lab/a] EMULATORI.md:108
REALITY: deferred-asks pass nessuna issue legata EMULATORI.md:175
REALITY: pr-count n/a nessuna PR (solo rapporti) EMULATORI.md:187
```
`PLAN_REALITY`: non calcolato (`gstack-plan-reality check` non lanciato, può scrivere stato).

### Landscape check

Nessuna ricerca nuova di mercato (HOLD SCOPE, giro di controllo); rilette 9 fonti del documento (sopra). **[Livello 1]**
emulatori condivisi e tenuti pieni; **[Livello 2]** nessuna fonte nuova; **[Livello 3]** invariato dal giro 6: il
dolore dei clienti è il tempo di attesa, non lo spostamento in simulazione.

## Le correzioni del giro 6: giuste e complete?

| Rilievo del giro 6 | Esito | Prova |
|---|---|---|
| gstack M1: "dove vadano nessuna fonte lo dice" contro AMD | **Giusta e completa** | `:53-55` ora: "La stessa fonte dice che i lavori piccoli aspettano il loro turno sull'emulatore ('Smaller jobs may be on a batch schedule to get on the system when they can'): quanto aspettano non è misurato, e che vadano in simulazione nessuna fonte lo dice (§3.2)". WebFetch Tech Design Forums: frase uguale; "The article doesn't say what happens to them … no mention of waiting, moving to simulation, or moving to FPGA prototyping" per i lavori spostati. Punto 3 (`:78-79`): attesa RIPORTATA, simulazione STIMATO. §3.2 `:141` e `:161` restano veri ("nessuna fonte" dice che i test vanno in simulazione) |
| gstack B1: "cioè della nostra taglia" | **Giusta** | `:51` "(fra cui, STIMATO, quelli della nostra taglia)" |
| gstack B2: Fractile fuori intervallo | **Giusta** | `:43` "(720 M$ di serie C, appena sopra l'intervallo)"; `ANALISI.md:42,199` "720 M$ di serie C" |
| revisore BASSO: "rilette dal giro 1" | **Giusta ma imprecisa** | `:25-26` ora dice "i revisori esterni dei giri 1-6 le hanno rilette … (uguali …)": la storia git mostra che il giro 4 trovò una frase fra virgolette non uguale alla fonte → **B1** |
| revisore BASSO: SemiAnalysis "si contraddice" | **Giusta** | WebFetch: "Every Palladium system pulls $2-3M in annual software licensing on top of the hardware investment."; "And $3-5M annual software/maintenance fees per system reinforce the vendor relationship." La seconda etichetta è "software/maintenance", quindi `:40` "(3-5 M$ con la manutenzione)" e `:100` "la seconda cifra comprende la manutenzione" dicono quello che dice l'etichetta. Il programma usa 2-5 M$ (`costo_test.py:10`, `conti.py:17`): coerente con "solo software (con la manutenzione nel tetto)" (`:108`) e con la definizione di `:100` |
| revisore BASSO: Metrics "SystemVerilog e VHDL" | **Giusta** | WebFetch comunicato (July 1, 2024): "It supports System Verilog and VHDL RTL for digital circuits"; "simulation as a service (SaaS)"; "the customer paying only for what they use" → `:172` |

Frasi del documento intero che potrebbero contraddire le correzioni, cercate con
`grep -n "si contraddice\|solo software\|manutenzione\|nessuna fonte\|stessa fonte\|aspett"`: "si contraddice" non c'è
più; "solo software" a `:74`, `:108`, `:110` usa 2-5 M$, come la definizione; `:133` (cloud o burst = più emulatore),
`:141`, `:161`, `:179` (tempo d'attesa non noto) restano coerenti con `:53-55` e `:78-79`. Nessuna contraddizione.

## Sezioni 1-10 (profondità: strategia)

- **1. Architettura (catena delle conclusioni).** Diagramma sotto. Le correzioni rendono coerente l'anello
  "pezzo 2 → punto 3": AMD dice attesa, il documento dice attesa (RIPORTATO) e simulazione nel frattempo (STIMATO).
  No issues.
- **2. Errori e rimedi.** Registro sotto.
- **3. Sicurezza.** `git diff 8c2f6d47 d14c3d81 -- … | grep -iE "api[_-]?key|token|secret|password"`: 2 righe, tutte e due il testo di questo stesso comando nei rapporti del giro 6, nessun segreto; nessuna spesa. No issues.
- **4. Casi limite dei dati.** "Smaller jobs **may** be on a batch schedule" è scritto "aspettano" (`:53`) e
  "aspettino in coda" (`:78`): la frase esatta è citata subito dopo (`:53-54`), il lettore vede il "may"; non lo conto
  come rilievo. B1 (storia delle riletture).
- **5. Qualità.** B1.
- **6. Prove.** Conti rieseguiti in due modi più a mano (sotto). No issues.
- **7. Prestazioni.** Non applicabile.
- **8. Osservabilità.** Il comando del §6 funziona. No issues.
- **9. Rilascio.** Nessun rilascio. No issues.
- **10. Traiettoria.** Reversibilità 5/5. Nessun debito nuovo.
- **11. Design.** SKIPPED (no UI scope).

## Opinione da CEO sulla tesi (giro 7, invariata nella sostanza)

**No, "molto vendibile" non segue dalla tesi; sì, c'è una porta precisa: il tempo.** Emulatori da milioni: vero
(2-3 M$ l'anno di licenze per sistema Palladium, 3-5 M$ con la manutenzione). Sempre occupati: vero a metà, con clienti
che lo dicono (AMD, SiFive), senza un tempo d'attesa misurato. Vanno in simulazione nel cloud: non scritto da nessuna
fonte; AMD dice che i lavori piccoli aspettano l'emulatore e chiede più emulatore a richiesta. Per noi: regressioni
perse contro Verilator sotto S = 5,55; contro il simulatore a pagamento decide il prezzo della licenza (non pubblico);
contro l'emulatore, sui test della nostra taglia, costiamo di più. La porta è il test lungo che aspetta: si apre solo
con le misure già nel piano (S_c con P3, le tre misure del posto in mezzo). Nessun lavoro nuovo (deciso da Claude, da
rivedere).

## Rilievi (ognuno con prova)

### B1 — BASSO — `EMULATORI.md:24-26`: "i revisori esterni dei giri 1-6 le hanno rilette … (uguali …)"

- **Prova:** al giro 4 il documento riletto (`d69c5078`) aveva fra virgolette `"cloud-scale emulation for startups"` e
  `[webinar "Cloud-Scale Emulation for Startups"]` (`git show d69c5078:docs/rtl-fpga/mercato/emulatori/EMULATORI.md`
  righe 148 e 157); il titolo vero è "Cloud-Scale Emulation for Fast-Moving Startups" (WebFetch del webinar), e il
  revisore del giro 4 lo ha segnalato (`revisore-esterno.md`, giro 4, "B2: titolo esatto del webinar"). Al giro 5 il
  revisore ha trovato "$1.5B+" attribuito alla fonte sbagliata ("stessa fonte", cioè SemiEngineering, invece di
  SemiAnalysis: `git diff 9b8da0d4 8c2f6d47`, riga "Mercato degli emulatori"). Quindi non tutti i giri hanno trovato le
  frasi "uguali". Le frasi di oggi sono giuste: le ho rilette in 9 fonti (sopra), tutte uguali.
- **Perché conta poco:** è una frase sulla storia delle verifiche, non su un numero o una conclusione.
- **Correzione:** "i revisori esterni dei giri 1-6 le hanno rilette con lo stesso strumento; i giri 4 e 5 hanno trovato
  un titolo non esatto e una citazione attribuita alla fonte sbagliata, corretti; al giro 7 le frasi del documento sono
  uguali alle fonti".

## Conti rifatti

```
$ cd /tmp/gs7/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
```
`a` punto 2: 228, 342, 571 $/h; 14,4-36,0 volte f2 → `EMULATORI.md:108`. `c`: 0,12-0,68, 0,14-2,04, 0,0023-0,0136,
0,0027-0,0408 → `:72-74`, `:109-110`. A mano: 2.000.000/8.760 = 228,3; 5.000.000/8.760 = 570,8; 228,3/15,84 = 14,4;
570,8/15,84 = 36,0.

## Registri

### Error & Rescue Registry (capacità)

| Capacità | Cosa può andare storto | Difesa | Stato |
|---|---|---|---|
| Conti | numero sbagliato | due programmi + a mano | ok |
| Citazioni web | frase o attribuzione sbagliata | WebFetch di 9 fonti in questo giro | ok |
| Coerenza interna | frase nuova smentita da un'altra parte | lettura intera, grep | ok |
| Etichette | inferenza senza etichetta | legenda `:22-27`; STIMATO a `:51`, `:79` | ok |
| Storia delle verifiche | dichiarazione più forte dei fatti | revisore-esterno.md, git | B1 aperto |

### Failure Modes Registry

```
  CAPACITÀ        | GUASTO                                    | RIMEDIO? | PROVA?   | SI VEDE? | SCRITTO?
  ----------------|-------------------------------------------|----------|----------|----------|---------
  intestazione    | "uguali" per tutti i giri, ma giri 4-5 no | no       | git, web | Sì       | qui (B1)
```
Nessuna riga con RIMEDIO=N, PROVA=N e SI VEDE=Silenzioso: **0 CRITICAL GAPS**.

### Diagrammi

```
  tesi di Mirco
     +-- pezzo 1 costano milioni ------> Vero (SemiAnalysis 2-3 M$ licenze, 3-5 con manutenzione; Arteris)
     +-- pezzo 2 sempre occupati -------> Vero a metà (HPE, Arteris, AMD, SiFive; nessun tempo)
     |                                     AMD: i piccoli aspettano in batch (RIPORTATO) --+
     +-- pezzo 3 vanno in simulazione --> Vero a metà, per scelta; nessuna fonte           |
     +-- pezzo 4 startup 300-700 M$ ----> Non deciso (Olix; Fractile sopra; Etched fuori) |
                         |                                                                 v
                         v                          punto 3: la porta è il TEMPO (simulazione
     "molto vendibile"? -> non segue                nel frattempo: STIMATO) -> S_c, P3, 3 misure
```

### Stale Diagram Audit

Nessun diagramma ASCII in EMULATORI.md o nei programmi.

## NOT in scope

- Nuove ricerche di mercato o contatti con clienti: escluso dal modo HOLD SCOPE e dalla regola del progetto.
- Correggere `EMULATORI.md`: vietato dal compito (le correzioni le fa il chiamante).

## What already exists

`MERCATO.md` §6-7, `ANALISI.md` §1 e §4, `PREZZI.md` §2.2-2.3, `calcoli/uscita_costo.txt`, i programmi in
`lab/rtl-fpga/mercato/emulatori/`: il documento li riusa tutti.

## Dream state delta

Dopo B1 il documento è il massimo che si può dire senza clienti; mancano le misure del piano (S_c con P3, le tre misure
del posto in mezzo) e un prezzo vero di licenza o di affitto dell'emulatore.

## Implementation Tasks

- [ ] **T1 (P3, umano: ~5 min / CC: ~2 min)** — EMULATORI.md — riscrivere `:24-26` come in B1
  - Surfaced by: Sezione 4 — B1 · Files: `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` · Verify: rilettura con
    `revisore-esterno.md` giri 4-5

JSONL dei compiti: **not persisted** (scrittura fuori dai due rapporti vietata).

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | HEAD = d14c3d81; 7 commit sul documento     |
  | Step 0               | HOLD SCOPE, nessuna nuova scelta di approccio |
  | Section 1  (Arch)    | 0 issues                                    |
  | Section 2  (Errors)  | 5 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 1 caso limite (B1), 0 non gestiti critici   |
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
  | Reality rows         | 7/7 righe, PLAN_REALITY non calcolato, 1 unverified |
  +====================================================================+
```

Decision ledger: nessuna riga nuova (HOLD SCOPE, solo rilievi). `Approval readiness: PASS` (nessun rimedio approvato
in questo giro; le correzioni le decide il chiamante).

Voti del progetto: **0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (B1). Esito: PULITO.** Registro gstack
(`gstack-review-log`, `gstack-decision-log`): **not persisted** (vietato).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 7 (giri 1-7) | clean (not persisted) | mode: HOLD_SCOPE, 0 critical gaps; 1 BASSO |
| Outside Review | Codex (non lanciato) / Claude nativo (Agent assente) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non richiesto per un documento di mercato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna UI |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vietato dal compito); voce nativa unavailable (Agent tool
  assente). Il revisore esterno del progetto lo lancia il chiamante.
- **VERDICT:** CEO CLEARED (giro 7, 0 CRITICO, 0 ALTO); eng review required (non applicabile a questo documento,
  deciso da Claude, da rivedere).

NO UNRESOLVED DECISIONS

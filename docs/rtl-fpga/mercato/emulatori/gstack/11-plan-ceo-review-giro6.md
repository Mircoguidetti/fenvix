# plan-ceo-review, giro 6, su EMULATORI.md (20/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (190 righe) e i programmi in
  `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`, `costo_test.awk` e le 4 uscite), ramo
  `claude/agenti`, HEAD `7b24fd96` (per questi file uguale a `8c2f6d47`: `git diff --stat 8c2f6d47 HEAD -- …` vuoto).
  Diff del giro: `git diff 9b8da0d4 8c2f6d47 -- docs/rtl-fpga/mercato/emulatori lab/rtl-fpga/mercato/emulatori`
  (8 file, +513 −13: §1 tabella righe 2 e 4, §1 punti 1 e 2, §2 riga "Mercato degli emulatori", §3.1 riga Tech Design
  Forums, §3.1 "Cosa ne esce", §4 riga Metrics; `conti.py/.awk` e uscite con l'etichetta "utente anonimo"; rapporti del
  giro 5). Giri precedenti letti: `gstack/09`, `gstack/10`, `revisore-esterno.md` (giri 1-5).
- **File del repo letti per le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/aziende-ai/ANALISI.md` righe 29-60, 100-125,
  197-205, 244-256; `docs/rtl-fpga/mercato/MERCATO.md` righe 54, 151-169, 252-310, 334-340, 378; 
  `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt` (tutto); `studi/prezzi/PREZZI.md` righe 116, 135, 273;
  `docs/rtl-fpga/PIANO-v4.md` righe 79, 569-575.
- **Fonti web rilette o cercate (WebFetch, che riassume; WebSearch):** Tech Design Forums `?p=10441` (2 letture);
  SemiAnalysis EDA Market Primer; ricerche nuove su uso e attese degli emulatori (2 WebSearch; lette SemiEngineering
  26/10/2017 di Schirrmeister e blog Siemens del 05/05/2026: nessun numero di uso o di attesa; il white paper Altair
  HERO rimanda a una pagina Siemens generica, non letto).
- **NON lanciato:** `gstack-skill-start`, telemetria, `gstack-*-log` (review, decision, learnings),
  `gstack-ceo-mode-handoff`, `gstack-plan-reality check`, `gstack-review-read`, `gstack-brain-cache`, Codex e voce
  esterna (vietati dal compito); `git fetch`, commit e push (vietati). Aside non c'è: usati WebSearch e WebFetch.
  Strumento Agent assente in questa istanza: nessun sotto-agente (né revisore 0H, né voce esterna nativa):
  **copertura esterna mancante** (il revisore esterno lo lancia il chiamante). Lanciato solo in lettura:
  `gstack-plan-reality rows --phase ceo` (stampa le righe). Domande interattive saltate: a ogni punto di decisione ho
  preso la raccomandazione, **deciso da Claude, da rivedere**. Copie e conti in `/tmp/gs6/` (`/tmp/gs6/lab`,
  `/tmp/gs6/rifai.sh` → `/tmp/gs6/uscita_rifai.txt`).
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

## Controllo del sistema (prima del passo 0)

`git log` sui due percorsi: 7 commit, i giri 0-5 di questo documento (`ea2bb190` … `8c2f6d47`); dopo `8c2f6d47` il
ramo ha commit su altri file (corsia registri), non su questi. `git status`: pulito. `git stash list`: vuoto. Nessun
documento `/office-hours` per il ramo; il problema è scritto in testa a EMULATORI.md (domanda di Mirco). Interfaccia
utente: nessuna (Sezione 11 saltata).

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): giro 6 di controllo delle correzioni del giro 5 su una domanda
precisa; non si allarga il documento. Profondità: solo strategia. "No new approach decision was needed".

**0A. Premessa.** Il problema vero dietro la tesi di Mirco è: "il lavoro di verifica che non trova posto
sull'emulatore lo pagherebbero a noi, e a che prezzo?". Il documento risponde a questo, non a un sostituto.
Costo del non fare niente: vendere con un argomento ("costiamo meno dell'emulatore") che i numeri smentiscono.

**0B. Riuso.** Riusa `MERCATO.md` §6-7, `ANALISI.md` §1 e §4, `PREZZI.md` §2.2-2.3, `uscita_costo.txt`. Le correzioni
del giro 5 riusano `ANALISI.md:35-42` (Olix, Fractile) e `uscita_costo.txt:15,21,27,33` (L*).

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 6)                          IDEALE A 12 MESI
  tesi in 4 pezzi con fonti; fonte  ---> S_c misurato su 1-2 banchi UVM veri (P3);
  clienti AMD/SiFive: i lavori           le tre misure del posto in mezzo fatte;
  piccoli aspettano o vengono            un prezzo vero di licenza o di affitto
  spostati; la porta è il tempo          dell'emulatore da un cliente
```

### Righe di realtà

```
REALITY: premise-table pass ogni affermazione nuova del giro 5 controllata con fonte (WebFetch) o file del repo; una frase (":52 dove vadano nessuna fonte lo dice") contraddetta dalla fonte citata a :121 (M1); unverified=1 (data di chiusura Siemens-Altair, già scritta come non letta) EMULATORI.md:52
REALITY: already-done pass nessun commit dopo 8c2f6d47 tocca questi file (git diff --stat 8c2f6d47 HEAD vuoto); git fetch non lanciato (vietato) EMULATORI.md:1
REALITY: surface-check pass il comando del §6 (python3 conti.py, awk, diff) rieseguito: uscite uguali EMULATORI.md:187
REALITY: binding-decisions pass CLAUDE.md (etichette, conti in due modi, posizioni, 5 giri) rispettato; il giro 6 parte dopo la scelta "A" di Mirco sulla carta di decisione (contesto del chiamante) EMULATORI.md:22
REALITY: numbers pass tutti i numeri del diff rifatti (L* da uscita_costo.txt:15,21,27,33; caso A e B in tre modi, python, awk, bc) [measured: /tmp/gs6/uscita_rifai.txt] EMULATORI.md:59
REALITY: deferred-asks pass nessuna issue legata EMULATORI.md:171
REALITY: pr-count n/a nessuna PR (solo rapporti) EMULATORI.md:183
```
`PLAN_REALITY`: non calcolato (`gstack-plan-reality check` non lanciato, può scrivere stato).

### Landscape check

Ricerche fatte (WebSearch, senza nomi del progetto): uso percentuale e code degli emulatori; startup che aspettano
l'emulatore e spostano le regressioni in simulazione. **[Livello 1]** chi ha l'emulatore lo condivide e lo tiene
pieno; **[Livello 2]** nessuna fonte nuova con un tempo d'attesa o una percentuale d'uso (SemiEngineering 2017 dà solo
"10 to 15x better utilization than the nearest competing platforms", DICHIARATO e relativo; blog Siemens 2026: niente);
**[Livello 3]** la sola fonte di clienti (AMD) dice che i lavori piccoli **aspettano in batch** il loro turno: il
dolore è il tempo, non lo spostamento in simulazione. Questo pesa sul punto 3 del §1 (vedi M1).

## Le correzioni del giro 5: giuste e complete?

| Rilievo del giro 5 | Esito | Prova |
|---|---|---|
| Revisore ALTO / gstack M1: fonte di clienti AMD e SiFive mancante | **Giusta; quasi completa** | WebFetch di `techdesignforums.com/?p=10441` (2 volte): "Smaller jobs may be on a batch schedule to get on the system when they can."; "When a 5 billion-gate design comes on, it scatters the smaller ones"; "You need to displace the smaller jobs to make way."; "A cloud or burst model is something the industry clearly needs" (contesto: "users want burst access to cloud emulation"); Ullah: "You will never have enough emulators."; Chris Edwards, 28/10/2021, panel DVCon Europe del 26/10/2021. Uguali a `:40`, `:49-52`, `:121`, `:125-129`. Resto: `:52` "dove vadano … nessuna fonte lo dice" contro la prima frase, citata a `:121` → **M1**; `:50` "cioè della nostra taglia" → **B1** |
| Revisore MEDIO: Olix e Fractile | **Giusta** | `ANALISI.md:35-36` (Fractile "Cocotb …, Verilator, Icarus Verilog"; Olix "cocotb e UVM, solo prototipo su FPGA"; nessun emulatore), `:42` e `:199` (Fractile 720 M$ di serie C), `:248` (Olix 312 M$, DICHIARATO), `:105,108` (colonna Emulatore = 0). Esito "Non deciso" invariato: giusto. Resto: 720 M$ è fuori da 300-700 senza dirlo, mentre Etched sì → **B2** |
| BASSO: "$1.5B+" e quote a SemiAnalysis | **Giusta e completa** | WebFetch SemiAnalysis: "Hardware emulation alone is a $1.5B+ market."; "Cadence Palladium 55-60% share, Synopsys ZeBu 35-40%" → `:99` |
| BASSO: L* con la sua condizione | **Giusta e completa** | `uscita_costo.txt:21` (3.61), `:15` (9.10) Piano B, G 20,6, GEM media, prezzo 23; `:33` (58.78), `:27` (189.60) con G 2,296; `MERCATO.md:300-301` uguale → `:59-60` |
| BASSO: "cliente" → "utente anonimo" nei programmi | **Giusta e completa** | `grep -rn "da un cliente" lab/rtl-fpga/mercato/emulatori/ EMULATORI.md` → niente; `conti.py:45`, `conti.awk:34`, `uscita.txt:31`, `uscita_awk.txt:31` aggiornati; `diff` vuoti (sotto) |
| BASSO: §4 "Metrics (migliaia di lavori)" | **Giusta** | `:167` "un utente che valutava Metrics ('thousands of simulations in parallel', come obiettivo)"; deepchip 580 (giro 5): "being able to scale to thousands of simulations in parallel" |

Frasi del documento intero che contraddicono le correzioni: cercate con
`grep -n "nessuna fonte\|stessa fonte\|da un cliente\|700"`. `:49` (quanto spesso si va nel cloud: nessuna fonte lo
misura) vera; `:129` e `:175` (tempo d'attesa e percentuale d'uso) vere anche dopo le 2 ricerche nuove; `:137`
("nessuno di questi è 'l'emulatore è pieno'") e `:157` ("quando l'emulatore è pieno spostiamo i test lunghi in
simulazione": non trovato) vere: la fonte AMD non parla di simulazione. Resta solo `:52` (M1).

## Sezioni 1-10 (profondità: strategia)

- **1. Architettura (catena delle conclusioni).** Diagramma sotto. M1: un anello del punto 1 ("dove vadano nessuna
  fonte lo dice") non è coerente con la fonte del §3.1. Gli esiti della tabella §1 non cambiano.
- **2. Errori e rimedi.** Registro sotto.
- **3. Sicurezza.** Nessun segreto (`grep -niE "key|token|secret|password"` sui file: niente); nessuna spesa. No issues.
- **4. Casi limite dei dati.** Conti: caso B sotto l'1 resta vero anche con l'emulatore usato al 4,1% (giro 5). Fonti:
  B1 (taglia dei "smaller jobs" non scritta nella fonte), B2 (720 M$ fuori intervallo).
- **5. Qualità.** B1, B2 (etichetta e coerenza dell'intervallo).
- **6. Prove.** Ogni numero ha il secondo modo (`.awk`) e un terzo (`bc`); tutti uguali (sotto). No issues.
- **7. Prestazioni.** Non applicabile (programmi di 17-69 righe).
- **8. Osservabilità.** Il §6 dice come rifare i conti; rieseguito: funziona. No issues.
- **9. Rilascio.** Nessun rilascio; il documento è nel ramo. No issues.
- **10. Traiettoria.** Reversibilità 5/5. M1 sposta peso dal pezzo 3 ("vanno in simulazione") al punto 3 ("il tempo").
- **11. Design.** SKIPPED (no UI scope).

## Opinione da CEO sulla tesi (giro 6)

**No, la tesi così com'è non basta per dire "molto vendibile"; sì, apre una porta precisa.** Con i dati del documento:

1. **Emulatori da milioni: vero** (SemiAnalysis 2-5 M$ l'anno di solo software per sistema; Arteris 1 M$ per partire).
2. **Sempre occupati: vero a metà, e ora con clienti che lo dicono** (AMD: i lavori piccoli aspettano in batch e
   vengono spostati dai chip grandi; SiFive: "You will never have enough emulators"). Ma quanto si aspetta non lo
   scrive nessuno.
3. **Quindi vanno in simulazione nel cloud: non provato.** La sola fonte di clienti dice che i lavori piccoli
   **aspettano** l'emulatore, e chiede più emulatore a richiesta ("cloud or burst"), non più simulazione. La
   simulazione nel cloud esiste, ma soprattutto per scelta (regressioni, banchi UVM) e per i picchi di licenze.
4. **Startup da 300-700 M$:** non deciso. Olix (312 M$) e Fractile (720 M$) negli annunci non nominano emulatori: per
   loro il concorrente è Verilator o il simulatore a pagamento, non l'emulatore pieno.
5. **Per noi:** il lavoro di regressione (il grosso) lo perdiamo contro Verilator sotto S = 5,55 e contro il simulatore
   a pagamento decide il prezzo della licenza, che non è pubblico; contro l'emulatore, sui test della nostra taglia,
   costiamo di più (0,002-0,04 volte noi). La porta vera è **il tempo**: il test lungo che aspetta l'emulatore (la fonte
   AMD dice proprio che aspetta) o un banco non riscritto. Questa porta si apre solo con le misure già nel piano (S_c
   con P3, le tre misure del posto in mezzo). Raccomandazione: tenere le misure del piano come prossimo passo; nessun
   lavoro nuovo (deciso da Claude, da rivedere).

## Rilievi (ognuno con prova)

### M1 — MEDIO — `EMULATORI.md:52`: "dove vadano quei lavori nessuna fonte lo dice" contro la fonte citata a `:121`

- **Prova:** `:121` cita la fonte AMD: "Smaller jobs may be on a batch schedule to get on the system when they can."
  (WebFetch, 2 letture, stessa frase). La fonte quindi dice dove stanno i lavori piccoli: in coda (batch) per tornare
  sull'emulatore quando c'è posto; non dice che vadano in simulazione (WebFetch: "it doesn't describe a process for
  moving jobs between simulation and FPGA prototyping"). `:52` scrive invece che dove vadano "nessuna fonte lo dice".
- **Perché conta:** è l'unico dato di clienti su cosa succede ai lavori spostati, e va contro il pezzo 3 della tesi
  ("vanno in simulazione") e a favore del punto 3 del §1 (la porta è il tempo di attesa). Gli esiti della tabella §1
  non cambiano.
- **Correzione:** `:52` → "La fonte dice che i lavori piccoli aspettano in batch il loro turno sull'emulatore ('Smaller
  jobs may be on a batch schedule…'); quanto aspettano non è misurato, e che vadano in simulazione nessuna fonte lo
  dice (§3.2)". Nel punto 3 (`:73-75`) si può rimandare a questa frase.

### B1 — BASSO — `EMULATORI.md:50`: "i lavori piccoli, cioè della nostra taglia" non è nella fonte

- **Prova:** la fonte dà una sola taglia, "a 5 billion-gate design"; dei "smaller jobs" non dà la taglia (WebFetch).
  Un lavoro "piccolo" accanto a 5 miliardi di porte può essere di centinaia di milioni di porte; il documento stesso
  dice che un chip da 1 miliardo nelle nostre 8 FPGA non entra (`:70`). La frase sta dentro una citazione RIPORTATO
  senza etichetta propria.
- **Correzione:** "i lavori piccoli (fra cui quelli della nostra taglia, STIMATO) vengono spostati".

### B2 — BASSO — `EMULATORI.md:42`: Fractile (720 M$) fuori dall'intervallo 300-700 senza dirlo

- **Prova:** `:42` mette Fractile "(720 M$ di serie C)" fra gli esempi della riga "Le startup da 300-700 M$" e poi
  scrive "Etched (800 M$, fuori dall'intervallo)". 720 > 700 (`ANALISI.md:42,199`: "Fractile 720 M$ di serie C").
- **Correzione:** "Fractile (720 M$ di serie C, appena sopra l'intervallo)".

## Conti rifatti (tre modi)

```
$ cd /tmp/gs6/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
$ sh /tmp/gs6/rifai.sh      # terzo modo, bc
noi=15.84 quota=1 sw: .285982 - 1.668233  sw+hw: .337051 - 5.004701
noi=15.84 quota=0.02 sw: .005719 - .033364  sw+hw: .006740 - .100094
noi=38.84 quota=1 sw: .116631 - .680350  sw+hw: .137458 - 2.041052
noi=38.84 quota=0.02 sw: .002332 - .013607  sw+hw: .002749 - .040821
```
Uguali a `uscita_costo_test.txt` e al documento (`:69-71`, `:105-106`). L*: letto da `uscita_costo.txt` (sopra).

## Registri

### Error & Rescue Registry (capacità)

| Capacità | Cosa può andare storto | Difesa | Stato |
|---|---|---|---|
| Conti | numero sbagliato | due programmi + bc | ok |
| Citazioni web | frase o attribuzione sbagliata | WebFetch per ogni frase nuova | ok |
| Coerenza interna | frase smentita da una fonte dello stesso documento | lettura intera, grep | M1 aperto |
| Etichette | inferenza dentro una citazione | legenda `:22-27` | B1 aperto |
| Intervallo della domanda | esempio fuori intervallo non segnato | — | B2 aperto |

### Failure Modes Registry

```
  CAPACITÀ        | GUASTO                               | RIMEDIO? | PROVA?  | SI VEDE? | SCRITTO?
  ----------------|--------------------------------------|----------|---------|----------|---------
  §1 punto 1      | "nessuna fonte" ma la fonte di :121 c'è| no      | WebFetch| Sì       | qui (M1)
  §1 punto 1      | taglia dei lavori piccoli inferita   | no       | WebFetch| Sì       | qui (B1)
  §1 riga 4       | 720 M$ fuori intervallo non segnato  | no       | ANALISI | Sì       | qui (B2)
```
Nessuna riga con RIMEDIO=N, PROVA=N e SI VEDE=Silenzioso: **0 CRITICAL GAPS**.

### Diagrammi

```
  tesi di Mirco
     +-- pezzo 1 costano milioni ------> Vero (SemiAnalysis, Arteris)
     +-- pezzo 2 sempre occupati -------> Vero a metà (HPE, Arteris, AMD, SiFive; nessun tempo)
     |                                     AMD: i piccoli aspettano in batch  ---+
     +-- pezzo 3 vanno in simulazione --> Vero a metà, per scelta; nessuna fonte |  [M1: :52]
     +-- pezzo 4 startup 300-700 M$ ----> Non deciso (Olix, Fractile*, Etched)   |  [B2: *720]
                         |                                                       v
                         v                                    punto 3: la porta è il TEMPO
     "molto vendibile"? -> non segue: regressioni perse (S<5,55), licenza non pubblica,
                            emulatore più economico per test (caso B) -> misure S_c, P3, 3 misure
```

### Stale Diagram Audit

Nessun diagramma ASCII in EMULATORI.md o nei programmi.

## NOT in scope

- Nuove ricerche di mercato o contatti con clienti (regola del progetto): rifiutato dal modo HOLD SCOPE.
- Correggere `EMULATORI.md` e i programmi: vietato dal compito (le correzioni le fa il chiamante).

## What already exists

`MERCATO.md` §6-7 (soglie, L*), `ANALISI.md` §1 e §4 (velocità emulatore, Olix, Fractile), `PREZZI.md` §2.2-2.3,
`uscita_costo.txt`; il documento li riusa tutti.

## Dream state delta

Il documento, dopo M1, è il massimo che si può dire senza clienti; mancano solo le misure del piano (S_c con P3, le tre
misure del posto in mezzo) e un prezzo vero di licenza o di affitto dell'emulatore.

## Implementation Tasks

- [ ] **T1 (P2, umano: ~10 min / CC: ~3 min)** — EMULATORI.md — riscrivere `:52` come in M1
  - Surfaced by: Sezione 1 — M1 · Files: `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` · Verify: WebFetch della fonte, grep "nessuna fonte"
- [ ] **T2 (P3, ~5 min / ~2 min)** — EMULATORI.md — B1 e B2 (STIMATO a `:50`; "appena sopra l'intervallo" a `:42`)
  - Surfaced by: Sezioni 4-5 · Files: idem · Verify: rilettura

JSONL dei compiti: **not persisted** (scrittura fuori dai due rapporti vietata).

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito; 7 commit sui file; HEAD = 8c2f6d47 per i file |
  | Step 0               | HOLD SCOPE, nessuna nuova scelta di approccio |
  | Section 1  (Arch)    | 1 issue (M1)                                |
  | Section 2  (Errors)  | 5 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 2 casi limite (B1, B2), 0 non gestiti critici |
  | Section 5  (Quality) | 2 issues (B1, B2)                           |
  | Section 6  (Tests)   | diagramma fatto, 0 gaps                     |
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
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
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

Voti del progetto: **0 CRITICO, 0 ALTO, 1 MEDIO (M1), 2 BASSO (B1, B2). Esito: PULITO.** Correzioni non applicate
(vietato dal compito). Registro gstack (`gstack-review-log`, `gstack-decision-log`): **not persisted** (vietato).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 6 (giri 1-6) | clean (not persisted) | mode: HOLD_SCOPE, 0 critical gaps; 1 MEDIO, 2 BASSO |
| Outside Review | Codex (non lanciato) / Claude nativo (Agent assente) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | non richiesto per un documento di mercato |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna UI |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, non lanciato (vietato dal compito); voce nativa unavailable (Agent tool
  assente). Il revisore esterno del progetto lo lancia il chiamante.
- **VERDICT:** CEO CLEARED (giro 6, 0 CRITICO, 0 ALTO); eng review required (non applicabile a questo documento,
  deciso da Claude, da rivedere).

NO UNRESOLVED DECISIONS

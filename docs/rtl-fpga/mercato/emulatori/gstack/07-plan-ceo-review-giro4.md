# plan-ceo-review, giro 4, su EMULATORI.md (19/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (182 righe, HEAD `d69c5078`, ramo
  `claude/agenti`) e i programmi in `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`,
  `costo_test.awk` e le 4 uscite). Diff del giro: `git diff 0eed4c76 d69c5078` (12 file, +497 −66: tolti `banco_uvm.*`,
  riscritti §1 punto 2 e 4, §2 due righe, §3.1 data di Rizzatti, §3.2 punto 1, §4 riga Amdahl, §6). Giri precedenti
  letti: `gstack/01`-`06` e `revisore-esterno.md`.
- **File del repo letti per le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/mercato/MERCATO.md` righe 50-75, 243-306,
  330-340, 377-381; `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt` righe 13-21, 60; `docs/rtl-fpga/aziende-ai/ANALISI.md`
  righe 44-84; `docs/rtl-fpga/testbench-clienti/STIMA.md` righe 19, 30; `docs/rtl-fpga/PIANO-v4.md` righe 79, 536-550.
- **Fonti web rilette (WebFetch, che riassume; WebSearch):** scheda Palladium Z1 (Cadence); articolo DVCon di Mentor;
  SemiAnalysis EDA Market Primer; Semiconductor Engineering 29/10/2020; white paper Cadence sul cloud. Ricerche nuove su
  code e tempi di attesa degli emulatori (1 WebSearch, 3 pagine lette: blog Siemens 08/09/2026 sullo studio 2026, blog
  Siemens 05/05/2026, Chobisa su Design & Reuse 03/02/2025): nessun tempo di attesa né percentuale d'uso.
- **NON lanciato:** `gstack-skill-start`, telemetria, `gstack-*-log` (review, decision, learnings),
  `gstack-ceo-mode-handoff`, `gstack-plan-reality check`, `gstack-review-read`, `gstack-brain-cache`, Codex e voce
  esterna (vietati dal compito); `git fetch`, commit e push (vietati). Aside non c'è: usati WebSearch e WebFetch. Agent
  tool assente in questa istanza: nessun sotto-agente (né revisore 0H, né voce esterna nativa): **copertura esterna
  mancante**. Lanciato solo in lettura: `gstack-plan-reality rows --phase ceo` (stampa le righe). Domande interattive
  saltate: a ogni punto di decisione ho preso la raccomandazione, **deciso da Claude, da rivedere**. Copie e conti in
  `/tmp/gs4/` (`/tmp/gs4/lab`, `/tmp/gs4/conti/rifai.sh` → `uscita_rifai.txt`).
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.**

## Controllo del sistema (prima del passo 0)

`git log`: ultimi commit sono i giri 0-3 di questo documento (`ea2bb190`, `d025af93`, `0eed4c76`, `d69c5078`).
`git status`: pulito. Nessun documento di design `/office-hours` per il ramo; il problema è scritto in testa a
EMULATORI.md (domanda di Mirco). Interfaccia utente: nessuna (Sezione 11 saltata).

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): è il giro 4 di correzioni su una domanda precisa; serve
controllare le correzioni del giro 3, non allargare. Profondità: solo strategia. Nessuna nuova scelta di approccio.

**0A. Premessa.** La domanda di Mirco: "emulatori da milioni ma sempre occupati, quindi molti test vanno in
simulazione nel cloud, anche nelle startup da 300-700 M$: il prodotto è molto vendibile?". Il problema vero dietro la
domanda è "il lavoro che resta fuori dall'emulatore lo pagherebbero a noi, e a che prezzo?". Il documento risponde a
questo, non a un sostituto.

**0B. Riuso.** Il documento riusa `MERCATO.md` §6-7, `ANALISI.md` §1 punto 3, `PREZZI.md` §2.2-2.3, `STIMA.md`,
`REVISIONE.md`. Nessun conto rifatto da zero dove ce n'era già uno.

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 4)                          IDEALE A 12 MESI
  tesi in 4 pezzi con fonti;       --->  S_c misurato su 1-2 banchi UVM veri (P3);
  costo per test contro l'emulatore      le tre misure del posto in mezzo fatte;
  dichiarato "non deciso";               un prezzo vero di licenza o di affitto
  S_c e posto in mezzo non misurati      dell'emulatore da un cliente
```
Il documento va in quella direzione: non promette niente che le misure del piano non possano chiudere.

### Righe di realtà

```
REALITY: premise-table pass affermazioni nuove del giro 3 controllate con fonte (Palladium Z1, DVCon, ANALISI §1 punto 3) e conti; tutte tornano; unverified=1 (data di chiusura Siemens-Altair, già scritta come non letta) EMULATORI.md:61-68,100-101,131-133,158
REALITY: already-done pass nessun conto rifatto dove il repo ne aveva uno; git fetch non eseguito (vietato) EMULATORI.md:14-20
REALITY: surface-check pass comando di §6 eseguito per conti e costo_test: 6 diff vuoti EMULATORI.md:177-178
REALITY: binding-decisions pass regola CLAUDE.md "mai ritirare senza dato verificato" rispettata: nessuna idea ritirata, un argomento di vendita tolto con il dato (giro 3) CLAUDE.md:Posizioni
REALITY: numbers pass tutti i numeri rifatti in un terzo modo (bc) e uguali; due etichette mancanti, vedi B1 e B2 EMULATORI.md:99-101
REALITY: deferred-asks pass nessun issue collegato EMULATORI.md:3
REALITY: pr-count n/a documento di ricerca, nessuna PR EMULATORI.md:1
```

### Landscape check

- **Livello 1 (strada nota):** chi ha l'emulatore lo riempie e, quando è pieno, affitta altro emulatore (Palladium
  Cloud, ZeBu Cloud); le regressioni girano in simulazione su molte CPU con licenze.
- **Livello 2 (ricerca di questo giro):** nessuna fonte nuova con tempi di attesa o percentuali d'uso. Blog Siemens
  05/05/2026 parla solo di modelli da "10 billion+ gate" su "four emulation towers"; il blog del 08/09/2026 sullo studio
  2026 di Wilson non parla di emulazione; Chobisa (Siemens, 2025) parla di "usable capacity", senza code.
- **Livello 3 (primi principi):** se emulatore e noi sono frenati dallo stesso banco UVM sulla CPU, il costo per test
  diventa il rapporto fra i costi orari: 5,88-14,70 volte noi al prezzo medio (solo software, un lavoro;
  `/tmp/gs4/conti/rifai.sh`), diviso N con N lavori. Il segno dipende da due numeri non pubblici: il documento lo dice
  ("non è deciso").

## Le correzioni del giro 3: giuste e complete?

| Rilievo giro 3 | Applicato? | Controllo |
|---|---|---|
| A1/R1 ALTO: soglia S_c contro l'emulatore valida solo se un test tiene tutto l'emulatore | **Sì, completo** | `banco_uvm.*` tolti (`git diff --stat`); `:61-68` "non è un argomento che possiamo usare", "con N lavori il costo per test si divide per N", "non è deciso"; `:100` condizione scritta nella riga; `:101` riga nuova su N; `:75-77` "Decide due cose insieme"; `grep banco_uvm` nel repo fuori da `gstack/`: niente |
| M1/R2 MEDIO: 10× di Mentor usato come tetto fisso | **Sì, giusto** | `:158` "il tetto è 1 diviso il peso della parte che resta sulla CPU"; DVCon (WebFetch): "demands two separate hierarchies—one synthesizable and the other untimed", "assertions, and constraint-solving consume around 10% of the simulation run-time", "prevents overall testbench acceleration speed-up from reaching even a factor of 10", "you get a 5X speed-up over simulation" con "80% … design and 20% on the testbench" |
| B1/R3 BASSO: Rizzatti "circa 2019" | **Sì, completo** | `grep -n "2019\|Rizzatti"`: `:97`, `:113`, `conti.py:12-13`, `conti.awk:10`, `uscita*.txt:6` tutti 2023; i due "2019" restanti (`:40`, `:111`) sono il white paper Cadence ("10748 08/19", giusto) |
| Revisore giro 3 BASSO: compilazione "ore" | **Sì** | `:131-133` "ore sui chip interi secondo Samsung; sui blocchi le fonti si contraddicono e resta aperto"; `ANALISI.md:53-63` dice proprio questo |
| Citazione nuova: Palladium Z1 | **Giusta** | scheda Cadence (WebFetch): "supporting a single user or up to 2304 simultaneous users", "industry-best 4MG job-size granularity"; 2.304 è il massimo (GXL, 9,2 miliardi di porte): il documento scrive "arriva a", giusto |

**Frasi rimaste che contraddicono le correzioni:** nessuna. Cercate con `grep -n "banco_uvm\|almeno\|0,68-1,70\|tre
cose\|circa 2019\|più caro\|costiamo meno\|sotto 10\|meno di 10\|per test"`: restano solo le frasi corrette (`:54`,
`:61-68`, `:98`, `:131`, `:158`). §1 punto 3 ("lo hai adesso, con lo stesso banco") e §3.2 punto 1 ("il banco UVM va
riscritto") sono coerenti con la §4 nuova.

## Sezioni 1-10 (profondità: strategia)

- **1. Architettura (catena delle conclusioni).** Diagramma sotto. Nessun rilievo: ogni conclusione di §1 rimanda a
  una riga di §2-§4 o a un file del repo, e le righe tornano.
- **2. Errori e rimedi.** Registro sotto (capacità, non codice). Nessun buco critico.
- **3. Sicurezza.** Nessun dato sensibile; ricerche web senza nomi del progetto. Nessun rilievo.
- **4. Flussi di dati e casi limite.** Casi controllati: N = 1 (chip intero, Etched): emulatore 0,12-0,68 volte noi,
  quindi "costiamo meno" non regge; N grande: l'emulatore costa ancora meno; banco che pesa tutto: 5,88-14,70 volte noi
  diviso N. In tutti i casi il testo "non è deciso, non usarlo per vendere" resta vero. Nessun rilievo.
- **5. Qualità.** B1 (etichetta mancante in `:101`), B2 (ipotesi del conto non scritte in `costo_test.py`).
- **6. Prove.** Conti rifatti in un terzo modo (`bc`, `/tmp/gs4/conti/rifai.sh`): 228/342/571 $/h; 14,4-36,0;
  0,12-0,68, 0,29-1,67, 0,14-2,04, 0,34-5,00; 9 righe di Mentor (58,4-490,4; Face Recognition 273,6); 0,20-1,67%;
  2,5 sviluppatori; 2,40 $/h. Tutti uguali alle uscite salvate.
- **7. Prestazioni.** Non applicabile (programmi di 10-46 righe).
- **8. Osservabilità.** Il comando di §6 per rifare i conti funziona (6 `diff` vuoti). Nessun rilievo.
- **9. Rilascio.** Documento; reversibile con git. Nessun rilievo.
- **10. Traiettoria.** Reversibilità 5/5. Il documento rimanda alle misure del piano (P3, tre misure di `ANALISI.md`),
  non apre lavoro nuovo.
- **11. Design.** SKIPPED (no UI scope).

## Rilievi (ognuno con prova)

### B1 — BASSO — `EMULATORI.md:101`: riga sui lavori in parallelo senza etichetta STIMATO

- **Prova:** `sed -n 101p EMULATORI.md | grep -o "MISURATO\|STIMATO\|DICHIARATO\|RIPORTATO"` stampa solo `DICHIARATO`
  (riferito a Palladium Z1). "il costo per test si divide per N" è un ragionamento (STIMATO per la legenda di `:22-23`),
  e la terza colonna ("Etichetta e fonte") dice solo "quindi il costo per test contro l'emulatore non è deciso".
  `CLAUDE.md` chiede le etichette su ogni numero.
- **Correzione:** terza colonna: "STIMATO (ragionamento: N lavori uguali alla stessa velocità); quindi il costo per test
  contro l'emulatore non è deciso".

### B2 — BASSO — `costo_test.py:1-5` e `costo_test.awk:1`: le due ipotesi del conto, ora scritte nel documento, non sono nel programma

- **Prova:** `grep -n -i "tutto\|intero\|banco\|lavori" costo_test.py costo_test.awk uscita_costo_test.txt`: nessuna
  riga sull'ipotesi (le sole righe trovate, `costo_test.py:1,5,8` e `costo_test.awk:2`, sono "Costo per lo STESSO
  test", l'ammortamento, il ciclo sui prezzi e `BEGIN {`). Il documento,
  dopo il giro 3, dice che il conto vale solo con "un test che occupa tutto l'emulatore, banco già portato
  sull'emulatore" (`:61-62`, `:100`). È lo stesso tipo di buco del B1 del giro 3 (correzione nel documento, non nei
  programmi). La regola "Ogni calcolo: scritto cosa si conta" (`CLAUDE.md`) chiede di scriverlo nel programma.
- **Correzione:** in `costo_test.py` e `costo_test.awk` una riga di commento: "Ipotesi: un test occupa tutto l'emulatore
  (con N lavori insieme il costo per test si divide per N) e il banco è già portato sull'emulatore (velocità 21,6-50,4
  volte il nostro traguardo, ANALISI.md); STIMATO". Uscite invariate.

## Opinione da CEO (la domanda di Mirco)

**No, "molto vendibile" non segue dalle fonti; sì, Mirco ha ragione su un pezzo che conta.** Sono d'accordo con il
documento, con le prove rilette in questo giro:

1. **Gli emulatori costano milioni:** vero ("$2-3M in annual software licensing", SemiAnalysis, RIPORTATO).
2. **Sono pieni:** vero che chi li ha li tiene pieni apposta ("You have to keep the emulator busy", HPE, RIPORTATO);
   "sempre" non è misurato da nessuna fonte che ho trovato, neanche in questo giro.
3. **Quindi i test vanno in simulazione:** quando l'emulatore è pieno il venditore vende altro emulatore ("when peak
   project needs exceed available emulation capacity", Cadence, DICHIARATO). La simulazione nel cloud c'è, ma per le
   regressioni ("tens of thousands of small or medium size compute nodes may be needed", Cadence, DICHIARATO), dove
   conta il costo per test e contro Verilator perdiamo sotto S = 5,55 (`MERCATO.md:252`).
4. **Startup da 300-700 M$:** l'unico esempio con numeri (Etched, 800 M$) usa 16 ZeBu "for complete Sohu chip
   emulation" (DICHIARATO): non dice che hanno "un emulatore solo".

**Dove la tesi è utile per vendere:** il test lungo di sottosistema che aspetta (turno sull'emulatore, compilazione,
banco da riscrivere) e intanto gira per ore nel simulatore. Lì si vende il tempo, non il prezzo per test. Le misure
che decidono sono già nel piano: S_c (P3) e le tre misure del posto in mezzo, con la nostra compilazione per prima
(oggi 5,84-7,19 volte Verilator, `MERCATO.md:338`). Il documento lo dice; non cambierei la conclusione.

## Diagrammi

```
  CATENA DELLE CONCLUSIONI (§1)
  fonti §2 (costo) ─────┐
  fonti §3.1 (code) ────┼──> tabella §1 (4 pezzi) ──> punto 1 (Mirco ha ragione: lavoro in simulazione)
  fonti §3.2 (motivi) ──┘                         ├─> punto 2 (non "molto vendibile": regressioni, L*, S_c, emulatore non deciso)
  MERCATO §6 (S, S_c, L*) ────────────────────────┤
  costo_test.py (0,12-0,68, ipotesi N=1) ─────────┘
                                                   └─> punto 3 (porta: tempo) ──> punto 4 (misure: S_c/P3, tre misure ANALISI)

  CONTO PER TEST CONTRO L'EMULATORE (casi limite)
  banco portato, N = 1 ──> 0,12-0,68 × noi   (emulatore più economico)
  banco portato, N > 1 ──> (0,12-0,68)/N     (ancora più economico)
  banco che pesa tutto ─> 5,88-14,70/N × noi (dipende da N: non deciso)
```

## Registro errori e rimedi (capacità)

| Capacità | Cosa può andare storto | Rimedio nel documento | Chi deve verificare |
|---|---|---|---|
| Citazioni web | lo strumento riassume male una frase | §5 ultima riga: confrontare con il PDF prima di un documento per soldi | chi scrive il documento per i clienti |
| Conto per test | ipotesi N = 1 e banco portato dimenticate | scritte in §1 e §2; non nel programma (B2) | autore, correzione B2 |
| S_c | non misurato | §5, P3 nel piano | piano P3, sì di Mirco |
| Tempi di attesa | nessuna fonte | §5 "resta non noto" | nessuno senza clienti |

## Registro dei modi di guasto

```
  CAPACITÀ        | GUASTO                         | RIMEDIO? | PROVA?  | SI VEDE? | SCRITTO?
  ----------------|--------------------------------|----------|---------|----------|---------
  conto per test  | usato per vendere "costiamo    | Sì (§1)  | Sì (bc) | Sì       | Sì
                  | meno" senza N                  |          |         |          |
  etichette       | numero senza etichetta (B1)    | no       | grep    | Sì       | qui
  citazioni PDF   | frase riassunta male           | Sì (§5)  | WebFetch| Sì       | Sì
```
Nessun buco critico.

## Fuori ambito

- Cercare clienti per misurare i tempi di attesa (regola del progetto: niente contatti senza il sì di Mirco).
- Rifare il modello di S_c di `MERCATO.md` §6 (fuori dal documento).

## Cosa esiste già

`MERCATO.md` §6-7 (S, S_c, L*, P3), `ANALISI.md` §1 punto 3 (velocità e compilazione dell'emulatore, tre misure),
`PREZZI.md` §2.2-2.3 (nessun prezzo pubblico), `STIMA.md` (UVM 15 su 19). Tutti riusati.

## Delta rispetto all'ideale

Mancano solo le misure (S_c, tre misure del posto in mezzo) e un prezzo vero di licenza o d'affitto: nessuna è
ottenibile dal pubblico.

## Voce esterna

Non disponibile: Codex vietato dal compito; Agent tool assente in questa istanza (nessun sotto-agente nativo).
Copertura esterna mancante; nessun credito di revisione pulita dalla voce esterna. Il revisore esterno lo lancia la
sessione principale.

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | diff 12 file; correzioni giro 3 complete    |
  | Step 0               | HOLD, solo strategia, nessuna scelta nuova  |
  | Section 1  (Arch)    | 0 issues found                              |
  | Section 2  (Errors)  | 4 capacità mappate, 0 GAPS critici          |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 casi limite mappati, 0 non gestiti        |
  | Section 5  (Quality) | 2 issues found (B1, B2)                     |
  | Section 6  (Tests)   | conti rifatti in un terzo modo, 0 gaps      |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 0           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | unavailable (Codex vietato, Agent assente)  |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (catena delle conclusioni, casi limite)   |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY non lanciato), 1 unverified |
  +====================================================================+
```

Voti del progetto: **0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (B1, B2). Esito: PULITO.** Correzioni non applicate: il
compito permette di scrivere solo i due rapporti.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 (giri 1-4) | clean | mode: HOLD_SCOPE, 0 critical gaps; 2 BASSO |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review (Codex vietato, Agent assente) |
| Eng Review | `/review` | Architecture & tests (required) | 1 in questo giro | clean | vedi `08-review-giro4.md` |
| Design Review | — | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | — | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (vietato dal compito), no completed external review.
- **VERDICT:** CEO CLEARED (giro 4, 0 CRITICO, 0 ALTO); registro gstack non scritto (`gstack-review-log` vietato),
  quindi questa riga è **not persisted**.

NO UNRESOLVED DECISIONS

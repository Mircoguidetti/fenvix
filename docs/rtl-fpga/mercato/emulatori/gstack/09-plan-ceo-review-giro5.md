# plan-ceo-review, giro 5, su EMULATORI.md (19/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (184 righe, HEAD `9b8da0d4`, ramo
  `claude/agenti`) e i programmi in `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`,
  `costo_test.awk` e le 4 uscite). Diff del giro: `git diff d69c5078 9b8da0d4` (8 file, +481 −20: §1 punti 1 e 2, §2
  riga nuova "Spesa del mercato", righe caso A e caso B, §3.2 punti 1 e 3, §3.2 ZeBu Cloud, §4 titolo del webinar;
  `costo_test.py/.awk` con il caso B e le ipotesi; uscite con 4 righe in più; rapporti del giro 4). Giri precedenti
  letti: `gstack/01`-`08` e `revisore-esterno.md`.
- **File del repo letti per le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/mercato/MERCATO.md` righe 54, 252, 255-310,
  319-340, 378-379; `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt` righe 14-60; `docs/rtl-fpga/aziende-ai/ANALISI.md`
  righe 40-70; `studi/prezzi/PREZZI.md` righe 106-141; `docs/rtl-fpga/PIANO-v4.md` §9 (righe 667-698);
  `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` righe 19-20, 46, 104-111; `docs/rtl-fpga/debug-e-luce/memo-debug-v4.md`
  riga 30 (per vedere se una fonte era già nel repo).
- **Fonti web rilette o nuove (WebFetch, che riassume; WebSearch):** deepchip ESNUG 580-02; Semiconductor Engineering
  27/05/2021 e 29/10/2020; SemiAnalysis EDA Market Primer; webinar Synopsys; scheda Palladium Z1 (Cadence). Ricerca
  nuova (1 WebSearch) su code e capacità degli emulatori: trovata e letta 3 volte **Tech Design Forums, "Emulation's
  scheduling challenge", 28/10/2021** (panel DVCon Europe), fonte nuova per il documento (vedi M1).
- **NON lanciato:** `gstack-skill-start`, telemetria, `gstack-*-log` (review, decision, learnings),
  `gstack-ceo-mode-handoff`, `gstack-plan-reality check`, `gstack-review-read`, `gstack-brain-cache`, Codex e voce
  esterna (vietati dal compito); `git fetch`, commit e push (vietati). Aside non c'è: usati WebSearch e WebFetch. Agent
  tool assente in questa istanza: nessun sotto-agente (né revisore 0H, né voce esterna nativa): **copertura esterna
  mancante**. Lanciato solo in lettura: `gstack-plan-reality rows --phase ceo` (stampa le righe). Domande interattive
  saltate: a ogni punto di decisione ho preso la raccomandazione, **deciso da Claude, da rivedere**. Copie e conti in
  `/tmp/gs5/` (`/tmp/gs5/lab`, `/tmp/gs5/rifai.sh` → `/tmp/gs5/uscita_rifai.txt`).
- **Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO.**

## Controllo del sistema (prima del passo 0)

`git log`: gli ultimi 5 commit sono i giri 0-4 di questo documento (`ea2bb190` … `9b8da0d4`). `git status`: pulito.
`git stash list`: vuoto. Nessun documento di design `/office-hours` per il ramo; il problema è scritto in testa a
EMULATORI.md (domanda di Mirco). Interfaccia utente: nessuna (Sezione 11 saltata).

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): giro 5 di correzioni su una domanda precisa; il compito è
controllare le correzioni del giro 4 e la coerenza del documento, non allargarlo. Profondità: solo strategia. Nessuna
nuova scelta di approccio ("No new approach decision was needed").

**0A. Premessa.** La domanda di Mirco: "emulatori da milioni ma sempre occupati, quindi molti test vanno in
simulazione nel cloud, anche nelle startup da 300-700 M$: il prodotto è molto vendibile?". Il problema vero è "il lavoro
che non trova posto sull'emulatore lo pagherebbero a noi, e a che prezzo?". Il documento risponde a questo.

**0B. Riuso.** Il documento riusa `MERCATO.md` §6-7, `ANALISI.md` §1 punto 3, `PREZZI.md` §2.2-2.3, `STIMA.md`,
`REVISIONE.md`. Il caso B nuovo riusa la taglia di lr10 di `PREZZI.md:135` e la velocità di `ANALISI.md:50-52`.

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 5)                          IDEALE A 12 MESI
  tesi in 4 pezzi con fonti;       --->  S_c misurato su 1-2 banchi UVM veri (P3);
  per test l'emulatore costa meno        le tre misure del posto in mezzo fatte;
  di noi (caso B); la porta è il         un prezzo vero di licenza o di affitto
  tempo, non misurato                    dell'emulatore da un cliente
```

### Righe di realtà

```
REALITY: premise-table finding affermazioni del giro 4 controllate con fonte e conti; una frase ("nessuna fonte lo dice") smentita da una fonte pubblica (M1); unverified=1 (data di chiusura Siemens-Altair, già scritta come non letta) EMULATORI.md:50
REALITY: already-done pass nessun conto rifatto dove il repo ne aveva uno; git fetch non eseguito (vietato) EMULATORI.md:13-20
REALITY: surface-check pass comando di §6 eseguito per conti e costo_test: 6 diff vuoti EMULATORI.md:181-182
REALITY: binding-decisions pass regola CLAUDE.md "mai ritirare senza dato verificato" rispettata: nessuna idea ritirata CLAUDE.md:Posizioni
REALITY: numbers finding tutti i numeri rifatti in un terzo modo (bc) e uguali; una citazione di fonte sbagliata (M2) e un'etichetta vecchia nei programmi (B1) EMULATORI.md:96
REALITY: deferred-asks pass nessun issue collegato EMULATORI.md:3
REALITY: pr-count n/a documento di ricerca, nessuna PR EMULATORI.md:1
```

### Landscape check

- **Livello 1 (strada nota):** chi ha l'emulatore lo riempie; quando è pieno compra o affitta altro emulatore
  (Palladium Cloud, ZeBu Cloud); le regressioni girano in simulazione su molte CPU con licenze.
- **Livello 2 (ricerca di questo giro):** Tech Design Forums 28/10/2021 (panel DVCon Europe, RIPORTATO, clienti AMD,
  SiFive, Mythic): i lavori piccoli aspettano e vengono spostati dai grandi, "You will never have enough emulators"
  (SiFive), "A cloud or burst model is something the industry clearly needs" (AMD). Nessun tempo di attesa né
  percentuale d'uso: il "sempre" resta non misurato.
- **Livello 3 (primi principi):** i lavori spostati sono proprio quelli piccoli, cioè della nostra taglia. Ma per
  costo l'emulatore vince lo stesso (caso B, sotto); quindi la porta resta il tempo, come dice il documento.

## Le correzioni del giro 4: giuste e complete?

| Rilievo giro 4 | Applicato? | Controllo |
|---|---|---|
| Revisore M1 MEDIO: il conto per test usava un test grande come tutto l'emulatore | **Sì, giusto e completo** | `costo_test.py:6-9,18-23`, `costo_test.awk:2-3,12-16`; uscite con 4 righe nuove; `diff` vuoti (sotto); rifatto in un terzo modo con `bc` per porta-ora (`/tmp/gs5/rifai.sh`): 0,005720-0,033365 e 0,006741-0,100094 (solo f2), 0,002333-0,013607 e 0,002749-0,040821 (prezzo medio), uguali a `uscita_costo_test.txt:5-8` e a `EMULATORI.md:66,103`. `lr10` circa 20 M porte: `PREZZI.md:135` (§2.3). Velocità 21,6-50,4: `ANALISI.md:50-52` |
| Revisore M2 MEDIO: "spesso non ci trova posto" senza prova | **Applicato, ma la frase nuova "nessuna fonte lo dice" è smentita** | vedi M1 sotto |
| Revisore B1: l'autore di deepchip 580 valutava Metrics | **Nel documento sì, nei programmi no** | `EMULATORI.md:48,136,145` corretti; deepchip (WebFetch): autore anonimo "The Black Panther", "are not running production projects with the simulator today", "Current pricing is $.04 per minute per simulation job." (scritto dall'utente). Restano `conti.py:45`, `conti.awk:34`, `uscita.txt:31`, `uscita_awk.txt:31` "RIPORTATO da un cliente": vedi B1 sotto |
| Revisore B2: titolo del webinar | **Sì** | WebFetch: titolo "Cloud-Scale Emulation for Fast-Moving Startups"; "Explore how a flexible, consumption-based model provides the OpEx efficiency startups need to scale on demand." → `:150`, `:159` uguali |
| Revisore B3: S_c fino a 0,58-0,59 | **Sì** | `uscita_costo.txt:34` (0.59) e `:47` (0.58); tabella `MERCATO.md:276-282` 0,76-11,46 |
| gstack B1: riga sui lavori in parallelo senza etichetta | **Sì** | riga sostituita dal caso B, `:103` con STIMATO e DICHIARATO |
| gstack B2: ipotesi non scritte nei programmi | **Sì** | `costo_test.py:6-9`, `costo_test.awk:2-3` |
| Aggiunta: SemiEngineering 27/05/2021 | **Giusta** | WebFetch: "Hardware-assisted verification spending in Q4 2018 was larger than RTL simulation, according to Siemens EDA."; "Historically, RTL simulation was a bit less than $140 million per quarter, with a strong compound annual growth rate."; "In contrast, hardware-assisted verification has been growing at a 14% to 15% CAGR." → `:94` uguale |

**Frasi rimaste che contraddicono le correzioni.** Cercato `grep -n "non è deciso\|si divide per N\|N lavori\|cliente
di Metrics\|da un cliente\|for Startups\""` nel documento: nessuna frase del giro 3 ("costo per test non deciso") è
rimasta; §1 punto 3, §2 riga `:101` ("per chi l'ha già comprato un test in più costa quasi zero") e §5 sono coerenti con
"sui test della nostra taglia l'emulatore costa meno di noi". Restano solo i due resti di B1 (programmi e `:161`).

## Sezioni 1-10 (profondità: strategia)

- **1. Architettura (catena delle conclusioni).** Diagramma sotto. Rilievo M2 (riga `:96` rimanda alla fonte sbagliata).
- **2. Errori e rimedi.** Registro sotto. Nessun buco critico.
- **3. Sicurezza.** Nessun dato sensibile; ricerche web senza nomi del progetto. Nessun rilievo.
- **4. Flussi di dati e casi limite** (caso B, `/tmp/gs5/rifai.sh`): (a) uso dell'emulatore sotto il 100%: il costo per
  test si divide per l'uso; il caso B più alto (0,0408) supera 1 solo con uso sotto il 4,1%; (b) sistema più piccolo di
  1 miliardo di porte (il software 2-5 M$/anno è "per sistema"): con l'hardware per porta invariato, il caso B supera 1
  solo con un sistema sotto **14 milioni di porte** (`uscita_rifai.txt`, ultima riga 13,99), cioè più piccolo del test;
  (c) emulatore più veloce su un blocco che sul SoC di Samsung: il costo scende ancora; (d) banco UVM non portato:
  non misurato, come scrive il documento. La conclusione "sui test della nostra taglia l'emulatore costa meno di noi"
  regge con margine di circa 24 volte. Nessun rilievo.
- **5. Qualità.** B1 (etichetta vecchia nei programmi), M2 (fonte sbagliata).
- **6. Prove.** Conti rifatti in tre modi (python, awk, bc): uguali (sotto).
- **7. Prestazioni.** Non applicabile (programmi di 17-46 righe).
- **8. Osservabilità.** Il comando di §6 per rifare i conti funziona (6 `diff` vuoti).
- **9. Rilascio.** Documento; reversibile con git.
- **10. Traiettoria.** Reversibilità 5/5. M1 rafforza il lato di Mirco senza cambiare gli esiti della tabella.
- **11. Design.** SKIPPED (no UI scope).

## Opinione da CEO sulla tesi (giro 5)

La tesi resta **in parte vera**, e con la fonte nuova un po' più vera di come la scrive il documento:

1. **Sono pieni e i lavori piccoli perdono il posto: ora c'è una fonte** (AMD e SiFive, 2021, RIPORTATO). Proprio i
   lavori della nostra taglia sono quelli "scattered" e messi in batch. "Sempre" resta non misurato.
2. **Dove vanno quei lavori quando perdono il posto, nessuna fonte lo dice.** I clienti del panel chiedono più
   emulatore a richiesta ("cloud or burst model"), non più simulazione. Il concorrente diretto del momento "emulatore
   pieno" è l'emulatore in affitto, con prezzo non pubblico (§5).
3. **Per costo per test non vinciamo contro l'emulatore** (caso B, 0,002-0,04 volte noi, regge anche con uso al 5% o un
   sistema da 15 M porte), e in regressione perdiamo contro Verilator sotto S = 5,55. **"Molto vendibile" non segue.**
4. **Si vende il tempo:** "il tuo test di blocco gira adesso, con lo stesso banco, mentre l'emulatore è occupato dal
   SoC". Vale solo se le tre misure del posto in mezzo e S_c tornano; la nostra compilazione oggi è 5,84-7,19 volte
   quella di Verilator, quindi è la prima da sistemare. Il piano le ha già (P3, `ANALISI.md` punto 3): nessun lavoro
   nuovo da proporre.

## Rilievi (ognuno con prova)

### M1 — MEDIO — `EMULATORI.md:50`: "nessuna fonte lo dice" è smentito da una fonte pubblica

- **Frase:** "quindi è plausibile che il lavoro di tutti i giorni di un team a volte non ci trovi posto (STIMATO:
  nessuna fonte lo dice né lo misura, §3.2)".
- **Prova (WebFetch, letta 3 volte, stesse frasi):** [Tech Design Forums, "Emulation's scheduling challenge", Chris
  Edwards, 28/10/2021](https://www.techdesignforums.com/?p=10441), panel DVCon Europe del 26/10/2021:
  - "Smaller jobs may be on a batch schedule to get on the system when they can."
  - "When a 5 billion-gate design comes on, it scatters the smaller ones," said Starr. (Alex Starr, AMD)
  - "You need to displace the smaller jobs to make way."
  - Ullah noted, "You will never have enough emulators." (Nasr Ullah, SiFive)
  - "A cloud or burst model is something the industry clearly needs," Starr said.
  La fonte non è nel repo (`grep -rln "techdesignforums" docs/ studi/` trova solo `memo-debug-v4.md:30`, che usa un altro
  articolo, `?p=9464`).
- **Perché conta:** la frase toglie a Mirco una prova che c'è, e proprio sui lavori piccoli (la nostra taglia). Gli
  esiti della tabella §1 non cambiano: nessun tempo di attesa né percentuale d'uso; la fonte non dice che i lavori
  spostati vanno in simulazione, e i clienti chiedono emulatore "burst".
- **Correzione:** `:50` → "a volte non ci trova posto: i lavori piccoli vanno in batch e vengono spostati dai grandi
  (AMD, SiFive, 2021, RIPORTATO); quanto spesso, nessuna fonte lo misura"; una riga in §3.1 con le frasi sopra;
  in "Cosa ne esce" (`:121-127`) e in "Quando l'emulatore è pieno" (`:149-152`) aggiungere che anche i clienti chiedono
  emulatore "burst".

### M2 — MEDIO — `EMULATORI.md:96`: "stessa fonte" rimanda a un articolo che quei numeri non li ha

- **Prova:** la riga `:96` ("Mercato degli emulatori | "$1.5B+"; Palladium 55-60%, ZeBu 35-40% | RIPORTATO, stessa
  fonte …") sta sotto la riga `:95`, la cui fonte è Semiconductor Engineering 29/10/2020 (Arteris). WebFetch di quella
  pagina: "$1.5B", "55-60%", "35-40%", Palladium, ZeBu: **NOT PRESENT**. WebFetch di SemiAnalysis: "Hardware emulation
  alone is a $1.5B+ market."; "Hardware emulation (Cadence Palladium 55-60% share, Synopsys ZeBu 35-40%) …". I numeri
  sono giusti, la fonte indicata no. Era già così prima di questo giro (la riga sotto Arteris dal giro 1); la riga
  nuova `:94` non l'ha cambiato.
- **Correzione:** "RIPORTATO, SemiAnalysis (prima riga della tabella)".

### B1 — BASSO — `conti.py:45`, `conti.awk:34`, `uscita.txt:31`, `uscita_awk.txt:31` (e `EMULATORI.md:161`): correzione B1 del giro 4 non completa

- **Prova:** `grep -rn "cliente" lab/rtl-fpga/mercato/emulatori/` → 4 righe "# 6. Metrics 2018: 0,04 $/min per
  lavoro (RIPORTATO da un cliente, deepchip ESNUG 580)". Il documento (`:48,136,145`) ora dice "utente anonimo che
  stava valutando Metrics". In `:161` "Metrics (migliaia di lavori)" si legge come detto da Metrics; è l'obiettivo
  dello stesso utente ("being able to scale to thousands of simulations in parallel").
- **Correzione:** "RIPORTATO da un utente anonimo che lo valutava" nei due programmi, rigenerare le uscite e rifare i
  `diff`; `:161` → "un utente di Metrics (migliaia di lavori, obiettivo)".

**Nota fuori bersaglio (non conta nell'esito):** `studi/prezzi/PREZZI.md:116` e `docs/rtl-fpga/mercato/MERCATO.md:271`
etichettano i 2,40 $/h di Metrics come DICHIARATO; la pagina deepchip li riporta dall'utente ("Current pricing is $.04
per minute per simulation job."), quindi RIPORTATO, come scrive EMULATORI.md. **Nota sulla scheda Palladium Z1:** lo
strumento dà sia "as many as 2304 simultaneous users" sia "up to 2304 simultaneous users" (due passi diversi secondo
lo strumento); il documento usa "up to"; non confrontabile byte per byte (curl non raggiunge cadence.com). Non è un
rilievo.

## Conti rifatti (tre modi)

```
$ cd /tmp/gs5/lab && python3 -I conti.py > a && awk -f conti.awk > b && python3 -I costo_test.py > c \
  && awk -f costo_test.awk > d && diff a b && diff a uscita.txt && diff b uscita_awk.txt && diff c d \
  && diff c uscita_costo_test.txt && diff d uscita_costo_test_awk.txt && echo TUTTI_UGUALI
TUTTI_UGUALI
$ sh /tmp/gs5/rifai.sh      # bc, costo per porta-ora × 20 M porte / velocità / costo nostro
noi=15.84  .005719659448 .033364680117 .006741027207 .100094040352
noi=38.84  .002332631453 .013607016814 .002749172784 .040821050442
hw .027214  sw .013607  taglia minima del sistema (M porte) 13.987660
```

## Registri

### Error & Rescue Registry (capacità)

| Capacità | Cosa può andare storto | Rimedio nel documento | Chi verifica |
|---|---|---|---|
| Citazioni web | frase o fonte sbagliata | frasi rilette con WebFetch | revisore; M2 aperto |
| Conti | errore di formula | due programmi + `diff`, terzo modo bc | fatto, uguali |
| Etichette | etichetta vecchia o mancante | legenda `:22-27` | B1 aperto |
| Conclusioni | frase che toglie una prova a Mirco | regola "Posizioni" di CLAUDE.md | M1 aperto |

### Failure Modes Registry

```
  CAPACITÀ        | GUASTO                         | RIMEDIO? | PROVA?  | SI VEDE? | SCRITTO?
  ----------------|--------------------------------|----------|---------|----------|---------
  fonti §1        | "nessuna fonte" ma la fonte c'è| no       | WebFetch| Sì       | qui (M1)
  tabella §2      | "stessa fonte" sbagliata       | no       | WebFetch| Sì       | qui (M2)
  programmi       | etichetta vecchia              | no       | grep    | Sì       | qui (B1)
  conto caso B    | ipotesi d'uso/taglia           | sì       | bc      | Sì       | qui (4)
```
Nessuna riga con RIMEDIO=N, PROVA=N e SI VEDE=Silenzioso: 0 CRITICAL GAPS.

### Diagrammi

```
  DOMANDA DI MIRCO
     |
     +-- pezzo 1 costano milioni ------> Vero (SemiAnalysis, Arteris)       [:96 fonte sbagliata, M2]
     +-- pezzo 2 sempre occupati ------> Vero a metà ("sempre" non misurato)
     |                                    + fonte nuova: lavori piccoli spostati (M1)
     +-- pezzo 3 test in simulazione --> Vero a metà (per scelta; licenze)
     +-- pezzo 4 startup un emulatore -> Non deciso (Etched fuori intervallo)
     |
     v
  "molto vendibile"? --> No da solo: per test l'emulatore costa meno (caso B) e Verilator vince in regressione
                     --> Sì possibile sul tempo, se S_c e le 3 misure tornano (piano già scritto)
```

### Stale Diagram Audit

Il documento non ha diagrammi ASCII. 0 vecchi.

## NOT in scope

- Correggere EMULATORI.md, i programmi, `PREZZI.md` e `MERCATO.md`: il compito permette di scrivere solo i due rapporti.
- Nuove misure (S_c, compilazione): già nel piano, chiedono il sì di Mirco.

## What already exists

`MERCATO.md` §6-7 (soglie, S_c), `ANALISI.md` §1 punto 3 (velocità e tre misure), `PREZZI.md` §2.2-2.3,
`REVISIONE.md` §3.2 (startup con emulatore in affitto): tutti riusati dal documento.

## Dream state delta

Il documento è a un passo dall'ideale per una ricerca senza clienti: mancano solo le misure del piano. M1 aggiunge la
prova migliore oggi disponibile per il lato di Mirco.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | albero pulito, 5 giri sul documento         |
  | Step 0               | HOLD SCOPE, strategia, nessuna nuova scelta |
  | Section 1  (Arch)    | 1 issue (M2)                                |
  | Section 2  (Errors)  | 4 capacità, 0 GAPS critici                  |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 4 casi limite, 0 non gestiti                |
  | Section 5  (Quality) | 2 issues (B1, M2)                           |
  | Section 6  (Tests)   | conti in 3 modi, 0 gaps                     |
  | Section 7  (Perf)    | 0                                           |
  | Section 8  (Observ)  | 0                                           |
  | Section 9  (Deploy)  | 0                                           |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 0           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 4 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 4 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: disabled dal compito; nativa: unavailable (Agent assente) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 1 (catena delle conclusioni)                |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY non lanciato), 1 unverified |
  +====================================================================+
```

Voti del progetto: **0 CRITICO, 0 ALTO, 2 MEDIO (M1, M2), 1 BASSO (B1). Esito: PULITO.** Correzioni non applicate:
il compito permette di scrivere solo i due rapporti.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 (giri 1-5) | clean | mode: HOLD_SCOPE, 0 critical gaps; 2 MEDIO, 1 BASSO |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | unavailable | no completed external review (Codex vietato, Agent assente) |
| Eng Review | `/review` | Architecture & tests (required) | 1 in questo giro | clean | vedi `10-review-giro5.md` |
| Design Review | — | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | — | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (vietato dal compito), no completed external review.
- **VERDICT:** CEO CLEARED (giro 5, 0 CRITICO, 0 ALTO); registro gstack non scritto (`gstack-review-log` vietato),
  quindi questa riga è **not persisted**.

NO UNRESOLVED DECISIONS

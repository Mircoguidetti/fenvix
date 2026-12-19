# plan-ceo-review, giro 2, su EMULATORI.md (19/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero:** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (164 righe, HEAD `d025af93`, ramo
  `claude/agenti`) e i programmi `lab/rtl-fpga/mercato/emulatori/` (`conti.py`, `conti.awk`, `costo_test.py`,
  `costo_test.awk` e le 4 uscite). Diff del giro: `git diff ea2bb190 d025af93` (12 file, +498 −54). Giro 1 letto:
  `gstack/01-plan-ceo-review.md`, `gstack/02-review.md`, `gstack/revisore-esterno.md`.
- **File del repo letti per controllare le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/mercato/MERCATO.md` §6 (righe
  230-300) e §7 (righe 319-385); `docs/rtl-fpga/aziende-ai/ANALISI.md` §1 (righe 30-100); `studi/prezzi/PREZZI.md`
  §1 (righe 30-45); `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt` riga 60; `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md`
  righe 19-20, 46, 104-110, 158, 169, 198.
- **Fonti web rilette (WebFetch, che riassume):** articolo DVCon di Mentor (tabella e frase "even a factor of 10"),
  Semiconductor Engineering 29/10/2020 (HPE, Arteris), SemiAnalysis EDA Market Primer, PDF Wilson 2024 di Siemens.
- **NON lanciato, e perché (vietato dal compito):** `gstack-skill-start`, telemetria, `gstack-review-log`,
  `gstack-decision-log`, `gstack-learnings-log`, `gstack-ceo-mode-handoff`, Codex e voce esterna, `git fetch`, commit.
  Aside non c'è: usato WebFetch. Domande interattive saltate: a ogni punto di decisione ho preso la raccomandazione,
  **deciso da Claude, da rivedere**. Agent tool assente: nessun sotto-agente (né revisore 0H, né voce esterna nativa).
  Lanciati solo in lettura: `gstack-plan-reality rows --phase ceo` (stampa le righe) e `gstack-decision-search --scope
  branch --recent 50` (uscita vuota, codice 2: nessuna decisione registrata). Copie dei file e conti in `/tmp/gs2/`.
- **Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO.**

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere). Il documento risponde a una domanda precisa di Mirco; serve
vedere se le conclusioni reggono, non allargarlo. Profondità: solo strategia. Nessuna nuova scelta di approccio.

**0A. Premessa.** La domanda vera di Mirco è: "il lavoro che l'emulatore pieno lascia fuori lo pagherebbero **a noi**?".
Il documento ora risponde bene sul primo pezzo (il lavoro su CPU esiste, gli emulatori sono tenuti pieni apposta) e
divide bene i gruppi (S_c per il gruppo C, tre misure per il posto in mezzo). Il punto debole rimasto è il confronto di
costo con l'emulatore: vale per i test col banco riscritto, non per quelli "con lo stesso banco" che il documento
stesso indica come la porta (rilievo A1).

**0B. Riuso.** Le citazioni del repo tornano (sotto). Non riusa la "S3 prezzo contro il noleggio" di `REVISIONE.md:198`,
che il giro 1 chiedeva di aggiungere (rilievo M1).

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 2)                         IDEALE A 12 MESI
  tesi in 4 pezzi con fonti;      --->  S_c misurato su 1-2 banchi UVM veri (P3);
  costo per test solo con banco         costo per test noi / simulatore / emulatore con lo
  riscritto; S_c non misurato;          stesso banco / emulatore in affitto, con numeri;
  prezzo d'affitto assente              le tre misure del posto in mezzo fatte
```

**0G (HOLD).** Nessuna complessità da togliere. Le correzioni proposte sono righe di testo e un programma di 10 righe.

**0I. Domande nascoste.** Ora 1: con quale banco si confronta il costo dell'emulatore? Ora 2-3: quanto va l'emulatore con
un banco UVM non riscritto? (DVCon: meno di 10 volte la simulazione). Ora 4-5: chi paga l'emulatore pieno, cioè quanto
costa un'ora in affitto? (non pubblico). Ora 6+: S_c è il numero che decide quasi tutto.

### Righe di realtà

```
REALITY: premise-table finding 31 affermazioni controllate (repo e web); 1 non regge per il caso che il documento vende (A1), 1 etichetta sbagliata (B1, B2) unverified=1 (pagina NAFEMS, data di chiusura già scritta come non letta) EMULATORI.md:56-58,86,144
REALITY: already-done pass S_c è già in MERCATO.md §7 punto 3 e PIANO-v4 §9 voce 10; S3 noleggio già in REVISIONE.md:198 (git fetch non eseguito: vietato) MERCATO.md:377
REALITY: surface-check pass comando di §6 eseguito: python3 conti.py / costo_test.py, awk -f conti.awk / costo_test.awk, 6 diff vuoti EMULATORI.md:161
REALITY: binding-decisions pass gstack-decision-search: nessuna decisione; regola CLAUDE.md "mai ritirare senza dato verificato" toccata da A1 CLAUDE.md:13
REALITY: numbers finding conti rifatti identici; manca il caso "banco UVM non riscritto", rifatto in /tmp/gs2/conti in due modi EMULATORI.md:56-58
REALITY: deferred-asks pass nessun issue collegato EMULATORI.md:3
REALITY: pr-count n/a documento di ricerca, nessuna PR EMULATORI.md:1
```
`gstack-plan-reality check` non lanciato (scrive stato); 7 righe su 7 presenti.

## Le correzioni del giro 1: giuste e complete?

| Rilievo giro 1 | Applicato? | Controllo |
|---|---|---|
| A1 costo per ora → per test | **Sì, ma con un limite nuovo** | `costo_test.py/.awk` esistono e tornano (diff vuoto); §1 punto 3 dice "il tempo, non il costo". Il conto però usa la velocità dell'emulatore con banco riscritto: vedi A1 qui sotto |
| A2 Etched "Sbagliato" | Sì | `:42` "Non deciso dalle fonti"; `:102` e `conti.py` punto 5 dicono "per unità, se separate". Nessuna frase contraria resta (grep "Sbagliato": 0) |
| A3 "una sola misura" | **In parte** | S_c e tre misure ci sono (`:63-72`, `:153-154`); "un prezzo di affitto dell'emulatore" è caduto: vedi M1 |
| M1 soglia 2,2 → 2,43 | Sì | `:66`, `:153`; `uscita_costo.txt:60` "pareggio S_c ... = 1.58; al prezzo 23 = 2.43" |
| M2 S_c 0,76-11,5 | Sì | `:54`; `MERCATO.md:281` "0,76-0,83", `:278` 11,46 |
| M3 50 M$ esempio | Sì | `:78`; SemiAnalysis: "Once a customer installs $50M of Palladium systems, four forces lock them in…" |
| B1 Wilson 2024 | Sì | PDF: "We found that the Accellera UVM is currently the predominant standard for creating IC/ASIC testbenches."; "Notably, there is a significant increase in emulation adoption for designs exceeding 1B gates." |
| Revisore esterno M4 (HPE, Arteris) | Sì | SemiEngineering 2020: "You have to keep the emulator busy."; "the box can be kept busy 24 x 7 running regressions"; "about a million dollars for an average starting configuration" (il contesto, secondo lo strumento, sono sistemi di emulazione) |
| Revisore esterno B4 Metrics RIPORTATO | **Solo nel documento** | vedi B2 |

## Rilievi (ognuno con prova)

### A1 — ALTO — "non siamo più economici dell'emulatore sullo stesso test" non vale per il caso che il documento vende
- **Dove:** `EMULATORI.md:56-58` (§1 punto 2: "non siamo più economici dell'emulatore sullo stesso test ... Quindi non si
  vende 'costiamo meno dell'emulatore'"), `:86` (§2, riga "Lo stesso test"), `costo_test.py:3` (velocità 21,6-50,4).
- **Prova.** Il 21,6-50,4 è la velocità del solo chip: emulatore a 600-1.400 kHz contro il nostro traguardo di 27,8 kHz
  su lr10 (`ANALISI.md:50-51`). Il documento stesso, §4 (`:142`), cita Mentor: con il banco UVM non ridotto
  "this overhead prevents overall testbench acceleration speed-up from reaching even a factor of 10" (riletto con
  WebFetch; lo strumento conferma che il 10× è rispetto alla "pure simulation" dello stesso banco). E il §1 punto 3
  (`:59-61`) vende proprio "lo hai adesso, con lo stesso banco" per i test con "un banco UVM da riscrivere per
  l'acceleratore". Con lo stesso banco: emulatore ≤ 10 × simulatore; noi = S_c × simulatore (`MERCATO.md` §6).
  Quindi costo per test emulatore/noi ≥ C_emu × S_c / (10 × P_noi). Programma `/tmp/gs2/conti/banco_uvm.py`, rifatto in
  `banco_uvm.awk` (diff vuoto), stesso modello di `costo_test.py` (sistema intero, solo software 228-571 $/h):
  ```
  f2 + prezzo medio 23: S_c 0.76: emulatore/noi per test >= 0.45-1.12
  f2 + prezzo medio 23: S_c 1.58: emulatore/noi per test >= 0.93-2.32
  f2 + prezzo medio 23: S_c 2.43: emulatore/noi per test >= 1.43-3.57
  f2 + prezzo medio 23: emulatore piu' caro di noi per ogni S_c >= 1.70 (software 2 M$) / 0.68 (5 M$)
  ```
  Controesempio: al pareggio del cliente C (S_c = 2,43, `uscita_costo.txt:60`) l'emulatore con lo stesso banco costa
  almeno 1,43-3,57 volte noi per test. Anche con il banco riscritto il documento mostra (`:86`) che con l'hardware
  ammortizzato il segno non è deciso (0,14-2,04), cosa che il §1 non dice.
  Limite del mio conto: come `costo_test.py`, attribuisce tutto il sistema a un test; se l'emulatore fa girare più
  lavori insieme (Arteris, `:100`) il suo costo per test scende. Senza banco diviso in HVL/HDL l'emulatore non lo fa
  girare affatto (DVCon: "Transaction-based testbench acceleration using emulation demands two separate hierarchies").
- **Correzione:** §1 punto 2, secondo trattino: "**con un banco riscritto per l'emulatore** non siamo più economici
  (0,12-0,68 volte noi, solo software; 0,14-2,04 con l'hardware). **Con lo stesso banco UVM non riscritto** l'emulatore va
  meno di 10 volte il simulatore, e per test costa almeno 0,45-3,57 volte noi secondo S_c: sopra S_c ≈ 1,7 costiamo meno
  noi (STIMATO, `banco_uvm.py`)". Aggiungere `banco_uvm.py/.awk` e le uscite in `lab/.../emulatori/`. In §1 punto 4:
  "S_c decide anche questo". Il §1 punto 3 resta ("il tempo"), con in più "e, sopra S_c 1,7, anche il costo".

### M1 — MEDIO — il prezzo d'affitto dell'emulatore, chiesto dal giro 1, è caduto
- **Dove:** `EMULATORI.md:63-72` (§1 punto 4) e `:147-155` (§5).
- **Prova:** `grep -n "affitt\|noleg"` sul documento dà solo `:41` e `:42` (nessuna misura né punto aperto). Correzione A3
  del giro 1 (`01-plan-ceo-review.md`): "S_c più le tre misure ... e, per il costo, un prezzo di affitto dell'emulatore".
  Il documento stesso dice (`:131-132`) che quando l'emulatore è pieno i venditori vendono "più emulatore" (Palladium
  Cloud, ZeBu Cloud): quindi il concorrente del test che non trova posto è l'ora in affitto, non il costo del
  proprietario usato in `costo_test.py`. `PREZZI.md:32`: prezzo orario pubblico di Palladium e ZeBu "Cercato e non
  trovato"; `REVISIONE.md:198` "S3. Prezzo contro il noleggio".
- **Correzione:** in §5 una riga "Prezzo di un'ora di Palladium Cloud / ZeBu Cloud: non pubblico (`PREZZI.md` §2.3,
  `REVISIONE.md` S3); resta non noto; è il confronto giusto quando l'emulatore del cliente è pieno".

### B1 — BASSO — ammortamento 5-7 anni scritto "ipotesi, non letta in una fonte", ma la fonte c'è
- **Dove:** `costo_test.py:5`, `EMULATORI.md:86` "(ipotesi)".
- **Prova:** SemiAnalysis (WebFetch): "The 5-7 year depreciation schedule creates a financial commitment." Lo citava già
  `01-plan-ceo-review.md` (A1).
- **Correzione:** "5-7 anni (RIPORTATO, SemiAnalysis)".

### B2 — BASSO — Metrics 2,40 $/h: RIPORTATO nel documento, DICHIARATO nei programmi
- **Dove:** `EMULATORI.md:118` "RIPORTATO da un cliente" contro `conti.py:45`, `conti.awk:34`, `uscita.txt:31`,
  `uscita_awk.txt:31` "DICHIARATO da un cliente".
- **Correzione:** stessa etichetta nei quattro file (RIPORTATO, come deciso al giro 1).

### B3 — BASSO — §3.2 dice che l'emulatore pieno è uno dei tre motivi, ma non è nella lista
- **Dove:** `EMULATORI.md:114` "Le fonti danno tre motivi; l'emulatore pieno è solo uno, e non il più grande:".
- **Prova:** i tre motivi (`:116-129`) sono banco UVM e compilazione, tipo di lavoro, picchi di licenze ("non
  sull'emulatore"). Nessuno è "emulatore pieno"; "non il più grande" non ha fonte.
- **Correzione:** "Le fonti danno tre motivi, e nessuno è l'emulatore pieno:".

### B4 — BASSO — "la nostra compilazione è già misurata più lenta di Verilator"
- **Dove:** `EMULATORI.md:71-72`.
- **Prova:** `ANALISI.md`: Verilator "circa 377 s per una (STIMATO)", le nostre parti "vengono da corse diverse, quindi
  vale l'ordine di grandezza".
- **Correzione:** "stimata più lenta (5,84-7,19 volte, ordine di grandezza)".

### Cosa torna (controllato)
- Conti: `conti.py`/`conti.awk` e `costo_test.py`/`costo_test.awk` rieseguiti in `/tmp/gs2`: uguali fra loro e alle 4
  uscite salvate (6 diff vuoti). Ingressi di `costo_test`: 228-571 $/h, 21,6-50,4 (`ANALISI.md:50`), 15,84 e 23 $/h
  "sopra i 15,84 $/h" (`PREZZI.md:37-38`): giusti.
- Citazioni del repo: 5,55 (`MERCATO.md:252`), 2,43 e 1,58 (`MERCATO.md:293`, `uscita_costo.txt:60`), 0,76-11,5
  (`MERCATO.md:278-281`), N5 5,84-7,19 (`MERCATO.md:338`), §7 punto 3 e 4 (`MERCATO.md:377-381`), DSim 1/9/2026
  (`MERCATO.md:378`), NeuReality, SiMa.ai, Akeana (`REVISIONE.md:46,104-110`), Etched 800 M$ (`ANALISI.md:42`).
- Nel documento non restano frasi del giro 0 che contraddicono le correzioni (grep: "Sbagliato" 0, "2,2" solo in
  "22", "decide da solo" 0, "almeno 228" 0, "differenza di costo è grande" 0).

## Opinione da CEO (la domanda di Mirco)

1. **Sì sulla parte che conta:** gli emulatori costano milioni e chi li ha li tiene pieni apposta; il lavoro di tutti i
   giorni resta su CPU. Questo è provato con fonti di clienti (HPE, Arteris), non solo di venditori.
2. **"Molto vendibile" non è ancora provato, ma è più vicino di quanto il documento dica.** Il documento chiude la
   strada "costiamo meno dell'emulatore"; con lo stesso banco UVM quella strada è aperta se S_c supera circa 1,7
   (A1). E 1,7 sta sotto il pareggio del cliente C (2,43): se S_c passa 2,43 vinciamo sia contro il simulatore sia contro
   l'emulatore usato con lo stesso banco.
3. **Quindi il numero che decide è uno solo più degli altri: S_c** su un banco UVM vero (P3, serve il sì di Mirco per la
   licenza). Decide il gruppo C, il costo contro l'emulatore con lo stesso banco, e una delle tre misure del posto in
   mezzo. Lo metterei primo in coda. Con S_c sotto 1,6 il documento ha ragione com'è.
4. **Rischio da dire:** chi ha già riscritto il banco per l'emulatore prende 60-491 volte la simulazione (DICHIARATO,
   Mentor): lì non c'è gara. Il nostro cliente è chi **non** lo ha riscritto, o non vuole farlo per i blocchi che
   cambiano spesso.

## Sezioni 1-11 (profondità: solo strategia)

1. **Architettura del ragionamento:**
   ```
   fonti (emulatori pieni) --> lavoro su CPU esiste ............................ OK
   costo per test = $/h / velocita'
        banco riscritto: 21,6-50,4x --> emulatore 0,12-0,68 noi ............... OK (solo questo caso)
        stesso banco UVM: <=10x sim  --> emulatore >= 0,45-3,57 noi (S_c) ...... MANCA [A1]
   emulatore pieno --> affitto (prezzo?) ...................................... MANCA [M1]
   S_c --> gruppo C + costo con stesso banco + 1 misura del posto in mezzo
   ```
   1 rilievo (A1).
2. **Mappa errori (per capacità):** vedi registro sotto. 2 GAP (A1, M1).
3. **Sicurezza:** nessun dato personale né segreto (grep "key|token|secret|password" sui file: niente). Nessun rilievo.
4. **Casi limite:** caso "stesso banco UVM" (A1); caso "emulatore pieno, test in affitto" (M1).
5. **Qualità:** etichette (B1, B2), frase contraddittoria (B3), "misurata" (B4).
6. **Prove:** conti con secondo modo, tornano; manca il programma del caso UVM (A1, rifatto in /tmp/gs2).
7. **Prestazioni:** non pertinente. Nessun rilievo.
8. **Osservabilità:** non pertinente. Nessun rilievo.
9. **Rilascio:** non pertinente; nessun commit fatto da questa revisione.
10. **Futuro:** reversibilità 5/5. Debito: se "non si vende costiamo meno dell'emulatore" passa in altri file, chiude
    un argomento senza prova (A1).
11. **Design/UI:** SKIPPED (nessuna interfaccia).

## Registri

**Errori e recupero (per capacità):**

| Capacità | Cosa va storto | Recupero? | Chi deve provare |
|---|---|---|---|
| Confronto di costo con l'emulatore | velocità col banco riscritto usata per il caso "stesso banco" | N ← GAP (A1) | chi scrive EMULATORI.md: programma `banco_uvm` |
| Confronto con l'emulatore pieno | manca il prezzo d'affitto | N ← GAP (M1) | ricerca S3 di REVISIONE.md; oggi non pubblico |
| Verdetti sulle fonti | etichette incoerenti | S (correzione di testo) | B1, B2 |

**Modi di rottura:**
```
  CAPACITÀ              | ROTTURA                         | RECUPERO | PROVA | CHI VEDE           | REGISTRATO
  costo vs emulatore    | conclusione chiusa senza caso   | N        | N     | Mirco (decisione)  | N   -> CRITICAL GAP (A1)
  emulatore pieno       | concorrente (affitto) senza $   | N        | N     | Mirco              | N   -> WARNING (M1)
```

## Uscite richieste

- **NOT in scope:** nuove ricerche sul prezzo di Palladium Cloud / ZeBu Cloud (non pubblico, `PREZZI.md:32`); misura di S_c
  (serve licenza e sì di Mirco).
- **Già esistente:** MERCATO.md §6-7, ANALISI.md §1 punto 3, REVISIONE.md S3, costo_test.py.
- **Delta verso l'ideale:** manca il caso "stesso banco" nel costo e il prezzo d'affitto; S_c non misurato.
- **Diagrammi:** architettura del ragionamento (sopra), modi di rottura. Diagrammi vecchi nei file toccati: nessuno.
- **Implementation Tasks (non scritti nel JSONL: scrittura vietata):**
  - [ ] **T1 (P1, umano ~1 h / CC ~10 min)** — EMULATORI.md §1 punto 2 e §2 — dividere il costo per test fra banco
    riscritto e stesso banco; aggiungere `banco_uvm.py/.awk`. Verifica: diff vuoto delle due uscite. (A1)
  - [ ] **T2 (P2, ~10 min / ~2 min)** — §5 — riga sul prezzo d'affitto non pubblico. (M1)
  - [ ] **T3 (P3, ~10 min / ~2 min)** — etichette B1, B2; frasi B3, B4.

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | giro 1 applicato bene tranne A1 nuovo e M1  |
  | Step 0               | HOLD, nessuna scelta di approccio           |
  | Section 1  (Arch)    | 1 issue                                     |
  | Section 2  (Errors)  | 3 capacità mappate, 2 GAPS                  |
  | Section 3  (Security)| 0 issues                                    |
  | Section 4  (Data/UX) | 2 casi limite, 2 non gestiti                |
  | Section 5  (Quality) | 4 issues (BASSO)                            |
  | Section 6  (Tests)   | diagramma fatto, 1 gap                      |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 0 gaps                                      |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 2 GAPS                              |
  | Failure modes        | 2 total, 1 CRITICAL GAP                     |
  | TODOS.md updates     | 0 (TODOS.md non esiste; scrittura vietata)  |
  | Scope proposals      | 0 (HOLD)                                    |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: non lanciato (vietato)               |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (ragionamento, modi di rottura)           |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 6 (sotto)                                   |
  | Reality rows         | 7/7, 1 unverified                           |
  +====================================================================+
```
Approval readiness: nessuna correzione approvata (il compito vieta di modificare EMULATORI.md); tutte pending.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 2 | ISSUES OPEN (non registrato: log vietati) | mode: HOLD_SCOPE, 1 critical gap (A1); 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO |
| Outside Review | Codex | Independent 2nd opinion | 0 | non lanciato (vietato dal compito) | nessuna revisione esterna completata |
| Eng Review | `/review` | Architecture & tests | 2 | vedi `04-review-giro2.md` | 0 CRITICO, 1 ALTO, 1 MEDIO, 4 BASSO |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | non pertinente |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | non pertinente |

- **OUTSIDE COVERAGE:** Codex: non lanciato per istruzione; nessun sotto-agente nativo (Agent tool assente).
- **VERDICT:** NON PULITO (0 CRITICO, 1 ALTO). Decisioni prese da Claude, da rivedere.

**UNRESOLVED DECISIONS:**
- A1: dividere il costo per test fra banco riscritto e stesso banco (proposta, non applicata)
- M1: aggiungere il prezzo d'affitto come punto aperto (proposta, non applicata)
- B1: etichetta dell'ammortamento 5-7 anni (proposta, non applicata)
- B2: etichetta Metrics nei programmi (proposta, non applicata)
- B3: frase del §3.2 (proposta, non applicata)
- B4: "misurata" → "stimata" (proposta, non applicata)

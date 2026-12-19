# plan-ceo-review, giro 3, su EMULATORI.md (19/12/2026)

- **Skill:** gstack `plan-ceo-review` versione 1.0.0 (preambolo condiviso `e9d45b034bd7`).
- **File della skill letti per intero (non modificati):** `/root/.claude/skills/gstack/plan-ceo-review/SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- **Bersaglio:** il documento intero `docs/rtl-fpga/mercato/emulatori/EMULATORI.md` (184 righe, HEAD `0eed4c76`, ramo
  `claude/agenti`) e i programmi in `lab/rtl-fpga/mercato/emulatori/` (`conti`, `costo_test`, `banco_uvm`, `.py` e
  `.awk`, e le 6 uscite). Diff del giro: `git diff d025af93 0eed4c76` (13 file, +551 −28). Giri precedenti letti:
  `gstack/01`-`04` e `revisore-esterno.md`.
- **File del repo letti per le citazioni:** `CLAUDE.md`; `docs/rtl-fpga/mercato/MERCATO.md` righe 50-75, 243-312,
  330-340, 375-381; `lab/rtl-fpga/mercato/calcoli/uscita_costo.txt` righe 8, 13-21, 60; `docs/rtl-fpga/aziende-ai/ANALISI.md`
  righe 50-70; `studi/prezzi/PREZZI.md` righe 25-45, 106, 123-138; `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md`
  righe 107, 158, 198; `docs/rtl-fpga/PIANO-v4.md` righe 79, 569-576, 667; `docs/rtl-fpga/vendita/COME-VENDERE.md` riga 157.
- **Fonti web lette (WebFetch, che riassume; WebSearch):** articolo DVCon di Mentor; SemiAnalysis EDA Market Primer;
  webinar Synopsys "Cloud-Scale Emulation for Startups"; pagina Cadence Palladium; comunicato Cadence Palladium Z1
  (PR Newswire, 16/11/2015).
- **NON lanciato (vietato dal compito):** `gstack-skill-start`, telemetria, `gstack-*-log` (review, decision, learnings),
  `gstack-ceo-mode-handoff`, `gstack-plan-reality check`, `gstack-brain-cache`, Codex e voce esterna, `git fetch`,
  commit e push. Aside non c'è: usati WebSearch e WebFetch. Agent tool assente in questa istanza: nessun sotto-agente
  (né revisore 0H, né voce esterna nativa). Lanciato solo in lettura: `gstack-plan-reality rows --phase ceo` (stampa le
  righe). Domande interattive saltate: a ogni punto di decisione ho preso la raccomandazione, **deciso da Claude, da
  rivedere**. Copie dei file e conti nuovi in `/tmp/gs3/` (`/tmp/gs3/lab`, `/tmp/gs3/conti`).
- **Esito: NON PULITO. 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO.**

## Passo 0

**Modo: HOLD SCOPE** (deciso da Claude, da rivedere): il documento risponde a una domanda precisa; serve vedere se le
correzioni del giro 2 reggono, non allargarlo. Profondità: solo strategia. Nessuna nuova scelta di approccio.

**0A. Premessa.** La domanda vera di Mirco resta: "il lavoro che l'emulatore pieno lascia fuori lo pagherebbero a noi?".
Il giro 2 ha aggiunto un argomento nuovo: "con lo stesso banco UVM costiamo meno dell'emulatore, se S_c supera
0,68-1,70". È il punto che controllo di più, perché tocca una decisione di vendita.

**0B. Riuso.** Il documento riusa bene `MERCATO.md` §6-7, `ANALISI.md`, `PREZZI.md` §2.2-2.3. Non riusa due fatti già nel
repo che pesano sul conto nuovo: lr10, il nostro chip di riferimento, ha circa 20 milioni di porte (`PREZZI.md:135`), e
Palladium Cloud vende capacità "a blocchi di 32 M porte" (`PREZZI.md:126-127`, `COME-VENDERE.md:157`). Vedi A1.

**0C. Stato ideale fra 12 mesi.**
```
  OGGI (giro 3)                          IDEALE A 12 MESI
  tesi in 4 pezzi con fonti;       --->  S_c misurato su 1-2 banchi UVM veri (P3);
  costo contro l'emulatore come se       costo per test contro l'emulatore con la quota
  un test tenesse tutto il sistema;      di sistema che un test usa davvero (o il prezzo
  S_c non misurato                       d'affitto); le tre misure del posto in mezzo fatte
```

### Righe di realtà

```
REALITY: premise-table finding le affermazioni del diff e di §1-§2 controllate (tabella "correzioni del giro 2" e "Cosa torna"); 2 non reggono (soglia S_c contro l'emulatore: A1, M1), 1 correzione fatta a metà (B1) unverified=1 (data di chiusura Siemens-Altair, già scritta come non letta) EMULATORI.md:67-70,103,115
REALITY: already-done pass lr10 20 M porte e blocchi da 32 M porte già in PREZZI.md, non usati nel conto (A1); git fetch non eseguito (vietato) PREZZI.md:126-127,135
REALITY: surface-check pass comando di §6 eseguito per conti, costo_test e banco_uvm: 9 diff vuoti EMULATORI.md:181
REALITY: binding-decisions pass nessuna decisione registrata (decision-search non rilanciato: giro 2 vuoto); regola CLAUDE.md "mai ritirare senza dato verificato" rispettata da A1 (non ritira l'idea, corregge un argomento) CLAUDE.md:Posizioni
REALITY: numbers finding conti rifatti identici; banco_uvm.py ignora la condivisione (A1) e usa il 10x di Mentor dove il modello di MERCATO lo esclude (M1); rifatti in /tmp/gs3/conti in due modi EMULATORI.md:68,103
REALITY: deferred-asks pass nessun issue collegato EMULATORI.md:3
REALITY: pr-count n/a documento di ricerca, nessuna PR EMULATORI.md:1
```

## Le correzioni del giro 2: giuste e complete?

| Rilievo giro 2 | Applicato? | Controllo |
|---|---|---|
| Revisore A1: in regressione decide L*, non S_c | **Sì** | `:55-57` "deve superare L*, 3,61-9,10 $/h"; `MERCATO.md:300-304` "3,61-9,10 $/h al prezzo medio di 23" e "in regressione il cliente C perde, a meno che le licenze costino più di quanto dicono le fonti pubbliche"; `uscita_costo.txt:21` 3,61 e `:15` 9,10; §5 riga nuova (`:171`) |
| gstack A1: caso "stesso banco UVM" | **Sì, ma il conto nuovo non regge**: vedi A1 e M1 | `banco_uvm.py/.awk` esistono, uscite uguali; la soglia 0,68-1,70 vale solo se un test tiene tutto l'emulatore |
| Revisore M1: hardware 0,14-2,04 segno non deciso | Sì | `:65` |
| Revisore M2: Cadence "may be needed", Metrics obiettivo, tolto "spesso" | Sì | `:47-49` |
| gstack M1: prezzo d'affitto in §5 | Sì | `:170`; `PREZZI.md` §2.3 "nessun prezzo orario pubblico"; `REVISIONE.md:198` S3 |
| B ammortamento RIPORTATO | Sì | `:102`, `costo_test.py:5`; SemiAnalysis: "The 5-7 year depreciation schedule creates a financial commitment." |
| B 2% → 2,7% | Sì | `uscita.txt`: Memory Controller 58,4 contro 60 = 2,67%, il peggiore degli 8 |
| B Rizzatti pubblicato il 24/02/2023 | **A metà**: vedi B1 | `:99` sì; `:115`, `conti.py:12-13`, `conti.awk:10`, `uscita*.txt:6` ancora "circa 2019" |
| B ZeBu Cloud "consumption-based" | Sì | webinar Synopsys: "Explore how a flexible, consumption-based model provides the OpEx efficiency startups need to scale on demand."; nessun prezzo né unità |
| B S_c senza ESSENT e Snyder | Sì | `MERCATO.md:298` |
| B hardware ZeBu con software Palladium | Sì | `:102` |
| B Metrics RIPORTATO nei programmi | Sì | `conti.py:45`, `conti.awk:34`, `uscita*.txt:31` |
| B §3.2 "nessuno è l'emulatore pieno" | Sì | `:131` |
| B compilazione "ordine di grandezza" | Sì | `:86-87`; `ANALISI.md:66-68` "le parti vengono da corse diverse", "377 s per una (STIMATO)" |

## Rilievi (ognuno con prova)

### A1 — ALTO — "costiamo meno dell'emulatore con lo stesso banco, se S_c supera 0,68-1,70" vale solo se un test tiene tutto l'emulatore

- **Dove:** `EMULATORI.md:67-70` (§1 punto 2: "costa almeno 1,43-3,57 volte noi per test a S_c = 2,43 ed è più caro di
  noi per ogni S_c sopra 0,68-1,70 ... Quindi 'costiamo meno dell'emulatore' si vende solo a chi non ha riscritto il
  banco, e solo se S_c è misurato sopra quella soglia"), `:80` (§1 punto 4: S_c decide "il costo contro l'emulatore con
  lo stesso banco (sopra 0,68-1,70) ... Per questo la metterei prima"), `:103` (§2), `banco_uvm.py:6`.
- **Prova.** `banco_uvm.py` mette su un test il costo di **un sistema Palladium intero** (2-5 M$/anno di software,
  SemiAnalysis: "Every Palladium system pulls $2-3M in annual software licensing"). Ma un sistema fa girare molti test
  insieme, e lo dice lo stesso documento (§3.1: "condivisi", Arteris "many configurations simultaneously emulating on the
  same hardware") e lo dichiara il venditore:
  - Cadence, comunicato del 16/11/2015 (PR Newswire, DICHIARATO): "With the ability to execute up to 2304 parallel jobs
    with 4 million gate granularity";
  - Cadence, pagina Palladium (DICHIARATO): Z3 System Studio "Up to 8 concurrent users per system"; Z2 "Scalability from
    8 million gates to 1152 million gates per racks";
  - nel repo: Palladium Cloud vende "a blocchi di 32 M porte" (`PREZZI.md:126-127`); lr10, il nostro chip di riferimento,
    ha "circa 20 milioni di porte" (`PREZZI.md:135`).
  Con N lavori uguali il costo per test dell'emulatore si divide per N, e la soglia si moltiplica per N. Programma
  `/tmp/gs3/conti/condiviso.py`, rifatto in `condiviso.awk` (diff vuoto), prezzo medio (f2 + 23 $/h):
  ```
  N 1: a S_c 2.43 emulatore/noi >= 1.4284-3.5710; emulatore piu' caro solo per S_c >= 0.68-1.70
  N 2: a S_c 2.43 emulatore/noi >= 0.7142-1.7855; emulatore piu' caro solo per S_c >= 1.36-3.40
  N 8: a S_c 2.43 emulatore/noi >= 0.1786-0.4464; emulatore piu' caro solo per S_c >= 5.44-13.61
  N 144: a S_c 2.43 emulatore/noi >= 0.0099-0.0248; emulatore piu' caro solo per S_c >= 97.99-244.97
  N 2304: a S_c 2.43 emulatore/noi >= 0.0006-0.0015; emulatore piu' caro solo per S_c >= 1567.82-3919.55
  ```
  **Controesempio con i numeri:** con solo 2 lavori sulla macchina e S_c = 2,43 (sopra la soglia 1,70 del documento),
  l'emulatore con il software da 2 M$ costa per test 0,71 volte noi: costa **meno** di noi, contro "più caro di noi per
  ogni S_c sopra 0,68-1,70". Con 8 utenti (Z3 System Studio) la soglia sale a 5,44-13,61, cioè sopra quasi tutto
  l'intervallo di S_c di `MERCATO.md` §6 (0,76-11,46). Con un chip come lr10 (20 M porte) su un rack Z2 da 1.152 M porte
  (granularità 8 M) i lavori possibili sono decine (144 con la granularità minima, STIMATO): la soglia esce da ogni S_c
  del repo. Il documento lo scrive come avvertenza (`:61-62` "per chi fa girare più lavori insieme l'emulatore costa
  meno di così"), ma poi trae la conclusione di vendita come se un test tenesse tutto il sistema.
  Nota: `banco_uvm.py` non conta che anche noi potremmo usare meno della f2.48xlarge (f2.6xlarge, 1 FPGA, 1,98 $/h,
  `PIANO-v3.md:69`); questo abbassa P di 8 volte al massimo, mentre N arriva a decine o migliaia: non cambia il segno.
- **Correzione:** in §1 punto 2 e §2 scrivere che 0,68-1,70 è la soglia per **un test che occupa tutto l'emulatore** e
  che con N lavori insieme diventa N volte più alta (con 2 lavori 1,36-3,40; con 8 utenti 5,44-13,61); per chip della
  taglia di lr10 (20 M porte) l'emulatore condiviso costa meno di noi per test con ogni S_c del repo. Quindi
  "costiamo meno dell'emulatore" **non** si vende come argomento generale: resta la strada del giro 1 ("il tempo, non il
  costo"), cioè test che non trovano posto o aspettano la compilazione o il banco da riscrivere, e il confronto con
  l'affitto (prezzo non pubblico, §5). In §1 punto 4 togliere "il costo contro l'emulatore con lo stesso banco" dalle tre
  cose che S_c decide: S_c resta prima per il gruppo C e per una delle tre misure del posto in mezzo.

### M1 — MEDIO — `banco_uvm.py` usa il "meno di 10 volte" di Mentor anche dove il modello di S_c lo esclude

- **Dove:** `EMULATORI.md:103` (§2: "6,74-16,84 a S_c 11,46"), `:68`, `banco_uvm.py:3-5`.
- **Prova.** Il "meno di 10 volte" di Mentor è la legge di Amdahl su un banco che pesa circa il 10% della simulazione:
  secondo lo strumento che legge il PDF DVCon, "this overhead" è il codice esterno, le asserzioni e i vincoli del banco, che
  la figura 7 mostra a "about 10%" del tempo di Questa. Nel modello da cui viene S_c (`MERCATO.md:259-268`) il banco pesa
  b = 20% o 50% del tempo di Verilator multithread, e costa uguale nel simulatore a pagamento e da noi. Per S_c = 11,46
  (b = 0,2, G = 20,6, GEM media) il banco è solo il 3,7% del simulatore a pagamento, quindi Amdahl permette
  all'emulatore fino a 26,7 volte la simulazione, non 10. Il limite giusto, che vale per ogni S_c, è che l'emulatore non va
  sotto il tempo del banco (T_emu ≥ b). Programma `/tmp/gs3/conti/amdahl.py`, rifatto in `amdahl.awk` + `amdahl2.awk`
  (diff vuoto):
  ```
  b 0.5 G20.6 GEM media: S_c 5.21, banco 13.4% del simulatore, Amdahl emu <= 7.4x sim; banco_uvm.py >= 3.06-7.65; Amdahl >= 4.11-10.29
  b 0.2 G20.6 GEM media: S_c 11.45, banco 3.7% del simulatore, Amdahl emu <= 26.7x sim; banco_uvm.py >= 6.73-16.82; Amdahl >= 2.52-6.29
  b 0.2 G2.30 OpenPiton8: S_c 0.75, banco 56.7% del simulatore, Amdahl emu <= 1.8x sim; banco_uvm.py >= 0.44-1.11; Amdahl >= 2.52-6.29
  emulatore piu' caro di noi (stesso banco, prezzo medio) solo se lo condividono meno di 2.52-10.29 lavori
  ```
  **Controesempio:** a S_c 11,46 il documento scrive "almeno 6,74-16,84"; nel suo stesso modello il minimo possibile è
  2,52-6,29. Negli altri punti del modello la formula del documento è più debole del limite di Amdahl (sotto, non sbagliata).
  Conseguenza: con il modello del repo, per un test che tiene tutto l'emulatore il rapporto è almeno 2,52-10,29 per ogni
  S_c, quindi **la soglia su S_c non esiste**; quello che decide è quanti lavori dividono la macchina (sopra 2,52-10,29
  lavori l'emulatore costa meno di noi). Questo va nella stessa direzione di A1.
- **Correzione:** in `banco_uvm.py` usare T_emu ≥ max(banco, T_sim/10 solo se il banco pesa almeno il 10%), o
  semplicemente il limite di Amdahl; togliere "6,74-16,84 a S_c 11,46" da §2; scrivere che il costo contro l'emulatore
  con lo stesso banco dipende dalla quota di macchina usata, non da S_c.

### B1 — BASSO — data di Rizzatti corretta in §2 ma non in §3.1 e nei programmi

- **Dove:** `EMULATORI.md:115` "GSA, circa 2019"; `conti.py:12-13`, `conti.awk:10`, `uscita.txt:6`, `uscita_awk.txt:6`
  "Rizzatti circa 2019".
- **Prova:** `grep -n Rizzatti` sui file: `:99` dice "pubblicato il 24/02/2023 (il testo parla dei budget 'for 2020',
  forse scritto prima)" (correzione del giro 2), le altre 5 righe dicono ancora "circa 2019".
- **Correzione:** "pubblicato il 24/02/2023" anche in `:115` e nei programmi (e uscite rigenerate).

### Cosa torna (controllato)

- Conti: rieseguiti in `/tmp/gs3/lab`: `conti`, `costo_test`, `banco_uvm` in `.py` e `.awk`, uguali fra loro e alle 6
  uscite salvate (9 diff vuoti). La formula di `banco_uvm.py` fa quello che dice il suo commento; i rilievi A1 e M1 sono
  sulle ipotesi, non sull'aritmetica.
- Citazioni del repo: 5,55 (`MERCATO.md:252`, `uscita_costo.txt:8`); L* 3,61-9,10 (`MERCATO.md:301`); frase "in regressione
  il cliente C perde ..." (`MERCATO.md:304`); 0,76-11,46 e 1,30 con G 20,6 (`MERCATO.md:276-281`); ESSENT e Snyder trattati
  a parte (`:298`); 1,58 e 2,43 con w = 0,25 (`:293`, `uscita_costo.txt:60`); N5 (`:338`); P3 e sezione 9 voce 10
  (`PIANO-v4.md:569-576, 667`); `PREZZI.md` §2.2 (`:106`) e §2.3 (`:123`); REVISIONE S3 (`:198`).
- Web: SemiAnalysis (frasi "$2-3M", "$3-5M", "5-7 year depreciation" uguali); webinar Synopsys (uguale); DVCon (il 10×
  riguarda il banco non ridotto).
- Nessuna frase del giro 1 o del giro 2 contraddice le correzioni, tranne quelle in A1 (la soglia), M1 (11,46) e B1.

## Opinione da CEO (la domanda di Mirco)

1. **Sì sul fatto:** gli emulatori costano milioni, sono condivisi, in coda, tenuti pieni apposta; il lavoro su CPU
   resta grande. Il documento lo prova bene, con clienti e non solo venditori.
2. **"Molto vendibile" no, non ancora, e il costo contro l'emulatore non è l'argomento.** Il giro 2 aveva aperto la strada
   "con lo stesso banco costiamo meno dell'emulatore sopra S_c 1,7". Con i numeri del venditore stesso (2.304 lavori
   insieme, 8 utenti, blocchi da 32 M porte) e un chip della taglia di lr10, l'emulatore diviso fra i lavori costa per
   test meno di noi con ogni S_c del repo (A1, M1). Quindi torna valida la frase del giro 1: **la porta è il tempo, non il
   costo**. Questo non chiude l'idea: chiude un argomento di prezzo.
3. **Dove vendiamo davvero, contro l'emulatore:** il test che oggi non entra (coda, compilazione di ore, banco da
   riscrivere). Lì il cliente non confronta il nostro prezzo con il costo diviso del suo emulatore, ma con l'attesa
   (il valore w di `MERCATO.md`) o con l'affitto (prezzo non pubblico). Nessuna fonte pubblica dà quanto si aspetta: si
   sa solo parlando con i clienti.
4. **L'ordine delle misure resta:** S_c prima (decide il gruppo C e una misura del posto in mezzo), poi le tre misure del
   posto in mezzo, cominciando dalla nostra compilazione che oggi risulta già 5,84-7,19 volte più lenta di Verilator
   (ordine di grandezza). Se la compilazione non scende, la porta "lo hai adesso" non si apre neanche quando
   l'emulatore è pieno.

## Sezioni 1-11 (profondità: solo strategia)

1. **Architettura del ragionamento:**
   ```
   fonti (emulatori condivisi e pieni) --> lavoro su CPU esiste ........................ OK
   costo per test = ($/h / N lavori) / velocita'
        banco riscritto: 21,6-50,4x --> emulatore 0,12-0,68 noi (N=1), meno con N>1 ...... OK
        stesso banco UVM: N=1 -> >= 2,52-10,29 noi (Amdahl, M1); N>=3-11 -> meno di noi ... SOGLIA S_c NON REGGE [A1, M1]
   emulatore pieno --> affitto (prezzo non pubblico) ................................... OK (in §5)
   S_c --> gruppo C + una misura del posto in mezzo (non il costo contro l'emulatore)
   ```
   1 rilievo (A1).
2. **Mappa errori (per capacità):** registro sotto; 2 GAP (A1, M1).
3. **Sicurezza:** nessun dato personale né segreto (grep "key|token|secret|password" sui file: niente). Nessun rilievo.
4. **Casi limite:** emulatore condiviso da N lavori (A1); banco leggero, sotto il 10% (M1); chip piccolo come lr10 (A1).
5. **Qualità:** una correzione fatta a metà (B1).
6. **Prove:** programmi con secondo modo; manca il caso condiviso e il limite di Amdahl, rifatti in `/tmp/gs3/conti`.
7. **Prestazioni:** non pertinente. Nessun rilievo.
8. **Osservabilità:** non pertinente. Nessun rilievo.
9. **Rilascio:** non pertinente; nessun commit fatto da questa revisione.
10. **Futuro:** reversibilità 5/5. Debito: se la soglia 0,68-1,70 passa in un documento di vendita, promette un
    vantaggio di costo che il venditore stesso smentisce (A1).
11. **Design/UI:** SKIPPED (nessuna interfaccia).

## Registri

**Errori e recupero (per capacità):**

| Capacità | Cosa va storto | Recupero? | Chi deve provare |
|---|---|---|---|
| Costo contro l'emulatore, stesso banco | un test caricato di tutto il sistema | N ← GAP (A1) | chi scrive EMULATORI.md: conto con N lavori |
| Limite di velocità dell'emulatore | 10× di Mentor usato con banco al 3,7% | N ← GAP (M1) | idem: limite di Amdahl |
| Date delle fonti | correzione in un punto solo | S (testo) | B1 |

**Modi di rottura:**
```
  CAPACITÀ              | ROTTURA                              | RECUPERO | PROVA | CHI VEDE          | REGISTRATO
  costo vs emulatore    | soglia di vendita valida solo per N=1 | N        | N     | Mirco (decisione) | N  -> CRITICAL GAP (A1)
  limite 10x            | numero sopra il possibile a S_c 11,46 | N        | N     | Mirco             | N  -> WARNING (M1)
```

## Uscite richieste

- **NOT in scope:** cercare il prezzo di Palladium Cloud / ZeBu Cloud (non pubblico, `PREZZI.md` §2.3); misurare S_c
  (licenza e sì di Mirco); sapere quanti lavori girano davvero su un emulatore di una startup (solo parlando con i clienti).
- **Già esistente:** `MERCATO.md` §6-7, `ANALISI.md` §1 punto 3, `PREZZI.md` §2.3 (lr10 20 M porte, blocchi 32 M),
  `REVISIONE.md` S3.
- **Delta verso l'ideale:** costo contro l'emulatore senza la quota di macchina usata; S_c non misurato.
- **Diagrammi:** ragionamento (sopra), modi di rottura. Diagrammi vecchi nei file toccati: nessuno.
- **Implementation Tasks (non scritti nel JSONL: scrittura vietata):**
  - [ ] **T1 (P1, umano ~1 h / CC ~10 min)** — EMULATORI.md §1 punti 2 e 4, §2 — soglia con N lavori, conclusione
    "la porta è il tempo"; aggiungere al lab `condiviso.py/.awk`. Verifica: diff vuoto. (A1)
  - [ ] **T2 (P2, ~30 min / ~5 min)** — `banco_uvm.py/.awk` — limite di Amdahl; togliere 6,74-16,84. Verifica: diff vuoto. (M1)
  - [ ] **T3 (P3, ~10 min / ~2 min)** — data di Rizzatti in `:115` e nei programmi. (B1)

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | giro 2 applicato; conto nuovo non regge (A1)|
  | Step 0               | HOLD, nessuna scelta di approccio           |
  | Section 1  (Arch)    | 1 issue                                     |
  | Section 2  (Errors)  | 3 capacità mappate, 2 GAPS                  |
  | Section 3  (Security)| 0 issues                                    |
  | Section 4  (Data/UX) | 3 casi limite, 3 non gestiti                |
  | Section 5  (Quality) | 1 issue (BASSO)                             |
  | Section 6  (Tests)   | diagramma fatto, 2 gap                      |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 0 gaps                                      |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 2 GAPS                              |
  | Failure modes        | 2 total, 1 CRITICAL GAP                     |
  | TODOS.md updates     | 0 (TODOS.md non esiste; scrittura vietata)  |
  | Scope proposals      | 0 (HOLD)                                    |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: non lanciato (vietato); nessun Agent |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 2 (ragionamento, modi di rottura)           |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 3 (sotto)                                   |
  | Reality rows         | 7/7, 1 unverified                           |
  +====================================================================+
```
Approval readiness: nessuna correzione approvata (il compito vieta di modificare EMULATORI.md); tutte pending.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 3 | ISSUES OPEN (non registrato: log vietati) | mode: HOLD_SCOPE, 1 critical gap (A1); 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO |
| Outside Review | Codex | Independent 2nd opinion | 0 | non lanciato (vietato dal compito) | nessuna revisione esterna completata |
| Eng Review | `/review` | Architecture & tests | 3 | vedi `06-review-giro3.md` | 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | non pertinente |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | non pertinente |

- **OUTSIDE COVERAGE:** Codex non lanciato per istruzione; nessun sotto-agente nativo (Agent tool assente).
- **VERDICT:** NON PULITO (0 CRITICO, 1 ALTO). Decisioni prese da Claude, da rivedere.

**UNRESOLVED DECISIONS:**
- A1: soglia S_c contro l'emulatore con N lavori; "la porta è il tempo, non il costo" (proposta, non applicata)
- M1: limite di Amdahl al posto del 10× in banco_uvm.py (proposta, non applicata)
- B1: data di Rizzatti in §3.1 e nei programmi (proposta, non applicata)

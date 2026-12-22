# Giro 7c: revisione di `a2/verdetto.py`, `a2/prova_verdetto.sh` e `a2/mutanti_verdetto.py` (gstack `review`, full review, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

**Ha verificato (con comandi eseguiti, uscite in `/tmp/a2-rev7c/`):**
- il diff `git diff ead813e4 75725ed0 -- lab/rtl-fpga/fase3a/a2/` (3 file, 220 righe aggiunte e 29 tolte). I 3 file a HEAD
  (fc7515e8) sono uguali a 75725ed0 (`git diff 75725ed0 HEAD -- lab/rtl-fpga/fase3a/a2/` vuoto);
- `bash prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0, 55 s;
- `python3 -I mutanti_verdetto.py 4` → `mutanti presi: 47 su 47`, uscita 0. Ogni mutante si compila (0 errori di
  sintassi) ed è preso da un controllo della prova (riga `ERRATO`), non da un crash del programma;
- i punti 1-6 della regola: 0 differenze su 10.000 ingressi a caso contro il programma indipendente del giro 6
  (`/tmp/a2-rev6c/indip.py`). Ho cambiato solo lo stub di `per_caso`, perché ora restituisce 3 valori;
- il punto 7 con una mia simulazione scritta dal modello del commento, senza copiare il codice (`sim_indip.py`,
  numpy, 2 milioni di prove);
- tutti e quattro i rilievi del giro 6 (06c), uno per uno;
- 7 mutanti in più (`extra_mutanti.py`, con un controllo senza modifiche) e una prova del programma dei mutanti su un
  programma rotto (`/tmp/a2-rev7c/base/`).

**NON ha verificato:**
- i dati veri dei passi 4-5, che non esistono ancora. Quindi non so quanto valgono sa e sb nella realtà;
- `conto/otto.py` e gli altri file del commit fuori da `a2/`;
- nessun secondo modello esterno: Codex non è installato e `claude -p` qui risponde `Authentication error · Claude
  Code isn't signed in`. Questo rapporto è già la revisione di un'altra istanza di Claude, che ha ricevuto solo i
  file e la domanda;
- non ho letto `docs/rtl-fpga/fase3a/a2/gstack/07*.md`, come chiedeva il compito. Nel repo ci sono `07a` e `07b`
  non tracciati, e non li ho aperti.

Data: 21/12/2026. Revisore: un'altra istanza di Claude.

## Esito: PULITO

| Voto | Quanti |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 4 (R1, R2, R3, R4) |

Il verdetto (punti 1-6) è giusto. Il numero "per caso" (punto 7) è giusto secondo il suo modello. La prova prende
tutti i 47 mutanti. I 4 rilievi del giro 6 sono chiusi. Restano 4 cose basse: nessuna cambia il VERDETTO.

## I rilievi del giro 6 (06c): sono chiusi?

| Giro 6 | Chiuso? | Prova |
|---|---|---|
| R1 ALTO: `nan` e `inf` accettati, verdetto capovolto | **Sì** | `verdetto.py` r. 89-92: `isfinite` e `v[1] < 0`. Gli stessi file del giro 6: `nan.txt` → `INGRESSO SBAGLIATO: riga 7: numero non finito`, uscita 2; `inf.txt` → riga 18, uscita 2; `negativo.txt` → `t_x negativo`, uscita 2. Nella prova, caso 17: 9 righe sbagliate. I mutanti M14b, M14c e M20 sono presi |
| R2 MEDIO: la prova prendeva 8 mutanti su 21 | **Sì** | I 21 mutanti del giro 6 (M1-M21) ci sono tutti in `mutanti_verdetto.py`, con altri 26. Risultato: 47 su 47 presi (`/tmp/a2-rev7c/mutanti.out`). Per M7 il caso 14 (`a0b.txt`) ora fissa la lettura "oggi (b) = a0, s2, s3" |
| R3 BASSO: file mancante e `obiettivo_hz 0` davano un traceback e uscita 1 | **Sì, per i casi citati** | r. 51-54, 58-63, 70-73. `esce2` nella prova controlla dati.txt mancante, obiettivo 0, obiettivo nan e ingresso mancante. Io ho provato in più `obiettivo_hz` senza valore → `obiettivo_hz non valido`, uscita 2. Restano solo ingressi assurdi (R4) |
| R4 BASSO: rumore `uniform(0.99, 1.01)` non descritto | **Sì** | La simulazione è riscritta (r. 144-176). Il fattore non c'è più e il nuovo modello è descritto nel commento di `per_caso` |

## Confermati (provati giusti)

1. **Punti 1-6.** Le funzioni `campo`, `giudizio`, `scegli` e `passa` non sono cambiate. `margini` mette solo a0
   per primo, e questo non cambia né il minimo né il massimo. Confronto differenziale con `indip.py` (copie in
   `/tmp/a2-rev7c/differenziale*.py`):
   - primo gruppo: `prove 5000, differenze 0`;
   - secondo gruppo, spinto verso A2 migliore: `prove 5000, differenze 0` (789 "A2 tiene"). Tutte e 6 le coppie
     (oggi, A2 nominata) compaiono più di 850 volte.
2. **Punto 7, il modello fa quello che dice il commento** (r. 158-159):
   - xb = `[xa[0], q2+e, q3+e]`, cioè a0 è in comune;
   - A2 (a) usa q1 (la stessa divisione di oggi) con una e nuova;
   - A2 (b) usa tre q nuove.
   In `rumori` (r. 148-150) sa è la deviazione di oggi (a), e sb² = dev(b)² − sa², mai sotto 0. Questo è giusto per
   il modello: in oggi (b) le tre q sono indipendenti, quindi la varianza è sa² + sb².
3. **I numeri del punto 7, rifatti in un secondo modo** (`sim_indip.py`, vettoriale, 2 milioni di prove, altro seme)
   sugli stessi ingressi (`gen.py`, obiettivo 25.000 Hz):

   | Ingresso | `verdetto.py` | mia simulazione | tabella del giro 6 |
   |---|---|---|---|
   | sb0 (sa 0,02, sb 0) | 5,2 % | 5,22 % | 5,3 % |
   | sb = sa | – | 6,50 % | 6,5 % |
   | sb4 (sa 0,02, sb 0,0800) | 9,6 % | 9,54 % | 9,5 % |
   | sa 0, sb 0,02 (caso C) | 10,0 % | 9,98 % | – |
   | sa = sb = 0 | 0,0 % (caso 8 della prova) | 0,00 % | – |

   Le intervalli della prova (4,8-5,8 e 9,0-10,0) contengono i valori giusti, con un margine di circa 5 volte
   l'errore del Monte Carlo (0,07-0,09 punti con 100.000 prove).
4. **I conti a mano nei commenti dei casi 8-16 della prova** tornano con l'uscita. Per esempio:
   - caso 8: 250 × (40 − 37,5) / 500 = 1,25;
   - caso 13: oggi (a) ha minimo 1,02, oggi (b) ha minimo 1,0, quindi vince (a);
   - caso 14: con a0 i minimi sono pari (1,0), e vince (a) per il massimo (1,05 contro 1,02).
5. **Controlli dell'ingresso.** Sono più stretti di prima, e nessuno è stato allargato: nan, inf, VCPL ≤ 0, t_x < 0
   e leggero > pesante danno tutti uscita 2. Se `v[1] ≥ 0` e `v[1] ≤ v[2]`, anche `v[2] ≥ 0`.
6. **Gate integrity.** `prova_verdetto.sh` ha solo righe aggiunte (`numstat` 75/0), quindi nessun controllo vecchio
   è stato tolto o allentato. `gstack-gate-diff` non vede le prove con nomi italiani (appunto già salvato: "Prior
   learning applied: gate-diff-misses-italian-test-names (8/10, 2026-12-21)"). Per questo le ho lette a mano.
7. **`mutanti_verdetto.py`:**
   - i 47 nomi danno 47 cartelle diverse, quindi non ci sono corse fra i processi;
   - un mutante che non si applica (`NON APPLICATO`) conta come fallimento, ed è giusto;
   - nessun `shell=True`;
   - il repo non viene toccato (`git status` mostra solo i file 07a e 07b, non miei).

## Rilievi

### R1 — BASSO. `mutanti_verdetto.py` non prova prima il programma senza modifiche: se il programma è rotto, dice "47 su 47" e esce con 0

- Dove: `mutanti_verdetto.py` r. 68-78. Ogni mutante conta come "PRESO" se `prova_verdetto.sh` esce con un codice
  diverso da 0. Però nessuno controlla che la prova passi sul programma senza modifiche, nella stessa cartella.
- Prova (`/tmp/a2-rev7c/base/`). Ho preso una copia di `verdetto.py` con il VERDETTO rotto (stampa sempre
  `A2 tiene`) e una copia del programma dei mutanti con i primi 3 mutanti:
  ```
  $ bash prova_verdetto.sh            → PROVA VERDETTO: FALLITA, uscita 1
  $ python3 -I mutanti_verdetto.py 3  → mutanti presi: 3 su 3, uscita 0
  ```
  Con il programma vero di oggi la prova passa (catture QA 001), quindi il 47 su 47 di oggi vale. Ma chi lo rilancia
  dopo una modifica può leggere "47 su 47" anche con il programma rotto.
- Correzione: prima dei mutanti lanciare la prova sul programma senza modifiche e fermarsi se non esce con 0. È lo
  stesso controllo che fa `X0` in `extra_mutanti.py`.

### R2 — BASSO. Tre comportamenti scritti nel commento non sono protetti dalla prova (3 mutanti nuovi su 6 sfuggono)

`/tmp/a2-rev7c/extra_mutanti.py`: per ogni mutante, una modifica e la prova vera. Il controllo X0 (nessuna modifica)
passa.

| Mutante | Cosa cambia | Esito | Effetto, provato |
|---|---|---|---|
| X1 `abs(...)` al posto di `max(0.0, ...)` in `rumori` (r. 150; il commento dice "mai sotto 0") | **sfugge** | Ingresso D: oggi (a) è 1, 1,04, 1,08 e oggi (b) è 1, 1,01, 1,02, cioè dev(b) < dev(a). Il programma stampa 5,2 % con sb = 0, il mutante stampa **6,5 %** con sb = 0,03873. Il 5,2 % è confermato dalla mia simulazione: 5,22 % |
| X2 l'avviso esce sempre (r. 200: `len(ids) == 3`) | **sfugge** | `m1.txt` (VCPL tutti diversi): il programma stampa 0 avvisi. Il mutante stampa `AVVISO: oggi (a) a k 80 ha 3 VCPL uguali` anche se non è vero. La prova controlla che l'avviso ci sia (caso 8), ma mai che manchi |
| X5 un k sconosciuto è accettato (r. 81) | **sfugge** | `m1k.txt`, con in più una riga `oggi 64 ...`: il programma → `INGRESSO SBAGLIATO`, uscita 2. Il mutante accetta la riga in silenzio |
| X3 le righe che cominciano con # non si saltano | sfugge | Non fa danni: il mutante si ferma con `servono 7 campi` (uscita 2), quindi non dà un verdetto sbagliato |
| X4 nella simulazione oggi è scelto al contrario | preso | sb0: 12,4 % |
| X6 seme non fisso | sfugge | Il numero resta nell'intervallo, ma "seme fisso" non è provato |

- Nessuno di questi cambia il VERDETTO. X1 cambia il numero "per caso", che va scritto accanto a un "passa". X2 dà un
  avviso falso. Per questo il voto è BASSO.
- Correzione: tre casi nella prova:
  - l'ingresso D, che deve dare `sb = 0)` e circa il 5,2 %;
  - un ingresso con VCPL diversi, che non deve stampare `AVVISO`;
  - una riga con k 64, che deve uscire con 2.

### R3 — BASSO. Il "18 %" del commento e l'avviso non dicono quello che il programma stampa davvero quando l'ordine non fa rumore

- Dove: `verdetto.py` r. 29-30: "senza rumore d'ordine il 'per caso' sale, circa al 18 % secondo il giro 6". E r. 201:
  l'avviso dice solo "il rimescolamento non ha cambiato niente?".
- Prova, caso C (`/tmp/a2-rev7c/C.txt`): oggi (a) ha 3 compilazioni uguali, oggi (b) ha 1, 1,02, 1,04. Il
  programma stampa `10.0 % (STIMATO ...; sa = 0, sb = 0.02)` e l'avviso. Con questo modello 10 % è giusto:
  - mia simulazione: 9,98 %;
  - a mano: 1/12 + 1/60 = 10 %.
  Il 18 % del giro 6 vale per un altro caso: oggi (a) senza rumore e A2 (a) con rumore. Lì la mia simulazione dà
  16,7 % con sb = sa(A2) = 0,02 e 23,4 % con sb = 0. Chi legge l'uscita vede "10,0 %" e un avviso che non dice che
  il numero può essere troppo basso. Il commento in cima dice "sale" senza dire che il programma stampa un'altra
  cosa.
- Anche la copertura dell'avviso non è coerente:
  - vale per A2 (b), dove i 3 VCPL vengono da semi diversi e non da un rimescolamento;
  - non vale mai per oggi (b), che ha `len(ids) == 2` in `ATTESI`, anche se l'insieme vero ha 3 compilazioni.
- Il VERDETTO non cambia: è un messaggio. Correzione: l'avviso dica "il numero 'per caso' qui sopra può essere troppo
  basso (fino al 17-23 % se A2 ha rumore d'ordine)", e valga solo per gli insiemi (a), come dice il piano ("3 VCPL
  uguali in (a)").

### R4 — BASSO. Alcuni ingressi assurdi escono ancora con 1 e un traceback, invece di 2

Questi casi sono rimasti fuori dalla correzione di R3 del giro 6:
- file d'ingresso non UTF-8 (`bin.txt`): `UnicodeDecodeError`, uscita 1. `read()` è fuori dal `try` per `OSError`
  (r. 70-73);
- VCPL subnormale `1e-310` (`sub.txt`): il margine diventa `inf`. Il programma stampa `campo pesante
  (1.0200000000000031, inf)`, poi `statistics.stdev` dà `ValueError: inf or nan encountered in data`, uscita 1
  (catture QA 004). `obiettivo_hz 1e-320` fa la stessa cosa, perché il ciclo diventa `inf`.
- Nessun VERDETTO viene stampato, quindi nessuno usa un risultato sbagliato. Il VCPL vero è un numero intero ≥ 1 e
  l'obiettivo vero è 27.810 Hz. Correzione, se si vuole: `except (OSError, UnicodeDecodeError)`, più un controllo
  `isfinite` sui margini (oppure VCPL ≥ 1).

## Aperti (non provati come errori)

- **Quale modello è giusto per il "per caso"** (A2 (a) sulla stessa divisione di oggi, e la legge normale) lo dicono
  solo i dati veri dei passi 4-5. Il commento lo dichiara come "una scelta, non una misura". Il test che lo
  deciderebbe: misurare sa e sb su più di 3 compilazioni.
- **Il commento di `per_caso` cita `nullo.py`**, che non è nel repo (`git ls-files | grep nullo` vuoto): era un file
  temporaneo del giro 6. I suoi numeri li ho rifatti in modo indipendente (Confermati 3).
- **`subprocess.run` senza tempo massimo** in `mutanti_verdetto.py`: un mutante che entra in un ciclo infinito
  bloccherebbe tutto. Nessuno dei 47 lo fa, quindi non è un errore oggi.
- **`risultati/a2-mutanti-verdetto.txt`** (fuori dai 3 file) mostra i nomi brevi (`val.txt`). L'uscita vera ha il
  percorso intero (`/tmp/tmp.XXXX/val.txt`), quindi il file è stato pulito dopo la corsa. Non cambia nessun numero.

## Come ho seguito la skill gstack `review`

- Ho aperto `gstack` con lo strumento Skill, e il router porta a `/review`. Ho letto `review/SKILL.md`,
  `sections/preamble.md`, `checklist.md` (le categorie e il passaggio su "Sideways sweep"),
  `references/blocker-gate.md`, `references/secondary-flows.md`, `sections/full-workflow.md`,
  `sections/plan-completion.md`, `sections/review-army.md`, `references/specialist-dispatch.md`,
  `sections/edge-case-audit.md` e `sections/shared-code-reuse.md`. Per la QA ho letto `qa/sections/scope.md`,
  `exploratory.md` e `system-functional.md`.
- `gstack-skill-start --skill review` (SESSION_ID 408-1797886799-48faa494) proponeva l'aggiornamento di gstack
  (1.111.7.0 → 1.113.1.0) e la domanda sulla telemetria. Non ho aggiornato e ho lasciato la telemetria `off`, perché
  sono cambiamenti alla macchina che non ho creato io. Deciso da Claude, da rivedere.
- Step 1: base ead813e4, candidato 75725ed0, limitato ai 3 file. `gstack-contributor-mode`: off (autore
  sconosciuto). `gstack-review-log --start review` e `--start edge-case-audit`: fatti.
  `gstack-review-precision select --all-specialists` sui 3 file (249 righe): `Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting.` (multi-agent).
- Step 1.5: il piano è PIANO-A2 sez. 3. Le voci che riguardano `verdetto.py` sono fatte: due rumori, avviso e
  STIMATO. Le stampe "375 MHz, lr10" toccano a `otto.py` (aperto già nel giro 6).
- Step 3.5:
  - `GATE_SUMMARY: listed=4 eligible=3 inspected=3 unread=0`, tutte fuori da `a2/` (in `fase3/banco/test_*.py`,
    fuori dallo scopo). Per i 3 file: 0 righe listate, quindi le ho lette a mano (Confermati 6). Gate edits: none
    (nessun controllo tolto o allentato nei 3 file);
  - termini vietati: `BANNED_TERMS: none`;
  - slop scan: non disponibile.
- Step 3.6: learnings, 3 voci; ne ho applicata una (gate-diff). Domanda sulle learnings fra progetti non fatta,
  lasciata non impostata. Deciso da Claude, da rivedere. La ricerca web non serviva: non propongo librerie.
- Step 4, la checklist (PR type: mixed, Python e shell):
  - SQL, corse, LLM, enum: non applicabili. Shell injection: pulito (liste di argomenti, `-I`);
  - Completeness Gaps → R2 e R4;
  - controllo delle sentinelle prima di dire "pulito": `inf` da overflow → R4.
- Step 4.5, gli specialisti: **qui non c'è lo strumento Agent** (cercato con ToolSearch, c'è solo TaskCreate/Stop) e
  `claude -p` non è autenticato. Per questo i 10 specialisti li ho applicati io, uno per uno:
  - testing → R1 e R2;
  - security e cross-cutting → R4 (nessun problema di sicurezza: nessun `shell=True`, nessun dato fuori dal repo);
  - maintainability → R3 e l'aperto su `nullo.py`;
  - simplification → nessun rilievo;
  - performance → nessun rilievo (la prova dura 55 s, i mutanti circa 40 min con altri processi in corsa);
  - data-migration, api-contract, design, state-machines → non applicabili (`SCOPE_STATE_MACHINE=false`).
  Il record gstack ha quindi `completed:false`.
- Step 4.7, QA: 4 catture con `gstack-qa-evidence` (`/tmp/a2-rev7c/qa`, 001-004, `annotations.json` materializzato).
- Step 4.8: la revisione dei casi limite l'ho fatta in linea (manca Agent). `CODEX_MODE: not_installed`, quindi
  outside_status `unavailable`. Nessun rilievo CRITICO, quindi `gstack-review-precision gate` non serviva.
- Step 5: sono un revisore e non correggo niente. Ho scritto solo questo file; i temporanei sono in `/tmp/a2-rev7c/`.
- Step 5.8: record salvati: `review` issues_found, 0 critici, completed false; `edge-case-audit` in-host, outside
  unavailable. `gstack-skill-end`: success.

Pre-Landing Review: 4 issues (0 critical, 4 informational). Gate edits: none (3 file, nessun controllo allentato,
letti a mano). Per gstack è INCOMPLETE, perché gli specialisti non sono partiti come agenti separati e non c'è un
secondo modello.

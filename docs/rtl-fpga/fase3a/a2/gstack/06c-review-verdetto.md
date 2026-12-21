# Giro 6c: revisione di `a2/verdetto.py` e `a2/prova_verdetto.sh` (gstack `review`, full review, `--all-specialists`)

Data: 21/12/2026. Revisore: un'altra istanza di Claude, che ha ricevuto solo i file e la domanda.
Oggetto: `lab/rtl-fpga/fase3a/a2/verdetto.py` e `lab/rtl-fpga/fase3a/a2/prova_verdetto.sh`, nati nel commit 08f3436b
(il genitore di primo livello del merge ead813e4). Base del diff: 9123e917. La regola: il commento in cima a
`verdetto.py` e la sez. 3 di `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`.
Temporanei in `/tmp/a2-rev6c/` (non nel repo).

## Esito: NON PULITO

| Voto | Quanti |
|---|---|
| CRITICO | 0 |
| ALTO | 1 (R1) |
| MEDIO | 1 (R2) |
| BASSO | 2 (R3, R4) |

In breve: le regole dei punti 1-6 sono scritte giuste: sono uguali a un mio programma scritto da zero su 40.000
ingressi a caso, con zero differenze. La simulazione "per caso" è giusta nella sostanza (circa 5 %). Due cose non
vanno: il controllo dell'ingresso lascia passare `nan` e il verdetto si capovolge (R1), e la prova prende solo 8
mutanti su 21 (R2).

## Confermati (provati giusti)

1. **Punti 1-6 della regola.** Ho scritto un programma indipendente dal testo della regola, senza guardare il codice
   (`/tmp/a2-rev6c/indip.py`). Poi l'ho confrontato con `verdetto.py` (`/tmp/a2-rev6c/differenziale.py` e
   `differenziale2.py`) su 2 × 20.000 ingressi a caso. Circa il 30 % delle righe è ripetuto, per avere dei pareggi
   veri. Il secondo gruppo è spinto verso A2 migliore, per avere molti "passa". Ho confrontato a ogni k la
   divisione scelta per oggi, la divisione di A2 nominata o "non passa", e il VERDETTO.
   Risultato: `prove 20000, differenze 0` tutte e due le volte (nel secondo gruppo: 3.109 "A2 tiene", e tutte e 6 le
   coppie (oggi, A2 nominata) compaiono più di 3.400 volte).
2. **Casi limite costruiti a mano** (funzioni del programma):
   - i campi che si toccano danno "uguale" in tutti e due i versi;
   - a parità di minimo vince il massimo più alto ((b));
   - se tutto è uguale vince (a);
   - se passano tutte e due le divisioni e (b) ha il massimo più alto, si nomina (b).
   Sono tutti giusti.
3. **Punto 2 (a0 contato in (a) e in (b) per oggi):** `margini()` r. 82-83 prende `('oggi', k, 'a', 'a0')` per
   oggi (b). `leggi()` r. 73-77 rifiuta `oggi b s1` e un insieme senza a0. È giusto.
4. **Conti a mano nei commenti della prova:** sono uguali all'uscita del programma. Per esempio il caso 3: oggi (b)
   pesante 1,0211-1,0933, A2 (a) 1,0947 "meglio", leggero 1,2701-1,2928 contro 1,3001 "peggio". Il caso 4: oggi
   (a) 1,2202-1,2321.
5. **Il clock non cambia nessun confronto:** è vero, perché il margine è moltiplicato per una costante positiva e
   l'ordine non cambia, anche con margini negativi. Le unità tornano: 250 cicli/µs × µs / VCPL.
6. **La prova gira:** `bash a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0 (cattura QA 001). Ho fatto anche
   una prova di controllo con una copia del programma non cambiato nella stessa cartella dei mutanti: passa anche
   quella.
7. **Simulazione "per caso" (punto 7):** fa quello che dice il suo commento. Il numero è giusto nella sostanza
   (vedi sotto "La simulazione per caso").

## Rilievi

### R1 — ALTO (gstack: CRITICAL, 9/10, confermato da `gstack-review-precision gate`). Il controllo dell'ingresso lascia passare `nan` e `inf` (e t_x negativi); con `nan` il verdetto si capovolge e il programma esce con 0

- Dove: `lab/rtl-fpga/fase3a/a2/verdetto.py` r. 66-71:
  ```
  v = [float(x) for x in r[4:]]
  ...
  if v[0] <= 0 or v[1] > v[2]:
  ```
  `float('nan')` e `float('inf')` sono accettati. `nan <= 0` e `nan > x` sono falsi, quindi la riga passa. Poi
  `min()` e `max()` su `[m0, nan, nan]` restituiscono `m0`, perché ogni confronto con nan è falso: il campo diventa
  quello di una sola compilazione.
- Prova (`/tmp/a2-rev6c/nan.txt`). Ho preso il caso 2 della prova (A2 chiaramente peggio, che dà
  `VERDETTO: piano B`) e a ogni k ho cambiato solo A2 (a): a0 con VCPL 4000, a1 e a2 con VCPL `nan`.
  ```
  $ python3 -I lab/rtl-fpga/fase3a/a2/verdetto.py /tmp/a2-rev6c/nan.txt
    A2 (a): pesante (1.372393024092053, 1.372393024092053) -> meglio; leggero (1.747..., 1.747...) -> meglio
    A2 a k 80: passa, con la divisione (a)
    ...
  VERDETTO: A2 tiene        (uscita 0; catture QA 002 e 003)
  ```
  Il commento del programma dice "esce con 2 se l'ingresso non è completo", e il controllo di r. 70 esiste proprio
  per un VCPL sbagliato. Qui invece una riga senza numero valido dà il verdetto opposto, e il programma esce con 0.
- Gli altri casi della stessa famiglia:
  - `inf` come VCPL (`/tmp/a2-rev6c/inf.txt`) è accettato e dà margine 0,0, con uscita 0;
  - t_x negativi (`-90000 -80000`, `/tmp/a2-rev6c/negativo.txt`) sono accettati e il campo si allarga fino a 4,9,
    con uscita 0. Lì il verdetto non cambia, ma un t_x negativo non è fisico.
- Quanto è probabile: il VCPL viene dal compilatore (numero intero) e il t_x da `conto/otto.py`. In `otto.py` non ho
  trovato strade che scrivano nan o inf (`grep nan|inf` vuoto). Il file d'ingresso però si scrive nei passi 4-5, che
  non esistono ancora. Il voto è ALTO e non CRITICO perché serve un ingresso rotto. Non è più basso perché il danno è
  il verdetto sbagliato senza nessun avviso, e questo programma esiste solo per dare il verdetto.
- Correzione proposta (una riga, più un caso nella prova):
  ```python
  if not all(math.isfinite(x) for x in v) or v[0] <= 0 or v[1] < 0 or v[1] > v[2]:
  ```
  Nella prova va aggiunto un caso `nan` che deve uscire con 2.

### R2 — MEDIO (gstack: INFORMATIONAL, testing, 9/10). La prova prende 8 mutanti su 21: non protegge vari punti della regola, compreso il punto discusso nel giro 5

Il programma oggi è giusto (vedi Confermati 1), quindi non c'è un risultato sbagliato. Però la prova non fermerebbe
un cambiamento sbagliato su questi punti. In più, il caso 3 dice di "leggere la regola in un solo modo" (oggi (b) =
a0, s2, s3), ma non lo fissa.

Mutanti (`/tmp/a2-rev6c/mutanti.py`, uscita in `/tmp/a2-rev6c/mutanti.out`): ogni mutante è una copia di
`verdetto.py` con una sola modifica. Su ogni mutante ho lanciato la prova vera. "Preso" vuol dire che la prova esce
con 1.

| Mutante | Punto della regola | Esito |
|---|---|---|
| M1 "meglio" con `>=` (campi che si toccano = meglio) | 3 | **scappa** |
| M2 "peggio" con `<=` | 3 | **scappa** |
| M3 a parità di minimo vince il massimo più basso | 4 | **scappa** |
| M4 a parità completa vince (b) | 4 | **scappa** |
| M5 servono tutte e due le divisioni di A2 | 5 | preso |
| M6 il caso leggero non conta | 5 | preso |
| M7 oggi (b) senza a0 (solo s2, s3) | 2 | **scappa** |
| M8 se passano tutte e due, si nomina sempre (a) | 5 | **scappa** |
| M9 il verdetto guarda solo k 96 | 6 | preso |
| M10 la divisione di oggi si sceglie col caso leggero | 4 | **scappa** |
| M11 pesante e leggero scambiati | 1 | preso |
| M12 margini arrotondati a 2 decimali | 1 | preso |
| M13 niente controllo delle righe doppie | ingresso | preso |
| M14 niente controllo leggero > pesante | ingresso | preso |
| M15 la divisione di oggi si sceglie prima col massimo | 4 | **scappa** |
| M16 la simulazione dà sempre 0 % | 7 | **scappa** |
| M17 nella simulazione oggi è sempre (a) | 7 | **scappa** |
| M18 la divisione di oggi si sceglie col minimo più basso | 4 | preso |
| M19 A2 può usare solo la divisione (a) | 5 | **scappa** |
| M20 niente controllo VCPL > 0 | ingresso | **scappa** |
| M21 ciclo sbagliato dell'1 % | 1 | **scappa** |

Prova per M7: nel caso 3 il mutante cambia il campo di oggi (b) da 1,0211-1,0933 a 1,0594-1,0933, e il giudizio di
A2 (b) pesante da "uguale" a "peggio". Le righe che la prova controlla però restano uguali (`k 96: divisione di oggi
(b)` e `VERDETTO: piano B`).

Correzioni proposte, tutte piccole:
- nel caso 3, controllare anche `A2 (b): pesante (1.019` e `-> uguale` (questo prende M7);
- un caso in cui i campi si toccano (M1, M2);
- un caso con lo stesso minimo e massimi diversi, e uno tutto uguale (M3, M4, M15);
- un caso in cui oggi (a) e (b) si ordinano in modo diverso tra pesante e leggero (M10);
- un caso in cui passa solo (b), e uno in cui passano tutte e due ma vince (b) (M8, M19);
- un controllo di un margine stampato contro il conto a mano già scritto nei commenti (M21);
- un ingresso con VCPL 0 (M20);
- un controllo del numero della simulazione su un caso fisso, per esempio il caso 4 deve dare circa 5 % (M16, M17).

Era già successo: c'è un appunto gstack su `prova_otto.sh`, dove un caso a mano con dati troppo semplici lasciava
scappare un mutante.

### R3 — BASSO. Alcuni ingressi sbagliati escono con 1 e un traceback, invece di un messaggio e 2

- File d'ingresso che non esiste: `FileNotFoundError`, uscita 1 (cattura QA 004). Lo fanno `verdetto.py` r. 55
  (`open(nome)`) e r. 46 (`open(dati)`).
- `obiettivo_hz 0` in `dati.txt`: `ZeroDivisionError`, uscita 1 (r. 49). Una riga `obiettivo_hz` senza valore dà
  `IndexError`.
- Il programma si ferma comunque con un'uscita diversa da 0, quindi nessuno usa un verdetto sbagliato. Ma il
  commento promette uscita 2. Correzione: un `try` intorno alle letture, e `ferma()` anche per un obiettivo non
  positivo.

### R4 — BASSO. Nella simulazione c'è un rumore in più di ±1 % che nessun commento descrive

- `verdetto.py` r. 134: `v = v * r.choice(rel) * r.uniform(0.99, 1.01)`. Né il punto 7 in cima né il commento di
  `per_caso` parlano del fattore `uniform(0.99, 1.01)`. Serve a non avere pareggi, ma va scritto. Il numero non
  cambia in modo da contare (vedi sotto).

## La simulazione "per caso": è giusta?

Sì, nella sostanza. Il programma pesca 11 compilazioni dalla stessa legge, con a0 in comune tra oggi (a) e (b)
(r. 139: `ob = [oa[0], una(), una()]`). Poi sceglie la divisione di oggi con il punto 4 e applica il punto 5 alle
due divisioni di A2. Questo è quello che dice la regola.

Quando le 11 compilazioni vengono dalla stessa legge continua, la probabilità dipende quasi solo dall'ordine dei
margini, non dalla legge. Per questo il numero viene circa uguale in tutti i modi che ho provato
(`/tmp/a2-rev6c/percaso.py`, 100.000 prove ciascuno; l'errore del Monte Carlo è circa 0,07 punti):

| Modo | "passa" per caso |
|---|---|
| A) legge uniforme qualsiasi, pesante e leggero nello stesso ordine (solo ordine) | 5,14 % |
| B) `per_caso` del programma, numeri del caso 4 della prova | 5,24 % |
| C) `per_caso` del programma, (a) e (b) diversi come nei prototipi del piano | 5,32 % |
| D) legge diversa per divisione ((a) da oggi (a), (b) da oggi (b)), stessi numeri di C | 5,03 % |
| E) legge unica, solo bootstrap delle 5 righe (senza moltiplicare per `rel`) | 5,07 % |
| F) legge per divisione, VCPL continuo dentro la divisione | 5,03 % |

- Il rumore "doppio" (il VCPL di una riga di oggi moltiplicato per un rapporto preso da un'altra riga) allarga la
  legge. Siccome conta l'ordine, la sposta di 0,2-0,3 punti al massimo (B e C contro D, E, F).
- Il piano dice "circa il 5 % per k": è giusto.
- La prova non controlla questo numero (mutanti M16 e M17, in R2).

## Aperti (non provati come errori)

- **Pareggi "veri" tra conti diversi:** due margini uguali in matematica, ma calcolati da ingressi diversi, in
  virgola mobile possono venire diversi di 1e-16. Il punto 4 confronta con `!=`. Non l'ho riprodotto, e con VCPL
  interi e t_x dalla matrice è difficile che capiti. Non è un rilievo.
- **Legge della simulazione con t_x molto diversi dentro (b):** con i numeri provati il valore resta circa 5 %. Con
  dati veri in cui pesante e leggero si ordinano in modo molto diverso, il numero può spostarsi. Lo si vede solo con
  i dati dei passi 4-5.
- **Il piano dice che "l'altra divisione, senza spostamento, 375 MHz, lr10" si stampano.** `verdetto.py` non lo fa,
  ma la tabella del piano (lavoro 5) dà questi numeri a `conto/otto.py`. Non è un errore di questo programma.
- **Nessun secondo modello esterno:** Codex non è installato e `claude -p` qui non è autenticato. La copertura
  esterna di gstack manca (vedi sotto).

## Come ho seguito la skill gstack `review`

- Ho aperto `gstack` con lo strumento Skill. Il router porta a `/review`. Ho letto e seguito
  `review/SKILL.md`, `sections/preamble.md`, `checklist.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md` e `sections/plan-completion.md`. Ho letto le liste dei
  10 specialisti, e per la QA `qa/sections/scope.md`, `exploratory.md` e `system-functional.md`.
- Ho lanciato `gstack-skill-start` per `review`. La skill proponeva l'aggiornamento di gstack e la domanda sulla
  telemetria. Non ho aggiornato e ho lasciato la telemetria spenta (era già `off`). Motivo: non posso chiedere a
  Mirco, e aggiornare cambia la macchina oltre a quello che ho creato io. Deciso da Claude, da rivedere.
- Step 1: base 9123e917 (genitore di 08f3436b).
  - `BASE_REFRESH`: non usato, perché ho fissato la base al commit.
  - `gstack-contributor-mode`: off.
  - `gstack-review-log --start review` e `--start edge-case-audit`: fatti.
  - `gstack-review-precision select --all-specialists`: `Dispatching 10 specialists: security, data-migration,
    api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
    (DIFF_LINES 297, multi-agent).
- Step 1.5: il piano è quello indicato da chi mi ha lanciato (PIANO-A2 sez. 3). Le voci del piano che riguardano il
  programma sono tutte fatte. Le stampe in più (375 MHz, lr10) toccano a `otto.py`: è il lavoro 5 del piano.
- Step 3.5 (scansione dei controlli):
  - `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Un appunto già salvato spiega perché: lo strumento
    non riconosce i nomi italiani delle prove. Quindi ho letto a mano: `prova_verdetto.sh` è un file nuovo con
    solo righe aggiunte, e nessun controllo è stato allentato;
  - Gate edits: none detected (0 listed, 0 read; lettura a mano: 1 file di prova nuovo, nessun allentamento);
  - termini vietati: nessuna lista nel repo; approval classes: non controllabili (nessun `origin/<base>`).
- Step 4, i due passi della checklist. È una PR di tipo "mixed" (Python, shell, markdown):
  - SQL, corse, LLM, shell injection, enum: non applicabili o puliti (`-I`, nessun `shell=True`);
  - Completeness Gaps: R2 e R3;
  - prima di dire "pulito" ho controllato i valori sentinella: è così che è uscito `nan` (R1).
- Step 4.5, gli specialisti: **lo strumento Agent qui non c'è** e `claude -p` risponde
  `Authentication error · Claude Code isn't signed in`. Per questo i 10 specialisti li ho applicati io, uno per
  uno:
  - testing → R2;
  - security e cross-cutting → R1 e R3;
  - maintainability → R4, più l'uso di un attributo della funzione (`per_caso.ciclo`) come stato globale, che è un
    consiglio e non un difetto;
  - simplification → nessun rilievo che tolga almeno 5 righe;
  - performance → nessun rilievo (la simulazione prende circa 10 s a k);
  - data-migration, api-contract, design, state-machines → non applicabili (niente database, API, interfaccia o
    macchina a stati; `SCOPE_STATE_MACHINE=false`).
  Per questo il record gstack ha `completed:false`: gli specialisti non sono stati lanciati come agenti separati.
- Step 4.7, QA esplorativa: 4 catture con `gstack-qa-evidence`, entro i 5 minuti (`/tmp/a2-rev6c/qa`, catture
  001-004 e `annotations.json`). Le prove più grandi (mutanti, prova differenziale, simulazione) sono script in
  `/tmp/a2-rev6c`.
- Step 4.8, revisione dei casi limite:
  - fatta in linea, perché manca Agent per farla come sotto-agente;
  - `CODEX_MODE: not_installed`, quindi il revisore esterno della skill non c'è (outside_status `unavailable`);
  - R1 è passato da `gstack-review-precision gate`, che lo tiene `CRITICAL, blocking: yes`.
- Step 5: sono un revisore e non correggo niente (fuori da `/tmp` scrivo solo questo file). Tutti i rilievi restano
  `open`.
- Step 5.8: record salvati con `gstack-review-log`: `review` issues_found, completed false; `edge-case-audit`
  in-host, outside unavailable.
- Ai punti di approvazione ho scelto la raccomandazione: domanda sulle learnings tra progetti non fatta, domanda
  sugli ASK di Fix-First non fatta, perché sono un revisore. Deciso da Claude, da rivedere.

Pre-Landing Review: 4 issues (1 critical, 3 informational) — INCOMPLETE per gstack (specialisti senza agenti
separati, nessun secondo modello).

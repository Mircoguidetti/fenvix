# Review gstack, seconda passata, giro 14: correzioni del giro 13 (`git diff 35cd43c 354efff`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `354efff`. `36-review-seconda-passata-giro13.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato.
Skill: gstack `review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non
c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze
separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub e
`calcoli/github_codice.py` non usati. Python 3.13.18, `awk` = mawk (`readlink -f` → `/usr/bin/mawk`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi lanciati da `lab/rtl-fpga/mercato`, o da copie in cartelle fatte con `mktemp -d` sotto `/tmp`;
  mutanti solo nelle copie):**
  - il diff cambia una sola riga di codice (r. 42 della prova, caso fisso) e l'uscita salvata; `confronta_github.py` e
    `confronta_github.awk` sono uguali a quelli di `35cd43c` (`git show ... | diff`: nessuna differenza);
  - `python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"`: codice 0, "casi 400, fermati tutti e due (fuori
    formato) 55 , diversi 0", **uguale (`cmp`)** a `ricontrollo/uscita_prova_confronta_github.txt`;
  - **la sequenza a caso è la stessa di prima.** Ho fatto girare la prova di `35cd43c` e quella di oggi con
    `subprocess.run` intercettato, salvando per ogni caso i byte di `v.csv` e `n.csv` e gli esiti dei due programmi.
    Su 400 casi, l'unico file diverso è `n.csv` del caso 1: quello di oggi comincia con tutti i byte di quello di prima
    e aggiunge solo `Caf\xe9;o;v;5;o/p:x\n` (byte 0xE9 da solo). Negli altri 399 casi file ed esiti sono identici (tolta
    la cartella temporanea dai messaggi). Caso 1: prima .py 0 e awk 0 con numeri; ora .py 2 e awk 2, "n.csv riga 3:
    carattere non ASCII stampabile". Fermati: 54 prima, 55 ora;
  - i due mutanti (copia di `confronta_github.py` con le r. 17-18 cambiate in `open(p, encoding='utf-8', newline='')` /
    `open(p, encoding='utf-8')` e poi `dati = h.read().encode('utf-8')`):

    ```
    prova di oggi (354efff):
      veri:                 fermati 55, diversi 0
      con newline='':       fermati 53, diversi 2   (casi 1 e 157: .py codice 1 UnicodeDecodeError 0xe9, awk codice 2)
      senza newline='':     fermati 51, diversi 4   (casi 1, 157: come sopra; 199, 255: .py codice 0, awk codice 2
                                                     "carattere non ASCII stampabile", cioè la riga con \r)
    prova di 35cd43c:
      veri:                 fermati 54, diversi 0
      con newline='':       diversi 1 (caso 157)
      senza newline='':     diversi 3 (casi 157, 199, 255)
    ```

    I numeri scritti nel registro r. 360-361 (55 e 0; 2 diversi, casi 1 e 157; 4 diversi, casi 1, 157, 199, 255) sono
    **giusti**;
  - le 4 uscite vere (`.py` e awk su `dati/github-codice.csv` contro `ricontrollo/github-codice-19-12.csv` e su
    `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`): codice 0 tutte e 4, **uguali (`cmp`)**
    a `uscita_confronta_github.txt`, `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2.txt`,
    `uscita_confronta_github_2_awk.txt`;
  - da dove veniva il "3 diversi" scritto nel giro 12 (vedi B1): ho rifatto la correzione proposta dal 35 (prova di
    `f58bf28` con `'Caf\udce9;o;v;5;o/p:x'` **aggiunta in fondo** alla lista, file scritti con
    `encoding='utf-8', errors='surrogateescape'`): veri "fermati 48, diversi 0"; mutante **con** `newline=''`
    "fermati 45, **diversi 3**" (casi 10, 220, 374); mutante senza `newline=''` "diversi 6". Sono proprio i numeri del 35
    (r. 91-92: "fermati 48", "mutante m3 diversi 3");
  - nel repo a `e32a911` (quando fu scritto il "3") nessun file parla di un mutante senza `newline=''`
    (`git grep "newline=''" e32a911 -- docs lab`: solo 34 r. 100, 35 r. 75 e due file di altri lavori); il primo a
    misurarlo è il 36;
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 36 che dice "senza chiavi o token").
- **NON verificato:**
  - "Revisore esterno: PULITO (0/0/0/1)" del giro 13 e "uguale nei due": il rapporto del revisore esterno del giro 13
    non è nel repo. Non è un errore provato;
  - il revisore esterno del giro 12 (non nel repo) potrebbe aver misurato anche lui un 3: non lo so. Il rilievo B1 si
    basa sul 35, che è la fonte scritta del numero.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** La correzione del codice è giusta e provata: il caso fisso mette il
byte 0xE9 vero nel file nuovo del caso 1, non tocca la sequenza a caso (399 casi identici byte per byte, il caso 1
cambia solo per la riga aggiunta), l'uscita salvata "55 fermati, 0 diversi" è giusta, e i numeri dei due mutanti scritti
nel registro (2 e 4, con i casi) sono giusti. Resta un basso nel testo: le due frasi cambiate del registro dicono che il
vecchio "3 diversi" era di un altro mutante, ma era dello stesso mutante su un'altra prova.

## Rilievi (con prova)

### B1 — BASSO — `revisore-esterno.md` r. 349-350 e r. 358-359: il vecchio "3 diversi" non era "di un altro mutante"

Cosa dicono:
- r. 349-350 (giro 12): "il "3 diversi" scritto qui prima era misurato su un altro mutante, vedi giro 13";
- r. 358-359 (giro 13): "il 3 era di un mutante senza `newline=''`, preso anche dal `\r`".

Il 3 viene dal 35 (r. 91-92), che lo misurò con **lo stesso mutante** (m3, `open(p, encoding='utf-8', newline='')`)
sulla **correzione che proponeva** (riga 0xE9 aggiunta alla lista, lista di 19, sequenza a caso diversa, 48 fermati),
non sulla prova poi applicata (riga sostituita, lista di 18, 54 fermati).

Prova (copie in una cartella `mktemp`):

```
prova di f58bf28 + 'Caf\udce9;o;v;5;o/p:x' in fondo alla lista + errors='surrogateescape':
  veri:               casi 400, fermati tutti e due (fuori formato) 48 , diversi 0
  con newline='':     DIVERSO caso 10 / 220 / 374 (.py codice 1 UnicodeDecodeError, awk codice 2)
                      casi 400, fermati tutti e due (fuori formato) 45 , diversi 3
  senza newline='':   casi 400, fermati tutti e due (fuori formato) 42 , diversi 6
```

È vero che il mutante senza `newline=''` dà 3 sulla prova di `e32a911`/`35cd43c` (casi 157, 199, 255: rifatto), ma
quel numero è stato misurato per la prima volta nel 36, dopo che il "3" era già nel registro; a `e32a911` nessun file
del repo parla di quel mutante.

Perché basso: nessun numero dei dati veri cambia, i numeri misurati oggi (55/0, 2, 4) sono giusti e la conclusione (la
prova ora prende il mutante, anche con un caso fisso) è vera. Ma il registro racconta male da dove veniva un numero.

Correzione: r. 349-350 → "il "3 diversi" scritto qui prima era dello stesso mutante sulla correzione proposta dal 35
(riga aggiunta alla lista, 48 fermati), non sulla prova applicata, vedi giro 13"; r. 358-359 → "il 3 era dello stesso
mutante sulla correzione proposta dal 35 (riga aggiunta alla lista: 48 fermati, casi 10, 220, 374); sulla prova
applicata un 3 lo dà solo il mutante senza `newline=''` (157, 199, 255, gli ultimi due per il `\r`)".

### Note senza voto (nessuna cambia un numero)
1. Il caso 1 prima confrontava i numeri dei due programmi; ora si ferma. I casi con numeri confrontati passano da 346
   a 345 su 400: perdita trascurabile, e il caso fisso è proprio quello che mancava.
2. Il commento in testa alla prova (r. 1-3) elenca i casi speciali ma non il caso fisso; il commento è sulla riga
   stessa (r. 42), quindi si capisce lo stesso.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review --model claude`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 415-1797700531-d0f85fe8`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`, `TELEMETRY: off`. Aggiornamento e
  domanda sulla telemetria: **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 35cd43c`, fine `354efff`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --diff-base 35cd43c
  --all-specialists --markers`: `REVIEW_MODE: multi-agent`, 154 righe, "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting". `gstack-gate-diff 35cd43c`: `listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: nessuna
  lista. `gstack-approval-classes`: non controllabile (`APPROVAL_SOURCE_UNAVAILABLE`, base non su origin).
  `gstack-specialist-stats`: nessuno specialista escluso.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `354efff` e dal B1 del 36. Scope Check: **CLEAN**
  (prova, uscita, registro, rapporto 36). B1 del 36 chiuso nei numeri; spiegazione del vecchio 3 sbagliata (B1 qui).
- Step 2: checklist letta; `PR type: mixed` (docs + Python). Pass 1: SQL, race, LLM, enum: non applicabili; Shell
  Injection: niente di nuovo (`subprocess.run` con lista); Gate Integrity: nessun gate allentato (la prova è più
  severa: un caso fermato in più). Pass 2: Completeness Gaps (nota 1), Type Coercion at Boundaries (codifica: byte
  scritti letti dal log, 0xE9 da solo).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): 10 specialisti **non lanciati come istanze separate** (manca lo strumento Agent). Applicati da
  me: testing (prova rifatta; sequenza a caso confrontata caso per caso con `35cd43c`; 2 mutanti su 3 prove: oggi,
  `35cd43c`, correzione proposta dal 35), cross-cutting (frasi del registro contro 35, 36 e `git grep` a `e32a911`:
  B1), data-migration (byte dei file della prova), api-contract (uscite salvate uguali, codici 0/2), maintainability
  (nota 2), security (nessun segreto), performance, simplification, design, state-machines: niente da segnalare.
- Step 4.7 (QA, superficie "functional"): prova; 4 uscite vere; 2 mutanti × 3 prove; confronto byte per byte delle
  coppie di file su 400 casi.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: codifica (surrogateescape → 0xE9), a capo (`\r` con e senza `newline=''`), stato di `random` (nessuna
  chiamata nuova prima o dopo la riga fissa: provato dai 399 casi identici), caso 1 non "stesso file" (1 % 41 ≠ 0) e
  file vecchio buono (il nuovo viene letto). Rilievi: nessuno oltre B1.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo.
- Step 5.8: registrato nel log di gstack con `completed:false` (specialisti e edge-case audit non indipendenti).

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md:349 — "il 3 diversi ... era misurato su un altro mutante" (anche r. 358-359): era lo stesso mutante (newline='') sulla correzione proposta dal 35 (48 fermati, diversi 3: rifatto), non un mutante senza newline=''
Gate edits: none detected (listed=0, eligible=0; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16)

# A2, giro 11c: revisione delle correzioni del giro 10 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 7d90dfd9 52290c56 -- lab/rtl-fpga/fase3a/a2/
lab/rtl-fpga/fase3a/conto/` (4 file, +54 −20: `prova_misura.py`, `otto.py`, `otto.awk`, `prova_otto.sh`).
Rilievi di partenza: `gstack/10b-revisore-esterno.md` (B1-B6) e `gstack/10c-review-correzioni.md` (B1-B3).
Di `10-correzioni-giro9.md` e `11-correzioni-giro10.md` ho letto solo le righe "il resto" (r. 25 e r. 26).
Nel repo ho cambiato solo questo file. I temporanei sono in `/tmp/a2-rev11c/`: copia di `lab/rtl-fpga` e
`docs/rtl-fpga` al commit 52290c56 in `base/` (`git archive`), mutanti in `script/mutanti.py`, casi a mano in `casi/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, sulla copia in `/tmp/a2-rev11c/base/`):**
  - `python3 -I a2/prova_misura.py` → `PROVA MISURA: OK`, 5,1 s; `bash conto/prova_otto.sh` → `PROVA OTTO: OK`, 9,5 s;
  - 13 mutanti di `otto.py`/`otto.awk` contro `prova_otto.sh`: 10 presi, 3 sfuggono (tabella in sez. 3);
  - `prova_misura.py` con le misure che falliscono (tolto `docs/rtl-fpga/contratti/isa.csv` da una copia) e con una
    rottura a metà (mutante: `carica` alza `KeyError` invece di `ErroreMisura`): nei due casi esce con 1, stampa
    `PROVA MISURA: FALLITA`, nessuna traccia della prova, e le cartelle `/tmp/tmp*` sono 43 prima e 43 dopo;
  - `otto.py --matrice --vcpl-da` contro `otto.awk -v matrice= -v vcpl_da=` sul caso di `prova_otto.sh`, con tutte le
    righe (non solo le due che la prova guarda): `diff` vuoto, 12 righe `VCPL di altro.txt` in tutti e due;
    conto a mano: 250 × (35,958 − 6,4757) / 5000 = 1,474 e 250 × (35,958 − 3,0342) / 5000 = 1,646 → `1.47-1.65` ✓;
    a 375 MHz 2,21-2,47 ✓;
  - ingressi sbagliati nuovi per `--vcpl-da` (cartella, file binario, `coppie_da_2 x`, `coppie_da_3` due volte e niente
    `coppie_da_7`): tabella in sez. 2;
  - il motivo scritto per i rilievi non corretti: `misura.py` r. 242 scrive ogni `coppie_da_<o>` una volta con
    `str()` di interi (`compila_fpga.py` r. 282: `coppie[(o, p)] += 1`), r. 229-231 `vcpl` e `vcpl_senza_sposta` una
    volta, r. 245 `f'{a} {b}\n'`; `righe.py` r. 46-47 si ferma se `otto.py` non esce con 0; `righe.py` non usa
    `--vcpl-da` (grep);
  - nessun altro programma o documento legge la scritta vecchia `VCPL dell'altra` (grep in `lab/rtl-fpga` e
    `docs/rtl-fpga`, tolte le revisioni in `gstack/`).
- **NON verificato:**
  - `misura.py`, `corse.sh` e `mutanti_verdetto.py` sul 64 core (vietato dal compito); non ho toccato `/tmp/a2/`,
    `/tmp/a2-mut7/`, `/tmp/a2-m11/` né `risultati/a2-misura/`;
  - gli aperti dei giri 9 e 10 che il diff non tocca (sez. 4): restano aperti;
  - le altre righe di `gstack/10-correzioni-giro9.md` e `11-correzioni-giro10.md` (per consegna).

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 (B1 nuovo: buchi della prova; B2: python e awk ancora diversi su `--vcpl-da` mal fatti, il motivo scritto regge) |

## 1. I rilievi del giro 10 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 10b B1: `otto.py` con un file `--matrice`/`--vcpl-da` che non c'è esce con 1 e una traccia | **sì** | `otto.py` r. 114-118: `except (OSError, UnicodeDecodeError)` → `MANCA: non si legge il file ...` e 2. `prova_otto.sh` r. 140 (`nonce` per `--vcpl-da`) e r. 145-146 (`--matrice`) nei due modi. Mutanti P1 (niente `try`) e P4 (esce con 1) presi. A mano: anche una cartella e un file binario danno 2 |
| 10b B2: il messaggio di awk nomina la matrice quando sbaglia `vcpl_da` | **sì** | `otto.awk` r. 50: un controllo suo con `" vcpl_da`, prima di quello della matrice (r. 51). `prova_otto.sh` r. 143 guarda che il messaggio nomini il file. Mutante A5 (messaggio con la matrice) preso |
| 10b B3: `vcpl_da` senza righe `coppie_da_` ferma python e non awk | **sì** | `otto.awk` r. 47 e 50: `na != 8` → 2. `prova_otto.sh` caso `senzac`. Mutante A4 (tolto `na != 8`) preso. Restano parenti vicini: vedi B2 |
| 10b B4: il mutante O7 (awk non azzera `mv1`/`mv2`) passa la prova | **sì** | casi `senza1` e `senza2` di `prova_otto.sh` r. 137-143. Mutanti A1 (non azzera niente), A2 (solo `mv1`), A3 (solo `mv2`) tutti presi |
| 10b B5: le uscite non dicono da quale file viene il VCPL | **sì** | `otto.py` r. 160 `os.path.basename` e r. 240; `otto.awk` r. 86-87 `sub(/.*\//, "", bda)`. Uscita: `byte di questa compilazione, VCPL di altro.txt, ...` in python e awk, 12 righe ciascuno, `diff` vuoto. Mutanti P2 (`True`), P3 e A7 (percorso intero) presi. Si nomina solo il nome del file, non la cartella: in `risultati/a2-misura/` i nomi sono già diversi fra loro |
| 10b B6 = 10c B1: `prova_misura.py` si rompe se una misura fallisce, e lascia la cartella | **sì** | r. 36-45: `try/except Exception` intorno a `corpo()`, `finally` che cancella le cartelle in `TEMP`; r. 131-133: (b) solo se `div-A2-s2.pkl` c'è. Provato: senza `isa.csv` → 4 `ERRATO: misura ...`, `ERRATO: (b): la divisione salvata di A2 s2 non c'è`, `PROVA MISURA: FALLITA`, uscita 1; con `carica` che alza `KeyError` → `ERRATO: la prova si è rotta: KeyError: ...`, `FALLITA`, uscita 1. `/tmp/tmp*` 43 → 43 tutte e due le volte |
| 10c B2: il mutante M13 (awk non azzera `mv2`) passa la prova | **sì** | caso `senza2`; mutante A2 (= M13) preso |
| 10c B3: sei ingressi sbagliati con risposte diverse in python e awk | **3 chiusi, 3 con motivo che regge** | chiusi: file `--matrice` e `--vcpl-da` che non c'è (python ora 2) e `--vcpl-da` con solo le righe `vcpl` (awk ora 2). Non corretti: `coppie_da_3` due volte, `vcpl 04000`, cifra araba. Motivo (`11-correzioni-giro10.md` r. 26): `misura.py` scrive ogni riga una volta, interi ASCII senza zeri davanti; `righe.py` si ferma su ogni uscita diversa da 0. **Regge**: `misura.py` r. 229-245 e `compila_fpga.py` r. 282, letti (sez. in cima). Per due dei tre python dà comunque il numero giusto (`int('04000')` = 4000, `int('٣')` = 3); solo la riga doppia prende l'ultima, e `misura.py` non la scrive mai |

## 2. Rilievi nuovi

### B1 — BASSO. Tre mutanti dei controlli nuovi passano `prova_otto.sh`

Comando: `python3 -I /tmp/a2-rev11c/script/mutanti.py` (copia nuova per ogni mutante, poi `prova_otto.sh`).

| Mutante | Esito |
| --- | --- |
| A6 `otto.awk` r. 50: `na != 8` → `na < 1` | sfugge (`PROVA OTTO: OK`, uscita 0) |
| A8 `otto.awk` r. 47: conta `coppie_da_` senza `nc == 9` | sfugge |
| P5 `otto.py` r. 116: `except (OSError, UnicodeDecodeError)` → `except FileNotFoundError` | sfugge |

- Effetto: con A6 un file `vcpl_da` con 1-7 righe `coppie_da_` passerebbe in awk; con P5 una cartella o un file
  binario darebbe di nuovo 1 e una traccia in python. Il codice di oggi è giusto (provato: cartella e binario danno 2
  nei due modi). Solo buchi della prova, sui numeri veri nessun effetto.
- Correzione possibile: in `prova_otto.sh` un `vcpl_da` con 7 righe `coppie_da_` (deve dare 2 in awk) e
  `--vcpl-da $T` (una cartella, deve dare 2 in python).

### B2 — BASSO (parente del 10c B3). Su `--vcpl-da` awk controlla solo quante righe `coppie_da_` ci sono, python le controlla tutte

Comandi in `/tmp/a2-rev11c/casi/`, codice di 52290c56, matrice `mat.txt` di `prova_otto.sh`:

| File `--vcpl-da` | python | awk |
| --- | --- | --- |
| `coppie_da_2 x ...` (numero non valido) | 2, `MANCA: coppie_da_2 con un numero non valido (x)` | 0, va avanti |
| `coppie_da_3` due volte, niente `coppie_da_7` | 2, `MANCA: coppie_da_7 (8 numeri)` | 0, va avanti (`na` = 8) |
| una cartella | 2 | 2 |
| un file binario | 2 | 2 |

- Effetto: nessuno sui numeri. Da `vcpl_da` awk prende solo i due VCPL, e quelli li controlla
  (`/^[1-9][0-9]*$/`). Le righe `coppie_da_` di `vcpl_da` servono solo a dire "è un'uscita di `misura.py`".
- Il motivo scritto per il 10c B3 copre questi ingressi: `misura.py` scrive ogni `coppie_da_<o>` una volta, con
  interi ASCII. **Regge**: si corregge solo se si vuole che i due modi fermino gli stessi file.

## 3. Confermati (provati giusti)

1. Le due prove passano sul codice del commit (vedi in cima).
2. Mutanti (`/tmp/a2-rev11c/script/mutanti.py`):

| # | Mutante | Esito |
| --- | --- | --- |
| A1 | awk: non azzera `mv1`/`mv2` prima di `vcpl_da` | preso (`senza1`, `senza2`) |
| A2 | awk: azzera solo `mv1` (= 10c M13) | preso (`senza2`) |
| A3 | awk: azzera solo `mv2` | preso (`senza1`) |
| A4 | awk: tolto `na != 8` | preso (`senzac`) |
| A5 | awk: il messaggio nomina la matrice | preso |
| A6 | awk: `na < 1` | sfugge (B1) |
| A7 | awk: etichetta con il percorso intero | preso |
| A8 | awk: niente `nc == 9` | sfugge (B1) |
| P1 | python: niente `try` su `open` | preso |
| P2 | python: `da_altro = True` | preso |
| P3 | python: etichetta con il percorso intero | preso |
| P4 | python: file illeggibile esce con 1 | preso |
| P5 | python: solo `FileNotFoundError` | sfugge (B1) |

3. Con `--vcpl-da` python e awk danno le stesse righe (tutte, non solo le due della prova): `diff` vuoto.
4. `prova_misura.py`: `except Exception` non prende `SystemExit`, ma nessuna funzione chiamata da `corpo()` chiama
   `sys.exit` (`grep`: `misura.py` lo fa solo in `main`, r. 154-215; `fnx.py` mai; `prova_impacchetta.py` solo nel suo
   `main`, r. 222). Le prove (b) e "altro FNX-IR" girano anche quando le misure prima falliscono e scrivono il loro
   `ERRATO` o passano per il motivo giusto (`div-oggi.pkl` scritto prima del fallimento → `altro FNX-IR`, uscita 2).
5. Sicurezza: nessun `shell=True` né `eval` nel diff; nessun segreto (diff letto tutto).

## 4. Aperti (non toccati dal diff)

- 10b aperto 1: A2 (a) con i registri nuovi rinominati, dall'inizio alla fine. Lo decide un caso a mano in cui i
  contatori di ogni registro nuovo stanno in una FPGA sola, con `coppie_da_*` di `A2 a a1` uguali a quelle di `a0`.
- 10b aperto 2: `anticipa/<n>_` farebbe `ValueError` (uscita 1) in `fissa_per`. Lo decide un caso a mano con un
  registro del chip che si chiama `anticipa/<id>`.
- 10c/09b aperti (seme di (b), `div-oggi.pkl` riscritto, `uguali.py` sul 64 core, `a2-mutanti-verdetto.txt`): fuori dal
  diff; li decidono il confronto di `km1`/`coppie_da_` fra `A2-k96-b-s1/s2/s3`, `uguali.py --solo-struttura` a serie
  finita e `mutanti_verdetto.py` intero.

## Come ha girato la skill gstack

- Strumento Skill `gstack`: il router porta a `/review`. Ho letto `review/SKILL.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/plan-completion.md` (inizio) e `checklist.md`.
- `gstack-skill-start` proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0). Non ho aggiornato e la telemetria resta
  `off`: è un cambio alla macchina (CLAUDE.md, Autorizzazione punto 4). Deciso da Claude, da rivedere.
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists:
  security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting`. Il selettore conta 720 righe perché parte da 7d90dfd9 e include i file non
  tracciati di `risultati/a2-misura/` e i `gstack/`; il diff da rivedere è di 74 righe.
- **In questa istanza non c'è lo strumento Agent**: nessuno specialista è partito come agente; ho applicato io le liste,
  in linea: testing → B1 e mutanti; api-contract (codici d'uscita, messaggi) → sez. 1 e B2; security → confermato 5;
  casi limite (4.8, rubrica "defensive-security and chaos engineer") → cartella, binario, `SystemExit`, rotture a metà
  di `prova_misura.py`; data-migration, performance, design, state-machines, maintainability, simplification,
  cross-cutting → niente da dire su questo diff.
- Voce esterna: `CODEX_MODE: not_installed`. Per CLAUDE.md il revisore esterno lo lancia chi mi ha dato il compito.
- Gate scan: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`: lo strumento non riconosce i `prova_*` come
  prove. Gate edits: none (nessun file riconosciuto; le prove le ho lette io, sez. 1-3: le modifiche a
  `prova_otto.sh` aggiungono controlli e cambiano l'etichetta attesa insieme al codice, non allentano niente).
- Precision gate: non lanciato, non ci sono CRITICAL. Fix-First: nessuna correzione, come chiesto. Ai punti di
  approvazione ho scelto la raccomandazione: deciso da Claude, da rivedere.

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. Gate edits: none (nessun file riconosciuto). Per le
regole della skill è INCOMPLETE: mancano gli specialisti come agenti e la voce esterna. Con la scala del progetto:
0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO, cioè **PULITO**.

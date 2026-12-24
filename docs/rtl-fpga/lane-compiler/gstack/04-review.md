Esito: PULITO. 0 / 0 / 1 / 6

# gstack review completa, giro 2 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti. Il medio va corretto prima di dire che P4 passa.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Prove mie in `/tmp/rv2a/`. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alla domanda.** Non ho trovato nessun modo di far scrivere un programma che calcola una cosa diversa dal chip, né di far dire "giusto" ai due controlli insieme su un programma con valori sbagliati.
I rilievi riguardano le prove P1 e P4, due frasi di `RISULTATI.md` e la pulizia.

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **Letti:** tutto il codice nuovo, piano, bozza dei risultati, rapporti `03` e `03b`, CORSIA-v4, il grafo della fase 2 (`calendario.pianifica`), `tempi.py`, le parti di `calendario_corsia.py` e `scambio.py` che servono. Di ISA-v4 solo le righe su lotti e scadenze.
- **`tests.py`:** 31 su 31. **P2:** 120 circuiti da 900.000, 0 falliti, 138 programmi eseguiti. **P3:** 60 circuiti da 910.000, 1.455 guasti, 0 accettati e sbagliati. Con così pochi circuiti un tipo di errore non esce mai, quindi il comando dice "non passa": è giusto così.
- **Circuiti a caso di un altro generatore** (`fuzz.py` del revisore esterno, semi 10.000-10.254): 280 programmi, 0 errori.
- **Programmi rovinati da me** (`spoil_new.py`: un numero del documento, un bit di una parola, un campo): 127 programmi, 4.926 guasti, 873 accettati. 867 eseguiti: **0 sbagliati**. Gli altri 6 hanno solo `F` = 2, che il compilatore non scrive mai.
- **I due chip ricompilati con il codice di adesso** (`recompile.py`; Rocket solo con il seme 3, quello che vince): gli stessi tre file, byte per byte, di `/tmp/work`. Quindi le uscite di P7 riguardano il programma di oggi.
- **PicoRV32, codice di adesso:** `run` per 1.500 cicli, `mid` (P6) e `words` (P8): passano.
- **`equal_changes.txt`:** le 26 voci di `schedule.cpp` provate su 300 grafi a caso, poi una alla volta sul codice. Le altre: 3 provate, le altre lette.
- **`sources.py check`:** 70 file uguali. HEAD è 3e218e8e e fuori dalle due cartelle nuove non è cambiato niente.

## Cosa NON ho verificato
- **P7 intero e P8 sul Rocket:** ho letto le uscite in `/tmp`, non li ho rifatti. Le uscite di P7 sono delle 22:46 e 22:51, `fast_run.py` è delle 22:59: P7 va rifatto, o va scritto che cosa è cambiato in quel file.
- **P4:** la corsa è ancora in corso (1.023 cambi fatti quando ho guardato, 23 sfuggiti, tutti in `schedule.cpp`). `risultati/` è vuota: i numeri fra @ non li ho giudicati.
- Più di una FPGA, lr10, sintesi, circuito vero: fuori da questo passo.
- Il passaggio FNX-IR → FNX-W lo guardano solo i confronti con l'interprete (la bozza lo dice).

## Rilievi del giro 1, uno per uno
| Rilievo | Stato |
| --- | --- |
| `03` 1, `03b` M2: P4 con risultati vecchi o ambiente rotto | **Risolto.** Con `CXX=/bin/false` esce 1: "the copy without changes does not pass" (MISURATO). L'impronta copre `.py` e `.cpp` della cartella (LETTO, r. 151-158 e 195), non i file delle altre cartelle: per quelli c'è `sources.py check` |
| `03` 2: operatori mai cambiati | **A metà.** Fatto in Python e per `!`; in C++ no: rilievo 2 |
| `03` 3: P1 e P5 con `--chip` | **Risolto** (LETTO): `CHIP_NEEDS`, e la riga "the fault could not be tried on this chip" |
| `03` 4: memoria in un core senza memoria | **Risolto**, con un test |
| `03` 5, `03b` B1: file `.tmp`, cartella, UTF-8 | **Risolto.** Limite di 1 KB per file: uscita 1 e nessun file (MISURATO) |
| `03` 6: toro troppo grande | **Risolto.** `46x45` rifiutato subito (MISURATO) |
| `03` 7, `03b` B3: file mancanti in `sources.txt` | **A metà.** `isa.csv` e `banco_pico.py` ci sono; ne manca un altro: rilievo 6 |
| `03` 8: librerie in `/tmp` | **A metà.** I permessi sono a posto, con un test; la cartella cresce ancora: rilievo 7 |
| `03b` M1: ingresso che è anche uscita | **Risolto.** La stessa prova: 200 chip su 200 (erano 187), più un test nuovo (MISURATO) |
| `03b` B2: file vecchi con un'opzione sbagliata | **Risolto** nel testo: uscita 2 = niente toccato |
| `03b` B4: che cosa promette `verify_program` | **Risolto** nel testo del file e nel piano, P3 |
| `03b` B5: messaggio con opzioni che non esistono | **Risolto** (MISURATO con `dead.fnx`) |

## Rilievi nuovi

### 1. MEDIO. Due motivi di `equal_changes.txt` sono falsi: P4 chiamerebbe "uguali" due cambi che non lo sono (MISURATO)
- **Primo:** `equal_changes.txt` r. 22-23, `ready_at(n, 0)` → `ready_at(n, 1)`. Il motivo dice che un nodo con predecessori non è mai pronto prima del ciclo 1, perché chi viene prima sta nello stesso core. Non è vero: chi legge la copia di uno stato e il `SEND` che la aggiorna stanno in due core diversi, con contributo 0 (`fase2/compilatore/calendario.py`, `collega(r, s, 0)`).
  - **Prova** (`craft.py 3`): un chip con 5 registri e una memoria, su 2 × 2. Con il cambio, tre nodi partono in cicli diversi (3, 3, 4 diventano 4, 4, 3). P1 su quel chip: l'originale è uguale al riferimento, il cambio dà `DIFFERENT: cycles`.
  - 300 grafi a caso più 3.146 con molte copie non lo trovano: per questo sembrava uguale.
- **Secondo:** la voce di `search.py`, `self.chains = Chains(W)`, "the same chains". È vero per il compilatore, falso per P5, che passa apposta catene guaste.
  - **Prova:** con il cambio, `proofs.py p5 --count 40` dice "never happened: ['faults seen']" ed esce 1; senza, passa con 12 guasti visti. `quick()` non lo vede perché non guarda se il guasto di P5 è successo.
- **Effetto:** nessun programma sbagliato (sul chip di prova il VCPL è lo stesso, 63). Ma P4 direbbe "tutti visti o uguali" e non sarebbe vero.
- **Correzione:** togliere le due voci; aggiungere a `tests.py` il chip di `craft.py` con `compare_schedule`; in `quick()` pretendere `seen['faults seen'] > 0`.
- **Solo testo, i cambi sono davvero uguali:** r. 32-34, con `s <= SLOTS` si guarda anche il nono bit, che vale 0, non 1; r. 10-12, `- 2` sposta gli arrivi un ciclo prima, non dopo. Le voci `SHOWN = 7` e `np.zeros(3...)` sono viste dai test (MISURATO): da togliere.

### 2. BASSO. P4 dice "ogni operatore, condizione e chiamata, in Python e in C++", ma in C++ 47 punti non li tocca (MISURATO)
- **Dove:** `mutations.py` r. 3-4 e r. 90; piano §4, P4.
- **Prova** (`count.py`, `cppgap.py`): in `schedule.cpp` mai cambiati 14 `*`, 4 `&`, 21 chiamate e 8 condizioni. Li ho cambiati a mano: li vedono i test piccoli e P1, tranne uno che è uguale davvero (`fill(history...)`, già a zero).
- In Python restano fuori 3 condizioni dentro le liste. Una sfugge: `emit_v5.py` r. 92, senza `if graph.is_xrcv(z)`, passa tutti i test e 40 semi di P2. I valori restano giusti, ma la scadenza degli ingressi non è più "al primo `XRCV`" (piano, §3 punto 8).
- **Correzione:** aggiungere questi casi, o scrivere nel testo che cosa non si cambia; un test che controlli la scadenza.

### 3. BASSO. P1 non confronta la catena critica con il riferimento (MISURATO)
- **Dove:** `proofs.py` r. 101-107: storia, cicli, posti, porte e banchi, non `mine.chain`. È la lista che decide quali istruzioni vanno nella corsia.
- **Prova** (`chain.py`): `schedule.cpp` r. 207, `e = 0` → `e = 1`. La catena è sbagliata in 36 grafi e `compare_schedule` li accetta tutti e 36. È uno dei 23 cambi sfuggiti nella corsa di adesso.
- **Dei 23 sfuggiti, almeno 3 non sono uguali** (`escaped.py`, 700 grafi): r. 172 (`|=`, la regola di un `XSEND` per ciclo), r. 207 e r. 210. Servono test, non voci in `equal_changes.txt`. Per gli altri 20 non ho trovato differenze: non è una prova che siano uguali.
- **Correzione:** `same('critical chain', mine.chain, ...)` con `calendario_corsia.catena_critica` sul grafo del riferimento. Provata (`chainfix.py`): il codice originale è uguale su 88 grafi su 88, il guasto si vede in 36.

### 4. BASSO. `RISULTATI.md` §1: sul Rocket "senza corsia 1.272" non è il numero di `--no-lane` (MISURATO)
- **Prova** (`fair.py` e `/tmp/work/rocket/program.report.json`): con gli stessi semi, senza corsia vengono 1.238, 1.226 e 1.272, e stanno tutti nei registri. `--no-lane` sceglie il più corto, **1.226**. La tabella prende il seme 3, quello che vince **con** la corsia.
- La bozza dice "gli stessi core", quindi non è falsa. Ma README e piano (§3 punto 8) chiamano `--no-lane` il confronto giusto, e così la corsia sembra un po' migliore: 2,33 volte invece di 2,25. Sul PicoRV32 non cambia (708).
- **Correzione:** scrivere 1.226, o tutti e due i numeri con il motivo.

### 5. BASSO. `RISULTATI.md` §4: "calendario ... non cambiano" con più FPGA non è vero (LETTO)
- **Prova:** con più FPGA un `XRCV` non può partire prima della scadenza del suo lotto (`quota-scambio/scambio.py` r. 121, `testa[g.xr] = scad[...]`; `lista.cpp` r. 3). `lane_schedule` (`schedule.cpp` r. 231-234) non ha un "non prima del ciclo", e alla r. 85 ogni nodo senza predecessori è pronto da 0.
- **Correzione:** scrivere che al calendario serve in più il ciclo prima del quale un nodo non parte.

### 6. BASSO. In `sources.txt` manca `corsia-calendario/registri/prova_corsia.py` (MISURATO)
- **Dove:** `sources.py` r. 28-29. Lo carica `prove.py` (r. 23) quando gira P8.
- **Prova** (`audit.py`, che segna ogni file aperto): con `chips.py words pico` è l'unico file aperto e non in elenco. Con `tests.py` e `chips.py run pico` non manca niente.
- **Correzione:** aggiungerlo in `used()`.

### 7. BASSO. Le prove lasciano una libreria per ogni cambio, e nessuno le toglie (MISURATO)
- **Dove:** `schedule.py` r. 13 e 31-35.
- **Prova:** `/tmp/fnx-lane-compiler-0` ha 591 file, 21 MB, dopo le corse di oggi. È la seconda metà del rilievo 8 del giro 1.
- **Correzione:** in `mutations.attempt` dare alla copia `FNX_COSTRUITI` dentro la sua cartella temporanea.

**Consigli, non contati:** `compile_lane.py` r. 197 controlla il toro con `assert`: con `python -O` `0x2` passa quel punto e si ferma dopo, con un altro errore (MISURATO). In `@P2@` conviene scrivere i programmi eseguiti, non i circuiti: su 2.400 circuiti, 37 li rifiuta la prima parte e 210 programmi non stanno nei banchi (`/tmp/p2-0.txt`, `p2-1.txt`).

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO |
| P1 | FATTO nel codice, con il limite del rilievo 3 |
| P2, P3, P5, P6 | FATTO nel codice; numeri finali non ancora scritti |
| P4 | A METÀ: corsa in corso, rilievi 1 e 2. L'elenco "un guasto per ogni regola del §3" non c'è: ci sono 58 casi per il controllo a parte (`tests.py`, `SPOILED`), non per ogni regola |
| P7, P8 | FATTO nel codice; vedi "Cosa NON ho verificato" |
| Codice e commenti in inglese | FATTO; in italiano restano i nomi dei moduli riusati e la variabile `rif` in `proofs.py` e `chips.py` |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | nessun rilievo: K1-K13 rifatti a ogni compilazione, codici di uscita come scritto |
| cross-cutting | nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile |
| maintainability | rilievi 2 (il testo promette di più) e 6 |
| performance | rilievo 7 |
| reliability | nessun rilievo nuovo; scrittura e rifiuti provati |
| security | nessun rilievo: cartella 0700 e controllo del proprietario; niente `shell=True`, niente segreti; l'`exec` di `reference.py` usa solo un file del repository |
| simplification | nessun rilievo |
| state-machines | non applicabile |
| targeted | "gate": rilievo 1. Soldi, accessi, segreti: niente |
| testing | rilievi 2 e 3 |
| testing-reliability | rilievo 1. I 7 cambi "never ends" visti finora sono cicli infiniti veri (LETTO) |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 7 issues (0 critical, 7 informational)

- [INFORMATIONAL] (10/10) `equal_changes.txt:22` - motivo falso, il calendario cambia; e la voce di `search.py` toglie il guasto di P5
- [INFORMATIONAL] (10/10) `mutations.py:90` - 47 punti del C++ mai cambiati; `emit_v5.py:92` sfugge
- [INFORMATIONAL] (10/10) `proofs.py:101` - la catena critica non si confronta
- [INFORMATIONAL] (9/10) `RISULTATI.md` §1 - 1.272 invece di 1.226
- [INFORMATIONAL] (8/10) `RISULTATI.md` §4 - il calendario per più FPGA cambia
- [INFORMATIONAL] (10/10) `sources.py:28` - manca `prova_corsia.py`
- [INFORMATIONAL] (10/10) `schedule.py:13` - librerie mai tolte

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Una sola cosa da correggere: le due voci di `equal_changes.txt` del rilievo 1, che spengono un controllo con un motivo falso.
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Prima di chiudere P4: togliere le due voci false, aggiungere i test per le righe 172, 207 e 210, e rifare la corsa.

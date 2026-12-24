# Giro 7 — `plan-eng-review` completa sul piano "radice" (revisore indipendente)

Piano riletto: `docs/rtl-fpga/traduttore-radice/PIANO.md` (674 righe, tutto). Data: 23/12/2026.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con comandi eseguiti):**
- la domanda principale: "esistono Verilog che la sonda traduce con un valore diverso da Verilator senza fermarsi?". 362 file
  scritti da zero per questo giro. Quelli che la sonda converte sono confrontati con `bash /tmp/cr/q1/u.sh FILE radice` (4 corse per file: 2 semi ×
  2 modi, 200 tick), da soli o riuniti in file con tanti moduli; una parte di quelli che si fermano è passata solo per la conversione;
- i 14 file dei critici, `fnidx`, `memfn`, `mask`, `mask1` e `mask2`: prova rifatta una seconda volta sul file copiato in `casi/giro7/gstack/`, stesso
  risultato (`fnidx2`, `fnidx3`, `taskidx` e i medi e bassi: una volta sola, sul file originale);
- le cause, leggendo `sonda/constant_x.py`, `normalize.py`, `unique_if.py`, `tabella.py`, `prova.py`;
- i conti del piano: tabella della prova piccola (433/424/8/879, totale 1.651), corse 1-4 (somma 4.000), 38 ore, circa 15.200 moduli,
  8.800 dal 34%, 1/1.000 e 1,23/1.000, 483 = 342 + 140 + 1, 2.278 righe di sonda, 269 costrutti, 17 guasti.

**NON verificato:**
- 5.3 (chip interi) e PicoRV32: non li ho eseguiti;
- i 2.000 tick: la sonda ne fa 200, ho usato quelli;
- la corsa 5 e le corse su GitHub (vietato toccare GitHub in questo compito);
- ChiBench fuori dalla prova piccola e i chip in `/tmp/pub`: non aperti, come chiesto (sono l'esame mai visto);
- le correzioni proposte qui: sono indicazioni, non le ho scritte né provate. L'unica cosa provata sulla correzione è detta in CRITICO 3;
- i rapporti degli altri revisori: non letti.

**Skill:** `plan-eng-review` applicata a mano, tutte le sezioni; gli script di gstack (`~/.claude/skills/gstack/bin/*`) non sono installati.
Dove la skill fa una domanda ho scelto la sua raccomandazione e l'ho segnata "deciso da Claude, da rivedere".

## Risposta alla domanda principale

**Sì, esistono.** Ho trovato 14 file, con tre cause diverse. Hanno un punto in comune: il valore sbagliato nasce **mentre si calcola un
parametro** e poi sceglie quale pezzo di circuito costruire (`generate if`) o quanto è largo. La sonda controlla bene i valori che finiscono nel
circuito, ma non quelli che decidono la forma del circuito e poi spariscono.

Fuori da lì il risultato è buono: in tutte le altre prove (memorie, scritture a pezzi, segni, `case`, clock doppi, reset, latch, fifo, crc, macchine
a stati) la sonda dà 0 differenze oppure si ferma con un messaggio. Le tre cause si chiudono con un controllo solo (vedi "Correzione alla radice").

| Voto | Quanti |
|---|---|
| CRITICO | 3 |
| ALTO | 2 |
| MEDIO | 2 |
| BASSO | 2 |

Tutti i file stanno in `lab/rtl-fpga/traduttore-radice/casi/giro7/gstack/`. Comando:
`. /root/amb.sh; export OBJCACHE=/tmp/cr/cc.sh; ulimit -v 4000000; bash /tmp/cr/q1/u.sh FILE radice` (oppure `oggi`).

---

## Da correggere (con la prova)

### CRITICO 1 — Un parametro che vale X senza cifre X scritte sceglie il ramo sbagliato

Quando la condizione di un `generate if` vale X, Verilator prende il ramo **vero**, circt il ramo **else**. Il piano (righe 185-187) lo sa e si ferma
se vede cifre X o una divisione per zero. Ma una X nasce anche in altri modi, molto comuni:

| File | Da dove viene la X | sonda | Verilator |
|---|---|---|---|
| `cox5.sv` | funzione con `case` senza `default` (`enc(8)`) | 0x3b | 0x3d |
| `cfx4.sv` | variabile locale mai azzerata (`s = s + i`) | 0x3b | 0x3d |
| `cfy3.sv` | conta-bit senza `cnt = 0` | 0x3b | 0x3d |
| `cfx8.sv` | `if` senza `else` in una funzione | 0x3b | 0x41 |
| `cfx9.sv` | funzione che scrive solo una parte del risultato | 0x3b | 0x3d |
| `cfx6.sv` | come `cfx4`, usato in `if (g < B)` dentro un `generate for` | 0x6f | 0x9f |
| `cfy2.sv` | parametro passato dall'istanza, `#(.K(enc(8)))` | 0x3b | 0x3d |
| `cox4.sv` | `0 ** -1` | 0x3b | 0x3d |

Tutti: `DIFFERENZA`, nessuna fermata. Anche il convertitore di oggi li sbaglia tutti e 8: non è una regressione, è un errore che "radice" non cura.

**Causa** (`sonda/constant_x.py`, funzione `level`): il livello sale solo per `CONST` con cifre x/z e per `DIV/DIVS/MODDIV/MODDIVS`. Una chiamata di
funzione (`FUNCREF`) e una potenza (`POW`) prendono il livello dei loro argomenti, cioè 0, quindi `GENIF` non alza `Doubt`.

**Di chi è lo sbaglio:** qui il Verilog è valido e per lo standard una condizione X va nel ramo `else`; Verilator fa diverso. Ma il piano prende
Verilator come riferimento e promette "uguale o fermato", quindi per il nostro criterio è un valore diverso in silenzio.

**Correzione:** in `level`, `FUNCREF` → livello 2 se la funzione può lasciare X (variabile letta prima di essere scritta, ramo mancante; il controllo
esiste già per le funzioni che girano nel circuito), oppure calcolare la funzione a quattro valori; `POW` con base 0 ed esponente negativo o non noto
→ livello 2. Poi aggiungere gli 8 file ad `attesi.tsv` e un guasto alla sezione 5.1.

### CRITICO 2 — La 22ª e la 24ª forma restano aperte se il parametro serve solo a scegliere la forma

Il piano (righe 159-160) dice della 22ª forma (`'1` in un parametro senza tipo): "se il valore arriva per altre strade ci si ferma". Non è così:

| File | Codice | sonda | Verilator |
|---|---|---|---|
| `ung1.sv` | `#(P = '1)` senza la parola `parameter`, poi `if (P == 1)` | 0x3b | 0x3d |
| `ung2.sv` | `#(parameter P = 3)` istanziato con `#(.P('1))` | 0x3b | 0x3d |
| `ung4.sv` | come sopra, usato in `$bits(P)` | 0x5c | 0x3d |
| `strp.sv` | 24ª: `localparam logic [15:0] P = {<<{8'h5b}}; if (P > 255)` | 0x3d | 0x3b |

Tutti `DIFFERENZA`, nessuna fermata. Sbagliati tutti e 4 anche con "oggi".

**Causa:** `normalize.py` (`one_bit_parameters`) riscrive `'1` solo dopo le parole `parameter`/`localparam`; il controllo di `tabella.py` guarda solo le
costanti che compaiono nel circuito. Controprova: se `P` esce anche dal modulo (`strq`: `assign p = P`), la sonda si ferma giusta con
"circt-verilog gives it a value different from Verilator's". Se `P` decide solo un `generate`, nessuno lo guarda.

**Correzione:** confrontare **tutti** i parametri di ogni copia di modulo, non solo quelli che arrivano nel circuito (vedi sotto).

### CRITICO 3 — La correzione della 26ª forma (`unique if`) rompe le funzioni calcolate durante la compilazione

`uic1.sv` e `uic2.sv`: una funzione con `unique if (n > 4) … else if (n > 2) …` chiamata con `n = 6` per calcolare un parametro (le due condizioni sono
vere insieme).

- radice: `uic1` 0x3c contro 0x44, `uic2` 0x3b contro 0x3d, nessuna fermata;
- oggi: tutti e due **FERMATO** ("more than one match found in unique if statement … in constant function").

Quindi è un passaggio **fermato → diverso**, vietato in assoluto da 5.2 ("qualunque cosa → diverso"), ed è introdotto dalla strada nuova.

**Causa, provata:** la riscrittura copia il comportamento di Verilator nel circuito (con due condizioni vere non esegue nessun ramo). Ma quando
Verilator calcola la funzione durante la compilazione, esegue il **primo ramo vero**. Con Verilator da solo, stessa funzione con `n = 6`:
`originale 8 riscritto 1`. Il testo unico cambia quindi il significato (`uicr.sv` è la funzione già riscritta: lì i due programmi sono d'accordo, 0 differenze).

**Riferimento:** due condizioni vere in un `unique if` sono una violazione e lo standard lascia libero il risultato. L'errore resta nostro, perché la
versione di oggi si ferma e la nuova no.

**Correzione:** non riscrivere `unique if` dentro una funzione usata per calcolare una costante (slang allora si ferma da solo, come oggi); se la
stessa funzione è usata anche nel circuito, fermarsi.

### Correzione alla radice per CRITICO 1, 2 e 3

Un controllo solo li prende tutti: dopo le due letture, per ogni copia di modulo, confrontare fra Verilator **sul file originale** e circt (1) il valore
e la larghezza di **ogni** parametro e `localparam`, e (2) quale ramo di ogni `generate` è stato costruito. Se non tornano, o se un valore non si sa
leggere, fermarsi. Per il CRITICO 3 serve davvero il file originale: sul testo riscritto i due programmi sono d'accordo fra loro e sbagliano insieme.
Fermate in più: da contare sulle raccolte prima di decidere (vedi "Aperti").

### ALTO 1 — Regressione vietata: un indice che è l'argomento di una funzione

`fnidx.sv` (`function automatic logic f(input logic [2:0] k); return v[k]; endfunction`) e `memfn.sv` (`rd(k) return m[k]`, lettura di memoria dentro
una funzione):

- oggi: `0 differenze (4 corse)` tutti e due;
- radice: **FERMATO**, "indice alla riga 2 colonna 60: valore di circt non capito (None)" (memfn: colonna 88).

È "passa → fermato", vietato da 5.2 (righe 376-381) e non fra le eccezioni. È codice comune e non compare nell'elenco delle fermate
(righe 266-283) né nei casi già scritti. Stessa fermata: `fnidx3.sv`, `fnidx2.sv` (oggi sbagliato in silenzio: 0x0 contro 0x1), `taskidx.sv`.

**Causa:** in `tabella.py`, alla riga `func.func`, `defs` si svuota e gli argomenti `%arg0…` non vengono registrati, quindi `Conti.tipo` dà
`(None, None)`.

**Correzione:** registrare gli argomenti di `func.func` con il loro tipo in `defs`; aggiungere i 5 file ai casi e il costrutto ai generatori.

### ALTO 2 — Il conteggio può nascondere un errore vero

`mask.sv` ha due registri che non c'entrano fra loro: `p` (dove Verilator usa uno spostamento non definito) e `o` (un errore vero della 15ª forma). Con
"oggi", cioè con l'errore presente, il programma stampa:

```
registro o diverso: interprete 0x8, verilator 0x9 / registro p diverso: … RIFERIMENTO INDEFINITO
```

`mask1.sv`, la stessa cosa senza `p`, dà `DIFFERENZA`. Quindi l'errore su `o` è visibile ma il modulo finisce fra i "riferimento indefinito" e non fra i
*diversi*. `mask2.sv` mostra lo stesso con `RIFERIMENTO INSTABILE`. I criteri "0 diversi" (5.1 e 5.4) possono quindi risultare passati con un errore
stampato a schermo. Il piano (riga 370) dice "solo se la riga segnalata scrive proprio il registro diverso": con due registri diversi non è rispettato.

**Causa:** `prova.py`, `undefined_reference`: `if any(re.search(…n…) for n in names)`, basta **uno** dei registri diversi. Per l'instabile
(`if altri != esiti`) si scarta tutto il modulo. `casi/a-caso/corri.py`, `raccolte/pilota.py` e `casi/rifai.py` guardano queste due parole prima di
`DIFFERENZA`.

**Correzione:** `all` al posto di `any`; confrontare tutti i registri e togliere solo quelli indefiniti o instabili e ciò che ne dipende; se resta anche un
solo registro diverso, è `DIFFERENZA`. Poi rileggere con la regola nuova i moduli già contati come indefiniti o instabili nelle corse fatte: non ho
controllato se qualcuno nasconde un errore.

### MEDIO 1 — Altre due "passa → fermato", una con messaggio non vero

- `pcond.sv` (`localparam P = (W > 4) ? '1 : '0;`): oggi 0 differenze; radice FERMATO con "Verilator gives it 1 bit and circt-verilog 32", ma circt
  stampa `moore.constant 1 : l1`, cioè 1 bit.
- `cfunx.sv` (parametro calcolato da una funzione con una variabile non azzerata, usato in un conto): oggi 0 differenze; radice FERMATO. L'eccezione
  di 5.2 parla solo di "cifre X scritte".

**Correzione:** per `pcond`, leggere la larghezza vera data da circt invece di assumere 32; per `cfunx`, allargare a parole l'eccezione di 5.2 (la
fermata è prudente ed è coerente con CRITICO 1). Deciso da Claude, da rivedere.

### MEDIO 2 — Ai 17 guasti ne manca uno promesso

5.4 (righe 562-567) dice: "per ognuna delle 26 forme si toglie … il pezzo che la cura (gli stessi guasti di 5.1)". Nell'elenco di 5.1 (righe 329-335)
non c'è il guasto della 20ª forma (la potenza `**`). Quindi oggi nessuno misura se la rete la vede.

**Correzione:** aggiungere il guasto della 20ª, più uno per ciascuno dei tre critici di questo giro, e una tabella forma → guasto.

### BASSO 1 — Stima di 5.1 vecchia

Riga 612: "circa 150 file", 20 minuti. `attesi.tsv` ne ha 483. Con i costi scritti nel piano: 342 × 12,5 s + 140 × 0,9 s ≈ 4.400 s, diviso 4 processori ≈
18 minuti, ma **solo** per "radice", senza "oggi" e senza i 17 guasti.
**Correzione:** riscrivere la riga con 483 file e sommare le tre parti.

### BASSO 2 — Due fermate con un messaggio che non si capisce

- `incnobit.sv` (`m[i] += 3` su memoria `[0:4]`): "expected '=' after SSA name", perché la sonda crea il nome `%17_z`, non valido in MLIR;
- `cfz3.sv` (`case` su un parametro X): "%13 expects different type: i1 vs l1".

Fermarsi è ammesso, ma sono difetti della sonda, non limiti scelti.
**Correzione:** nome che non comincia per cifra (`%z17`), e un messaggio chiaro per il secondo.

---

## Confermati

- **Il metodo regge.** Le posizioni prese dai due programmi e la tabella fermano quasi tutto quello che non sanno leggere. Fuori dai parametri non ho
  trovato nessun valore diverso in silenzio.
- **0 differenze** su: memorie (base diversa da zero, byte, due scritture, `initial`), scritture a pezzi con indice variabile, segni e cast, enum,
  `case`/`casez` ripetuti, divisioni larghe, spostamenti larghi, `bufif`/tri-state, reset asincrono e negato, due clock, moduli ricorsivi, parametri con
  segno, fifo, crc, alu, macchine a stati, `always @*` senza letture, scritture con guardia.
- **I conti del piano tornano**, tranne la stima di 5.1 (BASSO 1).
- **Il ricontrollo a 40 valori funziona:** nei casi in cui Verilator duplica i nodi (`gdup*`) si ferma invece di indovinare.
- **Non sono errori nostri:** `v[s -: 70]` oltre il bordo dà in Verilator un valore che cambia da una corsa all'altra; `4'd2 ** x` oltre 32 bit usa
  uno spostamento non definito in C++.

## Aperti (con il test che li decide)

1. **Quante fermate in più costa il controllo dei parametri?** Test: aggiungerlo e rifare i 1.651 file della prova piccola; contare "passa → fermato".
2. **"diverso → fermato"**: `memone.sv` (memoria di una parola) e `noparamkw.sv` oggi sono sbagliati e con radice si fermano. 5.2 lo mette fra i
   non ammessi salvo eccezioni, e questi due non sono fra le eccezioni. Per me fermarsi è meglio che sbagliare. Test: decidere la regola, poi
   `casi/rifai.py` con l'esito atteso scritto.
3. **Ci sono errori nascosti fra gli "indefiniti" e "instabili" già contati?** Test: correzione di ALTO 2 e nuova lettura di quei moduli.
4. **5.3, chip interi, 2.000 tick, nomi leggibili, PicoRV32**: non provati in questo giro. Test: quelli già scritti nel piano.

---

## Sezioni della skill

**Step 0, Scope Challenge.** Il piano tocca più di 8 file: è il segnale di complessità della skill. Scelta la raccomandazione: tenere la disposizione
attuale (moduli piccoli, uno per forma), scope accettato com'è. Deciso da Claude, da rivedere.

**Architettura.** 1 problema: i valori dei parametri che decidono la forma non passano da nessun confronto (CRITICO 1, 2, 3).

```
file originale ──► Verilator ──► riferimento del confronto
      │
      └─► testo unico (normalize, unique_if) ──► Verilator (JSON) ──► tabella ─┐
                         │                                                    ├─► innesto ─► interprete
                         └──────────────► circt-verilog ──────────────────────┘
                                   │
                                   └─ parametri che decidono i generate: NESSUN confronto  ◄── CRITICO 1, 2, 3
```

**Qualità del codice.** 3 problemi: `any` al posto di `all` (ALTO 2), argomenti di funzione non registrati (ALTO 1), nomi MLIR non validi (BASSO 2).

**Test, copertura:**

```
forma del circuito
 ├── [coperto]  cifre X scritte, divisione per zero in un parametro
 ├── [BUCO]     X da funzione, da `0 ** -1`                      → cfx4 cfx6 cfx8 cfx9 cox4 cox5 cfy2 cfy3
 ├── [BUCO]     '0/'1 per altre strade, stream in un parametro  → ung1 ung2 ung4 strp
 └── [BUCO]     unique if in una funzione costante              → uic1 uic2
valori nel circuito
 ├── [coperto]  memorie, pezzi, segni, case, reset, clock
 └── [BUCO]     indice = argomento di funzione o task           → fnidx fnidx2 fnidx3 memfn taskidx
conteggio
 └── [BUCO]     due registri diversi, uno solo indefinito       → mask mask2 (controllo: mask1)
guasti
 └── [BUCO]     20ª forma (potenza)
```

**Prestazioni.** Nessun problema serio; solo la stima di 5.1 (BASSO 1).

**Modi di guasto.** I tre critici sono silenziosi, senza test e senza fermata: per la skill sono "critical gap". ALTO 2 è peggio in un senso: rende
silenzioso anche un errore già visto.

**NOT in scope.** Assert, chip interi, velocità su FPGA: già fuori o in altre sezioni del piano.

**What already exists.** Il controllo delle funzioni che lasciano X (da riusare in `constant_x.py`), il confronto dei parametri che finiscono nel circuito
(da estendere a tutti), `attesi.tsv` + `rifai.py` (basta aggiungere le righe).

**Parallelizzazione.** Due corsie indipendenti: (A) parametri e generate, `constant_x.py`/`normalize.py`/`unique_if.py`/`tabella.py`; (B) `prova.py` e i
programmi che contano. ALTO 1 tocca `tabella.py`: va in coda ad A.

**Implementation Tasks**
- [ ] T1 (P1) confronto di tutti i parametri e dei rami `generate` per ogni copia di modulo, sul file originale — CRITICO 1, 2, 3
- [ ] T2 (P1) `unique if` non riscritto nelle funzioni costanti — CRITICO 3
- [ ] T3 (P1) `constant_x.level`: `FUNCREF` e `POW` — CRITICO 1
- [ ] T4 (P1) `prova.py`: `all`, esclusione per registro; rilettura dei moduli già contati — ALTO 2
- [ ] T5 (P1) argomenti di `func.func` in `defs` — ALTO 1
- [ ] T6 (P2) guasto della 20ª e dei tre critici; tabella forma → guasto — MEDIO 2
- [ ] T7 (P2) `pcond` e testo dell'eccezione di 5.2 — MEDIO 1
- [ ] T8 (P3) stima di 5.1, nome `%17_z`, messaggio di `cfz3` — BASSO 1, 2

**Voce esterna.** Non lanciata da qui: in questo ambiente non ho uno strumento per avviare un altro revisore. Il revisore esterno lo lancia chi ha chiesto
questo giro.

**Completion summary.** Scope: accettato com'è. Architettura: 1 problema. Codice: 3. Test: 5 buchi. Prestazioni: 0. Critical gap: 3. Voce esterna: non
lanciata.

## Esito

**NON pulito**: 3 critici e 2 alti provati.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|---|---|---|---|---|---|
| CEO Review | `plan-ceo-review` | Scope e strategia | 0 | non eseguita in questo giro | — |
| Eng Review | `plan-eng-review` | Architettura e test (obbligatoria) | 1 (giro 7) | **issues_open** | 3 critici, 2 alti, 2 medi, 2 bassi |
| Design Review | `plan-design-review` | Interfaccia | 0 | non serve (nessuna interfaccia) | — |
| Outside Voice | altra istanza di Claude | Seconda opinione | 0 | non lanciata da qui | — |

**VERDICT:** ENG REVIEW NON SUPERATA. Correggere i 3 critici e i 2 alti, poi un giro nuovo.

**UNRESOLVED DECISIONS:**
- 5.2: "diverso → fermato" resta vietato, o diventa ammesso quando la fermata ha un messaggio chiaro (Aperti, punto 2)?

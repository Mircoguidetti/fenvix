## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 4 (md5 `21c937b0`), il paragrafo 1 e il testo dell'incarico, e il codice già scritto, letto e fatto girare com'è nel repo (md5: `genera.py` `52453b57`, `deposit_check.py` `793d8c26`, `list_binds.py` `f5b0c247`, `guscio_comune.cpp` `1bce6cfb`; uguali a fine lavoro).
- **Eseguito:** 5 chip piccoli scritti da me, guscio vero fatto con `genera.py --backdoor` (1 FPGA; 4 con `--senza-confronto`: la prova delle scritture gira lo stesso), più il guscio di `c2` già generato. Per 4 chip lo stesso banco gira sul chip in Verilator 5.054, con le funzioni vere di UVM 2020.3.2, e sul guscio (`mini_uvm.sv`). Più `random_backdoor.py` su un chip, e `list_binds.py` su tre banchi.
- **NON verificato:** i numeri su PicoRV32 e sul Rocket scritti nel piano, 2 FPGA (solo letto il codice), UVM intero, `uvm_reg`, le prove U5b (contate solo le righe: 53, come dice il piano). Il rilievo 2 è provato su un chip piccolo che ha lo stesso modulo del Rocket, non sul Rocket intero.
- Ho letto anche i rapporti 05 e 06. Il giro 4 di gstack no.

**Risposta: no, non ancora.** La strada normale (`--verilog`) ha resistito a tutte le prove. Restano due strade con un valore sbagliato e nessun messaggio: `--fnx` insieme a `--backdoor`, e i registri con il reset asincrono del Rocket.

## 1. ALTO: con `--fnx` la regola (b) non si applica, e le parole di una memoria possono uscire al contrario
**Dove:** `genera.py`, `main()`: `if a.backdoor and not a.fnx and rapporto.get('attributi_case_tenuti')`, e `(not a.fnx, needed)`. Con `--verilog X --fnx Y --backdoor` la lista dei `case` è sempre vuota, anche se il rapporto dato con `--rapporto` dice che un `full_case` è stato tenuto. In più il codice dà per scontato che un `.fnx` venga da firtool: se viene dal convertitore Verilog, il verso delle memorie `[0:N]` è sbagliato. Il piano (§1.3) presenta la regola come valida sempre. `--fnx` è la strada prevista per il Rocket.

**Controesempio (`kf.v`):** come `chips/rules/key32.v`, più `reg [7:0] m [0:3]` scritta solo dietro una chiave a 32 bit. Il `.fnx` e il rapporto li fa `programma.fnx_e_rapporto`.
```
genera.py --top kf --verilog kf.v --fnx kf.fnx --rapporto rap.json --backdoor --senza-confronto
5 registers and 1 memories by name; ... only to read: sel        <- pre si può scrivere
```
Il banco riempie `m`, la legge, scrive `pre = 3` lontano dal fronte e dà la chiave:

| Tempo | Chip | Guscio | Messaggi |
| --- | --- | --- | --- |
| 51, prima di ogni scrittura | `m: 81 91 a1 b1` | **`m: b1 a1 91 81`** | 0 |
| 70 | `sel=3 q=11` | `sel=3 q=11` | 0 |
| 80 | `q=11` | **`q=55`** | 0 |

**Controprova:** stesso chip senza `--fnx`: `pre` e `sel` in sola lettura, la scrittura dà `REPORT 2 FNX/HDL ... can be read but not written`, `m` è `81 91 a1 b1` come nel chip. Quindi la causa è solo `--fnx`.

**Perché non lo vede la prova a caso:** la memoria è vuota e la chiave non esce mai. Se la memoria si riempie da sola, `genera.py` dovrebbe invece fermarsi (letto nel codice, non provato).

**Correzione:** con `--backdoor` e `--fnx` insieme, accettare solo un `.fnx` che si sa venire da firtool; se no fermarsi con un messaggio. Se il rapporto dice `attributi_case_tenuti`, fermarsi sempre. Mettere `kf.v` nelle prove.

## 2. ALTO: i registri con reset asincrono del Rocket si leggono e si scrivono in modo diverso dal chip originale
**Dove:** `PIANO.md`, riga "Provato, Rocket piccolo": "ora si usa una copia che lo mostra subito (`reset_at_once.py`)"; §4: "il confronto è con il chip originale, reset asincrono compreso". La copia corregge solo l'**uscita** del modulo (`io_q = reset ? 0 : reg_0`). Il **registro** `reg_0`, che il banco raggiunge per nome, cambia ancora solo al fronte. "Nessuna differenza" è vero contro la copia, non contro l'originale.

**Controesempio (`mini`):** il modulo `AsyncResetRegVec_w1_i0`, con la logica del Verilog di firtool, dentro un chip di 2 registri. Guscio fatto dalla copia di `reset_at_once.py`: "2 registers ... 0 registers that cannot be written". Banco uguale, chip originale contro guscio:

| Tempo | Che cosa fa il banco | Chip | Guscio | Messaggi |
| --- | --- | --- | --- | --- |
| 53 | reset salito a 52, fronte a 55 | `reg_0=0 q=0` | **`reg_0=1`** `q=0` | 0 |
| 83 | scritto `reg_0 = 1` con reset alto | `reg_0=1 q=1` | `reg_0=1` **`q=0`** | 0 |

La prova a caso del piano, con il chip originale, dà lo stesso esito:
```
random_backdoor.py --top mini --chip orig.sv --gen g1 --cycles 2000 --every 3
mini: DIFFERENT: cycle 1170 low, value 0: chip 0, wrapper 1
```
Quindi, su questo chip, la prova 1 dell'incarico fatta come dice il §4 non passa, e il piano non dice che cosa fare: né un messaggio né un limite. Nel Rocket piccolo i moduli così sono 2 (`_w1_i0`, `_w2_i0`), usati per gli interrupt.

**Correzione:** in quei registri la scrittura si ferma con un messaggio, e la lettura si ferma se il reset è cambiato dopo l'ultimo fronte (o sempre, che è più semplice). Scriverlo nei limiti fino al lavoro sul reset asincrono (RA). Correggere la riga "Provato".

## 3. MEDIO: un `bind` che usa un'etichetta di un `enum` del chip risulta "resta", ma il guscio non si costruisce
**Dove:** `PIANO.md` §2: un `bind` che usa "una costante, un tipo o una funzione del chip" va nell'elenco. `list_binds.py` (`constants_read`) non trova le etichette degli `enum`, né con `typedef` né senza.

**Prova:** nel chip `typedef enum logic [1:0] {IDLE=1, RUN=2, FIN=3} st_t;`; nel banco `bind ch chk e1(.clk(clk), .st(st_o), .v(RUN));` e `$display("%0d", $bits(dut.st));`.
```
list_binds.py:  KEPT .../tb.sv:4 bind ch chk e1        (exit 0, nessun'altra riga oltre all'asserzione)
chip:           nessun errore
guscio:         %Error: e/tb.sv:4:41: Found definition of 'RUN' as a GENBLOCK but expected a variable
                %Error: e/tb.sv:6:62: Found definition of 'dut.st' as a GENBLOCK but expected a variable/method
```
Non è silenzioso, per questo è MEDIO. Però confrontare uno stato con la sua etichetta è una forma comune, e la prova 4 dell'incarico vuole nell'elenco **tutte** quelle che non vanno. Anche `$bits(dut.st)` manca dall'elenco ("STILL THERE"). È la seconda volta su questo punto.

**Correzione, cambiando metodo:** costruire la copia del banco con il guscio (`--lint-only`) prima di scrivere KEPT; ogni errore di quella costruzione va nell'elenco.

## Controllato, nessun rilievo
- **Regola (b) sulla strada normale:** nessun controesempio nuovo. Senza l'attributo, `unique case`, `unique if` e `case (1'b1)` incompleti fermano il convertitore, anche prima di `--accetta-rapporto`.
- **Registri gemelli** (stesso ingresso) e bit sempre a 0: il convertitore li tiene separati e interi (guardato il FNX-IR, banco non girato).
- **Indici fuori misura dopo una scrittura** (3 memorie `[0:4]`, `[5:1]`, `[2:0]`, 66 scritture degli indici, dentro e fuori misura): chip e guscio uguali in tutte le righe.
- **Momenti** su `c2`: scrittura al tempo 0, con il clock alto all'inizio, al fronte di discesa, dopo l'aggiornamento, dopo `@(vif.cb)`, dentro un pezzo; lettura al fronte, in un'asserzione, in `final`, clock dato con `<=`: stessi valori. L'unica differenza è quella già scritta nei limiti (uscita nello stesso istante della scrittura).
- **Asserzione su una porta** dopo una scrittura al fronte di discesa, senza altri eventi prima del fronte: stesso esito.
- **Costanti prese da un package** in un `bind`: il guscio ripete gli `import`, e nella costruzione non danno errore.

## L'incarico
Le 9 prove di chiusura hanno tutte un posto nel piano. La prova 1 (Rocket) e la prova 4 (elenco completo) non si chiudono con il lavoro scritto così: rilievi 2 e 3.

## Conto
CRITICO 0, ALTO 2, MEDIO 1, BASSO 0. Prove in `/tmp/rev-ext-v4` (`gen.sh`, `sim.sh`; `f/` rilievo 1, `a/` rilievo 2, `b/` rilievo 3), cartella temporanea.

**NON PULITO**

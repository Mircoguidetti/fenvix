# Revisore esterno sul codice, giro 5 (commit 225f1559)

## Cosa ha verificato / cosa NON ha verificato
Domanda: il codice fa quello che chiede l'incarico, e dove dà un valore o un esito sbagliato senza un messaggio? Non ho letto gli altri rapporti in `gstack/`. Tutto sta in `/tmp/rev-ext-c5`.

**Verificato, con programmi miei:**
- **Chip da FIRRTL** (`fnx_da_firrtl.py`, `firtool_names.py`, `genera.py --fnx --backdoor`, poi `random_backdoor.py`). I registri si scrivono solo dietro un indirizzo di 32 bit: le prove a caso di `genera.py` non li trovano, quelle di `random_backdoor.py` sì, perché gli ho dato gli indirizzi giusti. 2.000 cicli per chip, nessuna differenza:
  - `f1/deep.fir`: 14 registri e 1 memoria, 1.873 scritture. Bundle e vettori divisi in registri, due moduli uguali con nomi diversi, parole riservate, `cmem` con maschera, memoria di una parola;
  - `f2/deep2.fir`: 7 registri e 4 memorie, 1.286 scritture. `mem` lettura/scrittura con maschera, due porte di scrittura, `smem` con maschera, nomi con `-` e `$`, istanza `reg_ext` insieme alla memoria `reg` (quei nomi restano fuori ed è scritto nel resoconto);
  - `f3/deep3.fir`: 16 registri e 2 memorie, 1.865 scritture. Istanze, registri e memorie con parole riservate; `bit` e `bit_0` in ordine diverso in due moduli; lo stesso modulo usato due volte.
- **Chip in Verilog**, stesso confronto, nessuna differenza:
  - `v1/v1.sv`: 11 registri e 1 memoria, 1.883 scritture. Un registro in un blocco `generate` senza nome che si chiama come un filo del modulo, bit `[0:7]` e `[9:2]`, memoria `[11:4]`, 72 bit;
  - `n2/n2.sv`: 45 registri e 1 memoria, 1.981 scritture. Array di istanze `[1:0]`, `[0:1]`, `[3:2]`, `[2:3]`, `[4:4]`, cicli dentro cicli, `case` e `if` di `generate`, nomi con `\`;
  - `u/u2.sv`: 8 registri, 2.036 scritture. `priority case` e `unique case` portati in stati che il chip da solo non raggiunge.
- **Sei istanze dello stesso chip** in un banco (array di istanze, blocco `generate`, dentro un altro modulo, due clock): letture, scritture e uscite uguali (`m1/`).
- **`bind`**: circa 30 forme (`b1`-`b8`). Checker, interface, nomi verso l'alto, `$root`, `$bits`, `type()`, funzioni, più istanze in un'istruzione, `default clocking`, asserzioni differite, un `localparam` del banco con lo stesso nome di una costante del package del chip. In `b4` e `b5` le stesse righe su chip e guscio.

**NON verificato:**
- il modello dei registri con la libreria UVM vera: il mio banco (`r1/`) non ha finito di costruirsi. L'ho fermato io perché la memoria della macchina era quasi finita;
- `--backdoor` con più FPGA, PicoRV32, Rocket;
- i test del repo: non li ho rifatti, come chiesto;
- durante il lavoro il sistema ha chiuso almeno un processo per mancanza di memoria. Non so quale. Nei file di `/tmp/w/f5` non ho trovato scritto "killed".

## Rilievi

### 1. ALTO: togliere un `bind` dentro un `if` senza `begin` fa sparire l'istruzione dopo
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, riga 277 (funzione `run`). Al posto di `bind ... ;` mette solo un commento e toglie anche il `;`. Se il `bind` era il corpo di un `if` di `generate`, l'`if` prende l'istruzione dopo.

**Controesempio:** `/tmp/rev-ext-c5/b7/tb.sv`, con il chip `b7/chip.sv`:
```
module mon #(parameter INSIDE = 0, parameter [7:0] BAD = 0) (input clk, input rst, input [7:0] q);
  if (INSIDE) bind chip looks inner(clk, a);
  never: assert property (@(posedge clk) disable iff (rst) q != BAD) else $display(...);
endmodule
```
Il banco ha `mon #(.INSIDE(1), .BAD(8'h12)) m_in` e `mon #(.INSIDE(0), .BAD(8'h23)) m_out`. `never` guarda solo una porta e non è in nessun `bind`.

La copia (`b7/out/tb.sv`) diventa:
```
  if (INSIDE) /* bind taken away, see binds.txt */
  never: assert property (...)
```
`list_binds.py --wrapper` esce con 0 e l'elenco non dice niente di `never`. Le righe di ogni corsa:

| Corsa | Righe |
| --- | --- |
| chip, banco originale | `55 tb.m_in.never q is 12`, `65 tb.m_out.never q is 23`, `end` |
| guscio, copia del banco | `55 tb.m_in.genblk1.never q is 12`, `end` |
| chip, copia del banco | `55 tb.m_in.genblk1.never q is 12`, `end` |

L'asserzione di `m_out`, che sul chip fallisce, sul guscio non c'è più, senza messaggio. La terza corsa dice che la causa è la copia e non il guscio.

**Seconda prova:** `b6/`, un banco con `parameter CHECK = 1` e `if (CHECK) bind ...;`. Se la copia si fa con `CHECK` 1 e poi si gira con `-GCHECK=0`, l'`always` dopo il `bind` sparisce: il chip stampa `65 tb.out_ok q is 23`, il guscio solo `end`.

**Quanto è raro:** servono insieme un `bind` che va tolto, un `if` senza `begin` e la condizione falsa in almeno una istanza (o in un'altra corsa). Se la condizione è sempre vera cambia solo il nome (`genblk1` in mezzo). È ALTO per l'effetto: si perde un errore vero, contro la prova 4 dell'incarico.

**Correzione provata:** lasciare il `;` dopo il commento. Con la copia corretta a mano (`b7/fix/tb.sv`) il chip ridà tutte e due le righe. Con `if (A) bind ...; else ...` e `case`, oggi la copia non si costruisce e c'è un messaggio: lì non è un esito in silenzio.

### 2. BASSO: una porta scritta come `chip.y` è detta "inside the chip"
**Dove:** `list_binds.py`, `why_removed` (`port` vale solo per `VARREF`, non per `VARXREF`).

**Controesempio:** `/tmp/rev-ext-c5/b2/tb.sv`, riga 14: `bind chip chk k7(.clk(rst ? 1'b0 : clk), .q(chip.y));`. L'elenco dice `REMOVED ... it is connected to chip.y, inside the chip`, ma `y` è una porta di `chip`. La stessa porta letta da dentro il modulo legato (`up2`, riga 10) resta. Un'asserzione che poteva restare va via, con un motivo falso; però è nell'elenco.

## Conto
CRITICI 0, ALTI 1, MEDI 0, BASSI 1.

**NON PULITO**

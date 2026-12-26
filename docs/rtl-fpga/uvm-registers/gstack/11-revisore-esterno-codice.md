# Revisore esterno: codice dei registri UVM (piano versione 5, 25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `PIANO.md` versione 5, il paragrafo 1 dell'incarico, e il codice nuovo in `lab/rtl-fpga/g1-g2` e `lab/rtl-fpga/uvm-registers` (`genera.py`, `deposit_check.py`, `deposit_check.cpp`, `guscio_comune.cpp`, `programma.py`, `list_binds.py`, le prove), letto e fatto girare com'è nel repo. Ho letto anche i rapporti 02, 04, 06 e 08.
- **Eseguito:** 5 chip piccoli scritti da me, con il guscio vero di `genera.py --backdoor --accetta-rapporto --cicli-confronto 500` (1 FPGA). Per 4 di questi lo stesso banco gira sul chip in Verilator 5.054, con le funzioni vere di UVM 2020.3.2, e sul guscio (`mini_uvm.sv`). `list_binds.py` su 2 banchi.
- **NON verificato:** UVM intero, 2 FPGA (solo letto il codice), `uvm_reg`, le prove dei casi di G3. PicoRV32 e Rocket: ho guardato solo i resoconti dei gusci già pronti. Non ho rifatto girare `prova_rules.py`, `prova_errors.py`, `prova_binds.py`, `prova_faults.py` e `random_backdoor.py`: li ho letti.

**Risposta: no, non ancora.** Un banco può avere un valore sbagliato senza messaggio (rilievo 1), e un'asserzione legata alle porte può cambiare esito dopo una scrittura (rilievo 2). Tutti e due sono fuori dai limiti scritti, e le prove di oggi non li possono vedere.

## 1. ALTO: un indice che esce da un vettore o da un array non dà nessun avviso
**Dove:** `deposit_check.py`, `indexes()`. L'avviso alla prima scrittura (regola (c) del piano, §1.3) nasce solo dagli avvisi che cominciano con `memoria` e finiscono con `(H6)`. Ce ne sono altri due con lo stesso problema, e si perdono in silenzio:
- il bit scelto con un indice che può uscire (`w[idx]`): è una riga di `controlla_albero`, che a `table()` non arriva (riceve solo `rapporto['avvisi']`);
- l'array letto con un indice che può uscire: è `(H6-ter)`, e il controllo cerca il testo `(H6)`.

**Controesempio A (`bitsel`), un bit di un vettore:**
```
reg [3:0] idx; reg [7:0] w;
idx <= idx == 7 ? 0 : idx + 1; w <= d;             // da solo idx resta fra 0 e 7
if (key == 32'hC0DE1234) begin b <= w[idx]; s <= {4{w[idx]}}; end      // nel file: {w[idx], w[idx], w[idx], w[idx]}
```
Resoconto: "256 writes, ... **0 registers that cannot be written**; only to read: none; **with a warning at the first write, an index can go out of its memory: 0**". Il banco mette `d = ff`, dà la chiave e scrive `idx` lontano dal fronte:

| `idx` scritto | Chip | Guscio |
| --- | --- | --- |
| 6 | `b=1 s=f` | `b=1 s=f` |
| 9 | `b=1 s=f` | **`b=0 s=0`** |
| 12 | `b=1 s=f` | **`b=0 s=0`** |
| 15 | `b=1 s=f` | **`b=0 s=0`** |

Ogni scrittura torna 1; messaggi: 0 in tutti e due. Il chip dà gli stessi valori con `--x-assign 0` e con `--x-assign 1`: Verilator taglia l'indice a 3 bit. Quindi non è un bit "che dipende dalla X", quelli che il confronto a caso esclude.

**Controesempio B (`oob`), un array di 5 fili** (`wire [7:0] arr [0:4]`, `if (key == ...) e <= arr[idx]`, `idx` di 3 bit che conta da 0 a 4). Con `idx` scritto a 5, 6, 7: chip `e = 00 00 00`, guscio **`e = b5 b6 ba`**, messaggi 0. Qui il chip cambia con la X (`ff` con `--x-assign 1`), ma `b5` non è nessuno dei due. Con una memoria al posto dell'array (`oor`) l'avviso esce.

**Perché ALTO e non CRITICO:** il valore è sbagliato e la simulazione non dice niente, proprio nella classe che il piano dice di segnalare. Però `genera.py` nomina quel vettore quando fa il guscio e chiede `--accetta-rapporto`, e serve una condizione rara perché la prova a caso non lo trovi. Nei resoconti di PicoRV32 e del Rocket piccolo non c'è nessuno di questi due avvisi.

**Perché le prove non lo vedono:** in `prova_rules.py` l'unico chip per la regola (c) è `rules/wide.v`, che ha una memoria. `prova_faults.py` spegne l'avviso intero, non una sua forma.

**Correzione:** passare a `table()` anche le righe di `controlla_albero` e gli avvisi H6-ter. Se il registro dell'indice non si può trovare con certezza, dare l'avviso alla prima scrittura di qualsiasi registro. Un avviso "può differire da Verilator" non riconosciuto deve fermare, come già fa quello `(H6)`. Aggiungere `bitsel` e `oob` alle prove.

## 2. ALTO: dopo una scrittura al fronte di discesa, un'asserzione sulle porte dà un altro esito
**Dove:** `PIANO.md`, limite "Uscita letta nello stesso istante della scrittura": dice che la differenza c'è solo in quell'istante e che "un'unità dopo sono uguali". Non è così quando fra la scrittura e il fronte di salita non c'è nessun altro evento. È il caso del momento che il messaggio del guscio stesso consiglia ("for example at the falling edge"). Il chip in Verilator ricalcola all'evento dopo, cioè al fronte, e i valori campionati per le asserzioni e per i `clocking` sono ancora i vecchi.

**Controesempio (`mon`):** `assign y = r ^ 7`, `q <= y`. Clock con periodo 10, salita a 75, 85, 95... Due asserzioni con `bind`, solo sulle porte:
```
small_y: assert property (@(posedge clk) disable iff (rst) y < 8'h40) else ...
small_q: assert property (@(posedge clk) disable iff (rst) q < 8'h40) else ...
```
Il banco scrive subito dopo `@(negedge clk)`; le scritture tornano 1 e i messaggi sono 0 in tutti e due.

| Tempo | Che cosa succede | Chip | Guscio |
| --- | --- | --- | --- |
| 70 | scritto `q = 99` | | |
| 75 | asserzioni | nessun errore | **`small_q` fallisce** |
| 90 | scritto `r = 55` | | |
| 95 | asserzioni | nessun errore | **`small_y` fallisce** |
| 105 | asserzioni | falliscono tutte e due | falliscono tutte e due |
| 110 | scritto `r = 01` | | |
| 115 | asserzioni | falliscono `small_y` e `small_q` | **solo `small_q`** |

Quindi succede in tutti e due i versi: un errore in più a 75 e 95, **un errore in meno a 115**.

**Anche un monitor con un `clocking`** (`clocking cb @(posedge clk); input y, q;`) prende altri valori: a 75 `q` è 05 nel chip e 99 nel guscio; a 95 `y` è 02 e 52; a 115 `y` è 50 e 06.

**Controprova:** stesso banco con `#1` dopo ogni scrittura (`+GAP=1`): chip e guscio danno le stesse 9 righe. Quindi la causa è solo l'evento che manca.

**Perché ALTO:** la prova 4 dell'incarico vuole lo stesso esito del chip in Verilator, e un'asserzione cambia senza messaggio. A favore del guscio: secondo me il suo valore è quello dello standard (la scrittura è di 5 unità prima, e il campione si prende all'inizio dell'istante del fronte); non l'ho confrontato con un altro simulatore. Per questo non è CRITICO.

Il rapporto 08 scriveva "stesso esito" per un'asserzione in questo caso: con le asserzioni qui sopra non è vero.

**Perché le prove non lo vedono:** `random_backdoor.py` mette sempre un `#1` fra la scrittura e il fronte e non ha asserzioni; `binds/tb.sv` ha le asserzioni ma non scrive nessun registro. Le due cose non si provano mai insieme.

**Correzione:** il guscio non va reso uguale a un valore vecchio. Basta scrivere il limite giusto (la differenza dura fino al fronte dopo, vale per asserzioni e `clocking`, un `#1` dopo la scrittura la toglie) e una prova con scritture al fronte di discesa e asserzioni insieme: con `#1` stesse righe, senza `#1` le differenze attese. Se il limite non basta, il guscio può dare un avviso alla prima scrittura.

## Controllato, nessun rilievo
- **Nomi:** `generate` che conta all'indietro (`g[3]`, `g[2]`, `g[1]`), due istanze dello stesso modulo, il chip messo due volte nel banco e una volta dentro un blocco: ogni lettura e scrittura arriva al registro giusto.
- **Divisione, `struct`, array di istanze, reset di un array:** `genera.py` si ferma con un messaggio.
- **Indici dentro la misura:** uguali in tutte le righe.
- **`list_binds.py`:** `bind` di un `checker`, di un'interfaccia, e scritto dentro il modulo del banco: tutti nell'elenco, con le loro asserzioni e con l'esito giusto.
- **Avviso di una memoria:** esce, con il nome della memoria.

## Le prove dimostrano quello che dicono?
Leggendo il codice, per i casi che contengono sì. Mancano le due situazioni dei rilievi: un indice che esce da un vettore o da un array, e una scrittura seguita subito dal fronte con un'asserzione o un `clocking`.

## Conto
CRITICO 0, ALTO 2, MEDIO 0, BASSO 0. Prove in `/tmp/rev-ext-c1` (`gen.sh`, `sim.sh`; `bit.sv` e `tb_bit.sv`, `oob.sv` e `tb_oob.sv` rilievo 1; `mon.sv`, `tb_as.sv` e `tb_cb.sv` rilievo 2; `lb/` per `list_binds.py`), cartella temporanea.

**NON PULITO**

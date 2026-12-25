## Cosa ha verificato / cosa NON ha verificato

Revisore esterno, 25/12/2026. Oggetto: `git diff HEAD~1 HEAD -- lab` al commit `8202fbc3`. Prove in `/tmp/rev-ext-c11` (banchi in `t/`, comandi `run.sh`, `run2.sh`, `dbg.py`).

**Verificato, con il programma lanciato su banchi nuovi:**
- quattro banchi UVM veri (sequenza, driver, `uvm_config_db` con interfaccia virtuale, `uvm_info`): uno semplice, uno con un file incluso e un `bind` tolto che contiene una classe UVM e un `covergroup`, uno con `randomize() with`;
- `` `__FILE__ `` in una stringa, in una concatenazione, in un `localparam`, in `$sformatf`: la copia è giudicata uguale, giusto;
- classi con parametri usate prima dal `bind` tolto e poi dal banco: giusto;
- `rand_mode(0)`, `constraint_mode(0)`, `std::randomize`, una classe con variabili casuali dentro il modulo tolto, `covergroup`, `fork`: passano;
- `.*` insieme a `.a(q)`, `.a()`, `.a`, e due `bind` dello stesso modulo: tenuti e tolti quelli giusti;
- `k.LIMIT` scritto direttamente, scritto `chip.k.LIMIT`, e scritto con una macro.

**NON verificato:**
- `prova_binds.py` e `prova_faults.py` non li ho lanciati (era in corso il giro completo delle prove);
- le due funzioni aggiunte in `prova_x.cpp` le ho solo lette, non compilate;
- nessun banco UVM di terzi: quelli usati li ho scritti io.

## Rilievi

### 1. MEDIO: un banco con `randomize() with {...}` si ferma sempre

`lab/rtl-fpga/g1-g2/list_binds.py`, in `own()`, riga `later.append((x, f'{path}.{x.get("name")}'))`.

La correzione toglie i numeri di Verilator dai nomi con `name()`, ma non dal nome delle funzioni messe da parte. Per ogni `randomize() with` Verilator crea una funzione `__Vrandwith_h<numero>__0`, e quel numero cambia fra il banco e la copia. Basta un solo `bind` tolto, che con `randomize` non c'entra niente.

Prova, banco UVM `t/uvm_with.sv`. È uguale a `t/uvm_plain.sv`, tranne `req.randomize() with { d inside {[1:20]}; }` al posto di `req.randomize()`:

```
== uvm_plain   ... USE .../uvm_plain.sv in the place of ...   exit 0
== uvm_with
list_binds.py: the copy of the bench is not the same bench without those binds: take them away by hand
exit 1
```

Banco piccolo senza UVM, `t/s1.sv`: stesso errore. `dbg.py s1` mostra la sola differenza:

```
roots eq True
NOT IN BENCH pk.c.__Vrandwith_h6cc2fafc__0
```

Controprova: in una mia copia del programma (`fix/g1/list_binds.py`) ho scritto `name(x.get("name"))` in quella riga. `uvm_with`, `s1`, `r1`, `r2` e `rand` passano, con l'elenco giusto.

Il voto è MEDIO perché il programma si ferma con un messaggio e non perde niente in silenzio. Però `randomize() with` è una forma molto comune nei banchi UVM: va corretto prima di usare il programma su un banco vero. Il difetto c'era già prima di questa modifica (`old.py` su `s1` dà lo stesso errore), ma la modifica doveva togliere proprio questa classe di errori. La prova `tb_uvm.sv` non contiene `randomize() with`.

Stessa famiglia, più rara e non risolta da quella riga: `t/r6.sv`, dove solo il `bind` tolto fa `randomize() with` su una classe di un package. Verilator aggiunge un'istruzione (`write_var`) in `new` di quella classe, e il programma si ferma.

### 2. MEDIO: un parametro letto con una macro cambia valore senza messaggio

`list_binds.py`, `reads_added()` e `text()`. Il nuovo controllo su `k.LIMIT` cerca nel testo del file prima del preprocessore. Se il nome sta in una macro non lo vede. Se nel banco c'è un'altra istanza con lo stesso nome, la copia legge quella.

Prova, `t/up.sv`: `` `define LIM k.LIMIT ``; `bind chip counter #(7) k(... .x(a))` viene tolto; `viamacro` ha `` assert property (... x < `LIM) ``; nel banco c'è `counter #(200) k(clk, d);`.

```
REMOVED t/up.sv:3 bind chip counter k: it is connected to chip.a, inside the chip
KEPT t/up.sv:5 bind chip viamacro vm
USE out_up/up.sv in the place of t/up.sv
exit 0
```

Nell'albero di Verilator l'asserzione confronta con `8'h7` nel banco e con `8'hc8` (200) nella copia. Nessun messaggio.

Forma rara: servono la macro, il parametro di un'istanza tolta e un'altra istanza con lo stesso nome più in alto. Senza la seconda istanza la copia non si legge e il messaggio c'è (visto con `chip.k.LIMIT`, `t/up2.sv`: `DOES NOT BUILD without the removed ones`). Rimedio possibile: cercare nel testo dopo il preprocessore, come fa già `expanded()`.

### 3. BASSO: un `bind` buono va via per un nome uguale

`list_binds.py`, `reads_added()`, `if x.group(1) in names`. Un modulo legato che ha una sua struttura con lo stesso nome di un'istanza tolta viene tolto anche lui.

Prova, `t/homo.sv`: `good` ha `struct packed {...} req` e legge `req.hi`; l'istanza tolta si chiama `req`.

```
REMOVED t/homo.sv:4 bind chip good g: good reads req.hi, which a bind taken away may have added
```

`good` legge solo porte e doveva restare. La riga è nell'elenco, quindi si vede: basta cambiare un nome.

## Risposta alle domande

- **La modifica è giusta?** Sì per quello che dice di correggere: i casi nuovi che ho provato danno l'elenco giusto.
- **Apre una strada per una copia diversa senza messaggio?** Non ne ho trovata una nuova. Ne resta una rara, il rilievo 2, che il nuovo controllo doveva chiudere. I nomi resi simili da `name()` e l'istruzione `set_randmode` saltata non hanno nascosto differenze nei casi provati.
- **Ferma un banco normale?** Sì, il rilievo 1, che però c'era già.

## Conto

0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO. **PULITO** secondo la regola (0 critici e 0 alti). Il rilievo 1 va corretto comunque: ferma una forma comune.

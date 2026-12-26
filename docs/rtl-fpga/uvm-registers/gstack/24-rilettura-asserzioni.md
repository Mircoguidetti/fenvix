# Rilettura di `list_binds.py` dopo la modifica sulle asserzioni (commit `2a6b7ccd`), revisore esterno, 25/12/2026

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (letto tutto `list_binds.py`, `prova_binds.py`, `binds/` e la differenza `HEAD~1..HEAD` in `lab`; 17 banchi nuovi in `/tmp/rev-ext-c9`, provati uno alla volta):
- `bind` parametrico su un modulo del chip in due misure, e chip in due misure;
- moduli legati trovati con `-y`: `cover`, `` `ifdef ``, interfacce, con e senza `virtual interface` nel banco;
- classe dentro un'interfaccia legata che legge dentro il chip: il `bind` va via con il motivo giusto, e c'è anche il messaggio `STILL THERE`;
- macro `ASSERT` e `COVER` su più righe, etichetta e asserzione su righe diverse, moduli con solo `cover`, moduli vuoti: tutto nell'elenco, con la riga giusta e senza doppioni;
- `bind` con un tab davanti, e `bind` in un file incluso da una sottocartella;
- un `bind` su `sub` che resta: compilato ed eseguito su chip e su guscio, le prime righe stampate sono le stesse.

**NON verificato:**
- non ho rilanciato `prova_binds.py` né `prova_faults.py`: è in corso una corsa intera delle prove;
- nessun banco con la libreria UVM vera: i banchi usano solo le stesse forme (`virtual interface` in una classe di un package, funzioni di package);
- il commento e i limiti degli altri strumenti (`genera.py`, registri): fuori dalla domanda;
- i casi 1 e 2 non sono passati da `--wrapper` (il chip del caso 1 non ha un guscio).

**Risposta breve.** La modifica fa quello che dice per le forme delle sue prove. Non ho trovato una copia del banco che si comporta in modo diverso oltre ai `bind` dell'elenco. Ho trovato invece asserzioni che spariscono dall'elenco senza messaggio.

## Rilievi

### 1. ALTO: se il modulo del chip c'è in più misure, l'elenco guarda solo la prima e perde asserzioni senza messaggio
`list_binds.py`, `run()`: `m, cell = bench.binds[loc][0]` (riga del primo `for`), poi `bench.below(cell)` per scrivere l'elenco. Un `bind` su un modulo parametrico ha una cella per ogni misura, ma nell'elenco entrano solo i moduli sotto la prima. Il motivo (`why`) si calcola su tutte, le asserzioni no.

Controesempio: `/tmp/rev-ext-c9/t14.sv` con `/tmp/rev-ext-c9/chip2.sv`. `fifo` è nel chip con W=8 e con W=16; il controllore ha un sotto-controllore dentro `if (W>8)`:

```
module wide_check(...); wide_a: assert property (...); wide_c: cover property (...); endmodule
module fifo_check #(parameter W=8)(...); base: assert property (...);
 if (W>8) begin : g wide_check wc(clk, r); end endmodule
bind fifo fifo_check #(.W(W)) c(.clk(clk), .r(r));
```
Uscita, con codice 0:
```
REMOVED t14.sv:4 bind fifo fifo_check c: it is connected to fifo.clk, inside the chip; ...
    assert property base t14.sv:2
USE ...
```
`wide_a` e `wide_c` non ci sono, e nessun messaggio lo dice. L'albero le ha: `[('fifo', ['fifo_check']), ('fifo__W10', ['fifo_check__W10', 'wide_check'])]`.
Eseguito: il banco di partenza stampa 10 volte `tb.dut.f16.c.g.wc.wide_a WIDE FAIL`, la copia 0 volte. Quindi un'asserzione che **fallisce** sparisce e l'elenco non la nomina.

Succede anche con un `bind` che resta (`KEPT`), quando il banco ha due chip con parametri diversi: in `/tmp/rev-ext-c9/t13.sv` manca `deep_A`.

Perché ALTO: un `bind` parametrico su un modulo di libreria usato in più misure (fifo, arbitro) è normale. Serve anche un sotto-controllore sotto un `if` del parametro, che è meno comune. Però la perdita è muta e riguarda proprio quello che l'elenco promette.
Correzione possibile: unire `below()` di tutte le celle di `bench.binds[loc]`, sia per l'elenco sia per `gone` e `reads_added`, che usano anche loro solo `r[4]`.

### 2. MEDIO: `virtual interface X` in una classe è letto come la definizione di `X`
`list_binds.py`, `expanded()`: l'espressione `\b(?:macro)?(module|interface|program|checker)\s+...` prende anche `virtual interface lib_if vif;`, che in un banco UVM c'è quasi sempre. Due effetti, tutti e due in `/tmp/rev-ext-c9/t7.sv` (con `-- -y lib`):

- **asserzioni di altri moduli date al `bind`:** fino al primo `endinterface` tutto va sotto `X`. `not_mine`, che è in un modulo `unrelated`, esce sotto `lib_if` e sotto `other_if`, e `mine` esce due volte;
- **un `cover` perso senza messaggio:** il nome risulta già trovato, quindi il file di libreria non si legge e `NOT FOUND` non esce.
```
KEPT t7.sv:5 bind chip lib_if l
    assert property not_mine t7.sv:2
    assert property mine t7.sv:3
    assertion (only in the tree of Verilator) lib/lib_if.sv:1
```
Manca `seen_if`. Lo stesso banco senza la classe (`t16.sv`) dà `in_if` e `seen_if`, giusti.

Perché MEDIO: le righe sbagliate sono comuni ma sono in più, non in meno. La perdita muta è solo per i `cover`, e solo se l'interfaccia legata viene da `-y`.
Correzione possibile: non accettare la parola dopo `virtual`.

### 3. MEDIO: un'interfaccia legata a un segnale interno, con una `virtual interface` dello stesso tipo nel banco, ferma sempre lo strumento con un motivo che non aiuta
`list_binds.py`, `own()` e il confronto in `run()`. Controesempio: `/tmp/rev-ext-c9/t8.sv` (interfaccia `other_if` legata a `chip.a`, classe con `virtual other_if v2`):
```
list_binds.py: the copy of the bench is not the same bench without those binds: take them away by hand
```
La copia è giusta. Tolta l'unica istanza, Verilator aggiunge da solo una cella finta: la prima differenza è `('CELL', '__VdummyInstOfother_if')`. Il messaggio c'è, quindi niente si perde in silenzio, ma l'elenco non esce per una forma normale in UVM.
Correzione possibile: non contare in `own()` le celle `__VdummyInstOf...`.

### 4. BASSO: un `cover` di un file `-y` sotto un `` `ifdef `` definito nel banco è perso senza messaggio
`list_binds.py`, `run()`: `expanded([bench.place(m)[0]], options)` legge il file di libreria da solo, senza i `` `define `` dei file del banco, che nella costruzione vera valgono. Controesempio: `/tmp/rev-ext-c9/t6.sv` (`` `define COVER_ON ``) con `lib/lib_chk.sv`: esce solo `a1`, manca `c1`. Con `-DCOVER_ON` nelle opzioni (`t17.sv`) `c1` c'è. BASSO perché di solito questi nomi si danno nelle opzioni, e le `assert` si ritrovano dall'albero.
Correzione possibile: leggere il file di libreria insieme ai file del banco, dopo di loro.

### 5. BASSO: un'asserzione dentro una funzione di un package chiamata dal modulo legato non è nell'elenco
Controesempio: `/tmp/rev-ext-c9/t12.sv`. `pk::ck` contiene `infn: assert (x != 3)` e la chiama solo il modulo `style`, legato e tolto. Nell'elenco ci sono le 7 asserzioni di `style`, non `infn`, e nessun messaggio. `below()` segue solo le istanze, non le funzioni chiamate.

### 6. BASSO: due fermate con un messaggio che non dice la causa
- `/tmp/rev-ext-c9/t15.sv`: `bind` in un file incluso con la cartella (`` `include "sva/b.svh" ``). La copia è scritta come `b.svh` e l'`include` non la trova: `the copy of the bench has not the binds of the list`.
- `/tmp/rev-ext-c9/t4.sv`: una lettera accentata prima del `bind` sulla stessa riga: `the bind of a2 comes from a macro`. Non è in una macro.

## Conto

0 CRITICI, 1 ALTO, 2 MEDI, 3 BASSI.

**NON PULITO**

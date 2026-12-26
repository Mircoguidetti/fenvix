# Rilettura 31: le istanze del chip in `list_binds.py` (revisore esterno)

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (commit `c675a1ee`, solo `git diff HEAD~1 HEAD -- lab`; prove eseguite con Verilator 5.054, file in `/tmp/rev-ext-c15`):
- letti `expansion`, `source`, `in_bind` e il resto del programma che li usa;
- 17 banchi scritti apposta; `g1`..`g7` rifatti anche con le versioni `41c98430` e `c33ed79b`, `L3` anche con `41c98430`;
- che i `bind` persi ci siano davvero: albero di Verilator (`g1`, `g2`, `g5`) o simulazione, dove le asserzioni scattano (`g6`, `g7`).

**Va bene** (nessun rilievo):
- `bind` in macro nei file di `--bench`: macro su più righe, argomenti su più righe, macro dentro macro, due `bind` in una macro, `` `ifdef `` in mezzo al `bind` (`a/m1..m4.sv`, `a/n2.sv`). Tutti visti come `bind`, il programma si ferma con il messaggio;
- chip diviso in più file trovati con `-y`, con pezzi `` `include `` protetti, macro su più righe, interfaccia, array di istanze, nome con `\`, blocco `generate`, direttiva `` `line `` verso un file che non c'è (`L/`): elenco giusto, nessuna fermata;
- file di controllo trovato con `-y` con il suo `bind` normale su tre righe (`L4/`): elencato e tolto.

**NON verificato:** la serie completa delle prove (`prova_binds.py`, `prova_faults.py`: una corsa era già in atto); il chip lanciato con la copia del banco; altri simulatori; `-v`, `checker`, `program`; banchi veri di terzi.

## Rilievi

### 1. MEDIO: un `bind` dentro una macro non ancora definita è preso per un'istanza del chip, e sparisce dall'elenco
`lab/rtl-fpga/g1-g2/list_binds.py`, righe 163-164 (la ricerca del nome in `self.expansion`).

I file trovati da Verilator da solo si rileggono in ordine di nome (`sorted(more)`), non nell'ordine vero. Se la macro non è ancora definita, `verilator -E` non dà errore: lascia la chiamata com'è, `` `BIND_FAR(sub, one, d) ``. In quel testo non c'è la parola `bind`, ma c'è il nome `one`: `in_bind` conclude "è del chip". Il commento della funzione dice il contrario ("In doubt it is a bind").

Prova A, `/tmp/rev-ext-c15/g7` (macro in `far.sv`, `bind` in `binds.svh` con la protezione `` `ifndef ``; `binds.svh` viene prima di `far.sv`):

```
far.sv:    `define BIND_FAR(M, NAME, SIG) bind M far NAME(.clk(clk), .x(SIG));
           `include "binds.svh"
           module far ... in_far: assert property (...) else $display("in_far FAILS %m"); endmodule
binds.svh: `ifndef BINDS_SVH / `define BINDS_SVH / `BIND_FAR(sub, one, d) / `endif
tb.sv:     bind chip far keep(.clk(clk), .x(q));   module tb ...

$ ./run.sh g7 .../binds/chip.sv g7/tb.sv -y g7 -Ig7
KEPT /tmp/rev-ext-c15/g7/tb.sv:1 bind chip far keep
    assert property in_far /tmp/rev-ext-c15/g7/far.sv:4
NOT CHECKED with the wrapper: give its files with --wrapper
exit 0
```

Il `bind` su `sub` (`one`) non è nell'elenco. In simulazione c'è: `in_far FAILS tb.dut.u.one.in_far`.

Prova B, `/tmp/rev-ext-c15/g6`, senza protezione sul file del `bind`: `a_chk.sv` usa `` `BIND_CHK(sub, a_chk, one, d) ``, e la macro arriva da `chk_macros.svh`, che solo `far.sv` include. Verilator apre `far.sv` per primo, il programma legge `a_chk.sv` per primo. Stesso risultato: `one` manca, exit 0, e in simulazione `in_a FAILS tb.dut.u.one.in_a`.

Perché MEDIO e non ALTO: servono insieme un `bind` in una macro, un file trovato con `-y`, e un ordine dei nomi diverso da quello vero. Con `--wrapper`, in tutti e due i casi esce `DOES NOT BUILD with the wrapper: ... binds.svh:3:23` ed exit 1: il messaggio c'è, ma il `bind` manca lo stesso dall'elenco. Non è nato con questa modifica: anche `41c98430` e `c33ed79b` lo perdono.

Verso la correzione: non fidarsi della riga del testo dopo le macro se contiene ancora un `` ` `` (macro non risolta).

### 2. MEDIO: `bind` in una macro chiamata su più righe, nel ramo "in dubbio": preso per un'istanza del chip
`lab/rtl-fpga/g1-g2/list_binds.py`, riga 171 (`'`' in lines[line - 1]`).

Verilator mette l'istanza sull'**ultima** riga della chiamata, dove il `` ` `` non c'è. Il controllo guarda solo quella riga.

Prova, `/tmp/rev-ext-c15/g5` (`far.sv` fa `` `define ON `` e poi include `binds.svh`, protetto):

```
binds.svh: `define BF(NAME, SIG) bind chip far NAME(.clk(clk), .x(SIG));
           `ifdef ON
           `BF(one,
              a)
           `endif

$ ./run.sh g5 .../binds/chip.sv g5/tb.sv -y g5 -Ig5
KEPT /tmp/rev-ext-c15/g5/tb.sv:1 bind chip far keep
    assert property in_far /tmp/rev-ext-c15/g5/far.sv:5
NOT CHECKED with the wrapper: give its files with --wrapper
exit 0
```

`one` è nell'albero di Verilator (`"type":"CELL","name":"one"`) e non nell'elenco. Lo stesso file con la chiamata su una riga (`g5b`) si ferma bene: `line 5: the bind of one comes from a macro`. Anche qui la perdita c'era già in `41c98430` e `c33ed79b`. Non provato con `--wrapper`.

`g2` (macro non definita, chiamata su due righe) passa dalla stessa riga: correggere solo il rilievo 1 non basta. Verso la correzione: cercare all'indietro l'inizio della chiamata, non solo sulla riga dell'istanza.

### 3. BASSO: un'istanza vera del chip fa fermare il programma, e il messaggio la chiama `bind`
Stessa riga 171. Prova, `/tmp/rev-ext-c15/L3`: `sub.sv` (trovato con `-y`) fa `` `define WITH_FF `` e include nel modulo `a_sub.svh`, protetto, con `` `FLOP(u_ff2, d, r) `` dentro `` `ifdef WITH_FF ``.

```
list_binds.py: line 4: the bind of u_ff2 comes from a macro (...), take it away by hand
exit 1
```

Lì non c'è nessun `bind` da togliere. Con `41c98430` lo stesso banco dava l'elenco giusto (exit 0): questa fermata è nuova. È la scelta voluta ("in dubbio si ferma") in una forma rara, quindi BASSO; il messaggio però non nomina il file e manda a cercare un `bind` che non esiste.

## Conto

CRITICI 0, ALTI 0, MEDI 2, BASSI 1.

**PULITO** (0 critici, 0 alti). I due MEDI restano da correggere o da scrivere nel piano: il commento di `in_bind` promette "in dubbio è un bind", e in quelle due forme non è così.

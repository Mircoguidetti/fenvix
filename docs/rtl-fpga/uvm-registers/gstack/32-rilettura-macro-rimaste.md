# Rilettura 32: le macro rimaste nel testo (`list_binds.py`, commit `b3beb37b`)

Revisore esterno: un'altra istanza di Claude, con solo i file e la domanda. Non ho letto gli altri file di `gstack/`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato**, facendo girare la versione di prima (`HEAD~1`) e quella nuova sugli stessi banchi (in `/tmp/rev-ext-c16`, comando `run.sh`):

- un chip che include un pezzo con istanze normali, da macro su una riga e da macro su più righe: stesso elenco, giusto, prima e dopo (`b`);
- un `bind` in una macro su più righe, nel file del banco: si ferma con il messaggio, prima e dopo (`c`);
- un `bind` in un `` `ifdef `` su righe sue, in un file di libreria con la guardia: nell'elenco, prima e dopo (`a2`);
- un `bind` dato da una macro chiamata su più righe (`` `IN( `` / `two` / `)`), in un file di libreria con la guardia: **prima mancava dall'elenco senza messaggio, ora si ferma** (`k`). Qui la modifica migliora;
- un chip con un file trovato con `-y` che include un pezzo semplice, anche con una macro nel pezzo: stesso elenco (`e`, casi e3 ed e4);
- i tre casi sotto.

**Non verificato:**

- non ho fatto girare `prova_binds.py` e `prova_faults.py`: erano già in corso due corse intere;
- non ho provato un banco UVM grande;
- non ho fatto girare le simulazioni: ho guardato l'elenco, il codice di uscita e l'albero di Verilator.

## Rilievi

Tutti e tre passano dall'ultima parte di `in_bind` (righe 171-174). Ci si arriva solo quando il testo dopo le macro non mostra l'istanza. Serve quindi un file che Verilator trova da solo (`-y`) e che ne include un altro. In più il file incluso deve avere una guardia, o un `` `error `` se letto da solo. È una situazione rara.

### 1. MEDIO, nuovo: `` `ifdef X bind ... `endif `` su una riga sola manca dall'elenco

`list_binds.py:172`. La riga che comincia con una direttiva viene tolta **intera**, con il `bind` che c'è dopo. Resta un testo vuoto, e il `bind` passa per un'istanza del chip.

Controesempio `/tmp/rev-ext-c16/f`. `lib/far.sv` definisce `ON` e include `a_guarded.svh`:

```
`ifndef GUARD
`define GUARD
`ifdef ON bind sub alone two(); `endif
`endif
```

`./run.sh f chip.sv -y lib -Ilib`, con `--wrapper`:

```
== old
list_binds.py: line 3: the bind of two comes from a macro (...), take it away by hand
== new
KEPT .../f/tb.sv:1 bind chip far m
    assert property in_far .../f/lib/far.sv:2
```

Il `bind` `two`, con la sua asserzione `in_alone`, non è nell'elenco. Non c'è nessun messaggio e l'uscita è 0. Prima il programma si fermava.

**Quanto pesa:** è sbagliato l'elenco. Con il guscio di prova l'istanza `two` c'è ancora nell'albero di Verilator, perché il guscio ha un modulo `sub` finto. Se il `bind` legge dentro il chip (`/tmp/rev-ext-c16/a`), con `--wrapper` esce `DOES NOT BUILD`. Senza `--wrapper` non si vede niente.

**Correzione proposta (non provata):** togliere solo la direttiva e il suo nome, non il resto della riga.

### 2. MEDIO, c'era già prima: più `bind` dentro una chiamata di macro su più righe

`list_binds.py:173`. Verilator mette le istanze alla fine della chiamata, sulla riga `)`. Il testo guardato parte dall'ultimo `;`, che è quello dell'ultimo `bind` dentro la chiamata. Resta solo `)`: niente `bind` e niente `` ` ``.

Controesempio `/tmp/rev-ext-c16/g`, `lib/a_guarded.svh`, con `` `define ONLY_SIM(X) X `` in `far.sv`:

```
`ifndef GUARD
`define GUARD
`ONLY_SIM(
  bind sub alone two();
  bind sub alone three();
)
`endif
```

Risultato uguale prima e dopo: nell'elenco c'è solo `m`; `two` e `three` mancano, senza messaggio. Senza la guardia (`h`), o nel file del banco (`i`), il programma si ferma con il messaggio giusto. Non è un peggioramento, ma la regola "nel dubbio è un `bind`" qui non vale ancora.

**Correzione proposta (non provata):** se nel sorgente, al posto che dà Verilator, non c'è il nome dell'istanza, l'istanza viene da una macro: è un dubbio, quindi conta come `bind`. È lo stesso controllo che `statement` fa già.

### 3. BASSO, nuovo: un chip buono ora si ferma, se prima dell'istanza c'è una macro senza `;`

`list_binds.py:173-174`. Ora si cerca `` ` `` in tutto il testo dall'ultimo `;`, non solo sulla riga dell'istanza. Una macro su una riga prima basta a far contare l'istanza del chip come un `bind`.

Controesempio `/tmp/rev-ext-c16/e`: `rtl/sub.sv`, trovato con `-y`, include `regs.svh`:

```
`ifndef HAS_REGS
  `error "regs.svh is a piece of sub.sv"
`endif
  `CHECK(d)
  leaf u_one(.clk(clk), .d(d));
```

```
== old
KEPT .../e/tb.sv:4 bind chip far k
== new
list_binds.py: line 5: the bind of u_one is not a plain `bind ... ;`, take it away by hand
```

Succede anche con una guardia e un `` `ifdef `` al posto di `` `error `` (caso e2). La cartella `e` ora contiene l'ultimo caso provato (e4): per rifarlo si rimette il testo qui sopra in `rtl/regs.svh`.

È BASSO perché la forma è rara, il programma si ferma e non perde niente. Il rimedio c'è, provato in `/tmp/rev-ext-c16/e5`: dare `rtl/sub.sv` a `--chip`. Il messaggio però dice di togliere a mano un `bind` che non esiste: conviene che nomini anche questo rimedio.

## Conteggio

- CRITICI: 0
- ALTI: 0
- MEDI: 2 (1 nuovo, 1 che c'era già)
- BASSI: 1 (nuovo)

La modifica fa quello che dice: una macro rimasta nel testo non decide più che un'istanza è del chip, e il caso `k`, che prima si perdeva, ora si ferma. Nei banchi normali che ho provato l'elenco non cambia.

**PULITO** (0 critici, 0 alti)

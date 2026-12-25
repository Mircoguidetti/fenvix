# Rilettura esterna: i file di libreria letti dopo le macro (commit 41c98430)

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (programma nuovo e programma di prima, `HEAD~1`, sugli stessi banchi piccoli, con Verilator vero):
- chip con sotto-moduli in una cartella di libreria (`-y`): stesso risultato di prima. Provati anche l'aggiunta di un file `.vlt` e, al posto di `-y`, un file unico con `-v`.
- file di libreria con intestazioni che usano macro definite in un'altra intestazione, o un pezzo di modulo incluso: stesso risultato di prima. Una macro non definita non ferma `verilator -E`.
- `bind` in un'intestazione inclusa solo da un file di libreria, con la macro che lo accende definita altrove: qui ci sono i rilievi 1 e 2.
- `error` in un'intestazione di libreria: rilievo 3.
- il controllo con il guscio (`--wrapper /tmp/w/f5/chip/guscio_chip.sv`) sul caso del rilievo 1.

**NON verificato:** un banco UVM vero; le simulazioni; `prova_binds.py` e `prova_faults.py` (non lanciati, c'era già una prova completa in corso); `-Wno-fatal` e i due messaggi cambiati, solo letti; nomi con accenti o con caratteri di escape nelle librerie.

I banchi sono in `/tmp/rev-ext-c14/`. Il comando è `/tmp/rev-ext-c14/run.sh G -y G/lib -IG/lib`, lanciato da quella cartella: fa girare prima il programma vecchio (`old`), poi il nuovo (`new`).

## Rilievi

### 1. MEDIO: un `bind` in un'intestazione di libreria sparisce dalla lista, senza messaggio (prima c'era)

Dove: `list_binds.py`, righe 102-106 (`self.library`) e 144-147 (`in_bind`).

`self.library` contiene tutti i file dell'albero che mancano dal primo testo, quindi anche le intestazioni incluse solo da un file di libreria. Sono date a `verilator -E` come file da soli, in ordine alfabetico, prima del file che le include. Se l'intestazione ha la protezione `ifndef/define` e il suo `bind` dipende da una macro definita dopo, la prima lettura salta il `bind` e la seconda è bloccata dalla protezione. Il file però risulta "letto", quindi il `bind` è preso per un pezzo del chip.

Controesempio `/tmp/rev-ext-c14/G`: `lib/chk.sv` include `sva_config.svh` (che definisce `SVA_ON`) e poi `binds.svh` (protezione, `ifdef SVA_ON`, due `bind`). `binds.svh` viene prima in ordine alfabetico.

```
== G old
KEPT .../G/lib/binds.svh:4 bind chip chk c_top
REMOVED .../G/lib/binds.svh:5 bind chip chk c_in: it is connected to chip.w, inside the chip
KEPT .../G/tb.sv:4 bind chip chk c_tb
USE .../out_G_old/binds.svh in the place of .../G/lib/binds.svh
exit 0
== G new
KEPT .../G/tb.sv:4 bind chip chk c_tb
exit 0
```

Due `bind` in meno, nessuna copia di `binds.svh`, uscita 0.

Con `--wrapper`:
- se il `bind` guarda dentro il chip (`/tmp/rev-ext-c14/K` e `L`) il programma dice `DOES NOT BUILD with the wrapper` ed esce con 1: non è più in silenzio, ma prima lo toglieva da solo;
- se il `bind` legge solo porte (`/tmp/rev-ext-c14/N`) manca dalla lista con uscita 0. Il file del banco non cambia, quindi l'asserzione nella simulazione resta.

Prova che la causa è l'ordine: in `/tmp/rev-ext-c14/M`, uguale a `K` ma con l'intestazione chiamata `a_config.svh`, il risultato torna uguale a prima.

Perché MEDIO e non ALTO: servono insieme un `bind` in un'intestazione raggiunta solo da un file di libreria, la protezione, una macro che non arriva da `-D` e un ordine alfabetico sfavorevole.

### 2. MEDIO: lo stesso accade senza protezione, se un altro file di libreria definisce una macro che spegne il `bind`

Dove: le stesse righe. L'ordine alfabetico non è quello in cui Verilator trova i file.

Controesempio `/tmp/rev-ext-c14/I`: `lib/chk.sv` ha due `bind` dentro `ifndef SYNTH_SUB`; `lib/leaf.sv` include alla fine `a.svh`, che definisce `SYNTH_SUB`. Per Verilator i due `bind` ci sono. Nel testo riletto `a.svh` viene per primo e li spegne.

```
== I old
KEPT .../I/lib/chk.sv:5 bind chip chk c_top
REMOVED .../I/lib/chk.sv:6 bind chip chk c_in: it is connected to chip.w, inside the chip
KEPT .../I/tb.sv:4 bind chip chk c_tb
USE .../out_I_old/chk.sv in the place of .../I/lib/chk.sv
exit 0
== I new
KEPT .../I/tb.sv:4 bind chip chk c_tb
exit 0
```

### 3. BASSO: un banco che prima passava ora si ferma, con un messaggio sbagliato

Dove: righe 104-108 (`except BindError: pass`) e 147 (`f in self.library`).

Se un'intestazione di libreria non si può leggere da sola, fallisce la lettura di tutta la libreria. Allora ogni istanza scritta in un file di libreria è presa per un `bind`, anche quelle normali del chip.

Controesempio `/tmp/rev-ext-c14/E`: `lib/sub.sv` definisce `FIFO_WIDTH` e include `fifo_params.vh`, che dà `error` se la macro manca. Nella libreria non c'è nessun `bind`.

```
== E old
KEPT .../E/tb.sv:4 bind chip chk c_tb
exit 0
== E new
list_binds.py: line 4: the bind of u_leaf is not a plain `bind ... ;`, take it away by hand
exit 1
```

`u_leaf` è un'istanza normale del chip, non un `bind`. BASSO perché si ferma, non perde niente, e la forma è rara.

## Come si può correggere (proposta, non provata)

Tenere tutti e due i controlli: un'istanza è di un `bind` se lo dice il testo dopo le macro **oppure** se, per un file di libreria, lo dice il testo del file (il controllo di prima). Il controllo di prima riconosceva i `bind` di G, I, K, L, M e N. Per il rilievo 3, quando la lettura della libreria fallisce, usare il controllo di prima invece di considerare tutto un `bind`; un `bind` dentro una macro di libreria, in quel caso, va detto con un messaggio.

## Conteggio

CRITICO 0, ALTO 0, MEDIO 2, BASSO 1.

**PULITO** (0 critici, 0 alti), con due medi che sono peggioramenti rispetto alla versione di prima.

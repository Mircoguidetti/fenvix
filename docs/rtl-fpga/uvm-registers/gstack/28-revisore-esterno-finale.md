# Revisore esterno, lettura finale: ultime modifiche a `list_binds.py` e foglio dei risultati (25/12/2026)

Guardato: `git diff 8202fbc3 HEAD -- lab` e `docs/rtl-fpga/uvm-registers/RISULTATI.md`, a `67b4cfc1`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con prove eseguite** (in `/tmp/rev-ext-c12`, cartella temporanea; "prima" è il programma del commit `8202fbc3`, "adesso" quello di `67b4cfc1`):
- `list_binds.py` prima e adesso sugli stessi banchi: chip con `__` nel nome (`a/`), chip con moduli presi da `-y` e con un `include` (`b/`), banco con i file dati con `-f` (`c/`, `e/`), file `include` comune a chip e banco (`d/`).
- Un banco UVM 2017 più grande di quello delle prove (`u/`): sequenze, driver, `randomize() with`, `std::randomize`, `constraint_mode`, `rand_mode`, interfaccia virtuale, `clocking`. Un `bind` resta e uno va via, la copia si legge con il guscio: giusto, uscita 0.
- `RISULTATI.md` contro i log di `/tmp/w/f5`: i numeri delle righe 1, 2 e 7, il modello di UVM, i registri in sola lettura e senza nome. I conteggi della tabella delle revisioni contro i rapporti 01-27: uguali. I guasti nella lista sono 65.

**NON verificato:**
- `@P5@`, `@P8@`, `@FIN@` e la corsa intera dei guasti sul codice finale: devono ancora arrivare;
- `prova_binds.py` non l'ho rifatta intera (altre prove in corso): "11 restano, 14 via" l'ho letto in `faults2.log`, `binds.log` è di prima (12 e 13);
- la riga 3 della tabella e il limite 3 li ho solo letti.

## Rilievi

### 1. ALTO: i `bind` del banco spariscono dall'elenco, senza messaggio, se il loro file si legge anche con il chip da solo
`lab/rtl-fpga/g1-g2/list_binds.py`, righe 56-64 (`read_alone`) e 88. È nuovo: prima il risultato era giusto.

`read_alone` legge il chip con **tutte** le opzioni date dopo `--`, e ogni file letto diventa "del chip". Un'istanza scritta in un file del chip non è più un `bind` del banco (righe 102-106), quindi non è nell'elenco. Succede in due forme.

**a) Banco con una lista di file `-f`**, il modo normale di costruire un banco UVM. In `c/`, `sva.f` contiene `checks.sv` e `binds.sv`, con `bind chip on_ports p(.clk(clk), .x(q));` e `bind sub on_sub s(.clk(clk), .x(r));`:
```
$ list_binds.py --top chip --chip .../binds/chip.sv --bench tb.sv -o DIR -- -f sva.f

prima:  KEPT .../binds.sv:1 bind chip on_ports p
            assert property kept .../checks.sv:1
        REMOVED .../binds.sv:2 bind sub on_sub s: it is on sub, inside the chip; ...
            assert property lost .../checks.sv:2
        USE .../binds.sv in the place of .../binds.sv
        NOT CHECKED with the wrapper ...                       exit 0

adesso: NOT CHECKED with the wrapper: give its files with --wrapper      exit 0
```
Due `bind` e due asserzioni in meno, nessuna copia, uscita 0.

**b) Un file `include` comune, con tutti i file del banco in `--bench`.** In `d/`, `common.svh` ha una larghezza e, dentro `` `ifdef WITH_CHECKS ``, un `bind sub ...`; lo includono il chip e il banco, e solo il banco definisce `WITH_CHECKS`. Prima: `REMOVED .../common.svh:6 bind sub on_sub s`, con la sua asserzione e la copia. Adesso: solo `NOT CHECKED`, uscita 0.

**Con `--wrapper`** l'elenco resta vuoto, ma il `bind` che guarda dentro dà `DOES NOT BUILD with the wrapper: ... Found definition of 'clk' as a GENBLOCK`, uscita 1. Lì un messaggio c'è, ma la copia pulita, che prima usciva, no.

**Una terza forma si ferma** (`e/`: come `c/`, ma il controllore legge `tb.clk`): `the copy of the bench has not the binds of the list`, uscita 1. Prima dava elenco e copia giusti. Il chip da solo prima non si legge, poi con la copia sì, e i due confronti usano due regole diverse.

**Perché ALTO:** la prova 4 dell'incarico vuole le asserzioni che guardano dentro "**tutte** nell'elenco che esce", e `RISULTATI.md` dice che escono in un elenco. Qui l'elenco è vuoto e niente lo dice: chi legge pensa che il banco non abbia `bind`. Non è CRITICO perché `--wrapper` lo fa vedere.

**Correzione possibile:** decidere dal testo se l'istanza è in un `bind ... ;`, non dal file in cui è scritta. Come minimo, se un file trovato da `read_alone` e non dato in `--chip` contiene un `bind`, fermarsi o dirlo. Servono le due forme in `prova_binds.py`.

### 2. MEDIO: un chip con `__` nel nome ferma lo strumento con un errore di Python
`list_binds.py`, riga 63: `open(... f'V{top}.tree.meta.json')`. Verilator scrive `__` in un altro modo nei nomi dei file, quindi quel file non c'è. È nuovo.

Prova, `a/dunder.sv` (`module my__chip`) e `a/tbd.sv` (due `bind` semplici):
```
prima:  KEPT .../tbd.sv:2 bind my__chip chk good ...  REMOVED .../tbd.sv:3 bind my__chip chk bad ...
adesso: FileNotFoundError: ... '/tmp/fnx_binds_h0bsi0go/Vmy__chip.tree.meta.json'
```
Non è ALTO perché si ferma. Correzione: dare a Verilator un nome fisso con `--prefix`, oppure cercare `*.tree.meta.json` nella cartella. Vale anche per `bench_top` (righe 76 e 78), che c'era già.

### 3. BASSO: tre frasi non esatte nei documenti
- `RISULTATI.md`, prova 1: "**5 chip piccoli**". Sono 4 chip in 5 corse: `random-dev1` e `random-dev2` sono lo stesso `dev` con 1 e 2 FPGA (`result.txt`; `rifai_uvm.sh`, parte `quick`).
- `RISULTATI.md`, prova 1: "**tutto** riletto due volte per ciclo". Vale per i registri. Delle memorie si leggono alcune parole ogni volta, e tutte ogni 64 cicli: `random_backdoor.py`, commento "the words of a memory are read a few at a time, all of them every 64 cycles" e `step = cycle % 64 == 63 ? 1 : (high - low) / 4 + 1`.
- `PIANO.md`, "Provato, asserzioni": "12 `bind` restano ... 13 vanno via". `RISULTATI.md` e `faults2.log` dicono 11 e 14.

## Il resto delle modifiche
- Testo dei moduli dopo le macro (`k.LIMIT` da una macro): giusto. Se il testo di un modulo manca, resta il confronto finale della copia.
- Variabili casuali ignorate nel confronto (`write_var`, `__Vconstraint_init`): nel banco UVM di `u/` nessuna fermata inutile e niente di perso.
- Il foglio ha una riga per tutte e nove le prove di chiusura. Le mancanze dichiarate (altri simulatori, FPGA vera, scrittura delle memorie) ci sono.

## Conto
0 CRITICI, 1 ALTO, 1 MEDIO, 1 BASSO.

**NON PULITO**

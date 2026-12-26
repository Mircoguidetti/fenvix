# Rilettura delle correzioni del giro 6 (revisore esterno), commit d2c2c21c

## Cosa ha verificato / cosa NON ha verificato

**Verificato (comandi eseguiti, file in `/tmp/rev-ext-c7`):**
- `list_binds.py` del commit d2c2c21c contro quello di 475c6dbb, sugli stessi banchi, con il guscio vero `/tmp/w/f5/chip/guscio_chip.sv`.
- Un `bind` tolto, unico a usare una funzione, un `static` in una funzione, un metodo di classe o una funzione fuori dai moduli: la versione vecchia si fermava, quella nuova fa la copia. Con una costante o un tipo, una variabile, una funzione DPI di un package passavano già tutte e due. **La correzione fa quello che voleva.**
- Una copia rimasta nella cartella `-o` da una corsa prima: rilievo 1. Banco originale e copia sono stati costruiti e fatti girare con il chip.
- `uvm_hdl_fnx.cpp`, compilato con `-fsanitize=address,undefined` e un finto `fnxg_hdl` (`hdl/t.cpp`): messaggi di 100.024 caratteri, con `%s%n` nel testo, come errore e come avviso, e con un altro accesso fatto da dentro il messaggio. Arrivano interi, nessun errore di memoria, il valore restituito è giusto, senza motivo non c'è messaggio. **Nessun rilievo su questo file.**

**NON verificato:**
- Le prove intere (`prova_binds.py`, `prova_errors.py`, `prova_faults.py`, `prova_rules.py`) non le ho lanciate: stavano già girando in un'altra corsa, di cui non ho visto l'esito.
- Il messaggio lungo dentro la UVM vera e con il motore vero: provato solo il lato C.
- Un banco UVM intero con `list_binds.py`. I banchi delle prove sono piccoli.
- Altri simulatori oltre a Verilator.

## Rilievi

### 1. ALTO — una funzione diversa nella copia del banco non si vede più: PASS al posto di FAIL, senza messaggio
`lab/rtl-fpga/g1-g2/list_binds.py`, `own`, riga `elif x.get('type') not in ('FUNC', 'TASK')`.

`own` ora salta tutte le funzioni e i task, non solo quelli che chiamava un `bind` tolto. La copia si rilegge con `-I<cartella -o>` prima delle altre cartelle (`run`, `again = Bench(...)`), e quella cartella non viene pulita. Se lì c'è un file incluso copiato in una corsa prima, la rilettura prende quello vecchio.

Passi (`/tmp/rev-ext-c7/s1/go.sh`):
1. `checks.svh` ha una funzione `limit_ok` (`v < 200`) e un `bind` da togliere. Prima corsa: scrive `out/checks.svh`.
2. L'utente cambia la funzione in `v < 100` e sposta il `bind` in `tb.sv`. Seconda corsa, stesso `-o`.

Risultato della seconda corsa:

| versione | uscita |
|---|---|
| 475c6dbb (prima) | `the copy of the bench is not the same bench without those binds`, exit 1 |
| d2c2c21c (ora) | `USE .../out/tb.sv in the place of .../tb.sv`, exit 0, nessun avviso |

Banchi costruiti con Verilator e il chip:

```
s1orig: FAIL q=151      (banco dell'utente, -Is1/new)
s1copy: PASS q=151      (copia, -Is1/new/out -Is1/new: l'ordine che usa lo strumento)
s1copy_noout: FAIL q=151 (copia, senza -I della cartella -o)
```

Limite del rilievo: serve una cartella `-o` già usata e un file incluso che prima aveva un `bind` tolto e ora no. Chi costruisce senza `-I` della cartella `-o` ha il risultato giusto, ma quel `-I` è il modo per far prendere la copia di un file incluso, ed è quello che fa lo strumento anche nel controllo con `--wrapper`. È un errore introdotto da questa correzione: prima lo strumento si fermava.

Come si può sistemare (non provato):
- confrontare anche le funzioni: ammettere solo che ne **manchino** nella copia, non che una presente in tutte e due sia diversa;
- fermarsi, o avvisare, se in `-o` ci sono file `.sv`/`.svh` che questa corsa non ha scritto.

### 2. MEDIO — la stessa fermata sbagliata resta per una classe con parametri usata solo da un `bind` tolto
`lab/rtl-fpga/g1-g2/list_binds.py`, `own`. Banco: `/tmp/rev-ext-c7/s3/cls.sv`.

```
package h; class C #(int W = 1); static function logic odd(input [W-1:0] x); return ^x; endfunction endclass endpackage
module looks(input clk, input [7:0] x); p: assert property (@(posedge clk) h::C#(8)::odd(x)); endmodule
bind chip looks x1(.clk(clk), .x(a));
```
```
list_binds.py: the copy of the bench is not the same bench without those binds: take them away by hand
```
La copia è giusta, ma lo strumento si ferma e non scrive l'elenco. È lo stesso tipo di caso che la correzione voleva risolvere per le funzioni: senza il `bind`, Verilator non crea più `C#(8)`. Con una classe senza parametri (`s3/cls0.sv`) passa. C'era già prima di questa correzione. Non è un esito sbagliato in silenzio: il messaggio c'è, e togliendo il `bind` a mano si va avanti. Non risulta tra i limiti scritti in `PIANO.md`.

## Conteggio
CRITICI 0, ALTI 1, MEDI 1, BASSI 0.

**NON PULITO**

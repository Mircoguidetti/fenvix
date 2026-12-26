> **Venticinquesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d2de953d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass25/reviewer_b/`, righe con il valore giusto in `casi/tables/r25_b.txt`.

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 0 BASSO

# Lettura 25, lettore B

Commit letto: `d2de953d`. Righe di codice: `lab/rtl-fpga/traduttore-radice/front/standard.py`, se non scritto altro. I tre rilievi sono dello stesso tipo: ogni Verilator e il nostro circuito danno lo stesso valore, lo standard ne dice un altro (0 o 1, non x), e non esce nessuna NOTE. Nessuna differenza fra noi e Verilator trovata.

| N. | Voto | Cosa | Dove manca |
| --- | --- | --- | --- |
| F1 | **ALTO** | Potenza di un numero con il segno dentro `$signed(...)`, `int'(...)`, `shortint'(...)`, `signed'(...)` o una conversione a un tipo con il segno: `int'(err ** 2 + base)`. Manca l'avviso che senza la conversione c'è | `standard.py:151`, `positive(t.wide, n)` |
| F2 | **ALTO** | Classe con parametri dove il tipo di default dipende da un altro parametro: `class C #(int W = 4, type T = logic [W-1:0])`, `C#(8)`. Verilator tiene T di 4 bit, lo standard dice 8 | nessuna regola |
| F3 | **MEDIO** | `(ptr + 4'd1) inside {4'd0, 20}`: un conto senza segno e voci di larghezze diverse. Il riporto resta dentro e la voce stretta non corrisponde mai | `apart()`, ramo `else` finale (guarda solo il segno) |

## F1. ALTO: potenza con il segno sotto una conversione con il segno

Circuito `findings/f1/pow_int.sv` (anche `pow_signed.sv`, con un registro):

```
module top(input signed [7:0] err, input [15:0] base, output [31:0] a, b, output signed [15:0] c);
  assign a = int'(err ** 2 + base);
```

- `FRONT_PLAIN=all python3 -I check.py findings/f1/pow_int.sv top -` -> `0 differenze`, **nessuna NOTE**.
- `ICARUS=/tmp/ic/root python3 -I other_simulator.py findings/f1/pow_int.sv:top` -> `DIFF ... a at tick 1: Icarus 12bcb, ours 7dcb`.
- `findings/f1/pow_signed.sv` (`$signed(err ** 2 + base) >>> 2` in un registro): `DIFF ... q at tick 2: Icarus 1dc5, ours f245`, nessuna NOTE.
- La stessa riga senza `$signed` (`findings/f1/pow_plain.sv`): la NOTE "a power (**) of a number with a sign, in an expression that has none" **c'è**.

**Perché il valore giusto è l'altro.** `base` non ha il segno, quindi tutta la somma non lo ha, e `err` (operando a sinistra di `**`, che dipende dal contesto) si allarga con zeri (IEEE 1800, 11.6 e 11.8.2). Quello che c'è fuori da `$signed` o da `int'` non entra. È la stessa regola che il progetto applica già.

**Dove succede.** `findings/w5.txt`: 14 posti su 15 senza avviso (`$signed`, `int'`, `shortint'`, `signed'`, `t'` con un tipo, un `enum` o una struct con il segno, `? :`, `-=`, `unsigned'(int'(...))`). Dentro una funzione con `return` e nei `localparam` l'avviso c'è. Le altre 10 forme provate negli stessi 15 posti (conversioni, `inside`, `sum()`, cifre x...) lo hanno tutte.

**Causa.** Verilator toglie `$signed` e scrive il segno sulla somma stessa. `positive(t.wide, n)` guarda il tipo della somma, lo trova con il segno e tace; gli operandi della somma il segno non ce l'hanno.

**Correzione (provata nella mia copia, poi tolta).** Tacere solo se il segno c'è anche su tutti gli operandi: `positive(t.wide, n) and all(signed(t.wide, n[k][0]) for k in (gli operandi che dipendono dal contesto))`. Con questa `w5.txt` passa da 14 mancanti a 0, `b6.txt` da 5 a 0, e `casi/tables/d1.txt` dà gli stessi conti di prima. Non ho rifatto i casi noti.

## F2. ALTO: tipo di default di una classe che dipende da un altro parametro

Circuito `findings/f2/class_type.sv` (la classe `virtual` con funzioni `static` è il modo che lo standard dà, in 13.8, per le funzioni con parametri):

```
virtual class Sat #(parameter int W = 4, parameter type T = logic [W-1:0]);
  static function automatic T up(input logic [15:0] x); return x > 16'((1 << W) - 1) ? '1 : T'(x); endfunction
endclass
module top(input clk, input [15:0] a, output logic [7:0] q);
  always_ff @(posedge clk) q <= Sat#(8)::up(a);
endmodule
```

- `check.py findings/f2/class_type.sv top - clk=2` -> `0 differenze`, **nessuna NOTE**.
- Verilator (normale, `-O0`, `-O3`, `--public-flat-rw`, tutti uguali; banco `findings/f2/tb.cpp`): `a=25 q=5  a=f3 q=3  a=123 q=f  a=f q=f`.
- La stessa cosa scritta con un modulo, `findings/f2/module_type.sv`, stessi Verilator: `a=25 q=25  a=f3 q=f3  a=123 q=ff  a=f q=f`. È il valore giusto.
- Con una struct, `findings/f2/class_struct.sv` (`Chan#(16)::t r`): esce 5 invece di 25. Con `typedef logic [W-1:0] T;` nel corpo della classe, `class_struct_right.sv`: 25.

**Perché il valore giusto è l'altro.** IEEE 1800, 6.20 e 8.25: il default di un parametro può usare quelli che vengono prima, e si calcola con i valori di quella specializzazione. Con `W = 8` è `T = logic [7:0]`. Verilator stesso lo fa per i moduli e le interfacce, e per un default che non è un tipo (`parameter int D = W * 2`). Icarus non legge le classi con parametri: qui il testimone è il modulo uguale.

**Dove succede.** `findings/ty.txt` e `ty3.txt`: 8 righe sbagliate senza avviso: `C#(7)`, `C#(.W(9))`, `T = logic [$clog2(D)-1:0]`, `T` struct, `T` con il segno, classe in un package, `C#(W)::t` come default di un modulo. Giusti: `U = T` (un tipo che copia un altro tipo) e T dato a mano (`C#(9, logic [8:0])`).

**Causa.** `V3Param.cpp`, `resolveDefaultParams`, "Case 2: Direct default type": per il tipo che manca crea un valore copiando il tipo della classe di partenza, dove `W` vale ancora il suo default. Verilator dà solo un WIDTHEXPAND generico, e solo quando la larghezza non torna.

**Correzione (non provata).** NOTE quando una `CLASSORPACKAGEREF` o `REFDTYPE` con `paramsp` va a una classe che ha un parametro `type`, non dato lì, il cui default nomina un altro parametro della classe che non è un tipo. Nell'albero `cells` c'è già tutto (`meant` e `at_parameters` guardano gli stessi nodi).

## F3. MEDIO: `inside` con un conto senza segno e voci di larghezze diverse

Circuito `findings/f3/inside_width.sv`: `wrap <= (ptr + 4'd1) inside {4'd0, 20};` con `ptr` di 4 bit.

- `check.py` -> `0 differenze`, nessuna NOTE. Quattro Verilator, `ptr=f`: `wrap=0`.
- Scritto voce per voce, `findings/f3/inside_apart.sv` (`((ptr + 4'd1) ==? 4'd0) || ((ptr + 4'd1) ==? 20)`), stessi Verilator: `ptr=f wrap=1`.
- Succede anche con il segno: `(x ** 2) inside {-7, [4'sb1000:8'sh1]}` con `x = 8'sh80` (`tools/myrun.py run`, seme 456).
- `findings/b7.txt`: 5 righe senza avviso, anche in un `if` di un `generate` e in un `localparam`, anche con un intervallo e una voce larga (`{32'd30, [4'd0:4'd4]}`).

**Perché.** Lo standard (11.4.13) confronta il numero con ogni voce per conto suo. Il commento di `apart()` dice la stessa cosa ("each value is compared by itself, with its own width and sign"), e per gli intervalli che non stanno nei bit l'avviso esce. Nel ramo delle voci semplici si guarda solo il segno.

**Perché MEDIO e non ALTO.** Serve mescolare nello stesso elenco voci con la misura e senza, su un conto che può uscire dai bit: non è la forma più comune. E lo standard non scrive in una tabella la larghezza di `inside`: si ricava da "confronto con ogni voce". Un rilievo simile, ma sul segno, era stato votato MEDIO nella lettura 18 (F5).

**Correzione (non provata).** Se il numero è un conto (`x["type"] in made`) senza segno e una voce è più stretta della più larga, NOTE, salvo quando `span` dice che il conto sta nei bit.

## Cose guardate che non conto

- `{<<5{y}} = a` con 16 bit (non divisibile): noi e Verilator uguali. Lo standard dice "l'operazione inversa", che si legge in due modi: non è un valore certo.
- Errori interni di Verilator (si ferma lui, con un messaggio): `var type(i + 1) z`, un `do y++; while (y < i);` in un `always_comb`, una classe con un tipo di default dentro un modulo con parametri.
- Le fermate "division of a value by itself" e "division of 0 by 0": sono nella sezione 3 del piano.
- Tre `always_comb` in un `generate for`, uno per riga di un vettore con righe di 5 bit e indice di 3 bit: si ferma ("driven by 2 processes"). È vicina alla forma già scritta nella sezione 3 (tabella in un vettore solo, un processo per colonna).

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (niente differenze silenziose, a parte F1-F3):
- 1.218 circuiti piccoli scritti a mano o da tabella (`findings/*.txt`), con il valore giusto accanto: espressioni con il segno, struct, union, enum, vettori a più dimensioni, package, interfacce, classi, `bind`, `let`, primitive, funzioni prima del circuito che scrivono oltre la fine, tipi come parametri, code, macchine a stati, memorie. Le righe "MISSING" che non sono F1-F3 le ho guardate una per una: era sbagliato il mio valore, non il circuito.
- Circa 20.000 espressioni a caso mentre il circuito gira e circa 13.000 prima del circuito (`tools/myrun.py`: ho aggiunto ai generatori del progetto potenze, `inside` con intervalli, pezzi di vettori, conversioni doppie, spostamenti con il segno). Trovano solo F1 e F3 (e i casi dove sbagliava il mio conto).
- 373 circuiti a caso di un generatore mio (`tools/rg.py`: registri, struct, memorie, `enum`, task, funzioni, cicli con `break`), giudicati con `FRONT_PLAIN=all`: 373 "same". I giri in corso sono stati interrotti a metà, il numero è quello dei circuiti finiti.
- 5 circuiti veri (`findings/d`: registri AXI-Lite, FIFO con due clock, CPU RV32I, arbitro, UART): uguali a Verilator. FIFO e UART uguali anche a Icarus; gli altri tre Icarus non li legge.
- 22 famiglie per il tempo, a tre misure (`tools/tm.py`: crossbar, SHA-256, code di istruzioni, matrici di MAC, registri di controllo, `enum` con 2.000 voci...): nessuna cresce come il quadrato in modo grave. La più lenta, 1.024 celle MAC: 6 s di traduzione e 9,5 s di avvisi.

**NON verificato.**
- I casi noti, i giri lunghi del progetto e ChiBench: non li ho lanciati, come chiesto.
- Le correzioni di F2 e F3 non le ho provate. Quella di F1 solo su tre tabelle.
- F2 non ha un secondo simulatore come testimone: solo lo standard e lo stesso circuito scritto con un modulo.
- Il testo dello standard l'ho citato a memoria, per numero di sezione: qui non c'è il documento.
- Asserzioni, `$past`, più clock insieme e memorie caricate da file: quasi niente, solo due circuiti.
- I conti del piano sulle raccolte (1.651 file, 300 di ChiBench): non rifatti. Ho controllato solo le righe dei file nella tabella della sezione 2 per `tree`, `cxx`, `standard`, `early`, `execute`, `graph`, `schedule`, `moment`, `netlist`, `bench` + `check`: sono giuste.

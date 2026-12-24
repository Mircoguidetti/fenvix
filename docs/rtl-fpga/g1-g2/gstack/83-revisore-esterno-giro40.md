# Revisore esterno, giro 40 (G1-G2, commit e85a589d)

## Verdetto: NON PULITO
0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO, tutti provati eseguendo i casi. L'ALTO è la correzione ALTA del giro 39 rimasta incompleta: il ritardo su un filo è visto nei `module`, non nelle `interface`.

File dei casi: `/tmp/rev40/ext/w` (`CHIP.sv`, `tb_CHIP.sv`; registri in `w/r`). Comando, da quella cartella:
`R=$PWD/r CCACHE_DIR=/home/claude/strumenti/ccache/cache OBJCACHE=/home/claude/strumenti/ccache/ccache bash /home/claude/rev40/lab/rtl-fpga/g1-g2/run_case.sh NOME NOME NOME.sv tb_NOME.sv`

## Verificato
- Ritardi. `genera.py` si ferma con: filo ritardato in un `generate` di un sotto-modulo (a1), `tri #7` (a9), filo guidato da un'istanza (h3), più fili in una dichiarazione (h6), `#(0)` (h1), `buf #3` (a4), `q <= #1 d` (a5), `always @* w <= #7 d` (h5), `#7` in un `always` (h7), `assign #7` in una interface (f2). Filo ritardato con sorgente costante (a2): passa, stesse righe del chip, anche con `-O0`; con `--public-flat-rw` ho visto solo le righe del chip, uguali a quelle senza opzione.
- `$time` come valore si ferma (a7). `sotto #10ns u(...)` senza parentesi, che la regola TIME non guarda, si ferma nel convertitore (a8).
- Commenti `lint_off` prima di un package: con un motivo dopo `//` (b1), con la virgola (b3), senza nomi (b4): `genera.py` passa. Header con `unconnected_drive`, `default_nettype` e un `ifdef` con solo un `lint_off` (g1): passa.
- `// synopsys translate_off` in un `ifdef` (c6): `verilator -E` lo toglie, chip e guscio uguali con `-DSYNTH`.
- `/*verilator public_flat*/` in un `ifdef` (c5): passa.
- `fuzz_env.py --seeds 11900:11903 --variants 3 -j 1`: 1 uguale, 5 fermate, 6 scartati, nessun difetto. `fuzz_scope.py --seeds 11950:11951 -j 1`: nessun difetto segnalato.

## NON verificato
- Le tabelle di `prova_casi.sh` (nemmeno i casi del giro 39): non le ho rifatte.
- Le correzioni `-Wall` (`lint_save`/`lint_off`) non le ho provate costruendo un banco con `-Wall`, solo con `genera.py`.
- Il confronto `!==` e le costanti fra parentesi tonde: solo letti nel codice.
- I semi a caso sono pochi (4 e 2).

## Rilievi

### 1. ALTO: il ritardo su un filo di una `interface` si perde in silenzio
Chip `f8.sv`, un bus con due modport:
```
interface f8_bus; wire [7:0] #7 data; modport src(output data); modport dst(input data); endinterface
module f8_src(input wire [7:0] d, f8_bus.src b); assign b.data = d + 8'd1; endmodule
module f8_dst(input wire clk, f8_bus.dst b, output reg [7:0] q); initial q=0; always @(posedge clk) q<=b.data; endmodule
module f8(input wire clk, input wire [7:0] d, output wire [7:0] q);
f8_bus b(); f8_src s(.d(d),.b(b)); f8_dst t(.clk(clk),.b(b),.q(q)); endmodule
```
Il banco cambia `d` 4 unità prima del fronte. `genera f8: exit 0`, nessun messaggio.

| tempo | chip | guscio |
|---|---|---|
| 51 | q 4 | q 4 |
| 151 | q 4 | q 11 |
| 251 | q 11 | q 18 |
| 351 | q 18 | q 25 |

Stesso difetto con la forma minima `a6.sv` (`interface a6i; wire [7:0] #7 w; endinterface`, `assign i.w = d;` nel modulo): chip `3 3 10 17`, guscio `3 10 17 24`.

- **Causa:** `genera.py` r. 209-213, il controllo nuovo gira su `moduli`, e `visita` (r. 173) ci mette solo i nodi `MODULE`, non `IFACE`. Il confronto a ingressi a caso non lo vede, perché confronta per cicli.
- **In 9b24bfa4:** sì, eseguito: stesse righe.
- **Voto:** è lo stesso difetto che il giro 39 ha votato ALTO, stesso effetto; cambia solo che il filo sta in una interface. Se la forma si giudica rara il voto sarebbe MEDIO; per coerenza lo do ALTO.
- **Limite della forma:** se il filo è assegnato dentro l'interface (f3, f7) il convertitore si ferma già.

### 2. MEDIO: i controlli sul sorgente non guardano package e interface
Stessa causa del rilievo 1: anche `controlla_albero(moduli, tipi)` (r. 738-778, chiamata a r. 214) vede solo i `module`. Un indice che può uscire e un `unique case` incompleto fermano `genera.py` in un modulo, ma non in una funzione di un package. Resta solo il confronto a caso, che prende i casi frequenti (f5, f6: si ferma) ma non quelli che arrivano dopo 8000 cicli.

- **Indice fuori misura, package** (`p4.sv`, `return v[i]` con `v` di 8 bit e `i` di 4, usato dal ciclo 9600): chip `10100101101001010`, guscio `10100101000000000`.
- **Indice fuori misura, interface** (`p6.sv`): stesse due righe.
- **Controprova** (`p5.sv`, la stessa funzione di p4 scritta nel modulo): `genera.py` si ferma, "bit o pezzo scelto con un indice che può uscire ((0, 15))".
- **`unique case` a 3 valori su 2 bit in una funzione di package** (`p8.sv`): il chip stampa `0 0 0 0 2 2`, poi `%Error: p8.sv:4: Assertion failed in p8_pkg.dec: unique case, but none matched for '2'h3'` ed esce con 1; il guscio continua, `0 0 0 0 2 2 0 0 0 ...`, ed esce con 0. Un test che deve fallire passa.
- **In 9b24bfa4:** sì, eseguito con p4 e p8: stesse righe.
- **Non è fra i limiti scritti per questa forma:** RISULTATI.md r. 22-23 dice che questi due casi fermano `genera.py`; r. 300 scrive il limite degli 8000 cicli in generale.
- **Voto:** MEDIO e non ALTO perché serve uno stato che 8000 cicli a caso non toccano.

Correzione unica per 1 e 2: passare a quei controlli anche i nodi `IFACE` e `PACKAGE`, con f8, p4, p6 e p8 come casi fissi.

### 3. BASSO: fermata nuova e messaggio falso per un tempo in un chip con il suo `timescale`
`e1.sv`: `` `timescale 1ns/1ps `` in testa e `package e1_pkg; localparam time CLK_PERIOD = 10ns; ...`. Ora: "10ns: a time used as a value changes with the `timescale, and the wrapper cannot follow it". Qui non può cambiare: il `timescale` senza guardia è del chip. Con il guscio di 9b24bfa4 e un file prima a `1us/1ns`, chip e guscio danno le stesse righe (`10`, `q 6`, `q 13`, `q 20`).
- Si ferma anche per una costante mai usata (`c3.sv`, `localparam time T_MIN = 5ns` in un `` `ifndef SYNTHESIS ``), che in 9b24bfa4 passava.
- **Causa:** `directives.py` r. 399-401, si ferma su ogni tempo senza guardare se il `timescale` è fissato dal chip.
- **Nato in questo giro:** sì. La fermata è scritta in RISULTATI ("Giro 39"), ma non che vale anche con un `timescale` proprio.

### 4. BASSO: fermata nuova per un commento innocuo in un `ifdef`
`c1.sv`: `/*verilator forceable*/` da solo in `` `ifdef DBG ``. Ora: "chip and wrapper differ with DBG defined: the chip has another text and the wrapper does not stop". In 9b24bfa4 `genera.py` passava.
- **Causa:** `HARMLESS` (`directives.py` r. 348) non ha quel commento e nemmeno `CASE_COMMENT` (r. 352) lo conosce: la prova lo conta come testo del chip, `code()` no, quindi il guscio non mette la fermata con il nome della macro. Vale per ogni commento `verilator` fuori dai due elenchi.
- **Correzione possibile:** `code()` conti ogni commento letto da Verilator che non è in `HARMLESS`; così si ferma il banco che definisce DBG, non `genera.py`.

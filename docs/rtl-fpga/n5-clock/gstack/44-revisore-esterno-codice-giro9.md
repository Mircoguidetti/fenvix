# Revisore esterno del codice N5, giro 9 (20/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda. Non ha letto gli altri
rapporti in `gstack/`.
Diff rivisto: `git diff 32209875 01063dc8 -- lab/rtl-fpga/fase1/fnxir/converti.py lab/rtl-fpga/n5-clock
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/n5-clock/PROGETTO-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md`.
I file di prova sono in `/tmp/r44/` (fuori dal repo). Il loro testo è riportato qui sotto.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, con circt-verilog 1.165 e Verilator da `/home/claude/strumenti/ambiente.sh`):
- Ho letto il codice nuovo di `converti.py`: `registri_senza_iniziale`, `_contesto`, `_moduli_hw`, `_registri_hw`,
  `_varianti`, `_valori_costanti`, `_hw_per_moduli`, `registri_diversi_da_zero` e la fermata delle memorie.
- Ho rifatto `misura_giro9.sh` con il convertitore di oggi: l'uscita è **identica byte per byte** alla prima parte di
  `prova-divisore/controesempi/risultato_giro9.txt` (10 fermati, `x_p4z.v` e `x_p6b.v` con 0 differenze).
- Ho controllato i numeri della sezione 9 su `fuzz/risultato_fuzz_giro9.txt` e sugli esiti in `fuzz/esiti/*.xz`:
  210/1790, 213/1787, 47/247/1706; i 39 casi "prima uguali, ora fermati"; i 2 casi "prima fermati, ora accettati"
  (1187 e 1912); tutte le somme sui 423 accettati (124, 54, 84, 89, 73, 135, 94, 228, 145, 129, 63). Tutto torna.
- Ho rigenerato i 17 casi "mai diversi" di `fermati_nuovi_seme1.txt`: tutti hanno un registro `pk` packed; 2
  (260 e 1100) hanno un reset attivo basso a 5 e a 3 che tiene se stesso; gli altri 15 hanno `pk <= pk` o scrivono
  solo 0. Questo corrisponde al testo.
- `risultato_test_converti2.txt`: 43 su 43, 11 accettati e 32 fermate. `risultato_test_forme.txt`: 352 corse e 0
  fermate. Tutto corrisponde.
- Con `initial pa = type(pa)'(1);` su `logic [1:0][3:0]` circt-verilog produce `llhd.sig`, come dice FNX-IR §4.
- Ho fatto 2 prove a caso nuove con il convertitore di oggi: seme 4444 (400 casi) e seme 4545 (200 casi). Risultato:
  0 accettati diversi da Verilator.
- Ho provato a mano 20 forme che cercano di aggirare il controllo (elenco nella sezione "Misure rifatte"). Due
  famiglie passano in silenzio con un risultato diverso da Verilator (rilievi 1 e 2).

NON verificato:
- Non ho confrontato i blocchi generate con Verilator (`prova2.py` non sa farlo). Ho visto solo che `d1.v` e `d2.v`
  (generate for, e generate for dentro generate if) si fermano.
- Non ho verificato la frase "per gli array la sonda non si può fare: circt-verilog sbaglia il valore iniziale di un
  array".
- Non ho rifatto i test della fase 1. Non ho rifatto lo sha256 di PicoRV32: ho contato soltanto i suoi registri
  spariti (rilievo 3).

## Esito

**Non pulito: 0 critici, 2 alti, 0 medi, 1 basso.**

| # | Voto | Rilievo | C'era già prima del diff? |
|---|---|---|---|
| 1 | ALTO | Una variabile di stato scritta con una funzione che ha un argomento `output` (`setv(t, 4'd4)`) non è un candidato: circt-verilog la sostituisce con la costante e il chip viene accettato con un risultato diverso da Verilator | Sì (32209875 dà le stesse differenze) |
| 2 | ALTO | Una memoria con alcuni elementi scritti solo con costanti e altri con dati non si ferma: circt-verilog sostituisce quegli elementi con la costante. Questo contraddice la frase "una memoria scritta con dati resta in circt-verilog (`seq.firmem`)" | Il buco sì (32209875 dà le stesse differenze); la frase che lo contraddice è nuova in questo diff |
| 3 | BASSO | "PicoRV32 ha 9 registri spariti": con il convertitore di oggi i registri spariti sono 11 (si aggiungono 2 variabili scritte con `=`), e nessun file riporta il conteggio | La frase è stata riscritta in questo diff |

## Rilievi con prove

### 1. ALTO: variabile di stato scritta con un argomento `output` di funzione

Cosa non va nel codice: `registri_senza_iniziale` considera solo i nodi `ASSIGNDLY` e `ASSIGN` dentro il blocco.
Una scrittura fatta con un argomento `output` di una funzione chiamata dal blocco non viene vista. La regola del `=`
accetta la variabile, perché nessun altro la nomina. Lo stesso RISULTATI §5, al punto (4), conta l'"argomento output"
come scrittura con `=`. FNX-IR §4 dice che il controllo vale per le variabili "scritt[e] in un blocco con fronte con
`<=` o con `=` (variabile di stato)".

`/tmp/r44/a4.v`:
```verilog
module q(input clk, input c, output [3:0] o0);
  reg [3:0] r = 4'd0;
  reg [3:0] t;
  function automatic void setv(output logic [3:0] o, input logic [3:0] v); o = v; endfunction
  always @(posedge clk) begin r <= t; if (c) setv(t, 4'd4); end
  assign o0 = r;
endmodule
```
Comando (da `lab/rtl-fpga/n5-clock/fnxir2`): `python3 -I prova2.py /tmp/r44/a4.v --top q --clock clk=2 --semi 1,2 --tick 200`
```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x4, verilator 0x0
seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x4, verilator 0x0
seme 2 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x4, verilator 0x0
seme 2 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x4, verilator 0x0
```
Seconda forma, `/tmp/r44/b4.v` (stessa cosa con `r <= t + d;` e `setv(t, 4'd9)`, ingresso `d`):
```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x2, verilator 0x9
seme 2 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x6, verilator 0xd
(anche v0, le stesse)
```
Con il converti.py di 32209875 (copiato da `git archive 32209875 lab/rtl-fpga/fase1/fnxir` in `/tmp/r44/old/`), a4 e
b4 danno le stesse 4+4 differenze. Il buco c'era già.
Nota: in `b1.v` il registro scritto con `setv(r, 4'd4)` è anche un'uscita, e lì la regola del `=` lo ferma. Il buco
riguarda solo la variabile di stato nominata soltanto nel suo blocco, come `x_bl.v`.

### 2. ALTO: memoria con alcuni elementi scritti solo con costanti

Cosa non va nel codice: la fermata delle memorie (`array_costanti`) scatta solo se **ogni** scrittura dell'array ha
una costante a destra (`all(c)`). Quando un elemento è scritto con una costante e un altro con dati, circt-verilog
divide l'array: l'elemento scritto con la costante diventa una costante e l'altro diventa un `seq.firreg`.

`/tmp/r44/b2.v`:
```verilog
module q(input clk, input e, input [3:0] d, output [3:0] o9, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= 4'd5; m[1] <= d; end
  assign o0 = m[0]; assign o1 = m[1];
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
```
`python3 -I prova2.py /tmp/r44/b2.v --top q --clock clk=2 --semi 1,2 --tick 200`:
```
seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator 0x0
(seme 1 v0, seme 2 v2, seme 2 v0: le stesse, 0x5 contro 0x0)
```
`circt-verilog --ir-hw --top=q /tmp/r44/b2.v` mostra perché: `hw.output %k, %c5_i4, %1`, cioè `o0` è la costante 5 e
l'unico registro della memoria è `%1 = seq.firreg %0` (m[1]). Non c'è nessun `seq.firmem`.
`/tmp/r44/c8.v` (memoria di 4 elementi: m[0] <= 5, m[1] <= d, m[2] <= 7, m[3] <= d+1): `uscita o0 diversa: interprete
0x705, verilator 0x0` in tutte e 4 le corse.
Con il converti.py di 32209875 b2 dà le stesse 4 differenze: il buco c'era già.

Frasi dei documenti contraddette:
- RISULTATI, "NON verificato": "Una memoria scritta con dati resta in circt-verilog (`seq.firmem`) e nella prova a
  caso è uguale a Verilator". In b2 la memoria è scritta con dati e non resta.
- Il limite scritto in FNX-IR §4 ("una memoria che circt-verilog toglie anche se scritta con dati che diventano
  costanti solo sotto una condizione") e in RISULTATI ("per altre vie (dato costante solo sotto una condizione)") non
  descrive questo caso: in b2 m[0] è scritto sempre con 5, senza dati.

### 3. BASSO: "PicoRV32 ha 9 registri spariti"

La frase in RISULTATI §5, riscritta in questo diff, dice: "PicoRV32 ha 9 registri spariti, tutti accettati così".
Ho contato con un involucro di `registri_diversi_da_zero` (`/tmp/r44/pico_conta.py`, che usa gli stessi passi del
codice) su `/home/claude/strumenti/src-picorv32/picorv32.v`, top `picorv32`, senza definizioni:
```
candidati 153 spariti 11
  current_pc '=' | eoi '<=' | irq_pending '<=' | irq_state '<=' | mem_16bit_buffer '<=' | mem_la_secondword '<='
  next_irq_pending '=' | pcpi_insn '<=' | pcpi_timeout_counter '<=' | timer '<=' | trace_data '<='
da fermare: []
```
I registri spariti sono 11: i 9 scritti con `<=` del giro 8, più 2 variabili scritte con `=` che il giro 9 aggiunge ai
candidati. Tutti e 11 sono accettati, quindi la conclusione della frase resta vera; è sbagliato solo il numero. Nessun
file dei risultati riporta questo conteggio (`grep "9 registri"` lo trova solo in RISULTATI).

## Misure rifatte

| Misura | Comando | Risultato |
|---|---|---|
| Controesempi del giro 9 | `bash lab/rtl-fpga/n5-clock/prova-divisore/controesempi/misura_giro9.sh` | identica alla prima parte di `risultato_giro9.txt` (`diff`: nessuna differenza) |
| Prova a caso, seme nuovo 4444 | `python3 -I fuzz_n5.py 400 4444 1 /tmp/r44/fz4444` | 400 casi: 50 accettati uguali, 350 fermati, **0 diversi**, 0 errori |
| Prova a caso, seme nuovo 4545 | `python3 -I fuzz_n5.py 200 4545 1 /tmp/r44/fz4545` | 200 casi: 26 accettati uguali, 174 fermati, **0 diversi**, 0 errori |

Fra i 76 accettati dei semi 4444 e 4545 (`analisi.py`) ci sono: 26 con registro senza valore iniziale, 22 con
sotto-modulo, 18 con variabile di stato scritta con `=`, 14 con memoria scritta con dati, 0 con tipi packed, 0 con
memoria scritta con costanti. La grammatica della prova a caso non genera né argomenti `output` di funzione su una
variabile di stato, né memorie in parte costanti: per questo la prova non vede i rilievi 1 e 2.

Forme provate a mano con il convertitore di oggi (file in `/tmp/r44/`, `prova2.py`, semi 1 e 2, 200 tick):

| File | Forma | Esito |
|---|---|---|
| a1 | variabile statica dichiarata in un blocco con nome | fermato (Q2e) |
| a2 | memoria scritta solo con `localparam P` e `P + 1` | fermato (array scritto solo con costanti) |
| a3 | registro con bit alti costanti `r <= {2'b10, d}` | accettato, 0 differenze |
| **a4** | **variabile di stato scritta con `setv(t, 4'd4)` (argomento output)** | **accettato, DIVERSO (rilievo 1)** |
| a5 | lo stesso con un task | fermato (llhd.process) |
| a6 | memoria `m[0] <= e ? 5 : m[0]` | accettato, 0 differenze |
| a7 | variabile di stato scritta a pezzi con `=` | fermato (Q5) |
| a8 | variabili di stato scritte con `{t, u} = 4'b1001` | fermato (Q5) |
| a9 | registro in un generate if | fermato (Q5, `q.g.r`) |
| b1 | registro uscita scritto solo con `setv(r, 4)` | fermato (regola del `=`) |
| **b2** | **memoria: m[0] con una costante, m[1] con dati** | **accettato, DIVERSO (rilievo 2)** |
| b3 | registro che tiene solo se stesso, senza reset | accettato, 0 differenze |
| **b4** | **come a4, con `r <= t + d`** | **accettato, DIVERSO (rilievo 1)** |
| c6 | registro con bit alti scritti solo con una costante e bit bassi con dati | fermato (Q5) |
| c7 | struct packed con un campo scritto solo con una costante | fermato (Q5) |
| **c8** | **memoria di 4 elementi, 2 scritti con costanti** | **accettato, DIVERSO (rilievo 2)** |
| d1, d2 | generate for, generate for dentro generate if | fermati (Q5, `q.f_0.r`, `q.g.f_0.r`) |
| e1, e2 | variabile in `$unit` e in un package | fermati (llhd.process) |

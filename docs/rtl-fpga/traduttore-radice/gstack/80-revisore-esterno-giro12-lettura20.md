> **Ventesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `7ac722eb`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass20/reviewer_b/`.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO

# Lettore B (esterno), ventesima lettura del giro 12, commit 7ac722eb, 26/12/2026

Nessun valore nostro diverso da tutti i Verilator, nessun guasto, nessuna fermata nuova su codice comune. I rilievi sono avvisi che mancano e un tempo. Tre su quattro vengono da `standard.narrow`, la regola nuova dell'ultima modifica: giusta, ma guarda solo i numeri scritti sul posto e i parametri semplici dello stesso modulo.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | Un parametro con il tipo riceve un conto fatto con una costante di un **package**, un campo di una **struct di configurazione**, un pezzo di vettore, un elemento di array, un `enum`, una funzione (`.MASK(~pkg::MASK)`, `.W(CFG.data_w + CFG.tag_w)`): Verilator perde i bit di sinistra, noi uguali, **nessun avviso** | `standard.py`, `narrow` -> `look` (`if z is None ...: return`) | regola nuova, chiusa a meta' |
| F2 | MEDIO | Le regole sui parametri non guardano le istanze di **interfacce**: conto stretto, elenco `'{1, 0, 1, 0}` per un vettore crescente, parametro senza tipo | `standard.py`, `at_parameters` e il ciclo finale di `against` (solo `MODULE`) | in parte |
| F3 | MEDIO | Stessa causa di F1 in altre tre regole: potenza con il segno, cifre `x` nella condizione di un `generate`, scrittura a cavallo del bordo del vettore, se la costante viene da un package o da una struct | `standard.py`, `raises`, `valued`, `value` | regole nuove, chiuse a meta' |
| F4 | MEDIO | Il tempo degli avvisi cresce con il quadrato delle istanze che hanno parametri loro: 400 istanze 12,5 s (con il codice di prima 2,3 s), 1.000 istanze 74 s | `standard.py`, `narrow` | **si'** |
| B1 | BASSO | Traduzione che cresce con il quadrato se tante righe di un array sono scritte ognuna da un processo scritto a parte che chiama un `task`: 500 righe 3,3 s, 1.000 18 s, 1.500 36 s | `schedule.py`, `done` | no |
| B2 | BASSO | Un `package` che il circuito non usa da' i suoi avvisi lo stesso | `standard.py`, `used` | no |

Per rifare: `. tools/env.sh`; `tools/p.sh findings/FILE.sv [MODULI]` fa, per ogni modulo `t_*`, il giudice con `FRONT_PLAIN=all`, il confronto fra le uscite `y*` (la forma) ed `e*` (il valore giusto, scritto senza dubbi), gli avvisi, e Icarus. `tools/four.sh FILE TB` stampa le uscite di quattro Verilator senza il banco.

## F1. ALTO: conto stretto dato a un parametro, con una costante che viene da fuori - `findings/F1.sv`, `aa.sv`, `m1.sv`, `n1.sv`

```verilog
package soc_pkg; localparam logic [15:0] BASE = 16'hff00; localparam logic [7:0] MASK = 8'h0f; localparam logic [3:0] LO = 3, HI = 5; endpackage
module slave #(parameter logic [31:0] ADDR = 0, MASK = 0, parameter int OFF = 0)(...);
slave #(.ADDR(soc_pkg::BASE + 16'h100), .MASK(~soc_pkg::MASK), .OFF(soc_pkg::LO - soc_pkg::HI)) u(...);
```
```
python3 -I check.py findings/F1.sv t_pkg - clk=2     -> 0 differenze, nessuna NOTE
python3 -I other_simulator.py findings/F1.sv:t_pkg   -> DIFF: p: Icarus 10000, ours 0; m: Icarus fffffff0, ours f0; f: Icarus fffffffe, ours e
tools/four.sh findings/F1_tb.sv tb   (normale, -O0, -O3, --public-flat-rw: tutti e quattro uguali)
   ADDR=00000000 MASK=000000f0 OFF=0000000e
```
Con una struct di configurazione (`aa.sv`, `t_aa`: `CFG.data_w` = 200 e `CFG.tag_w` = 100, di 8 bit; `.W(CFG.data_w + CFG.tag_w)`, `.BASE(CFG.base + 16'h20)`, `.CHN(CH3 + CH2)`): `W=44 BASE=00000010 CHN=1` in tutti e quattro, giusti `300 00010010 5`. Il modulo dentro ha un vettore di 44 bit invece di 300. Nessuna NOTE.

**Perche' il valore giusto e' l'altro.** Dare un valore a un parametro che ha un tipo e' come un assegnamento (IEEE 1800, 10.8 e 6.20.2; citati a memoria): il conto si fa con tutti i bit del parametro. Icarus fa cosi', e Verilator stesso lo fa per `localparam int K = N + N` (`m1.sv`, `t_mh`: 24). Il piano (R5) dice gia' che per questa forma l'avviso c'e'.

Senza avviso (tutti sbagliati in ogni Verilator): `pz::N + pz::N` (`m1.sv`: `t_m1`; con `import` `t_m2`), campo di struct (`t_m3`, `t_m4`), `enum` (`t_m5`, `t_me`), elemento di array (`t_m6`) o di vettore a due livelli (`t_ma`, `t_mb`), funzione (`t_m8`), pezzo di vettore (`t_m9`, `t_mf`), `{4'd9} + {4'd8}` (`t_md`), conversione a un tipo (`x1.sv`, `t_x6`), dentro una struct data come parametro (`l1.sv`, `t_lb`), `defparam` (`n1.sv`, `t_na`), `-pz::A` (`t_n8`).
Con l'avviso (controprova): numeri scritti sul posto, `localparam` semplici dello stesso modulo, `genvar`, `bind`, istanze in fila (`l1.sv` `t_l4`-`t_l9`, `x1.sv`).

- **Voto.** ALTO e non MEDIO: `~pkg::MASK`, `pkg::BASE + 16'h100` e `CFG.a_w + CFG.b_w` dati a un parametro sono codice di tutti i giorni nei chip con un package di configurazione. Serve pero' una costante con un tipo piu' stretto del parametro e un conto che ne esce (una somma con riporto, `~`, o una differenza negativa): con costanti `int` non succede niente.
- **Causa.** `narrow` legge l'albero del passo `cells`, dove i nomi di un package, i campi e i pezzi non sono ancora legati a niente. `kind` torna `(None, None)` e `look` esce senza dire niente (`if z is None or z >= w ...: return`). In `worth`, invece, "non si sa" fa uscire l'avviso.
- **Correzione, provata** nella mia copia (poi tolta): prima di quella riga, `if z is None and x["type"] in GROWS: note(...); return`. L'avviso esce su `t_pkg` e su tutti quelli di `m1.sv`. Non l'ho provata sui casi noti: dara' avvisi di troppo su `pkg::N + 1` con `N` di tipo `int`, che e' comunissimo. Meglio guardare anche le variabili dei package (e i campi) nell'albero `width`, dove il tipo c'e', o confrontare il valore finale del parametro.
- `standard_check.py place` non la trova (500 circuiti, 0 senza avviso): mette le forme in ogni posto, ma non mi risulta che prenda le costanti da un package o da una struct.

## F2. MEDIO: parametri di un'interfaccia - `findings/F2.sv`, `l1.sv` (`t_l1`, `t_l2`), `n1.sv` (`t_nb`)

```verilog
interface id #(parameter logic [0:3] SEL = 0, parameter logic [15:0] D = 0)(input logic c); ...
id #(.SEL('{1,0,1,0}), .D(8'd200 + 8'd100)) u(c);
```
`t_r3`: `SEL` esce `0101` invece di `1010`, `D` = 44 invece di 300, nessuna NOTE; il giudice dice uguale (pubblico, cliente, `-O0`). `t_nb` (`.P(B + 8'd10)` con `B = 8'd250`): Icarus 104, noi 4. Parametro senza tipo, `t_r2`: `#(8'h20 + 8'h20)` in un'interfaccia: Icarus 240, noi 140, nessuna NOTE; lo stesso in un modulo (`t_r1`) l'avviso ce l'ha.
- **Causa.** `at_parameters` e il ciclo finale di `against` fanno l'elenco dei parametri solo per i nodi `MODULE`, non per `IFACE`. **Correzione (non provata):** `x["type"] in ("MODULE", "IFACE")` in tutti e due.
- MEDIO: i parametri di un'interfaccia di solito sono numeri semplici.

## F3. MEDIO: costanti di un package o di una struct nelle altre regole - `findings/n1.sv`, `v1.sv`, `ac.sv`

- `localparam logic [15:0] K = pz::U + pz::S ** 2` (`S` = -3 di 4 bit, `U` di 8 senza segno; `n1.sv`, `t_n4`): noi `0a`, Icarus e standard `aa`. Con una struct (`C.u + C.s ** 2`, `v1.sv`, `t_vb`) lo stesso. Nessuna NOTE; con costanti dello stesso modulo c'e' (`t_va`).
- `if (pz::X == 4'b1000)` in un `generate`, con `X = 4'b1x00` (`n1.sv`, `t_n5`): noi 1, Icarus 0 (il confronto e' `x`, si prende l'`else`). Nessuna NOTE. Il rilievo F6 della diciannovesima lettura e' chiuso solo per le costanti del modulo.
- `y1[cp::C.lo +: 2] <= d` con `logic [6:2] y1` e `C.lo` = 1 (`ac.sv`, `t_ca`): il bit 2 deve prendere `d[1]`, in ogni Verilator e da noi resta com'era (`1e` invece di `1f`). Nessuna NOTE; con `cp::LO` (`t_cb`) e con `1` (`t_cc`) c'e'.
- **Causa.** Le prime due sono quella di F1; nella terza `value` non sa leggere il campo di una costante. **Correzione (non provata):** quella di F1, e in `value` i campi delle `LPARAM`.

## F4. MEDIO, nato con l'ultima modifica: tempo di `narrow` - `tools/tm.py`, `tmp/fam_slice*.sv`

Un modulo con 16 parametri `logic [31:0]` e N istanze scritte una per una, `.A0(BASE + 32'h40)` ecc. (codice come quello che esce da un generatore di registri). Secondi di processore dei soli avvisi:

| istanze | 200 | 400 | 1.000 |
| --- | --- | --- | --- |
| oggi | 4,3 | 12,5 | 74,2 |
| commit b4d79c16 | non misurato | 2,3 | non misurato |

La traduzione resta sotto 4 s. Con 1.500 istanze e 3 parametri: 30 s (750: 9,3 s).
- **Causa** (profilo con 750 istanze, `tools/prof.py`): `declared` da' un tipo per ogni copia del modulo, e ogni istanza si confronta con i tipi di tutte: 1.125.000 chiamate di `look`. Anche `listed` fa lo stesso giro (14 s sotto il profilatore).
- **Correzione (non provata):** in `declared` tenere una volta sola i tipi con la stessa forma (larghezza, dimensioni, segno).
- MEDIO: sopra il minuto solo con circa 1.000 istanze scritte a mano o da un generatore; in un `generate for` l'istanza e' una sola.

## B1 e B2. BASSI

- **B1.** `tools/fam.py calls N`: N processi scritti uno per uno, ognuno chiama un `task` e scrive `r[i]`. Traduzione: 250 1,2 s; 500 3,3 s; 1.000 17,8 s; 1.500 35,9 s. Nel profilo quasi tutto e' `schedule.done`, che per ogni processo passa tutte le variabili di servizio dell'array. Con `if (we && a == i) r[i] <= d` al posto del `task`: 2.000 righe 6,9 s.
- **B2.** `v1.sv`, `t_v1`, con nello stesso file un `package pc` mai usato che contiene `U + S**2`: esce l'avviso sulla potenza. `used` toglie i moduli che non servono, non i package. Non porta variabili, non scusa niente.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Circa 300 circuiti scritti a mano (`findings/`, 32 file), quasi tutti con il valore giusto scritto accanto e giudicati con `FRONT_PLAIN=all`; Icarus dove li accetta. Giusti fuori dai rilievi: larghezze e segni nei posti dove il conto sta da solo (indici, spostamenti, condizioni, concatenazioni, porte, argomenti, `return`), precedenze, `case`/`casez`/`casex`, `enum`, `union`, `struct`, vettori con indici negativi o crescenti, porte di array al contrario, istanze in fila, porte logiche, primitive, tre stati, interfacce con `modport` e in fila, `bind`, parametri di tipo, funzioni costanti (14, contro le stesse funzioni con ingressi veri), numeri con la virgola nei parametri, stringhe, `disable`/`break`/`continue`, variabili statiche, funzioni con effetti dentro `&&` e `||`, FIFO fra due clock, porte di clock, clock scelti, contatori a cascata, JTAG, UART, skid buffer, CSR, cache a due vie, ALU e piccolo RISC-V, CRC, arbitri, memoria a due clock, handshake fra clock.
- Scritture a indice troppo largo in 14 posti diversi, array riscritti da se' stessi in 6: l'avviso c'e' sempre.
- Prove del progetto con semi nuovi: `standard_check.py` 200 circuiti per ognuno dei nove tipi, piu' 500 per `place`, `call`, `list`, `index`: 0 senza avviso. `typed_check.py` circa 450 circuiti: nessun valore sbagliato. `fuzz.py` 60 circuiti per `r_whole`, `r_forms`, `r_const`, `r_empty`: 223 uguali, 16 due risposte con l'avviso, 1 senza riferimento.
- Circa 30 famiglie mie per il tempo (register file, CAM, crossbar, array sistolico, CSR, ROM, interfacce in fila, porte di clock, moltiplicatori...), le piu' grandi fra 128 e 1.500: lente solo F4 e B1.
- La tabella delle righe dei file nel piano (sezione 2) e' giusta.

NON verificato:
- Il testo dello standard: le clausole sono citate a memoria. Per F1 e per due forme di F3 c'e' anche Icarus; la terza di F3 (`t_ca`), `t_aa` e l'elenco di F2 (`t_r3`) hanno solo il conto a mano.
- Casi noti, `variants.py`, `past_end.py`, `scale.py`, `mutants.py`, `guarded.py`, le corse su GitHub e i loro numeri: non lanciati.
- `cxx.py`, `moment.py`, `early.py`, `bench.py`, `check.py` e gran parte di `netlist.py`: non letti riga per riga. Non ho cercato a fondo se il giudice scusa una differenza vera.
- La correzione di F1 sui casi noti; le correzioni di F2, F3, F4: non provate.
- `calls` con 1.500 copie: gli avvisi non hanno finito negli 80 s dati in tutto (macchina carica); con 1.000 copie sono 3,8 s. `divs` con 1.500 divisioni: avvisi 20 s, crescita non studiata.

Dubbi, non contati: `8'(a + b)` con `a` e `b` di 4 bit tiene il riporto in Verilator, da noi e in Icarus (lo standard si puo' leggere in due modi); `logic q[N + N]` con `N` di 4 bit (Icarus 8 posti, noi 24): lo standard non mi pare chiaro; `$rose(a[k])` con `k` dichiarata in un blocco senza `automatic`: per lo standard e' `x`.

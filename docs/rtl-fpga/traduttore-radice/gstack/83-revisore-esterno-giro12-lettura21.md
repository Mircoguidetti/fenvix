> **Ventunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0cc45a8`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass21/reviewer_b/`.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 1 BASSO

# Lettura 21, giro 12: lettore B (esterno), commit b0cc45a8, 26/12/2026

Nessun valore nostro diverso da tutti i Verilator, nessun guasto, nessuna fermata nuova su codice comune. I rilievi sono avvisi che mancano, più un tempo.
F1 e F2 stanno nel codice dell'ultima modifica: la regola di `unique if` c'è, ma riconosce come "la stessa cosa" cose diverse, e allora tace.

| N. | Voto | Cosa succede | Dove (`front/standard.py`) | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | `unique if` con due condizioni vere insieme: **nessun avviso** se le due condizioni guardano pezzi di larghezza diversa che partono dallo stesso bit (`op[1:0]` e `op[3:0]`), lo stesso segnale di due interfacce o di due istanze (`a.sel`, `b.sel`), o due funzioni diverse con lo stesso argomento. Verilator e noi: nessun ramo; lo standard: il primo | `same` (818), usata da `alone_true` (512) | **sì** (regola nuova, chiusa a metà). Lo stesso `same` fa tacere anche due regole vecchie |
| F2 | MEDIO | Uscita di un `task` statico scritta in un ciclo che salta dei posti (`i=i+4`), o in un ciclo dentro un altro che può fare zero giri: la regola crede che sia scritta tutta e tace. Lo standard tiene il valore della chiamata prima, noi 0 | `unset`: `bits` (passo del ciclo) e il ramo `LOOP` di `run` | **sì** |
| F3 | MEDIO | `assign y = a.v & b.isv();` e `always @* y = a.d ^ b.get();` con due istanze della stessa interfaccia: manca l'avviso "funzione che legge altre variabili da sola" (senza `a.` c'è) | `hidden` | no |
| F4 | MEDIO | `w === 1'bz` e due `assign` sullo stesso filo: l'avviso sparisce se un **altro modulo** ha un filo con lo stesso nome che può essere `z`, o che ha un `pullup` | `pulled`, `open_`, `target`: confronto per nome | no |
| F5 | BASSO | Il tempo della regola `unique if` cresce con il quadrato delle condizioni: 200 rami da 8 confronti 9 s, 300 rami 21 s (lo stesso con `if` semplice: 2,4 s) | `alone_true` | **sì** |

Per rifare: `source /tmp/rev_g21_b/env.sh`, poi
- `python3 -I check.py FILE TOP - clk=2` (con `FRONT_PLAIN=all` dove scritto);
- `python3 -I /tmp/rev_g21_b/tools/vals.py FILE TOP "a=1 b=2;a=3"`: le uscite di quattro Verilator (normale, -O0, -O3, --public-flat-rw) e di Icarus. Gli ingressi sono in esadecimale;
- `python3 -I /tmp/rev_g21_b/tools/ye.py FILE:TOP`: nella nostra traduzione, `y` (la forma) contro `e` (il valore giusto scritto senza dubbi), e gli avvisi.

## F1. ALTO: `unique if`, l'avviso manca quando `same` scambia due cose diverse per una

`findings/u2_d/t_uw.sv`:
```systemverilog
module t_uw(input clk, input [7:0] op, output logic [3:0] y, e);
  always_comb begin
    unique if (op[1:0]==2'b11) y=1; else if (op[3:0]==4'h7) y=2; else y=3;
  end
  always_comb if (op[1:0]==3) e=1; else if (op[3:0]==7) e=2; else e=3;
endmodule
```
```
FRONT_PLAIN=all python3 -I check.py findings/u2_d/t_uw.sv t_uw - clk=2
  -> 0 differenze (2 registers, 0 memories, 29 operations, ...)      nessuna NOTE
tools/vals.py findings/u2_d/t_uw.sv t_uw "op=0;op=7;op=4;op=7;op=13"      (uguale nei quattro Verilator)
  op=00 y=3 e=3 | op=07 y=3 e=1 | op=04 y=3 e=3 | op=07 y=3 e=1 | op=13 y=1 e=1
```
Con `op = 7` le due condizioni sono vere insieme. Lo standard (IEEE 1800, 12.4.2) segnala la violazione ma esegue il primo ramo: `y = 1`. Verilator e noi non eseguiamo niente e resta il valore di prima (3).
È lo stesso difetto che la ventesima lettura ha votato ALTO (A1, `gstack/79`) e che `CONSEGNA.md` (causa 104) dà per chiuso ("tace dove le condizioni si escludono da sole": qui non si escludono, e tace lo stesso).

Le altre forme, stesso esito (0 differenze, nessuna NOTE, `y` diverso da `e`):

| Circuito | Condizioni | `y` sbagliata rispetto allo standard (su 640 tick) |
| --- | --- | --- |
| `u1_d/t_uif2` | `a.sel==0` / `b.sel==1`, due porte della stessa interfaccia | 22 |
| `u1_d/t_uif`, `t_uif3` | `a.valid` / `!b.valid`; `p[0].valid` / `!p[1].valid` | 91, 91 |
| `u1_d/t_ufun` | `cls(op)==0` / `grp(op)==1`, due funzioni diverse | 30 |
| `u1_d/t_uhier` | `u0.q` / `!u1.q`, due istanze dello stesso modulo | 106 |
| `u2_d/t_ucst` | `2'(a)==0` / `3'(a)==4` | 55 |

Con `t_uif2` e `t_ufun` i quattro Verilator sono stati eseguiti: tutti danno `y=3` dove lo standard vuole 1.

**Perché.** `same(a, b)` dice "due espressioni con lo stesso testo" ma guarda solo il tipo del nodo, `varp`, e il nome delle sole costanti. Nell'albero del passo `width`:
- la larghezza di un `SEL` sta in `widthConst`, che non è un figlio: `op[1:0]` e `op[3:0]` risultano uguali;
- un `VARXREF` ha lo stesso `varp` per tutte le istanze: a distinguerle è `dotted` (`p__BRA__0__KET__`, `u0`);
- due `FUNCREF` si distinguono per `name`/`taskp`, che non si guardano.
`apart_` allora crede che la stessa cosa valga due numeri diversi, e conclude che le condizioni si escludono.

La stessa `same` spegne altre due regole:
- `u2_d/t_uassign.sv`: `assign w = f(a); assign w = g(a);`: manca "a wire with more than one `assign`";
- `u2_d/t_uiff.sv`: `always @(posedge clk iff f(en) or posedge clk iff g(en))` con `g = !f`: per lo standard scrive a ogni fronte, i quattro Verilator solo con `en=1` (`en=0 a=6` -> `y=5`), manca "a process that starts twice on the same signal".

**Correzione (provata nella mia copia, poi tolta):** in `same`, confrontare anche `name`, `dotted`, `widthConst`, `taskp`:
```python
if a["type"] != b["type"] or any(a.get(k) != b.get(k) for k in ("varp", "name", "dotted", "widthConst", "taskp")): return False
```
Con questa riga tutti i circuiti qui sopra hanno l'avviso, e quelli dove le condizioni si escludono davvero (`v1_d/t_uc6`, `t_uc7`, `t_uc8`) continuano a non averlo. Non ho rifatto l'elenco dei casi noti con la modifica. Manca anche una forma in `standard_check.py path`: condizioni con pezzi di larghezza diversa, interfacce, funzioni.

## F2. MEDIO: uscita di un `task` statico, ciclo che salta dei posti o che può non girare

`findings/o1_d/t_o1.sv`:
```verilog
task sp(input [7:0] x, input m, output [7:0] r); integer i; begin
  for(i=0;i<8;i=i+4) r[i+:2]=x[i+:2];
  if(m) r[3:2]=x[3:2];
  if(m) r[7:6]=x[7:6];
end endtask
always @(posedge clk) sp(a,c,y);
```
```
FRONT_PLAIN=all python3 -I check.py findings/o1_d/t_o1.sv t_o1 - clk=2   -> 0 differenze, nessuna NOTE
tools/vals.py findings/o1_d/t_o1.sv t_o1 "a=ff c=1;a=0 c=0"
  quattro Verilator:  y=ff, poi y=00       Icarus:  y=ff, poi y=cc      (e, scritto a mano: ff, cc)
```
Il task è statico: `r[3:2]` e `r[7:6]` non scritti valgono ancora 1 dalla chiamata prima. Anche `findings/t_step.sv` (`i=i+2`).
`findings/t_o3b.sv`: `while(j!=0) begin for(i=0;i<4;i=i+1) r[i]=x[i]; j=j-1; end`, con `j` che parte da un ingresso: con 0 giri `r` non è scritto. Nostro 0, giusto il valore di prima (157 tick su 640), nessuna NOTE.

**Perché.** `bits` prende tutti i posti da `low` a `high` come se il ciclo li toccasse tutti: `w.turns` tiene solo il più piccolo e il più grande, non il passo. E in `run` il ramo `LOOP` prende per buono quello che il ciclo scrive se **qualunque** cosa al suo interno è in `turns`, anche se è il contatore di un ciclo più interno.
**Correzione.** Contare come scritti solo i posti di un ciclo con passo 1 (o tenere il passo in `turns`), e chiedere che sia il contatore di *quel* ciclo a essere conosciuto. Altrimenti `have` resta quello di prima, e l'avviso esce.
MEDIO e non ALTO: serve un `task` statico che lascia dei bit non scritti con un ciclo a passi, non è codice comune.

## F3. MEDIO: funzione di un'interfaccia, con un'altra istanza della stessa interfaccia nella stessa riga

`findings/h1_d/t_h3.sv`:
```systemverilog
interface bi; logic v; logic [3:0] d; ... function automatic logic [3:0] get(); return d+1; endfunction endinterface
bi a(), b(); assign a.d=v; assign b.d=w;
always @* y = a.d ^ b.get();
```
```
python3 -I check.py findings/h1_d/t_h3.sv t_h3 - clk=2   -> 0 differenze, nessuna NOTE
tools/vals.py findings/h1_d/t_h3.sv t_h3 "v=1 w=1;w=2;w=3;v=2"
  quattro Verilator:  3 2 5 6        Icarus:  3 3 3 6
```
Per lo standard `always @*` non sente ciò che una funzione legge da sola: quando cambia solo `w`, `y` resta 3. Senza `a.d ^` (`t_h5`) l'avviso c'è. Lo stesso con `assign y = a.v & b.isv();` (`t_h1`, `t_h4`: nessuna NOTE; `t_h2`, senza `a.v &`: NOTE).
Il valore dello standard per `t_h3` lo dà Icarus. `t_h1` e `t_h4` Icarus non li esegue: lì ho provato solo che l'avviso manca.
**Perché.** `hidden` mette in `own` i `varp`: `a.d` e `b.d` hanno lo stesso, quindi `d` risulta già letta dal processo. **Correzione:** nell'insieme `own` mettere (`varp`, `dotted`), e non togliere una variabile di interfaccia letta da una funzione.
MEDIO: succede solo se tutto ciò che la funzione legge è letto, nella stessa riga, da un'altra istanza.

## F4. MEDIO: avvisi che spariscono per un nome uguale in un altro modulo

`findings/n1_d/t_n1.sv`: il modulo `ta` ha `wire w; assign w = oe ? d : 1'bz;`, il modulo `tb_` ha un altro `w`: `wire w; assign w=d; assign y = w === 1'bz;`.
```
python3 -I check.py findings/n1_d/t_n3.sv t_n3 - clk=2   (solo tb_)      -> NOTE a comparison with z ...: line 2
python3 -I check.py findings/n1_d/t_n1.sv t_n1 - clk=2   (tb_ e anche ta) -> la NOTE sulla riga 2 non c'è più
python3 -I other_simulator.py findings/n1_d/t_n1.sv:t_n1  -> y2: Icarus 0, ours 1
```
In `t_n1` resta un avviso, ma parla della riga 1, cioè dell'altro modulo.
Allo stesso modo `t_n2`: due `assign` sullo stesso filo `w` nel modulo `pb` (`t_n4`: la NOTE c'è) non hanno più l'avviso se un altro modulo ha un `w` con un `pullup`.
**Correzione:** `pulled`, `supply`, `open_` e `target` devono contenere `varp`, non `name`.

## F5. BASSO: tempo della regola `unique if`

`tools/gent.py` scrive `findings/tm1.sv` (300 rami, ognuno `a==.. || a==.. ...` con 8 confronti). `tools/tt.py FILE t`: 100 rami 2,2 s; 200 rami 9,2 s; 300 rami 20,9 s; gli stessi 300 con `if` semplice 2,4 s. Con il misuratore acceso, su 200 rami, 31,6 s su 34,8 sono in `alone_true`.
**Correzione:** calcolare `facts` una volta per condizione, fermarsi al primo paio trovato, e per le condizioni "x uguale a una costante" usare un insieme di numeri.

## Cosa ho verificato / cosa NON ho verificato

Verificato: 223 circuiti miei (una decina li rifiuta Verilator o li fermiamo noi), più 60 di `r_whole` (59 uguali, 1 due risposte con avviso) e 60 di `r_const` (58 uguali, 2 che Verilator rifiuta), seme 1290000000. Dove si può, ogni circuito è confrontato con Icarus o ha accanto il valore giusto scritto in un altro modo. Senza altri rilievi:
- larghezza e segno: porte, conversioni, `case`, elementi di vettori e struct, `enum`, potenze, spostamenti, conti oltre 64 bit;
- parametri: senza tipo, con il segno, con la virgola, testi, `type`, struct, array, da package, `bind`, `defparam`, ricorsione, più istanze con lo stesso numero ma tipo diverso;
- `casez`, `==?` e `inside` con costanti che hanno `z` o `x` in parametri, pezzi, funzioni; `unique`, `unique0`, `priority`, `full_case`, `parallel_case`;
- `{<<{}}` a sinistra e a destra, vettori crescenti e con posti negativi, array a rovescio, `foreach`, `break`, `disable`;
- funzioni che cambiano variabili dietro `&&`, `||`, `->`; variabili statiche con un valore iniziale; `$past` e `$rose` su due interfacce o due istanze;
- circuiti interi: FIFO (anche con due clock), macchina a stati, arbitro, divisore, CRC, LFSR, registro con byte enable, skid buffer con interfacce, porta di clock, scambio fra due clock, SPI, DDR, clock diviso per 3, contatore a cascata (questi con due o più clock, o con reset asincroni, anche contro `-O0`): 0 differenze;
- tempi della sola traduzione: 400 interfacce in fila 1,9 s, 1.500 voci di `casez` 1,0 s, struct di 300 campi 1,9 s, 1.024 copie in 10 livelli 5,1 s, 300 registri di 64 bit con 8 byte enable 10,4 s, 600 28 s.

Letto: `standard.py` (le funzioni una per una; le righe più lunghe solo in parte), il diff dell'ultima modifica solo in parte, `other_simulator.py`. Il numero di righe delle prove in `PIANO.md` (2.980) è giusto.

NON verificato: `cxx.py`, `early.py`, `schedule.py`, `moment.py`, `netlist.py` ed `execute.py` non li ho riletti riga per riga; il giudice (`bench.py`, `check.py`) non l'ho attaccato con errori messi apposta; l'elenco dei casi noti non l'ho rifatto; i numeri delle corse su GitHub scritti nei documenti non li ho ricontrollati. I circuiti dove Icarus non legge la sintassi e senza `e` accanto sono confrontati solo con Verilator.

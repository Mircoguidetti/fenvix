> **Ventunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0cc45a8`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass21/reviewer_c/`.

NON PULITO: 0 CRITICO, 4 ALTO, 6 MEDIO, 1 BASSO

# Lettura 21, giro 12: lettore C (quello che sta fra le parti)

Codice letto: `b0cc45a8`. Circuiti in `/tmp/rev_g21_c/findings/`. Nessun nostro valore diverso da tutti i Verilator. I rilievi sono avvisi che mancano, un tempo e due regole applicate in un posto solo.
Un circuito si prova con: `. /tmp/rev_g21_c/env.sh; FRONT_PLAIN=all python3 -I check.py FILE TOP - clk=2`. I Verilator senza banco: `ALL=1 tools/four.sh FILE TOP "a=1;a=2" USCITE` (normale, -O0, -O3, --public-flat-rw, --no-assert). Icarus: `python3 -I other_simulator.py FILE:TOP`.

| n | voto | cosa | circuiti | riga di `front/standard.py` | nato con l'ultima modifica |
|---|---|---|---|---|---|
| F1 | ALTO | `unique if`: l'avviso manca se le due condizioni guardano pezzi di larghezza diversa dello stesso segnale, due istanze o interfacce uguali, o due funzioni diverse | `u2.sv` dec, two, fun, bits_; `x1.sv` arr, sl | `same` (818), usata da `alone_true` (512) | sì (la regola è nuova, `same` è vecchia) |
| F2 | ALTO | uscita di un `task` scritta in un ciclo a una posizione che dipende da un ingresso (`w[k*8 + b] = d[b]`): nessun avviso, valore diverso dallo standard | `lane.v` lane; `oc.v` oc; `t1.sv` tj, tk, tm | `unset`, `bits` (538-539) | sì |
| F3 | ALTO | uscita di un `task`: una posizione costante nella metà alta del vettore è presa per un'altra. L'avviso manca dove serve, ed esce dove tutto è scritto | `sel3.v` f1, f2; `lp2.sv` q17, q19; `sel2.v` s1, s2 | `unset`, `bits` (535-539) | sì |
| F4 | ALTO | tempo: 24 `localparam` in fila, ognuno legge due volte quello prima, dati a un parametro senza tipo: 249 s (prima 2,6 s) | `lanes2.sv` | `value` e `worth` (388-411) | sì |
| F5 | MEDIO | altre tre regole confondono due istanze dello stesso modulo o interfaccia (`a.q` e `b.q`) | `ha_j.v` hc, hp; `s1.sv` sd; `m1.sv` mc, me | `hidden`, `partial`, `clash` | no |
| F6 | MEDIO | conto stretto dato a un parametro: se la larghezza non si sa, l'avviso c'è per `a + b` ma non per `(a + b) >> 1` | `kk.sv` m17_0, m22_0; `k3.sv` kc | `look` in `narrow` (228-229) | sì |
| F7 | MEDIO | un `localparam` con lo stesso nome dentro un `generate` nasconde quello del modulo: due avvisi mancano | `ge2.sv` gt, gu; `g1.sv` ge | `constant` (`params`, 177-193) | no per la causa |
| F8 | MEDIO | parametro **con** il tipo, valore negativo con gli stessi bit del default (`parameter int P = 255`, `.P(-8'sd1)`): nessun avviso | `bc.sv` kx, ky, kz; `k2.sv` kb | `defaults` (484): guarda solo quelli senza tipo | regola chiusa a metà |
| F9 | MEDIO | `other_simulator.py` scusa un valore diverso con qualunque avviso: lo stesso difetto appena tolto a `typed_check.py` | `ex.v` | `other_simulator.py`, `one` | no |
| F10 | MEDIO | le regole su `z` cercano i fili per nome in tutto il circuito: un filo con lo stesso nome in un altro modulo spegne l'avviso | `n1.sv` na, nc | `open_`, `pulled` | no |
| B1 | BASSO | due `assign` sullo stesso filo con due campi di una struct: nessun avviso (lo standard dà `x`) | `s1.sv` sf | `same` | no |

## F1. `unique if` (ALTO)

```systemverilog
always_comb unique if (x[1:0] == 2'b01) o = 1; else if (x[2:0] == 3'b101) o = 2; else o = 0;
```
- `check.py`: `0 differenze`, nessuna NOTE. Con x = 0, 5: i cinque Verilator danno `0 | 0`. Lo standard esegue il primo ramo vero: `0 | 1`. Lo stesso `if` senza `unique`, scritto accanto (`right`), dà `0 | 1`.
- `two`: `unique if (a.id == 1) ... else if (b.id == 2)`, con `a` e `b` due porte della stessa interfaccia. Con x = 8, 9: `2 | 2`, giusto `2 | 1`. Nessuna NOTE. Un arbitro si scrive così.
- `fun`: `odd(x)` e `!all1(x)`: con x = 0, 8: `2 | 2`, giusto `2 | 1`. Nessuna NOTE.
- Controprova: con `x[1:0]` e `x[3:2]` la NOTE c'è (`u1.sv`, `ue`).
- **Causa.** `same` confronta tipo, `varp` e figli. Non guarda `widthConst` (la larghezza di un `SEL`), `dotted` (l'istanza) e `taskp` (la funzione). Così `x[1:0]` "è" `x[2:0]`, e i due numeri diversi sembrano escludersi.
- **Correzione provata** (`possible_fix_F1_F5_F6.diff`): confrontare anche quei tre campi. Tutti i circuiti qui sopra prendono la NOTE. Non passata sui casi noti.
- Per `bits_`, `arr` e `sl` ho provato solo che la NOTE manca, non i valori.
- Contro me stesso: Verilator di solito stampa "violated" e si ferma, con `--no-assert` no. È lo stesso caso dell'A1 della ventesima lettura, che era ALTO.

## F2. Uscita di un task scritta in un ciclo (ALTO)

```verilog
task put(input [1:0] k, input [7:0] d, output [31:0] w); integer b;
  for (b = 0; b < 8; b = b + 1) w[k*8 + b] = d[b];
endtask
always @(posedge clk) put(k, d, word);
```
- `0 differenze`, nessuna NOTE. `other_simulator.py lane.v:lane`: `DIFF word at tick 4: Icarus bd21, ours bd00`. I cinque Verilator, con (k,d) = (0,11) (1,22) (3,44): `11 | 2200 | 44000000`; per lo standard i byte non scritti tengono il valore: `11 | 2211 | 44002211`.
- Controprova (`lane1`): `w[k*8 +: 8] = d` ha la NOTE.
- **Causa.** `bits` prende tutto l'intervallo da `low` a `high` come scritto, appena nell'indice c'è una variabile del ciclo, anche se c'è anche un ingresso. Lo stesso errore con un passo di 2 (`i += 2`).
- **Correzione (non provata):** accettare l'intervallo solo se tutte le variabili dell'indice sono in `turns` e il passo è 1; altrimenti 0, cioè "non si sa".

## F3. Posizioni nella metà alta (ALTO)

```verilog
task k(input f, input [7:0] x, output [7:0] y);
  if (f) y = x; else begin y[7:1] = x[6:0]; y[7] = ^x; end      // y[0] non scritto
endtask
```
- `f2`: `0 differenze`, nessuna NOTE. Icarus: `DIFF a at tick 15: Icarus c9, ours c8`. I cinque Verilator, con f=1 x=ff e poi f=0 x=1: `ff | 82`; giusto `ff | 83`, perché `y[0]` resta 1.
- `f3`, senza `y[7] = ^x`: la NOTE c'è.
- **Falso avviso, stessa causa** (`f1`): `y[3:0] = x[7:4]; y[7:4] = x[3:0];` scrive tutto, è codice molto comune, e la NOTE esce.
- **Causa.** `span` legge la posizione costante `3'h7` con il segno: -1. Poi `max(low, 0)` la porta a 0. `y[7]` conta come `y[0]`.
- La trova anche la prova del progetto: `standard_check.py path 1260000002 1260000002` stampa `WITHOUT A REMARK`.
- **Correzione provata** (`possible_fix_F3.diff`): se `low == high`, togliere il segno. `f1` perde la NOTE, `f2`, `q17`, `q19` la prendono; 600 circuiti di `path`: 0 senza avviso (prima 1).

## F4. Tempo (ALTO)

`lanes2.sv`: otto linee, ognuna con un seme calcolato dal precedente con xorshift (tre `localparam` per seme), dati a `parameter SEED = 1`.
```verilog
localparam logic [31:0] A1 = S0 ^ (S0 << 13), B1 = A1 ^ (A1 >> 17), S1 = B1 ^ (B1 << 5); ...
lane #(.SEED(S1)) u0(...);
```
| linee | 5 | 6 | 7 | 8 |
|---|---|---|---|---|
| `check.py`, secondi | 2,4 | 10 | 41 | **249** |

- Con il codice `7ac722eb`, 8 linee: 2,6 s. Con la macchina occupata da altri lettori, ma la crescita è netta: da 4 a 6 volte per ogni linea in più.
- Il profilo mette 2,19 s su 2,23 in `defaults` -> `value` -> `worth` (5 linee: 187.230 chiamate).
- Anche `(A + (A >> 1))` in fila dato a un parametro più largo: 16 livelli 4,7 s, 18 9,7 s, 20 35 s.
- **Causa.** `value` rifà il conto di ogni `localparam` a ogni lettura, e `worth` richiama `value` con `deep` di nuovo a 8: il limite non ferma mai la catena.
- **Correzione provata** (`possible_fix_F4.diff`): tenere i valori già calcolati. Otto linee: 1,0 s (stesso risultato).
- `scale.py` non la vede: nessuna famiglia ha costanti in fila.

## F5. Due istanze prese per una (MEDIO)

```verilog
leaf a(x, ); leaf b(z, );
function [3:0] f(input [3:0] w); f = w ^ b.q; endfunction
always @* o = f(a.q);
```
- `hc`: nessuna NOTE. Icarus: `DIFF o at tick 1: Icarus 0, ours 3`. Con fili semplici al posto di `a.q` e `b.q` la NOTE c'è (`h1.sv`, `hb`).
- `hp`, `always @(a.q[0] or b.q)`: `DIFF o at tick 19: Icarus 7, ours d`, nessuna NOTE; con fili semplici c'è (`h2.sv`, `hb`).
- `sd`, due `iff` su due interfacce: con x = 1, 2 i Verilator danno `1 | 1`, lo standard `1 | 2`. Con fili semplici la NOTE c'è (`s2.sv`, `sd1`).
- Anche `always_comb` con un `task` (`mc`) e `assign` con una funzione (`me`): NOTE solo con i fili semplici.
- **Causa.** Una variabile è riconosciuta dal solo `varp`, che è uguale in tutte le istanze. **Correzione:** usare la coppia (`varp`, `dotted`) in `hidden`, `reached`, `partial`. Per `clash` basta quella di F1, provata.
- MEDIO perché leggere un'altra istanza dentro una funzione è raro.

## F6. Larghezza che non si sa (MEDIO)

`c #(.P((TT'(200) + 8'd100) >> 1))` con `parameter type TT` e `P` di 16 bit (`m22_0`): Verilator 16 (esadecimale), giusto 96 (300 / 2 = 150). Nessuna NOTE. Senza `>> 1` (`m22_1`) c'è. Lo stesso con `q::en'(200)` (`m17_0`) e con una funzione che ha lo stesso nome in due package e larghezze diverse (`kc`: 39 invece di b9).
- La trova anche il progetto: `standard_check.py name 1260000000 1260000009`, 1.000 circuiti, **3 senza avviso** (due sono questa forma, una è F8).
- **Causa.** `if z is None and x["type"] in GROWS`: `>>`, `/`, `&`, `?:` non sono in `GROWS`, e la riga dopo esce in silenzio.
- **Correzione provata** (stesso file di F1): guardare se dentro c'è un'operazione di `GROWS`. I tre circuiti prendono la NOTE.

## F7. Stesso nome dentro un `generate` (MEDIO)

`localparam logic [7:0] LEN = 200;`, un `generate` con dentro `localparam logic [15:0] LEN = 100;`, e fuori `c #(.P(LEN + LEN))`. `gt`: Icarus 190, noi e Verilator 90, nessuna NOTE. `gu` (`localparam logic ON = 1`, dentro `localparam int ON = 1`, `gate #(.EN(ON))`): Icarus b, noi 1, nessuna NOTE.
- **Causa.** `params` è un dizionario per modulo: vince l'ultimo con quel nome. **Correzione:** seguire i blocchi, o segnare "non si sa" un nome che c'è due volte.

## F8. Uguale al default, parametro con il tipo (MEDIO)

`module c #(parameter int P = 255)` con `.P(-8'sd1)`: Verilator e noi `ff`, Icarus `ffffffff`. `parameter logic [7:0] INIT = 15` con `.INIT(-4'sd1)`: noi `f`, Icarus `ff`. Nessuna NOTE. Lo standard porta il valore al tipo del parametro, con il segno.
- **Causa.** È quella della causa 106 di `CONSEGNA.md`: Verilator confronta i bit e butta il valore. `defaults` lascia fuori i parametri con il tipo.
- **Correzione (non provata):** NOTE se il valore dato è negativo, più stretto del parametro, e i suoi bit sono quelli del default. MEDIO perché serve una coincidenza.

## F9. `other_simulator.py` scusa tutto (MEDIO)

`ex.v` ha il difetto di F5 vicino a un contatore con reset e a un filo `z`:
```
noted ex.v | o at tick 16: Icarus e, ours f | resets that are active when high / a wire that may be left without a value (z)
COUNT other simulator {'noted': 1, 'same': 1}      -> esce con 0
```
Nessuno dei due avvisi parla di `o`. La causa 109 di `CONSEGNA.md` ha tolto proprio questo difetto a `typed_check.py`, con lo stesso avviso sui reset come esempio.
- **Quanto pesa:** una parte su 12 dei casi noti dà 153 `noted` e 614 `same`: circa un quinto dei circuiti confrontati è diverso e scusato senza che nessuno lo guardi. Ho guardato l'elenco degli avvisi e aperto cinque circuiti: non ho trovato un nostro errore nascosto lì.
- **Correzione:** scusare solo con gli avvisi che spiegano una differenza con lo standard, o che nominano la riga o l'uscita; gli altri vanno in `other_known.tsv`.

## F10. Fili cercati per nome (MEDIO)

- `na`: `core` ha `wire io; assign io = a; assign y = (io === 1'bz);`. Un altro modulo, `pad`, ha un filo `io` a tre stati. Con a = 0 noi e Verilator diamo y = 1, lo standard e Icarus 0. Manca la NOTE sul confronto con `z`. Se il filo si chiama `io2` (`nb`) c'è.
- `nc`: due moduli con `wire sda`, uno con `pullup` e uno senza. Manca la NOTE sul secondo, che può restare `z`. Da solo (`ne`) ce l'ha.
- **Correzione:** `varp` al posto del nome in `target`, `open_`, `pulled`, `supply` (come è stato appena fatto per `whole`).

## Cosa ho verificato

- Circa 240 moduli piccoli scritti a mano in `findings/`, non tutti lanciati uno per uno: nessuna "differenza" e nessun guasto su un circuito valido.
- I rilievi F1, F2 e F3 con `-O0`, `-O3`, `--public-flat-rw` e `--no-assert`. F2, F3, F5 (`hc`, `hp`), F7 e F8 con Icarus. F1 e F6 Icarus non li legge: il valore giusto viene dallo stesso circuito scritto senza `unique` (F1) e dal conto a mano (F6).
- `standard_check.py` con semi nuovi: `name` 1.000 circuiti, 3 senza avviso; `path` 700, 1 senza avviso; `place` 100, zero. `other_simulator.py known 5/12`: nessun `DIFF`.
- `unique if` con 400 rami: 2,8 s.
- Numeri dei documenti giusti: 15.749 casi noti, i 1.420 nuovi con i loro esiti, 42 famiglie, 2.980 righe di prove, undici tipi.
- `$past` e `$rose` su due istanze: giusti. Costanti da package, struct, array, `enum`, `union`, vettori a più livelli: la NOTE c'è.

## Cosa NON ho verificato

- Le correzioni non sono passate sui casi noti; quella di `F2`, `F5` (tranne `clash`), `F7`, `F8`, `F9`, `F10` non è provata.
- Il testo dello standard è citato a memoria.
- Non lanciati: `known.py` intero, `variants.py`, `past_end.py`, `typed_check.py`, `scale.py`, `mutants.py`, `fuzz.py`, le corse su GitHub. ChiBench dal posto 4.000 mai aperto.
- I numeri delle corse scritti in `CONSEGNA.md`.

> **Trentatreesima lettura del giro 12 (28/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4496ac3`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 239-247).

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 4 BASSO, 2 AVVISO

| # | Voto | Che cosa | Circuito (in findings/) | Codice |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Porta con un default (`input en = 1'b1`) collegata a una variabile che ha solo il valore della dichiarazione (`logic off = 1'b0;`): il Verilator del cliente usa **per sempre** il default, noi il valore giusto. Nessuna NOTE. Nato con le ultime correzioni | `e/w_en.sv`, `b/const_decl.sv`, `b/out_parent.sv` | netlist.py, ultima riga di `shared_starts` |
| 2 | ALTO | Crash (TypeError) su una scrittura con indice `$signed(a[n +: 3])`. Nato con le ultime correzioni | `d/crash_slice.sv`, `r/slice_write2.sv` | execute.py:414-415 (`wraps`) |
| 3 | AVVISO | Vettore che comincia sotto lo zero (`[7:-8]`), indice `(i + n) >> 1`: valore non dello standard, uguale in tutti i Verilator, nessuna NOTE (con `[16:1]` c'e') | `f/below_zero.sv` (`f/above_zero.sv`) | standard.py, `moved` (solo SUB) |
| 4 | AVVISO | La NOTE "a cast to some bits..." sparisce quando il modulo e' li' due volte, con larghezze diverse | `f/two_widths.sv` (`f/one_width.sv`) | standard.py, `again` (`made` per posizione) |
| 5 | BASSO | NOTE falsa "a read at a number..." dove la parte non si prende mai: `i > 0 && v[i-1]`, `if (i == 0) .. else o = v[i-1]`, `case (i)` | `tools/t3.txt`, 28 righe | standard.py, `dropped` (solo `?:`) |
| 6 | BASSO | NOTE falsa "a cast to some bits of something with a sign" su `y[3'(d / z)] <= ..` senza nessun segno | `k/again_u.sv`, `k/again_u3.sv` | standard.py, `recast` |
| 7 | BASSO | NOTE falsa "an index with more bits" su `m[f[1].i]`, `m[f[c].i]`, `m[$signed({c, n})]` dentro `if (idx >= 0 && idx < N)` (e a volte su un campo semplice, `f.j`) | `tools/t5.txt`, righe `gbit`/`garr` | execute.py `wraps` |
| 8 | BASSO | NOTE sulle porte collegate anche quando la porta con default e' legata a un ingresso del circuito e nessuno parte da lei: nessun Verilator e' diverso | `f/default_input.sv` | netlist.py `shared_starts`, `root in self.inputs` |

## 1. ALTO: il default della porta vince per sempre, senza NOTE

    module s(input clk, input [3:0] d, input en = 1'b1, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
    module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); logic off = 1'b0; s u(.clk, .d, .en(off), .q(o)); assign n = 0; endmodule

`FRONT_PLAIN=all python3 -I check.py findings/e/w_en.sv t - clk=2`:

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output o: ours 0x0, Verilator 0x7 (251 in all)

- Valore giusto: il nostro. `en` e' collegato a `off`, che vale 0: il default di una porta conta solo quando la porta non e' collegata. Icarus 12 da' il nostro valore (`other_simulator.py`: same). Il Verilator del cliente fa di `off` e `en` una variabile sola, e il default, scritto per ultimo, resta: il registro si carica quando non deve.
- Non e' solo un valore all'inizio: la differenza dura per tutta la prova.
- 17 forme su 27 di `tools/e.txt` lo hanno: variabile di un `package`, uscita di un'istanza che nessuno scrive, `bit`, array, 100 bit, `struct`, `enum`, un bit, due istanze, due livelli, `generate`, registro con `if (EN)` ed EN = 0, clock fermo, latch chiuso.
- Stessa causa con un'uscita: `out_parent.sv` (`logic w = 6` collegata a un'uscita che nessuno scrive): noi 0, Verilator 6; la NOTE che c'e' ("nothing gives a value") non la spiega.
- Prima c'era: con il traduttore di prima (`base/`) `const_decl` e `out_parent` danno "VERILATOR HA DUE RISPOSTE", con la NOTE.
- Causa: `shared_starts` tiene solo i gruppi dove la radice e' un ingresso, un registro o un latch. Una variabile che nessuno scrive dopo la dichiarazione non e' nessuno dei tre.
- Correzione provata nella mia copia: `... or root in self.latches or root not in self.by_variable`. Con questa i 6 circuiti riprovati fra quelli sbagliati hanno la NOTE.
- `starts.py` non lo vede perche' non ha una guida "niente", e la porta con default sta sempre dopo un registro. In `tools/starts2.py` ci sono 6 guide nuove: con la correzione 289 circuiti (uno su 8), 0 sbagliati.

## 2. ALTO: crash

    module t(input clk, input [15:0] a, input [2:0] n, input [7:0] d, output [7:0] y);
      logic [7:0] m [0:3];
      always_ff @(posedge clk) m[$signed(a[n +: 3])] <= d;
      assign y = m[a[1:0]];
    endmodule

    GUASTO: TypeError("unsupported operand type(s) for +: 'NoneType' and 'int'") wraps:415 < array:374 < assign:727

- Con il traduttore di prima: 0 differenze, con la NOTE giusta. Succede anche con `signed'(a[n +: 3])` e su un bit di un vettore (`slice_write2.sv`).
- Causa: `signed_bits` da' `(None, 3)` quando il primo bit cambia; `bits == (low := number(..), bits[1])` e' vero perche' anche `low` e' None, e poi si fa `None + 3`.
- Correzione provata: aggiungere `bits[0] is not None`. Le 378 righe di `tools/t5.txt` passano, nessuna NOTE mancante.

## 3. AVVISO: vettori che cominciano sotto lo zero

`wire [7:-8] v = a; assign y = v[(i + n) >> 1];` con i e n di 4 bit. Per lo standard l'indice ha 4 bit (9 + 9 e' 2, poi 1). `check.py`: 0 differenze, nessuna NOTE. `other_simulator.py`: `y at tick 34: Icarus 1, ours 0`. Lo stesso con `[16:1]` ha la NOTE.
Causa: Verilator qui scrive `ADD(indice, ?32?h8)` e `moved` guarda solo `SUB`. Anche in scrittura, con `/`, `%`, `>>>` e negli array (`logic [3:0] w [7:-8]`): 36 righe MISSING su 490 di `tools/t2.txt`. Correzione: accettare `ADD` con una costante `?32?h`.

## 4. AVVISO: due copie con larghezze diverse

`function f(p); return p + W'(K >>> 1);` con K = -3, usata in un `localparam` e nel circuito. Con W = 16 e W = 8 insieme: noi e tutti i Verilator y16 = 7ffe, Icarus e lo standard fffe, nessuna NOTE. Togliendo la copia W = 8 (`one_width.sv`) la NOTE c'e'.
Causa: in `again` `made` e' per posizione nel testo. La copia W = 16 e' gia' diventata un numero, resta solo l'operazione di quella W = 8, che ha il segno, e si crede che valga per tutte. C'era anche prima. Correzione: se i nodi trovati sono meno delle copie, usare `twice`. 12 righe di `tools/t7.txt`.

## 5-8. BASSO

Circuiti ordinari dove la NOTE non serve (vedi tabella). La 5 e' la piu' comune: catene in un `generate` con `if (i == 0) ... else ... v[i-1]`; l'ultima lettura ha corretto solo la forma con `?:`.

## Cosa ho verificato / cosa NON ho verificato

Verificato (tutto lanciato; numeri contati dai registri in `tmp/`):
- circa 900 circuiti scritti da me e giudicati con `check.py` e tutti i modelli (`tools/a` ... `w.txt`): valori all'inizio, porte con default, interfacce, package, `generate`, liste di segnali, ordine dei processi, letture e divisioni che non cambiano mai, in 12-16 posti del linguaggio. Dal circuito `e.txt` in poi, con le due correzioni nella mia copia: i difetti 1 e 2 sono stati rifatti sul codice originale;
- circa 6.800 righe di tabella con il valore giusto accanto (`tools/t1` ... `t11.txt`): indici, segni nei `case` (1.650 righe, nessuna sbagliata), cast, letture e scritture in parte fuori (600 righe, nessuna NOTE mancante), 13 regole per 52 posti, due copie con parametri diversi. In `t10.txt` escono 36 MISSING: quelli con `X` minore di 16 sono un mio errore nel valore scritto accanto (Icarus da' il valore del traduttore), gli altri sono il numero 4;
- 12 famiglie di circuiti per i tempi: nessuna lenta (una si ferma, con un messaggio che il piano elenca);
- errori messi apposta in un circuito con 32 confronti diversi: nessuno non visto fra quelli provati, 4 visti solo con piu' tick (la prova e' finita per tempo, prima dei 110 previsti);
- 300 circuiti a caso di 6 generatori (`zd_ini`, `zd_ini2`, `m_rows`, `zd_hier`, `i_early`, `s_idle`): nessun esito sbagliato.

NON verificato: la lista intera dei casi noti; `blind.py` intero; le regole con due clock e latch in fila oltre a poche forme; i casi `undriven_gen`, `undriven_sens` e `unord_*` di `tools/u.txt` (tempo finito); se il numero 1 capita in codice vero di altri (non l'ho cercato); le correzioni proposte sulla lista dei casi noti.

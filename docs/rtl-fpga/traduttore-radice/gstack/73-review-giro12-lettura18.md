> **Diciottesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `3ee90d10`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass18/reviewer_a/`.

NON PULITO: 0 CRITICO, 4 ALTO, 4 MEDIO, 0 BASSO

Lettore A, diciottesima lettura del giro 12. Codice letto: `3ee90d10` (prima `git diff 9582833d..HEAD`, poi parti del resto). Tutto è in `/tmp/rev_g18_a`.
**Nessun valore nostro diverso da tutti i Verilator, nessun guasto, nessun tempo di minuti.** I rilievi sono tutti avvisi che mancano (più uno falso), quasi tutti in correzioni della diciassettesima lettura chiuse a metà.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Bit letti oltre la fine di un vettore **fino a 64 bit**, posizione costante: se nel circuito c'è qualcosa che ferma l'albero di `-O0`, nessun avviso. Due risposte | `netlist.py:352` (`* (... > 64)`) | sì: tolto il limite in `execute.py:414`, rimasto qui |
| F2 | **ALTO** | Stessa lettura, ma il risultato va su un'uscita più stretta: nessun avviso. Due risposte | `netlist.py`, `unfolded`, `x + b <= size` | no, causa 71 chiusa a metà |
| F3 | **ALTO** (forma rara) | Posizione scritta come numero, `localparam` o indice di `generate` (`k[i*4 +: 8] + 1`, con `k` costante), e `n / n` con `n` = 0: nessun avviso. Due risposte | `netlist.py`, `unfolded`, `moves` / `lost` | no, cause 71 e 83 chiuse a metà |
| F4 | **ALTO** | `case (t - set) inside` con una voce senza segno: numeri negativi nella riga sbagliata, in tutti i Verilator e da noi. Nessun avviso | `standard.py`, riga di `choices` (`signed(t.wide, n["exprp"][0])`) | sì: la regola è nuova, lascia fuori le espressioni |
| F5 | MEDIO | `a inside {16'd240, 3}` e `(a - b) inside {8'd200, ...}` con numeri con il segno: nessun avviso | `standard.py`, ultima riga del ciclo su `t.wide` | no, chiusa a metà |
| F6 | MEDIO | `repeat ((a + b) >> 1)`, `/ 4'd3`, `% 4'd5`, `a ** 2`: nessun avviso | `standard.py`, `counts` e `own_width` | sì, regola nuova chiusa a metà |
| F7 | MEDIO | `u - -(x**2)`, `u + ~(x**2)`, `u + (x**2 <<< 1)` con `x` con il segno: nessun avviso | `standard.py`, `UNSIGNED_TOO` | sì, regola nuova chiusa a metà |
| F8 | MEDIO | Avviso **falso** "logic that never changes" su un decodificatore di indirizzi con due confronti; può scusare una differenza | `netlist.py`, `fixed` / `numbers_in` | sì, chiusa a metà |

Per rifare: `. tools/env.sh` (mette `FRONT_PLAIN=all`), poi `python3 -I $F/check.py FILE TOP - clk=2`. `tools/vals.py FILE TOP "ingressi;ingressi" USCITE` stampa le uscite di quattro Verilator senza il banco del progetto.

## F1. ALTO: avviso perso sui vettori fino a 64 bit - `findings/n/t_k3.sv`, `t_k6.sv`

```verilog
module t_k3(input clk, input [7:0] a, output [7:0] o, output logic [7:0] q);
  wire k = 1; wire h = ~k; initial q = h ? 5 : 1; always_ff @(posedge clk) q <= q + a;
  wire [19:0] m = '1; wire [4:0] n = 18; assign o = ~m[n +: 4];
endmodule
```
```
check.py: DUE RISPOSTE SENZA AVVISO: output o: ours 0xf0, Verilator 0xfc (300 in all; NOTE an `initial` that reads a wire that never changes ...)
vals.py, o:  normale f0 | -O0 fc | -O3 f0 | --public-flat-rw f0
```
L'unico avviso è su `q`, un altro registro. **Controprova:** senza la prima riga (`t_k4`) l'avviso c'è. `t_k6` è lo stesso con un bit solo (`m[n]`): noi 0, `-O0` ff.
- **Causa.** L'ultimo diff ha tolto `wa > 64` in `execute.py` (la lettura strana si vede anche sui vettori piccoli), ma il ramo `other is None` di `unfolded` ha ancora `["sel"] * (... .width > 64)`.
- **Quanto capita.** Con un generatore mio (`tools/h18.py`, metà dei circuiti con quella prima riga) 9 circuiti su 120.
- **Correzione, provata** in una copia: mettere `["sel"]` senza condizione. `t_k3`, `t_k6` e i 9 circuiti a caso diventano "due risposte" con l'avviso. Non provata sui casi noti.
- **Documenti:** la causa 82 di `CONSEGNA.md` dice che in quel caso "l'avviso esce per prudenza anche per i bit oltre la fine": non è vero fino a 64 bit.

## F2. ALTO: il risultato va su un'uscita più stretta - `findings/u/t_tr1.sv`, `t_tr5.sv`, `findings/r/t_h1.sv`

```verilog
module t_tr1(input clk, input [7:0] a, output [3:0] o);
  wire [4:0] n = 26; wire [31:0] k = 32'hffffffff; assign o = k[n +: 8] + 4'd3;
endmodule
```
```
check.py: DUE RISPOSTE SENZA AVVISO: output o: ours 0x0, Verilator 0x2 (300 in all)        nessuna NOTE
vals.py, o:  normale 0 | -O0 2 | -O3 0 | --public-flat-rw 0
```
- **Causa.** Nell'albero di `-O0` Verilator ha già tagliato la lettura ai 4 bit che servono: `unfolded` vede 26 + 4 <= 32 e dice "dentro". Il Verilator normale ha calcolato prima, con 8 bit: 26 + 8 > 32, quindi `x`, che si mangia tutta la somma. In `t_h1` si legge nell'albero: larghezza 16, scritta 18 (`tools/dbg.py`).
- Con un'uscita di 8 bit o più l'avviso c'è.
- **Correzione (non provata):** prendere la larghezza dal testo, o dall'albero del passo `width`, per lo stesso posto.

## F3. ALTO (forma rara): `-O0` calcola anche lui, ma trova altro - `findings/u/t_li1.sv`, `t_li2.sv`, `t_li3.sv`, `findings/v/t_0h.sv`

```verilog
module t_li3(input clk, input [7:0] a, output [7:0] o [4]);
  wire [15:0] k = 16'hf731; for (genvar i = 0; i < 4; i++) assign o[i] = k[i*4 +: 8] + 1;
endmodule
module t_0h(input clk, input [7:0] a, output [15:0] o);  wire [15:0] n = 0; assign o = n / n;  endmodule
```
```
t_li3: DUE RISPOSTE SENZA AVVISO: output o[3]: ours 0x10, Verilator 0x1       normale 10 | -O0 1 | -O3 10 | --public-flat-rw 10
t_0h:  DUE RISPOSTE SENZA AVVISO: output o: ours 0x0, Verilator 0x1 (300 in all)
```
Nessuna NOTE in tutti e due. `t_li2` è `k[12 +: 8] ^ a`: anche con un ingresso nel conto (noi 72, `-O0` 7d). Lo stesso con un `parameter` (`findings/r/t_h7.sv`).
- **Causa.** L'avviso parte da un'operazione che nell'albero di `-O0` c'è e nel nostro no. Qui non c'è in nessuno dei due (`tools/dbg.py` non trova nessuna `SEL`), oppure la posizione è un numero e `moves` la scarta (`number(...) is None`).
- **Perché rara:** serve che anche il vettore, o il divisore, sia costante. Per lo standard quei bit sono `x`: nessun valore è quello giusto, manca solo l'avviso. Il voto è quello della pagina comune.
- **Correzione (non provata):** cercare queste forme anche nell'albero del testo o di `width` (posizione costante + larghezza oltre la fine; divisore costante 0), non solo per differenza. Oppure confrontare i valori costanti che i due alberi danno alla stessa variabile: sono già tutti e due in memoria, e coprirebbe tutta la famiglia.

## F4. ALTO: `case (espressione) inside` - `findings/F/ctl.sv`, `findings/w/t_1a.sv`, `findings/i/t_c2.sv`, `t_c4.sv`

```verilog
module ctl(input clk, input signed [7:0] t, set, output logic [1:0] zone, same);
  always_comb case (t - set) inside [-128:-1]: zone = 1; [0:9]: zone = 2; 8'd10: zone = 3; default: zone = 0; endcase
  always_comb if ((t - set) inside {[-128:-1]}) same = 1; else if ((t - set) inside {[0:9]}) same = 2;
              else if ((t - set) inside {8'd10}) same = 3; else same = 0;
endmodule
```
```
check.py: 0 differenze (0 registers, 0 memories, 32 operations, 100% of the bits moved)       nessuna NOTE
t = -5, set = 0:   zone = 0, same = 1     in tutti e quattro i Verilator, e da noi
```
**Perché il giusto è 1:** nel `case inside` ogni voce si confronta con `inside`, da sola (IEEE 1800, 12.5.4), e per `[-128:-1]` è tutto con il segno. Lo dice lo stesso Verilator con la catena di `if`.
È il rilievo ALTO della diciassettesima lettura (`gstack/71`, F1), con un'espressione al posto della variabile. Con `case (t)`, `case (-t)`, `case (f(t))`, `case (int'(t))` l'avviso esce; con `t - set`, `t >>> 1`, `t & u` no. `t_1a` è un classificatore di pendenza con registro: con -5 dà 5, il giusto è 2.
- **Causa.** `signed(...)` guarda l'albero dopo il passo `width`, dove Verilator ha già tolto il segno a `SUB`, `SHIFTRS` (diventa `SHIFTR`) e `AND` per colpa di quella voce. Resta solo sulle foglie.
- **Correzione (non provata):** scendere negli operandi (con il segno se lo sono tutti), o guardare il segno nell'albero del testo.

## F5. MEDIO: `inside` con voci di larghezze diverse, o con un'espressione - `findings/j_3.sv`, `j_4.sv`, `findings/w/t_1h.sv`, `t_1i.sv`

`assign z = a inside {16'd240, 3};` con `a` di 8 bit con il segno e `a = f0`: `z = 0` in tutti i Verilator e da noi, nessuna NOTE. Per lo standard è `(a == 16'd240) || (a == 3)`, che nello stesso Verilator dà 1 (`findings/F/hi.sv`). Con `{16'd240}` da solo, o con `{8'd240, 3}`, l'avviso c'è.
- **Causa 1.** La voce più larga del numero ma più stretta di un'altra voce viene allargata e diventa `32'hf0` di un tipo **con** il segno: `signed()` dice sì.
- **Causa 2.** `(a - b) inside {[-10:-1], 8'd200}` con `a - b` = c8, e `(a > b ? a : b) inside {8'hf0, [0:3]}` con f0: 0 invece di 1, nessuna NOTE (`t_1h`, `t_1i`).
- **Al contrario:** `a inside {-8'sd16, 3}` con `a` **senza** segno e uguale a f0 dà 0, lo standard 1 (`findings/j_f.sv`), nessuna NOTE.
- **Correzione (non provata):** leggere segno e larghezza di ogni voce dal testo.

## F6. MEDIO: `repeat` - `findings/F/rep.sv`, `findings/i/t_q1.sv` ... `t_q5.sv`

`repeat ((a + b) >> 1) y = y + 1;` con `a`, `b` di 2 bit: con 3 e 1 noi e tutti i Verilator 2 giri, lo standard 0 (3 + 1 su 2 bit è 0). Icarus: `DIFF ... y at tick 13: Icarus 0, ours 2`. Nessuna NOTE.
Lo stesso con `/ 4'd3` (Icarus 1, noi 6), `% 4'd5` (1, 3), `a ** 2` (1, 9), `>> 2` (2, 6).
- **Causa.** Si guarda solo se il **risultato** esce dai bit, non se esce un conto in mezzo; e `own_width` non conosce le potenze. **Correzione:** guardare `span` di ogni nodo dentro l'espressione, e aggiungere `POW*`.

## F7. MEDIO: potenza sotto `~`, `-` o uno spostamento - `findings/b/t_p2.sv`, `findings/x/t_y1.sv`, `t_y2.sv`

`assign q = u + ~(x**2);` con `x` con il segno e `u` di 32 bit senza: Icarus `ffff8b16`, noi e Verilator `ffffe516`, nessuna NOTE. Lo stesso con `u - -(x**2)` (Icarus `8a15612a`, noi `8a155d2a`) e `u + (x**2 <<< 1)` (`db805c5e`, noi `db80085e`). Con `u + (x**2 + 1)` e `u[0] ? x**2 : u` l'avviso c'è. **Correzione (non provata):** aggiungere `NOT`, `NEGATE` e gli spostamenti (operando di sinistra) a `UNSIGNED_TOO`.

## F8. MEDIO: avviso falso su un decodificatore - `findings/s/t_z5.sv`, `t_z2.sv`, `t_z3.sv`, `t_z6.sv`, `t_z7.sv`

```verilog
logic hit; initial hit = 1'b1;
always @* hit = wr && a[31:12] == 20'h40021 && a[11:0] == 12'h018;
```
NOTE "a variable with a value from an `initial` and another one from logic that never changes: ... t_z5.hit". Non è vero: con `wr` e `a = 40021018` vale 1. L'avviso porta con sé `hit`, e `net.explained({"y"})` è `True` (`tools/expl.py`): una differenza fra due Verilator su `y` sarebbe "due risposte" e non "senza avviso". Non può coprire un errore contro tutti i modelli.
- **Causa.** `numbers_in` dà **lo stesso** numero a tutti gli ingressi: due confronti con numeri diversi non sono mai veri insieme, e nemmeno `a + 5 == 32'hdeadbeef`, `(a ^ K) == 1` o `{a, b} == K`.
- **Correzione:** dove non si è sicuri, provare a rendere vero ogni confronto da solo con i suoi ingressi, o far uscire l'avviso senza variabili ("sembra non cambiare mai").

## Metodo (gstack `review`)

- Letti `SKILL.md`, `gate-integrity.md`, `second-look.md`, `specialists/cross-cutting.md`, `sections/preamble.md`; di `sections/edge-case-audit.md` solo i primi due terzi (la parte su come lanciare Codex); `sections/review-army.md` **non** l'ho aperta: riguarda il lancio di altri agenti, qui vietato. Questa versione non ha una "full review" con tutti gli specialisti.
- **Fatto:** passo 1 (con la base data), passo 3 (tutto il diff di `front/`, tranne `start_from_zero.c`, che non ho letto), le domande di `cross-cutting` fatte da me, "Gate Integrity" a mano.
- **Non fatto, come da consegna:** avvio, telemetria, registro, GitHub, commit, correzioni nel progetto, altri agenti; quindi niente `gstack-gate-diff` né `gstack-review-precision`. Il secondo modello non è stato lanciato: quella copertura manca.
- Pre-Landing Review: 8 issues. Danno che non si può annullare: nessuno trovato. **Gate edits:** in `known.tsv` una riga cambiata (`cv_div_if`, da "no witness" a "two answers"): è scritta in `CONSEGNA.md` e viene dall'avviso nuovo sulla divisione per 0; il circuito non l'ho rifatto. Le altre sono aggiunte.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circa 300 circuiti piccoli scritti a mano** (`findings/`), quasi tutti giudicati con `FRONT_PLAIN=all` e quelli che Icarus accetta anche con Icarus: funzioni e `task` con variabili statiche, ritardi, liste di segnali incomplete, segni e larghezze, porte con il segno, vettori al contrario, `union`, `enum`, interfacce, array di istanze, FIFO, CRC, arbitri, cicli che restano cicli, reset, porte di clock, tre stati, divisioni per 0. 28 hanno il risultato giusto scritto in un secondo modo (`tools/ok.py`): tutti giusti, tranne uno che non ho potuto provare per un errore mio nel file (`t_ifa`).
- **Contro Icarus:** 2.000 circuiti di `r_forms` (semi 1.050.000.000-499 e 1.050.001.000-2.499) e 620 moduli interi di un generatore mio (`tools/g18.py`). 4 `DIFF`, tutti su `(x << c) > g - 3` dentro un `generate`: a mano Icarus tiene i bit di `x` invece di 32, il nostro valore è giusto. Una differenza su un bit letto fuori da un vettore: è il limite scritto nella sezione 3.
- **Giudicati con `-O0`:** 80 moduli di `g18` (tutti uguali) e 500 circuiti di costanti (`tools/h18.py`, `h19.py`, `h20.py`): 17 senza avviso. 9 sono F1; gli altri 8 li ho attribuiti a F2 e F3 (posizione costante, o 0 / 0 e resto per 0 fra costanti) guardando il testo e l'albero, senza ridurli uno per uno.
- **Tempi:** 7 famiglie mie (`tools/fam.py`), fino a 400 pezzi: al massimo 2,6 s di avvisi.
- `known.tsv` ha 12.014 righe, come dice `CONSEGNA.md`.
- **Sospetti caduti:** `always @*` che legge un registro senza un valore suo (per lo standard è `x`); latch aperto da `clk & en` con un ritardo (il nostro valore è quello di Icarus); `case (a + b) inside` (lo standard non è chiaro).

NON verificato:
- Casi noti, `variants.py`, `mutants.py`, `by_hand.py`, `guarded.py`, `scale.py`, `past_end.py`: non lanciati. Le corse su GitHub e i loro numeri nei documenti: non controllati.
- Solo la correzione di F1 è stata provata, e solo sui circuiti di quel rilievo.
- `{<<{a}}` senza conversione dato a una porta più larga (`findings/h/t_s5.sv`): Verilator e noi a destra. Per lo standard forse va a sinistra: non sono sicuro del testo, quindi non è un rilievo.
- Non ho letto riga per riga `moment.py`, `schedule.py`, `early.py`, `cxx.py`, `bench.py`, `graph.py`, né gran parte di `netlist.py` fuori dal diff.
- I numeri degli articoli dello standard sono citati a memoria. Chip interi e file di ChiBench: mai aperti.

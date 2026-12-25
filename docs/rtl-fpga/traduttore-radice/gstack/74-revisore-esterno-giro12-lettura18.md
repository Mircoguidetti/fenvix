> **Diciottesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `3ee90d10`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass18/reviewer_b/`.

NON PULITO: 0 CRITICI, 4 ALTI, 2 MEDI, 1 BASSO

Lettore B, diciottesima lettura del giro 12, commit 3ee90d10, 25/12/2026.

| N. | Voto | Cosa succede | Dove | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | `$past`, `$rose`, `$fell`, `$stable` su variabili con lo stesso nome in blocchi diversi (un `generate for`, due blocchi con nome): Verilator usa per tutte la storia della prima. Un rivelatore di fronti per ogni canale dà fronti su canali fermi. Tutti i Verilator e noi uguali, **nessun avviso** | manca in `front/standard.py` (`against`); in Verilator `V3Assert.cpp` | no |
| F2 | **ALTO** | Un array riscritto con `=` da sé stesso (`dl = '{a, dl[0], dl[1], dl[2]}`, `sr[1:3] = sr[0:2]`, `v = '{v[1], v[0]}`): Verilator scrive un elemento alla volta e rilegge quelli già cambiati. Una linea di ritardo di 4 diventa di 1. **Nessun avviso** | manca in `standard.py`; `V3Slice.cpp` | no |
| F3 | **ALTO** | `case (t) inside [-2:2]` con `t` e limiti **tutti** con il segno: Verilator confronta senza segno, un intervallo che passa per lo zero non prende mai niente. **Nessun avviso** | `standard.py`, riga di `choices`: avvisa solo `if len(signs) == 2` | la regola è dell'ultima modifica, chiusa a metà |
| F4 | **ALTO** | `'{1, 0, 0, 0}` senza indici su un vettore crescente (`logic [0:3]`): i bit vengono messi al contrario. **Nessun avviso** | manca in `standard.py`; `V3Width.cpp` | no |
| F5 | MEDIO | `if (v) assert (c); else cnt <= cnt + 1;`: Verilator dà l'`else` all'`assert` e non all'`if`. **Nessun avviso** | manca in `standard.py`; `verilog.y` | no |
| F6 | MEDIO | `'{default: 4'd5}` su un vettore impacchettato a tre livelli: `0505` invece di `5555`. **Nessun avviso** | manca in `standard.py`; `V3Width.cpp` | no |
| F7 | BASSO | Avviso falso "a parameter without a type..." per moduli del file che il circuito non usa | `standard.py:111` (`first`, albero `cells`, non filtrato come fa `used`) | no |

In F1-F6 il nostro valore è quello di tutti i modelli di Verilator 5.054 (normale, `-O0`, `-O3`, `--public-flat-rw`): il giudice dice `0 differenze` e non può vedere niente. Lo standard dà un valore preciso (0 o 1, non x). Nessuna di queste forme è nella sezione 3 del piano.

**Come le ho trovate (metodo nuovo, da tenere).** Oltre ai circuiti miei, ho letto la storia pubblica di Verilator **dopo** la 5.054 (`git log` del ramo principale, circa 700 modifiche): ogni "Fix ..." è un errore che la 5.054 ha ancora. F1, F2, F4, F5, F6 sono errori che gli autori di Verilator hanno riconosciuto e corretto dopo; F3 l'ho trovata con un circuito mio.
Le modifiche: F1 `acaaaa4` (#8829), F2 `2adc5f1` (#8205), F4 `4dece87` (#9023), F5 `e1f0587` (#9360), F6 `47f4e2e` (#9331). È un elenco finito: conviene passarlo tutto una volta, invece di aspettare la prossima lettura.

Per rifare: `. tools/env.sh`; `tools/jj.sh FILE [TOP...]` giudica con `FRONT_PLAIN=all`; `python3 tools/sim.py FILE TOP PASSI n03p -v` stampa le uscite dei quattro Verilator senza il banco del progetto. Nei file più grandi (`g1`-`g4`, `n1`, `n2`, `k1`, `i1`) l'uscita `bad` vale 1 quando il risultato non è quello di un secondo calcolo scritto a mano nello stesso file.

## F1. ALTO: la storia di `$past` e simili è in comune fra variabili con lo stesso nome

`findings/f1_past.sv`:
```
wire [1:0] btn = {1'b0, n[1]};                 // il canale 1 è sempre 0
for (genvar i = 0; i < 2; i++) begin : lane
  wire b = btn[i];
  always_ff @(posedge clk) y[i] <= $fell(b);
end
```
`python3 tools/sim.py findings/f1_past.sv t_f1 12 n -v`: `y = 0 0 0 2 3 0 0 2 3 0 0 2`. Il canale 1 è sempre 0 e non scende mai, quindi `y[1]` deve essere sempre 0; il canale 0 deve dare `0 0 0 0 1 0 0 0 1`. Giudice: `0 differenze (3 registers...)`, nessun NOTE.
Altri con `bad` = 1: `$rose` (g1 `t_edges`), `$past` (g1 `t_past`), `req & ~$past(req)` (g3 `t_pastself`), due blocchi con nome diverso `tx` e `rx` (n2 `t_fpast`), `$stable` (`t_stab`), `$past(v, 2)` (`t_past2`), clock con lo stesso nome (`t_scl`), una condizione su un registro del blocco (i1 `t_i5`).
Vengono giusti: `$rose(btn[i])` senza variabile del blocco, lo stesso dentro un modulo istanziato, le interfacce, le asserzioni.
Perché: `V3Assert` cerca una storia già fatta con `sameTree`, che per una variabile guarda solo il nome.
Correzione: in `against` raccogliere i nodi `PAST`, `ROSE`, `FELL`, `STABLE`, `CHANGED` di ogni modulo; se due hanno espressioni uguali nei nomi ma `varp` diversi (l'ho visto nell'albero: `b (IC)` e `b (KB)`), avviso o fermata.

## F2. ALTO: un array che si riscrive con `=` leggendo sé stesso

`findings/f2_self.sv`:
```
always @(posedge clk) dl = '{n, dl[0], dl[1], dl[2]};  assign y = dl[3];     // n = 0, 1, 2, 3...
```
Tutti e quattro: `y = 0 1 2 3 4 5...`; giusto: `0 0 0 0 1 2...`. Giudice: `0 differenze (5 registers...)`, nessun NOTE.
Lo standard (10.4.1): prima si calcola tutta la parte destra, poi si scrive.
Altri con `bad` = 1: `sr[1:3] = sr[0:2]; sr[0] = a` (g1 `t_shift`, g3 `t_shc`, g4 `t_wide` con 80 bit), `v = '{v[3], v[2], v[1]}` (`t_swap`), rotazione in `always_comb` (`t_rot`), `dl = {a, dl[0:2]}` (g4 `t_cat`), righe intere `w[1:2] = w[0:1]` (`t_row`), scambio dentro `if` (`t_tern`), dentro una funzione (`t_fnl`) o un task con `inout` (`t_task`), stato `s = '{s[3] + k, s[0], s[1], s[2]}` (`t_lfsr2`).
Vengono giusti: con `<=`; array decrescente `sr[3:1] = sr[2:0]`; array passato a una funzione che lo restituisce; vettori impacchettati e struct; `s = '{s[1], s[2], s[3], n}` (l'ordine è favorevole).
Correzione: un `ASSIGN` (non `<=`) con un array a sinistra e la stessa variabile letta a destra: avviso, o fermata.

## F3. ALTO: `case ... inside` con un intervallo e numeri con il segno

`findings/f4_case.sv`: per `t` da -8 a 7, `case (t) inside [-2:2]: y[i] = 1; default: y[i] = 0; endcase`.
Tutti e quattro i Verilator e noi: `y = 0000`; giusto: `07c0` (cinque valori, da -2 a 2). Lo stesso scritto `t inside {[-2:2]}` dà `07c0` (`h2.sv`, uscita `z`; k1 `t_k5`). Giudice: `0 differenze`, nessun NOTE.
Altri con `bad` = 1 (`k1.sv`): `[$:-10]`, `[-9:25]`, `[26:$]` (`t_k2`), con un `int` (`t_k3`), con limiti `localparam signed` (`t_k4`).
Lo standard: `case ... inside` confronta come `inside` (12.5.4, 11.4.13); sono tutti con il segno, quindi il confronto è con il segno.
Perché: `V3Case.cpp:948` chiama `AstInsideRange::newAndFromInside`, che crea `AstGte` / `AstLte` senza segno dopo che `V3Width` è già passato; per `inside` normale `V3Width` li cambia dopo.
Correzione: nella riga di `choices`, avviso anche quando c'è un `INSIDERANGE` e il numero ha il segno, qualunque sia il segno dei limiti (se tutti sono certamente positivi non serve).

## F4. ALTO: elenco senza indici su un vettore crescente

`findings/f3_asc.sv`: `logic [0:3] v; assign v = '{1, 0, 0, 0}; assign y0 = v[0];`. Tutti e quattro: `y = 1`, `y0 = 0`; giusto: `y = 8`, `y0 = 1` (10.9.1: il primo valore va al primo elemento, quello più a sinistra). Nessun NOTE.
Altri con `bad` = 1: tabella `localparam logic [0:7] LUT = '{...}` letta con un indice (g1 `t_asc2`), contatore ad anello che parte da `'{1, 0, 0, 0}` (g4 `t_ascff`), `[1:3]` (g3 `t_ascr`), dentro una struct (g4 `t_ascs`), `'{2{a, b}}` (l1 `t_as`).
Vengono giusti: vettori decrescenti; `[0:3][7:0]` (elementi da più bit).
Correzione: nodo `PATTERN` con voci senza chiave su un vettore di bit con l'intervallo crescente: avviso.

## F5. MEDIO: `assert (c);` seguito da `else`

`findings/f5_assert.sv`: `if (v) assert (n != 2'd3); else cnt <= cnt + 1;` con `v = n[0]`. Tutti e quattro: `cnt = 0 0 0 1 1 1 1 2 2 2 2 3`; giusto: uno in più ogni due fronti (`1 1 2 2 3 3...`), perché l'`else` è dell'`if`. Nessun NOTE. Con ingressi a caso: g3 `t_aelse`.
Lo standard (A.6.10): `action_block ::= statement_or_null | [ statement ] else statement_or_null`; un `;` da solo non è uno `statement`, quindi l'`else` non può essere dell'`assert`.
**Contro di me:** Icarus 12 legge come Verilator (`other_simulator.py` dice `same`). Per questo, e perché la forma si scrive di rado senza `begin`/`end`, il voto è MEDIO; ma quando capita tutto il ramo `else` è sbagliato.
Correzione: nell'albero le due forme sono uguali; va cercato nel testo passato dal preprocessore (`assert|assume|cover ( ... ) ; else`).

## F6. MEDIO: `default` in un vettore impacchettato a più livelli

`findings/f6_dflt.sv`: `logic [1:0][1:0][3:0] r; assign r = '{default: 4'd5};`. Tutti e quattro: `0505`; giusto `5555` (10.9.1: il valore scende fino agli elementi che sono un vettore semplice). Nessun NOTE. Anche dentro una struct: g4 `t_strd`; con un reset: g1 `t_dflt2`. MEDIO perché con `'0` e `'1`, i casi comuni, non cambia niente.
Correzione: `PATTERN` con `default` su un tipo impacchettato i cui elementi sono a loro volta vettori di vettori, e valore diverso da tutti 0 o tutti 1: avviso.

## F7. BASSO: avviso falso per moduli non usati

`findings/f7_note.sv`: il circuito è solo `assign y = a`; nel file c'è un altro modulo, che nessuno usa, con `sub #(1'b1)`. Esce `NOTE a parameter without a type ... line 2`. Non ha variabili, quindi non scusa nessuna differenza. Correzione: tenere solo le celle dei moduli usati, come fa `used`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (120 circuiti `t_*`, tutti in `findings/`; quasi tutti confrontati con un secondo calcolo scritto a mano):
- Regole di larghezza e segno delle espressioni: circa 140 controlli (`e1.sv`, `w1.sv`), tutti giusti. Vettori e array crescenti e decrescenti, porte, istanze in array, streaming, struct, enum, pacchetti, funzioni, interfacce, `bind`, `alias`, parametri di tipo (`e2`, `e3`, `e4`, `l1`): circa 190 controlli, giusti fuori da F3 e F4.
- Processi con clock (`s1.sv`), scambi con concatenazioni (`o1.sv`), riferimenti fra blocchi di un `generate` (`n1.sv`): giusti.
- Le forme corrette in Verilator dopo la 5.054 che si possono scrivere in un circuito (`g1`, `g2`): somma di 65 bit, `~` di un confronto a 1 bit, `**` senza segno, parametri senza tipo, ciclo non aperto, funzione di 65 bit hanno già l'avviso; `wor` e uscite verso pezzi di array si fermano.
- Nessun valore nostro diverso da tutti i Verilator; nessun guasto; nessuna lentezza sui circuiti provati.

**Dubbio, non contato come rilievo:** `{k, m[k]} = {j, x}` (o1 `t_o1`): Verilator scrive prima `k` e poi usa il `k` nuovo come indice. Non ho trovato una frase dello standard che lo decida con certezza.

**Non verificato:**
- F1-F4 e F6 con un secondo simulatore: Icarus 12 non legge queste forme (l'ho provato, `norun`). Il valore giusto viene dallo standard, dal calcolo a mano e, tranne F3, dalle correzioni degli autori di Verilator. I numeri di sezione dello standard sono citati a memoria, senza il testo davanti.
- Se F3 è già segnalato agli autori di Verilator: le segnalazioni su GitHub non erano accessibili da qui.
- Le circa 700 modifiche dopo la 5.054: letti i titoli di tutte quelle che dicono "Fix" e il contenuto (in parte) di circa 60. Non provate quelle su classi, `randomize`, `fork`, copertura, `--timing`.
- Tempi su circuiti grandi, generatori a caso del progetto, elenco dei casi noti, `variants.py`, `past_end.py`: non rifatti.

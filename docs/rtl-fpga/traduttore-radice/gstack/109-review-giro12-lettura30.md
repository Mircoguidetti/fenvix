> **Trentesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `61b55a21`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 201-213).

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 3 BASSO, 2 AVVISO

# Trentesima lettura, lettore A: skill `review` di gstack, lettura completa

Codice letto: `61b55a21`, base del diff nuovo `1d814f26`. Tutto quello che ho scritto è in `/tmp/rev_g30_a`. Nel progetto non ho cambiato niente.

## Tabella dei rilievi

| N. | Voto | Che cosa | Dove | Nato nel diff nuovo? |
|---|---|---|---|---|
| A1 | **ALTO** | Funzione senza `automatic` che in un ramo scrive il risultato intero e in un altro a pezzi (`if (!en) f = b; else for (...) f[i] = ...`): due risposte di Verilator **senza avviso** | `cxx.py`, `Reader.__init__`, insieme `anywhere` | la causa 192 è chiusa a metà (nella base l'avviso non c'era proprio) |
| A2 | **ALTO** | Tempo con il quadrato dei giri di un `generate for`: 64x64 da 23 s a 293 s; una coda di 1.024 posti da 22 s a 65 s | `standard.py`, `worth_there` | **sì** (causa 196) |
| B1 | BASSO | Avviso falso: `y[a[3:0]] <= d` con `reg [10:1] y`, `m[a[8:0]] <= d` con `m [1:300]` | `execute.py`, `wraps` | no |
| B2 | BASSO | L'avviso della causa 192 dice "(only with public variables)" anche quando sbaglia pure il modello `-O0`: si scrive solo il primo dei due nomi | `netlist.py`, `all_remarks`, `models[0]` | la riga no, l'avviso sì |
| B3 | BASSO | `variants.py` ora fa passare in silenzio l'esito `no witness`, che per `check.py` è un esito da guardare a mano | `variants.py`, riga 67 | sì |
| V1 | AVVISO | Una `x` come condizione, calcolata prima del circuito, senza avviso se passa da una funzione, da `{2{...}}`, da `<->`, o se la condizione è dentro una funzione costante | `standard.py`, `four` e `asks` | regola nuova, incompleta (causa 197) |
| V2 | AVVISO | Parametro preso con `import p::D` insieme a `import o::*` che ha lo stesso nome, o preso da un package che lo riesporta: `m [D + X]` senza avviso | `standard.py`, `constant` | regola nuova, incompleta (causa 197) |

Nessun valore nostro sbagliato in circa 1.600 circuiti miei, contro Verilator o contro Icarus (che ne rifiuta circa 230).

## A1 - ALTO: risultato di una funzione scritto intero in un ramo e a pezzi in un altro

`findings/A1/h1.sv`:

```systemverilog
module h1(input clk, input [36:0] b, output reg [39:0] y);
  function [36:0] f(input en, input [36:0] b); integer i;
    if (!en) f = b; else for (i = 0; i < 37; i = i + 1) f[i] = b[36-i];
  endfunction
  reg [3:0] c = 0;
  always @(posedge clk) begin c <= c + 1; y <= {3'd0, f(!c[3], b)}; end
endmodule
```

- Comando (da `front/`): `FRONT_PLAIN=all python3 -I check.py findings/A1/h1.sv h1 - clk=2`
- Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0xb757617c6, Verilator 0xab757617c6 / DIFFERENZA tick 0: register h1.y ... (32 in all)`
- Il valore giusto è il nostro: `y[39:37]` è `3'd0`.
- Seconda prova, senza il giudice (`tools/dirty.sh`: lo stesso modello di Verilator con la memoria piena di `0x00` e piena di `0xaa`): modello normale 0 tick diversi su 60, `-O0` **8**, `--public-flat-rw` **8**. Quindi il modello normale di un cliente qui è giusto, gli altri due no.
- Stesso difetto: `h4.sv` (`if (!en) f = 0;`), `k2.sv`, `k3.sv` (un `while`), `e4.sv` (un `case` con `2'd0: f = b;`), `findings/b/q2.sv`, `findings/f/f10.sv` e `f6.sv` (`{f[10:6], f[5:0]} = x + 5` in un ramo: Verilator la riscrive come una scrittura intera).
- Su 140 circuiti a caso con funzioni scritte a pezzi (`tools/gen_f.py`), 17 hanno valori diversi senza nessun avviso. In 136 Icarus dà sempre il nostro valore; gli altri 4 non girano. Per 7 di quei circuiti (per esempio `f29.sv`, `f6.sv`) il giudice dice addirittura `different`, perché anche il modello `-O0` con le variabili visibili è sporco.

**Causa.** La variabile (`__VlemCall_0__f`) sta nel modello, non nella funzione C++. `anywhere` la toglie dalle variabili sporche appena **una** istruzione, in qualunque punto, la scrive tutta. Ma finché quel ramo non è passato, nessuno l'ha pulita.

**Correzione possibile.** Non togliere da `short` le variabili scritte anche a pezzi. Provato in una copia (`fix/`): l'avviso esce su h1, h4, k2, e4, f29, e `h5.sv` (uguale in tutti i modelli) resta senza. Non ho controllato se nascono avvisi falsi su codice vero. Da guardare dopo: con l'avviso, `f29` e altri 6 restano `different`, perché `hidden` in `check.py` vuole che l'avviso parli solo del modello pubblico.

## A2 - ALTO: tempo con il quadrato dei giri di un `generate for`

`cuts` ora tiene, per ogni posto, l'indice scritto in tutti i giri, e `worth_there` li scorre tutti per ogni giro. Il conto è n x n per ogni selezione della sorgente.

Comando: `python3 -I tools/notes.py FRONT FILE TOP` (solo la traduzione, senza giudice).

| Circuito | Base `1d814f26` | Oggi |
|---|---|---|
| `findings/t/t3.sv`: matrice delle età 64x64, due `generate for` uno dentro l'altro | 23,3 s (16,6) | **293,2 s (284,3)** |
| `t5.sv`: coda di 1.024 posti, una ventina di righe | 22,0 s (15,6) | 65,0 s (57,4) |
| `t1_2048.sv`: due registri per giro, 2.048 giri | 8,8 s (5,9) | 39,6 s (36,6) |
| `t6.sv`: 1.024 copie di una cella con 6 porte `a[8*i +: 8]` | 36,1 s (11,6) | 73,7 s (32,5) |

Fra parentesi il tempo di processore. I primi tre circuiti sono misurati con la macchina quasi libera, `t6` con la macchina carica (con la macchina carica `t3` prendeva 67,5 e 501,6 s). `t1` a macchina carica, per vedere come cresce: 512 giri 3,5 s, 1.024 12,4 s, 2.048 48,0 s; la base 2,7, 5,0, 10,2.

Il profilo di `t1_1024` dice dove va il tempo: 39 s su 53 in `worth_there`, con 3,2 milioni di chiamate a `literal`.

**Correzione possibile.** Un dizionario per posto, `{valore tagliato: [indici scritti]}`, fatto una volta sola. Provato in `fix/` (`tools/fixw.py`): `t3` torna a 25,6 s di processore, `t1_2048` a 7,7 e `t5` a 23,0. In `scale.py` manca una famiglia con un `generate for` lungo in **un solo** modulo.

## B1 - BASSO: avviso falso con un vettore che non comincia da 0

`findings/m/n3.sv`: `input [7:0] a; output reg [10:1] y; ... y[a[3:0]] <= d;` dà "an index with more bits than it needs: a write past the end goes to another element". Non succede: con `a[3:0]` = 0 la posizione è 15, con 11-15 è 10-14, tutte oltre la fine, e Verilator non scrive. Icarus dà gli stessi valori (`same`). Lo stesso con `m [1:300]` e `m[a[8:0]]` (`n4.sv`). Con `y[a]` e `a` già di 4 bit (`n2.sv`) l'avviso non c'è.

## B2 - BASSO: il testo dell'avviso nomina un modello solo

`findings/b/q7.sv` (funzione di 37 bit scritta a pezzi): l'avviso finisce con "(only with public variables)". Il modello `-O0` però è sbagliato in 60 tick su 60 (`tools/dirty.sh findings/b/q7.sv -O0`), e il lettore `cxx.Reader` lo sa: `tools/dbg.py` lo trova in tutti e due gli alberi. In `all_remarks` il testo usa `models[0]`. Correzione: scrivere tutti i nomi.

## B3 - BASSO: `variants.py` non conta più `no witness`

`tools/stub_variants.py` mette al posto del giudice una risposta fissa `no witness`. Con la base `variants.py` stampa il caso ed esce con 1; oggi scrive `{'two answers, none ours': 7}`, non stampa nessun caso ed esce con 0. `check.FAILED` contiene ancora `no witness`, e la regola del progetto è che si guarda a mano. Non ho trovato un valore sbagliato passato di lì. Correzione: stampare questi casi, o darli a `witness.py`.

## V1 - AVVISO: condizioni che valgono x

Con `localparam logic [3:0] X = 4'b10x0; localparam logic [7:0] P = 8'h31;` (`findings/c/`):

| File | Forma | Standard (e Icarus) | Verilator e noi |
|---|---|---|---|
| `c_gi_ar` | `if (f(X))` con `f` che ritorna `q[1]` | falso | vero |
| `c_gi_as` | `if (g(3))` con `g` che legge `v[3]` di 3 bit | falso | vero |
| `c_gi_u` | `if ({2{X[1]}})` | falso | vero |
| `c_gi_at` | `if (X[1] <-> 1)` | falso | vero |
| `c_fn_a` | `if (P[9:4] == 3)` dentro una funzione costante | falso | vero |
| `c_fn_ax` | `if ($clog2(P[9:8]) == 0)` dentro una funzione costante | falso | vero |

`check.py` dice `0 differenze` e non c'è nessun avviso. Quando `four` non sa calcolare una forma risponde "?", e `asks` allora tace. Correzione: aggiungere `REPLICATE`, `CONCAT`, `<->` e le funzioni, oppure avvisare anche con "?" quando nella condizione c'è una cifra x.

## V2 - AVVISO: parametri con `import`

- `findings/i/i_expl_few.sv`: `import pp::D, pp::X, ..., oo::*;` dove tutti e due i package hanno `D` e `X`. Per lo standard vince l'`import` con il nome. `m [D + X]` con D = 12 e X = 8 di 4 bit ha 4 posti (Icarus: 4), per Verilator e noi 20. Nessun avviso. Anche `i_both_few`, `i_expl_cast`, `i_both_cast`.
- `findings/i/i_chain_few.sv`: lo stesso con un package che fa `export p::*`. Nessun avviso, mentre c'è con `import p::*` diretto. Qui Icarus non legge il file: il 4 è calcolato a mano.

Causa: in `constant` ogni `import` si mette sopra quello di prima, nell'ordine in cui è scritto. Gli `import` con il nome devono stare sopra quelli con `*`.

## Gstack: come è andata

- Skill `review` letta tutta: `SKILL.md`, `sections/preamble.md`, `review-army.md`, `edge-case-audit.md`, `second-look.md`, inizio di `gate-integrity.md`. **`checklist.md` non c'è** in questa versione, e di liste di specialisti ce n'è una sola, `specialists/cross-cutting.md`: l'ho fatta io, senza altri agenti.
- Non ho lanciato i suoi programmi (registro, telemetria, `gstack-gate-diff`, `gstack-review-precision`): scrivono fuori dalla mia cartella. Le "gate edits" le ho lette a mano. Il secondo modello (Codex) non l'ho provato.
- Dove la skill chiede, ho preso la sua raccomandazione: giro in sola lettura, nessuna correzione.
- Danni che non si annullano: nessuno trovato, sono programmi che leggono file e scrivono in cartelle temporanee.
- Pre-Landing Review: 7 issues (2 critical nel senso della skill, 5 informational). Gate edits: `variants.py` (B3); `check.py`, `hidden`: 14 errori messi apposta in `findings/j/w1.sv` con `mutants.py`, visti tutti; `witness.py`: letto, non provato.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- `graph.py` (`sure`, `learn`, `within`, `ranged`): letto riga per riga; `test_bounds.py` con semi miei, 17.058 espressioni, 0 sbagliate; sulla base lo stesso programma ne trova 9 grafi su 3.000, quindi vede il difetto di prima.
- 200 circuiti a caso con più processi che scrivono lo stesso vettore sotto condizioni sull'indice (`tools/gen_p.py`): 0 diversi.
- Scritture oltre la fine contro Icarus: 580 circuiti in copie di moduli (`gen_w.py`), 300 in giri di `generate for` (`gen_g.py`, corsa fermata dal tempo verso la fine; circa 200 in tutto li ha rifiutati Icarus). Due differenze, `w155` e `w57`: scritture fuori da una riga di un array a due dimensioni, dove il giudice contro Verilator dà 0 differenze. È Icarus: con `reg [3:0] v [0:1][0:2]`, `v[0][3] = 9` gli cambia `v[1][0]` (provato a parte).
- 100 circuiti con letture in parte fuori accanto a cose ferme (`gen_r.py`): nessuna doppia risposta senza avviso.
- 208 condizioni calcolate prima del circuito, 66 forme con `import`, 14 con righe intere di array (causa 187: a posto), 14 moduli scritti a mano (3 rifiutati da Verilator).
- 20 generatori del progetto, 12 circuiti l'uno, semi da 1.810.000.000: nessun esito da correggere. `standard_check.py`, 8 tipi, 2.400 circuiti: 0 avvisi mancanti.
- Documenti: righe dei file nella tabella del piano, 63 famiglie, 24.395 casi noti: giusti.

**Non verificato**
- Se la correzione di A1 fa nascere avvisi falsi su codice vero.
- Un caso di A1 dove sbaglia anche il modello normale di un cliente: l'ho cercato, non l'ho trovato.
- I file noti, le tabelle intere, `past_end.py`, `variants.py` vero, `scale.py`: non rifatti.
- Due circuiti miei (`w1078`, `w1375`: `if (ad * 4 != 3)`) fanno usare a Verilator più di 11 GB; `check.py` lo ferma bene e dice che Verilator muore. Uno di quei processi l'ho chiuso io, l'altro l'ha chiuso il sistema.
- Il confronto degli avvisi prima e dopo l'ho finito solo su una parte dei circuiti: i cambiamenti visti sono giusti, tranne uno in codice che non parte mai (`w137`).

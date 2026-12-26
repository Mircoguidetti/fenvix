> **Ventiseiesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d89bdff4`. I rilievi sono corretti dopo questa lettura (che cosa resta è in `CONSEGNA.md`, causa 166). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass26/reviewer_a/`, righe con il valore giusto in `casi/tables/r26_a.txt`.

PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO, 4 AVVISO

Lettore A, giro 12, ventiseiesima lettura. Codice `d89bdff4`, diff nuovo `d2de953d..HEAD`. Metodo: skill gstack `review` ("full review"), tutti i passaggi fatti da me, uno dopo l'altro (l'unico elenco di specialisti di questa versione è `specialists/cross-cutting.md`).
Saltati perché scrivono fuori dalla mia cartella, vanno su GitHub o chiedono qualcosa: `gstack-skill-start/end`, `gh` e `git fetch`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-land-check`, il passo 5 (correzioni). Saltati perché vietati dal compito: gli altri agenti e il secondo modello.
`Gate edits: none` (guardati a mano): nessuna riga tolta da `known.tsv` e `other_known.tsv`; le 18 righe cambiate in `cm.txt` prima non potevano fallire; `corsa.txt` è una corsa nuova.

| N | Voto | Cosa | Dove | Circuiti (in `findings/`) |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | Una corsia per processo (`generate for`) che scrive `b[l][p] <= d` in un vettore con righe di 3, 5 o 6 posti si ferma, **anche se l'indice è protetto** (`if (ix < 6)`) | `netlist.py:1306` e `:917` | `m/ln1`, `ln2`, `ln3`, `ln5`, `vcs2`, `vcs3`, `g1a`, `g1c`, `g1e`, `g1g`, `g1j` |
| 2 | MEDIO | Avviso falso "values that depend on the order that Verilator gives to the processes" sulla stessa forma con un array e l'indice protetto. Nomina la variabile, quindi il giudice lo accetta come spiegazione di una differenza su `v` | `netlist.py:173` | `m/g1f`, `ln7`, `wchk` |
| 3 | BASSO | Avviso falso su codice **molto comune**: scrivere o leggere il bit più alto di un campo o di un elemento con un numero (`r.l[2] <= 0`, `rf[wa][7] <= p`, `q = t[a][3]`). Non nomina variabili: non può nascondere niente | `standard.py:1559-1566` (`span`), usato da `partly` (`:948-950`) e `fields` (`:1435`) | `b2.sv`, `b3.sv`, `r13.txt`, `m/p1`, `p7`, `p8`, `q1`, `q3`, `rf1`, `h1a`, `h1b` |
| 4 | BASSO | Avviso falso: `8'(12'(a + 3) >> 3)`, con `a` semplice, dice che Verilator sbaglia e parla di "un vettore con più di una dimensione" che non c'è | `standard.py:622-634` (`early_cut`) | `b1.sv`, `r6.txt` |
| 5 | BASSO | Falso stop: due latch su fasi opposte con il ritorno (`if (!clk) m = s + 1; if (clk) s = m;`): "a loop of logic without a register" | controllo dei giri di logica in `netlist.py` | `m/lp1`, `m/msl2` (`m/lp2` senza ritorno passa) |
| 6 | AVVISO | **Nato con il diff nuovo.** Un `let` di un altro package o modulo, con lo stesso nome di un parametro o di una funzione, fa sparire gli avvisi su quel parametro | `standard.py:1266-1269` (`opened`) | `a4.sv`, `a5.sv`, `r10.txt` |
| 7 | AVVISO | `P[1:0]` che prende tutto un vettore con il segno: l'avviso nuovo manca in ciò che si calcola prima del circuito | `standard.py:599` (`taken_whole`) | `a1.sv`, `r1.txt` 29-32, 52, 53 |
| 8 | AVVISO | `(i + 4'd1) inside {4'd0, A}` con `A` array di numeri più larghi: l'avviso nuovo non guarda le misure degli elementi di `A` | `standard.py:898-900` (`apart`) | `a2.sv`, `r2.txt` 38 |
| 9 | AVVISO | Scrittura a una posizione costante **tutta** fuori dall'elemento (`v[1][4 +: 2] = d` con righe di 4 bit): nessun avviso | `standard.py:942` (`partly`) | `a3.sv`, `r4.txt` 0-5 e 8, `r11.txt` 5 |

Nessun valore diverso da Verilator, nessun guasto, nessun tempo lungo trovato.

## 1. MEDIO: una corsia per processo, con righe che non sono una potenza di 2

```systemverilog
module ln5(input clk, rst, input [3:0] v, output logic [3:0][4:0] b);
  for (genvar l = 0; l < 4; l++) begin : lane
    logic [2:0] p;
    always_ff @(posedge clk) if (rst) p <= 0; else if (v[l]) p <= p == 4 ? 3'd0 : p + 3'd1;
    always_ff @(posedge clk) if (rst) b[l] <= '0; else if (v[l]) b[l][p] <= ~b[l][p];
  end
endmodule
```

- `python3 -I check.py ln5.sv ln5 - -` -> `FERMATO: ln5.b: written by more than one process on the same edge (the order is not defined)`. `verilator --lint-only -Wall` su `ln5` non dice niente.
- Con la guardia scritta (`ln1`: `if (v[l] && ix < 6) b[l][ix] <= d`; `ln2`: `ix <= 5`; `ln3`: `ix != 3`; `g1j`: un `case` con le sole voci buone, in logica) si ferma lo stesso. In logica il messaggio è `g1c.v: bits 5 to 7 are driven by 2 processes`: non è vero, con `n < 5` nessuno esce dalla sua riga.
- Anche con un array vero: `vcs3`, contatori di crediti `cr[p][vc[p]]`, 3 porte per 5 canali, `if (inc[p] && vc[p] < 5)`.
- Passano: righe di 4 o 8 posti (`ln4`, `vcs4`), un processo solo con un `for` (`g1i`), un modulo per corsia (`g1h`), un array di vettori (`ln6`).
- Uguale nella versione di prima (`d2de953d`): non è nato adesso.
- La sezione 3 del piano parla di "una tabella in un vettore solo, scritta da un processo **per colonna**, se l'indice della riga **può andare oltre la fine**". Qui è un processo per riga e l'indice è protetto. Il rapporto `gstack/95` nomina già la forma senza guardia, ma non quella protetta. Se si pensa che la frase del piano basti, questo rilievo scende a BASSO.
- Come correggere: quando i due pezzi che si toccano vengono dalla stessa riga di un `generate`, usare la condizione del percorso (`ix < 6`) per stringere fin dove arriva l'indice; in alternativa scrivere la forma nella sezione 3 e dare un messaggio che dica "l'indice può uscire dalla riga".

## 2. MEDIO: avviso falso sull'ordine dei processi, che il giudice accetta come spiegazione

```systemverilog
module g1f(input clk, input [2:0] n, input [7:0] d, output logic [7:0] v [3][6]);
  for (genvar g = 0; g < 3; g++) always_ff @(posedge clk) if (n <= 5 && d[g]) v[g][n] <= d;
endmodule
```

- Ogni processo scrive solo la sua riga: l'ordine non conta. `check.py g1f.sv g1f - -`: `0 differenze`, con `NOTE 1 values that depend on the order that Verilator gives to the processes: g1f.v`. Lo stesso in `ln7` e, con un `case`, in `wchk`. Stessa radice del punto 1, e uguale nella versione di prima.
- Perché MEDIO: l'avviso porta con sé la variabile. Ho chiesto alla funzione che usa il giudice (`net.explained`, `netlist.py:397`; `check.py:130`): `explained({'v'})` è **True** in tutti e tre. Se un altro modello di Verilator desse un valore diverso su `v` per un motivo vero, uscirebbe "due risposte" e non "senza avviso". **Non ho trovato un circuito in cui questo succede davvero**: è una possibilità, non un errore visto.
- Come correggere: come il punto 1.

## 3. BASSO: avviso falso sul bit più alto di un campo o di un elemento

```systemverilog
module p1(input clk, input [1:0] a, input [3:0] d, output logic [15:0] q);
  logic [3:0][3:0] t; always_ff @(posedge clk) t[a][3] <= d[0]; assign q = t;   // 4 righe, indice di 2 bit, bit 3 di 4
endmodule
```

- `check.py p1.sv p1 - -`: `0 differenze`, con `NOTE bits that may be written past the end of a field of a struct, or of an element of a vector with more than one dimension`. Niente può uscire. Con `t[a][2:1]`, `t[a][1:0]` o `t[a][b]` (`p2`, `p5`, `p6`) l'avviso non c'è.
- In lettura: `assign q = t[a][3]` (`q1`), `t[a[0]].tag[3]` (`q3`), un banco di registri con il bit di parità (`rf1`): `NOTE bits that may be read past the end ... for the standard they are x`.
- Con l'elemento fisso: `r.l[2] <= 0`, `v[0][3] <= a[1]` (`b2.sv`) dà `NOTE a write at a number on some bits of a vector that are not all inside of it ... for Verilator and here none of them, or others`. In `r13.txt` 8 righe su 12 sono "not needed": `y` è giusto e l'avviso esce lo stesso.
- Uguale nella versione di prima (`p1`, `h1b`, `b2`).
- Causa, provata: Verilator ha già tagliato il numero ai bit che servono (3 su 2 bit) e lo tiene "con il segno"; `span` lo legge come -1. In una copia mia, togliendo il segno alle costanti con meno di 32 bit (`x -= x >> w - 1 << w if signed and w == 32 else 0`), l'avviso sparisce da `p1`, `p7`, `h1a`, `h1b`, `b2`. Non ho verificato che con quella riga restino tutti gli avvisi giusti: è una prova della causa, non la correzione pronta.
- Perché BASSO e non MEDIO: questi avvisi non portano nessuna variabile (`explained` è False per ogni segnale di `p1` e `b2`), quindi non nascondono differenze. Ma la forma è in quasi ogni circuito con tabelle o `struct`: conviene sistemarlo presto, perché un cliente leggerebbe un avviso sbagliato su codice sano.

## 4. BASSO: avviso falso su una conversione dentro un'altra

```systemverilog
always_ff @(posedge clk) begin q <= 8'(12'(a + 16'd3) >> 3); r <= 16'(8'(a) / 3); end   // input [15:0] a
```

- `check.py b1.sv b1 - -`: `0 differenze`, con `NOTE a cast to less bits of something worked out from a vector with more than one dimension ... those that should come down from the left are lost: line 2`.
- `r6.txt`: sei forme, con lo stesso conto scritto a passi nella colonna del valore giusto: `y` è sempre giusto, l'avviso esce sempre ("not needed"). Nel circuito non c'è nessun vettore a più dimensioni.
- Causa: `early_cut` prende per "taglio di Verilator" ogni `SEL` che parte da 0 con lo stesso posto di quello che ha dentro, e lì ci cade anche il `12'(...)` scritto da chi ha fatto il circuito.
- Come correggere: chiedere che il `SEL` stia su una variabile (o un elemento) con più di una dimensione, come fa già la seconda metà della funzione.

## 5. BASSO: due latch su fasi opposte con il ritorno

`lp1.sv`: `always_latch if (!clk) m = rst ? 4'd0 : s + 4'd1; always_latch if (clk) s = m;`. `check.py`: `FERMATO: lp1.s: a loop of logic without a register`. Verilator (con l'avviso `UNOPTFLAT`) conta giusto: 1 1 2 2 3 3 ... I due latch non sono mai aperti insieme. È uno stile raro oggi, e ci si ferma senza dare valori sbagliati. La sezione 3 nomina solo i due latch nello stesso vettore. Uguale nella versione di prima. Correzione: scriverlo nella sezione 3, o trattare i due latch come un registro.

## 6. AVVISO, nato con il diff nuovo: un `let` con lo stesso nome fa sparire un avviso giusto

```systemverilog
package util; let K = 8'd3; endpackage
module w4 #(parameter logic [15:0] P = 1)(output [15:0] y); assign y = P; endmodule
module a4(input clk, output [15:0] y, output [2:0] t);
  localparam logic [7:0] K = 200;
  w4 #(.P(K + 8'd100)) u(y);
  assign t = util::K;
endmodule
```

- Lo standard dà 300 (il conto si fa con i 16 bit del parametro). Verilator normale, `-O0`, `-O3`, `--public-flat-rw`: `y=44`; noi 44.
- `check.py` di oggi: `0 differenze`, **senza NOTE**. La versione di prima (`d2de953d`) sullo stesso file: la NOTE c'è. Con il `let` chiamato `K0` (`a5.sv`) la NOTE torna anche oggi.
- `r10.txt`: cinque avvisi spariti (parametro stretto con una costante, con una funzione, con un `let` dentro un altro modulo, valore di un `enum`, potenza con il segno). La versione di prima li dà tutti.
- Causa: `opened` parte da un elenco con i `let` di **tutto** il file, per nome, e mette il loro testo al posto di ogni nome uguale.
- Come correggere: partire solo dai `let` di `$unit`; quelli di un package solo con `import` o `::`; una dichiarazione più vicina con lo stesso nome vince sul `let`.

## 7. AVVISO: `v[1:0]` che prende tutto, nelle costanti

`a1.sv`, con `localparam logic signed [1:0][7:0] P = 16'h8001`:

- `localparam logic [23:0] Q = P[1:0]` dà `ff8001` (giusto `008001`); `if (P[1:0] < 0)` di un `generate` prende il ramo sbagliato; `localparam R = P[1:0]` ha il segno; una funzione che fa `return v[1:0]` chiamata per un `localparam` dà `ff81` (giusto `0081`).
- Uguale nei quattro modelli e da noi. `check.py`: nessuna NOTE. Le stesse forme mentre il circuito gira hanno l'avviso.
- Come correggere: guardare anche `alone_` e le funzioni di `there["early"]`, con `kinds`.

## 8. AVVISO: `inside` con un conto e un array più largo

`a2.sv`: `localparam int A [2] = '{0, 100}; assign y = (i + 4'd1) inside {4'd0, A};` con `i = 15`: il confronto con `4'd0` si fa su 4 bit, quindi 1. Nei quattro modelli e da noi 0, senza NOTE. Con `20` al posto di `A` la NOTE c'è. Causa: `sizes` lascia fuori gli array (`if not arrays(e)`), ma Verilator prende anche la loro misura. Correzione: contare la larghezza di un elemento.

## 9. AVVISO: scrittura costante tutta fuori dall'elemento

`a3.sv`, righe di 4 bit: `v[1][4] = i[0]`, `u[1][4 +: 2] = i[1:0]`, `w[1][5:4] = i[1:0]`. Per lo standard (11.5.1) non si scrive niente: 0. I quattro modelli e noi: `0010`, `0030`, `0030`. Nessuna NOTE. Verilator avverte da sé (`SELRANGE`), ma i nostri avvisi no, e il piano (sezione dei tipi di avviso) dice che l'indice costante è coperto (`m[20]`). Se il pezzo esce solo in parte, o la posizione è 6 invece di 4, l'avviso c'è. Causa probabile (stessa radice del punto 3): nell'albero letto da `partly` la costante è già tagliata ai bit che servono (4 diventa 0) e sembra dentro. Uguale nella versione di prima.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Letto tutto il diff nuovo di `front/`, la sezione 3 e la 4 del piano, le aggiunte a `CONSEGNA.md` e `LEGGIMI.md`; letti a pezzi `standard.py`, `netlist.py`, `check.py`, `execute.py`.
- 401 righe di tabella scritte da me con il valore giusto accanto (`r1`-`r13.txt`): `let`, classi con parametri e tipi, `inside`, campi nei `generate`, `enum`, potenze, parametri, forme comuni. Le differenze senza avviso le ho lette una per una: quelle non scritte qui erano valori giusti sbagliati da me, o letture fuori misura, che per lo standard sono `x`.
- 154 circuiti interi (`findings/m/`), più altri 28 singoli, quasi tutti giudicati con `FRONT_PLAIN=all`: interfacce, code, crediti, memorie a byte, due clock, latch, clock divisi, reset, `let` con nomi doppi. Nessun diverso, nessuno senza avviso, nessun guasto.
- **La correzione del clock scambiato per un ingresso** (`kept_clocks`): 12 circuiti a mano con periodi diversi, confrontati anche con la versione di prima; 60 circuiti di `idle` (semi da 1550000000: 59 uguali, 1 con due risposte e l'avviso); 403 circuiti a caso di un generatore mio (`tools/g1.py`, due o tre clock, latch, clock fatti dentro, memorie, clock letti come dati), di cui 170 anche contro `-O0`: 0 difetti, 1 fermato con un messaggio. La prima parte (183) l'ho interrotta io prima del riassunto finale: fino a lì nessun difetto.
- Circa 130 circuiti a caso di conti larghi da 1 a 130 bit (`tools/g2.py`), con `FRONT_PLAIN=all`: 0 senza avviso; 6 con due risposte, tutti con un avviso; ho aperto 3 di questi, e l'avviso parlava della riga giusta.
- Contro il Verilator con `-O3` al posto delle opzioni solite (`tools/o3.py`): 315 circuiti a caso di dieci gruppi (i miei due generatori, `clocks`, `order`, `structure`, `mix`, `zero`, `init`, `corners`, e il mio senza clock dati): nessun diverso, nessuno senza avviso; 12 con due risposte e l'avviso, 9 senza riferimento (è Verilator che si guasta con `-O3`), 12 fermati con un messaggio.
- Contro Icarus: 62 circuiti a mano (39 uguali, 22 che Icarus non legge, 1 con avviso) e 70 a caso (42 uguali, 23 non eseguiti, 2 con avviso, 3 diversi). I 3 diversi li ho aperti: due sono il passaggio da `x` a 0/1 al tempo zero, uno sono due clock che si muovono nello stesso istante. Nessuno è un errore nostro.
- Tempi, circa 27 famiglie mie a misure grandi (1.000 usi di `let`, `inside` con 3.000 valori, 400 classi, 1.500 righe in un `generate`, 500 interfacce, ordinamenti, divisori): il più lento circa 16 s di avvisi (un `case inside` con 2.500 intervalli).
- Documenti: 49 famiglie, 16 tipi, righe di `standard.py`, `execute.py` e `netlist.py`, casi noti: veri.

NON verificato:
- `cxx.py`, `moment.py`, `graph.py`, `schedule.py`, `bench.py` riga per riga: solo provati con i circuiti.
- `known.py`, `mutants.py`, `variants.py`, `scale.py`, le corse su GitHub, ChiBench: non lanciati.
- `past_end.py`: lanciato una volta (30 circuiti), interrotto dal mio limite di 200 secondi, nessun risultato.
- Se il giudice scusa un valore sbagliato: non ho messo errori apposta.
- Le correzioni proposte: solo quella del punto 3 è stata provata, su 5 circuiti, in una copia mia poi cancellata.
- Se l'avviso falso del punto 2 nasconde davvero una differenza in qualche circuito: cercato con i circuiti sopra, non trovato.
- Quante volte le forme dei punti 1 e 3 escono nel codice vero.

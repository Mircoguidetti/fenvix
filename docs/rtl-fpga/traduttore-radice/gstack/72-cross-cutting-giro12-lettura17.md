> **Diciassettesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9582833d`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass17/reviewer_c/`.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 1 BASSO

# Lettore C (cross-cutting), diciassettesima lettura, commit 9582833d

Nessun valore del traduttore diverso dallo standard dove Verilator è d'accordo con lo standard. I rilievi sono avvisi che mancano. Tre su cinque hanno la stessa radice: **una regola scritta per un elemento di array (o per un vettore) non è scritta per l'array preso tutto insieme**.

| N. | Voto | Cosa | Dove | Nato con l'ultimo diff |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | Un registro array scritto con `<=` e riletto **intero** (`w = m`, `w <= m`) in un ciclo che resta ciclo, o scritto intero (`m <= n`): il Verilator di un cliente dà un altro valore (`life-post`), nessun avviso, il giudice dice `unwarned` | `execute.py:529` (`whole`) e `:537` (`assign_whole`) non riempiono `self.turning`; lo fanno `read` (345), `array` (374), 628, 640 | no, c'era già |
| F2 | MEDIO | Un processo di logica legge un array **intero** prima di scriverlo (`w = n; ... n[0] = b;`, o `a inside {n}`): l'avviso c'era in `de5c15ca` e ora non c'è più | `execute.py:372-373` riempie `sooner`, `whole` (529) no; `netlist.py:265` ora guarda solo `sooner` per gli array | **sì** |
| F3 | MEDIO | `always @*` (o `always @(a or b)`) che legge solo registri con un valore nella dichiarazione, e scrive una variabile che ne ha un altro: per lo standard non parte finché niente cambia. L'avviso nuovo copre solo il caso "non legge niente" | `standard.py:31` (`not listens(p, at)`, solo `COMBO_STAR`) | chiuso a metà lì |
| F4 | MEDIO | Un segnale che fa partire un processo, scritto due volte con `=` nello stesso processo: l'avviso c'è per un bit o un vettore, non se è un elemento di array | `execute.py:612` riempie `rewritten` solo per i vettori | no |
| F5 | BASSO | Avvisi falsi che `CONSEGNA.md` (causa 76) dice tolti: array a più dimensioni in un processo di logica; più uno nuovo, `8'(d) inside {L}` con elementi di 8 bit | `execute.py:372` (`len(index) == 1`), `standard.py:58` | sì |

## F1. ALTO: array intero in un ciclo che resta ciclo

`findings/y/y3.sv` (numero di giri variabile, quindi Verilator non apre il ciclo):
```
module t(input clk, input [7:0] d, b, input [6:0] k, output logic [7:0] y);
 logic [7:0] m [2], n [2]; logic [7:0] c;
 always_ff @(posedge clk) begin c = 0;
  for (int i = 0; i < k; i++) begin n = m; c = c + n[0]; m <= '{d + i, b}; end
  y <= c; end endmodule
```
`FRONT_PLAIN=all python3 -I check.py y3.sv t - clk=2`:
`DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0x0, Verilator 0x6b (270 in all)`

Tre colpi di clock con k=3 e d=5, 9, 2:

| Verilator | y |
| --- | --- |
| normale | 0b, 1a, 10 |
| `-O3` | 0b, 1a, 10 |
| `-O0` e `--public-flat-rw` | 00, 15, 21 |

Il giusto è 00, 15, 21: `m <= ...` cambia `m` solo dopo il processo, quindi ogni giro legge il valore vecchio (3 x 0, 3 x 7, 3 x 11). È anche il nostro.

Stesso esito `unwarned` per:
- `s/s6.sv` (100 giri; normale 4a 74 d8, `-O0`, `--public-flat-rw` e `-fno-life-post` 00 58 58);
- `u/u3.sv` (`w = m; m <= '{d, w[0], w[1], w[2]};`);
- `u/u5.sv` (`w <= m;`);
- `w/w5.sv` (`x = w` con `assign w = m`);
- `v/a9.sv` (letto per elemento, scritto intero: `y <= m[0] + i; m <= n;`).

**Prova contraria:** `u/u2.sv` è `s6` con `w[0] = m[0]; w[1] = m[1];` al posto di `w = m;`: esce `two answers` con l'avviso giusto. Con un ciclo che Verilator apre (`y2`, `y4`, fino a 40 giri) non c'è differenza.

**Correzione (provata in `/tmp/rev_g17_c/fixed`, `tools/fix.py`):** in `whole`, `for _, where in self.loops: self.turning[where][0].add(var)`; in `assign_whole`, `for _, where in self.loops if later else (): self.turning[where][1].add(var)`. Con queste righe `s6`, `u3`, `u5`, `a9` e `w5` danno `two answers` con l'avviso. Non ho rifatto i casi noti con la correzione.

## F2. MEDIO: avviso perso, array letto intero prima di scriverlo

`findings/r/r9.sv`:
```
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2], w [2];
 always_comb begin w = n; y = w[1]; n[0] = b; n[1] = a; end assign z = n[1]; endmodule
```
- HEAD: `0 differenze (...)`, nessuna NOTE.
- `de5c15ca`, stesso file: `NOTE a variable that a process of logic reads before, in the text, it writes it: ... t.n at line 1, t.w at line 1`.

Con a=1, 5, 9 le quattro versioni di Verilator danno y = 1, 5, 9. Per lo standard (9.2.2.2.1: ciò che il processo scrive non lo fa ripartire) y prende il valore della volta prima: al secondo passo 1, al terzo 5. Con gli elementi uno a uno (`r/r5.sv`, `r/r10.sv`) l'avviso c'è. Manca anche in `r/r11.sv` (`y = a inside {n}`), forma che prima si fermava.

Non ALTO: leggere prima di scrivere in un processo di logica non è codice ordinario, e la lettura 15 aveva dato MEDIO alla stessa forma.

**Correzione (provata):** in `whole` aggiungere l'array a `sooner` se qualche suo elemento non è ancora stato scritto. `r9` e `r11` hanno di nuovo l'avviso.

## F3. MEDIO: `always @*` che non parte finché niente cambia

`findings/n/n4.sv`:
```
logic [3:0] st = 2; logic wr = 1; logic [3:0] c = 0;
always @(posedge clk) begin if (go) st <= st + 1; if (wr) c <= c + 1; end
always @* wr = st == 5;   assign y = c;
```
`same`, nessuna NOTE. Con go=0 e tre colpi di clock le quattro versioni di Verilator e noi diamo y = 0, 0, 0.

Per lo standard i valori delle dichiarazioni ci sono prima che i processi partano (6.8), e `always @*` aspetta un cambiamento (9.2.2.2.2). `st` non cambia, quindi `wr` resta 1 e y = 1, 2, 3.

In `c/starinit2.sv` (`cnt = 3`, `nxt = 9`, `always @* nxt = cnt + 1`) lo standard dà n = 9 all'inizio e il registro prende 9; le quattro versioni e noi 4. In `n/n1.sv` è lo stesso con la lista scritta: `always @(st or en)`.

MEDIO come il rilievo gemello della sedicesima lettura (F5 di `gstack/68`): serve un valore iniziale diverso da quello della logica, e nessun ingresso letto dal processo.

**Correzione (non provata):** dare l'avviso anche quando tutto ciò che il processo legge ha un valore nella dichiarazione, e anche per le liste scritte a mano.

## F4. MEDIO: impulso su un elemento di array

`findings/zz/b2.sv`:
```
logic c [2]; logic r; always_ff @(posedge clk) r <= e;
always_comb begin c[0] = 0; c[1] = 0; if (r) c[0] = 1; if (d[0]) c[1] = 1; end
always_ff @(posedge c[0]) y <= y + 1;
```
`same`, nessuna NOTE. Con `logic [1:0] c` (`zz/b1.sv`) o `logic c` (`zz/b3.sv`) esce `NOTE a signal that starts processes and that a process writes with = more than once ...`.

Con e=1 fermo e d che cambia, le quattro versioni danno y = 1, 1, 1, 1. Per lo standard ogni volta che d cambia il processo rifà `c[0] = 0; c[0] = 1`: è un fronte, e y sale.

**Correzione (non provata):** in `execute.py`, dove si scrive un elemento con `=`, aggiungere l'array a `rewritten` se quell'elemento è già stato scritto; lo stesso in `assign_whole`.

## F5. BASSO: avvisi falsi

- `q/q2.sv`: albero di somme `s[l+1][i] = s[l][2*i] + s[l][2*i+1]`, ogni elemento scritto prima di essere letto: esce "reads before, in the text, it writes it". Anche `q3`, `q4`, `p/p14.sv`. La causa 76 di `CONSEGNA.md` dice che questo avviso falso è tolto: è vero solo per gli array a una dimensione.
- `x/x3.sv`: `8'(d) inside {L}` con L di elementi da 8 bit: esce "`inside` with an array whose elements have another width". Con `d[7:0]` (`x4`) non esce.

Non spiegano nessuna differenza (insieme vuoto di variabili), quindi non nascondono un errore.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- 277 circuiti scritti a mano (`findings/`), giudicati con `FRONT_PLAIN=all`; per quelli dei rilievi ho letto anche i valori di Verilator normale e `-O0` (F1, F2, F3 e F4 anche `-O3` e `--public-flat-rw`).
- 595 circuiti a caso di due generatori nuovi: 300 con fili costanti (`tools/gen_tie.py`: 270 uguali, 22 con due risposte e l'avviso, 8 rifiutati da Verilator) e 295 con array interi (`tools/gen_whole.py`: 294 uguali, 1 con due risposte e l'avviso). Nessuno sbagliato. Il secondo non ha trovato F1 da solo: la forma è rara a caso.
- L'albero di `-O0` eseguito come fa `Netlist.unfolded`, sempre e non solo quando serve, su 1.355 casi noti presi a caso (`tools/plain.py`; altri 166 si fermano prima): 0 guasti; 1 oltre i 25 s (`m6.sv`, quasi tutto traduzione, un `initial` con 131.072 scritture, vicino al limite scritto nel piano).
- Tempi: 22 famiglie nuove a più misure (`tools/fam.py`), nessuna con una crescita anomala. `scale.py` comincia a contare dopo `t.doubts()`, quindi non vede il tempo di `cxx.py`: l'ho misurato a parte, e cresce in proporzione.
- `corsa.txt` e `corsa_intera.txt`: nomi dei generatori giusti, semi che non si sovrappongono; 10.824 casi noti, tutti i file presenti; 37 famiglie in `scale.py`; righe dei file del piano giuste.
- La correzione di `check.py` (causa 80), l'avviso `inside` e `v inside {ARRAY}`, gli indici con conti costanti (`standard.intact`): provati con circuiti miei, nessun difetto oltre a F2 e F5.

NON verificato:
- La correzione di F1 e F2 sui casi noti interi; F3 e F4 non corretti.
- F2, F3 e F4 con un secondo simulatore: non ce n'è uno qui, il valore giusto viene dal testo dello standard citato a memoria, non riaperto.
- `case (s) inside` con voci con e senza segno (`d/cin3.sv`): lo standard si può leggere in due modi, non lo conto.
- `mutants.py`, `regress.py`, `guarded.py`, la corsa su GitHub, chip interi, l'esame ChiBench (mai aperto).
- `netlist.py:208` taglia ancora a tre nomi senza dire quanti altri sono (la causa 76 dice che ora lo dice): visto leggendo, non sono riuscito a farlo uscire con un circuito.

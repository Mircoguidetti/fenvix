> **Trentacinquesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9bac5a77`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 261-273).

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 3 BASSO, 2 AVVISO

Nessun valore nostro sbagliato trovato: i due ALTI sono uno del giudice e uno di tempo.

| N. | Voto | Che cosa | Dove | Nato con |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Il giudice non prova mai "due scritture nello stesso posto" quando il posto è un bit o una riga di un vettore, quando i due indirizzi di una memoria hanno larghezze diverse, e fra una scrittura con `=` e la lettura dopo. Una traduzione con l'ordine sbagliato passa come `0 differenze ... all tried` su circuiti comuni | `solver.py:77-79` (`order`) | lettura 34 (causa 251, chiusa a metà) |
| 2 | ALTO | Tempo: un ciclo che scrive un vettore un bit alla volta e lo rilegge a un posto che cambia: 2.048 bit da 4,4 a 87,7 s, e un'altra forma da 6,6 a 192 s | `execute.py:477` (`has_written`) | lettura 34 (causa 255) |
| 3 | MEDIO | Due avvisi falsi su codice comune (`for (int i=0;i<32;i+=8) y[i +: 8] <= d[24-i +: 8]`, e `v[a + g]` in un `generate`), che nascondono una differenza vera nel confronto con Icarus | `position.py` (`Index.values`, `falls`), `standard.py:2227` (`there[0]`) | lettura 34 (causa 253) |
| 4 | BASSO | Tempo di `position.py`: 1.024 selezioni in un `generate` da 0,8 a 24,2 s | `position.py`, `EXHAUSTIVE` | lettura 34 |
| 5 | BASSO | Il giudice dice `SENZA RIFERIMENTO: a port is not in the C++` se una struct non impacchettata, mai usata, ha un campo con il nome di una porta | `bench.py:103-134` (`Members`) | vecchio |
| 6 | BASSO | PIANO.md riga 185 dice che il giudice chiede chi vince "fra due scritture di fila nella stessa parola di una memoria", e che `unseen.py` scambia "quell'ordine": la prima cosa è vera solo con indirizzi larghi uguale, la seconda non riguarda le memorie | `PIANO.md:185`, `CONSEGNA.md` causa 251, `unseen.py` (`swapped`) | lettura 34 |
| 7 | AVVISO | `f(a[POSTO])` con `f` che legge da sola altri bit di `a`: l'avviso manca se il posto non è un numero scritto (`a[P]`, `a[1+2]`, `a[i]`, `a[g]`), in `w[0][1]` e in `s.x[1]` | `standard.py`, `hidden` e `pieces` | causa 254, chiusa a metà |
| 8 | AVVISO | `p[1] <= 0; if (a) p[1] <= 1;` con `always @(posedge p[1])`: l'avviso manca se `p` è un array | `execute.py:725` | causa 254, chiusa a metà |

Tutti i percorsi qui sotto partono da `/tmp/rev_g35_c/`. In ogni shell prima `source /tmp/rev_g35_c/env.sh`.

## 1. ALTO: il giudice non prova due scritture nello stesso posto

**Prova A, giudice intero.** `findings/c/y6.sv`, una memoria di 300 parole con due porte, indirizzi di 8 e di 9 bit:

```
module t(input clk, input wa, wb, input [7:0] a, input [8:0] b, input [7:0] d, e, r, output logic [7:0] q);
 logic [7:0] m[0:299]; always @(posedge clk) begin if (wa) m[a] <= d; if (wb) m[b] <= e; q <= m[r]; end endmodule
```

`python3 tools/swapw.py findings/c/y6.sv:t findings/c/y5.sv:t` scambia le due scritture nella nostra traduzione e chiama `check.judge`. Con lo sbaglio dentro l'esito è `same` per tutti e due:

```
y6.sv ('same', 'first two writes exchanged|') | without the mistake: ('same', '0 differenze (... 7 limits all tried)')
y5.sv ('same', 'first two writes exchanged|') | without the mistake: ('same', '0 differenze (... 12 limits all tried)')
```

Il valore giusto: con `wa = wb = 1`, `a = b`, resta `e`, perché l'ultima scrittura vince. Con lo scambio resta `d`.

**Prova B, vettori.** `python3 tools/other.py findings/rilievo1/non_visti.txt`: traduce un secondo circuito, uguale ma con l'ordine scambiato, e lo confronta con il C++ di Verilator di quello giusto. I limiti vengono dal circuito sbagliato, come con uno sbaglio vero. I quattro numeri sono le differenze viste nelle quattro corse:

```
bit128_0 wrong 1 [0, 0, 0, 0] <<<< NOT SEEN , 6 limits all tried      if (we) q[a] <= d[0]; if (ld) q[b] <= e[0];          128 bit
dirty    wrong 1 [0, 0, 0, 0] <<<< NOT SEEN , 6 limits all tried      if (set) v[a] <= 1; if (clr) v[b] <= 0;              256 bit di validità
regs     wrong 1 [0, 0, 0, 0] <<<< NOT SEEN , 329 limits all tried    if (we) m[wa] <= d; if (ld && rs == 9) m[rd] <= e;   32 x 32
fwd4     wrong 1 [0, 0, 0, 0] <<<< NOT SEEN , 5 limits all tried      m[a+c] = d;  q <= m[b ^ 8'h55];                      la lettura prende il valore vecchio
mem_width_0 wrong 1 [0, 0, 0, 0] <<<< NOT SEEN , 11 limits all tried  come y6
```

Ogni circuito giusto dà `[0, 0, 0, 0]`. Sono forme comuni: bit di validità, scoreboard, banco di registri con due porte.

- **Quanto è raro.** Molti altri scambi dello stesso tipo (`pairs.txt`, `pairs2.txt`, `pairs4.txt`, `pairs6.txt`, `pairs8.txt`) si vedono, ma spesso per caso, in uno o due tick (`setclr`, `setclr2`, `valid1024`, `fix_shape`: un tick solo). Con una memoria e indirizzi larghi uguale la corsa dei limiti lo vede quasi sempre: lì la domanda c'è.
- **Causa.** `order` chiede "stesso indirizzo" solo se `wide[at] == wide[to]`, e solo fra scritture di memoria. "Tutte e due vere" lo chiede solo se una scelta sta direttamente dentro l'altra. Per le righe di un vettore in mezzo ci sono `concat` ed `extract` (lo mostra `tools/goals.py findings/u/regs4.sv`): si chiede `we` insieme a `ld`, mai `wa == rd`. Per la lettura dopo una scrittura con `=` non c'è nessuna domanda.
- **Stessa famiglia, meno grave.** Una sola voce sbagliata su 512 in una tabella tenuta in un vettore (`rompar`), o un bit su 512 di un filo letto con `v[a]` (`muxwide`), non si vede e il testo non dice niente. Non lo conto a parte.
- **Correzione.** Allungare l'indirizzo più stretto con zeri; chiedere "posto uguale", con le due condizioni vere, per ogni coppia di posti variabili usati sullo stesso vettore o memoria (scrittura e scrittura, scrittura con `=` e lettura dopo). Finché non c'è, scriverlo fra i `NOT TRIED`. Aggiungere a `unseen.py` lo scambio delle scritture di memoria e di `q[a]`/`q[b]`.

## 2. ALTO: un tempo che cresce con il cubo

`findings/time/q9.sv` (2.048 bit: ogni posto è nuovo, o la copia di quello `away` posti prima):

```
always_comb begin x = '0; for (int i=0; i<2048; i++) x[i*1 +: 1] = is_lit[i] ? lit[i*1 +: 1] : x[11'(i - away)*1 +: 1]; end
```

Comando: `tools/trans.sh CARTELLA_FRONT FILE`. Conta solo la traduzione, non Verilator né il giudice. "Prima" è il codice in `base/`.

| Circuito | Bit | Prima | Adesso |
| --- | --- | --- | --- |
| `q8.sv` | 1.024 | 1,8 s | 15,7 s |
| `q9.sv` | 2.048 | 4,4 s | **87,7 s** |
| `p5.sv` (`y[i] = x[(p+i)%N]; x[i] = x[i] ^ y[i];`) | 512 | 0,4 s | 3,0 s |
| `p5b.sv` | 1.024 | 1,8 s | 23,7 s |
| `p5c.sv` | 2.048 | 6,6 s | **192,1 s** |

- **Causa** (`tools/prof.py findings/time/q3.sv`): `has_written` chiama `g.support(part)` a ogni giro, senza tenere quello che ha già guardato: 89 dei 95 secondi con il misuratore acceso.
- **Correzione provata nella mia copia, poi tolta:** `g.touches` con una memoria per variabile. `q9` torna a 4,3 s, `q8` a 1,2, `q3` a 1,4. `p5b` scende solo a 11,4 s: lì resta un'altra parte del costo, che non ho cercato. Non ho rifatto i casi noti con quella modifica.
- **Limite della prova:** con pezzi da 8 bit (`q7.sv`, 256 posti) il tempo non cambia (2,2 e 2,6 s). Serve un vettore grande scritto un bit alla volta.

## 3. MEDIO: due avvisi falsi su codice comune, nati con `position.py`

**3a. I cicli.** `findings/y/b11.sv`, un vettore `[31:0]` che parte da 0, sempre dentro i limiti:

```
always_ff @(posedge clk) for (int i=0;i<32;i=i+8) y[i +: 8] <= d[24-i +: 8];
NOTE some bits of a vector that does not begin at 0 or that goes up, partly outside of it on the side of its lowest number ...
```

Tutto falso: il vettore parte da 0 e nessun bit è fuori. Prima non c'era nessun avviso. Lo stesso in `x/f4`, `x/f6`, `x/f11`, `y/b7`, `y/b9`, `y/b13`. Icarus dà i nostri valori in f4, f11, b7, b9, b11 e b13. Causa: `Index.values` prova anche i valori negativi di `int i`, che il ciclo non dà mai. Correzione: usare i limiti del ciclo, come faceva `within_turns`, tolta con questa modifica.

**3b. Le copie di un `generate`.** `findings/y/g1.sv`:

```
input [2:0] a, input [0:15] v ... for (genvar g=0; g<8; g++) assign y[g] = v[a + g];
NOTE an index made of a sum, or of a difference, in a vector that does not begin at 0 ...: for the standard it has only its own bits, and after the last number it starts again from 0
```

Falso: `g` ha 32 bit, la somma non ricomincia da 0. Icarus uguale in g1 e g5. Lo stesso in `g3`, `g4`, `g5`; prima non c'era. Causa, vista con `tools/falls2.py findings/y/tu4.sv`: `fallen` prende `there[0]`, il testo della **prima** copia (`g = 0`), e lo confronta con il posto di Verilator di un'altra copia (`g = 7`). Correzione: usare il testo della copia giusta, o i numeri dall'albero di Verilator.

**Perché MEDIO e non BASSO:** l'avviso falso nasconde una differenza vera. `findings/y/hide.sv` ha dentro il rilievo 7 e il ciclo di 3a; `nohide.sv` è lo stesso con il ciclo scritto `y[i*8 +: 8]`:

```
noted hide.sv   | z at tick 12: Icarus 0, ours 1 | some bits of a vector that does not begin at 0 ...
DIFF  nohide.sv | z at tick 3: Icarus 0, ours 1
```

## 4. BASSO: il tempo di `position.py`

`findings/time/p1.sv`, `for (genvar g=0; g<1024; g++) assign y[g] = v[a + g];` con `v [1024:1]` e `a` di 14 bit: traduzione da 0,8 a 24,2 s. `p2.sv` (512 copie, due variabili di 7 bit): da 0,5 a 19,7 s. `p1b.sv` (4.096 copie, `a` di 12 bit): da 4,2 a 27,1 s. Cresce in proporzione alle copie, non con il quadrato. Correzione: tenere un risultato solo per le copie che cambiano solo una costante, o abbassare `EXHAUSTIVE`.

## 5. BASSO: "a port is not in the C++"

`findings/g/k25.sv`: `struct {logic [3:0] a; int k;} s;`, mai usata, accanto alla porta `a`. Esito `SENZA RIFERIMENTO: a port is not in the C++ of Verilator`. Senza un campo con quel nome (`k28.sv`) è uguale, 0 differenze. `Members` prende per variabili anche i campi delle struct, trova due `a` e non sceglie. Il giudice si ferma, non sbaglia.

## 6. BASSO: PIANO.md riga 185

Vedi il rilievo 1. `swapped` in `unseen.py` guarda solo una scelta (`mux`) dentro un'altra; lo scambio di due scritture di memoria non lo fa.

## 7. AVVISO: funzioni che leggono da sole altri bit

`assign y = f(a[P]);` con `f = x ^ a[0]` e `P = 3`. Per lo standard un `assign` si rifà quando cambia quello che c'è scritto dentro, cioè `a[3]`; Verilator e noi lo rifacciamo anche quando cambia `a[0]`. Icarus dà un altro valore e non c'è nessun avviso in `a/h2`, `q/j2` (`a[i]`), `q/j5` (`a[1+2]`), `q/j8` (`w[0][1]` e `w[0][0]`), `q/j9` (`a[g+1]` in un `generate`), `a/h5` (`s.x[1]` e `s.x[0]`). Con `a[3]` scritto come numero l'avviso c'è (`a/h1`). Causa: `pieces` dà `"?"` a un posto che non è un numero, e `covered` lo prende per "legge tutto".

## 8. AVVISO: due `<=` di fila su un elemento di array

`a/a1.sv` e `z/a3.sv`: `p[0] <= 0; if (a) p[0] <= 1;` e `always @(posedge p[0]) q <= q + 1`. Per lo standard c'è un fronte in più: Icarus 2, noi e Verilator 1, nessun avviso. Con una variabile sola, un campo o un'interfaccia l'avviso c'è. `rewritten_later` si riempie solo nel ramo `VARREF`, non in `ARRAYSEL`. Manca anche con un posto che cambia (`a/a6`, `a/a16`, `z/a2`), ma lì Icarus non mostra la differenza in 150 tick: quella parte non è provata.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 693 circuiti in `findings/`: 362 scritti a mano (quasi tutti giudicati), 260 a caso, 71 per i tempi (questi quasi tutti solo tradotti). In più 81 confronti fra un circuito giusto e uno sbagliato (`pairs*.txt`). Alcuni circuiti "sbagliati" erano in realtà uguali al giusto (`sat`, `fifo`, `divclk`, `latch1` secondo): non li conto.
- I 260 circuiti a caso vengono da un generatore mio (`tools/gen1.py`: vettori divisi fra processi, letti e riscritti a posti che cambiano, anche in due copie di un modulo): nessun valore diverso senza avviso. Dei primi 60, molti li rifiuta Verilator o si fermano. Altri 82 con semi nuovi (`rnd3.out`): 79 uguali, 3 due risposte con l'avviso.
- Costrutti misti: costanti calcolate presto, valori iniziali, latch, clock che passano da vettori, funzioni, struct, interfacce e memorie, reset fatti dentro, struct non impacchettate, `real`, classi, code. Nessun blocco del traduttore.
- Icarus su una parte dei circuiti. Restano senza avviso tre differenze che non conto: `d/e21` (l'ordine al tempo zero), `h/n15` (una gara fra un filo e un processo), `d/e7` (un campo con il segno in una `union`: la conversione tiene il segno, il nostro valore è quello dello standard; l'ho ragionato, non provato con un terzo simulatore).
- 15 famiglie di tempi nuove a tre misure (`tools/fam.py`): nessuna passa il minuto. Un ordinamento a bolle di 96 valori si ferma per la profondità dopo 23 s. Un caso a parte, la preparazione della chiave di RC4 tutta in logica (`sc/rc4.sv`), prende 67,7 s; era lento anche prima, non è un rilievo.
- Documenti, contati: 31.880 casi noti, 2.401 circuiti della lettura 34 con gli stessi esiti scritti (nell'elenco le righe sono 2.402, una in più, da rifare a mano), 33.321 righe di tabelle, 142 circuiti `bitless` (93 / 48 / 1), 164 righe di `position.py`, 71 famiglie di `scale.py`. Le cause 248, 249 e 250 reggono nelle altre forme provate; la 251 e la 254 sono chiuse a metà (rilievi 1, 7, 8); la 253 e la 255 hanno portato i rilievi 3 e 2.

**NON verificato**
- La correzione dei rilievi 1 e 3 (solo proposta) e l'effetto di quella del 2 sui casi noti.
- I numeri delle corse su GitHub, le prove lunghe del progetto e l'esito dei 31.880 casi noti: non li ho rifatti.
- La causa 256 (400 `else if`) e i numeri dei confronti degli avvisi su 1.700 circuiti.
- Moduli grandi di codice vero, e quante volte i rilievi 3a e 3b escono lì.

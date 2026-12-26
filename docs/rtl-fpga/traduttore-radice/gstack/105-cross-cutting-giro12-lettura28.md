> **Ventottesima lettura del giro 12 (26/12/2026): NON pulita; nell'insieme NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `5c68040d`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 183-190).

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 5 BASSO, 3 AVVISO

Lettore C, ventottesima lettura. Metodo: regola per luogo. Tutti i file sono in `/tmp/rev_g28_c`. Nessun valore sbagliato del traduttore trovato: i due ALTO riguardano un avviso messo al contrario e un tempo.

## Difetti del traduttore o del giudice

| N | Voto | Cosa | Dove | Nato nel diff nuovo? |
|---|---|---|---|---|
| F1 | ALTO | L'avviso nuovo su `**` con il segno è al contrario: manca sui modelli che sbagliano ed esce su quelli giusti. Il giudice dice "DUE RISPOSTE SENZA AVVISO" | `cxx.py:169`, `tree.py:80-83` | sì |
| F2 | ALTO | Il tempo degli avvisi cresce con il quadrato delle copie di un modulo: 512 copie di un modulo di 15 righe, 132 s (prima 32) | `standard.py:1061` (`partly` con `copies`) | sì |
| B1 | BASSO | Avviso falso "a write/read at a number… not all inside" su un modulo con parametri usato in due misure | `standard.py`, `partly` | no |
| B2 | BASSO | Avviso falso "a write past the end goes to another element" con l'indice protetto da `if (ad[7:2] < N)` | `standard.py` | no |
| B3 | BASSO | Avviso falso "bits read past the end of a vector, at a position that never changes" su una funzione che scrive soltanto, protetta | non trovata la riga | no |
| B4 | BASSO | Avviso falso "a number less than 0 on less bits" su un parametro `T RST = '0` cambiato in `16'd77` | `standard.py` | no |
| S1 | BASSO | Fermata falsa "driven by 2 processes": due `always_comb` che scrivono parti separate con un indice protetto di più di 10 bit | `graph.py:16` (`TRIED = 10`), `netlist.py:942` | non controllato |

## Avvisi mancanti dove Verilator non segue lo standard (AVVISO, non decidono l'esito)

| N | Cosa | Dove |
|---|---|---|
| A1 | Valori di un `enum` calcolati con più bit del dovuto, quando la regola non sa calcolare il valore: nessun avviso | `standard.py`, `enums` (riga 540) |
| A2 | Parametro `~F(2)`: manca l'avviso se due moduli hanno una funzione con lo stesso nome | `standard.py:816` (`others`) |
| A3 | Scrittura con un indice con il segno e largo giusto in un array impacchettato con elementi di più bit: nessun avviso (il piano lo dichiara, ma ora il codice lo dà negli altri casi) | `standard.py`, `cut` (riga 1744) |

---

## F1 - ALTO: l'avviso su `**` con il segno è al contrario

Circuito `findings/d3/w5_1.sv`:

    module w5_1(input signed [4:0] a, input signed [3:0] b, input clk, c, output logic [12:0] r);
      always_ff @(posedge clk) begin if (c) r[4:0] <= a ** b; r[12:5] <= a; end
    endmodule

Comando (dalla cartella `front`): `FRONT_PLAIN=all python3 -I check.py /tmp/rev_g28_c/findings/d3/w5_1.sv w5_1 - clk=2`

Risultato (rifatto alla fine):

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output r: ours 0x1fe1, Verilator 0x1fe0 / … (73 in all; NOTE line 2: a power (**) with a sign … (only with -O0))

- Chi ha ragione: noi. -1 elevato a un numero negativo pari fa 1 (standard, tabella 11-4). Verilator dà 0.
- Perché: Verilator scrive `VL_POWSS_III(32,5,4,…)`. In `verilated_funcs.h` la base è confrontata con -1 sui bit del **risultato** (il primo numero, 32), ma la base ne ha 5: non la riconosce. Il C++ è sbagliato quando i due numeri sono diversi, giusto quando sono uguali.
- La regola guarda un'altra cosa: se il risultato è scritto con meno bit della sua parola (`w32/8`). Così segnala `(8,8,4)`, che è giusto, e tace su `(32,5,4)`, che è sbagliato. Qui dice "only with -O0", mentre sbagliano il modello normale, quello con -O3 e quello con le variabili pubbliche.
- Stesso difetto: `d1/p15`, `d2/q1`, `d3/w33_1`, `d3/w40_1`, `d4/e1`, `d4/e2`, `d4/e4`.
- L'altro lato: `findings/d1/p2.sv` (`assign r = a ** b` con `a` di 8 bit) dà `0 differenze` e l'avviso "(in all its models)", falso. Così anche `d1/p3, p12`, `d2/q3, q6, q10`, `d4/e8, e9` e un semplice `s ** 2` con `s` di 8 bit.

Correzione provata nella mia copia `fix/`: nel file `.tree` confrontare i bit della riga POWSS con quelli della riga dopo (la sua base) e avvisare quando sono **diversi**. Con questa i casi sbagliati diventano "VERILATOR HA DUE RISPOSTE" con l'avviso, e p2, p3, p12, q10, e8, e9 non hanno più quello falso. Non l'ho passata sulla lista nota.

## F2 - ALTO: il tempo degli avvisi cresce con il quadrato delle copie

Circuito `findings/pe512.sv` (fatto da `findings/pe.py 512`): un `generate for` con N copie di `pe #(.ID(g))`, un modulo di 15 righe con normali `s[15:8] = …`. Comando: `python3 tools/t1.py findings/pe512.sv`.

| Copie | Avvisi, codice nuovo | Avvisi, codice `b131eb54` | Avvisi, con la correzione di prova |
|---|---|---|---|
| 128 | 8,4 s | 5,2 s | 4,9 s |
| 512 | 131,9 s | 32,5 s | 39,6 s |

Con 512 copie Verilator prende circa 11 s e la traduzione circa 7. La macchina è divisa con altri lettori, quindi i tempi oscillano, ma 512 l'ho misurato due volte (128,4 e 131,9 s). Con 128 copie il danno è piccolo: è ALTO perché con 512 si passano i due minuti e il tempo cresce circa 16 volte per 4 volte le copie.

Seconda famiglia, `copies_sel` in `tools/tm.py` (C copie con C selezioni ciascuna): C=30 1,6 s, C=60 5,7 s, C=120 44 s. Con C=80 il profilo conta 6.480 chiamate di `copies`, che diventano 512.080 chiamate di `look`.

Perché: `every` contiene già la selezione una volta per ogni copia, e per ognuna `at["copies"]` ripassa tutte le copie.

Correzione: guardare ogni selezione solo nella copia a cui appartiene (toglie anche B1). La mia prova, una sola volta per posto, risolve il tempo ma perde 2 avvisi di `r27_a` (righe 394 e 395, `localparam` dentro un generate): **non va presa così com'è**. In `scale.py` manca una famiglia con selezioni di bit in molte copie: va aggiunta.

## B1-B4 - BASSO: avvisi falsi su codice normale

Tutti danno `0 differenze`: il valore è giusto, l'avviso no. Comando: `python3 -I check.py FILE TOP - clk=2`. C'erano già in `b131eb54`.

- **B1** `findings/fn2/k1.sv`: `for (genvar g…) … o[g*4 +: 4] <= d` in un modulo usato con N=4 e N=7. Avviso "a write at a number on some bits of a vector that are not all inside of it". Con una misura sola (`k2`) non esce. Il giro di una copia è confrontato con il vettore dell'altra. Anche `k3`, `k6`, `m1/m10`, `m1/m11`, `m2/s3`, `t8/h2`. Correzione: la stessa di F2.
- **B2** `findings/m2/s4.sv`: `if (we && ad[7:2] < N) r[ad[7:2]] <= d`, il solito banco di registri. Avviso "an index with more bits than it needs". Anche `m2/s5`, `w1/a4`, `t8/h1`, `t8/h3`. Correzione: guardare la protezione anche qui, come già si fa per i vettori.
- **B3** `findings/fn2/k7.sv`: `function void w(k); if (k >= 10) return; o[k] = d[0];`. Avviso "bits read past the end…", ma non legge niente. Anche `k8`, `k9`, `t8/h11`.
- **B4** `findings/m1/m2.sv`: `parameter type T = logic [7:0], parameter T RST = '0`, usato con `.T(logic [15:0]), .RST(16'd77)`. Avviso sul numero minore di 0: nessun numero lo è.

## S1 - BASSO: fermata falsa

Circuito `findings/s1/s3.sv` (`input [15:0] i`):

    always_comb begin v[7:0]  = d; if (i < 8) v[i] = d[0]; end
    always_comb begin v[15:8] = d; if (i >= 8 && i < 16) v[i] = d[1]; end

Comando `python3 -I check.py findings/s1/s3.sv s3 -` → `FERMATO: s3.v: bits 0 to 7 are driven by 2 processes`. I due processi non scrivono mai gli stessi bit. Oltre 10 bit di indice i valori non si provano. Uguali `s1`, `s2`, `s4`, `s5`; con `always_ff` (`s6`, `s7`, `s8`) si traduce. Non ho trovato questo limite nella sezione 3 del piano. Forma poco comune, e la fermata è dichiarata: per questo BASSO. Correzione: ricavare i limiti dell'indice dai confronti con numeri, oppure scriverlo nel piano.

## A1 - AVVISO: valori di un `enum`

Tabelle: `python3 -I table.py 1 findings/tab3.txt` (righe 437-455, 559, 560, 597, 598), `tab4.txt`, `tab6.txt` (righe 90-94, 115-119). Esempi con base `logic [7:0]`:

| Forma | Verilator e noi | Standard |
|---|---|---|
| `A = !4'd0 + 1'b1` | 2 | 0 |
| `A = ~W'(3)` con W = 4 | fc | 0c |
| `A = K << 1` con K di 4 bit = 9 | 12 (esadecimale) | 2 |

Uguale con `~f(2)`, `~M[7]`, `$onehot`, `inside`, il valore di un altro enum, e con copie di un modulo, di un'interfaccia o di un generate con parametri diversi. Causa: quando `worth` non conosce il valore, la regola tace. Correzione: se il valore non si conosce, l'espressione è più stretta della base e c'è un operatore che può crescere (`~`, `+`, `<<`), dare l'avviso; e guardare ogni copia con i suoi parametri.

## A2 - AVVISO: due funzioni con lo stesso nome

`findings/fn/two.sv`: `m1` e `m2` hanno ciascuno una `F` di 4 bit e usano `w #(.P(~F(2)))`, `w #(.P(~F(3)))`, con P di 16 bit. Verilator e noi: `000c` per il primo. Standard e Icarus: `fffc`. L'avviso esce solo alla riga 3, non alla 2; con una funzione sola (`one.sv`) esce. Causa: `others` prende anche i nodi di tipo (`BASICDTYPE`) che stanno nello stesso punto della chiamata. Correzione: lasciare fuori i nodi `*DTYPE`.

## A3 - AVVISO: indice con il segno in un array impacchettato

`findings/sg/n1.sv`: `logic [15:0][1:0] o; o[p] <= d` con `p` con il segno, di 4 bit → `0 differenze`, nessun avviso. Per lo standard (e Icarus) scrivere a -4 non fa niente; Verilator e noi scriviamo `o[12]`. Anche `n4`, `n5` e 13 righe di `tab7.txt`. L'avviso invece esce con un vettore semplice (`n2`) e in `n3`, `n6`, `n7`. La sezione 3 del piano (riga 39) dice che questo indice non ha l'avviso: ora è vero solo in parte. Correzione: estendere la regola a questa forma, oppure aggiornare la frase.

---

## Cosa ho verificato

- **Circuiti scritti a mano**: circa 270, giudicati con `check.py`. Scritture protette, ingressi con un valore di default (livelli, array di istanze, generate, interfacce, bind), clock letti in ogni posto, potenze (67), liste di array, moduli comuni in due misure (contatore, arbitro, fifo, crc, banco di registri), stesso testo incluso in due moduli.
- **Circuiti a caso**: 560 con un mio generatore (`casi/round12/generators/kc_a.py` nella mia copia, semi da 1.650.000.000 e 1.650.010.000). 363 uguali, 197 fermati, 0 diversi, 0 senza avviso.
- **Tabelle**: 3.389 righe (`tab1`-`tab7`, `tab8b`), forma per luogo. Le righe MISSING vere sono solo A1, A2 e A3. Le altre erano valori "giusti" sbagliati da me, per esempio le 29 di `tab8b` (`4'(m) == 13`, dove `4'(m)` tiene il segno e il confronto non è mai vero).
- **Icarus** su 20 circuiti vari: 13 uguali; 6 non girano in Icarus.
- **Tempi** di 13 famiglie: regolari, tranne `copies_sel` e `pe` (F2). La famiglia con `iff` si ferma, come scritto nel piano.
- **Documenti**: righe dei programmi (graph 615, standard 1.866, execute 808, netlist 2.110, tree 298, cxx 315, judge 714) e 51 famiglie in `scale.py`: giuste.

## Cosa NON ho verificato

- La lista nota intera, le prove lunghe, ChiBench: escluse dal compito.
- `mutants.py`, `guarded.py`, e `witness.py` da solo.
- Le correzioni proposte sulla lista nota: quella di F1 è provata solo sui miei circuiti, quella di F2 perde 2 avvisi. Quelle di B2, S1, A1, A2 e A3 non le ho provate.
- La riga esatta del codice per B3, e se S1 c'era già in `b131eb54`.

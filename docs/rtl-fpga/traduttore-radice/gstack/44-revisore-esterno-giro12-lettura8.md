> **Ottava lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `012eea47`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. 1, 2 e 3 ora hanno l'avviso, dato dal controllo nuovo `cxx.py`; 4 corretto (2.048 bit da 248 a 3,4 s, `age64` finisce in 15 s); 5 corretto; 6 scritto nella sezione 3 del piano. I circuiti sono in `casi/round12/pass8/reviewer_b/`.

NON PULITO: 0 CRITICO, 4 ALTO, 2 MEDIO, 0 BASSO

Lettore B (avversario), giro 12, ottava lettura. HEAD `012eea47`. In tutti i casi trovati dove i valori sono diversi, il valore giusto è quello del traduttore: a sbagliare è Verilator 5.054, e il traduttore non lo dice.

| # | Voto | Cosa | Prova |
| --- | --- | --- | --- |
| 1 | ALTO | `base ** n` su più di 32 bit, con la base che vale 2 e arriva da una porta o da una funzione: Verilator ha due risposte, nessuna NOTE | `findings/v/p5.sv`, `findings/n/r06.sv`, `findings/v/v07_pow2.sv` |
| 2 | ALTO | `~^` fra una costante larga e un confronto allargato, poi messo in una concatenazione a un posto non allineato a 32 bit: due risposte, nessuna NOTE | `findings/v/v01_xnorwide.sv`, `w148.sv`, `w413_orig.sv` |
| 3 | ALTO | valore di 65 bit con la parte alta tutta a 1, allargato a 127 bit: Verilator lascia memoria sporca nei bit alti, nessuna NOTE | `findings/v/v02_cleantop.sv` |
| 4 | ALTO | un processo per bit (o per riga) dentro un `generate for`: il tempo esplode; a 64 x 64 il messaggio di fermata è falso | `findings/time/perbit_2048.sv`, `age64.sv`, `u_rowff*.sv` |
| 5 | MEDIO | fermata falsa: tabella le cui righe non sono larghe una potenza di due, scritta da un processo per colonna; non è in sezione 3 | `findings/c/c07b.sv`, `c07.sv`, `findings/h/a7.sv`, `a8.sv` |
| 6 | MEDIO | fermata su `{>>{...}}` fra un array e un vettore; non è in sezione 3 | `findings/c/c06.sv` |

Non ho trovato nessun valore sbagliato del traduttore. Il giudice, sui circuiti della tabella, vede 1, 2 e 3 e dice `unwarned`, che per lui è un fallimento: manca l'avviso nel traduttore.

Per rifare le prove: `cd /tmp/rev_g12p8_b; . ./env.sh; python3 tools/batch.py 1 FILE` (giudice del progetto) e `python3 tools/vers.py FILE RIFERIMENTO` (programma mio, senza codice del progetto: sei modelli di Verilator contro lo stesso circuito scritto in modo semplice).

## 1. ALTO: `base ** n` con la base 2 che Verilator scopre tardi
Circuito (`r06.sv`, un indirizzo allineato):
```
module align(input [63:0] radix, input [5:0] lg, input [63:0] a, output [63:0] base);
  wire [63:0] sz=radix**lg; assign base=a & ~(sz-1); endmodule
module t(...); align u(.radix(64'd2),.lg,.a,.base(x)); always_ff @(posedge clk) h<=x; endmodule
```
Uscita del giudice:
- `r06.sv | unwarned | tick 4: output h: ours 0x0, Verilator 0x2 (119 in all)`
- `p5.sv | unwarned | tick 3: output y: ours 0x100000000, Verilator 0x1 (148 in all)`
- `v07_pow2.sv | unwarned | output q: ours 0x200000000, Verilator 0x2 (270 in all)`

Versioni di Verilator su `p5` (150 tick): normale 72 sbagliati, -O3 72, -fno-life-post 72; -O0, pubblico e pubblico con -fno-life-post 0. Esempio: esce 0x80 invece di 0x8000000000, cioè 2^39.
**Perché il nostro è giusto:** 2 ** 39 su 64 bit è 0x8000000000 (IEEE 1800, 11.4.3). Verilator cambia `2 ** n` in `1 << n` con l'uno di 32 bit. L'errore è suo, corretto dopo la 5.054 (commit `3c3ccae`, #9641).
**Codice:** `front/execute.py:356-370`, `power()`: nessun avviso. L'avviso che c'è (riga 202) vale solo quando nell'albero lo scorrimento è già scritto, cioè con la base 2 scritta lì vicino.
**Come si corregge (provato in una copia):** in `power()`, se il risultato ha più di 32 bit e l'esponente più di 5, chiamare `strange(...)` quando la base non è conosciuta o vale 2. Così i tre circuiti passano a "two answers" con la NOTE. Guardare solo `base == 2` **non basta**: l'ho provato, e lì la base è ancora un segnale, non una costante. Il prezzo è un avviso di troppo su ogni `b ** n` largo con la base variabile. Si toglie guardando quanto vale la base dopo aver seguito i fili.

**Attenzione, il giudice può non vederlo:** `findings/n/r02.sv` ha la stessa potenza, ma all'uscita c'è un solo bit di confronto (`(a & ~(sz-1)) == 64'h8000_0000_0000`). Il giudice dice `same` senza NOTE, perché con ingressi a caso quel confronto è quasi sempre falso. Solo l'avviso del traduttore può dirlo.

## 2. ALTO: `~^` largo in una concatenazione non allineata
```
module t(input clk, input [7:0] a, b, output [142:0] y);
  wire [127:0] x = 128'h1_0000_0000 ~^ 128'(a >= b); assign y = {x, 15'h0}; endmodule
```
`unwarned | tick 0: ours 0x7fffffffffffffffffffffff7fffffff0000, Verilator 0x7fffffffffffffffffffffffffffffff0000 (300 in all)`.
Versioni (150 tick): normale, -O3 e -fno-life-post 150 sbagliati; -O0 e i due pubblici 0.
**Perché il nostro è giusto:** il bit 32 della costante è 1 e quello del confronto allargato è 0, quindi `~^` dà 0 in quel posto. Spostato di 15 è il bit 47, che da noi è 0 e in Verilator è 1.
Il mio generatore di espressioni larghe l'ha ritrovato da solo due volte in circa 400 circuiti (`w148.sv` su 70 bit, `w413_orig.sv` su 76 bit). Errore di Verilator corretto dopo la 5.054 (commit `87e42f2`, #9642, `V3Expand.cpp`: un pezzo col segno viene spostato a destra).
**Codice:** in `front/execute.py` non c'è nessun `strange` per questa forma. Quelli vicini (righe 192, 203, 217 e 232) guardano solo valori di 32 bit.
**Come si corregge:** NOTE quando un valore di più di 64 bit fatto con `~^` o `~` che contiene un confronto allargato entra in una concatenazione a un posto che non è un multiplo di 32. Non l'ho provata. Le forme sorelle `~128'(a>=b)` (`x1`-`x4`) danno valori uguali: lì l'avviso sarebbe di troppo.

## 3. ALTO: bit alti sporchi quando un valore di 65 bit si allarga
```
function automatic logic [64:0] f(); return 65'({64'hffff_ffff_ffff_ffff, 32'h8000_0000 / 32'(a | 8'h1)}); endfunction
always @(posedge clk) y <= 127'(f());
```
`unwarned | tick 0: register t.y: ours 0x1ffffffff010624dd, Verilator 0x7f6bffffffff010624dd (450 in all)`. Succede anche con `FRONT_PLAIN=0`.
**Perché il nostro è giusto:** `127'()` di 65 bit senza segno mette zeri sopra (IEEE 1800, 6.24.1 e 10.7). I bit alti di Verilator cambiano a ogni corsa (visti 7f2b, 7f6b, 7ff9, 7f3f, 7f11): è memoria non pulita.
**Limite della prova:** con il mio programma le sei versioni danno tutte il valore giusto. L'errore dipende da cosa c'è in memoria, quindi si vede nel banco del progetto (5 corse su 5) e non nel mio. Per questo è un ALTO e non di più.
Errore di Verilator corretto dopo la 5.054 (commit `a4fe542`, #9554, `V3Expand.cpp`). Le forme sorelle `c1`-`c5` danno valori uguali.
**Come si corregge:** NOTE quando un valore di più di 64 bit, largo non multiplo di 32, con la parola più alta fatta di soli 1 costanti, viene allargato. Non l'ho provata.

## 4. ALTO: un processo per bit o per riga
`for (genvar g...) always_ff ... q[g] <= ...` è il modo normale di scrivere bit di attesa, tabelle di età e banchi di registri. Tempi misurati con la macchina usata anche dagli altri lettori:

| Circuito | Processi | Esito |
| --- | --- | --- |
| `perbit_512.sv` (un vettore) | 512 | traduttore 5,7 s |
| `perbit_1024.sv` | 1.024 | giudice 42 s |
| `perbit_2048.sv` | 2.048 | traduttore da solo **248 s**; giudice `slow, more than 240 s` |
| `age32.sv` (tabella 32 x 32) | 1.024 | giudice 52,8 s, uguale |
| `age64.sv` (tabella 64 x 64) | 4.096 | il traduttore si ferma dopo minuti con `RecursionError`; giudice `slow, more than 240 s` |
| `u_rowff_512.sv` (array 512 x 32) | 512 | traduttore 9,6 s; giudice 23 s |
| `u_rowff.sv` (array 1.024 x 32) | 1.024 | giudice 76 s, uguale |
| `u_rowff_2048.sv` (array 2.048 x 32) | 2.048 | giudice: non finito in 240 s; il secondo tentativo, più lungo, l'ho fermato io dopo circa 7 minuti |

Verilator impiega meno di 2 s su `perbit_2048` e 9,5 s su `age64`. Gli stessi 2.048 bit scritti con 2.048 copie di un modulo `dff` costano al traduttore 12,6 s: non è la grandezza del circuito, è la forma.

Le cause sono due.
- **Array:** `front/netlist.py:899`. `any(v in o.runner.unordered for o in self.owners[v])` si rifà per ogni coppia di processi, quindi il lavoro cresce con il cubo (143 milioni di passi in 70 s, misurati). **Correzione provata in una copia:** calcolarlo una volta sola prima dei due cicli. Il traduttore su 1.024 righe finisce in 28,7 s con il misuratore acceso; senza la correzione non era finito a 70 s, sempre con il misuratore.
- **Vettori:** ogni processo produce un valore largo quanto tutto il vettore, e `Moment.step` e `keep` li mettono in fila uno dentro l'altro (6,3 milioni di chiamate a `graph.extract`). Correzione proposta, non provata: tenere il vettore diviso nei pezzi di chi lo scrive.

**Il messaggio di `age64` è falso:** `check.py` (`compared`, costante `DEEP`) trasforma ogni `RecursionError` in "a calculation too deep... thousands of steps, each one made from the one before". Il `RecursionError` l'ho visto lanciando il traduttore da solo; nel giudice con 240 s finisce prima il tempo. Nel circuito non c'è niente di profondo: ogni bit dipende da pochi segnali. La fila la fa il traduttore.

## 5. MEDIO: fermata falsa sulle colonne di una tabella
`logic [3:0][2:0][2:0] m; for (genvar b=0;b<3;b++) always @(posedge clk) if (we[b]) m[i][b] <= d[b*3+:3];`
`stop | t.m: written by more than one process on the same edge (the order is not defined)`. Con `always_comb` (`a7.sv`): `t.m: bits 3 to 5 are driven by 2 processes`.
**Perché è falso:** la colonna `b` sta nei bit `9*i + 3*b` fino a `+2`. Per qualunque `i` due colonne diverse non si toccano mai. Con righe larghe una potenza di due (`a5.sv`, `a6.sv`) la stessa forma passa. Con `always_ff` si può discutere se lo standard la ammetta (l'indice è variabile), con `always` semplice (`c07b.sv`) è permessa.
**Codice:** `front/execute.py:579-588`, `steady()`, conosce solo i multipli di una potenza di due: per `mul` risponde "non so niente".
**Come si corregge:** dare a `steady()` anche "multiplo di N più un resto", oppure scrivere la forma in sezione 3 e cambiare il messaggio.

## 6. MEDIO: `{>>{...}}` fra array e vettore
`logic [7:0] m [4]; assign {>>{m}} = x;` dà `stop | line 1: array made by a CVTPACKEDTOARRAY`. Nell'altro verso, `{>>{p}}` con `p` array, dà `CVTARRAYTOPACKED is not supported`. È codice legale (IEEE 1800, 11.4.14). La sezione 3 non lo nomina.
**Come si corregge:** è solo un cambio di ordine dei bit; oppure va aggiunto alla sezione 3.

## Cosa ho verificato / cosa NON ho verificato
**Verificato**
- Circa 1.750 circuiti con un esito: 600 di espressioni con costanti che si scoprono tardi (575 uguali, 24 fermate, 1 senza riferimento), circa 500 di espressioni larghe (2 `unwarned`, rilievo 2), circa 580 da forme di chip veri, circa 80 scritti a mano. In più ci sono i moduli pubblici, vedi sotto. I totali con "circa" vengono da corse interrotte. Nessuno con esito `different` e nessuna rottura del traduttore, a parte il `RecursionError` di `age64`.
- Le forme dei miei generatori: FIFO, arbitri, banchi di registri, macchine a stati, clock fermati, passaggi fra clock, interfacce, struct, enum, funzioni, task, moduli ricorsivi, e gruppi di 2-4 di questi pezzi uniti fra loro.
- Codice pubblico: 31 moduli di verilog-axis (29 uguali, 2 parziali), circa 44 di common_cells più una parte di altri 200 con parametri a caso. Questi moduli potrebbero essere anche dentro ChiBench. Non ho aperto nessun file di ChiBench.
- Gli errori che Verilator ha corretto dopo la 5.054, presi dalla sua storia pubblica e riscritti come circuiti: è la strada che ha trovato 1, 2 e 3. Su altre forme della stessa lista il traduttore aveva già la sua NOTE o la sua fermata (`n01`, `n02`, `n03`, `n08`, `m03`, `m06`).
- Documenti: righe dei file di `front/`, 73 generatori, 4.757 casi noti. I numeri tornano.

**Osservazione, non un rilievo:** `(s ** p) + 16'd0` con `s` di 4 bit col segno (`findings/n/m01.sv`) per lo standard è un conto senza segno. Verilator 5.054 lo sbaglia (corretto dopo, commit `2137daa`). Il traduttore dà gli stessi valori di tutte le versioni provate, quindi non è un valore diverso da Verilator.

**Un dubbio non provato:** in `check.py`, `without()`, se il modello del cliente non finisce mai basta una NOTE qualsiasi per avere "two answers", perché lì non si usa `net.explained`. Non ho trovato un circuito che lo dimostri, quindi non lo conto.

**NON verificato**
- L'elenco intero dei casi noti e le corse lunghe del progetto, come chiesto.
- Chip interi.
- Le correzioni proposte per 2, 3, 5, 6 e per la seconda causa di 4. Quelle provate (1 e la prima causa di 4) le ho provate solo sui circuiti di questo rapporto, non sulle prove del progetto.
- Le correzioni di Verilator successive alla 5.054 non le ho provate tutte.
- Alcune corse sono state interrotte: una da un disco pieno per qualche minuto, altre le ho fermate io. I circuiti di quelle corse sono contati solo se avevano già un esito.

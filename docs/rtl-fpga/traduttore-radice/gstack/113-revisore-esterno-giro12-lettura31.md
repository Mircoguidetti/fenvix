> **Trentunesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b0da4982`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 214-225).

NON PULITO: 0 CRITICO, 4 ALTO, 3 MEDIO, 4 BASSO (0 AVVISO)

Lettura 31, lettore B (avversario). Tre rilievi sono nel **traduttore** (T1 ALTO, T2 e T3 MEDI), trovati con circuiti veri, senza errori messi da me. J1-J3 (ALTI) e J4 (MEDIO) sono nel **giudice** (`bench.py`): non prova mai certi casi comunissimi, quindi un traduttore sbagliato passa con "0 differenze".
Per provare i J ho messo io un errore nel traduttore (`tools/mut.py` lo mette mentre gira, poi chiama il giudizio intero, `check.judge`, con `FRONT_PLAIN=all`). Non ho un errore vero del traduttore che il giudice di oggi si perde.

| N | Voto | Cosa | Dove | Circuiti |
| --- | --- | --- | --- | --- |
| T1 | ALTO | Un filo con un **valore iniziale nella dichiarazione** collegato all'**uscita** di un'istanza (`logic busy_n = 1'b1; gen u(.busy_n);`): il Verilator di un cliente (normale, `-O0`, `-O3`) parte da 1, noi da 0, **senza avviso** | `tree.py`, `started`: guarda solo le porte `INPUT` | `findings/i/a1 a2 a4 a8 a9` |
| T2 | MEDIO | **Fermata falsa nata con l'ultima correzione**: un vettore con un valore iniziale di cui un'istanza (o un `assign`) guida solo una parte: `logic [31:0] status = '0; flg f(.f(status[3:0]));`. Il messaggio è anche sbagliato ("a function that never gives its result"). Con `base/` si traduce, "0 differenze" | `netlist.py`, `start`, riga di `joined` | `findings/w/d14 d8 d9 d1 d6 d7` |
| T3 | MEDIO | Porta con predefinito: l'avviso c'è, ma non vale per un registro che parte da quel valore con un `initial z = g0`. Due risposte, il giudice dice "senza avviso" | l'avviso vale per la variabile collegata, non per chi la legge in un `initial` | `findings/i/c1 c4` |
| J1 | ALTO | Due condizioni su pezzi diversi dello **stesso** ingresso o registro (`insn[6:0]==7'h33` e `insn[31:25]==7'h01`): il giudice ne cerca una alla volta, quasi mai insieme. Con il MUL che dà sempre 0, o con lo XOR che fa OR, un decoder RISC-V passa con "0 differenze, 100% of the bits moved" | `bench.py`, `chosen_value`: `r.choice(aims)` prende un solo scopo | `findings/j/dec`, `socx` |
| J2 | ALTO | Confronti con una **somma di due cose che cambiano** (`wa == base + len`, `adr + len > top`), 32 bit: l'uguaglianza non esce mai. Tutte le somme scambiate con sottrazioni, o `>` con `>=`: "0 differenze" | `bench.py`, `aim`: `add`, `sub`, `xor` si seguono solo se un lato è costante | `findings/j/ring`, `lim` |
| J3 | ALTO | Istruzioni (o altri dati) lette da una **memoria interna**: il giudice non sa che valori mettere nelle parole. Un piccolo processore dove SUB fa ADD, o MUL dà 0: "0 differenze" | `bench.py`, `aim` si ferma su `memr`; nello stato a caso `ref.aims.get(net.state_ids.get(...))` per una memoria è sempre `None` | `findings/j/soc` |
| J4 | MEDIO | La correzione della trentesima ("i numeri da provare non vengono più solo dalla nostra traduzione") è chiusa a metà: vale solo se il numero è largo quanto **tutto** l'ingresso. `paddr[31:12] == 20'h40021` perso dal traduttore: "0 differenze" con `hit` sempre 0 e il registro mai scritto | `bench.py`, `written_numbers` | `findings/j/page` |
| B1 | BASSO | Avviso falso "may be read past the end of a vector" su un indice protetto: `if (j < 6) b = f[j]; else b = 0;`, `j < 6 ? f[j] : 0`, `if (j < 6 && f[j])`, `case (j) 5,6,7: ...; default: f[j]`. La causa 188 li dà per tolti: vale solo per l'`if` senza `else` | `execute.py`, `select`: dentro `?:` la strada non dice che la condizione è vera | `findings/u/w1`...`w5` (`w6` giusto), `v1`...`v5` |
| B2 | BASSO | Avviso falso "past the end of a field..., or of an element" su `foreach(y[n]) y[n] = g[s][n]` con 3 o 5 posti (con 8 è giusto, con `for` è giusto) | `standard.py`, `fields` | `findings/n/x1`, `findings/u/v8` |
| B3 | BASSO | Tempo che cresce con il quadrato, nato con l'ultima correzione: un latch (o un `case` completo senza `default`) con un conto lungo di un bit. 2.048 passi: da 2,6 s a 27,3 s | `netlist.py`, `reached`, ramo nuovo `and`/`or`: `g.support(b)` rifatto da capo per ogni nodo | `findings/t/lt2048` |
| B4 | BASSO | Un controllo che nessuno raggiunge: residuo di un CRC (`n == 32'hDEBB20E3`, con `n` fatto dal registro e dal byte). Tutto quello che succede "se il CRC è giusto" non viene mai provato, e l'esito non lo dice | `bench.py`; manca fra i "limiti dichiarati del banco" | `findings/j/frame` |

Tutti i comandi: `source /tmp/rev_g31_b/env.sh`. Il giudice di oggi è in `front_o/` (copia non toccata), quello corretto da me in `front/`. `D=/tmp/rev_g31_b`.

## T1 (ALTO): il valore iniziale di un filo che un'istanza guida

`a2.sv`, un segnale attivo basso a cui qualcuno ha dato un valore dove è dichiarato:

    module gen(input clk, input rst, input v, output logic busy_n); always_ff @(posedge clk) if (rst) busy_n <= 1; else if (v) busy_n <= ~busy_n; endmodule
    module a2(..., output logic [3:0] n, output rdy); logic busy_n = 1'b1; gen u(.clk, .rst, .v, .busy_n); assign rdy = busy_n;
      always_ff @(posedge clk) if (rst) n <= 0; else if (!busy_n) n <= n + 1; endmodule

    FRONT_PLAIN=all python3 -I $FR/../front_o/check.py $D/findings/i/a2.sv a2 - clk=2
    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output rdy: ours 0x0, Verilator 0x1 / DIFFERENZA tick 1: output n: ours 0x1, Verilator 0x0 (50 in all)

`tools/models.sh FILE TOP` (ingressi a 0, tre colpi di clock, uscite `[n rdy]`): normale, `-O0`, `-O3`: `[0 1] [0 1] [0 1]`; con `--public-flat-rw`: `[0 0] [1 0] [2 0]`. **Noi diamo il secondo**, cioè un valore che nessun cliente vede.
- Per lo standard una variabile guidata da una porta non può avere anche un valore iniziale (Icarus rifiuta il file); Verilator lo accetta senza dire niente. Non c'è un valore giusto, quindi serve l'avviso. Con `= '0` non cambia niente.
- C'è anche con un latch (`a4`), con un modulo in mezzo (`a8`) e con un registro che ha il reset sincrono (`a9`). Se l'uscita ha un valore suo dentro (`a5`, `a6`) tutti danno quello.
- È lo specchio delle cause 181, 184, 194 e 201 di `CONSEGNA.md` (predefinito di un **ingresso**). C'era già prima dell'ultima correzione (`base/` fa lo stesso).
- Trovato da un generatore nuovo, `tools/gen_ini.py`: 14 "senza avviso" su 217. Senza valori sui fili esterni e senza `initial` che li leggono (`gen_ini2.py`): 0 su 83.
- **Correzione:** in `started` tenere anche i valori iniziali che nell'albero del cliente finiscono su una variabile dichiarata altrove, qualunque sia la direzione della porta, e confrontarli con quello da cui partiamo noi.

## T2 (MEDIO): fermata falsa nuova

    FRONT_PLAIN=all python3 -I $FR/../front_o/check.py $D/findings/w/d14.sv d14 - clk=2
    FERMATO: d14.status: a function that never gives its result: Verilator leaves there whatever was in memory
    (lo stesso con base/)  0 differenze (1 registers, 0 memories, 5 operations, 22% of the bits moved)

La correzione 201/212 toglie il valore iniziale di **tutta** la variabile appena un `cont_assign` ne scrive un pezzo; i bit che nessuno guida restano senza valore. Se tutti i bit sono guidati (`d13`) va bene. Una parola di stato con i bit liberi a 0 è codice comune, e la sezione 3 del piano non la elenca.
Correzione: togliere il valore solo nei bit che un `cont_assign` scrive.

## T3 (MEDIO): l'avviso non arriva a chi legge in un `initial`

`c1.sv`: `logic [3:0] g0 = 4'h9; sub u(.a(g0), ...); initial z = g0;` con `input [3:0] a = 4'hf` in `sub`. Uscite `[y z]`: normale, `-O0`, `-O3` danno `z = f`, con le variabili pubbliche 9 (e noi 9, che è giusto per lo standard).
Giudice: `DUE RISPOSTE SENZA AVVISO: ... output z: ours 0x9, Verilator 0xf`. L'avviso esce e spiega la causa, ma parla solo della "variabile collegata". Voto MEDIO come il caso uguale del rapporto `gstack/111` (M1).

## J1 (ALTO): due condizioni sullo stesso ingresso

`dec.sv` è l'aritmetica di un RISC-V come la scrivono tutti: `if (insn[6:0]==7'b0110011) case ({insn[31:25],insn[14:12]}) ...`.

    FR=$FR/../front_o python3 $D/tools/mut.py mul_zero $D/findings/j/dec.sv
    mul_zero dec.sv | same | 0 differenze (2 registers, 0 memories, 37 operations, 100% of the bits moved)
    FR=$FR/../front_o python3 $D/tools/mut.py xor_or $D/findings/j/dec.sv
    xor_or dec.sv | same | 0 differenze (2 registers, 0 memories, 36 operations, 100% of the bits moved)

- Il valore giusto è `a * b` e `a ^ b` (lo dà Verilator in ogni versione, e il traduttore senza l'errore).
- Perché: `tools/reach.py` conta le istruzioni che il giudice prova davvero in tutta la prova (1.050 tick): XOR 0 volte, OR 0 volte, MUL 3 volte (la stessa, e con `a = 0`, quindi il risultato è 0 lo stesso).
- `chosen_value` sceglie **uno** degli scopi (`mask, bits = r.choice(aims)`): o i 7 bit dell'opcode, o i 10 di funct7 e funct3. Gli altri restano a caso (1 su 128, o 1 su 1.024).
- Vale anche per un ingresso di un processore intero (`socx.sv`: SUB che fa ADD, MUL a 0: "same").
- **Correzione provata:** prendere da 1 a 5 scopi le cui maschere non si toccano (`findings/bench_migliorato.diff`). Le sei operazioni escono allora 18-38 volte e i due errori si vedono ("different"). `socx` resta "same": lì serve di più (scopi diversi per `case` dentro `case`, o più tick).

## J2 (ALTO): `a == b + c`

`ring.sv`: `if (wv && wa == base + len) begin wrap<=1; laps<=laps+1; last<=wa; end`. `lim.sv`: `if (adr + len > top) ...`.

    mut.py add_sub ring.sv | same | 0 differenze (3 registers, 0 memories, 14 operations, 98% of the bits moved)
    mut.py gt_ge   lim.sv  | same | 0 differenze (2 registers, 0 memories, 12 operations, 100% of the bits moved)

- `reach.py`: `wa == base + len` è vero in 0 tick su 1.050; `top == adr + len` in 0 su 1.050.
- È lo stesso tipo dei rilievi F1 e F2 del rapporto `gstack/110` (limiti e indirizzi), chiuso solo quando un lato è una costante. La fine di un buffer, un arrivo a `base + size`, un limite di 4 KB si scrivono così.
- `mutants.py 14 1850300000 0/1 1 ring.sv ring`: "add for sub | seen 0 | not seen 0 | **nothing to see 3**", "xor for or ... nothing to see 2". Quindi anche il conto "98% visti" non li conta fra i non visti: usa gli stessi numeri del giudice.
- **Correzione provata:** con due lati che cambiano, sceglierne uno a caso e ricavare l'altro. L'uguaglianza esce 26 e 23 volte, i due errori diventano "different".

## J3 (ALTO): quello che sta in una memoria

`soc.sv`: 64 istruzioni in `im`, caricate da una porta, un registro `pc`, 32 registri.

    mut.py sub_add  soc.sv | same | 0 differenze (3 registers, 2 memories, 92 operations, 72% of the bits moved)
    mut.py mul_zero soc.sv | same | 0 differenze (3 registers, 2 memories, 91 operations, 72% of the bits moved)

- Il giudice riempie le parole con numeri a caso: un'istruzione intera (17 bit fissi) non esce mai. È la forma di ogni processore con il programma dentro.
- **Correzione provata:** trattare la memoria come una foglia in `aim` e usare i suoi scopi nello stato a caso (insieme alla correzione di J1): i due errori diventano "different" e i bit che si muovono passano dal 72% al 100%.

## J4 (MEDIO): il confronto perso su un pezzo

`page.sv`: `wire sel = psel && paddr[31:12] == 20'h40021;`. Errore messo: un `==` con un numero oltre 1.000 diventa sempre falso.

    mut.py lost page.sv | same | 0 differenze (2 registers, 0 memories, 9 operations, 98% of the bits moved)

- `ctrl` non viene mai scritto e `hit` è sempre 0, e il giudice non se ne accorge. `written_numbers` mette 20'h40021 solo in ingressi larghi 20 bit; `paddr` ne ha 32. `CONSEGNA.md`, voce 213 (b), lo dà per chiuso.
- Voto MEDIO come F4 del rapporto `gstack/110`, che è la stessa causa.
- **Correzione provata:** leggere dall'albero anche dove cominciano i pezzi (`SEL` con quella larghezza) e mettere lì il numero: diventa "different".

## B1, B2 (BASSO): avvisi falsi su codice comune

`tools/notes.py $FR FILE` (solo la traduzione). `w1.sv`: `always_comb if(j<6) b = f[j]; else b=0;` con `f` di 6 bit: `NOTE line 1: bits that may be read past the end of a vector`. `w6.sv` (`b=0; if(j<6) b=f[j];`): nessun avviso, ed è lo stesso circuito.
Verilator fa di `if/else` un `?:`, e lì l'indice non viene più confrontato con la strada. Correzione: leggere i due lati di `COND` con la strada unita alla condizione (come per `IF`).
`v8.sv`: `foreach(y[n]) y[n] = g[s][n]` con `g` di 4 x 5: avviso falso. L'ultima correzione l'ha tolto solo con 8 posti (`x6`, `x9`: prima c'era, ora no).

## B3 (BASSO): tempo

`tools/lt.sh`, solo traduzione, un latch con `for (i<N) if (a[i]) f = f & b[i] | ~b[N-1-i];`:

| N | 256 | 512 | 1.024 | 2.048 |
| --- | --- | --- | --- | --- |
| prima (`base/`) | 0,6 s | 1,1 s | 1,3 s | 2,6 s |
| oggi | 0,9 s | 2,4 s | 7,7 s | 27,3 s |

Un `case` completo con tre cicli di 2.048: da 1,5 a 11 s. Arbitri e decoder normali: nessun peggioramento. Correzione: calcolare una volta sola, per ogni nodo, se dipende da `own` (un `memo` come quello di `touches`).

## B4 (BASSO): il CRC giusto

`frame.sv`: con tutte le somme scambiate con sottrazioni, "same": il contatore dei frame buoni non parte mai. Qui la forma è difficile da invertire; va almeno scritto fra i limiti del banco. Se il confronto è sul registro (`c == RESIDUO`) il giudice ci arriva.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 151 circuiti scritti a mano in `findings/`: FIFO, FIFO a due clock, arbitri, UART, SPI, I2C, APB con interfacce e package, timer, cache, TLB, BTB, DMA, due piccoli processori, divisore, Booth, SHA-256, AES, FIR, ordinamento, coda di istruzioni con CAM, crossbar, latch, porte di clock, reset doppi. A parte T1, T2 e T3, nessun valore sbagliato e nessun avviso mancante.
- A caso, con cinque generatori nuovi miei: 943 giudicati, 609 uguali, 43 due risposte con avviso, 248 fermati (157 di `gen_ini`, che legge apposta le porte in un `initial`; quasi tutti gli altri di `gen_lat`, latch riletti), 29 rifiutati da Verilator, 14 senza avviso (T1 e T3).
- `gen_mix2.py` (sistema con moduli, decoder su pezzi di registro, CAM, finestre di indirizzi, uno o due clock): 192 su 192 uguali a Verilator **e a Icarus**.
- Con il giudice migliorato (J1-J4) ho rifatto quasi tutto questo e 75 circuiti di `n_cpu`, `m_fsm`, `za_p`: nessun errore vero nuovo, quindi i buchi del giudice qui non nascondevano niente.
- Avvisi e fermate prima e dopo l'ultima correzione su 133 circuiti a caso: nessuna differenza (T2 è uscito solo a mano).
- `tools/stuck.py`: ogni confronto di una ventina di circuiti bloccato a 0 e a 1, per vedere quali il giudice non prova mai. Da qui vengono J1, J2 e B4.

**NON verificato**
- J1-J4 usano un errore messo da me: non so se le corse già fatte con il giudice di oggi hanno lasciato passare qualcosa di vero. Andrebbero rifatte almeno sui processori e sulle periferiche di bus.
- La correzione del giudice (`findings/bench_migliorato.diff`) è una prova, non un codice finito: su `socx` non basta, e non ho misurato quanto costa in tempo sulle corse grandi.
- Dei 14 "senza avviso" ne ho ridotti a mano due tipi (T1 da `i41`, T3 da `i88`); gli altri hanno lo stesso aspetto ma non li ho ridotti uno per uno.
- Quattro circuiti di `gen_lat` o scritti a mano sono diversi da Icarus solo al tick 0 (`always @*` con costanti, reset attivo all'inizio): sono fra le differenze già scritte nel piano ("start"). Uno (`a1` in `findings/k`) è `foreach` su `[5:0]`, dove Icarus va al contrario: già noto.
- Non ho guardato: i documenti oltre alle sezioni 3, 4 e 5 del piano, le liste di GitHub, i 12.204 di `gen_moments`, `standard_check.py` e le tabelle.

**File:** circuiti in `findings/`, programmi in `tools/`. Nella mia copia `front/bench.py` è quello migliorato; `front_o/` è il codice da rivedere, non toccato.

> **Trentesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `61b55a21`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 201-213).

NON PULITO — 0 CRITICO, 3 ALTO, 3 MEDIO, 2 BASSO, 0 AVVISO

Lettura 30, lettore B (avversario). I tre ALTI sono tutti nel **giudice** (`bench.py`, `check.py`), non nel traduttore: con circuiti veri il traduttore non ha dato nessun valore sbagliato.
Le prove sul giudice usano un errore **messo da me** nel traduttore (in una copia): il giudice doveva vederlo e non lo vede.

| N | Voto | Cosa | Dove | Circuiti |
|---|---|---|---|---|
| F1 | ALTO | Il giudice non prova mai il limite di `a < K` e `a <= K` (K costante grande): un traduttore che scambia `<` con `<=` passa con "0 differenze" | `bench.py`, `aimed`: guarda `eq ne ult ule slt sle` e non `ugt uge sgt sge` | `findings/j/k1 k2 k5 k7` |
| F2 | ALTO | Il giudice non entra mai in un blocco scelto con `(adr & MASK) == BASE`, `adr - BASE < SIZE`, `a + 4 == K`, `(a ^ K) == 0`: un traduttore che scambia **tutte** le somme con le sottrazioni passa con "0 differenze" su una periferica di bus | `bench.py`, `aim`: non torna indietro da `and or xor add sub` con una costante | `findings/j/per` (controprova `per2`), `h1 h2 h4 h5 h9` |
| F3 | ALTO | **Nato con l'ultimo diff.** Un errore nostro in un registro che è un'uscita viene scusato ("due risposte") solo perché a monte c'è un registro con l'avviso "only with public variables". Prima (`1d814f26`) diceva DIFFERENZA | `check.py`, `hidden` | `findings/j/e1` (controprova `e2`) |
| F4 | MEDIO | I valori da provare si leggono solo dalla **nostra** traduzione: se il traduttore perde un confronto, il giudice perde anche il numero che lo farebbe vedere | `bench.py`, `aimed(fnx)` | `findings/j/j1 j2` |
| F5 | MEDIO | Codificatore a priorità di 32 bit: si provano 15 risultati su 33 (12 su 65 con 64 bit, 15 su 513 con 512). Un errore al posto 20 non si vede | `bench.py`, `random_value`: mancano valori con un bit solo o con gli zeri in basso | `findings/j/pe32 pe64 pe512` |
| F6 | BASSO | Avviso falso "bits that may be written/read past the end of a field..." su `m[c][7:4]`, `m[c][7]`, `m[i][11:10]`: codice comunissimo | `standard.py`, `fields`: la posizione `3'h4` letta con il segno vale -4 | `findings/b/w1`...`w9`, `n1`, `n4` |
| F7 | MEDIO | **Fermata falsa** su un `case` completo con le voci scritte `0: 1: 2: 3:` (senza misura e senza `default`), se il valore poi si usa in un `if` o in `?:`, o si riscrive. È l'ALU di un manuale | `netlist.py`, `find_latches` e `check_again` | `findings/q/t1`, `findings/s/b1 a8 g1 g3 f1 f2` |
| F8 | BASSO | Stesso `case`, un bit solo e un ramo costante: diventa un latch con registri in più. I valori sono giusti, il circuito costa di più; e un avviso falso "writes in part and then reads as a whole" | `netlist.py`, `reached` | `findings/s/e1 d1 g2 i1`, `a1 a5` |

## F1 (ALTO): il limite di `<` e `<=` non viene mai provato

Il piano (sezione 4) dice: "metà delle volte con i valori che il circuito cerca (`bench.aimed`: i numeri con cui fa un confronto...)". Non è vero per metà dei confronti.
Verilator scrive la costante a sinistra: `d < K` diventa `K > d`, cioè `ugt`; `d <= K` diventa `K >= d`, `uge`. `aimed` non ha queste due operazioni, né `sgt` e `sge`.

- **Errore messo:** in una copia, `execute.py` riga 14, `COMPARE`: ogni confronto con il limite sbagliato (`GT`->`uge`, `GTE`->`ugt`, `LT`->`ule`, `LTE`->`ult`, e gli stessi con il segno).
- **Comando:** `FRONT_PLAIN=all python3 -I check.py findings/j/kN.sv t - clk=2`

| Circuito | Condizione | Giudice di oggi | Con le 4 operazioni aggiunte |
|---|---|---|---|
| k1 | `d < 32'h12345678` | **0 differenze** | DIFFERENZA (216) |
| k2 | `d <= 32'h12345678` | **0 differenze** | DIFFERENZA (217) |
| k3 | `d > ...` | DIFFERENZA (215) | DIFFERENZA |
| k4 | `d >= ...` | DIFFERENZA (217) | DIFFERENZA |
| k5 | `d < ...` con il segno | **0 differenze** | DIFFERENZA (215) |
| k6 | `d >= ...` con il segno | DIFFERENZA (217) | DIFFERENZA |
| k7 | contatore, `c < 20'd500000` | **0 differenze** | DIFFERENZA |

- `mutants.py`, che dovrebbe trovarlo, lo nasconde: su k1 scrive `ugt for uge | seen 0 | ... | nothing to see 4`. Prova 1.000 stati a caso, non tocca mai il limite, e conclude che i due circuiti sono uguali. Quindi il criterio "almeno 95%" non lo conta.
- **Correzione:** le quattro operazioni in `aimed`, e per i confronti d'ordine anche K-1 e K+1 (serve per h1). In `mutants.everything` usare gli stessi `aims`.

## F2 (ALTO): dietro `(adr & MASK) == BASE` il giudice non guarda

`per.sv` è una periferica normale: `wire sel = (adr & MASK) == BASE;` con 4 registri scritti e letti solo se `sel`.

- **Errore messo:** `execute.py` riga 13, `"ADD": "sub", "SUB": "add"`: tutte le somme e le sottrazioni scambiate.

        per.sv  | 0 differenze (6 registers, 0 memories, 65 operations, 80% of the bits moved)
        per2.sv | DIFFERENZA tick 10: register t.st: ours 0x0, Verilator 0x2 / DIFFERENZA tick 64: register t.rd ...

  `per2.sv` è lo stesso file con `adr[31:12] == BASE[31:12]`: lì `aimed` sa tornare indietro.
- **Quante volte la condizione è vera** su 600 confronti (`tools/hits.py`): `(ad & MASK) == BASE` 0; `ad - BASE < 32'h1000` 0; `ad + 4 == K` 0; `(ad ^ K) == 0` 0; `~|(ad ^ K)` 0. Invece `ad[31:12] == K` 322 e `ad >= A && ad < B` 322.
- "80% of the bits moved" non fa capire che il blocco è rimasto spento: i registri si muovono perché lo stato è messo a caso.
- **Correzione provata in una copia:** in `aim`, se un operando è costante, tornare indietro da `and` (solo i bit della maschera), `or`, `xor`, `add`, `sub`. Dopo: h2, h4, h5, h9 vere 322 volte su 600, `per.sv` con l'errore dà DIFFERENZA, senza errore resta uguale con il 100% dei bit mossi. h1 vuole anche K-1 (F1).
- Con il giudice migliorato ho rifatto i miei circuiti e alcuni generatori: nessun errore vero del traduttore ne è uscito (numeri in fondo).

## F3 (ALTO): `hidden` scusa un errore nostro in un'uscita (nato con l'ultimo diff)

`check.py`, dentro `compared`:

    hidden = lambda n: any(models == {PUBLIC} and re.sub(...) in net.affected(vs) for _, vs, models in net.remarks())
    if again and all(n in alone or hidden(n) for n in left) and not undefined:
        ... if {...output...} <= wrong and all(seen(n) or hidden(n) for n in left) and not outputs_only([], None): again = []

Il commento dice "no output shows it", ma nessuno lo controlla: `net.affected(vs)` è **tutto quello che sta a valle** della variabile dell'avviso, uscite comprese. Basta che la differenza esca solo da uno stato a caso (`outputs_only` non ne usa).
In più i modelli `-O0` e `-fno-dfg`, messi negli stessi stati, avevano già detto che il valore sbagliato è il nostro.

- **Circuito `e1.sv`:** `r9` è un registro di 128 bit scritto a pezzi (avviso "only with public variables"). `z` è un'**uscita**: `if (cnt == 24'h123456) z <= r9[7:0] - x[7:0];`.
- **Errore messo:** `"SUB": "add"` in `execute.py`.

| Giudice, stesso errore | e1 (con `r9` scritto a pezzi) | e2 (con `r9 <= x`) |
|---|---|---|
| HEAD | **VERILATOR HA DUE RISPOSTE** (`tick 3: register t.z: ours 0xcb, Verilator 0x29 (103 in all...`) | DIFFERENZA (103) |
| `1d814f26` | DIFFERENZA (103) | DIFFERENZA (103) |

- `two answers` non sta fra gli esiti falliti (`FAILED`): una corsa intera resta verde.
- **Correzione provata in una copia:** `hidden(n)` solo se `n` è fra le variabili dell'avviso (`vs`), non a valle, e se nessuna uscita dipende da `n`. Con questa e1 torna DIFFERENZA (103). Non ho rifatto i casi noti per cui `hidden` era nato.

## F4 (MEDIO): i valori da provare vengono solo dalla nostra traduzione

- **Errore messo:** `graph.op`: un confronto `==` con una costante di 20 bit o più diventa sempre falso (il traduttore perde un ramo).
- `j1.sv` (`if (d == 32'h12345678) q <= a; else q <= q + 1;`): **0 differenze**, 2 operazioni al posto di 5. `j2.sv` (parola di sincronismo in un registro a scorrimento): **0 differenze**.
- È l'errore più pericoloso (un ramo buttato perché "mai vero"), e proprio lì il numero sparisce dal netlist e quindi dagli `aims`.
- Voto MEDIO e non ALTO: serve un errore del traduttore che non ho trovato, e una prova a caso ha sempre un limite. Però il limite non è scritto fra i "limiti dichiarati del banco".
- **Correzione:** aggiungere agli `aims` le costanti dell'albero di Verilator (nodi `CONST` accanto a `EQ`, `NEQ`, `LT`, `GT`..., voci dei `case`).

## F5 (MEDIO): codificatori a priorità provati a metà

- `pe32.sv`: `y = 32; for (i = 31; i >= 0; i = i - 1) if (r[i]) y = i;`. Valori di `y` usciti in tutta la prova: 15 su 33. Con 64 bit 12 su 65, con 512 bit 15 su 513.
- **Errore messo:** la costante 20 scritta come 21 (`graph.const`). Esito: **0 differenze**.
- **Correzione:** in `random_value`, ogni tanto un bit solo acceso, o i bit bassi (o alti) azzerati fino a un posto a caso.

## F6 (BASSO): avviso falso sulla metà alta di un elemento

`module t(input clk, input [1:0] c, input [3:0] k, output logic [3:0][7:0] m); always_ff @(posedge clk) m[c][7:4] <= k; endmodule`

        NOTE bits that may be written past the end of a field of a struct, or of an element of a vector with more than one dimension (...): for the standard nothing is written, for Verilator and here the bits next to it are

Falso: `[7:4]` è una costante dentro un elemento di 8 bit. Stesso avviso in lettura (`k = m[c][7:4]`), con `m[i][7]` e con `m[i][11:10]` in un `for`. C'è anche in `1d814f26`.
- **Causa:** in `standard.fields`, `span(w, x["lsbp"][0])` legge `3'h4` con il segno: -4. `unsure`, nello stesso file, ha già la regola giusta ("a number there has no sign, whatever its type says"): qui non è stata messa. Succede quando la posizione ha il bit più alto acceso, cioè nella metà alta dell'elemento.
- **Correzione:** la stessa riga di `unsure` in `fields` (due posti: `lsbp` di `x` e di `f`).

## F7 (MEDIO): fermata falsa su un `case` completo senza misura nelle voci

    module t(input clk, input [1:0] op, input [15:0] a, b, output reg [15:0] y); reg [15:0] r;
     always_comb begin
      case (op) 0: r = a + b; 1: r = a - b; 2: r = a & b; 3: r = a | b; endcase
      if (r[15]) y = 16'h7fff; else y = r;
     end
    endmodule

    t1.sv FERMATO: line 2: a latch that is read and then written again in the same process (t.y depends on how many times it runs)

- Il messaggio è falso: `op` ha 2 bit, tutte le strade scrivono `r`, e `y` non viene mai letto.
- Le stesse righe con `2'd0: ... 2'd3:` passano (`v1`, `t2`, `g4`), con `default:` passano (`t4`), con `r = 0;` prima passano (`t3`).
- **Si fermano anche:** la stessa cosa in una `function` chiamata da un `assign` (`s/b1`); `{c, y} = t; if (c) y = 8'hff;` (`s/a8`); `if (t > 200) t = 200;` (`s/g3`); `if (inv) y = ~y;` dopo il `case` (`s/g1`, `s/f2`: "a loop of logic without a register").
- In un processo con clock (`s/a9`) passa.
- **Non è nella sezione 3 del piano.** La riga più vicina parla di "una variabile che su una strada **non è ancora stata scritta**": qui quella strada non esiste. Il commento di `find_latches` dice proprio che in questo caso "the old value is not needed".
- C'è già in `1d814f26`: non è nato con l'ultimo diff.
- **Causa.** Con le voci di 32 bit Verilator lascia nell'albero la strada "nessuna voce". `find_latches` dimostra che è impossibile e toglie il valore vecchio, ma solo dalla variabile stessa (`r`): in `y`, che è già stata fatta con `r`, il valore vecchio resta, e `r` resta in `runner.halfway`. Poi `check_again` non riesce a dimostrarlo su `y`, che dipende da 34 bit.
- **Correzione (non provata fino in fondo):** fare la dimostrazione quando la variabile viene letta dopo il `case` (`execute.py`, dove si riempie `halfway`), non alla fine. Un tentativo di farla alla fine, dentro `check_again`, non basta: il conto guarda troppi bit.

## F8 (BASSO): lo stesso `case`, con un bit, diventa un latch

    always @(*) case (st) IDLE: busy = go; RUN: busy = 1; WAITS: busy = 1; DONE: busy = 0; endcase     // localparam IDLE = 0, RUN = 1 ...

- `s/g2.sv`: 3 registri al posto di 1 (`latches {'t.busy'}`, più un registro per `go`). `s/d1.sv` (il confronto dei salti di un RISC-V, `2,3: tk = 0;`): 4 registri in un circuito che non ne ha. `s/i1.sv` (abilitazione di un clock): 6 al posto di 1. I valori sono tutti giusti.
- **Causa.** Con un bit `c ? x : 0` diventa `c & x`, e `reached` non sa che `c` decide: perde la condizione.
- **Correzione provata in una copia** (`findings/latch_un_bit.diff`, 4 righe in `reached`): e1 e d1 0 registri, g2 e i1 1 registro, tutti "0 differenze". Prima di tenerla va passata su tutti i casi noti.
- Nello stesso codice esce un avviso falso, "a vector or an array that a process writes in part and then reads as a whole..." (`s/a1`, ALU con il bit di zero; `s/a5`, macchina a stati): ogni strada scrive tutta la variabile.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (sempre con `FRONT_PLAIN=all`, quindi anche contro `-O0`):
- Circa 300 circuiti scritti a mano o in piccole serie: FIFO (anche fra due clock, e quella di Cummings con il confronto asincrono), arbitri, CRC da 8 a 64 bit, scrambler, banchi di registri, ponti APB, Wishbone e AXI-stream, macchine a stati, porte di clock, clock divisi e scelti, JTAG, I2C, SPI, UART, cache, ROB, AES, SHA, virgola mobile, un RISC-V, interfacce, struct, union, `generate` che richiama sé stesso. Nessun valore sbagliato, nessun guasto.
- Tempi: 30 circuiti grandi (tabelle di 4.096 voci, AES intero, 144 celle, 400 stadi, CRC di 1.024 bit): il peggiore 24 s, quasi tutti di g++ e di Verilator. Nessun problema.
- `gen.py`, un generatore mio di moduli interi (funzioni, `case`, cicli, memorie, struct, clock divisi e con porta, due clock, due copie): 321 circuiti, 0 diversi, 0 senza avviso, 1 fermata (`x / x`, scritta nel piano).
- `tmut.py`, un modo nuovo: i miei circuiti veri con da 1 a 3 parole cambiate a caso (`<=` con `=`, fronti, nomi, segni, `default`, `else`): 242 confrontati (25 fermati, 234 rifiutati da Verilator), 0 diversi, 0 senza avviso, giudicati con il giudice migliorato. Tre lenti (300, 135 e 51 s): sono cicli che non finiscono mai (`i = i + 0`), scritti nel piano.
- Il giudice migliorato (F1 + F2 + F5, `findings/bench_migliorato.diff`) su 66 miei circuiti e su 235 dei generatori `hb hc hd m_old m_fsm n_cpu i_guard`: nessun errore vero del traduttore, quindi i buchi del giudice non nascondevano niente in questi.
- Icarus su circa 160 circuiti a caso e un centinaio dei miei (quelli che sa leggere): 3 differenze guardate a mano, nessuna è un errore nostro (2 corse nello stesso istante, `x28` e `irqcap`; 1 errore di Icarus su `$unsigned($signed(r7) >>> n)`, rifatto a mano).

**Non verificato:**
- Le correzioni di F1, F2, F3, F5, F8 sui casi noti e sulle corse lunghe: le ho provate solo sui circuiti scritti qui.
- F1-F5 usano un errore messo da me. Non ho un errore vero del traduttore che il giudice di oggi si perde.
- Quanti dei numeri già scritti nei documenti (corse a caso, `mutants.py` 95%, ChiBench) cambiano con il giudice corretto: vanno rifatti.
- Circuiti con più di due clock, `$readmemh` (fermata scritta nel piano), DPI, classi.
- Non ho letto riga per riga `standard.py` e `cxx.py`.

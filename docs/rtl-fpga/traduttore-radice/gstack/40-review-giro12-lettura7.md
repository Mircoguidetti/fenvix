> **Settima lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `db469845`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. C1: un argomento `ref` di una funzione che resta funzione ora ferma. A1, A2, A3, A4, A5, M1, B1 e B2 corretti. M2: la prima forma (colonne) ora passa, la seconda resta una fermata scritta nella sezione 3 del piano. M3: scritto nella sezione 3. La correzione deve ancora passare da revisori nuovi (ottava lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass7/reviewer_a/` (il nome della cartella è diventato l'inizio del nome del file), i generatori in `casi/round12/generators/`.

NON PULITO: 1 CRITICO, 5 ALTO, 3 MEDIO, 2 BASSO

# Lettura A, giro 12, settima lettura (skill gstack `review`, "full review" con `--all-specialists`)

Codice letto: `db469845` (`front/` è di `de6f81ae`). Base del diff `4e21426c`, parte più nuova `30076969..HEAD`. Il codice sotto esame non è stato cambiato: ho aggiunto solo quattro generatori miei e i loro nomi in `fuzz.py`.
Le correzioni sono provate in una copia (`front_fix/`); le differenze sono in `findings/correzioni_provate.diff`.

| N. | Voto | Cosa succede | Nato con l'ultimo diff? | Prova (`findings/`) |
| --- | --- | --- | --- | --- |
| C1 | **CRITICO** | Un argomento `ref` (o `const ref`) di una funzione che resta funzione è trattato come una copia. Se la stessa variabile si tocca anche con un altro nome, il valore è sbagliato in silenzio: diverso da tutte e sei le versioni di Verilator e dallo standard | c'era già; l'ultimo diff lo allarga (`ref.sv` prima si fermava, ora passa sbagliato) | `ref/` |
| A1 | **ALTO** | Tre avvisi (registro riletto in un ciclo, riletto in una funzione ricorsiva, registro largo che si rimescola) saltano gli array. Ma un array piccolo usato a posti fissi Verilator lo spezza in variabili normali: il Verilator di un cliente dà un altro valore e nessuno lo dice. Lo stesso circuito con due registri normali ha l'avviso | c'era già per i cicli; l'avviso nuovo sulle funzioni è nato con il buco | `b/` `largo/` |
| A2 | **ALTO** | Funzione che cambia un segnale dentro `'{...}`: la fermata nuova (`apart`) guarda solo i nomi scritti lì. Non vede (a) un filo fatto di quel segnale, (b) una scrittura fatta da una funzione ricorsiva | **sì**, corretto a metà | `ordine/` |
| A3 | **ALTO** | Tabella con un processo per riga: 128 x 128 bit, da 64 s a **234 s** di sola traduzione | **sì** (3,7 volte) | `tempo/` |
| A4 | **ALTO** (al limite, solo `-O0`) | Un valore a 32 bit fatto di confronti o di elementi di array, portato a più di 32 bit: con `-O0` Verilator riempie di uno i bit alti. Nessun avviso | no | `cast/` |
| A5 | **ALTO** (al limite, solo `-O0`) | Task ricorsivo con un `output`: con `-O0` tutte le chiamate usano la stessa variabile di passaggio e il valore cambia. Nessun avviso | **sì** (prima si fermava) | `uscita/` |
| M1 | MEDIO | Il giudice ora dice "senza riferimento" (esito non rosso) quando è solo il Verilator di un cliente a non finire mai; prima diceva "lento" (rosso) | **sì** | `fine/` |
| M2 | MEDIO | Fermate false su tabelle in un vettore solo, in logica: un blocco per ogni colonna, e una riga riletta dal suo stesso blocco | corretto a metà | `col/` |
| M3 | MEDIO | Due latch in fila dentro lo stesso vettore o array: `a loop of logic without a register` | no | `m/n1` `n2` `n3` |
| B1 | BASSO | Un ingresso passato come `const ref` a una funzione ricorsiva conta come "scritto": fermata falsa | no | `seeds/vd_995300002` |
| B2 | BASSO | `check.py` lanciato a mano su un modello che non finisce muore senza stampare niente | **sì** | `fine/e3` |

Comando per tutte, da `front/`: `python3 -I check.py FILE t - clk=2` (per A4 e A5 con `FRONT_PLAIN=all`).
Le tabelle "versioni" sono fatte con `tools/vers.py`: 150 tick con gli stessi ingressi a caso, un `main` in C++ mio, nessun codice del progetto. Il numero è quanti tick hanno uscite diverse dal circuito riscritto a mano senza la forma difficile.

## C1 (CRITICO): `ref` trattato come una copia

```verilog
module t(input clk, input [7:0] a, output logic [7:0] y, z);                          // ref/ref_due.sv
 logic [7:0] v;
 task automatic f(input int k, ref logic [7:0] p, ref logic [7:0] q); if (k == 0) return; p = p + 8'd3; q = q ^ 8'h55; f(k-1, q, p); endtask
 always_ff @(posedge clk) begin v = a; f(3, v, v); y <= v; end
 assign z = v;
endmodule
```
```
| DIFFERENZA tick 0: register t.v: ours 0x7e, Verilator 0xc5 / DIFFERENZA tick 0: register t.y: ours 0x7e, Verilator 0xc5 (900 in all)
```

| Circuito | normale | `-O0` | `-O3` | `--public-flat-rw` | pubblico, `-fno-life-post` | `-fno-life-post` | Noi |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ref_due` (due `ref` alla stessa variabile, con clock) | 0 | 0 | 0 | 0 | 0 | 0 | diverso |
| `ref_comb` (lo stesso in `always_comb`) | 0 | 0 | 0 | 0 | 0 | 0 | diverso |
| `ref` (il task tocca `tot` e il suo `ref x`, che è `tot`) | 0 | 0 | 0 | 0 | 0 | 0 | diverso |

Sbagliano anche `const_ref` (funzione che cambia `g` e poi legge il suo `const ref x`, che è `g`) e `ref_indice` (`ref m[k]`, con `k` che cambia dentro: noi scriviamo nel posto nuovo invece che in quello della chiamata).

**Perché ha ragione Verilator.** IEEE 1800, 13.5.2: con `ref` non si copia niente, l'argomento e la variabile sono la stessa cosa e ogni scrittura si vede subito. Il circuito riscritto a mano (`ref_giusto`, `ref_due_giusto`) dà gli stessi valori di tutte le versioni.
**Nessun avviso sul punto.** `ref_comb` ha solo l'avviso sui salti, che parla d'altro.
**Riga:** `execute.py`, `call()`: `REF` e `CONSTREF` si copiano all'entrata come `INOUT` e si riscrivono alla fine. Serve una funzione che resta funzione (ricorsiva, o `no_inline_task`).
**L'ultimo diff:** con `30076969` `ref.sv` si fermava ("functions inside functions without a constant end"); la riga nuova di `statement`, `IF`, che riconosce la fine della ricorsione, ora lo fa passare con il valore sbagliato.
**Correzione provata:** il nome del parametro diventa un altro nome della variabile (`frame[...] = self.variable(a)`), senza copie; `ref` a un pezzo o a un elemento ferma. Tutti i circuiti di `ref/` passano con 0 differenze, `ref_indice` si ferma.

## A1 (ALTO): gli avvisi su `<=` saltano gli array

```verilog
module t(input clk, input [7:0] d, input [3:0] n, output logic [7:0] y);              // b/ciclo_len.sv
 logic [7:0] st [2];
 always_ff @(posedge clk) begin
  logic [7:0] c;
  c = d;
  for (int i = 0; i < n; i++) begin c = c + (st[1] ^ st[0]); if (d[i&7]) st[1] <= c; end
  st[0] <= d; y <= c;
 end
endmodule
```
```
ciclo_len.sv          DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0x7d, Verilator 0xdc (224 in all)
ciclo_len_vettori.sv  VERILATOR HA DUE RISPOSTE: ... NOTE a register written with <= and read again in a loop ...: t.st1     (lo stesso con st0 e st1)
```

| Circuito | normale | `-O0` | `-O3` | `--public-flat-rw` | pubblico, `-fno-life-post` | `-fno-life-post` |
| --- | --- | --- | --- | --- | --- | --- |
| `ciclo_len` | 131 | 0 | 131 | 0 | 0 | 0 |
| `ric_array` (funzione ricorsiva che legge `sh[1]`, `sh[2]`, `sh[3]`) | 104 | 0 | 104 | 0 | 0 | 0 |

Il valore nostro è quello giusto (con `<=` si legge il valore di prima, e `-O0` lo conferma): per questo non è critico. Anche `largo/largo_array.sv`, `for (int i=0;i<72;i++) r[1][i] <= s ? d[i] : r[1][71-i] ^ d[i];`, è "senza avviso", mentre con `r` vettore l'avviso c'è.
**Quanto spesso:** il mio generatore `va` (array piccoli a posti fissi) dà 6 "senza avviso" su 360. Tutti e 6 hanno questa causa: con la correzione hanno l'avviso.
**Causa.** Il codice pensa che `life-post` non tocchi gli array. È vero per gli array veri; ma se gli indici sono costanti Verilator fa una variabile per ogni elemento (nel C++ si legge `sh__BRA__1__KET__` e `__Vdly__t__DOT__sh__BRA__1__KET__`), e lì il passo lavora.
- `execute.py`, `assign()`: solo il ramo `VARREF` riempie `turning`, quello `ARRAYSEL` no; in `array()` manca la lettura;
- `netlist.py`, `remarks()`: `kept` ha `and not self.shape(w).dims`, `wide` ha `not self.shape(v).dims`.
**Correzione provata:** `turning` anche per gli array, e `kept` per tutti tranne le memorie. `ciclo_len`, `ric_array`, `ciclo_array` e i 6 semi a caso hanno l'avviso. `wide` non l'ho cambiato (la nota sui cicli copre `largo_array`).

## A2 (ALTO): funzione con effetti dentro `'{...}`, corretto a metà

```verilog
 logic [7:0] m [2]; logic [7:0] g; wire [7:0] w = g ^ 8'h0f;                                       // ordine/filo_e_funzione.sv
 function automatic logic [7:0] f(input [7:0] x); g = g + x; return x ^ 8'h55; endfunction
 always_ff @(posedge clk) m <= '{b, w + f(a)};                    // DUE RISPOSTE SENZA AVVISO: tick 1: y1: ours 0x37, Verilator 0x9a (255 in all)
```
```verilog
 function automatic logic [7:0] f(input int n, input [7:0] x); if (n == 0) return x ^ 8'h55; g = g + x; return f(n-1, x); endfunction   // ordine/funzione_ricorsiva.sv
 always_ff @(posedge clk) begin g = a; m <= '{b, (g ^ 8'h0f) + f(2, b)}; end                       // DIFFERENZA tick 0: t.m[1]: ours 0x73, Verilator 0x2b (372 in all)
```

| Circuito (g++ `-O2`) | normale | `-O0` | `-O3` | `--public-flat-rw` | pubblico, `-fno-life-post` | `-fno-life-post` |
| --- | --- | --- | --- | --- | --- | --- |
| `filo_e_funzione` | 150 | 0 | 150 | 0 | 0 | 150 |
| `funzione_ricorsiva` | 148 | 148 | 148 | 148 | 148 | 148 |

Il secondo è diverso da **tutte** le versioni. Non lo chiamo critico perché lo standard lascia libero l'ordine fra gli operandi, quindi il nostro valore è permesso. Ma è la stessa forma per cui il traduttore dice di fermarsi (`registro_e_funzione.sv` si ferma), e qui tace.
**Causa.** `execute.py`, `apart()`: `made` viene da `walk(n)`, che non entra nelle funzioni chiamate (`CCALL`); e confronta solo i nomi, senza passare dai fili. `behind()` non ferma, perché il processo scrive e legge `g` anche da sé.
**Correzione provata:** `made` entra nelle funzioni chiamate; e il confronto attraverso i fili dà un avviso in `remarks()` con `seen_through`. Il primo ha l'avviso, il secondo si ferma, gli altri 14 circuiti con funzioni dentro `'{...}` non cambiano.

## A3 (ALTO): minuti su una tabella normale

```verilog
 logic [127:0][127:0] dep;                                                              // tempo/mat128.sv: matrice di dipendenze, un processo per riga
 for (genvar g=0; g<128; g++) always_ff @(posedge clk) for (int i=0; i<128; i++) if (rst) dep[g][i] <= 1'b0; else if (we && b[i]) dep[g][i] <= a[g];
```

| `tools/tempo.py`, solo la traduzione | `30076969` | oggi | con la correzione provata |
| --- | --- | --- | --- |
| 64 x 64 | 7,0 s | 14,5 s | 5,5 s |
| 128 x 128 | 63,8 s | **234,3 s** | 69,5 s |

I tempi sono presi con altri due lettori sulla macchina, uno dopo l'altro. Verilator ci mette meno di 1 s.
**Causa.** `netlist.py`, `lanes()`, il controllo nuovo sulle colonne (`strides`): per ogni coppia di processi confronta ogni bit scritto da uno con ogni bit scritto dall'altro. Nel profilo di 64 x 64 sono 16,5 milioni di chiamate a `far`.
**Correzione provata:** unire prima le posizioni fisse che si toccano (`joined`, che c'è già). Resta il tempo di prima (circa 64 s), che viene quasi tutto da `graph.extract`: anche quello è più di un minuto.

## A4 (ALTO, al limite): 32 bit portati a 64, solo `-O0`

```verilog
module t(input clk, input [7:0] a, b, output logic [63:0] y);                          // cast/c2.sv
 assign y = {32'(a), 32'(-32'(a < b))};
endmodule
```
```
FRONT_PLAIN=all: DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 2: output y: ours 0x10ffffffff, Verilator 0xffffffffffffffff (120 in all)
```
Versioni: normale 0, `-O0` **72**, `-O3` 0, pubblico 0, pubblico con `-fno-life-post` 0, `-fno-life-post` 0. Succede anche con `64'(32'(h[i] * h[j]))` (`z1`, elementi di 16 bit) e `{31'd0, s, ~32'(b[i])}` (`z6`).
**Perché il nostro è giusto:** i 32 bit alti sono `a`, la metà bassa non può cambiarli. Nel C++ di `-O0` il valore è un `int` negativo e allargandosi porta con sé gli uno.
**Perché al limite:** solo `-O0` sbaglia, e la prova di serie (`FRONT_PLAIN=1`) non lo confronta. Ma il codice scrive già un avviso per i casi fratelli (`is_int`: confronto e spostamento), e questo manca.
**Quanto spesso:** 11 "senza avviso" su 40 con il mio generatore `vb`, che è pieno apposta di questa forma; con `FRONT_PLAIN=1` 0 su 190.
**Correzione provata:** `strange(...)` in `EXTEND` e in `CONCAT` quando la parte bassa è di 32 bit ed è `is_int`. Gli 11 diventano "due risposte" con l'avviso.

## A5 (ALTO, al limite): `output` di un task ricorsivo, solo `-O0`

```verilog
module t(input clk, input [7:0] a, output logic [7:0] y);                              // uscita/uscita.sv
  task automatic f(input logic [1:0] n, input logic [7:0] x, output logic [7:0] p);
    logic [7:0] q;
    p = x + 8'(n);
    if (n != 0) begin f(n - 2'd1, x ^ 8'h5a, q); p = p + (q ^ 8'h33); end
  endtask
  always_ff @(posedge clk) begin logic [7:0] w; f(3, a, w); y <= w; end
endmodule
```
```
FRONT_PLAIN=all: DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0x79, Verilator 0xf0 (296 in all)
FRONT_PLAIN=1:   | 0 differenze
```
Versioni, 300 tick, contro il circuito riscritto senza ricorsione (`uscita_giusta.sv`): normale 0, `-O0` **300**, `-O3` 0, pubblico 0, pubblico con `-fno-life-post` 0, `-fno-life-post` 0. Lo stesso con due uscite (`uscita_due`) e con 128 bit (`uscita_128`). Le funzioni che rendono un valore (`fib`, `somma`) vanno bene.
**Perché il nostro è giusto:** il task è `automatic`, quindi ogni chiamata ha le sue variabili. Nel C++ di `-O0` la variabile di passaggio dell'uscita (`this->__Vtask_f__p_0`) è una sola per tutte le chiamate: quella interna scrive sopra a quella esterna. Nelle altre versioni è locale.
**Nato con l'ultimo diff:** con `30076969` i due circuiti provati (`uscita`, `uscita_due`) si fermavano; ora passano senza avviso.
**Perché al limite:** come A4, sbaglia solo `-O0`, che la prova di serie non confronta.
**Riga:** `execute.py`, `call()`. **Correzione provata:** un avviso (`strange`) quando un task con `output` o `inout` chiama sé stesso. I tre circuiti e il seme `vd` 995310132, da cui è partito tutto, diventano "due risposte" con l'avviso. Difetto della mia correzione: l'avviso esce anche per le funzioni che rendono un valore, dove non serve; va ristretto.

## M1 (MEDIO): il modello di un cliente che non finisce mai diventa "senza riferimento"

`fine/e3.sv`: `i = 0; while (i != {1'b0, r[3:0]}) begin i = i + 5'd1; r[3:0] <= r[3:0] + 4'd1; end`. Il riferimento finisce e dà i nostri valori (`FRONT_PLAIN=0`: 0 differenze). Il Verilator di un cliente scrive `r` subito, e il ciclo non finisce più.
```
con 30076969  slow          more than 240 s   (300 s)                        è in check.FAILED: la corsa diventa rossa
oggi       no reference  the model of Verilator never ends   (117 s)        non è in check.FAILED: la corsa resta verde
```
`fine/senza_nota.sv` è lo stesso con un array: lì non c'è nemmeno l'avviso (A1), e l'esito è ugualmente "senza riferimento". Quindi una differenza senza avviso passa.
**Causa:** `bench.py`, `run()`: il segnale ferma tutto il processo, qualunque sia il modello che gira; `check.once` non sa quale era.
**Correzione (non provata):** scrivere nel `pipe` quale modello sta girando; se non è il riferimento, l'esito è "due risposte" o "senza avviso".
Con un errore messo apposta nella nostra traduzione (`tools/spoil.py`) il giudice dice ancora "different": un valore nostro sbagliato, qui, non lo nasconde.

## M2 (MEDIO): fermate false su tabelle in logica

```verilog
 logic [3:0][3:0][7:0] m;                                                               // col/colonne_logica.sv: t.m: bits 8 to 15 are driven by 2 processes
 for (genvar b=0; b<4; b++) always_comb begin for (int r=0; r<4; r++) m[r][b] = 8'h00; if (we[b]) m[i][b] = d[b*8 +: 8]; end
```
```verilog
 logic [3:0][7:0] n;                                                                    // col/riga_letta.sv: "...then reads others, that another process writes"
 for (genvar g=0; g<4; g++) always_comb begin n[g] = d[g*8 +: 8]; if (n[g][7]) n[g][j] = we[g]; end
```
Nessun bit ha due scrittori, e nel secondo ogni blocco legge solo la sua riga: il messaggio dice una cosa falsa. La prima forma con un array (`colonne_array.sv`) passa, e con `always_ff` passa dall'ultimo diff. La sezione 3 non le elenca.
**Causa:** `strides` si usa solo in `lanes()`, non per i bit scritti dalla logica; `foreign()` taglia con `extract`, che non passa attraverso `and` e `or`.
**Correzione provata:** in logica segnare solo i bit della colonna; in `foreign()` usare `push`. Tutti e due passano con 0 differenze, ma restano dei registri in più (falsi latch), e in `riga_letta` un avviso di troppo. `d/r1` e `d/r2` (riga riletta a una posizione che cambia) si fermano ancora.

## M3 (MEDIO): latch in fila nello stesso vettore

`logic [1:0] lat; always_latch if (!clk) lat[0] = a; always_latch if (clk) lat[1] = lat[0];` (`m/n2.sv`; `n1` con un array): `t.lat: a loop of logic without a register`. È la coppia padrone e servo. Non c'è nessun giro. La sezione 3 parla solo di "una porta di clock scritta con il latch e il clock nello stesso vettore". Correzione non cercata: come minimo va scritto nel piano.

## B1 e B2 (BASSI)

- **B1.** `written()` conta come scritture i `ref` e i `const ref`, che nell'albero hanno accesso `RW`. Un ingresso `b` passato come `const ref` a una funzione ricorsiva dà `b: written both on a clock edge and by a combinational process`. Correzione non provata.
- **B2.** `check.py` da solo chiama `judge` senza processo a parte: il segnale nuovo lo uccide e non stampa niente.

## La skill, passo per passo

- **Base coverage:** nessun `fetch` (vietato uscire dalla cartella); base data nel compito.
- **Specialisti:** la skill installata ha solo `specialists/cross-cutting.md`. L'ho fatto io, dopo la lettura principale, senza altri agenti: quindi **non è un lettore indipendente**. Domande sul danno che non si annulla: tutte "no" (il codice scrive solo in cartelle temporanee, non manda niente fuori). Le altre domande hanno portato a A3 (grandezza massima) e M1 (guasto che non avvisa nessuno).
- **Voce esterna (Codex):** non lanciata.
- **Pre-Landing Review: 11 issues (6 critical, 5 informational)** nella scala della skill.
  - `[CRITICAL] (10/10) front/execute.py, call() - ref copiato invece che condiviso`
  - `[CRITICAL] (10/10) front/netlist.py, remarks() e front/execute.py, assign() - avvisi che saltano gli array`
  - `[CRITICAL] (10/10) front/execute.py, apart() - non guarda fili e funzioni chiamate`
  - `[CRITICAL] (10/10) front/netlist.py, lanes() - tempo che cresce con il quadrato dei bit per ogni coppia di processi`
  - `[CRITICAL] (9/10) front/execute.py, EXTEND e CONCAT - manca l'avviso`
  - `[CRITICAL] (9/10) front/execute.py, call() - output di un task ricorsivo, manca l'avviso`
  - `[INFORMATIONAL] (9/10) front/bench.py, run(); (10/10) front/netlist.py, foreign() e cuts(); (9/10) check_latch(); (9/10) written(); (9/10) front/check.py, main()`
- **Gate edits:** guardati a mano. `mutants.py` applica la soglia del 95% solo con una parte sola: sul totale la calcola `tot.py`, che però **la stampa e non fa fallire niente**. È dichiarato nella consegna, ma chi legge la corsa deve guardare quel numero. `known.tsv`: 7 esiti cambiati, 208 righe nuove.
- **Non fatti:** avvio e fine della skill, telemetria, `gstack-review-log`, `gstack-review-precision`, `gstack-gate-diff` (scrivono fuori dalla mia cartella), `fetch`, commenti su GitHub, domande a una persona, installazioni.

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- **151 circuiti scritti a mano** (cartelle di `findings/`, senza `seeds/`): array e `<=` nei cicli, funzioni ricorsive, `ref`, `output`, `'{...}` con funzioni, colonne e righe di tabelle, latch, `initial`, valori a 32 bit, cicli che non finiscono, tempi.
- **1.650 prove a caso con generatori miei** (`casi/round12/generators/va` `vb` `vc` `vd`), semi sopra 995.000.000:

| Generatore | Cosa fa | Codice, confronto | Circuiti | Esito |
| --- | --- | --- | --- | --- |
| `va` | array piccoli, cicli e `<=` | di oggi, tutte le versioni | 60 + 300 | 354 uguali, 6 senza avviso (A1) |
| `va` | idem | con le correzioni, tutte | 200 | 198 uguali, 2 due risposte con avviso |
| `vb` | valori a 32 bit allargati | di oggi, tutte | 40 | 28 uguali, 1 due risposte, 11 senza avviso (A4) |
| `vb` | idem | di oggi, prova di serie | 40 (gli stessi) + 150 | tutti uguali |
| `vc` | tabelle a colonne e a righe | di oggi | 60 + 500 | 375 uguali, 185 fermate, 0 diversi |
| `vd` | funzioni ricorsive con ogni tipo di argomento | con le correzioni | 80 | 16 uguali, 34 parziali, 30 fermate, 0 diversi |
| `vd` | idem | con le correzioni 1-6, tutte | 260 | 35 uguali, 87 parziali, 137 fermate, 1 senza avviso (A5) |

- Sei versioni di Verilator, con un `main` mio, per C1, A1, A2, A4 e A5. Per `ref_comb`, `ref` e `ref_due` sono 0 differenze dal circuito scritto a mano in tutte e sei.
- Le **208 righe nuove** di `known.tsv`, giudicate con le correzioni 1-6: 208 come previsto, 0 no.
- I documenti: 5.348 righe, 2.182 prove, 4.505 righe note, 64 generatori dei lettori, 23 circuiti di `run10`: i numeri tornano.
- Il giudice con un errore messo apposta (`spoil.py`): lo vede ancora.

**NON verificato:**
- le righe vecchie di `known.tsv` con le mie correzioni, e la 7 (A5) sulle 208 nuove: la lista intera era vietata qui, gira altrove;
- le correzioni di B1, B2, M1 e M3: non provate;
- i totali delle corse lunghe scritti nei documenti: letti, non rifatti;
- ChiBench (esame chiuso) e chip interi: non aperti;
- quanti circuiti veri usano `ref` o `output` in un task ricorsivo: non misurato. Sono forme rare; C1 resta critico perché il valore è sbagliato e nessuno lo dice;
- i tempi hanno il rumore di altri due lettori sulla stessa macchina.


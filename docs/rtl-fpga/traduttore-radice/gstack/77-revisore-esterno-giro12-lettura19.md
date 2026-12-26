> **Diciannovesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4d79c16`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass19/reviewer_b/`.

NON PULITO: 0 CRITICO, 2 ALTO, 5 MEDIO, 1 BASSO

# Lettore B (esterno), diciannovesima lettura del giro 12, commit b4d79c16

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | `$past`, `$rose`, `$fell`, `$changed`, `$sampled` di `a[i]` dentro un `for (int i ...)`: Verilator legge l'indice "campionato" (di solito 0) e usa lo stesso bit per tutti i giri. Un rivelatore di fronti per canale guarda sempre il canale 0. Noi uguali, **nessun avviso** | manca in `standard.py` (`shared` guarda solo i nomi uguali) | no |
| F2 | **ALTO** | `v.sum()` e `v.product()` di un array dati a qualcosa di piu' largo, o confrontati con un numero piu' largo: per lo standard il risultato ha la larghezza di un elemento, Verilator e noi teniamo il riporto. **Nessun avviso** | manca in `standard.py` | no |
| F3 | MEDIO | Elenco `'{1, 1, 0, 0}` per un vettore crescente dato come **parametro di un'istanza** (anche dentro una struct di configurazione) o con `defparam`: bit alla rovescia, nessun avviso | `standard.py`, `listed` | regola della diciottesima lettura chiusa a meta' |
| F4 | MEDIO | `{<<{a}}` dato a una porta, a un argomento di funzione o a un `localparam` piu' largo: Verilator lo mette a destra, lo standard a sinistra (e Verilator stesso con `assign`). Nessun avviso | manca in `standard.py` | no |
| F5 | MEDIO | L'azione di un `cover` (`cover property (...) n <= n + 1;`) sparisce: Verilator la fa solo con `--coverage-user`. Due risposte, nessun avviso, e la regola R6 del piano dice che la scrittura c'e' | manca in `standard.py`; `PIANO.md` R6 | no |
| F6 | MEDIO | Le forme con l'avviso, scritte con sole costanti, non hanno l'avviso: `localparam K = U + S ** 2` con `S` negativo; `if (K == 4'b1000)` di un generate con `K = 4'b1x00` | `standard.py` | no |
| F7 | MEDIO | Avviso **falso** "bits read past the end of a vector, at a position that never changes" su una tabella 32 x 32 scritta con due cicli, tutta dentro i limiti; vale come spiegazione "only with -O0" per 5 variabili, uscita compresa | `netlist.py:362` (`max(b, *(wide.get(...)))`) | **si'** |
| B1 | BASSO | Avvisi falsi che non scusano niente: `parameter string MODE = "zero"` da' "digits z"; `assert (c) x <= 1; else ...` da' "an assertion without an action"; `f(a) inside {[0:255]}` con `f` di 8 bit da' due avvisi | `standard.py`: `digits`, `ELSE`, `kind` | in parte |

Tutti i valori di F1-F6 sono uguali in ogni Verilator provato: `check.py` con `FRONT_PLAIN=all` dice "0 differenze" (variabili pubbliche, cliente, `-O0`). Per F1 e F2 anche con Verilator da solo, normale, `-O0`, `-O3`, `--public-flat-rw`.
Come leggere le prove: nei file ogni circuito ha un'uscita `y1` (la forma) e una `e1` (la stessa cosa scritta senza dubbi). `tools/pair.py FILE` le confronta sulla nostra netlist e stampa gli avvisi. "standard" e' il valore di `e1`.

## F1. ALTO: `$past(a[i])` in un ciclo - `findings/f7.sv`, `findings/q2.sv`

```
always_ff @(posedge clk) if (rst) y1 <= 0; else for (int i = 0; i < 8; i++) if ($rose(irq[i])) y1[i] <= 1; else if (ack[i]) y1[i] <= 0;
```
`FROM=3 python3 tools/pair.py findings/f7.sv`:
```
WRONG t_irq y1: ours 0x80 standard 0x0 tick 29 | no note
WRONG t_dly y1: ours 0x2020202 standard 0x2 tick 7 {'a': '0x80000000'} | no note      (y1[8*i +: 8] <= $past(m[i]))
WRONG t_chg y1: ours 0x1 standard 0x0 tick 8 | no note                               (conta i $changed(a[i]))
noted t_fe  y1: ours 0x7 standard 0x0 tick 8 | NOTES 1 values that depend on the order ...   (avviso che parla d'altro)
ok    t_nogen (lo stesso con `for (genvar i...)`: giusto)
```
Verilator da solo (`tmp/pp.sv`, `y[i] <= $past(a[i])`), uguale con normale, `-O0`, `-O3`, `--public-flat-rw`: `a=0011 y=1111 e=0001; a=0110 y=1111 e=0011; a=1100 y=0000 e=0110` (e = il valore di prima di `a`, y = quattro copie del bit 0).

Perche' lo standard e' diverso: IEEE 1800-2017 16.5.1, un valore passato di una variabile automatica dentro `$past` e simili e' il suo valore **corrente**; la `i` di `for (int i ...)` e' automatica (12.7.1). Quindi al giro 3 si guarda `a[3]` di prima. La clausola la cito a memoria: non avevo il testo qui. Conta anche che lo stesso circuito con `genvar` da' il valore atteso.
Causa: `V3Assert.cpp` (`visit(AstPast)`, `newSampledExpr`, `getDelayedAlways`) porta l'espressione in un altro processo, con la `i` di quel momento.
Correzione: un avviso se dentro `$past`, `$rose`, `$fell`, `$stable`, `$changed`, `$sampled` c'e' una variabile che il processo stesso scrive (nell'albero `width`, dove il ciclo c'e' ancora). Con `$sampled(a[i])` (`q2.sv`, `t_r4`) succede lo stesso.

## F2. ALTO: `v.sum()` - `findings/f1.sv`, `tmp/s.v`, `findings/m3.sv`

```
logic v [8]; always_comb begin for (int i = 0; i < 8; i++) v[i] = req[i]; n = v.sum(); end      // n di 4 bit: quante richieste
```
Standard 7.12.3: il metodo da' un valore del tipo dell'elemento (qui 1 bit: `n` vale 0 o 1); per averne di piu' si scrive `sum() with (int'(item))`, ed e' l'esempio dello standard. Verilator somma sulla larghezza di chi riceve.
`tmp/s.v`, quattro elementi di 4 bit che valgono 14, uguale con le quattro versioni: `p = w.sum()` -> 38, `{4'b0, w.sum()}` -> 08: Verilator non e' d'accordo nemmeno con se' stesso.
`python3 tools/pair.py findings/m3.sv`: `WRONG t_z4 y1: ours 0x1e standard 0xe | no note`, `WRONG t_z5 y3: ours 0x1 standard 0x0 | no note` (`v.sum() > 2` con elementi di 1 bit).
Trovato anche a caso: `tools/typed.py`, semi 1100001518 e 1100001521.
Causa: `V3Width.cpp`, `methodCallUnpack`, apre la somma in `AstAdd` che prendono la larghezza di fuori. Correzione: avviso su `sum` e `product` senza `with`, se nell'albero `width` le somme sono piu' larghe dell'elemento. `and`, `or`, `xor` sono giusti.

## F3. MEDIO: elenco dato come parametro - `findings/f2.sv`, `findings/d6.sv`

```
module kr #(parameter logic [0:3] C = 0)(...); o <= a & C;      kr #(.C('{1, 1, 0, 0})) k(clk, a, y1);
```
`pair.py findings/f2.sv`: `WRONG t_vec y1: ours 0x2 standard 0x0 | no note`, `WRONG t_cfg ...` (la stessa cosa in `#(.C('{w: 5, en: '{1, 1, 0, 0}, id: 3}))`). `d6.sv`: anche `'{0: 1'b1, default: 1'b0}` (t_o4), per posizione (t_o5), un array di vettori (t_o3), `defparam` (t_o8). Con lo stesso elenco in un `localparam` l'avviso c'e' (t_o2).
Causa: `listed` guarda gli assegnamenti e i valori delle `VAR`, non i `PIN` dei parametri ne' i `DEFPARAM`. L'ho messo MEDIO e non ALTO perche' ci vuole un vettore crescente. Correzione: seguire anche `paramsp` delle `CELL` e i `DEFPARAM`, con il tipo del parametro.

## F4. MEDIO: bit girati dati a una porta o a un argomento piu' largo - `findings/d8.sv`, `findings/f3.sv`

```
kid k(.clk, .i({<<{a}}), .o(y1));   always_ff @(posedge clk) y2 <= {<<{a}};      // a di 4 bit, i e y2 di 8
```
Con `a = 3`: `y1 = 00001100`, `y2 = 11000000`, `NOTE []`. Standard 11.4.14: se chi riceve e' piu' largo il flusso sta a sinistra e gli zeri a destra; una porta e un argomento sono un assegnamento (23.3.3, 13.5).
`pair.py findings/d8.sv`: WRONG senza avviso t_q1 (funzione), t_q5 (task), t_q10 e t_q11 (porte), t_q14 (elemento di un elenco). Anche `localparam logic [7:0] K = {<<{4'b0011}}` da' `0c` invece di `c0` (`f3.sv`, t_slp). Non conto t_q12 e t_q13 (dentro una conversione): li' lo standard si puo' leggere in due modi.
Correzione: avviso se uno `STREAML`/`STREAMR` sta sotto un `EXTEND` o un taglio in un `PIN`, in un argomento o nel valore di un parametro.

## F5. MEDIO: l'azione di un `cover` - `findings/f4.sv`, `tmp/cv.sv`

`cover property (@(posedge clk) a && b) y1 <= y1 + 1;` e `cover (b) y1 <= y1 + 1;`: `pair.py`: WRONG senza avviso t_cov1, t_cov2, t_cov3 (`ours 0x0 standard 0x1`). Lo standard (16.3, 16.14.3) fa l'istruzione ogni volta che riesce.
`tmp/cv.sv` con Verilator da solo: `y=0 e=9` normale, `--assert` e `-O0`; `y=9 e=9` con `--coverage-user`.
Un rilievo su questa forma c'era gia' (`gstack/16-...giro8.md`, punto 5), con la vecchia strada. `PIANO.md` R6 dice "se l'azione di un'asserzione scrive una variabile, la scrittura c'e'": per `cover` non e' vero. MEDIO perche' e' raro che un circuito vero conti cosi'.
Correzione: avviso per ogni `COVER` con un'istruzione che scrive una variabile, e una riga nel piano.

## F6. MEDIO: le stesse forme con sole costanti - `findings/f5.sv`

- `localparam logic signed [3:0] S = -3; localparam logic [7:0] U = 1; localparam logic [15:0] K = U + S ** 2;`: noi e Verilator 0x0a, standard 0xaa (1 + 13 * 13: in un conto senza segno S vale 13). Con variabili l'avviso c'e'.
- `localparam logic [3:0] K = 4'b1x00; if (K == 4'b1000) assign y1 = 1; else assign y1 = 0;`: noi 1, standard 0 (il confronto e' x).

`other_simulator.py` (Icarus 12) da' `DIFF` su tutti e due: `Icarus aa, ours a` e `Icarus 0, ours 1`. Causa: nell'albero `width` i parametri sono gia' numeri e il ramo di un `generate` e' gia' scelto. Correzione: guardare queste due forme nell'albero `cells`, come si fa per `listed`.

## F7. MEDIO, nato con l'ultima modifica: avviso falso, "only with -O0" - `findings/f6.sv`

```
always_ff @(posedge clk) if (en) for (int i = 0; i < 32; i++) for (int j = 0; j < 32; j++) g[i][j] <= g[i][j] ^ a[j];
```
`check.py f6.sv f6 - clk=2`: `0 differenze ... NOTE bits read past the end of a vector, at a position that never changes: ... with -O0 it reads what lies beyond: line 1`. Gli indici vanno da 0 a 31: niente e' oltre la fine, e `-O0` da' gli stessi valori. Con 24 x 24 l'avviso non esce. Il traduttore del commit 3ee90d10 sugli stessi file (`findings/s/n3.sv`, `n5.sv`) non lo da'. Esce anche su `findings/s/s2.sv` (moltiplicatore di matrici 16 x 16) e `s3.sv` (gioco della vita 32 x 32).
`tools/rem.py`: l'avviso porta 5 variabili, uscita compresa, con "only with -O0": una vera differenza di `-O0` su quelle sarebbe scusata da un motivo che non esiste. Non ho costruito un circuito dove questo nasconde davvero una differenza.
Causa probabile, letta nel codice: `wide` tiene per il posto di `i` la larghezza della riga (32 bit), e la riga 362 la somma alla posizione del **bit** (`31*32 + j + 32 > 1024`). Correzione: usare quella larghezza solo per la selezione a cui appartiene.

## B1. BASSO: avvisi falsi che non scusano niente

`findings/j1.sv` (t_zs), `findings/f4.sv` (t_asp2), `findings/p1.sv` (t_d23). Il testo fra virgolette passa per un numero con cifre z; `ELSE` non guarda se fra la parentesi e il `;` c'e' un'istruzione; `kind` non sa la larghezza di una funzione.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- `tools/typed.py`, un generatore nuovo con **i conti fatti da lui** (non da un simulatore): vettori e array impacchettati crescenti e decrescenti, struct, array, elenchi `'{...}`, `{<<n{}}` in lettura e scrittura, pezzi e indici variabili, metodi degli array, `foreach`, `inside`, conversioni, divisioni, potenze, vettori fino a 130 bit, ingressi fissati come costanti, e registri di ogni tipo con `<=` a pezzi. Circa 7.000 circuiti (900 dei quali con registri). Dove il valore era diverso senza avviso: F2, piu' un elenco su `v[0:3]` con indici per nome (seme 1100030056), dove lo standard non e' chiaro: non lo conto. Un altro era un errore del mio generatore, corretto.
- 150 di quei circuiti anche con il giudice (`FRONT_PLAIN=all`): 140 uguali, 10 fermate gia' scritte nel piano.
- Circa 400 circuiti a mano (`findings/`): FIFO fra due clock, porte di clock, JTAG, UART, interfacce, `bind`, package, classi con funzioni statiche, AES, SHA-256, crossbar, CAM, ordinamento, somma in virgola mobile, CRC, ECC, divisori, 24 clock in cascata, 48 interruzioni ognuna con il suo clock. Nessun valore diverso dal giudice; con Icarus, dove parte, solo le differenze scritte sopra e quelle spiegate dal piano (valori `x`, corse).
- Tempi: i circuiti in `findings/k` e `findings/s` si traducono in meno di 10 s con gli avvisi; 2.000 istanze di una piccola macchina a stati: 45 s oltre a Verilator, e il tempo cresce in proporzione (500, 1.000, 2.000).
- Giudice: 72 errori messi apposta con `mutants.py` su 6 dei miei circuiti: 69 visti, 1 che non cambia niente, 2 non visti. I 2 non visti sono lo stesso pezzo di `findings/h1.d/t_gfmux.sv` (il primo di quattro momenti dello stesso tick, `tools/gf2.py`): gli altri due pezzi provati si vedono, quindi credo che quel momento non capiti mai con stati veri. Non l'ho dimostrato e non lo conto come rilievo.

NON verificato:
- il testo dello standard: non l'avevo, le clausole sono a memoria;
- la corsa intera dei casi noti e le corse lunghe del progetto (girano altrove);
- `standard_check.py`, `scale.py`, `past_end.py`, `variants.py`: non li ho rilanciati;
- le 22 differenze senza avviso dei generatori del progetto contro Icarus (`tmp/icf.log`, righe DIFF): ne ho seguite 6 (`structure` 1101000002 e 1101000012, `order` 1101000019, `constants` 1101000015, `mix` 1101000051, `chain` 1101000050). Tre sono errori di Icarus, una e' un valore `x` all'inizio, due mi sembrano corse fra segnali che cambiano insieme. Le altre 16 non le ho seguite.

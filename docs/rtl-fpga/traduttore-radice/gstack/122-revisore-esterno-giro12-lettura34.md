> **Trentaquattresima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `44b76386`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 248-260).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO, 6 AVVISO

(Lettore B, trentaquattresima lettura. Cartella: `/tmp/rev_g34_b`. Nessun valore sbagliato del traduttore rispetto a Verilator, nessun guasto, nessuna doppia risposta senza avviso.)

| N. | Voto | Che cosa | Dove | Circuito |
| --- | --- | --- | --- | --- |
| G1 | ALTO | Il giudice dice "same ... all tried" quando due scelte una dentro l'altra sono messe nell'ordine sbagliato (chi vince se due condizioni sono vere insieme): unità di forwarding, banco di registri con 2 scritture, arbitro, interrupt | `solver.py`, `goals` | `o/fwd.sv`, `a/regfile.sv`, `o/irq.sv`, `a/arb.sv` |
| A1 | AVVISO | Avviso perso con l'ultima correzione: `v[s]` con `s` con segno, o `v[5'(a) + b]`, su un vettore `[0:15]` | `standard.py`, `within_turns` (2210) | `i/s015.sv`, `i/ss.sv`, `i/negs.sv`, `i/cast5.sv` |
| A2 | AVVISO | Indice con segno più stretto di quello che serve in un vettore o array che comincia sotto 0 (`c [-4:4]`, 3 bit): tutti i Verilator leggono un altro posto, nessun avviso. In scrittura l'avviso c'era e si è perso | `standard.py`, `within_turns` e lettura | `i/n_fir_coef.sv`, `i/w652rs.sv`, `i/x361sel.sv`, `i/w652.sv` |
| A3 | AVVISO | Indice fatto con un pezzo stretto con segno in un vettore che sale (`v[3'sd1 - $signed(c)]`, `[0:7]`) | `standard.py`, `turned_wide` | `i/h2.sv`, `i/h1.sv`, `i/h4.sv`, `i/w441.sv` |
| A4 | AVVISO | Pezzo scritto a cavallo dell'inizio di un vettore: `logic [8:1] v; v[u +: 2] <= d` con `u = 0` | `standard.py` / avviso "written past the end" | `i/p6.sv`, `i/p5.sv`, `i/p2.sv`, `i/x60_dn.sv` |
| A5 | AVVISO | `v[$signed(a[2:0])] <= d` su `[0:5][1:0]`: con una variabile con segno l'avviso c'è, con `$signed(pezzo)` no | `standard.py`, `signed_bits` / `fitting` | `i/r2.sv` |
| A6 | AVVISO | L'avviso `TURNED` (somma nell'indice) non guarda `+:`: `logic [1:16] v; v[(a + 4'd15) +: 2] <= d` | `standard.py`, `turned_wide` | `i/x280.sv` |
| B1 | BASSO | Avviso falso su codice comune: in un `generate`, `rq[j] = ~v[j]; g[j] = rq[j][p[j]];` | avviso "writes in part and then reads as a whole" | `tmp/i8.txt`, `s/xbar.sv` |
| B2 | BASSO | Tempo cresciuto con l'ultima correzione: catena di `else if` dove ogni ramo legge in parte fuori dal vettore: 200 rami 18,6 s (prima 2,3), 400 rami oltre 100 s (prima 14,2) | `standard.py`, `dropped` (1337) | `tmp/grow.txt`, `partelse*` |

I circuiti sono in `/tmp/rev_g34_b/findings/`, i programmi in `/tmp/rev_g34_b/tools/`.

## G1 (ALTO): l'ordine fra due condizioni vere insieme

Circuito (il forwarding di una CPU: vince lo stadio più vicino):

    module t(input logic clk, input logic [4:0] rs, input logic [2:0][4:0] rd, input logic [2:0] w, input logic [2:0][31:0] v, input logic [31:0] rf, output logic [31:0] o, output logic h);
     always_comb begin o = rf; for (int i=2;i>=0;i--) if (w[i] && rd[i] == rs && rs != 0) o = v[i]; h = w[0] && rd[0] == rs; end endmodule

Comando: `python3 -I tools/real.py findings/o/fwd.sv:t "mux32 order of two conditions at 21"`. Il programma fa sbagliare il traduttore **prima** del giudice (cambia il circuito appena esce da `netlist.translate`),
poi chiama `check.apart` intero, con tutti i modelli. Così anche i limiti da provare vengono dal circuito sbagliato, come succederebbe davvero.

    no mistake | same 0 differenze (... 23 operations, 100% of the bits moved, 38 limits all tried)
    mux32 order of two conditions at 21 | same 0 differenze (... 24 operations, 100% of the bits moved, 38 limits all tried)

Il valore è sbagliato davvero (`rs=5`, `rd[1]=rd[2]=5`, `w=110`, `v[1]=BBBBBBBB`, `v[2]=AAAAAAAA`): Verilator dà `bbbbbbbb`, il nostro circuito giusto `bbbbbbbb`, quello con lo sbaglio `aaaaaaaa` (`tools/value.py`, con `MISTAKE=`).

Quanto è largo (uno sbaglio alla volta, limiti presi dal circuito sbagliato: `REAL=1 tools/spoil.py FILE:t order`; "non visto" = il risolutore mostra uno stato dove cambia qualcosa, e il testo dice sempre "all tried"):

| Circuito | Visti | Non visti | Nota |
| --- | --- | --- | --- |
| `a/regfile.sv` (32 registri, 2 scritture, 3 letture) | 36 | 29 | due rifatti con `real.py`: "same, 524 limits all tried" |
| `o/irq.sv` (8 interrupt con priorità) | 13 | 8 | tre su cinque rifatti con `real.py` escono "same", due li vede il confronto intero |
| `o/fwd.sv` | 0 | 2 | uno esce "same", l'altro lo vede un tick solo |
| `a/arb.sv` (8 richieste con priorità) | 14 | 1 | esce "same, 107 limits all tried"; con 1.500 tick si vede |
| `o/dma.sv`, `minmax`, `mpu`, `lru`, `a/lifo`, `j/wbuf` | tutti | 0 | |

Perché: per ogni scelta `goals` chiede "questa condizione vale 1" e "vale 0", e sulla strada mette quelle prima di lei a 0. Non chiede mai che **due condizioni siano vere nello stesso momento con due valori diversi**, che è l'unico stato
dove si vede chi viene prima. Con due indirizzi di 5 bit che devono essere uguali tutti e due, a caso esce di rado.

Come si può correggere: per ogni `mux(c, x, mux(d, p, q))` (e per `mux(c, mux(d, p, q), y)`) aggiungere la domanda "`c` = 1, `d` = 1, `x` diverso da `p`, e il cambio si vede"; se resta senza risposta, contarla in NOT TRIED.
In `unseen.py`, `mutants.py` e `blind.py` aggiungere lo sbaglio "ordine scambiato". Lo stesso vale per due scritture della stessa memoria (provate su 1.024, 8.192 e 65.536 parole: lì lo sbaglio si vede).

**Quello che pensavo fosse un rilievo e non lo è.** Mettendo lo sbaglio dopo che i limiti sono già calcolati (come fanno `check.py` con `spoil`, `mutants.py` e `unseen.py`) il giudice non vede un `==` o un `|x` che non guarda un bit
(`j/zero.sv`, `a/crc.sv`, `a/uart.sv` e altri, tutti "all tried"), né `min / -1` a 16 bit. Rifatto con lo sbaglio messo nel codice del traduttore (`tools/m1.sh 13 ...`, sei circuiti) li vede tutti, perché il risolutore parte dal circuito sbagliato e il bit perso resta libero.
Vale anche al contrario: `a/divseq.sv` con `|b` perso, e `a/mulpipe.sv` con `s > MX` perso, escono "same, all tried" con `real.py`, ma se il confronto si perde dentro `graph.py` o `execute.py` (`tools/src.sh`) il giudice li vede.
Quindi le prove con gli errori messi apposta non misurano quello che succede davvero: converrebbe calcolare i limiti **dopo** lo sbaglio.

## A1 (AVVISO): `within_turns` toglie un avviso che serve

    module t(input logic clk, input logic signed [3:0] s, input logic d, output logic [15:0] y); logic [0:15] v = 0; always_ff @(posedge clk) v[s] <= d; assign y = v; endmodule

`s = -1`, `d = 1`: per lo standard l'indice è fuori e non si scrive niente (`y = 0`, così Icarus). Verilator normale, `-O0`, `-O3`, `--public-flat-rw`: `y = 1`. Noi uguale, **senza avviso**. Con il codice di `e4496ac3` l'avviso "an index with more bits than it needs" c'era.
Lo stesso con `v[s + s]`, `v[-s]`, `v[$signed(b)]`, `v[5'(a) + b]` (`a = b = 9`: 18 è fuori, Verilator scrive `v[2]`).
La riga nuova è `if k["type"] == "SUB" and ... whole_turns(y) and away == ones(own_width(...))`: non guarda se l'indice ha un segno, e prende la larghezza prima della conversione. Correzione: farla valere solo se l'indice non ha segno, e contare i bit di una conversione.

## A2 (AVVISO): array che cominciano sotto 0

`i/n_fir_coef.sv`: `logic signed [7:0] c [-4:4]`, con `c[k] = k`, e `assign y = c[j]` con `j` di 3 bit con segno. `j = -1`: lo standard e Icarus danno `ff`, tutti e quattro i Verilator e noi 0. `j = -4`: noi e Verilator 4 (il posto `c[4]`) invece di `fc`.
L'indice è **dentro** l'array: Verilator lo allarga senza il segno. Nessun avviso. Con 3 bit e `[-4:3]` il risultato è giusto. In scrittura (`i/w652.sv`, `i/x361sel.sv`) in `e4496ac3` un avviso c'era: lo toglie `within_turns`, che crede al segno.
Se si legge e si scrive solo con lo stesso indice lo sbaglio non si vede.

## A3 (AVVISO)

`i/h2.sv`: `logic [0:7] v; assign y = v[3'sd1 - $signed(c)];` con `c` di 2 bit. `c = 3` è -1, l'indice è 2, dentro. Verilator (quattro modi) legge `v[6]`: con `w = 32` dà 0 invece di 1. Con `[7:0]` è giusto; con `[8:1]` l'avviso c'è. Era così anche in `e4496ac3`.

## A4 (AVVISO)

`i/p6.sv`: `logic [8:1] v = 0; always @(posedge clk) v[u +: 2] <= d;` con `u = 0`, `d = 2`. Lo standard scrive il pezzo che sta dentro (`v[1] = 1`, così Icarus); i quattro Verilator e noi `y = 0`. Nessun avviso; con `[7:0]` e `v[u -: 2]` c'è.

## A5 e A6 (AVVISO)

- `i/r2.sv`: `a = 5` è l'indice -3, fuori: Verilator e noi scriviamo (`y = 3`), lo standard no.
- `i/x280.sv`: `a = 15`, `d = 3`: l'indice è 14 (4 bit), `v[14]` e `v[15]` diventano 1 (`y = 6`); Verilator e noi 0. Con un bit solo (`x280bit.sv`) l'avviso c'è.

## B1, B2 (BASSO)

- B1: `python3 -I tools/notes.py -c < tmp/i8.txt`: "row dyn", "row dyn 8" e "row loop dyn" escono "same" con tutti i modelli e hanno l'avviso; con l'indice fisso, o con un array normale, no. La riga letta è quella che lo stesso processo ha appena scritto tutta.
- B2: `grep "^partelse200 " tmp/grow.txt | python3 -I tools/tt.py`. `dropped` ora ripassa tutti gli `IF` per ogni lettura. La forma è rara; con letture tutte dentro, o con `if` non uno dentro l'altro, 400 rami prendono 1,5 - 2,6 s. Basta segnare una volta sola i nodi delle parti mai prese.

## Cosa ho verificato

- Circa 230 circuiti scritti a mano (molti di poche righe) (FIFO con due clock, arbitri, UART, SPI, AXI, APB con passaggio di clock, cache, CRC, AES, SHA, FIR, divisori, somma in virgola mobile, latch, clock spenti, divisi e scelti, reset asincroni, pacchetti, interfacce, classi, `struct`, array, funzioni, porte logiche): tutti uguali a Verilator
  (anche `-O0`), o con l'avviso, o fermati da Verilator stesso. Dove Icarus li legge, uguali o con l'avviso, salvo i casi in tabella e tre già noti (partenza da `x`, porta più larga).
- Circa 1.500 indici a caso in lettura e in scrittura contro Icarus (`tools/idx.py`): da qui vengono A1 - A6.
- Circuiti larghi a caso di `tools/gen_b.py`: 65 contro Icarus, nessuna differenza; contro Verilator con `-O0` la corsa è stata fermata dal tempo senza nessun esito d'errore (non so quanti ne ha finiti).
- Coppie di clock con periodi diversi e con i fronti insieme: 13 prove, nessuna differenza.
- Il giudice: circa 2.500 sbagli in circa 40 circuiti (confronti persi o al limite, scelte bloccate, bit persi, numeri sbagliati, valori iniziali, domini). Gli altri "non visti" chiedono stati che dai tick non escono (rifatti con 3 - 6 corse da 1.500 tick).
- Scuse del giudice: 90 sbagli in circuiti con due risposte: 75 "different", 7 "same" (tre circuiti rifatti con `unseen.py`: niente di non visto), 8 "two answers" con lo stesso numero di differenze di prima, cioè senza effetto visibile. Non ho rifatto a mano questi 8.
- Tempi: 25 circuiti grandi, traduzione e avvisi sotto i 3 s (salvo B2); il giudice al massimo 39 s.

## Cosa NON ho verificato

- Le corse lunghe del progetto, i casi noti interi, i file di ChiBench dal 4.000 in poi (mai aperti).
- Se nel codice di oggi c'è un punto che scambia davvero due condizioni: G1 riguarda il giudice, non un errore trovato nel traduttore. Ho provato a metterlo anche dentro `graph.py` (`tools/order.sh`), ma lì il circuito usciva uguale (lo scambio non restava), quindi la prova di G1 è quella con `real.py`.
- `witness.py` e `guarded.py` non li ho provati con sbagli messi apposta.
- Nella mia copia ho cambiato due righe: `other_simulator.py` (2 processi invece di 4) e `bench.py` (l'ordine dei nodi in `cone`, serve solo ai miei circuiti sbagliati). Le prove "no mistake" danno lo stesso esito.

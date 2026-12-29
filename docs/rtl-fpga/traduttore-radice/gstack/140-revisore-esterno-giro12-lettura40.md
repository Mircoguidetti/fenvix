> **Quarantesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `40fe3a20`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 320-326).

NON PULITO: CRITICO 0, ALTO 2, MEDIO 0, BASSO 1, AVVISO 0

# Quarantesima lettura, giro 12, lettore B (commit 40fe3a20)

**In una riga:** nessun valore sbagliato del traduttore in 59 circuiti scritti come nei chip AI e giudicati fino in fondo. Un ALTO è nel giudice (la correzione della lettura prima vale solo per le memorie fino a 64 parole), l'altro è un tempo (griglie con l'`if` dentro i cicli).

| N. | Voto | Cosa | Circuito | Dove |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Il giudice scusa ancora uno sbaglio nostro ("0 differenze", `same`) se finisce in una memoria di più di 64 parole | `findings/j/buf128.sv` (contro `buf64.sv`), `line128.sv` | `check.py:106` e `:169`, `proof.py`, fine di `tick` |
| A2 | ALTO | Minuti di traduzione per una griglia, o una tabella di registri, con `if (rst) ... else if (en)` scritto dentro i cicli | `findings/g/g3_128.sv`, `g3_96.sv` (contro `g6.sv`), `p/p9_64.sv` | `execute.py:773` (`joined`), `:40` (`Log.add`), `:54` (`named`) |
| B1 | BASSO | Un array di latch da 1 bit con più di 16.384 parole prima passava, ora si ferma, con un motivo che non c'entra | `findings/l/m1.sv`, `m2.sv` | `netlist.py:1284` |

Tutti i comandi partono dopo `source /tmp/rev_g40_b/env.sh`. T = `/tmp/rev_g40_b/tools`, F = `/tmp/rev_g40_b/findings`.

## A1 (ALTO). Uno sbaglio nostro in una memoria di più di 64 parole è ancora scusato

`F/j/buf128.sv`, un buffer di 128 byte:
```
logic [7:0] m [128];
always_ff @(posedge clk) begin if (we) m[wa] <= d[15:8]; q <= m[ra]; n <= n + d[7:0]; end     // d ha 24 bit
```
`T/put.py` cambia un numero solo nell'albero che legge il traduttore (posizione 8 letta come 24: un bit girato) e lascia giusto il C++ di Verilator. Poi lavora tutto il giudice (`check.apart`, come `misread.py`).
```
FRONT_PLAIN=all python3 $T/put.py $F/j/buf128.sv:buf128 "5'h8" "5'h18"
buf128 | SAME | 0 differenze (2 registers, 1 memories, 4 operations, ... proved 4 of 5, NOT PROVED buf128.m; 377 values that the C++ of Verilator does not define, or gets wrong (Runner.junk); NOTE line 4: bits that are read past the end of a vector)

FRONT_PLAIN=all python3 $T/put.py $F/j/buf64.sv:buf64 "5'h8" "5'h18"          (lo stesso con 64 parole)
buf64 | DIFFERENT | DIFFERENZA tick 0: register buf64.m[21]: ours 0x0, Verilator 0xbb / ... (521 in all)
```
- `d[15:8]` è tutto dentro il vettore: per lo standard e per ogni Verilator ha un valore solo. Il nostro è 0, sbagliato 377 volte, e l'esito è quello buono. Senza sbaglio: `same`, `proved for all the states`.
- Uguale con e senza `FRONT_PLAIN=all`. Succede anche con un bus da 100 bit e una finestra che si muove (`line128.sv`, `"7'h20"` -> `"7'h60"`: `SAME`, 353 valori scusati; `line64.sv`: `DIFFERENT`).
- **Causa:** la correzione della trentanovesima lettura (causa 311) guarda se il nome è in `Proof.wrong`. Per una memoria fino a 64 parole la dimostrazione usa i nomi parola per parola (`m[3]`), come il banco. Sopra le 64 usa un nome solo (`m`), e il banco cerca `m[3]`: non lo trova mai. La stessa ricerca è anche in `hidden` (`n not in wrong`); lì non ho costruito un circuito.
- `CONSEGNA.md`, causa 311, dice "in tutti e due i casi decide la dimostrazione ... è `different`": per le memorie grandi non è vero.
- **Limite, detto chiaro:** il testo dice `NOT PROVED buf128.m`, quindi `misread.py` lo stampa come `DECLARED`, non `EXCUSED`. Lo conto ALTO come il difetto uguale della lettura prima (A2 di `gstack/138`): circuito piccolo e normale, esito buono, e la colpa data al C++ di Verilator.
- **Correzione provata** in `check.py`: cercare anche il nome senza `[numero]`. Con questa `mem1.sv` (stesso difetto) dà `different` (384 differenze) e `mem4.sv`, giusto, resta `same`. Poi ho rimesso il file com'era. Non l'ho provata sui casi noti. Conviene aggiungere a `misread.py` circuiti con memorie sopra le 64 parole.

## A2 (ALTO). Minuti per una griglia con l'`if` dentro i cicli

`F/g/g3_128.sv`: griglia di 128 x 128 celle moltiplica-e-somma in un `always_ff` solo.
```
always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++)
  if (rst) begin s[i][j]<='0; h[i][j]<='0; v[i][j]<='0; end
  else if (en) begin h[i][j]<=...; v[i][j]<=...; s[i][j]<=s[i][j]+...*...; end
```
`F/g/g6.sv` è lo stesso circuito con l'`if` scritto una volta sola, fuori dai cicli. Comando: `time python3 $T/tr.py $FR FILE TOP`. Il tempo del processore comprende tutto il comando (la ricerca dei clock, che è un'altra passata, e la traduzione), non il giudizio. La macchina faceva altro: vale il tempo del processore.

| Circuito | Parole per array | Processore | Orologio, comando intero |
| --- | --- | --- | --- |
| `g3` 64 x 64, `if` dentro | 4.096 | 32 s | circa 80 s |
| `g3_96` 96 x 96, `if` dentro | 9.216 | **142 s** | 249 s |
| `g3_128` 128 x 128, `if` dentro | 16.384 | **520 s** | 1.097 s |
| `g6_64` 64 x 64, `if` fuori | 4.096 | 11 s | 27 s |
| `g6` 128 x 128, `if` fuori | 16.384 | 50 s | 97 s |
| `p9_64`, 64 banchi x 64 righe di piccole macchine a stati | 4.096 | 95 s | 240 s |
| `v1_8192`, tabella con `if (rst) .. else if (we && wa==i)` nel ciclo | 8.192 | 40 s | circa 95 s |

- Il tetto nuovo accetta fino a 16.384 parole, quindi queste griglie ora entrano. Con il codice di prima (`base/`) `g3`, `g3_128` e `g6` si fermavano subito ("written in too many ways").
- **Causa:** il tempo cresce con il quadrato delle parole. Dopo ogni `if` i due rami si uniscono in un `Log` nuovo con l'indice vuoto, e `Log.named` rilegge tutte le scritture dall'inizio. Con `cProfile`, su una fila di 2.048 registri (`g5_2048`), `named` prende 20,6 s dei 39,4 s misurati (il misuratore rallenta tutto).
- `CONSEGNA.md`, causa 314, dice "64x64 ... in circa 11 secondi": vero per la forma con l'`if` fuori, 32 s con l'`if` dentro. `scale.py` non mi pare abbia questa forma (ho cercato solo fra i nomi e le righe con "grid" o "cell").
- **Correzione provata a metà:** portare l'indice nel `Log` nuovo: `g3` da 32 a 22 s, `v1_4096` da 14 a 8 s. Non basta, perché la lista si copia ancora a ogni `if`. Serve che i due rami condividano la parte comune. File rimesso com'era.

## B1 (BASSO). Array di latch da 1 bit oltre 16.384 parole

`F/l/m2.sv`: `logic m [0:17000]; always_latch if (en) begin m[5]=d[0]; m[17000]=d[1]; m[9]=d[2]; end`
```
python3 $T/tr.py $FR   $F/l/m2.sv m2     STOP m2.m: a loop of logic without a register
python3 $T/tr.py $BASE $F/l/m2.sv m2     6 regs, si traduce       (BASE = /tmp/rev_g40_b/base/lab/rtl-fpga/traduttore-radice/front)
```
- `find_latches` prima saltava gli array sopra 65.536 **bit**, ora sopra 16.384 **parole**: un array da 17.001 bit prima passava. Il messaggio parla di un giro di logica che non c'è.
- Forma rara. **Correzione (non provata):** saltarlo solo se supera tutti e due i limiti, come fa già `read_array` in `moment.py:143`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 64 circuiti scritti da me e giudicati (61 con `FRONT_PLAIN=all`, 3 senza): 59 uguali a Verilator, 5 fermati con un messaggio (4 array di latch sopra le 16.384 parole; `h1`, forma scritta nel piano). Nessun valore sbagliato. 56 dei 59 dimostrati per intero; negli altri tre (`b09`, `e03`, `o2`) il testo dice che cosa manca.
  Forme: griglie con bordo a filo, somme in virgola mobile a mano (somma, prodotto, bf16 a 8 corsie, conversioni), quantizzazione, saturazione, crossbar, anello, NoC con canali virtuali, FIFO (anche a due clock), buffer doppi, byte enable, clock spenti con un latch, cambio di clock senza impulsi, JTAG, cache, `interface` in array, struct in array attraverso le porte, tipi come parametri, codice nello stile di Chisel e HLS, `bind`, `defparam`, asserzioni, variabili metà registro e metà filo.
- Tempo della sola traduzione su 15 blocchi grandi normali: tutti sotto 4 s, tranne `p9`.
- Sbagli messi da me nell'albero con tipi che `misread.py` non ha (`T/misread2.py`, `T/two.py`: processo perso, un lato solo di un conto, `<=` letto come `=`, variabile scritta sbagliata, `if` sempre o mai vero): 24 su 4 circuiti miei e 135 su 45 casi noti con due risposte. 64 `different`, 10 `unwarned` o `no witness` (contano come errore), 0 scusati; gli altri non cambiano niente o fermano il traduttore.
- `unseen.py` su 8 circuiti miei: 153 sbagli visti, 21 che lasciano il circuito uguale, 1 senza risposta, 0 passati.
- Nomi che il banco confronta e la dimostrazione non chiede mai (`T/asked.py`): su 8 circuiti miei e una parte di 260 casi noti (fermata prima della fine) solo variabili interne di funzioni e di cicli.
- Avvisi, vecchio e nuovo codice, su 5 circuiti con un indice che cambia dopo la condizione: uguali.

**NON verificato**
- `r1`, `r2` (array sopra i 65.536 bit) e `latmid` (4.096 latch): il giudizio non è finito in circa 100 s, quindi so solo che si traducono (da 2 a 28 s), non che i valori sono giusti. `unseen.py` su `b10` e `l1`: non finito in 95 s.
- La correzione di A1 sui casi noti; se la stessa scusa passa anche da `hidden` (`check.py:169`).
- Icarus, i generatori a caso, `standard_check.py` e le tabelle: non li ho rifatti, girano altrove.
- Avvisi che mancano per lo standard: guardati solo di passaggio.

> **Decima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `12ba1816`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. F1 corretto. F2 corretto: "no witness" conta come errore, e i circuiti già fatti a mano si rifanno da soli (`front/by_hand.py`). F3, F4, F5 e F6 corretti. F7: cambiato il testo dell'avviso.

NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, 1 BASSO

Lettore trasversale (C), decima lettura del giro 12. Codice letto: `12ba1816`. Tutto è in `/tmp/rev_g12p10_c`.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Il numero più piccolo diviso -1 con numeri che **cambiano**, in un processo piccolo che Verilator trasforma in tabella: noi diamo 0, il Verilator di un cliente dà il valore giusto, **nessun avviso**. Il piano dice il contrario | `front/netlist.py`, `division()`; PIANO.md riga 114 | no, ma l'ultima correzione ha chiuso solo il caso delle costanti |
| F2 | **ALTO** | L'esito nuovo "no witness" scusa un valore **nostro** sbagliato anche quando tutti i Verilator sono giusti, e non conta come errore | `front/netlist.py`, `remarks()` e `unwitnessed()`; `front/check.py`, `FAILED` | **sì** |
| F3 | MEDIO | NOTE falso "a division of a value by itself" su `n / $bits(d)`, `n / $size(m)`; può coprire una differenza senza avviso | `front/tree.py`, `itself()` | **sì** |
| F4 | MEDIO | Valori "che il C++ non definisce" senza un avviso loro: basta un avviso qualunque, in un altro punto, e l'esito è "uguale" | `front/check.py`, `if undefined and not warned` | **sì**, prima l'avviso nasceva insieme al valore |
| F5 | MEDIO | Tempo: un vettore scritto un bit alla volta in un ciclo. 2.048 bit 14 s, **4.096 bit 70 s** di processore; trasposta 64 x 64 bit 19 s. Non è scritto fra i limiti | `front/graph.py`, `insert`, `mux`/`aligned` | no |
| F6 | MEDIO | Due variabili con lo stesso nome completo (`\s.t ` e `t` dentro l'istanza `s`): ordine dei processi sbagliato, valore diverso da tutti i Verilator. C'è l'avviso generico sulla corsa | `front/schedule.py`, il nome usato come chiave | no |
| F7 | BASSO | L'avviso su `a / a` dice che con `-O0` il valore è un altro: per `a / a` scritto così anche `-O0` dà 1 | `front/netlist.py`, `remarks()`; PIANO.md riga 114 | sì |

Nessun valore sbagliato in silenzio che sia diverso da **tutte** le versioni di Verilator.

## F1 — ALTO: -2^31 / -1 dentro una tabella

`findings/m10.sv`, una piccola unità di calcolo:

```verilog
module m10(input clk, input signed [3:0] a, input signed [3:0] b, input [1:0] op, output logic signed [31:0] y);
 always_comb case (op)
   0: y = $signed({a, 28'd0}) / 32'(b);
   1: y = 32'(a) * 32'(b) + 32'sd5;
   2: y = (a > b) ? 32'(a) - 32'(b) : 32'(b) - 32'(a);
   default: y = {28'd0, a ^ b} | 32'h100;
  endcase
endmodule
```

`FRONT_PLAIN=all python3 -I check.py /tmp/rev_g12p10_c/findings/m10.sv m10 - clk=2`

```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 126: output y: ours 0x0, Verilator 0x80000000 (1 in all)
```

Lo stesso con `m8.sv` (`always_ff`) e `m9.sv` (`always_comb`). Con un programma mio, senza codice del progetto (`bash tools/vers.sh findings/m8.sv m8`, tutti i 256 ingressi):

```
[]                                y at i=-8 j=-1: 0xc0
[-O0]                             y at i=-8 j=-1: 0x00
[-O3]                             y at i=-8 j=-1: 0xc0
[--public-flat-rw]                y at i=-8 j=-1: 0xc0
[-fno-dfg]                        y at i=-8 j=-1: 0xc0
[-fno-table]                      y at i=-8 j=-1: 0x00
```

**Perché il giusto è l'altro.** -2^31 / -1 = 2^31, che in 32 bit è `0x80000000`. In m8 è spostato di 25 posti con il segno: `0xc0`. È la stessa regola che il traduttore usa già quando i due numeri sono costanti.

**Causa.** La libreria di Verilator dà 0 (`VL_DIVS_III`). Ma il passo `V3Table` cambia un processo con pochi bit d'ingresso in una tabella e la riempie con i conti di `V3Number`, che danno il valore giusto. `division()` conosce le tabelle per `0 / 0`; per il numero più piccolo guarda solo i due numeri costanti (`overflows`).
Il piano, riga 114, dice "con numeri che cambiano Verilator dà 0 in ogni modo, e noi con lui": **è falso**.

**Perché non CRITICO:** `-O0` dà il nostro valore. **Perché le prove non lo vedono:** serve un caso su 256 o più, in un processo abbastanza grande da diventare tabella. Il giudice l'ha visto in un tick solo su tutti.

**Correzione provata** (`fix/`, `tools/fix_f1_f2.diff`): in `division()`, se `a` può essere il più piccolo e `b` può essere -1 (`g.never`), guardare `fates`; se la divisione non è "kept", metterla in `divided`. m8, m9, m10 diventano "due risposte" con l'avviso; m2 e h1 (divisioni che non diventano tabella) restano uguali senza avviso. Non provata sui casi noti.

## F2 — ALTO: "no witness" scusa un nostro errore

Ho messo apposta un errore nel traduttore (copia `bug/`: in `execute.py`, `"ADD": "add"` diventa `"ADD": "or"`) e l'ho lanciato con `check.py`.

`findings/b2.sv`: il registro `y` non ha niente a che fare con il secondo processo, che stampa soltanto.

```verilog
module b2(input clk, input [7:0] a, b, input [4:0] s, input [31:0] x, output logic [7:0] y);
 logic [7:0] m [4];
 always_ff @(posedge clk) begin y <= a + b; end
 always_ff @(posedge clk) begin
   if (((~32'(a != b)) >> s) > x) $display("late");
 end
endmodule
```

| circuito | con l'errore |
|---|---|
| `b2n.sv` (senza la stampa) | `DIFFERENZA tick 0: register b2n.y: ours 0x7d, Verilator 0xd1` — giusto |
| `b2.sv` (con la stampa) | `NESSUN MODELLO DI VERILATOR DÀ IL NOSTRO VALORE, E TUTTI HANNO UN ERRORE LÌ: ... register b2.y: ours 0x7d, Verilator 0xd1` |
| `b3.sv` (la stessa forma in un `assert property`) | come b2 |
| `b6.sv` (`y` e la forma `(~{31'd0, a != b}) >> s` nello stesso `always_ff`, due registri diversi) | come b2 |
| `b7.sv` (la forma in un filo che lo stesso processo legge per un altro registro) | come b2 |

**Perché è sbagliato.** `y` è `a + b`: tutti i Verilator danno il valore giusto e nessuno ha un errore su `y`. È il nostro a essere sbagliato. `check.FAILED` non contiene "no witness", quindi `fuzz.py`, `sample.py`, `public.py` e `regress.py` finiscono senza errore.

**Un caso noto è già cieco.** Con lo stesso errore, `casi/round12/run12/case_268500427.sv` cambia valore (`o1` da `0x4e83...` a `0xffff...`) e l'esito resta "no witness", cioè quello atteso in `known.tsv`. Anche se il traduttore si rompe lì, `known.py` non lo dice.

**`mutants.py` non lo può misurare:** con un errore messo apposta (`spoil`) questo esito è spento, quindi il 99,0% non lo conta.

**Cause, due.**
1. `remarks()`: `written(lines[line]) if line in lines else {*self.names}`. Se la riga del dubbio non appartiene a nessun processo tenuto (una stampa, un'asserzione, una riga di servizio), l'avviso vale per **tutte** le variabili del circuito.
2. Anche con la riga trovata, l'avviso vale per tutte le variabili scritte da quel processo e per tutto quello che ne dipende. I nomi precisi che `cxx.py` trova (`names`) arrivano fin lì e non sono usati.

**Correzione.** (1) provata: `else set()`. Con questa b2 e b3 tornano `DIFFERENZA`; **b6 no**. (2) non provata: usare `names`, oppure dire "no witness" solo se la differenza tocca i bit che la seconda traduzione (`Runner.junk`) segna, e scrivere in `known.tsv` anche i nostri valori. Intanto mettere "no witness" in `FAILED`, con un elenco dei quattro circuiti già rifatti a mano.

**Limite della prova:** l'errore l'ho messo io. Un errore vero del traduttore coperto così non l'ho trovato.

## F3 — MEDIO: NOTE falso su una divisione per `$bits` o `$size`

`findings/a2.sv`: `assign y = n / $bits(a);` (diviso 8).

```
0 differenze (... NOTE a division of a value by itself, that Verilator has written as 1 before the tree is read, also for 0: line 2 (only with -O0))
```

`a5.sv`: lo stesso con `n / $size(mem)` e `n / step`, dove `wire [15:0] step = 16'd4`.

**Perché è falso.** Nessun valore è diviso per sé stesso. Verilator scrive la divisione per 8 come uno spostamento, quindi la divisione sparisce. `itself()` prende per `x / x` ogni divisione sparita che a destra ha un nome di variabile, anche dentro `$bits(...)`.

**Può coprire una differenza.** Tolti apposta gli avvisi di `cxx.py` (`nod/`): `g1.sv` (riporto di 65 bit, con nello stesso processo `k <= n / $bits(d)`) dà "due risposte" con il solo avviso falso; `g2.sv`, uguale ma con `n >> 3`, dà `DUE RISPOSTE SENZA AVVISO`, com'è giusto.

**Correzione (non provata):** in `itself()` chiedere che i due lati siano uguali nel testo dell'albero `linkwith`, e non guardare dentro `ATTROF`.

## F4 — MEDIO: la regola "spiegata da un avviso" manca per i valori non definiti

Per le differenze il giudice chiede `net.explained(...)`: l'avviso deve riguardare quella variabile. Per i valori "undefined" guarda solo se esiste **un** avviso, in qualunque punto.

Tolti apposta gli avvisi di `cxx.py` (`nod/`), `z <= (~{31'd0, a != b}) >> s` ha 368 valori diversi da Verilator:

| circuito | esito |
|---|---|
| `k2.sv` | `DUE RISPOSTE SENZA AVVISO: 0 differenze; 368 values that the C++ of Verilator does not define` |
| `k1.sv`, uguale, con in più `y <= n / $bits(a)` in un altro processo | `0 differenze (...)`: l'avviso è solo quello di `y` |

Prima, `execute.py` dava il valore speciale e l'avviso insieme. Ora l'avviso viene da `cxx.py`: se `cxx.py` non vede una forma, qualunque altro avviso la copre.

**Correzione provata** (`strict/`): tenere i nomi dei valori non definiti e chiedere `net.explained` anche per loro. L'ho passata su 200 casi noti con queste forme: esiti come attesi, **nessun caso vero** oggi. Per questo il voto è MEDIO.

## F5 — MEDIO: vettore scritto un bit alla volta

`findings/r4096.sv`, i bit di validità di una tabella: `for (int i = 0; i < 4096; i++) if (we && wa == i) valid[i] <= 1'b1; else if (inv && m == i[7:0]) valid[i] <= 1'b0;`

Secondi di processore per trovare i clock e tradurre (`tools/prof.py`):

| circuito | codice di oggi | codice di prima (`73232a88`) |
|---|---|---|
| `r2048` | 13,7 | 13,9 |
| `r4096` | **70,3** | non misurato |
| `q1` (trasposta 64 x 64: `tr[i][j] <= mt[j][i]`) | 18,9 | 19,6 |

Il giudice su `r4096` ha impiegato 95 s, con la macchina occupata da altri lavori. Da 2.048 a 4.096 il tempo cresce di 5 volte.

**Causa** (profilo di `r2048`): a ogni giro `insert`, `mux` e `aligned` ricostruiscono tutti i pezzi del vettore. Il piano, riga 51, dà 3,4 s per 2.048 bit, ma con un processo per bit; il ciclo in un processo solo non è scritto.

**Sul voto:** la forma è comune, la misura è grande; con 1.024 bit la traduzione è di pochi secondi.

## F6 — MEDIO: due variabili con lo stesso nome completo

`findings/o2.sv`: un registro con il nome speciale `\s.t ` e, dentro l'istanza `s`, un registro `t`. Per Verilator hanno tutti e due il nome `o2.s.t`.

```
DIFFERENZA tick 0: register o2.y: ours 0x0, Verilator 0x7e (348 in all; NOTE 2 values that depend on the order that Verilator gives to the processes: o2.s.t, o2.s.t)
```

`o3.sv`, uguale con il nome `\s.q `: 0 differenze. `o4.sv`: stesso errore con `\g[0].t ` accanto a un blocco `g[0]`.

**Causa.** `Schedule` usa il nome come chiave: gli scrittori di due variabili diverse finiscono insieme e l'ordine letto è dell'altra. **Non è in silenzio:** l'avviso sulla corsa c'è, e lo standard permette tutti e due gli ordini. Sono nomi rari, dei programmi che appiattiscono i circuiti. **Correzione (non provata):** usare l'indirizzo della variabile, o fermarsi se un nome è ripetuto.

## F7 — BASSO: l'avviso su `a / a` dice una cosa non vera

`findings/e4.sv` (`y <= (a / a) & b`) con `FRONT_PLAIN=all`: 0 differenze, quindi anche `-O0` dà 1 per 0. L'avviso dice "(only with -O0)" e il piano "perché `-O0` per 0 dà 0". È vero per altre forme (`e5.sv`, `p[i[0]] / p[i[0]]`).

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letto riga per riga il cambio `73232a88..HEAD` in `front/`; letti anche gli altri file del traduttore e del giudice, in parte solo a pezzi.
- 74 circuiti scritti a mano o con un programma (`findings/*.sv`), quasi tutti giudicati, molti anche con `-O0`.
- A caso, generatori miei: 150 tabelle in un vettore solo scritte da più processi e contate anche dalla fine (`gt`), con qualche fermata già elencata nel piano e 0 differenze; 200 processi che possono diventare tabelle (`gtb`): 178 uguali, 21 fermati (quelli stampati sono potenze oltre 64 bit), 1 due risposte con l'avviso.
- 200 casi noti giudicati con la regola più stretta di F4: tutti come attesi.
- I primi 3.300 casi noti, tranne quelli "senza riferimento": nessuno è rifiutato da un solo modello di Verilator.
- 80 casi noti: i due file dell'ultimo albero elencano le stesse variabili nello stesso ordine, quindi `narrow` è giusto.
- Tempi: AES, SHA-256, Keccak, moltiplicatore, tabella associativa di 256 posti: pochi secondi l'uno.
- Numeri dei documenti: 5.438 casi noti, 5.849 righe, 80 generatori: veri.

**NON verificato**
- La lista nota intera, le corse lunghe e ChiBench dal posto 4.000 (vietati).
- Le correzioni proposte sulla lista nota.
- Il tempo oltre 4.096 bit.
- Se esiste oggi un errore vero del traduttore coperto da F2, F3 o F4: non ne ho trovati.
- Altri conti dove le tabelle di Verilator danno un valore diverso dalla sua libreria: li ho cercati solo con i 200 circuiti `gtb`.
- `d2.sv` (lettura oltre la fine, con avviso) con `FRONT_PLAIN=all` esce "diverso", con il codice di prima a volte "due risposte": dipende da quello che c'è in memoria. Non lo conto.

Un mio generatore è partito male (forme rifiutate da Verilator): l'ho fermato con il suo numero di processo e rifatto. In alcuni momenti ho avuto 3 processi insieme invece di 2.

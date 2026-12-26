> **Venticinquesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d2de953d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass25/reviewer_a/`, righe con il valore giusto in `casi/tables/r25_a.txt`.

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO

Lettore A, giro 12, venticinquesima lettura. Codice `d2de953d`. Metodo: skill gstack `review` ("full review", `--all-specialists`), tutti i passaggi fatti da me uno dopo l'altro. In questa versione di gstack la cartella `specialists` ha un solo elenco, `cross-cutting.md`: l'ho seguito io. Saltati: `gh`/`git fetch`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision` e `gstack-land-check` (scrivono fuori dalla mia cartella o su GitHub), il secondo modello (Codex) e gli altri agenti (vietati dal compito), il passo 5 (correzioni). `Gate edits: none`: guardati a mano, nel diff nessuna riga tolta da `known.tsv` e `other_known.tsv`; in `corsa.txt` cambiano solo le prove della corsa corta.

| N | Voto | Cosa | Dove | Circuiti (in `findings/PROVE/`) |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Una `class` con un tipo che dipende da un altro parametro (`class c #(parameter N = 4, parameter type T = logic [N-1:0])`), usata con `c#(16)::f(x)`: `T` resta quello di `N = 4`. Valore sbagliato in ogni Verilator, noi uguali, **nessun avviso** | manca in `standard.py` (vicino a `twins`, riga 563); la causa è `V3Param.cpp:2011` | `f1m`, `f1`, `f1b`, `tp.txt`, `c4.txt` |
| 2 | MEDIO | `v[1:0]`, cioè **tutti** gli elementi di un `logic signed [1:0][7:0] v`, portato a più bit, confrontato o spostato: Verilator (e noi) tiene il segno, per lo standard un pezzo non ha segno. Nessun avviso | manca in `standard.py`; la causa è `V3WidthSel.cpp`, `sliceDType` | `f2`, `f2c`, `sl.txt`, `sl2.txt` |
| 3 | BASSO | Con `` `unconnected_drive pull1 `` l'avviso su un ingresso scollegato dice "0 for Verilator and here", ma Verilator e noi diamo 1 (giusto) | `standard.py:76` | `ud`, `udc` |

## 1. ALTO: il tipo di una classe resta quello del valore per difetto

```systemverilog
package util;
  virtual class onehot #(parameter int N = 4, parameter type idx_t = logic [$clog2(N)-1:0]);
    static function automatic idx_t enc(input logic [N-1:0] x);
      enc = '0; for (int k = 0; k < N; k++) if (x[k]) enc |= idx_t'(k);
    endfunction
  endclass
endpackage
... always_ff @(posedge clk) y <= util::onehot#(16)::enc(req);
```

- Giudice, `FRONT_PLAIN=all python3 -I check.py f1m.sv f1m - -`: `0 differenze`, **senza NOTE**.
- Modello C++ (`tools/sim.sh`), `req = 0x1000`: `y=0 right=12`, uguale senza opzioni, con `-O0`, `-O3`, `--public-flat-rw`. `right` è lo stesso conto scritto a mano nel modulo. Il risultato ha 2 bit (`$clog2(4)`) invece di 4.
- Più piccolo, `f1b.sv`: `word#(12)::add(a, b)` contro `word#(12, logic [11:0])::add(a, b)`, cioè lo stesso tipo scritto per esteso. Con `a=0x801 b=7`: `y=8 right=808 bad=1` nei quattro modelli. **Verilator dà due risposte alla stessa cosa nello stesso circuito**; `check.py`: `0 differenze`, senza NOTE.
- `f1.sv`: `word#(16)::rev(a)` con `a=0x8001`: `y=80`, `$bits(T)` 8; giusti 8001 e 16. Qui esce un avviso, ma parla di altro (un indice con troppi bit alla riga 4).

Perché il valore giusto è quello: per lo standard (6.20.2, 23.10.3) un parametro che non riceve un valore si calcola con i valori nuovi degli altri. Verilator lo fa per i moduli e le interfacce, e anche nella classe se il parametro è un numero (`X = W * 2`) o se il tipo è un `localparam type`: provati, giusti.

Altre forme, tutte senza NOTE (`tp.txt` righe 0, 1, 2, 8, 9, 10, 11; `c4.txt` righe 2, 3, 7, 8): parametro per nome (`c#(.W(7))`), `$bits(T)`, funzione usata in un `localparam`, tipo `struct packed {logic [W-1:0] p; logic q;}`, un `typedef c#(7) t; t::f()`, un terzo parametro fatto con `T` (`X = $bits(T)`, `T X = '1`), la classe usata da un modulo con il suo `#(W)`.

Causa: `resolveDefaultParams` (`V3Param.cpp`, "Case 2: Direct default type", riga 2011) aggiunge da sé il parametro mancante copiando il tipo, e nella copia `W` è ancora quello della classe di partenza.

Voto: le funzioni statiche in una classe con parametri sono il modo che lo standard indica (13.8) per una funzione con le larghezze variabili, e il tipo per difetto fatto con la larghezza è la forma normale di scriverlo. Nella ventiquattresima lettura le classi sono entrate nelle regole dei parametri, ma solo per i valori, non per i tipi.

Come correggere: per ogni uso con parametri (`CLASSORPACKAGEREF`, `REFDTYPE`) di una `CLASS`, se un parametro di tipo che l'uso **non** dà ha nel suo default il nome di un altro parametro della classe, e l'uso dà un valore a quello, avviso. Nell'albero del passo `cells` ci sono tutte e due le cose. Nelle tabelle conviene una riga per ogni modo di usare la classe.

## 2. MEDIO: il pezzo intero di un vettore con segno a più dimensioni

```systemverilog
module f2(input signed [1:0][7:0] v, output [23:0] y, z, output lt);
  assign y = v[1:0]; assign z = {v[1:0]}; assign lt = v[1:0] < 0;
endmodule
```

- `check.py` con `FRONT_PLAIN=all`: `0 differenze`, senza NOTE. I quattro modelli (`f2c.sv`, `v=0x8001`): `y=ff8001 lt=1`.
- Icarus: `y at tick 5: Icarus fffe, ours fffffe; lt: Icarus 0, ours 1`.
- Lo standard (11.8.1): un pezzo non ha segno, anche se prende tutto il vettore. Verilator stesso toglie il segno se il pezzo è `v[0 +: 2]`, o `v[2:1]` di un vettore di tre: solo `[tutto]` lo tiene. Quindi `v[N-1:0]` in un modulo con parametri cambia segno quando `N` è uguale alla misura del vettore (`sl2.txt` riga 0).
- Un dubbio che dichiaro: 11.8.1 parla di "part-select" e la 7.4 chiama "slice" un pezzo fatto di elementi; Icarus e Verilator sui pezzi non interi leggono però la regola come me.
- Medio e non alto: è raro prendere tutto il vettore con un pezzo e poi portarlo a più bit.
- Come correggere: un avviso quando un `SELEXTRACT` prende tutti gli elementi di un vettore a più dimensioni con il segno e il risultato finisce in qualcosa di più largo, in un confronto, in `>>>` o in una divisione.

## 3. BASSO: il testo dell'avviso con `` `unconnected_drive ``

`udc.sv`, `d=5`, ingresso `en` scollegato in un modulo sotto `` `unconnected_drive pull1 ``: `r=5` nei quattro modelli e da noi, quindi `en` vale 1, come vuole lo standard. L'avviso dice "it is z for the standard, 0 for Verilator and here". Il valore è giusto; la frase no.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Letto il diff `e4ce104d..HEAD` di `standard.py`, `execute.py`, `tree.py`, `table.py`.
- 1.846 righe di circuiti scritte da me, le 74 qui sotto comprese (957 fatte da un programma: 29 costanti in 33 posti), con il valore giusto accanto, in 23 tabelle (`findings/t/`), con `table.py` o con `tools/pair.py` (lo stesso, ma con registri e clock). Le differenze senza avviso le ho lette una per una: quelle che non sono qui sopra erano valori giusti sbagliati da me.
- Le regole nuove (campo accanto, `W'('1)`, valori di `enum`, dimensioni con una conversione, due classi con lo stesso nome, argomenti `output`): provate in posti diversi da quelli delle tabelle del progetto, nessun avviso mancante.
- 74 circuiti con registri, clock divisi, latch, `$past`, code, macchine a stati: giudicati anche da `check.py` con `FRONT_PLAIN=all`: nessun diverso e nessuno senza avviso fra quelli finiti.
- Tempi: 27 circuiti normali e grandi (SHA-256 di 64 giri, AES, CRC a 512 bit, 400 celle di un array sistolico, 600 registri di controllo, coda con 64 posti). Il più lento circa 20 s (600 registri: Verilator 7,8 s, traduzione 4,8 s, avvisi 7,3 s).
- A caso: Icarus su 4 generatori (semi 1500100000-60): 240 circuiti, 139 uguali, 2 con valori sconosciuti, 99 che Icarus o Verilator non leggono, 0 `DIFF`. `standard_check.py` `twice`, `name`, `place`: 600 circuiti, 0 senza avviso. `by_value/functions.py`: 200 semi, 0. `fuzz.py r_empty`: 24 uguali.
- Documenti: righe dei file di `front/` nella tabella del piano, 19.906 casi noti, 3.280 righe di prove: veri.

NON verificato:
- `netlist.py`, `cxx.py`, `moment.py`, `graph.py` riga per riga: solo provati con i circuiti.
- `mutants.py`, `variants.py`, `past_end.py`, `scale.py`, i casi noti interi, le corse su GitHub, ChiBench.
- Quante volte la forma del rilievo 1 esce nel codice vero.
- Classi estese (`extends`) da una classe con parametri: provate in 3 circuiti, 2 rifiutati da Verilator 5.054.

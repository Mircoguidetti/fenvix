> **Ventitreesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `232c26fa`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass23/reviewer_b/`.

NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 1 BASSO

| N. | Voto | Cosa succede | Circuito | Dove | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- | --- |
| F1 | **ALTO** | `case (x) inside` con cifre `?` (o `x`) in una funzione usata per calcolare una costante: quelle voci non corrispondono mai, la costante è sbagliata. Ogni Verilator e noi uguali, **nessun avviso** | `findings/F1_case_inside.sv` | `front/standard.py:293` (`worked_out`) | No, ma la regola nuova sul `casez` è chiusa a metà |
| F2 | MEDIO | `repeat (n + 2'd1)` in una funzione costante: per lo standard 3 + 1 su 2 bit fa 0 giri, Verilator e noi ne facciamo 4, nessun avviso (con un segnale l'avviso c'è) | `findings/F2_repeat.sv` | `standard.py`, regola `repeat` in `against` (circa riga 132) | No |
| F3 | MEDIO | Un nome usato prima che un `enum` dello stesso blocco lo dichiari, con un `localparam` (o un `import`) fuori con lo stesso nome: si prende quello dell'`enum`, nessun avviso | `findings/F3_enum_scope.sv` | `standard.py`, `scopes` | No, regola nuova chiusa a metà |
| F4 | BASSO | Avvisi falsi ("less than 0 on less bits", "'1 as its default") su parametri fatti di una struct o di un array, e su `.R('1)` con un default `W'(3)` | `findings/p/{paramstruct,parambits,k1,k3}.sv` | `standard.py`, `defaults` | in parte |

Nessun valore diverso da Verilator, nessun blocco, nessun tempo lungo su codice comune.

## F1 (ALTO)

Un modulo che ricava i cicli di attesa dal suo indirizzo:

```
function automatic int waits(input logic [7:0] x);
  case (x) inside  8'b0100_????: waits = 5;  8'b1???_????: waits = 2;  default: waits = 0;  endcase
endfunction
localparam int N = waits(ADDR);   assign y = a + N;     // ADDR = 8'h42 e 8'h90
```

Comando: `FRONT_PLAIN=all python3 -I check.py .../F1_case_inside.sv F1 -`
Uscita: `0 differenze (0 registers, 0 memories, 14 operations, 100% of the bits moved)`, nessuna NOTE.
Valori nostri con `a = 0` (`tools/notes.py`): `y0 = 0, y1 = 0, notes []`. Giusti: **5 e 2**.

Perché 5 e 2: in `case ... inside` le cifre `?` di una voce sono uguali a qualunque cosa. Lo dice anche Verilator: la **stessa funzione** chiamata con un segnale (uscita `live`) dà 5 con `a = 42` e 2 con `a = 90`.
Provato con quattro Verilator (normale, `-O0`, `-O3`, `--public-flat-rw`, script `findings/F1_values.sh`): sempre `y0=0 y1=0 l0-a=5 l0-a=2`.

Causa: `V3Simulate.h:1142` (`visit(AstCase*)`) confronta ogni voce con `opEq`, senza guardare che tipo di `case` è. La regola scritta dopo la ventiduesima lettura guarda solo `CASEZ` e `CASEX`.
Altri circuiti uguali: `p/c4.sv`, `p/d4.sv`, `p/d7.sv`. Il voto è lo stesso dato alla forma `casez` nella ventiduesima lettura.

Correzione provata nella mia copia: aggiungere `"CASEINSIDE"` in riga 293. L'avviso esce (il testo va allargato: oggi parla solo di `casez` e `casex`). Nel tipo `early` di `standard_check.py` serve la forma `case ... inside` con cifre `?`.

## F2 (MEDIO)

`function automatic int f(input logic [1:0] n); f = 0; repeat (n + 2'd1) f = f + 1; endfunction  localparam int K = f(2'd3);`
Noi e Verilator: `y = 4`, `notes []`; `check.py`: `0 differenze`. Icarus: `y at tick 0: Icarus 0, ours 4`.
La stessa funzione chiamata con un segnale (`p/h4.sv`) ha l'avviso "a `repeat` whose number of rounds is worked out on the spot". Con `repeat (a1 + b1)` (`p/rp2.sv`) l'avviso c'è anche nella costante; con `n + 2'd1` no (`p/g5.sv`, `p/rp1.sv`).
Correzione: la domanda sul `repeat` va fatta anche sui corpi delle funzioni in `there["early"]`, con le larghezze di `kinds`. MEDIO e non ALTO perché è una forma rara.

## F3 (MEDIO)

`localparam A = 3; if (1) begin : G assign y = A; typedef enum logic [2:0] {A = 7, B = 1} e; end`
Noi e Verilator: `y = 7`, `notes []`. Icarus: `y at tick 0: Icarus 3, ours 7`. Con un `localparam A = 7` al posto dell'`enum` l'avviso esce (`p/s5.sv`, `p/s6.sv`). Lo stesso con un nome che viene da `import p::*` (`p/u3.sv`).
Correzione: in `scopes`, fra i nomi del blocco, mettere anche gli `ENUMITEM`.

## F4 (BASSO)

`m #(.P('{4,5,6}), .Q('{1,2}))` e `c #('{8,8'h3c,0})` danno l'avviso sui numeri minori di 0, ma lì non c'è nessun numero negativo e il valore è giusto. Capita spesso con le struct di configurazione. Non scusa differenze nel giudice.

## Dubbio, non contato

`{k, v[k]} = b` (`findings/lv1.sv`): Verilator scrive `k` e poi usa il `k` nuovo come posizione, Icarus usa quello vecchio (`v at tick 2: Icarus b9, ours d9`); nessun avviso su questo. L'hanno già visto la diciottesima e la diciannovesima lettura.
Ricordo un testo dello standard (4.9.3) che dà ragione a Icarus, ma l'ho cercato e non l'ho trovato: non lo conto.

## Cosa ho verificato

- 476 circuiti scritti a mano, ognuno con la stessa cosa scritta due volte (`tools/b*.txt`, programma `tools/pair.py`): espressioni, tipi, struct, array, funzioni, interfacce, parametri, `generate`, nomi, valori iniziali, `case`, memorie, numeri larghi. Dove le due forme erano diverse ho letto il motivo uno per uno: o c'era un avviso, o era sbagliata la mia seconda forma, o è un rilievo qui sopra.
- Circa 200 di questi anche con `check.py` e `FRONT_PLAIN=all`: nessun "diverso", nessun "senza avviso".
- `tools/gchip.py` (generatore mio: piccoli chip con struct, task, latch, clock derivato, sotto-moduli): 175 circuiti con `FRONT_PLAIN=all`, tutti uguali.
- `tools/gchj.py` (la versione per Icarus): 90 circuiti, 74 uguali, 12 non letti da Icarus, 4 diversi solo su `y2`, un registro con un clock derivato che legge fili cambiati nello stesso istante: è una corsa, già scritta nei documenti.
- `tools/gic.py` (funzioni a caso contro Icarus): 60 circuiti, 49 uguali, 9 non provati, 2 diversi. Uno (`10.sv`) l'ho ridotto e fatto a mano: sbaglia Icarus. L'altro (`30.sv`) ha l'avviso "bits read past the end of a vector" e **non l'ho ridotto**.
- `tools/gconst.py` (la stessa funzione a caso calcolata prima e durante): 16 file finiti, circa 315 funzioni, nessuna differenza.
- Tempo: 21 circuiti grandi (buffer di riordino, crossbar, AES, ordinamento, banco da 800 registri, modulo che richiama sé stesso, tabelle calcolate): traduzione al massimo 1,4 s, avvisi al massimo 7,3 s. Sette anche giudicati: uguali.
- 36 circuiti con i generatori `r_forms`, `first` e `rare`: nessun errore.
- Ho scritto circuiti partendo dai titoli delle segnalazioni pubbliche su Verilator dopo la 5.054 (spostamenti larghi, `wor`, scritture nei cicli, uscite su pezzi di array): o il valore è giusto, o c'è l'avviso, o ci si ferma. Ho letto solo i titoli: il testo delle segnalazioni non era accessibile da qui.

## Cosa NON ho verificato

- I casi noti interi, le corse lunghe, `mutants.py`, `variants.py`, `past_end.py`, `typed_check.py`, `scale.py`, `guarded.py`: non li ho lanciati.
- Il giudice: non ho messo errori apposta nella traduzione. Non ho trovato un valore che scusi male, ma non l'ho cercato a fondo.
- Circuiti con più clock indipendenti: quasi niente (solo clock derivati e un clock fermato).
- I numeri delle corse scritti nei documenti: letti, non rifatti.
- Un altro lotto di funzioni contro Icarus (semi 1001-1400) l'ho fermato prima che desse un totale: non conta.

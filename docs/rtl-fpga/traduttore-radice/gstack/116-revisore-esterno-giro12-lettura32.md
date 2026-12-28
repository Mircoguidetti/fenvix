> **Trentaduesima lettura del giro 12 (27/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `bb8dd1ea`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 226-235).

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 3 BASSO, 0 AVVISO

| N. | Voto | Dove | Cosa | Circuito |
| --- | --- | --- | --- | --- |
| B-1 | ALTO | giudice, `bench.py:186` e `:357` | `adr + len > lim` con `len` più stretto di `adr` (il caso di sempre: 16 bit su 32): un `>` scambiato con `>=` passa per "0 differenze". È la forma che la causa 217 di `CONSEGNA.md` dà per chiusa | `j3/dma_alone`, `j4/dma_sync`, `dma_comb`, `fifo_thr` |
| B-2 | ALTO | giudice, `bench.py:186` | i valori da provare nascono dalla **nostra** traduzione: un confronto che il traduttore perde non viene più provato. `hit` sempre 0 passa per "0 differenze" | `j2/seg`, `j2/frame`, `j1/lockreg`, `j1/lockreg3` |
| B-3 | ALTO, nato con l'ultima modifica | `netlist.py:821` | un `initial` legge un elemento di un array che ha un valore nella dichiarazione ed è guidato da un'istanza con una costante: noi diamo il valore del solo `-O0`; Verilator normale, `-O3` e pubblico danno l'altro, e la nota dice il contrario. Prima ci si fermava | `a10/n7`, `a13/r8`, `a9/m3`, `a9/m7`, `a7/j2` |
| B-4 | ALTO, c'era già | `netlist.py:582-587` | la stessa cosa con una variabile semplice: due risposte di Verilator, **nessuna nota** | `a10/n6`, `n3`, `n4`, `n5`, `a9/m1`, `a11/p9`, `p10`, `p11` |
| B-5 | MEDIO | giudice, `Aims.scene` | in un circuito grande le situazioni sono migliaia e le corse sempre 450 tick: lo stesso errore visto da solo non si vede accanto a un crossbar 16 x 16 (si vede con 1.500 tick) | `j4/soc32_x` contro `j4/dma32` |
| B-6 | BASSO | `standard.py:1260` | nota falsa su `q[i] <= (i == 0) ? d : q[i-1]` in un `generate for` | `a4/g0`, `g1`, `g5`, `a1/icg` |
| B-7 | BASSO | `standard.py:499` | nota falsa su `32'((64'(signed'(a)) * 64'(signed'(b))) >> 32)` (il `mulh` di un RISC-V): lo spostamento è `>>`, il segno non conta | `a4/rv1`, `a2/rvcore` |
| B-8 | BASSO | `netlist.py:290` | la cella di clock spento con `always_latch if (!clk) l <= en;` ha la nota "scrive con `<=`"; la stessa cella con `always @(clk or en)` no. Il risultato è uguale: la nota è di troppo | `a4/icg1` contro `icg2`, `icg3` |

I circuiti sono in `/tmp/rev_g32_b/findings/`, i programmi in `/tmp/rev_g32_b/tools/`. Ambiente: `source /tmp/rev_g32_b/env.sh`. Le copie del traduttore con uno sbaglio messo apposta sono in `/tmp/rev_g32_b/mut/` (`j1`, `j2`, `j3`), le fanno `mk_j1.py`, `mk_j2.py`, `mk_j3.py`.
`prove.py CARTELLA_FRONT FILE TOP ingressi...` mostra nostro valore e valore di Verilator tick per tick; `models.py FILE TOP clk=2 ingressi...` mostra tutti i modelli di Verilator.

## B-1 (ALTO): somma con una lunghezza più stretta

    module dma_comb(input clk, input [31:0] adr, lim, input [15:0] len, output err); assign err = adr+len > lim; endmodule

Sbaglio messo apposta (`mk_j3.py`): `<` diventa `<=` e `>` diventa `>=` fra due cose di 32 bit che cambiano. `FRONT_PLAIN=all`:

| Circuito | `len` | Il giudice dice |
| --- | --- | --- |
| `dma_comb`, `dma_sync`, `dma_alone` | 16 bit | `0 differenze ... 100% of the bits moved` |
| `fifo_thr` (`ptr < base + {idx,2'b00}`) | 10 bit | `0 differenze` |
| `dma_comb32`, `dma32` | 32 bit | `DIFFERENZA ... ours 0x1, Verilator 0x0` |

`dma_alone` con 1.500 tick al posto di 150: ancora `same`. Il valore sbagliato (`prove.py`, `lim=0x1010, adr=0x1000, len=0x10`): `ours err=0x1 n=0x2`, `Verilator err=0x0 n=0x0`. Per lo standard 0x1010 > 0x1010 è falso.

**Perché.** `Aims.aim`, ramo `add`/`sub` (`bench.py:357`): il primo addendo riceve un numero a caso di 32 bit. Se quell'addendo è `{16'b0, len}`, i 16 bit alti a caso non vanno d'accordo con gli zeri, la domanda dà `False` e la situazione si butta. Succede quasi sempre (65.535 volte su 65.536).
**Correzione provata:** tenere del numero a caso solo i bit che l'addendo può avere (`may()`: i bit di una costante, i pezzi di un `concat`). Con quella (`mut/j5/.../bench.py`) i quattro circuiti danno 36, 44, 55 e 56 differenze. Non l'ho provata sui casi noti.

## B-2 (ALTO): quello che il traduttore perde non si prova

    module seg(input clk, input [15:0] sel, off, input we, input [7:0] d, output reg [7:0] r, output hit);
      assign hit = {sel,off} == 32'hB800_03DA; always @(posedge clk) if (we && hit) r <= d; endmodule

Sbaglio messo apposta (`mk_j2.py`): il valore più grande di un `concat` preso come quello del pezzo più grande, quindi il confronto diventa "sempre falso". Nella traduzione `hit` è 0 fisso e `r` non si carica mai (1 operazione invece di 5).
Il giudice: `0 differenze (1 registers, 0 memories, 1 operations, 94% of the bits moved)`; con 1.500 tick ancora `same`. `prove.py` con `sel=0xb800, off=0x3da, we=1, d=0x41`: `ours hit=0x0`, `Verilator hit=0x1`; al tick dopo `ours r=0x0`, `Verilator r=0x41`.

Secondo sbaglio (`mk_j1.py`): due uguaglianze con numeri diversi prese per incompatibili senza guardare se parlano della stessa cosa. `lockreg` (un banco di registri con `addr == BASE+32'h20 && wdata == 32'h1ACC_E551`): `unlocked` non sale mai, il giudice dice `0 differenze`, anche con 1.500 tick. `prove.py`: `ours unlocked=0x0`, `Verilator unlocked=0x1`; con il traduttore giusto 0x1.

**Perché.** `Aims(fnx)` guarda solo il nostro circuito. Dall'albero di Verilator arrivano solo numeri sciolti (`written_numbers`), della stessa larghezza di un ingresso o di una sua fetta: non coprono un numero diviso fra due ingressi (`{sel,off}`), né due condizioni insieme quando i numeri sono molti.
Il piano (sezione 4) scrive "un numero preso dall'albero di Verilator, così un confronto perso da noi si vede lo stesso": su questi circuiti non è vero. `mutants.py` non lo può vedere, perché nessuno dei suoi sbagli toglie un confronto (cambia un bit del numero, e il numero nuovo resta fra quelli provati).
**Correzione possibile (non provata):** fare gli `Aims` anche da una seconda traduzione con le semplificazioni di `graph.py` spente, o dai confronti dell'albero di Verilator seguiti all'indietro. E in `mutants.py` uno sbaglio nuovo: un confronto, o un `and` di due, messo a 0 o a 1 fisso.

## B-3 (ALTO, nuovo): un elemento di un array guidato da un'istanza, letto da un `initial`

    module strap #(parameter ID=8'h42)(output logic [7:0] id); assign id = ID; endmodule
    module n7(input clk, input we, input [7:0] d, output logic [7:0] cfg, y);
      logic [7:0] id[0:1] = '{default:8'h00}; strap u(.id(id[0])); initial cfg = id[0];
      always_ff @(posedge clk) if (we) cfg <= d; assign y = id[1]; endmodule

`check.py n7.sv n7 - clk=2`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output cfg: ours 0x0, Verilator 0x42`. `models.py`:

| noi | pubblico | normale | `-O3` | `-O0` | pubblico `-O0` |
| --- | --- | --- | --- | --- | --- |
| 00 | 42 | 42 | 42 | 00 | 00 |

La nota che esce dice "with -O0 it may run before the wire has its value", cioè che è `-O0` il diverso: qui è il contrario, il nostro valore è quello di `-O0`. In `m7` (tre elementi guidati) è diverso solo il modello pubblico (0x12 contro 0), e la nota parla di `-O0`. In `r8` noi 0x4, Verilator 0x45.
**Prima dell'ultima modifica** `n7`, `m3`, `m7` e `r8` si fermavano (`an initial that reads ..., which is not a register`).
**Perché.** `netlist.py:821`: per le variabili semplici i bit guidati si tolgono (`unjoined`); per gli array si tengono tutti i valori della dichiarazione appena un elemento non è guidato, e l'`initial` legge il valore scritto lì.
**Correzione possibile (non provata):** togliere dagli array gli elementi guidati, uno per uno, e fermarsi (come prima) o usare la costante se chi li guida è costante.

## B-4 (ALTO, c'era già): la stessa cosa con una variabile semplice, senza nota

    module n6(input clk, rst_n, input we, input [7:0] d, output logic [7:0] cfg);
      logic [7:0] id = 8'h00; strap u(.id); initial cfg = id; always_ff @(posedge clk) if (we) cfg <= d; endmodule

`check.py` con `FRONT_PLAIN=all`: `DUE RISPOSTE SENZA AVVISO: ... cfg: ours 0x42, Verilator 0x0 (8 in all)`, **nessuna nota**. Noi, pubblico, normale e `-O3`: 42. `-O0`: 0. In `p10` cambia tutto il contenuto di una memoria (`if (en) m = ...; else m = ...;`), in `p9` è `logic [3:0] f = e;`.
**Perché.** `early_reads` (`netlist.py:586`) cerca nell'albero di `-O0` i fili scritti dalla logica e salta i blocchi `INITIAL`. Ma lì `assign id = ID` con una costante è diventato proprio un `INITIAL` (`e,1:69`), che viene **dopo** quello che legge. Senza il valore nella dichiarazione (`n1`, `n2`) i modelli sono d'accordo.
**Correzione possibile (non provata):** contare anche le variabili scritte da un `INITIAL` che nasce da un `assign`, se hanno un valore nella dichiarazione. Il piano (R5) promette già la nota per "un `initial` che legge un filo che non cambia mai".

## B-5 (MEDIO): le situazioni si diluiscono

Stesso sbaglio di B-1 con `len` di 32 bit. Da solo (`dma32`): 12 differenze. Nello stesso file con il crossbar 16 x 16 di `a6/xbar` (`soc32_x`): `0 differenze (10 registers, ... 10963 operations, 100% of the bits moved)`. Con 1.500 tick si vede: tick 617, 2 differenze, 226 s. Per questo è MEDIO e non ALTO: per `mutants.py` sarebbe "rare".
`aims2.py`: solo 10 situazioni su 2.062 parlano di `adr` e `len`, e i passi (1.000.000) sono finiti; con 40.000.000 di passi le situazioni sono 5.530 e le utili sempre 10, quindi alzare il tetto non basta. Accanto al Viterbi, all'AES e al piccolo RISC-V lo stesso errore si vede (38, 4 e 6 differenze).
**Correzione possibile (non provata):** far girare le situazioni a turno invece che a caso, e far crescere i tick con il loro numero.

## B-6, B-7, B-8 (BASSO)

- B-6: `a4/g0`. Con `i` uguale a 0 il ramo `q[i-1]` non si calcola mai, perché `i` è una costante del `generate`. Con un `for` dentro il processo (`g2`, `g4`) la nota non esce.
- B-7: `a4/rv1`. Valori giusti rifatti a mano su tre coppie: -2 x 3 dà `ffffffff`, -2^31 x -2^31 dà `40000000`, -2^31 x 1 dà `ffffffff`. Tutti i modelli e noi: gli stessi.
- B-8: `icg1` e `icg2` sono la stessa cella; il latch cambia solo a clock basso, quando l'uscita è 0.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- 210 file di circuito, scritti da me (alcuni sono varianti dello stesso), quasi tutti giudicati con `FRONT_PLAIN=all`; più 180 circuiti a caso (`gguard.py`) sulle letture protette da `?:`, `&&`, `||` (il pezzo `given` dell'ultima modifica): nessuna nota mancante vera (le 2 segnate MISSING hanno la maschera sempre 0), 6 note di troppo su forme rare.
- Codice da progettista: UART su APB, registri AXI, arbitri, FIFO a due clock, celle di clock, piccoli processori, SHA-256, AES, Keccak, CRC, ECC, cache, CAM, ROB, crossbar, Viterbi, SPI, divisore, filtro FIR, interfacce, struct, enum, latch, reset. Nessun valore sbagliato, nessun guasto, nessun tempo di minuti (il più lento 38 s).
- Il confronto con Icarus sui circuiti di `a1` e `a3` e su cinque di `a2`: dove Icarus legge il file, uguale o con una nota.
- La causa di B-1 (corretta in una copia, l'errore si vede) e la fermata di prima per B-3 (rifatta con il codice di `base`).

NON verificato:
- Le correzioni proposte, tranne quella di B-1 e solo sui suoi quattro circuiti. Nessuna è stata provata sui casi noti.
- Le fermate su `whil` (un `do while` con `continue`), `enum2` (`.name()` confrontato con una stringa) e `upstruct` (struct non impacchettata): la prima e la terza sono nel piano, la seconda non l'ho trovata ed è rara. Non le conto.
- `scale.py`, `mutants.py`, `variants.py` e i generatori già pronti: non li ho lanciati.
- Le note di B-6, B-7 e B-8 su codice di altri: viste solo sui miei circuiti.

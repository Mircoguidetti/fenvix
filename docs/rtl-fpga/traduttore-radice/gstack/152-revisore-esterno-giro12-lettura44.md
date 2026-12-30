> **Quarantaquattresima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `21c64645`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 345-350).

NON PULITO: 0 CRITICO, 4 ALTO, 0 MEDIO, 1 BASSO, 0 AVVISO

Lettura 44, lettore b. Commit 21c64645. Prove in `findings/`, attrezzi in `tools/`.

| N. | Voto | Che cosa | Dove | Nato con l'ultima correzione? |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Porta di clock (o di reset) che è un elemento di un array, `input clk [N]`: il traduttore la riconosce come clock e poi la perde. I registri non si scrivono mai, senza fermata e senza avviso; il giudice dice DIFFERENZA | `netlist.py` `clocks_of` (2460), `Netlist.__init__` (107) | no, c'è anche in `base` |
| F2 | ALTO | Due risposte di Verilator senza avviso: lista con un livello che non cambia mai e un fronte legato a una costante. Verilator normale 5, noi 0 | `netlist.py` riga 188, `quiet` | no |
| F3 | ALTO | Avviso vero tolto: una copia di un `generate for` che si muove toglie l'avviso alla copia ferma | `netlist.py` `lost_starts`, `awake` (616-619) | **sì**: `beb79f9c` aveva l'avviso |
| F4 | ALTO | Tabella `case` da 4.096 posti letta da 8 corsie: oltre 3 GB (MemoryError) o 42 s e 3 GB; cresce con il quadrato dei posti | `graph.py` `_values_of` (593-607) | no |
| F5 | BASSO | Un file di registri scritti per nome (`r0 ... r511`) con un `case`: il tempo cresce con il quadrato (128: 0,7 s; 256: 2,5 s; 512: 9 s e 1 GB) | `schedule.py` `done` (75) | no |

## F1. Clock in un array di porte (ALTO)

`findings/ua4.sv`:

    module ua4 #(parameter N=1)(input logic clk [N], input logic [7:0] d [N], output logic [7:0] q [N]);
     for (genvar i=0;i<N;i++) begin : g always_ff @(posedge clk[i]) q[i] <= d[i]; end
    endmodule

    $ python3 -I check.py findings/ua4.sv ua4 -
    DIFFERENZA tick 1: output q[0]: ours 0x80, Verilator 0x0 ... (498 in all)
    $ python3 tools/ua4_run.py        (la nostra rete da sola, un fronte dopo l'altro, con il clock che lei stessa ha trovato)
    clocks {'clk[0]'} notes []
    after edge 0 d 1 q 0 ... after edge 7 d 120 q 0

Lo stesso con due clock (`ua1`), un clock normale e uno nell'array (`ua2`), un clock scelto fra due (`p4`), un array a due dimensioni (`p5`), e con **un clock normale e due reset asincroni in un array** (`p1`: `input rst_n [2]`; 159 differenze).
Valore giusto: `ua1` compilato a mano con Verilator normale, `-O0`, `-O3`, `--public-flat-rw` (`tools/vm.sh findings/ua1.sv ua1 findings/ua1.cpp`): tutti e quattro danno `d=1 q=1`, `d=2 q=2`, `d=3 q=3`.

Causa: `clocks_of` restituisce il nome dell'elemento (`clk[0]`). `Netlist.__init__` cerca i clock per nome di porta (`clk`), non lo trova, non dice niente e lo tratta come un dato: il periodo dato va perso e la rete guarda il livello prima del fronte, che è sempre 0. A mano non si rimedia: `ck[0]=2` dà "not an input", `ck=2` dà "wider than one bit".
Anche il banco tratta `ck[0]` come clock e come ingresso a caso insieme (`bench.py` 726 filtra `ck`, non `ck[0]`).
Contro-prova: con `- clk=2` (gli elementi restano dati) `ua2` e `p1` danno 0 differenze: la logica è giusta, si perde solo il clock.
Correzione provata: in `clocks_of` tenere solo i nomi che sono porte (`{source[x] for x in found if x in source}`), come succede già per `input [1:0] ck`. Con questa `ua1`, `ua2`, `ua4`, `p1`, `p4`, `p5` danno 0 differenze, provate per tutti gli stati, e `p2` (nomi `\clk[0] `) resta giusto. In più conviene fermarsi se un clock dato non è fra gli ingressi.
Perché non CRITICO: il giudice lo vede sempre. Senza il giudice il valore è sbagliato in silenzio.

## F2. Un livello fermo e un fronte legato a una costante (ALTO)

`findings/o3.sv` (il caso più vicino a codice vero: un reset non usato, legato a 0):

    module kk(input w, rst, output logic [7:0] y); always @(posedge rst or w) if (rst) y = 1; else y = w ? 9 : 5; endmodule
    module o3(input a, output [7:0] y0); wire w = a & ~a; kk u0(w, 1'b0, y0); endmodule

    $ FRONT_PLAIN=all python3 -I check.py findings/o3.sv o3 -
    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y0: ours 0x0, Verilator 0x5 (310 in all)
    $ bash tools/vm.sh findings/o3.sv o3 findings/o3.cpp
    [normale] 5 5 5 5 5   [-O0] 0 0 0 0 0   [-O3] 5 5 5 5 5   [--public-flat-rw] 0 0 0 0 0   [-O0 --public-flat-rw] 0 0 0 0 0

Uguale in `n1.sv`, `n2.sv`, `m5.sv` (`always @(w or posedge z) y = 5;` in un modulo con `z` legato a 0). È il punto 246 della CONSEGNA visto attraverso una porta: `m4.sv`, lo stesso processo scritto nel modulo più alto, ha l'avviso.
Causa: `quiet` (riga 188) vuole che **tutti** i segnali della lista siano `CHANGED`; un `posedge` di una costante basta a farlo saltare.
Correzione provata: `any(s.kind == "CHANGED" ...) and not any(self.moves(s) ...)`. Con questa `n1`, `m5` e `o3` hanno l'avviso.

## F3. L'avviso tolto alla copia sbagliata (ALTO, nato con beb79f9c..HEAD)

`findings/n3.sv`:

    module n3(input a, b, output logic [7:0] y [2]);
     wire w = a & ~a, z = 0; wire [1:0] s; assign s = {b, w};
     for (genvar i=0;i<2;i++) begin : g always @(s[i] or posedge z) y[i] = 5; end
    endmodule

    HEAD:     DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y[0]: ours 0x5, Verilator 0x0 / ... y[1] ... (306 in all)
    beb79f9c: VERILATOR HA DUE RISPOSTE: ... NOTE a process whose signals never change ... with -O0 it never runs: line 3

`tools/vm.sh`, y[0] e y[1] nelle cinque valutazioni: normale, `-O3` e `--public-flat-rw` `55 55 55 55 55`; `-O0` `0 0 0 5 5`, cioè y[0] resta 0 per sempre.
Causa: `awake` è un insieme di posti nel testo (`loc`), e le copie di un `generate for` hanno tutte lo stesso posto. Basta una copia che si muove (`s[1] = b`) per dire che si muovono tutte.
Correzione: confrontare la copia (posto e variabili scritte), non solo il posto. Provato: togliendo `n["loc"] not in awake` l'avviso torna, ma torna anche l'avviso falso che quella riga voleva togliere.

## F4. Tabelle `case` grandi: tempo e memoria (ALTO)

Una sigmoide in un `case` con un indice di 12 bit, una copia per corsia, come nelle unità di attivazione dei chip AI. `tools/prof.py FILE TOP` (tempo del processore, tetto di 3 GB):

| Circuito | Traduzione | Memoria |
| --- | --- | --- |
| `big/lut_4096_1` | 2,5 s | 460 MB |
| `big/lut_4096_2` | 7,3 s | 826 MB |
| `big/lut_4096_4` | 20,5 s | 1.568 MB |
| `big/lut_4096_8` | **MemoryError** oltre 3 GB (una prova prima, fermata a 100 s, non aveva finito) | > 3 GB |
| `big/h1_1024`, `h1_2048`, `h1_4096` (funzione letta da 8 corsie) | 1,5 / 5,5 / **42 s** | 251 / 835 / **2.979 MB** |

Con 16 corsie non ho misurato: a occhio, dal conto qui sopra, servono circa 6 GB. Quando Verilator ne fa da solo una tabella non c'è problema (`lut_2048_8`: 0,3 s; `fl_1024_16`: meno di 0,1 s); con 4.096 posti, e in `h1_1024`, non la fa.
Causa: `_values_of` tiene per ogni `mux` della catena l'insieme di tutti i valori possibili, fino a 4.096 (`MAX_PLACES`): 4.096 passi per 2.000 valori in media, per ogni corsia. In più `extract` ripercorre la catena per ogni corsia.
Correzione provata in parte: rinunciare quando l'unione dei due lati di un `mux` supera 256 valori. `lut_4096_4` scende a 472 MB, `lut_4096_8` finisce in 19,5 s con 905 MB. Il tempo resta più che proporzionale alle corsie: va guardato `extract`/`inner`. Non ho rifatto le prove del progetto con questa modifica.
Il piano (sezione 3) parla di tabelle costanti lette in troppi posti e di calcoli con migliaia di passi uno dentro l'altro come **fermate**; questa non si ferma, consuma. `scale.py` ha la famiglia `case` solo fino a 800 posti e una sola lettura.

## F5. Registri per nome in un `case` (BASSO)

`big/j2_128`, `j2_256`, `j2_512`: 0,7, 2,5 e 9 s; 124, 313 e 1.004 MB. Uguale in `base` (9,2 s). `Schedule.done` guarda per ogni registro tutti i posti del processo. 512 registri scritti a uno a uno sono pochi casi reali, per questo BASSO.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (circa 700 circuiti, quasi tutti con `FRONT_PLAIN=all`):
- `tools/gq_spots.py`, 175 circuiti giudicati (`FRONT_WIDE=4`), più 21 rifiutati da Verilator per un mio errore nel generatore: banchi e righe scelti da un indice con pochi valori, letti e riscritti, con `=`, `<=`, `if`, `case`, `break`, `continue`, `+:`, `-:`, intervalli che salgono o non partono da 0. Mai una differenza: `spots`, `values_of` e `leave` reggono.
- `tools/gq_big.py`, 19 circuiti con vettori veri da 384 a 1.152 bit, senza `FRONT_WIDE`: nessuna differenza.
- `tools/gq_vec.py`, circa 150: un bit di un vettore d'ingresso o un campo di una struttura che fa partire processi (la regola nuova `plain` in `blind`): nessuna risposta doppia senza avviso.
- `tools/gq_tie.py`, circa 280: copie di un modulo con ingressi legati a costanti o a segnali fermi: nessuna. F2 e F3 li ho trovati leggendo il codice, non con questo generatore.
- A mano circa 80: compressione, crossbar, coda di riordino, istogramma, CAM, moltiplica e somma in virgola mobile, anello di nodi, matrice sistolica, finestra di convoluzione, unità vettoriale, 20 forme del linguaggio. Valori giusti, e tempi buoni tranne F4 e F5.
- Con Icarus 7 circuiti confrontati, tutti uguali; altri 3 non girano su Icarus.
- `misread.py` su 5 circuiti: 3 finiti, nessuno sbaglio scusato; 2 fermati dal mio limite di 45 s.
- Le correzioni provate sono state tolte: `repo/` è come il commit.

**Non verificato**:
- `proof.py` l'ho usato, non l'ho riletto riga per riga; `unseen.py`, `blind.py` e `starts.py` non li ho lanciati.
- Le note nuove di `standard.py` (`given_there`, `as_written`, `brought`, `anywhere`, `unsigned_numbers`): lette, senza un generatore mio. Nessun AVVISO cercato in modo sistematico: lo 0 in cima vuol dire solo che non ne ho incontrati.
- Griglie sopra 32x32 e matrici con un'istanza per cella: 16x16 misurata (9,6 s di traduzione con la macchina carica); 32x32 non ha finito nei 45 s che le ho dato, compreso il tempo di Verilator, quindi non dico niente.
- I tempi sono presi con altri lavori sulla stessa macchina: per questo do il tempo del processore dove conta.

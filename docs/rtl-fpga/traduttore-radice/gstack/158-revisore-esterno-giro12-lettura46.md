> **Quarantaseiesima lettura del giro 12 (30/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `b9720075`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 358-362).

NON PULITO — 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO, 4 AVVISO (provati)

Lettore B, quarantaseiesima lettura. Nessun valore sbagliato rispetto a Verilator, nessuno sbaglio scusato dal giudice. L'ALTO è di tempo e memoria: due circuiti da 32 non si traducono con 3 GB.

## Tabella dei rilievi

| N. | Voto | Cosa | Circuito | Nato quando |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Un arbitro 32x32, o "prendi il primo posto libero" con 32 richieste, scritto con un array normale di bit (`logic g [N][N]`, `logic taken [N]`): la rete cresce circa come N alla quarta e la traduzione finisce la memoria (3 GB). Lo stesso circuito con i bit in un vettore si traduce in 12-17 s di CPU | `findings/u/ix32.sv`, `findings/u/tk32.sv` | c'era già; è la stessa famiglia della causa 353, chiusa solo in parte |
| 2 | AVVISO | In una funzione, `if (c) s[i+1] = a; else s[i+1] = b;` in un ciclo: l'avviso sulla scrittura oltre la fine è sparito | `findings/f5.sv`, `f6.sv`, `f2.sv`, `f4.sv`, `findings/g/g_*_fn.sv` | nuovo: con `turns.py` |
| 3 | AVVISO | In una funzione, `if (m[k++]) s[k] = ...`: stesso avviso perso, per un'altra causa | `findings/a2.sv`, `findings/f1.sv` | nuovo: con `turns.py` |
| 4 | AVVISO | `$signed(32'(v)) * q` (anche `<`, `/`, `>>>`) con un vettore di vettori con il segno: l'avviso "Verilator ha dimenticato il segno" è sparito | `findings/b3r.sv`, `findings/b1r.sv` | nuovo: con `KEEPING` in `standard.py` |
| 5 | AVVISO | `if (c) m[3'(n)] <= a; else m[n] <= b;`: manca l'avviso sull'indice troppo largo del secondo ramo | `findings/h2.sv` | c'era già |
| 6 | BASSO | Avviso falso su codice comunissimo: `parameter INIT = 1'b0` a cui si dà `1'b1` | `findings/s/p2.sv` | c'era già |

Comandi: `tools/ck.sh FILE TOP CLOCK` è `check.py` con `FRONT_PLAIN=all`; `tools/ckb.sh` è lo stesso sulla versione di prima (`base/`); `tools/tr.sh FILE TOP` fa solo traduzione e avvisi, con il limite di 3 GB, e stampa il tempo di CPU. I file vanno dati con il percorso intero.

## 1. ALTO: tempo e memoria con array normali di bit scritti a un posto che cambia

`ix.sv` è un arbitro di un crossbar in un `always_comb`: un giro in cui ogni uscita sceglie, uno in cui ogni ingresso sceglie, ognuno a partire da un puntatore. `tk.sv` è più semplice: ogni richiesta prende il primo posto libero a partire da quello che preferisce. `iz32` e `tq` sono gli stessi due circuiti con i bit in un vettore (`logic [N-1:0] g [N]`, `logic [N-1:0] taken`).

| Circuito | N | Nodi | CPU, traduzione + avvisi | Memoria |
| --- | --- | --- | --- | --- |
| `ix8` | 8 | 15.444 | 0,9 + 1,5 s | 84 MB |
| `ix12` | 12 | 71.262 | 3,7 + 5,6 s | 277 MB |
| `ix16` | 16 | 215.463 | 10,6 + 8,4 s | 719 MB |
| `ix32` | 32 | - | **MemoryError** dopo 86 s di CPU | limite di 3 GB |
| `iz32` (vettori) | 32 | 70.552 | 8,6 + 8,1 s | 254 MB |
| `tk8` | 8 | 4.501 | 0,5 + 0,5 s | 41 MB |
| `tk16` | 16 | 82.597 | 6,1 + 3,9 s | 188 MB |
| `tk32` | 32 | - | **MemoryError** dopo 131 s di CPU | limite di 3 GB |
| `tq` (vettore) | 32 | 12.840 | 4,1 + 7,8 s | 199 MB |

    $ tools/tr.sh findings/u/ix32.sv ix32
      File ".../front/graph.py", line 338, in touches
    MemoryError
    real 1m56.648s   user 1m26.490s
    $ tools/tr.sh findings/u/tk32.sv tk32
    MemoryError
    real 3m4.196s    user 2m10.808s

Altri due con lo stesso difetto: `al.sv` (due giri e i bit "già preso", 24 porte) finisce la memoria; `al16.sv` (16 porte) dà 355.126 nodi e 1,1 GB. Il numero dei nodi pesa anche dopo: `ix8` ha 15.444 operazioni per un arbitro 8x8, e `check.py` ci mette 73 s di CPU.

**Causa.** `all_written` in `execute.py` (riga del `while end < len(log) and (a := g.value(...)) is not None`) si ferma alla prima scrittura a un posto che cambia. Tutte le scritture dopo restano nella coda, e `element` le rimette in fila con `after` a ogni lettura: N² letture per N² scritture. La causa 353 ha corretto solo le scritture a posti fissi. In più `choose` sceglie fra tutte le parole dell'array anche quando l'indirizzo può essere solo una riga o una colonna.

**È già scritto nei limiti?** Solo in parte. La sezione 3 di PIANO.md, parlando di vettori sopra 512 bit e di righe larghe, dice che resta lento un processo che "scrive a un posto fra molti possibili". Qui l'array di `tk32` ha 32 bit, i posti sono 32, e non è lento: non finisce. Lo stesso capoverso dice che un ciclo doppio con `break` da 32x32 è lento per colpa di Verilator: `ix.sv` non ha `break`.

**Correzione che farei.** In `all_written`, quando i posti possibili di una scrittura sono pochi (`lowest`/`highest`, `steady`, `values_of`), trasformarla in una scrittura con condizione su ognuno e andare avanti; in `choose`, guardare solo i posti possibili. L'ho provata in una copia: `ix8` con il `break` (`iv8.sv`) passa da 15.444 a 5.589 nodi. La mia prova però rifà i valori a ogni lettura (credo perché la chiave di `covered` contiene il percorso; non l'ho misurato) e a 16 non è finita in circa 100 s: i valori vanno tenuti, non rifatti. Aggiungere a `scale.py` le due forme con array di bit.

## 2. AVVISO: `turns.py`, un `if` con i due rami che scrivono allo stesso indice

    function automatic [3:0] f(input [3:0] v);
      logic [3:0] s; s = 4'd0;
      for (int i = 0; i < 4; i++)
        if (i < 2) s[i + 1] = v[i];
        else       s[i + 1] = ~v[i];     // con i = 3 scrive s[4], che non c'è
      return s;
    endfunction

    $ tools/ck.sh findings/f5.sv f5
    f5.sv | 0 differenze (... proved for all the states)          <- nessun avviso
    $ tools/ckb.sh findings/f5.sv f5                                 (versione di prima)
    ... NOTE an index with more bits than it needs: a write past the end goes to another element ... line 6
    $ other_simulator.py findings/f5.sv:f5
    DIFF f5.sv | z at tick 1: Icarus 8, ours 9

Per lo standard una scrittura fuori non fa niente, quindi `s[0]` resta 0 (Icarus: 8). Tutti i modelli di Verilator, e noi, scrivono in `s[0]` (9). Con Icarus succede uguale con `logic s [0:3]`, `[0:3]`, `[2:-1]` e `[3:0][1:0]`; con un campo di una struct Icarus non legge il circuito, ma l'avviso manca lo stesso. Negli `always_comb` l'avviso c'è.

**Causa.** Verilator unisce i due rami in `s[i+1] = c ? a : b` e tiene il posto nel testo del **primo** (si vede con `tools/dbg2.py`: tutte e quattro le scritture arrivano a `wraps` con il posto del primo ramo). `turns.fits` giudica i due indici da soli: il primo sta sempre dentro, e `wraps` (`execute.py`, riga con `turns.fits(self.tree).get(n["loc"])`) guarda solo quello.

**Correzione, provata in una copia.** In fondo a `Turns.run`, per ogni `IF` con l'`else`: se un indice scritto in uno dei due rami non sta sicuramente dentro, nessuno di quelli dei due rami lo è. Gli avvisi tornano in tutti i casi qui sopra. Così com'è aggiunge qualche avviso non necessario (`turn`, semi 900001-900002, 120 circuiti: da 13 a 20); limitarla ai due rami che scrivono la stessa variabile dovrebbe toglierne.

## 3. AVVISO: `turns.py`, un `k++` dentro la condizione di un `if`

    for (int i = 0; i < 4; i++) begin if (m[k++]) s[k] = v[i]; end     // k arriva a 4

    $ tools/ck.sh findings/a2.sv a2     -> 0 differenze, nessun avviso
    $ tools/ckb.sh findings/a2.sv a2    -> NOTE an index with more bits than it needs ... line 6
    $ other_simulator.py ... a2.sv:a2   -> DIFF | y at tick 9: Icarus 0, ours 1

**Causa.** `Turns.once` serve a fare `k++` una volta sola per istruzione, ma si svuota solo negli assegnamenti. In un `if` il risultato del primo giro vale per sempre: `k` resta 1. **Correzione, provata:** svuotare `self.once` all'inizio di ogni istruzione (`Turns.statement`).

## 4. AVVISO: il segno dimenticato di un vettore di vettori, dentro `$signed(...)`

    module b3r (input signed [1:0][7:0] v, input signed [31:0] q, output [31:0] lt, output [7:0] e);
      assign e = v[0];
      assign lt = $signed(32'(v)) * q;

    $ tools/ck.sh findings/b3r.sv b3r -    -> 0 differenze, nessun avviso
    $ tools/ckb.sh findings/b3r.sv b3r -   -> NOTE a cast of a whole vector of vectors that is declared with a sign ... line 3
    $ other_simulator.py ... b3r.sv:b3r    -> DIFF | lt at tick 1: Icarus add01d80, ours aa101d80

`v` ha il segno, quindi `32'(v)` lo allarga con il segno; Verilator mette degli zeri. `b1r.sv` mostra lo stesso con `<`, `>>>` e `/`.

**Causa.** In `unsigned_` (`standard.py`) la regola nuova `KEEPING` dice "qui il segno c'è ancora" per quello che sta sotto un `MULS`, `LTS`, `DIVS`, `SHIFTRS`. Ma l'`EXTEND` senza segno che Verilator mette sopra `v` ha lo stesso posto nel testo di `v`, e così `v` risulta a posto. **Correzione, provata:** non aggiungere a `right` il posto di un nodo `EXTEND`.

## 5. AVVISO: due scritture unite, e l'avviso del secondo ramo si perde

    if (c) m[3'(n)] <= a;       // n ha 4 bit, m ha 8 posti
    else   m[n]     <= b;

    $ tools/ck.sh findings/h2.sv h2       -> 0 differenze, nessun avviso (anche nella versione di prima)
    $ other_simulator.py ... h2.sv:h2     -> DIFF | q at tick 39: Icarus ec, ours 28

Con un vettore al posto della memoria (`h1.sv`; `h3.sv` a rami scambiati) l'avviso c'è. **Causa (dedotta, non seguita passo per passo):** la stessa del rilievo 2. Tagliati gli indici, i due rami sono uguali, Verilator li unisce (nella rete resta una scrittura sola) e resta il posto del primo; `wraps` cerca in `standard.cuts` solo quello. **Correzione (non provata):** in `cuts`, per un `if` i cui rami scrivono la stessa variabile, dare a ognuno dei due posti gli indici di tutti e due.

## 6. BASSO: avviso falso su un parametro da 1 bit

    module cff(output reg q, input d, c, r); parameter INIT = 1'b0; ...
    cff #(.INIT(1'b1)) ff(q, d, clk, rst);

    $ tools/ck.sh findings/s/p2.sv p2
    ... NOTE a parameter without a type that is given a value of another width or sign: ... Verilator (and this circuit) may keep 32 bits: line 2

La larghezza e il segno sono gli stessi. Ho provato 11 valori di partenza per 3 valori dati (`findings/s/p5.sv`, `tools/p5.py`): Verilator è diverso dallo standard solo quando il valore dato è uguale a quello di partenza, e per quello c'è già un altro avviso. **Causa:** `wider` in `standard.py`, riga 1920, dice sì a ogni costante che comincia con `1'`. **Correzione:** togliere la riga; provata, l'avviso falso sparisce e in `casi/expressions/untyped_override.sv` quello giusto resta.

## Cosa ho verificato

- **Circuiti scritti a mano come li porterebbe un cliente**, circa 50, quasi tutti giudicati contro tutti i modelli di Verilator (anche `-O0`): FIFO con due clock, FIFO di 6 posti, arbitri, RISC-V, cache LRU, sommatore in virgola mobile, bf16, router con interfacce, matrice sistolica, APB, ponte AHB-APB, UART, ECC, BIST, clock spenti con latch, registri fatti di latch, passaggi fra due clock, JTAG, divisore, moltiplicatore di Booth, controllore di memoria, istogramma, interfacce con il clock dentro, `bind`, tabelle fatte con `$sin`, reorder buffer, scheduler, compattatore, SHA-256, ordinatore, Viterbi. Nessun valore diverso.
- **182 righe con la stessa cosa scritta in due modi** (`pairs1.txt`-`pairs4.txt`, `tools/pairs.py` e `pairs_seq.py`): espressioni, tipi, scritture, registri, istanze. Una decina non si legge (Verilator la rifiuta, o ci si ferma). Nelle altre, dove le due forme erano diverse senza avviso, ho ricontrollato a mano: era sbagliata la mia seconda forma.
- **Funzioni a caso con cicli** (`tools/turn2.py`, `turn3.py`): circa 900 circuiti, nessun avviso mancante. Non hanno trovato i rilievi 2 e 3: li ho trovati leggendo il codice.
- **Indici con cast a una misura con un nome** (`tools/named2.py`, anche con due copie del modulo): circa 400 circuiti, nessun avviso mancante.
- **Segnali che non cambiano mai**: 53 espressioni in 9 tipi di processo (`tools/still.py`); uno dei 9 si ferma. Dove Verilator ha due risposte l'avviso c'è.
- **Il giudice.** `misread.py` su 20 circuiti miei, di solito 6 sbagli ciascuno: nessuno scusato. `unseen.py` su 12 circuiti miei: visti tutti quelli che cambiano qualcosa, tranne uno in `t2` ("the level of a clock is forgotten"), che lo strumento stesso dichiara senza differenze in 2.000 tick.
- **Tempi della sola traduzione** (tempo di orologio, macchina carica): AES, CRC su 512 bit, CAM da 128, decodifica con 300 casi, macchina a 400 stati, 600 FIFO in fila, matrice 32x32 di moltiplicatori, crossbar 32x256 bit: tutti sotto i 50 s.

## Cosa NON ho verificato

- I file di ChiBench, le corse lunghe del progetto, l'elenco intero dei casi noti.
- Il giudizio di `ai/xbar.sv` (crossbar 16x128): `check.py` non è finito in 95 s, l'ho solo tradotto. Lo stesso per i circuiti di `findings/t` e `findings/u` non nominati sopra.
- La correzione del rilievo 5 e una correzione completa del rilievo 1. Le altre le ho provate solo sui circuiti citati e su pochi semi di `standard_check.py turn`.
- `mixed.py`, `schedule.py` e i circuiti con tre o più clock: solo qualche circuito.
- Una mia prova iniziale (`turn2.py` senza limite di memoria) ha fatto crescere un `verilator_bin` fino a 12 GB, e il sistema l'ha chiuso: può aver disturbato le misure degli altri lettori verso le 14:40. Dopo ho messo il limite.
- Prima di scrivere questo rapporto non ho letto quelli in `gstack/`; ho letto parti di CONSEGNA.md e PIANO.md.

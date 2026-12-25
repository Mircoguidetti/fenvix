> **Decima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `12ba1816`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. A1 corretto con un avviso. A2 e A3 corretti insieme: le prove del revisore ora dicono "diverso". M1 corretto. B1: l'avviso ora lo dice, ed è fra i limiti. B2 scritto fra i limiti.

NON PULITO: 0 CRITICO, 3 ALTO, 1 MEDIO, 2 BASSO

Pre-Landing Review: 6 issues (3 critical, 3 informational). Revisore A, giro 12, decima lettura. Skill gstack `review`, "full review" con `--all-specialists`.
Gate edits: none: sola lettura, nessuna modifica al codice in esame.

| N | Voto | Dove | Che cosa succede |
|---|---|---|---|
| A1 | ALTO | `front/execute.py:212`, `PIANO.md:114` | Numero più piccolo diviso -1 dentro un processo che Verilator trasforma in tabella: noi 0, il Verilator normale, `-O3` e quello con le variabili pubbliche 0x80000000. Nessuna NOTA. Danno 0 solo `-O0` e `-fno-table` |
| A2 | ALTO, nato con l'ultima modifica | `front/check.py:131` | Il giudice butta via una differenza vera che si vede solo con il seme 9: esito `same`, 14 prove su 14. Il giudice di prima diceva `different`, 14 su 14 |
| A3 | ALTO, nato con l'ultima modifica | `front/check.py:166`, `front/netlist.py:212` | Un'uscita tradotta male diventa `no witness` solo perché nello stesso processo c'è un'altra uscita con un errore noto di Verilator. Su quell'uscita Verilator ha ragione. `no witness` non è tra gli esiti falliti |
| M1 | MEDIO | `front/tree.py:99`, `front/netlist.py:169` | NOTA falsa "una divisione di un valore per sé stesso" su `a / four`, con `four` filo costante. Nella prova `n02.sv` copre il difetto A1: l'esito diventa "due risposte" con avviso |
| B1 | BASSO | `front/execute.py:574` e `597`, `PIANO.md` §3 | Una scrittura oltre la fine di un vettore largo rovina in Verilator anche le altre variabili. La NOTA parla solo del vettore scritto |
| B2 | BASSO | `front/bench.py` | Il giudice è lento su un vettore di 1.024 bit: più di 100 s, la traduzione ne prende 1 |

Tutti i comandi si danno da `findings/`, dopo `. ../tools/env.sh` (`F` = cartella `front`, `A` = la mia cartella).

## A1 (ALTO): il numero più piccolo diviso -1, senza avviso

Circuito `findings/c06.sv`:

    module c06(input clk, input [2:0] a, output reg signed [31:0] t);
      always @(posedge clk) begin t <= 32'sh80000000 / (a[0] ? -1 : 2); if (a[1]) t <= 32'sh80000000 / (a == 3 ? -1 : 7); end
    endmodule

Comando: `python3 -I $F/check.py c06.sv c06 - clk=2`

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output t: ours 0x0, Verilator 0x80000000 / tick 0: register c06.t: ours 0x0, Verilator 0x80000000 (501 in all)

Verilator da solo, con un programma mio (`tools/direct.sh`, `tools/c06.cpp`), per a=1, 3 e 5:

| Modello | Valore |
|---|---|
| normale, `-O3`, `--public-flat-rw` | 80000000 |
| `-O0`, `-fno-table` | 00000000 |

- **Altri due circuiti:** `h03.sv` è la forma più naturale, un `case` in `always_comb` che sceglie i numeri. `h02.sv` è lo stesso a 64 bit. Stesso esito.
- **Perché:** un processo con pochi bit di ingresso diventa una tabella, calcolata da Verilator mentre compila. Lì il risultato è 0x80000000. Il C++ che gira dà invece 0. `execute.py:212` scrive l'avviso solo quando i due numeri sono costanti.
- **Documento falso:** `PIANO.md:114` dice "con numeri che cambiano Verilator dà 0 in ogni modo, e noi con lui". Non è vero.
- **Perché non CRITICO:** `-O0` dà il nostro valore, quindi Verilator ha due risposte.
- **Quanto è facile trovarlo:** 6 riduzioni simili, dove Verilator non fa la tabella, danno 0 differenze.
- **Correzione:** NOTA quando una `DIVS` di 32 o 64 bit c'è nell'albero `active` e manca nell'albero `cast` di un modello con ottimizzazioni. Correggere la riga 114.

## A2 (ALTO): il giudice butta via una differenza vera

`check.py:131`, dentro `without`:

    if found and undefined and clean: same = {...outputs_of(folder, True)}; found = [x for x in found if (x[0], x[2], x[4]) not in same]

- **Perché:** `clean` si decide con i semi 3, 5 e 7. `outputs_of` usa i semi 3 e 9. Una differenza che si vede solo con il seme 9 c'è anche nel primo modello, quindi viene tolta come "valore non definito".
- **Prova:** circuito `findings/j01.sv`. `q` ha un errore noto di Verilator (378 valori non definiti). `y = r ^ e` non c'entra. Ho messo un errore in `y` nella traduzione, solo per una coppia (d, e) che dà il seme 9 e non gli altri.
- **Comando:** `python3 -I ../tools/s9b.py $F run 137,184 0,55 ...`

| Giudice | Esito |
|---|---|
| HEAD | `same` 14 su 14 |
| 73232a88 | `different` 14 su 14 (`tick 0: output y: ours 0xb9, Verilator 0xb8`) |

- **Limite della prova:** l'errore l'ho messo io, non viene dal traduttore. Ho anche spento `bench.aimed`, che suggerisce al banco i numeri scritti nel circuito.
- **Correzione:** togliere una differenza solo se con il seme 9 il primo modello, seguito nello stato, non la mostra. Provata in una copia: la differenza non si perde più, ma l'esito diventa `no witness` 12 volte su 12, per A3. Vanno corretti insieme.

## A3 (ALTO): "nessun testimone" copre un valore sbagliato dove Verilator ha ragione

Circuito `findings/a3w.sv`:

    module a3w(input clk, input [15:0] a, input [15:0] b, input [4:0] i, input [7:0] d, input [7:0] e, output reg [31:0] q, output reg [7:0] y);
      always @(posedge clk) begin q <= (~32'(a < b)) >> i; y <= d + e; end
    endmodule

`tools/a3.py` cambia un bit di `y` nella traduzione ogni volta che `d[0]` è 1. Comando: `python3 -I ../tools/a3.py $F $PWD/a3w.sv a3w`. Il giudice è quello di HEAD, senza modifiche.

| Circuito | HEAD | 73232a88 |
|---|---|---|
| `a3w`: `q` e `y` nello stesso processo | `no witness` | `different` |
| `j01`: `q` e `r` nello stesso processo | `no witness` | `different` |
| `a3v`: due processi separati | `different` | `different` |

Testo di HEAD: `no witness DIFFERENZA tick 0: output y: ours 0x1, Verilator 0x0 (168 in all ...)`.

- **Perché è sbagliato:** `y` è `d + e`. Nessun modello di Verilator la sbaglia. Eppure le parole dell'esito sono "NESSUN MODELLO DI VERILATOR DÀ IL NOSTRO VALORE, E TUTTI HANNO UN ERRORE LÌ".
- **Causa:** `unwitnessed` usa `affected`, che lega tra loro tutte le variabili scritte dallo stesso processo.
- **Perché ALTO:** `no witness` non sta in `FAILED`. Il piano (riga 176) chiede di rifarlo a mano, e questo riduce il danno, ma l'esito indica la causa sbagliata.
- **I mutanti non lo vedono:** con `spoil` il ramo è spento (`and not spoil`).
- **Correzione (non provata):** seguire la singola assegnazione e non tutto il processo. Oppure contare `no witness` come fallito finché il conto a mano non è scritto.

## M1 (MEDIO): NOTA falsa "divisione di un valore per sé stesso"

Circuito `findings/n01.sv`: `wire [15:0] four = 4; assign s = a / four;`

    0 differenze (... NOTE a division of a value by itself, that Verilator has written as 1 before the tree is read, also for 0: line 3 (only with -O0))

- **Danno:** `n02.sv` è c06 con in più `s <= a / two` nello stesso processo. L'esito passa da "DUE RISPOSTE SENZA AVVISO" a "VERILATOR HA DUE RISPOSTE", con questa NOTA come unica ragione. Il difetto A1 resta coperto.
- **Causa:** `itself` conta ogni divisione sparita dall'albero, anche quelle diventate spostamenti.
- **Non succede con:** divisore costante su una porta (`n03.sv`), argomento di funzione (`n04.sv`), filo che vale 10 (`y03.sv`).
- **Correzione (non provata):** scrivere la NOTA solo se i due operandi in `linkwith` sono la stessa espressione.

## B1 (BASSO): la scrittura oltre la fine rovina le altre variabili di Verilator

Circuito `findings/w01.sv`: `v[p -: 42] = 0` su un vettore di 96 bit, e a parte `q <= d`.

    DIFFERENZA tick 1: output q: ours 0x7d0dd5da, Verilator 0x0 (127 in all; NOTE line 2: bits that may be written past the end of a vector)

- **Ha ragione il nostro valore:** `q` è una copia di `d`.
- **Verilator scrive fuori dalla sua memoria:** su `v15.sv` il modello si ferma con "stack smashing detected". Su `w02.sv` si ferma con "DIDNOTCONVERGE".
- **Che cosa manca:** la NOTA e il §3 del piano non dicono che possono cambiare anche altre variabili. Per gli elementi di array il piano lo dice.
- **Da dove viene:** 5 circuiti a caso con esito `different`. Tre (`pos_800400000`, `004`, `011`) li ho ridotti a questa causa. Gli altri due (`009`, `014`) hanno le stesse scritture, ma la causa non l'ho isolata fino in fondo.

## B2 (BASSO): giudice lento su un vettore di 1.024 bit

`findings/s02.sv`: `check.py` non finisce in 100 s, la traduzione prende 1 s. Il tempo va in `changing`, che prova un bit alla volta. Riguarda le prove, non chi usa il traduttore.

## Cosa ho verificato
- **Circuiti:** 117 file scritti a mano o ridotti, e circa 570 circuiti a caso del mio generatore (semi 800.0xx.xxx-800.4xx.xxx). Nessun CRITICO.
- **Circuiti a caso puliti:** 360 su 360 `same`. Quelli con forme dubbie: solo `same` o "due risposte" con NOTA, più i 5 di B1.
- **Grafo:** `test_graph.py`, 2.000 grafi e 50.000 espressioni, 0 errori.
- **Tempi:** `case` di 2.000 rami 16 s, AES 36 s, 400 registri di 128 bit circa 20 s in tutto. Nessun caso da minuti nel traduttore.
- **Documenti:** i numeri di `known.tsv` e dei generatori nel piano tornano. È falsa la riga 114.
- **Letti:** `check.py`, `cxx.py`, `tree.py`, `execute.py`, `graph.py`, `netlist.py`, `moment.py`, `schedule.py`, `mutants.py`, `bench.py` dalla riga 175, il piano, quasi tutta la consegna, il flusso di GitHub.

## Cosa NON ho verificato
- Le prime 174 righe di `bench.py` e la seconda parte del rapporto 46 non le ho lette per intero.
- La lista nota completa e le corse lunghe: vietate dalla pagina comune. I file di ChiBench dal posto 4.000 non li ho aperti.
- Quanto spesso A1 capita in circuiti di clienti: non ho un dato. In un circuito a caso (`tab_800100059`) è uscito da solo, nascosto da una NOTA che non c'entra.
- A2 e A3 sono provati con un errore messo da me. Non ho trovato un errore vero del traduttore coperto da loro.

## Passi della skill
- **Fatti da me:** controllo dello scopo, lettura della modifica intera, passata critica e informativa, `cross-cutting.md` (l'unico file in `specialists/`), verifica di ogni rilievo con un comando, confronto dei documenti.
- **Saltati perché scrivono fuori dalla mia cartella:** avvio e fine di gstack, telemetria, `gstack-review-log`, `gstack-gate-diff`.
- **Saltati perché usano servizi esterni:** `gh`, `git fetch`, commenti sulle pull request.
- **Saltati per ordine di chi mi ha lanciato:** altri agenti, compreso il revisore esterno (Codex non è installato), domande all'utente, correzioni del codice.

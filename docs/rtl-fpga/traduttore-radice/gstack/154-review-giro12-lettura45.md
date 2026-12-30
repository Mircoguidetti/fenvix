> **Quarantacinquesima lettura del giro 12 (30/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `6f59f27c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 352-356).

NON PULITO — CRITICO 0, ALTO 2, MEDIO 0, BASSO 1, AVVISO 2

Lettore A, quarantacinquesima lettura del giro 12, commit `6f59f27c`. Diff `21c64645..HEAD` di `front/`, poi il traduttore intero.
Nessuna modifica lasciata in `repo/` (le correzioni di prova sono state rimesse com'erano).

| N. | Voto | Che cosa | Dove nel codice | Circuito |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Due risposte di Verilator **senza avviso**: processo con una lista livello + fronte (`always @(x or posedge c)`) dove tutti e due non cambiano mai, se il segnale fermo viene da un registro o da un clock | `netlist.py` 449-457 (`stands`, `moves`), usati alla riga 189 | `findings/m/e3.sv` t31; `findings/m/e5.sv` t200, t201, t202 |
| A2 | ALTO | Tempo e memoria: l'allocatore di un crossbar 32x32 (due giri di arbitri nello stesso `always_comb`) prende 143 s e 3,9 GB, oltre il tetto di 3 GB del giudice | `execute.py`, `all_written` (il `while end < len(log)`) e `element` | `findings/w3.sv` con N=32 (`findings/w3_32.sv`) |
| V1 | AVVISO | Scrittura oltre la fine con l'indice convertito a una misura che non e' un numero scritto (`m[W'(n)] <= d`, `m[tipo_t'(n)]`, `m[$bits(t)'(n)]`): va in un altro elemento, senza avviso. Con `4'(n)` l'avviso c'e' | `standard.py` 2382-2385 (`cut`) | `findings/m/f4.sv`, `f6.sv`, `f7.sv` |
| V2 | AVVISO | `v[W'(u ^ x) +: 2]` con `u` e `x` con il segno: l'indice sotto zero scrive lo stesso, senza avviso. E' la correzione della lettura 44 chiusa a meta' (vale solo per `3'(...)`) | `standard.py` 2347 (`signed_source`) | `findings/m/f3.sv` t80, t86 |
| B1 | BASSO | Il testo di un avviso dice il falso: "i segnali non cambiano mai, con -O0 non parte mai", ma il segnale e' un registro o un latch, cambia, e con -O0 il processo parte | `netlist.py` 623 (`late`, che usa `moves`) | `findings/m/e2.sv` t22, t23, t27; `e1.sv` t06, t11 |

## A1 (ALTO) — avviso che manca su un processo i cui segnali non cambiano mai

Circuito (`findings/m/e5.sv`, t200):

    module s2(input x, c, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
    module t200(input clk, a, output logic [7:0] q [2]);
      logic r; always_ff @(posedge clk) r <= a;
      wire w0 = r & ~r; wire [1:0] s = {w0, r};
      for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(s[i]), .q(q[i])); end
    endmodule

Comando: `FRONT_PLAIN=all python3 -I check.py findings/m/e5.sv t200 -`

    DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output q[1]: ours 0x0, Verilator 0x5 (307 in all)

Uguale per t201 (`x` da un ingresso, `c` da `clk & ~clk`), t202 (tutto da `clk`) ed `e3.sv` t31 (da un ingresso che e' anche un clock).
Controllo fuori dal giudice, con un programma C++ mio sul circuito t31, valori `q[0]/q[1]` dopo i primi `eval`:

    []                      0:0/5 1:0/5 2:5/5 3:5/5
    [-O3]                   0:0/5 1:0/5 2:5/5 3:5/5
    [-O0]                   0:0/0 1:0/0 2:5/0 3:5/0
    [--public-flat-rw]      0:0/0 1:0/0 2:5/0 3:5/0

Il Verilator normale esegue il processo una volta all'inizio (5), `-O0` e le variabili pubbliche mai (0), noi 0: due risposte, e nessun NOTE.
Perche': la riga 189 chiede `stands(s)` per i fronti, e `stands` accetta solo foglie `"in"`. Un clock e' una foglia `"clock"`, un registro ha un altro nome: la risposta e' "no" e l'avviso cade. (Letto nel codice e visto stampando `moves`, `stands` e `quiet` per t31. Non ho una prova di un caso con un fronte in cui l'avviso esce.)
Trovato la prima volta dal generatore del progetto `ties`, seme 2000460022 (`findings/case_2000460022.sv`: "unwarned"): la prova era di 40 semi da 2000460000, fermata dal mio limite di 400 s prima della fine.
Correzione provata e poi tolta: in `stands` aggiungere `or self.quiet(s)`. Con quella t200, t201 e t202 danno "due risposte" con l'avviso, t205 resta "same" senza avvisi, e fra t30-t36 l'avviso esce anche su t36, che ha la stessa forma ma li' non e' visibile una differenza. Aggiungere solo `"clock"` alle foglie non basta: ho provato che chiude t31, ma t200 passa da un registro.

## A2 (ALTO) — 143 secondi e 3,9 GB su un allocatore di crossbar

`findings/w3.sv`: code per uscita, ogni uscita sceglie un ingresso (giro a turno), poi ogni ingresso sceglie un'uscita. Tutto in un `always_comb`, con `logic [N-1:0] g [N], a [N]`. 6 righe.
Comando: `bash tools/T.sh w3,N=16 w3,N=32` (tempo di processore):

    N=12:  translate  2,6  notes  1,5   181 MB    252.190 nodi
    N=16:  translate  6,3  notes  3,6   440 MB    732.130 nodi
    N=32:  translate 92,4  notes 50,2  3947 MB  6.651.832 nodi

Il giudice con i suoi limiti (`check.apart`, 480 s): `slow 475.4 more than 6 GB of memory` (secondo tentativo, dopo quello con 3 GB).
Non e' il circuito che e' grande per forza: Verilator lo prepara in mezzo secondo, e le stesse scelte con un arbitro per istanza (`findings/w9.sv`, N=32) prendono 12,5 s e 317 MB.
Perche': dopo `g[o] = '0`, le scritture di `g[o][..]` sotto un `if` non sono "sicure". `all_written` si ferma alla prima di queste, e ogni lettura `g[(ap[i]+k) % N][i]` rifa' tutte le altre (circa N per riga, per N righe): N x N letture per N x N scritture.
Correzione provata e poi tolta: nel `while` di `all_written` non fermarsi alla prima scrittura non sicura, ma unirla al valore del suo elemento con `after` (che tiene la condizione). Risultato:

    N=16:  translate 2,3  notes 1,5   198 MB   327.938 nodi
    N=32:  translate 5,6  notes 3,1   213 MB   269.304 nodi

e con N=4 il giudice dice `0 differenze ... proved for all the states`. Ho provato solo questo circuito con quella modifica: va rigiudicata sui casi noti e con `test_log.py`, `test_lanes.py`.
Dubbio onesto: la sezione 3 del piano dice "restano lenti" i processi che rileggono il vettore intero mentre lo scrivono, ma parla di vettori di piu' di 512 bit; qui le righe hanno 32 bit, quindi per me non e' una forma elencata. Se il progetto la considera elencata, il voto scende, ma A1 basta per l'esito.

## V1 (AVVISO) — `m[W'(n)] <= d`

`findings/m/f4.sv`, t90 (W = 4, `n` di 6 bit, 8 elementi). Scrivo 11 in `m[0]`, poi 22 con n = 8:

    Verilator normale, -O0, -O3, --public-flat-rw:  m[0]=22     (e noi: check.py "0 differenze", nessun NOTE)
    Icarus 12:                                      m[0]=11

Per lo standard l'elemento 8 non c'e' e la scrittura non fa niente. Lo stesso circuito con `4'(n)` (t91) ha l'avviso "an index with more bits than it needs".
Il caso che si vede di piu' (`f7.sv`, t190): `for (int i = 0; i < 8; i++) m[t_t'(i)] <= d[i]`, con `t_t` di 4 bit e 4 elementi: Verilator, in tutte e quattro le versioni, `88776655`; Icarus `44332211`; nessun avviso.
Dove manca (`tools/notes.py`, che stampa solo gli avvisi): parametro, tipo con `typedef`, `$bits()`, `$clog2()`; indice semplice, somma, spostamento, funzione, puntatore di una FIFO (`mem[W'(wp)] <= d`, `f6.sv` t157), un bit di un vettore, array a due dimensioni, un campo dopo l'elemento. Manca anche con un `genvar` con il segno: `m[W'(i)]` (t171) contro `m[2'(i)]` (t170), dove per lo standard `2'(2)` e' -2 (Icarus lascia quei posti a x).
Dove c'e' gia': posizioni moltiplicate (`o[W'(n)*8 +: 8]`) e vettori impacchettati di piu' dimensioni.
Il piano, riga 120, dice che l'avviso esce per un indice convertito (`m[int'(a)]`): per queste forme non e' vero.
Correzione: in `cut`, quando la misura della conversione non e' un numero scritto, cercarne il valore (parametro della copia, larghezza del tipo) invece di dire "e' il taglio del sorgente". Dare l'avviso sempre non va: con la misura giusta (`m[$clog2(8)'(n)]`) sarebbe falso.

## V2 (AVVISO) — il segno che passa da `W'(...)`

`f3.sv`: `v[3'(u ^ x) +: 2]` (t82) ha l'avviso, `v[W'(u ^ x) +: 2]` con `localparam W = 3` (t80) e `v[(1+2)'(u ^ x) +: 2]` (t86) no. Con u ^ x = 4 la conversione tiene il segno e vale -4: Icarus non scrive niente (`v=0000`). `check.py` con `FRONT_PLAIN=all` dice che tutti i Verilator e noi siamo uguali, e il confronto con Icarus dice `DIFF ... Icarus 7723, ours 7703`.
Correzione: alla riga 2347 accettare ogni misura che non sia un tipo, non solo `CONST`.

## B1 (BASSO) — "with -O0 it never runs" non e' vero

`e2.sv` t22: `always @(posedge clk) begin s <= a; t <= s; end ... always @(s or t or posedge z) q = 8'd7;`, con `z` legato a 0. L'avviso dice "a process whose signals never change ... with -O0 it never runs". Ma `s` e `t` cambiano, e con un programma C++ mio, con `a` che sale al quinto `eval`, il Verilator normale da' `7 7 7 7 7 7 7`, `-O0` da' `0 0 0 0 0 7 7`: con -O0 il processo parte, al primo cambio. Il testo giusto c'e' gia' ("it waits until one of the others changes") ma esce solo se il segnale viene da un ingresso, perche' `moves` risponde "no" su registri, latch e clock: la stessa causa di A1. Le uscite nominate sono giuste, quindi nessuna differenza resta nascosta.

## La skill `review` di gstack: che cosa ho fatto

La skill in `/home/claude/gstack/review/` **non e' quella descritta nel compito**: non c'e' `checklist.md`, e in `specialists/` c'e' un solo file, `cross-cutting.md`. Quindi "tutti gli specialisti" qui vuol dire uno solo.
- Fatto: Step 1 (diff, con `git diff 21c64645..HEAD`), Step 3 (lettura del diff di `front/` e di chi chiama le funzioni cambiate), Step 4 `cross-cutting.md`, le sue cinque parti, da me e senza altri agenti. Limiti e casi estremi -> A2 e i tempi; errori che non si vedono -> A1, V1, V2; confini fra due sistemi (testo del sorgente e albero di Verilator) -> V1, V2.
- Non si applica: danni che non si annullano, dati privati, permessi, richieste contemporanee, pulsanti.
- Non fatto: i programmi `gstack-*` (registro, controllo delle prove, `gstack-gate-diff`), perche' scrivono fuori dalla mia cartella; il secondo modello (`edge-case-audit.md`), perche' il compito vieta altri agenti; Step 5 (correzioni), perche' e' una lettura. Le correzioni scritte sopra sono raccomandazioni.
- Gate edits: none. Nel diff di `front/` non ho visto prove o controlli allentati. Non ho lanciato il programma che li cerca.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circuiti scritti da me e giudicati fino in fondo: 102** (82 piccoli in `findings/m/`, 20 piu' grandi in `findings/`), quasi tutti con `FRONT_PLAIN=all`. Fra i grandi: moltiplica-somma bfloat16, crossbar con interfacce e FIFO, matrice 3x3 con clock spento da un latch, FIFO fra due clock, RAM a due porte e due banchi con byte enable, CRC/ECC/scambi di byte, struct in righe larghe. Nessun valore sbagliato in silenzio.
- **Solo gli avvisi, senza giudizio: 112 circuiti** (`f5.sv`-`f8.sv`), alcuni confrontati con Icarus.
- **A caso, giudicati**: `lanes` 40 (tutti uguali), `by_zero` 40 (16 uguali, 24 due risposte con l'avviso), `ties` in parte (1 senza avviso: A1); generatori miei in `tools/`: `g_lists` 165 circuiti, quasi tutti con 8 processi l'uno (40 rifiutati da Verilator, nessuno senza avviso, 1 "no witness" con un valore che a mano torna: q7 = 6 dopo il primo fronte), `g_banks` 22, `g_cond0` 18. Piu' `test_lanes.py` su 60: 0 sbagliati.
- **Codice nuovo di questa lettura** letto riga per riga in `execute.py` (`around`, `reaches`, `element_part`, `after` a pezzi, `assign` con `spots`), `graph.py` (`values_of_chain`), `netlist.py`, `schedule.py`, `standard.py`: per le scritture perse o in ordine sbagliato non ho trovato niente.
- **Tempi** (solo traduzione e avvisi) di 24 forme a piu' misure: tutte sotto i 20 s tranne A2.
- **Giudice**: `unseen.py` su c4, c5, c3, a2: 76 sbagli visti, 17 che non cambiano il circuito, 3 non decisi, 0 non visti. `misread.py` su c5: nessuno sbaglio scusato, ma ne ha provati solo 4, quindi vale poco.

NON verificato:
- le due correzioni proposte sui casi noti: le ho provate solo sui circuiti detti sopra;
- `u3` (N=16) e `t10` (N=64): il giudice non ha finito nei miei 95 secondi, quindi per loro ho solo il tempo della traduzione, non che i valori siano giusti;
- `proof.py`, `check.py`, `solver.py` riga per riga: non sono in questo diff, li ho solo usati;
- `unseen.py` su a3 e `misread.py` su c4 e c2, interrotti da me per lasciare la macchina ad altre prove;
- i tempi misurati dal progetto per questa lettura (128x128 in 19-46 s, compattatore da 256 in 14 s): non rifatti;
- in A2, da quale N in poi non sta nei limiti: provati 12, 16 e 32; a 20 e 24 la prova e' finita per il mio limite di tempo (la macchina aveva un carico di 11 su 4 processori).

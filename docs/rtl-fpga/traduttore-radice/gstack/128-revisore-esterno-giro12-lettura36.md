> **Trentaseiesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `ee601d50`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 274-287).

NON PULITO: CRITICO 0, ALTO 6, MEDIO 1, BASSO 1, AVVISO 0

Trentaseiesima lettura, lettore B. Tutti e sei gli ALTI sono nel giudice (`proof.py`, nuovo). Nel traduttore non ho trovato nessun valore sbagliato.

| N. | Voto | Che cosa | Circuito | Dove |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Una scrittura persa del tutto (un registro, un elemento di un array o una memoria intera) dà `same` e `proved for all the states` | `d1`, `d3`, `d5`, `d6` | `proof.py` 861, 832-840, 824, 768 |
| 2 | ALTO | Quello che un latch tiene per il tick dopo non si confronta: `same` e `proved for all the states` con un latch sbagliato | `l3` (anche `l1`, `l5`) | `proof.py` 861 |
| 3 | ALTO | Clock scelto fra due (`tm ? scan_ck : clk`): la prova parte da uno stato impossibile, dice "diverso" sulla traduzione giusta, e uno sbaglio vero lì sotto non si vede | `k11` (anche `k7`, `k8`) | `proof.py` 843 |
| 4 | ALTO | Prodotto senza segno x con segno (`$signed({1'b0,a[i]}) * w[i]`) con `a` in un array: stesso effetto del n. 3 | `m11` (anche `m7`) | `proof.py` 353 |
| 5 | ALTO | Array di registri con valori iniziali e un solo elemento scritto: due regole si contraddicono e la prova si spegne per tutto il circuito; sbaglio non visto | `i5` (anche `i6`) | `proof.py` 832-840 |
| 6 | ALTO | Albero di somme in un array, e due istanze uguali con un'interfaccia: la prova non legge niente e uno sbaglio passa | `n1`, `n2b` | `proof.py` 445, 614, 224 |
| 7 | MEDIO | PIANO.md, sezione 4, e la testa di `proof.py` dicono cose non vere | `d1`, `l3` | documenti |
| 8 | BASSO | Quando la prova si spegne, il motivo scritto non aiuta, e due motivi non sono nel piano | `i6`, `n1` | documenti |

Nei n. 3, 4, 5 e 6 il testo dice `NOT PROVED`. Li conto ALTI perché la regola comune dice che è un limite noto "tranne quando succede su circuiti piccoli e comuni", e questi lo sono. I n. 1 e 2 dicono invece `proved for all the states`, ed è falso: sono i più gravi. Il caso `n2b` del n. 6 è già nel piano per nome ("un modulo che nel C++ c'è più volte").

## Come si rifà

I circuiti sono in `findings/`, i programmi in `tools/`. Prima: `source /tmp/rev_g36_b/env.sh; cd /tmp/rev_g36_b/findings`.

`tools/mutate.py SBAGLIO FILE` mette uno sbaglio **dentro il traduttore**, prima che la rete sia semplificata, e poi chiama il giudice vero (`check.apart`). `unseen.py` invece rovina la rete già finita, dove il registro c'è ancora: per questo non vede il n. 1.
- `never_rel:32` (o `:16`): un confronto `==` fra due cose che cambiano, di 32 (o 16) bit, è preso per sempre falso.
- `held:32`: la stessa cosa, ma solo in quello che un latch tiene per il tick dopo.

`tools/confirm.py SBAGLIO FILE "ingressi"` mette la traduzione sbagliata accanto al C++ di Verilator con ingressi scelti. Con `none` (nessuno sbaglio) le due sono uguali in tutti e dieci i casi della tabella con uno sbaglio.

## 1. ALTO: una scrittura persa del tutto è "dimostrata"

Circuito `d6` (una parola si scrive solo se il suo CRC è giusto):

    always @(posedge clk) begin if (rst) last <= 0; else last <= d; if (we && crc == f(d)) w[wa] <= d; end
    assign y = w[ra];

    $ python3 -I ../tools/mutate.py never_rel:16 d6.sv
    d6 | same | 0 differenze (1 registers, 0 memories, 2 operations, 66% of the bits moved, proved for all the states, 2 limits all tried)
    $ python3 -I ../tools/confirm.py never_rel:16 d6.sv "rst=0,we=1,wa=2,ra=2,d=0x123456789abc,crc=0xa840;we=0;we=0"
    tick 1 ... ours {'y': '0x0'} Verilator {'y': '0x123456789abc'} <-- DIFFERENT

La memoria `w` è sparita dalla rete e il giudice dice "dimostrato". Con `never_rel:32` succede lo stesso in:
- `d1`: un elemento di `cfg[0:3]`;
- `d5`: un registro semplice, `lock`;
- `d3`: una memoria 64 x 8 intera ("0 registers, 0 memories, 1 operations, 0% of the bits moved, proved for all the states").

Perché. La riga 861 confronta solo gli elementi che stanno in `net.live`, cioè quelli che **il traduttore** crede scritti. Le righe 824 e 832-840 dicono al risolutore che i bit "che nessuno scrive" non cambiano mai, e anche questo elenco viene dal traduttore (`driven_bits`). Se il traduttore perde la scrittura, lo stato giusto è vietato e il registro non è confrontato.
In `d3` c'è una seconda causa: senza nessun registro la nostra rete non ha clock, e la riga 768 non fa nessun fronte.

Come si corregge. Per ogni variabile che il programma di Verilator cambia (`model.moving`) e che per noi non è scritta, aggiungere il confronto "dopo il tick vale ancora il primo valore". E fare i fronti dei clock dati, non solo di quelli che la nostra rete usa. Ho provato la prima parte in una copia: `d1`, `d5` e `d6` diventano `different`; `d3` resta `same` e vuole la seconda, che non ho provata.

## 2. ALTO: i latch non sono confrontati

    always @* if (en | hit) m = d;      // hit: k * h == {h[7:0], k[31:8]} + 32'h1357
    assign y = m;

    $ python3 -I ../tools/mutate.py held:32 l3.sv
    l3 | same | 0 differenze (5 registers, 0 memories, 23 operations, 100% of the bits moved, proved for all the states, 28 limits of which 6 NOT TRIED)
    $ python3 -I ../tools/confirm.py held:32 l3.sv "en=0,h=0x57001357,k=1,d=0x5a;en=0,h=0,k=0,d=1;en=0"
    tick 2 ... ours {'y': '0x0'} Verilator {'y': '0x5a'} <-- DIFFERENT

Il testo dice che 6 limiti non sono stati provati, ma dice anche "dimostrato per tutti gli stati", che è falso.
Con lo stesso sbaglio in `l1` e `l5` la prova da sola dice "proved the same 6, differ []": lì lo sbaglio lo vede il banco, cioè le prove con i numeri, non la dimostrazione (`tools/pr.py held:32 l1.sv l5.sv`).

Perché. I latch stanno in `net.state_ids` ma non sempre in `net.live`, quindi la riga 861 li salta. Per quelli che hanno una "view" si confronta la view con gli stessi ingressi, che rimette a posto il valore: il registro vero resta sbagliato.

Come si corregge. Confrontare tutti gli elementi di `state_ids`, e per le view rifare il conto con ingressi nuovi, oppure confrontare anche `later[i]`. La prima parte, provata, trova `l1` e `l5`; `l3` vuole la seconda, non provata.

## 3. ALTO: clock scelto fra due

    wire ck = tm ? scan_ck : clk;
    always_ff @(posedge ck) if (k * h == {h[7:0], k[31:8]} + 32'h1357) s <= s + d; else s <= s ^ d;

    $ python3 -I ../tools/mutate.py none k11.sv
    k11 | same | ... proved 0 of 2, NOT PROVED s, k11.s, 48 limits all tried
    $ python3 -I ../tools/mutate.py never_rel:32 k11.sv
    k11 | same | ... proved 0 of 2, NOT PROVED s, k11.s, 37 limits all tried
    $ python3 -I ../tools/confirm.py never_rel:32 k11.sv "k=0,h=0,d=5;k=1,h=0x57001357,d=3;d=0,k=0,h=0"
    tick 2 ... ours {'s': '0x6'} Verilator {'s': '0x8'} <-- DIFFERENT

Perché. Alla riga 843 solo i valori "di prima" di `_eval_act` sono messi a posto. Quelli di `_eval_ico` restano numeri qualsiasi: il risolutore ne sceglie uno uguale al clock nuovo, il programma non ricalcola `ck`, e nasce una differenza che non esiste. Per ogni nome la prova si ferma alla prima differenza trovata, quindi quella finta copre quella vera.

Come si corregge. Aggiungere `model.before("_eval_ico")` dopo la riga 843. Provato: `k7`, `k8`, `k11` diventano "proved for all the states", e `k11` con lo sbaglio diventa `different`.

## 4. ALTO: prodotto senza segno x con segno preso da un array

È la forma di quasi ogni unità di calcolo a 8 bit (attivazioni senza segno, pesi con segno).

    always_ff @(posedge clk) if (v) y[i] <= (k * h == ... ? 16'sd0 : y[i]) + $signed({1'b0,a[i]}) * w[i];

    $ python3 -I ../tools/mutate.py none m11.sv
    m11 | same | ... proved 2 of 4, NOT PROVED m11.y[0], m11.y[1], 7 limits all tried
    $ python3 -I ../tools/mutate.py never_rel:32 m11.sv
    m11 | same | ... proved 2 of 4, NOT PROVED m11.y[0], m11.y[1], 2 limits all tried
    $ python3 -I ../tools/confirm.py never_rel:32 m11.sv "v=1,act=0x0403,wgt=0x0205,k=0,h=0;v=1,k=1,h=0x57001357;v=0"
    tick 2 ... ours {'y[0]': '0x1e', 'y[1]': '0x10'} Verilator {'y[0]': '0xf', 'y[1]': '0x8'} <-- DIFFERENT

Perché. Nell'albero `{1'b0,a[i]}` è l'elemento letto con un bit in più: il C++ scrive `VL_EXTENDS_II(8,5, a[0])` con `a` di 4 bit (visto su `m8`, in `c/`). `with_sign` (riga 353) prende il minore fra i due numeri di bit, e ripete il bit alto dell'elemento come se fosse un segno.

Come si corregge. `own = self.least.get(n["addr"], x.w); x = self.wider(x, max(x.w, own))`. Provato: `m7`, `m8`, `m9`, `m11` "proved for all the states", e `m11` con lo sbaglio `different`. Nel mio generatore `ai`, con la sola correzione del n. 3, 5 circuiti su 30 avevano questa differenza finta; con anche questa, 0 su 40.

## 5. ALTO: array con valori iniziali e un solo elemento scritto

    reg [7:0] w [0:3]; initial begin w[0]=8'h11; w[3]=8'h55; end
    always @(posedge clk) if (we) w[2] <= d;

    $ python3 -I ../tools/mutate.py none i6.sv
    i6 | same | ... NOT PROVED: no state at rest has been found, 12 limits all tried
    $ python3 -I ../tools/mutate.py never_rel:32 i5.sv
    i5 | same | ... NOT PROVED: no state at rest has been found, 19 limits all tried
    $ python3 -I ../tools/confirm.py never_rel:32 i5.sv "k=1,h=0x57001357,a=0x5a,s=2;k=0;k=0"
    tick 0 ... ours {'z': '0x0'} Verilator {'z': '0x58'} <-- DIFFERENT

Perché. Non è un limite di tempo: la regola è impossibile. `tools/sat.py i6.sv` stampa `#b00010001 = #b00000000`: per gli elementi che non cambiano mai la riga 832 e seguenti prende 0 al posto del primo valore, perché `begun` non li contiene.

Come si corregge. Tenere una copia di tutti i valori subito dopo gli `initial` e usare quella. Provato: `i4`, `i5`, `i6` e `i1` (una ROM da 1.024 parole più un array così) diventano "proved for all the states". `i5` con lo sbaglio resta `same`, perché è anche il caso di `d3` (n. 1, seconda parte).

## 6. ALTO: albero di somme, e due istanze uguali

`n1` è un albero di 4 prodotti (`t[i] = t[2*i] + t[2*i+1]`), `n2b` due stadi `valid/ready` uguali legati da un array di interfacce.

    n1  none e never_rel:32 | same | ... NOT PROVED: the method assign
    n2b none e never_rel:32 | same | ... NOT PROVED: a module that the C++ has more than once
    $ python3 -I ../tools/confirm.py never_rel:32 n1.sv "a=0x01020304,w=0x01010101,chk=0;a=0x01020304,w=0x01010101,chk=0x3155c;a=0,w=0"
    tick 2 ... ours {'y': '0xa'} Verilator {'y': '0x0'} <-- DIFFERENT
    $ python3 -I ../tools/confirm.py never_rel:32 n2b.sv "v=1,d=1,c=0x57001357,r=1,rst=0;v=0;v=0;v=0;v=0"
    tick 3 ... ours {'err': '0x0'} Verilator {'err': '0x1'} <-- DIFFERENT

La stessa cosa spegne la prova su una rete di ordinamento piccola (`w/w9.sv`). Far leggere l'`assign` di un array (provato) non basta: su `n1` e `t1` esce un'altra differenza finta, che non ho seguito fino in fondo. Per `n2b` non ho provato una correzione.

## 7. MEDIO: due frasi non vere nei documenti

- PIANO.md, sezione 4: "Non usa niente di `graph.py` e di `execute.py`" (e la testa di `proof.py`: "a mistake there cannot hide itself"). Le regole sugli stati e l'elenco di che cosa confrontare vengono da `net.live`, `net.driven_bits` e `net.initial_value`, che `execute.py` riempie. `d1` mostra uno sbaglio che si nasconde proprio così.
- PIANO.md, sezione 4, su `unseen.py`: "Quello che non vede deve essere lo stesso circuito (...) o avere `NOT PROVED` nel testo". `d1`, `d3`, `d5`, `d6` e `l3` non sono né l'uno né l'altro.

Chi legge crede che `proved for all the states` valga per ogni registro del sorgente: oggi non è così.

## 8. BASSO: motivi che non aiutano

`no state at rest has been found` (n. 5) sembra un limite del risolutore ed è una regola sbagliata; `the method assign` non dice al lettore quale parte del suo circuito è. Tutti e due mancano nell'elenco dei limiti della sezione 4 del piano.

## Cosa ho verificato / cosa NON ho verificato

**Traduttore, nessun rilievo.**
- Giudizio intero su circuiti a caso di tre generatori miei (`tools/ai.py`, `ai2.py`, `sv2.py`: unità moltiplica-e-somma, arrotondamenti, zeri iniziali, memorie a byte, FIFO, arbitri, commutatori, somme in virgola mobile, clock spenti con un latch, due clock, struct, interfacce, molte forme del linguaggio): circa 540 di `ai`, altri 170 di `ai` anche con `-O0`, circa 80 di `ai2`, circa 580 di `sv2` (altri 410 circa di `sv2` non sono stati giudicati: quasi tutti Verilator li rifiuta, per un errore del mio generatore). Nessun `different`, `unwarned`, `broken` o `slow`. Due `two answers`, tutti e due con l'avviso: ho letto a mano solo il primo (`ai182`, una lettura oltre la fine).
- Circa 1.180 circuiti di `sv2` con la sola dimostrazione (nella copia corretta): nessuna differenza.
- Circa 85 circuiti a mano (`c/`, `w/`), quasi tutti giudicati: nessun valore sbagliato.
- Unica fermata ripetuta nei miei circuiti: un albero di somme in un array che apre un clock ("a loop of logic that starts a process"). Il piano elenca già i clock che passano da un array.
- Icarus, 10 circuiti di `ai`: 3 uguali, 6 che Icarus non legge, 1 diverso perché Icarus fa `foreach` al contrario (`j4`: il nostro ordine, da sinistra a destra, è quello giusto).
- Tempi della sola traduzione, su 17 circuiti grandi: il più lento 60 s (1.156 celle moltiplica-e-somma, macchina carica). Cresce quasi in proporzione: circa 37 ms per cella con 144 e 576 celle, 52 ms con 1.156. Non lo conto come rilievo.

**Giudice.**
- `proof.py` letto tutto. `position.py` e le ultime modifiche di `execute.py`, `netlist.py` e `standard.py` letti, senza rilievi.
- Sbagli messi a caso dentro il traduttore (`tools/deep.py`, fino a 8 per circuito): quelli che la prova e il giudice accettavano li ho fatti rifare con corse lunghe (1.200 tick, 10 semi). In circa 95 circuiti di `clocks` e `order` nessuno è risultato davvero diverso. La corsa è stata fermata prima della fine.

**NON verificato.**
- Le correzioni proposte sono prove in una copia (`fix/`, differenze in `findings/proof_tentativi.diff`), non pronte: ho visto almeno un falso allarme nuovo (`zc_fp`, seme 2000005010, variabile di una funzione statica). Non ho rifatto i casi noti con quelle.
- Quante traduzioni già giudicate `proved` avessero una scrittura persa: non l'ho cercato.
- `sv2` con Icarus: 10 provati, nessuno letto (limiti di Icarus o di Verilator sul mio testo).
- Il tempo del giudice sui circuiti grandi, e le tabelle e le corse lunghe del progetto.

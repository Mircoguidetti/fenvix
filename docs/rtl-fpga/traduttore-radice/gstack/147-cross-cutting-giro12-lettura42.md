> **Quarantaduesima lettura del giro 12 (30/12/2026): questo lettore da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/145` e `146`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `2ae6b1f7`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 333-337).

PULITO — 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO, 1 AVVISO

Lettura 42, lettore C (il cliente che scrive chip per AI). Cartella dei circuiti: `/tmp/rev_g42_c/findings/`.

| N | Voto | Cosa | Circuito | Nuovo? |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | Array normale (`o[4]`) di struct impacchettate, o di vettori, riempito un campo alla volta nei due rami di un `if`/`else` (o in un `case` completo) con una costante in un ramo: il traduttore si ferma, "a loop of logic without a register". Non c'è nessun giro e nessun latch. Forma molto comune, non scritta nella sezione 3 | `f8.sv`, `f7.sv`, `f6.sv`, `f4.sv`, `d4.sv`, `e4.sv` | no, già nella versione prima |
| 2 | BASSO | Avviso falso "bits read past the end of a vector, at a position that never changes" su `i == 0 ? a[j] : q[i-1][j].a` in una griglia di 11x11 o più | `n7.sv` (`v10.sv` / `v11.sv`: dove comincia) | no |
| 3 | BASSO | Avviso falso "a process that an input starts ... may see the old value of the wire" su una funzione `fire()` di un'interfaccia letta in un registro con il reset asincrono | `BASSO2.sv` (`y2.sv`: la stessa cosa senza la funzione) | no |
| 4 | BASSO | Memoria: griglia 64x64 in un vettore impacchettato di struct, dove ogni cella rilegge il campo che ha appena scritto: 3,2 GB (32x32: 0,3 GB) | `sa2_64.sv` | no (32x32: 373 MB nella versione prima) |
| 5 | AVVISO | `40'(sp)`, con `sp` dichiarato `signed [3:0][7:0]`, dopo una lettura di `sp[1]`: tutti i Verilator e noi mettiamo zeri a sinistra, lo standard vuole il segno. Nessun avviso | `q6.sv`, `l3.sv` | no |

## 1. MEDIO: un array di struct riempito campo per campo si ferma

Circuito (`f8.sv`): il modo normale di scrivere un'uscita valida oppure a zero.

    typedef struct packed {logic v; logic l; logic [15:0] a, b;} f_t; f_t o [4];
    always_comb for (int i=0;i<4;i++)
      if (v[i]) begin o[i].v = 1'b1; o[i].l = d[i][0]; o[i].a = d[i]; o[i].b = d[i] >> 1; end
      else      begin o[i].v = 1'b0; o[i].l = 1'b0;    o[i].a = '0;   o[i].b = '0; end

Comando: `python3 -I check.py /tmp/rev_g42_c/findings/f8.sv t - clk=2`
Uscita: `FERMATO: t.o: a loop of logic without a register`

Perché è una fermata falsa: ogni campo è scritto in tutti e due i rami e nessuno è riletto, quindi è logica semplice. Verilator lo accetta.
La stessa cosa con l'array impacchettato (`e_t [1:0] n`, `f5.sv`) si traduce ed è uguale; anche con una struct sola, o con un valore dato prima dell'`if`.

Si ferma anche:
- con un processo per elemento in un `generate for` (`f6.sv`);
- con un `case` completo di `default` su un array di parole da 16 bit scritte a byte (`f7.sv`);
- con `if`/`else if`/`else` (`e5.sv`), e con lo stato successivo di una coda (`d4.sv`, `e4.sv`).

Da cosa dipende (provato con `tools/id2.py`, stesso `if`, 2 o 3 pezzi):

| Pezzi | Esito |
| --- | --- |
| 3 pezzi, nessuna costante | passa |
| 3 pezzi, 0 nel bit singolo, ramo `then` | si ferma |
| 3 pezzi, 0 nel bit singolo, ramo `else` | passa |
| 1 nel `then` e 0 nell'`else` (2 o 3 pezzi) | si ferma |

Causa, provata solo in parte: con una costante la scelta su un bit diventa `s | vecchio` e poi `s & (s | vecchio)`, che non viene ridotto a `s`; il valore vecchio resta e sembra un giro (`netlist.py`, `attempt`, riga 2395).
Ho provato ad aggiungere in `graph.py` (`simplest`) la regola `a & (a | x) = a` e `a | (a & x) = a`: passano i casi "1 e 0" e `arr_struct_else_zero`, **ma non** il caso "0 solo nel `then`", né `case`, né `else if`. Quindi da sola non basta.
Correzione consigliata: `all_written` (`execute.py`, riga 343) conta un pezzo solo se la sua condizione vale su tutta la strada; deve contare anche i pezzi scritti da due strade che insieme coprono tutto (`s` e `!s`, i rami di un `case`). In alternativa `merge` può unire anche le scritture di un pezzo, non solo di elementi interi (`joined`).
Se non si corregge ora, va scritto nella sezione 3 e il messaggio va cambiato.

## 2. BASSO: avviso falso sulla prima riga di una griglia

    if (n[i][j].v) n[i][j].a = i==0 ? a[j] : q[i-1][j].a;     // N = 16

Uscita: `0 differenze (... proved for all the states ...; NOTE bits read past the end of a vector, at a position that never changes: Verilator works them out by itself, with -O0 it reads what lies beyond: line 7)`.
Con `i = 0` il pezzo `q[-1]` sta nel lato della scelta che non si prende: il valore non arriva mai a nessuno, nemmeno con `-O0` (`FRONT_PLAIN=all`: 0 differenze). La stessa griglia da 10x10 non ha l'avviso (`v10.sv`), da 11x11 sì (`v11.sv`).
Punto: `netlist.py`, `unfolded` (righe 396-406): si guarda la strada del processo. Ipotesi, non provata: la condizione del `?:` non entra in quella strada. Correzione: tenerne conto quando si segna il rischio (`execute.py`, riga 649).

## 3. BASSO: avviso falso su `fire()` di un'interfaccia

    interface m_if (...); function automatic logic fire(); return req & gnt; endfunction endinterface
    always_ff @(posedge s.clk or negedge s.rst_n) if (!s.rst_n) s.rv <= 0; else s.rv <= s.fire() & ~s.we;

Uscita: `0 differenze (... NOTE a process that an input starts, through logic or in a list of events, and that reads a wire: ... t.i.gnt at line 4, t.i.req at line 4)`.
Quando parte per il reset il registro va a 0 e i fili non contano. Se si scrive `s.req & s.gnt` al posto di `s.fire()` l'avviso non c'è (`y2.sv`). Punto: `netlist.py`, `blind` (riga 711): dopo la funzione aperta, la condizione del reset non toglie più i nodi letti (ipotesi, non provata).

## 4. BASSO: memoria di una griglia con celle che rileggono sé stesse

`n = q; for i, for j: n[i][j].v = ...; if (n[i][j].v) begin n[i][j].a = ...; n[i][j].p = ... n[i][j].a * w; end`, struct di 41 bit. Tempo del processore di traduzione e avvisi, e memoria:

| Lato | Traduzione | Avvisi | Memoria |
| --- | --- | --- | --- |
| 16 | 0,8 s | 0,5 s | 65 MB |
| 32 | 3,5 s | 2,2 s | 303 MB |
| 64 | 25,7 s | 18,6 s | 3.183 MB |

Si traduce ed è uguale (`0 differenze`; la prova dice "too long"), quindi non è una fermata né minuti. Ma a ogni raddoppio la memoria cresce di 10 volte. Il piano scrive questo limite solo per un vettore "con un riporto"; qui ogni cella rilegge solo il proprio campo.
Le altre quattro griglie 64x64 scritte in un modulo solo (`sa1`, `sa3`, `sa5`, `sa6`) stanno fra 0,16 e 0,24 GB. Correzione: una lettura dei bit che sono esattamente l'ultimo pezzo in attesa (`Values.there`) può avere quel pezzo senza rifare tutto il vettore.

## 5. AVVISO: il segno di un vettore di vettori si perde dopo aver letto un suo elemento

    wire signed [3:0][7:0] sp;  assign d = {sp[1] != 8'h1, 40'(sp)};      // sp = 80008081

- Verilator, e noi: `40'(sp)` = `0080008081`. Icarus 12: `ff80008081`.
- `q6.sv` dà lo stesso errore con Verilator normale, `-O0`, `-O3` e `--public-flat-rw`; `l3.sv` anche con `-fno-const`, `-fno-dfg`, `-fno-gate`, `-fno-expand`.
- Lo standard (7.4.1): un array impacchettato dichiarato `signed` preso intero ha il segno, i suoi elementi no. Il valore giusto è quindi `ff80008081`. Da solo (`m1.sv`), o se `40'(sp)` è scritto prima di `sp[1]` (`q3.sv`), Verilator lo dà giusto.
- Causa in Verilator: `V3WidthSel.cpp`, riga 265, `newp->dtypep()->numeric(...)` cambia il tipo dell'elemento, che è quello dell'array.
- Giudizio: `0 differenze (... proved for all the states)`, nessun avviso.
- Vale per la conversione di misura dell'array intero; un'assegnazione più larga (`y = sp`) e `sp < 0` restano giusti (`aa1.sv`, `aa2.sv`).

Correzione: in `standard.py`, un avviso su una conversione a più bit di un array impacchettato con il segno, se di quell'array si legge un elemento.

## Cosa ho verificato

- **Circuiti veri scritti da me, tutti uguali a Verilator (con `FRONT_PLAIN=all`)**: 33. Somma, prodotto-somma (FP16) e somma generica FP32/FP16/BF16/FP8; conversioni FP32, FP16, BF16, FP8, interi; quantizzazione; softmax, reciproco e radice con tabelle; router NoC con interfacce e crediti; memoria a banchi con byte enable; unità vettoriali da 128, 256 e 1.024 bit; buffer di riordino; ECC 72/64; DMA; compressione; registri APB; FIFO fra due clock; clock spenti e scelti; albero dei reset; code a liste; arbitri; banchi HBM; decodificatore; Booth e somme carry-save; CRC; istogramma; stile Verilog 2001; classi, unioni, `let`, macro.
- **Prove piccole** per ridurre i rilievi: circa 90 file.
- **Codice nuovo (`Values`, `all_written`)**: letto riga per riga, e provato con due generatori miei. `tools/genw.py`: 51 circuiti, con `WIDE=4` così la strada nuova vale anche per i vettori piccoli: tutti uguali. `tools/gena.py` (array scritti a pezzi, con `WIDE=4`): 60 semi, 39 uguali, 5 "due risposte" con l'avviso giusto (processi con `=` che si leggono fra loro), 16 rifiutati da Verilator per errori di sintassi del mio generatore.
- **Crescita**: 37 famiglie mie, a tre misure (alcune ripetute). Nessuna finita ha preso minuti di processore. La più lenta è un arbitro iSLIP 32x32: 51 s di processore (16x16: 7,7 s).
- **Errori messi apposta**: `misread.py` su 7 circuiti miei (nessun `EXCUSED`); `unseen.py` finito su 4 e in parte su `rob` (nessun `NOT SEEN`).
- **Icarus**: 27 circuiti dati, solo 6 si possono confrontare (gli altri usano forme che Icarus non legge): tutti uguali.
- **40 forme con il segno e le larghezze** contro il valore atteso (`j01.sv`): da lì viene l'AVVISO.

## Cosa NON ho verificato

- La griglia 64x64 fatta di istanze e `generate` (`sa4`): a 32x32 12,9 s, a 64x64 fermata dal mio limite di 150 s con la macchina carica. Non so quanto prende, né quanto è di Verilator.
- `unseen.py` su `noc` e su `k14` non è arrivato in fondo (`k14` si è rotto perché ho svuotato io la cartella temporanea).
- Il rilievo 4 a 64x64 con la versione prima (solo a 32x32).
- Le cause segnate "ipotesi" nei rilievi 2 e 3.
- L'esame chiuso, la lista dei casi noti e le corse lunghe: non toccati, come chiesto.
- I tempi al muro non valgono: la macchina aveva un carico fra 8 e 14. I tempi scritti sono di processore, tranne dove detto.

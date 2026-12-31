> **Cinquantesima lettura del giro 12 (31/12/2026): PULITA per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `ee1032a8`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 394-400).

PULITO — CRITICO 0, ALTO 0, MEDIO 1, BASSO 8, AVVISO 1

Lettore C, cinquantesima lettura. Codice letto: `/tmp/rev_g50_c/repo` (HEAD); `base` = la versione prima delle ultime correzioni. Tutti i comandi si danno dopo `source /tmp/rev_g50_c/env.sh`, da `/tmp/rev_g50_c/findings`. `../tools/t FILE:TOP` traduce e stampa gli avvisi; `../tools/j FILE:TOP` chiama il giudice (`check.py`, `FRONT_PLAIN=all`).

Nessun valore sbagliato, nessun blocco, nessuna fermata fuori dalla sezione 3 e nessuno sbaglio scusato dal giudice in tutto quello che ho provato. I rilievi sono un tempo e degli avvisi falsi.

## Rilievi

| N. | Voto | Che cosa | Circuito | Nato con le ultime correzioni? |
|---|---|---|---|---|
| M1 | MEDIO | Unità vettoriale da 256 corsie, un'istanza per corsia: 2 minuti e 44 s di processore e 1,9 GB; limite non scritto nella sezione 3 | t/t10 | no |
| B1 | BASSO | Avviso falso "bits that may be read/written past the end of a field" sui tensori a 3 dimensioni | n/n51, n57, n58 | **sì** (causa 392.3) |
| B2 | BASSO | Avviso falso di divisione per 0 su un bus a tre stati con `supply0` | n/n10 | no |
| B3 | BASSO | Avviso falso su `always @(r[0] or r[1])` che legge solo quegli elementi | n/n01 | no |
| B4 | BASSO | Avviso falso sul segnale scritto due volte, quando il latch del clock gate usa `<=` | n/n05 | no |
| B5 | BASSO | Avviso falso "a wire that a process reads between two =" su una catena di stadi tenuta in un solo vettore | n/n80 | no |
| B6 | BASSO | Un reset asincrono preso per un clock quando il processo usa `$rose` o `$past` | v/v05 | no |
| B7 | BASSO | Due avvisi falsi sui parametri di un albero ricorsivo usato con N=1 | n/n90 | no |
| B8 | BASSO | Memoria a due porte con byte enable: con il ciclo sui byte fuori e le porte dentro diventa registri, e a 32.768 parole ci si ferma | t/t53 | no |
| A1 | AVVISO | Modport `.g(w)` quando il modulo ha già un nome `g`: valore diverso dallo standard, senza avviso | n/n31 | no |

### M1 — MEDIO. Unità vettoriale da 256 corsie: 2 minuti e 44 s di processore, 1,9 GB
- Circuito: `findings/t/t10.sv` (un'istanza di `lane` per corsia: 32 bit, tagli 8/16/32, un `case` di operazioni, moltiplicazione, spostamenti, saturazione, accumulo).
- Comando e uscita: `../tools/t t/t10.sv:t10::SZ=64 t/t10.sv:t10::SZ=256`
```
t10.sv SZ=64  verilator 26s  translation 5.8s  notes 3.4s  max 529MB
t10.sv SZ=256 verilator 145s translation 25.6s notes 13.4s max 1930MB   (rifatto: 134 / 24.1 / 13.2)
```
- "verilator" qui comprende i modelli in più che servono agli avvisi. `verilator` più `make`, da soli, sullo stesso circuito: 8,6 s + 46 s.
- Dove va il tempo: quasi tutto in `Tree.doubts` (`tree.py`), che legge tre modelli di Verilator, JSON e C++ (`cxx.Reader`): a 64 corsie 21,9 s su 26.
- Perché MEDIO e non ALTO: il tempo cresce in proporzione alle corsie (circa 0,7 s per corsia), è dello stesso ordine di limiti già accettati nella sezione 3 (griglia 64x64 con un processo per cella: fino a 2 minuti e mezzo e 3 GB), ed è misurato su una macchina che faceva anche altro. Ma questa forma è normale in un chip AI e il piano non la dice. Chi legge "minuti di tempo su codice normale" alla lettera può dargli ALTO: il numero è qui sopra.
- Correzione: in `Tree.doubts` leggere una volta sola il corpo di un modulo ripetuto uguale in ogni corsia; intanto scrivere il limite nella sezione 3.

### B1 — BASSO, nato con le ultime correzioni. Avviso falso sui tensori a 3 dimensioni
- Circuiti: `n/n51.sv` (`if (j == 0) t[i][j][c] <= d[i][c]; else t[i][j][c] <= t[i][j-1][c];`), `n57` (`if (k < 3) y <= d[i][k][c];`), `n58` (scrittura protetta), `n59`, `n41`, `n50`, e i blocchi `t/t24`, `t/t40`. Nessun indice esce mai.
- Comando: `for w in base repo; do FR=/tmp/rev_g50_c/$w/lab/rtl-fpga/traduttore-radice/front python3 -I ../tools/tr.py n/n51.sv:n51 n/n57.sv:n57; done`
```
base: n51 nessun avviso, n57 nessun avviso
repo: n51 NOTE 'bits that may be read past the end of a field of a struct, or of an element of a vector with more than one dimension ...: line 3'
      n57 NOTE la stessa, line 1
```
- Giudice su n51: `0 differenze (... proved for all the states; NOTE bits that may be read past the end ...)`.
- Quanto spesso: su 45 tensori a caso con gli indici protetti (`../tools/notes.py cube 100 145`) l'avviso falso esce 19 volte (11 in lettura, 8 in scrittura); con `base` 1.
- Riga: `Runner.middle`, `execute.py:838-851`. Gli addendi della posizione si riconoscono dal posto (`x["loc"] in fields`), ma Verilator dà anche all'addendo del PRIMO indice il posto della selezione interna. Stampato: `i << 5`, con i = 1, vale 32 e viene confrontato con 16, che è il limite di `[j-1]`.
- Correzione: confrontare con il limite solo l'addendo di quell'indice, riconosciuto dal suo moltiplicatore (la grandezza della riga). Gli avvisi veri che questa funzione ha portato ci sono tutti: `dims.txt`, 21 forme, 0 mancanti; vanno tenute come prova.

### B2 — BASSO. "a division by a 0 that never changes..." dove non c'è nessuna divisione
- Circuito: `n/n10.sv` (`supply0 vss; assign b = (s == 0) ? vss : 1'bz;` con due `bufif1`); anche `g/g04`.
- `../tools/t n/n10.sv:n10` → `NOTE a division by a 0 that never changes, or a comparison with a number that has digits x ...: line 2`. Giudice: 0 differenze, dimostrato. Senza `supply0` (`n08`, `n09`) l'avviso non c'è.
- Riga: il testo `"zero"` in `netlist.py:235`. Correzione: non contare fra i casi "zero" un `supply0`/`supply1` o il valore di una rete a tre stati.

### B3 — BASSO. `always @(r[0] or r[1])` che legge solo r[0] e r[1]
- Circuito: `n/n01.sv` (stile Verilog-95), anche `d/d03`.
- `../tools/t n/n01.sv:n01` → `NOTE a process that starts on a part of a signal ... : line 3`. Il processo legge solo gli elementi della sua lista, quindi la lista non toglie nulla.
- Riga: `standard.py:55` con `partial` (`standard.py:1902`). Correzione: niente avviso se ogni parte letta di quella variabile è nella lista.

### B4 — BASSO. Clock gate con il latch scritto con `<=`
- Circuito: `n/n05.sv` (`always @(ck or e) if (!ck) l <= e;`, `run` scritto due volte in un processo con il clock); anche `n07`, `d/d03`.
- `../tools/t n/n05.sv:n05` → `NOTE a signal that starts processes and that a process writes with <= more than once ...: n05.run`. Giudice: 0 differenze, dimostrato. Con `l = e` (`n04`, `n06`) non c'è: `run` cambia quando il latch è chiuso, il fronte in più non può esistere.
- Riga: `starters`/`barred`, `netlist.py:514-530`. Correzione: riconoscere il latch anche con `<=`.

### B5 — BASSO. Catena di stadi in un solo vettore impacchettato
- Circuito: `n/n80.sv` (`logic [2:0][15:0] c; stadio a (c[0], c[1]); stadio b (c[1], c[2]);`, nello stadio `o = i; o[0] = i[1];`); anche `n82`. `tools/hier.py` lo trova con i semi 13, 37, 43, 230, 231, 234, 248.
- `../tools/t n/n80.sv:n80` → `NOTE a wire that a process reads between two = to something that the wire is made of ...: n80.a.i, n80.b.i`. Con `logic [15:0] c [3]` (`n81`) non c'è. Giudice su n80 e n82: 0 differenze, dimostrato.
- Riga: `elements_behind`/`look_behind` (`netlist.py`) e `between` (`execute.py`): tengono separati gli elementi di un array, non i pezzi di un vettore. Correzione: tenere anche i bit (primo, quanti) quando la lettura è a posto fisso.

### B6 — BASSO. Clock trovati da soli: il reset preso per un clock
- Circuito: `v/v05.sv` (`always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= 0; else if ($rose(v)) y <= d;`); anche `v15` con `$past`.
- `../tools/t v/v05.sv:v05` → `clocks {'clk': (2, 0), 'rst_n': (6, 1)}`. I valori sono giusti (giudice: 0 differenze). In `n/k01.sv` (`tclk = up[7] ? tck : clk`) invece `clk` non viene trovato; anche lì i valori sono giusti.
- Riga: `clocks_of`/`tested`, `netlist.py`. Correzione: guardare il primo `if` del processo anche quando davanti ci sono le variabili aggiunte per `$rose`/`$past`.

### B7 — BASSO. Albero ricorsivo usato con N = 1
- Circuito: `n/n90.sv` (`if (N == 1) ... else ... r90 #(H, W) u ...; r90 #(N - H, W) w ...`); anche `n91`, `n93`, `t/t30` con SZ=1.
- `../tools/t n/n90.sv:n90` → `NOTE a parameter that an instance ... gives a value to that has less bits than it` e `NOTE a parameter with a type that is given a number less than 0 on less bits`. Vengono dalle istanze nel ramo `else`, che non esiste. Con N = 2 (`n92`) non ci sono.
- Riga: `NARROW` e `MINUS`, `standard.py:746` e `778`. Correzione: saltare le istanze di un ramo che la costante spegne.

### B8 — BASSO. Memoria a due porte con byte enable, ciclo sui byte fuori
- Circuito: `t/t53.sv` (`for (i) begin if (wa && ba[i]) m[a][8*i +: 8] <= ...; if (wb && bb[i]) m[b][8*i +: 8] <= ...; end`).
- `../tools/t t/t53.sv:t53::SZ=32768 t/t50.sv:t50::SZ=65536`
```
t53.sv SZ=32768 Stop: t53.m: array of 32768 x 32 bits written in too many ways after 0s
t50.sv SZ=65536 verilator 1s translation 0.0s ... max 27MB
```
- `t50` è la stessa memoria con le due porte fuori e il ciclo dentro. A 16.384 parole `t53` prende 24 s e 606 MB e diventa registri. La sezione 3 dice già "memoria scritta a pezzi in troppi modi": per questo è BASSO.
- Riga: `MAX_PORTS = 4`, `netlist.py:34` e `1571`. Correzione: prima di contare le porte, unire le scritture con lo stesso indirizzo su bit che non si toccano.

### A1 — AVVISO (una sola famiglia). Modport con un'espressione, `.g(w)`, e un nome `g` già presente
- Circuito: `n/n31.sv`: `modport s (input .g(w))`; il modulo ha una sua `logic [15:0] g` che conta, e scrive `q <= c.g`.
- `../tools/vsim.sh n/n31.sv n31 ../tools/n31.cpp [-O0 | -O3 | --public-flat-rw]`: in tutti e quattro i modi
```
d=1000 q=0000 / d=1001 q=0001 / d=1002 q=0002 / d=1003 q=0003
```
  cioè il contatore del modulo. Per lo standard `c.g` è `w`, cioè d: con la variabile chiamata in un altro modo (`n31_ren.sv`) Verilator dà 1000, 1001, 1002, 1003.
- Il traduttore fa come Verilator e non scrive niente: `../tools/j n/n31.sv:n31` → `0 differenze (... proved for all the states)`, nessuna NOTE.
- Altre forme uguali: `names.txt` righe 0, 1, 2, 7, 9, 10, 13, 14 (variabile, porta, `localparam`, un'altra interfaccia) e `mp.txt` riga 14 (nomi scambiati `.g(q), .q(g)`). Con larghezze diverse la stessa causa ferma `g/g03` con un messaggio oscuro (`CONCAT on 16 bits with an operand of 24`).
- Correzione: leggere nel primo albero i modport `.nome(espressione)` con nome diverso dall'espressione, e mettere un avviso, o una fermata chiara, quando chi usa l'interfaccia ha già quel nome.

Gli avvisi falsi B1, B2 e B5 possono coprire uno sbaglio vero? Provato con sbagli messi apposta (`misread.py` e `unseen.py` su n51, n58, n80, n10): nessuno sbaglio scusato, nessuno non visto. Per questo restano BASSI.

## Cosa ho verificato / cosa NON ho verificato

### Verificato e trovato giusto
- **Blocchi AI scritti da me e giudicati contro tutti i modelli di Verilator, tutti "0 differenze"** (alla grandezza con cui sono scritti nel file; le grandezze maggiori sono state solo tradotte, vedi sotto): a01-a08, b01-b06, c01-c06, d01-d04, e01-e06, f01-f06 (matrici sistoliche, NoC, FFT, softmax, HBM, motore per matrici sparse, ECC, posit, FP32, RoPE, tile con clock gate, scan) e 17 blocchi di `t/` (t07, t14, t15, t20, t21, t23, t24, t28, t30-t32, t40-t44, t53). La maggior parte è dimostrata per tutti gli stati. Non dimostrati per intero, e il testo lo dice: a03, b03, d01, t28, t31, t40.
- **Forme piccole** (`s/`): 101, nessuna differenza; le altre risposte sono fermate già scritte nella sezione 3 o forme che Verilator rifiuta.
- **Circuiti a caso fatti da programmi miei**, nessuna differenza e nessuna risposta doppia senza avviso: clock che si muovono insieme (`ratio.py`) 150: 94 uguali, 29 uguali con avviso, 18 con due risposte e avviso, 9 fermati (cicli veri di latch); gerarchie e interfacce (`hier.py`) 120: 107 uguali, 13 con avviso; fili letti fra due `=` (`btw.py`) 100: 48 uguali, 52 con avviso; tensori a 3 dimensioni (`cube.py`) circa 75: tutti uguali, molti con l'avviso falso B1.
- **Grandezza 1 e 3** (`w/`): 33 circuiti giudicati, tutti uguali.
- **Tabelle con il valore giusto scritto accanto**: `names.txt` 53 righe, `names2.txt` 36, `mp.txt` 16, `dims.txt` 21, `num.txt` 26 (numeri con una grandezza usati come indice, vettori che cominciano sotto 0, posizioni che crescono, righe oltre la fine). Avvisi mancanti: solo la famiglia A1.
- **Codice nuovo (cause 387-393)**: ho cercato avvisi veri persi in `uncut` (variabili con lo stesso nome, `p/`), `growing`, `elsewhere`, `turned`, `between`: nessuno trovato.
- **Sbagli messi apposta** (`misread.py`, `unseen.py`) su 14 circuiti: tutti `different`, visti, senza differenza in 2.000 colpi, o "the same circuit"; pochi "not worked out" (e03, b06, f02). Nessuno scusato, nessuno `NOT SEEN`.
- **Icarus 12** su `s/`, `g/`, `t/` e circa 30 altri blocchi: uguale dove li esegue. Una sola differenza, `s/mem_2p_blk`, che ha già il suo avviso.
- **Programmi di prova del progetto** con semi nuovi (`test_folded`, `test_log`, `test_values`, `test_proof`, `test_graph`, `test_bounds`, `test_lanes`): nessuno sbaglio.
- **Tempi alle grandezze vere** (Verilator e alberi / traduzione / avvisi): matrice 32x32 con righe a clock spento 41/20/7 s, 1,0 GB; crossbar 64x64 da 512 bit 7/26/15 s, 1,1 GB; moltiplicatore 64x64 2/12/0; tensore 32x32x4 3/18/5; 256 corsie di altre unità da 5 a 30 s in tutto; tabella da 256 voci letta da 128 corsie 1/30/0, 1,1 GB; albero di 1.296 istanze 30/12/2, 0,9 GB. L'unico oltre i 2 minuti è M1.
- **Sezione 3 del piano**: 14 frasi provate (`v/`), si comporta come scritto.

### NON verificato
- I circuiti alle grandezze grandi (64-256 corsie, 64x64) sono stati tradotti e misurati, non giudicati contro Verilator: li ho giudicati piccoli.
- La serie `cube` da 200 a 280 si è fermata al suo limite di 15 minuti: provati quelli fino a circa 257. Dei 42 circuiti di grandezza 1 e 3 ne ha finiti 33; gli altri 9 sono solo tradotti.
- `misread` e `unseen` su a08, c03, c05, e02, f06: non fatti.
- Lo standard l'ho applicato a mano, con Icarus come secondo parere dove riesce a leggere il circuito; nessun simulatore commerciale. Per A1 non ho un secondo simulatore che dia il valore giusto: la prova è la stessa forma con la variabile rinominata.
- M1 è misurato con altri due lettori sulla stessa macchina: il tempo di processore è più affidabile di quello dell'orologio.
- Non ho eseguito la lista intera dei casi noti, le corse lunghe, né i file ChiBench dal numero 4.000 in su, come chiesto.

Numero di circuiti: 352 file scritti da me in `findings/` (comprese le varianti a grandezza 1 e 3), 152 righe di tabella, circa 445 fatti dai programmi in `tools/`.

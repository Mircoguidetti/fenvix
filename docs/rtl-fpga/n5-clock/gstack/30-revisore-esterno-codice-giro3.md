# N5, codice: revisore esterno, giro 3 (18/12/2026)

## Chi sono e cosa ho fatto

- Istanza nuova di Claude, revisore esterno indipendente. Ho ricevuto solo i file e la domanda. Non ho letto i
  rapporti degli altri revisori (`gstack/`), non ho guardato cartelle di altri in /tmp e non ho cambiato file del repo
  (scrivo solo questo rapporto). Niente pull, commit o push.
- File letti: `RISULTATI-n5.md`, `contratti/FNX-IR-v2.md`, `PROGETTO-n5.md`; codice `fnxir2/` (`converti2.py`,
  `abbassa.py`, `interprete2.py`, `calendario.py`, `banco2.py`, `prova2.py`, `forme_negedge.py`, `test_guasti.py`
  in parte), `guscio/guscio.py`, `guscio/misura_t10.py`, `q5/casi_q5.py`, `prova-divisore/controesempi/`
  (`misura_q5.sh`, `po2.v`, `fo.v`, `prova_q.py`, `banco_q.cpp`, `q.v`, `risultato_q5_dopo_D7.txt`),
  `q5/risultato_t8_test_fase1.txt`, e `git diff db4cba6b HEAD -- lab/rtl-fpga/fase1/fnxir/converti.py`.
- Strumenti: `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, circt-verilog e firtool 1.165). Tutto il
  lavoro sta in `/tmp/rev11e3`.
- Cosa ho rifatto:
  - `test_converti2.py`: 26 su 26 come atteso (uguale al file del risultato).
  - `casi_q5.py 60 5 6` (seme nuovo, 5): accettati uguali 17, fermati Q5 43, **0 accettati diversi**.
  - PicoRV32 con il `converti.py` di oggi: sha256 `72a19ad2…cbeb`, uguale a quello dichiarato.
  - Chip miei contro Verilator con `prova2.py` (modi v2 e v0, confronto stretto):
    - `c1.v`: 2 clock, sotto-modulo con `negedge c or negedge rn` usato due volte su clock diversi, registro con
      valore iniziale e reset attivo basso, la stessa porta usata come reset attivo basso e attivo alto, lista di
      sensibilità invertita, memoria scritta su clka e letta su clkb, 3 porte di reset. Rapporti 1:1, 2:6@1,
      4@1:6@2, 6@2:4@1; 2 semi × 600 tick attivi × 2 modi: **0 differenze**.
    - `f1.fir` (strada FIRRTL): 2 clock, AsyncReset, memoria con latenza 1 in lettura su clock2 e scrittura su
      clock; 3 rapporti × 3 semi × 2 modi: **0 differenze**.
  - Fermate del convertitore: 21 chip miei con forme non supportate (due clock nella stessa lista, clock usato come
    reset o come dato, `clock_mux` scritto come `?:`, clock fatto con AND, `always @(clkb)`, `edge`, latch, reset
    da registro, reset attivo basso da filo, da filo doppio negato, da porta di sotto-modulo collegata a `~rst`,
    clock negato con un filo o passato negato a un sotto-modulo): **tutti fermati**, nessuno accettato.
  - Il banco vede gli errori: 2 guasti miei nuovi (contatore `fnx_tick` che parte da 1 nel testo v0; scritture
    di memoria perse in Interprete2) su `c1.v`: **visti tutti e due** al tick attivo 0 e 3.
  - Guscio: banchi SystemVerilog miei (stesso guscio di prova e stessa `tick_da_fronti()`/`rigioca()` del repo,
    harness in `/tmp/rev11e3/sv/harness.py`). Forme provate dal contratto, 3 semi ciascuna: (b) ingressi con `<=`
    sul fronte di clkb con fronti di clka nello stesso istante, (c2) reset con `<=` su clkb, (e) clkb dopo `#0 #0`
    con ingressi `<=` su clka, ingressi e reset `<=` sulla discesa di clkb, (a) e (c) su un chip mio (`rb.v`) con
    tutte le fasi ≥ 1, (l2) sullo stesso chip: **0 fermate false, 0 differenze**. Forme da fermare: (h) con `=`
    su clkb e con `=` attraverso un `assign` del banco: **fermate**.
  - Q5: 13 file miei nello stile di `misura_q5.sh` (stesso `banco_q.cpp` e `prova_q.py`, 3 semi
    7/11/23). Fermati giusti: blocco dentro un `generate`, `{r2} = {r1}`, scrittura di un bit `r2[0] = r1`,
    `++` come istruzione, variabile locale letta per nome gerarchico, `<= #0` più `=`; accettati giusti: `v[i++] <=`
    su un vettore e i controlli `qb2`, `qb3`; `arr[i += 1]` fermato dal lettore. **Accettati e sbagliati: 3** (rilievi 2 e 3).

## Esito

**Non pulito.** Rilievi provati: CRITICO 0, ALTO 3, MEDIO 0, BASSO 1.

Il cuore del modello a più clock (convertitore v2, abbassamento, Interprete2, calendario) ha retto in tutte le mie
prove: 0 differenze contro Verilator nei casi supportati e fermate in tutti i casi non supportati che ho provato.
I tre alti sono nel guscio (un caso supportato senza fermata e con risultato sbagliato) e nella correzione Q5
(due forme di `=` che il controllo non vede).

## Rilievi

### 1. ALTO: il guscio non si ferma e il modello sbaglia con un reset attivo basso che parte da 1 e scende prima del primo tick attivo

- Dove: `lab/rtl-fpga/n5-clock/guscio/guscio.py` r. 211 (le regole "prima del tick 0" guardano solo i tempi
  `< t_zero`) e r. 245 (`if v == precedente: continue`: una riga R uguale al valore che il guscio crede già viene
  saltata, mentre una riga R è sempre un cambio). Contratto `FNX-IR-v2.md` r. 101 e 104: "reset cambiati con `=` in
  un istante senza fronti" e "reset attivo basso che parte da 1 (valore iniziale)" sono scritti come **provati**;
  r. 113 dice che un reset che cambia più di una volta fra due tick attivi **si ferma**.
- Perché sbaglia: `Rp` parte da 1 ("prima del tick 0 la porta vale 0") e rappresenta lo stato prima del **primo tick
  attivo**. Se tutte le fasi sono ≥ 1, fra il tick 0 e il primo tick attivo c'è una finestra; se la porta valeva 1
  (dichiarazione, forma l2, o salita prima del tick 0, forma l3) e scende in quella finestra, il chip fa un reset con
  il fronte di `rst_n`, il modello no (E = R and not Rp = 1 and 0 = 0).
- Prova (eseguita, `/tmp/rev11e3/sv/t1.py` e `t4.py`, chip `/tmp/rev11e3/rb.v`):
  ```
  module rb(input clka, input clkb, input rst_n, input [7:0] x, output [7:0] ya, output [7:0] yd);
    reg [7:0] a, d;
    always @(posedge clka) a <= a + x;
    always @(posedge clkb or negedge rst_n) if (!rst_n) d <= 8'd3; else d <= d + a;
    assign ya = a; assign yd = d;
  endmodule
  ```
  `--clock clka=4@1 --clock clkb=8@3` (primo tick attivo = tick 1, tempo 20; T = 10, tick 0 al tempo 10). Banco SV:
  `reg rst_n = 1;` e `initial begin #(T + T/2); rst_n = 0; #(20*T); rst_n = 1; end` (discesa al tempo 15, istante
  senza fronti). Risultato, 3 semi su 3:
  `guscio NON fermato ... DIFFERENZA tick attivo 0 (tempo 20, fronti ['clka']): uscita yd: modello 0x0, chip 0x3`.
  Variante con impulso (`#(T + 2); rst_n = 0; #3; rst_n = 1;`, due cambi prima del primo tick attivo, forma che il
  contratto dice di fermare): stesso risultato, `guscio NON fermato`, `yd: modello 0x0, chip 0x3`.
  Controllo: la stessa discesa dopo il primo tick attivo (tempo 25) dà 0 differenze in 3 semi; con la salita prima
  del tick 0 (l3) e la discesa nella finestra il guscio si ferma (regola dell'impulso), quindi il buco è solo con il
  valore iniziale della dichiarazione. T10 non lo vede perché tutte le sue forme usano `clka=2` con fase 0 (primo
  tick attivo = tick 0).
- Correzione proposta: (1) una riga R con lo stesso valore che il guscio crede già vuol dire che la porta aveva
  un altro valore iniziale (come già fa il controllo dei clock): trattarla come "valore iniziale 1 visto" e non
  saltarla; (2) applicare `_reset_prima_del_tick0` a ogni cambio prima del tempo del **primo tick attivo**, non di
  `t_zero` (o, in alternativa, fermarsi se un reset attivo basso vale 1 in qualunque momento prima del primo tick
  attivo e poi scende prima di esso). Aggiungere a `misura_t10.py` una forma con tutte le fasi ≥ 1.

### 2. ALTO: Q5 non vede un `++` dentro l'indice di un `<=` (accettato, 10.000 differenze su 10.000)

- Dove: `lab/rtl-fpga/fase1/fnxir/converti.py` r. 369-370 (`nonbloccanti`: ogni riferimento sotto il lato
  sinistro di un `<=` è escluso, anche quelli negli indici). `RISULTATI-n5.md` §5 dice che "scritta con `=`" vuol
  dire ogni riferimento in scrittura che non sta a sinistra di un `<=`, "anche `++`"; un `++` nell'indice sta
  sintatticamente a sinistra del `<=` ma è una scrittura bloccante di `i`.
- Prova (eseguita, `/tmp/rev11e3/q5/run.sh`: `converti.py` di oggi, poi `prova_q.py` e `banco_q.cpp` del repo
  contro Verilator, semi 7/11/23; `converti2.py --clock clk=2` accetta lo stesso file):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, y = 1'b0;
    reg [1:0] i = 2'd0; reg arr [0:3];
    always @(posedge clk) r1 <= a;
    always @(posedge clk) arr[i++] <= r1;
    always @(posedge clk) y <= i[0] ^ arr[2];
    assign y_o = y; assign r_o = i[1];
  endmodule
  ```
  `qb: ACCETTATO, differenze 10000/10000/10000`. Nei primi cicli `r_o` è uguale e `y_o` è sempre opposta (Verilator
  legge in `y` la `i` già incrementata, FNX-IR quella di prima). Controlli: con `i` non letta fuori (`qb2.v`) 0/0/0;
  con `i++` come istruzione a parte (`qb4.v`) il convertitore si ferma con "(Q5)". Quindi è il caso Q5, non un altro
  errore di traduzione.
- Correzione proposta: nel lato sinistro di un `<=` escludere solo la variabile scritta (la radice, come fa
  `_radici_scritte` in `forme_negedge.py`), non i riferimenti in scrittura negli indici o nelle chiamate dentro il
  lato sinistro. Aggiungere il file a `misura_q5.sh` e la forma a `casi_q5.py`.

### 3. ALTO: Q5 non vede i blocchi con il fronte nel corpo (accettati, ~5.000 differenze su 10.000)

- Dove: `lab/rtl-fpga/fase1/fnxir/converti.py` r. 343 (`con_fronte`: solo i blocchi con il fronte nella lista di
  sensibilità `sentreep`). `PROGETTO-n5.md` D7 e `RISULTATI-n5.md` §5: "una variabile scritta con `=` in un blocco
  con fronte ... si accetta solo se nessun altro la nomina".
- Prova (eseguita, stesso `run.sh`; Verilator compilato con `--timing`, che questi blocchi richiedono):
  `qa.v` = `q.v` del repo con `always @(posedge clk) r2 = r1;` scritto come `always begin @(posedge clk); r2 = r1;
  end`, e `qe.v` con `initial forever @(posedge clk) r2 = r1;`. Tutti e due:
  `ACCETTATO, differenze 5061/5092/5006` (gli stessi numeri di `q.v` prima della correzione). Il convertitore li
  accetta senza nessun messaggio, anche se `r2` è letto da un filo e da un altro blocco.
- Correzione proposta: contare come "blocco con fronte" anche ogni `always`/`initial` con un controllo di evento con
  fronte nel corpo (o fermare questi blocchi con un messaggio). Aggiungere `qa.v` e `qe.v` a `misura_q5.sh`.
- Nota sulle affermazioni: "14 controesempi su 14 fermati, 300 casi casuali senza risultati sbagliati" resta vero sui
  casi misurati (l'ho rifatto con un seme nuovo: 0 diversi su 60), ma il generatore scrive solo `always @(posedge
  clk)` con `=`/`<=` su registri interi, quindi non copre le forme dei rilievi 2 e 3. Dopo la correzione, scrivere
  nel file dei risultati quali forme di blocco con fronte il controllo copre.

### 4. BASSO: un registro scritto da due blocchi con clock diversi si ferma con un messaggio che non spiega

- Dove: messaggio da `lab/rtl-fpga/fase1/fnxir/fnx.py` r. 57, attraverso `converti2.py`.
- Prova: `/tmp/rev11e3/rif/r12.v` (`always @(posedge clka) q <= q + x; always @(posedge clkb) q <= q - 1;`),
  `converti2.py verilog --top r12 r12.v --clock clka=2 --clock clkb=6@1` → `ERRORE: registro: nome q ripetuto`.
  Si ferma (giusto), ma il messaggio non dice che il registro è scritto da due blocchi. Per la memoria la stessa
  forma ha già un messaggio chiaro (`converti2.py`, `_Fnx2Conv.memoria`); il contratto §4 non nomina il caso del
  registro.
- Correzione proposta: lo stesso controllo e lo stesso messaggio della memoria anche in `_Fnx2Conv.registro`, e una
  riga in §4 del contratto.

## Cosa non ho provato

- La cella `EICG_wrapper` (strada FIRRTL con porte di clock con abilitazione) e 2×PicoRV32: non rifatti.
- I banchi C++ delle forme non supportate di §5: non rifatti.

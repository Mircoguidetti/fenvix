# N5, codice: revisore esterno, giro 4 (18/12/2026)

## Chi sono e cosa ho fatto

- Istanza nuova di Claude, revisore esterno indipendente. Ho ricevuto solo i file e la domanda; non ho letto i rapporti
  degli altri revisori (`gstack/`, tranne i nomi dei file nella cartella) né cartelle di altri in `/tmp`.
  Non ho cambiato file del repo tranne questo rapporto; niente pull, commit o push.
- File letti: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`; `fnxir2/` (`calendario.py`, `abbassa.py`, `interprete2.py`, `converti2.py`,
  `forme_negedge.py`, `banco2.py`, `prova2.py`, chip, file `risultato_*`), `guscio/` (`guscio.py`, `misura_t10.py`,
  chip, `risultato_misura_t10.txt`), `q5/` (`casi_q5.py`, file `risultato_*`), `prova-divisore/controesempi/`
  (`misura_q5.sh`, `misura_q5_giro3.sh`, `prova_q.py`, `banco_q.cpp`, alcuni `.v`, file `risultato_*`);
  `git diff db4cba6b HEAD -- lab/rtl-fpga/fase1/fnxir/converti.py` e le parti di `converti.py` usate da `converti2.py`
  (`_usa_clock`, `_stato`, `_porta_lettura`, `_scrivi_porte`, `memorie_con_clock_diversi`).
- Strumenti: `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, circt-verilog e firtool di
  `/home/claude/strumenti`). Tutto il mio lavoro in `/tmp/rev11e4` (chip, banchi, runner `g/corri.py`, `g/casi.py`,
  `q/prova.sh`).

Cosa ho rifatto (comandi eseguiti, risultati veri):

| Prova | Esito |
|---|---|
| `prova2.py` su `due.v` (clka=2, clkb=6@1), 3 semi × 2 modi × 500 tick attivi | 0 differenze |
| Chip miei contro Verilator con `prova2.py`, modi v2 e v0: `c1.v` (3 clock, discesa con reset attivo basso, memoria fra domini, sotto-modulo con `negedge clk or negedge rn`; 3 calendari: 4@1/6/10@4, 2/2/2, 8@3/4@1/6@2), `c2.v` (stessa porta `r` attivo alto per un registro e attivo basso per un altro, valori iniziali `reg = 77`, `initial o = 8'h99`, due istanze), `c3.v` (sotto-modulo istanziato due volte con clock diversi, memoria in ogni istanza, registro di 70 bit in discesa con reset alto) | 0 differenze in tutte le corse (c1: 12 corse da 800; c2: 6 da 600; c3: 4 da 700) |
| Strada FIRRTL, chip mio `f1.fir`: `AsyncReset`, memoria con lettura a latenza 1 su `clock2` e scrittura su `clock`, 3 calendari × 2 semi × 2 modi | 0 differenze (12 corse da 600) |
| Forme non supportate mie: `.rn(~r)` su un sotto-modulo, `posedge clkb or negedge rst` con `if (rst)`, `@(edge clkb)`, registro scritto a pezzi da due blocchi (posedge/posedge e posedge/negedge) | tutte fermate con un messaggio (una con un messaggio sbagliato: rilievo 2) |
| PicoRV32 col `converti.py` di oggi | sha256 `72a19ad2…cbeb`, uguale a quello dichiarato |
| `misura_q5.sh` e `misura_q5_giro3.sh` | 14 + 4 = 18 su 18 fermati con "(Q5)" |
| Q5, 16 chip miei a un clock (variabili statiche di funzioni e task, bloccante che fa da stato nel blocco, scritta solo a volte, array scritto con `=`, `++`, `t = t + 1` con azzeramento, funzione che scrive una variabile del modulo, blocco con nome letto con nome gerarchico, uscita scritta con `=`, sotto-moduli in un `generate`, task che legge una bloccante da un altro blocco, `integer` di ciclo) | nessuno accettato e sbagliato: 5 accettati con 0/0/0 differenze (3 semi × 10.000 cicli), gli altri fermati |
| Guscio: 27 corse di banco SystemVerilog miei (9 forme) su `c2.v` con fasi diverse (ca=4@1, cb=6@2): reset con `=` fra i fronti, con `<=` su `posedge ca`, su `negedge cb` (stesso istante di `posedge ca`), su `negedge ca`, su un fronte non usato; `s_n = 1` dalla dichiarazione; `s_n` che sale prima del tick 0; `s_n` che scende e `r` che sale con `<=` al primo fronte usato | 0 differenze, nessuna fermata |
| Guscio: clock fatti nel banco con `=` in 4 modi nuovi (`initial forever @(posedge clka)`, `#0` dopo il fronte, `always @(t)` da una `t` fatta con `=`, sotto-modulo del banco) e uno con `<=` passando da `always @(f)` (chip `g1.v`) | i 4 con `=`: 0 differenze; quello con `<=`: FERMATO (senza fermata il modello sbaglia) |
| Guscio: fermate del contratto §5 con banchi miei: impulso di `r` con `#0` sul fronte; ingresso e reset cambiati con `#0` fra due fronti dello stesso istante | FERMATO in tutti i casi |

## Esito

**Pulito**: 0 critici, 0 alti provati. 1 medio, 1 basso.

Risposte brevi alla domanda:
- Modello a più clock (convertitore v2, abbassamento, Interprete2, calendario): nei casi supportati che ho provato dà
  gli stessi valori di Verilator (registri, memorie e uscite a ogni tick attivo, modi v2 e v0); nei casi non
  supportati che ho provato si ferma. Non ho trovato un caso supportato con risultato sbagliato senza fermata.
- Il banco vede gli errori: ho letto `risultato_test_guasti.txt` (17 guasti, 19 corse giuste) e il confronto in
  `banco2.confronta2` (stretto con la copia 0, calendario del banco scritto a parte); non ho trovato un buco.
- Guscio: nessun risultato sbagliato senza fermata nei miei banchi. C'è una fermata falsa in una forma provata, e
  una fermata del contratto che non scatta, tutte e due solo con un ingresso (non reset) che parte da un valore
  diverso da 0 nella dichiarazione (rilievo 1).
- Q5: ferma i 18 controesempi; con 16 chip miei nessun accettato e sbagliato; PicoRV32 con lo stesso sha256.

## Rilievi

### 1. MEDIO — guscio: il valore iniziale di un ingresso (non reset) è preso come 0

- Dove: `lab/rtl-fpga/n5-clock/guscio/guscio.py:224` (`valore = {n: iniziale.get(n, 0) ...}`: `iniziale` esiste solo
  per le porte di reset), usato dal controllo a r. 237-238 (`per_istante[t].get(n) != valore[n]`). Il valore iniziale
  della dichiarazione non scrive righe `I` (r. 95, `always @({n})`), quindi il guscio crede 0.
- Effetto: (a) **fermata falsa nella forma (b)**, che il contratto §5 dà per provata ("ingressi cambiati con `<=` sul
  fronte"): se l'ingresso parte da un valore ≠ 0 nella dichiarazione, al primo `<=` sul fronte il guscio campiona il
  valore vecchio (giusto), lo confronta con 0 e si ferma con "il guscio campiona già il valore nuovo"; (b) **fermata
  (h) che non scatta**: un ingresso che parte da `8'h55` e va a 0 con `=` sul primo fronte non ferma il guscio (il
  contratto §5 dice che "un ingresso cambiato con `=` nello stesso istante del fronte" si ferma). In Verilator il
  modello resta giusto nei due casi (0 differenze), quindi nessun risultato sbagliato.
- Prova (banco di `misura_t10.py`, forma (b), chip `due.v`, `--clock clka=2 --clock clkb=6@1`, T = 10, t_zero = T,
  3000 tick base, runner `/tmp/rev11e4/g/corri.py` che usa `guscio.genera_sv`, `leggi_registro`, `tick_da_fronti`,
  `rigioca` del repo; cambia solo la dichiarazione `reg [7:0] x = 8'h55;` al posto di `x = 0`):

  ```
  always @(posedge clka) x <= $urandom;
  always @(negedge clka) begin #(T-1); if ($urandom % 30 == 0) rst = ~rst; if ($urandom % 30 == 0) rst_n = ~rst_n; end
  ```
  Risultato, semi 1, 2, 3: `FERMATO (tempo 10: x cambia nello stesso istante dei fronti e il guscio campiona già il
  valore nuovo ...); senza fermata: 0 differenze`. Con `x = 0` (forma (b) del repo) e con lo stesso chip `c2.v` mio:
  0 differenze, nessuna fermata. Stessa cosa sul mio `c2.v` (ca=4@1, cb=6@2, `d = 8'h55`): FERMATO a tempo 20, senza
  fermata 0 differenze; con `d = 0`: 1000 tick attivi, 0 differenze.
  Parte (b): stesso banco con `x = 8'h55`, `initial begin @(posedge clka); x = 0; end` e poi `x = $urandom` con `=` a
  `#(T-1)` dopo `negedge clka`: 2000 tick attivi, 0 differenze, **nessuna fermata**; lo stesso da `x = 0` a `8'h55`:
  FERMATO.
- Correzione proposta: dare al guscio il valore iniziale di ogni ingresso, per esempio una riga scritta dal guscio
  in un `initial` (i valori della dichiarazione sono già messi prima dei processi) usata come punto di partenza di
  `valore`; poi rifare la forma (b) e la (h) anche con ingressi che partono da un valore ≠ 0. Oppure scrivere nel
  contratto §5 che le regole valgono con gli ingressi a 0 prima del tick 0.

### 2. BASSO — convertitore v2: messaggio sbagliato per un registro scritto da due blocchi, uno in discesa

- Dove: `lab/rtl-fpga/n5-clock/fnxir2/converti2.py:235-240` (`_sorgente_negedge` vuole che **ogni** blocco che scrive
  la variabile abbia la forma giusta) e r. 249 (messaggio).
- Prova: `/tmp/rev11e4/u/pv.v`

  ```
  module pv(input clka, input clkb, input [3:0] x, output [7:0] y);
    reg [7:0] v;
    always @(posedge clka) v[3:0] <= v[3:0] + x;
    always @(negedge clkb) v[7:4] <= v[7:4] ^ v[3:0];
    assign y = v;
  endmodule
  ```
  `prova2.py pv.v --top pv --clock clka=2 --clock clkb=6@1` → `ErroreConversione: registro alla riga 18: clock in
  discesa non scritto come `negedge porta` nel sorgente: non supportato (D2)`. La discesa è scritta proprio come
  `negedge clkb`; il motivo vero è "registro scritto da più di un blocco always" (con `posedge clkb` al posto di
  `negedge clkb` il convertitore dà il messaggio giusto: "registro v: scritto da più di un blocco always"). La
  conversione si ferma (giusto), solo il messaggio porta fuori strada.
- Correzione proposta: in `_sorgente_negedge`/`_controlla_discesa`, se la posizione ha più di un blocco, fermarsi con
  il messaggio "scritto da più di un blocco always" prima del controllo della forma.

## Cose guardate che non sono rilievi

- 2×PicoRV32: la maschera P1 copre tutti i 286 nomi (284 registri + 2 memorie, nessun reset asincrono né discesa),
  quindi lì lo stato si confronta solo sui bit uguali nelle copie 0 e 1. È scritto in `RISULTATI-n5.md` §2 con il
  limite; non è un errore.
- Q5 più stretto: per esempio un `integer i` usato come indice di ciclo in un blocco con fronte e in un `always @*`
  ora si ferma. È il costo scritto in §5 ("più stretto, scelta di D7"), non un errore.
- Tabella §5: le etichette "giro 2 / giro 3" dei commit `b2494300` e `02f40286` mescolano "versione dopo il giro N"
  e "giro che ha trovato il buco" (`risultato_q5_giro3_prima.txt` dice "02f40286 (giro 2)"); i numeri sono giusti.
- Conteggi verificati sui file: 27 casi del convertitore (20 fermate, 7 accettati), 224 corse delle forme, 17 guasti
  + 19 corse giuste, 108 corse di T6, 22 forme SV (11 provate, 11 fermate) e 5 C++, tabella dei 300 casi Q5.

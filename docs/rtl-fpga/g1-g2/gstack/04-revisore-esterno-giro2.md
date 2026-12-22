# G1-G2, revisore esterno, giro 2 (22/12/2026)

Revisore: un'altra istanza di Claude, indipendente (ha ricevuto solo i file e la domanda, nessuna skill usata).
Oggetto: `lab/rtl-fpga/g1-g2/` al commit 6876c057 (ramo `claude/agenti`). Prove solo in
`/home/claude/agw/rev-g12-est2/`; nessun file del repository cambiato tranne questo rapporto.

**Esito: PULITO** (0 CRITICO, 0 ALTO provati). Rilievi provati: 2 MEDIO, 3 BASSO.

Non ho trovato un chip o un banco legale che il convertitore accetta e con cui il guscio dà **uscite di porta**
sbagliate senza fermarsi. Ho trovato un caso dove un riferimento gerarchico a un bit di una porta dà il bit
sbagliato senza nessun messaggio (M1), e un caso dove il generatore si ferma per sbaglio su un chip legale (M2).

## Cosa ho controllato

- Codice letto per intero: `genera.py`, `programma.py`, `guscio_comune.cpp/.h`, `nomi.cpp/.h`, `prove/prova_x.cpp`, i
  banchi, i chip e tutti gli script. Confrontato con `fase2/modello/motore.cpp` (`fine()`, `stato()`, `extern "C"`) e
  con `fase2/compilatore/compila_fpga.py` (da dove vengono i posti di arrivo dello scambio).
- `rifai_g12.sh` rifatto da zero (sotto).
- 16 chip e banchi miei, ognuno costruito due volte (chip in Verilator e guscio generato, stesso banco), confrontati
  riga per riga (`confronta.sh`).
- Una copia rotta mia di `guscio_comune.cpp`, per vedere se la prova delle 2 istanze prende il guasto che dice.

## Confermati (veri, con la prova)

1. **Rifatto da zero.** `bash lab/rtl-fpga/g1-g2/rifai_g12.sh /home/claude/agw/rev-g12-est2/rifai`: 7 passi su 7
   come attesi, uscita 0, 1.611 s (27 min; 319 + 380 + 49 + 77 + 41 + 36 + 709 s). `risultato.txt` è uguale riga per
   riga a `risultati/risultato-rifai.txt`, tranne i tempi e la riga di `prova_x` sugli ingressi con X o Z: qui
   completa (`wa`, `ra`), come dice RISULTATI.md (taglio tolto dopo).
2. **Guscio uguale al chip su chip nuovi miei** (traccia uguale riga per riga, `confronta.sh`):
   - porte con un `typedef logic signed [7:0]` (`tdef/`): segno letto bene (`porte signed: ['d', 'q']`), uscita su un
     filo da 16 bit uguale;
   - porte `integer`, `byte`, `int` (`intp/`): tutte e 5 viste `signed`, uscite su fili più larghi uguali;
   - uscite costanti da 100 bit, da 70 bit con segno (`-70'sd5`), da 1 e da 8 bit (`kw/`): `assign` giusti
     (`70'h3ffffffffffffffffb`), traccia uguale;
   - programma diviso su 2 FPGA con **13 scambi** (`f2/`, 4 registri da 64 bit incrociati, 2.000 cicli): uguale. Lì
     l'uscita `w` nella sezione OUT sta su un posto di arrivo (core 1, registro 26) e il guscio la legge giusta dal
     padrone del registro (core 0, registro 8);
   - due istanze in catena: la seconda con il **clock preso da un'uscita della prima** e un ingresso fatto da uscite
     di tutte e due, la prima con l'ingresso legato in giro alla sua uscita (`fb/`, 41 righe): uguale;
   - fronte del clock al tempo 0 (`initial clk = 1`, `e0/`) e banco con assegnamenti bloccanti subito dopo
     `@(posedge clk)` (`race/`): uguale in Verilator.
3. **La prova delle 2 istanze prende davvero lo stato in comune.** Copia rotta `mut/comune-condiviso.cpp` (la seconda
   apertura dà lo stesso guscio della prima): con `banco/tb_largo2.sv` la traccia si separa da quella del chip alla
   riga 4 (`mut/l2/`).
4. **Le altre prove rotte** (bit sbagliato, uscite in ritardo, `.fnxm` sbagliato, guscio senza segno, due copie di
   `guscio_comune.cpp` per X/Z e maschera, `NOMI_ROTTO`) fanno fallire la loro prova nella corsa del punto 1, come
   dice RISULTATI.md. "Senza segno: diversa in tutte le 5.000 righe": vero (5.000 righe diverse su 5.000,
   `g12r3/segno`).
5. **Il convertitore si ferma in modo visibile** (non dà un guscio sbagliato) su: `always @(negedge clk)`,
   `$readmemh` in un `initial`, un'uscita senza assegnamento, porte a più dimensioni (`logic [3:0][7:0]`), un valore
   di default su una porta d'ingresso (`input logic [7:0] k = 8'h10`), un valore iniziale su una porta.
6. **Numeri.** PicoRV32: 18 uscite = 6 + 5 `mem_la_*` + 4 `pcpi_*` + 3 (`eoi`, `trace_*`); 13 riprodotte = 11 registri +
   2 costanti. `trace_data` (36 bit) è l'uscita più larga, quindi il bit rotto sta lì. `motore.cpp` ultimo commit
   16/12, `g0-u0/guscio/` 21/12 16:34 (`git log`).

## Rilievi (provati)

### M1, MEDIO: il guscio non tiene l'intervallo delle porte (`[0:7]`, `[8:1]`); un bit letto con un nome gerarchico è sbagliato senza messaggio

`_decl` scrive sempre `[w-1:0]`. Il valore della porta collegata per nome resta uguale, ma un banco che legge un
bit della porta con un nome gerarchico (`dut.q[0]`) legge un altro bit.
Prova (`asc/`): `module asc (input clk, input [0:7] d, input [8:1] e, output reg [0:7] q, output reg [8:1] r)` con
`q <= d; r <= e;`, banco che stampa `q`, `r`, `dut.q[0]`, `dut.r[8]`, `dut.r[1]`:
- chip: `1 q=01 r=80 dut.q[0]=0 dut.r[8]=1 dut.r[1]=0`
- guscio: `1 q=01 r=80 dut.q[0]=1 dut.r[8]=0 dut.r[1]=0` (e alle righe pari `dut.r[1]` 1 contro 0).

`q` e `r` sono uguali; i bit gerarchici no. Su `dut.q[0]` Verilator non dà nessun avviso; su `dut.r[8]` solo un
`%Warning-SELRANGE`, nascosto da `-Wno-fatal` come nelle prove. RISULTATI.md dice "le stesse porte con le stesse
larghezze e lo stesso segno" e non mette l'intervallo fra i limiti. MEDIO e non ALTO: servono una porta con un
intervallo non `[w-1:0]` e un riferimento gerarchico a un suo bit. Come si sistema: leggere `left` e `right` dal
tipo della porta nello stesso albero di Verilator che `segni_da_verilog` legge già, e scriverli nel modulo (la DPI
resta `[w-1:0]`: il valore è lo stesso). Oppure fermarsi se l'intervallo non è `[w-1:0]`.

### M2, MEDIO: su un chip con le porte alla vecchia maniera (Verilog-1995/2001) il generatore si ferma per sbaglio

`segni_da_verilog` tiene solo le `VAR` con `varType == 'PORT'`. Quando una porta è dichiarata nel corpo del modulo
e poi dichiarata di nuovo come `reg` o `wire` (`output [7:0] q; reg [7:0] q;`, stile molto comune nel Verilog più
vecchio), Verilator dà `varType` `VAR` o `WIRE` con `direction` `OUTPUT`, e la porta manca.
Prova (`nonansi/`):
- `module nonansi2(clk, d, q); input clk; input [7:0] d; output [7:0] q; reg [7:0] q; always @(posedge clk) q <= d + 8'd1;`
  → `genera.py: porte del sorgente diverse da quelle del FNX-IR: ['q']`. Il convertitore invece lo accetta:
  `programma.fnx_da_verilog` dà `reg %1 q 8 0`, `next %1 %3`, `out q %1`.
- stessa cosa con `wire [7:0] q;` (`chip4.v`) e con `reg signed [7:0] q; wire signed [7:0] r;` (`chip.v`, `['q', 'r']`).
- con `output reg [7:0] q;` nel corpo (`chip3.v`) invece va.

Si ferma (non dà valori sbagliati), ma su un chip legale e con un messaggio che fa pensare a un errore del
convertitore. L'unica strada per andare avanti, `--fnx` con `--nessun-segno`, è sbagliata proprio quando la porta
ridichiarata è `signed` (come in `chip.v`). Come si sistema: prendere le `VAR` con `direction` diversa da `NONE`
(nell'albero di questi chip c'è una sola `VAR` per porta, con il tipo già unito; `nonansi/j/`).

### B1, BASSO: al tempo 0, prima dell'`initial` del guscio, le uscite non hanno ancora il valore iniziale

Prova (`t0/`): chip con `reg [7:0] r = 8'h5A; assign q = r;`, banco con `initial $display("t0 q=%h", q);`: chip
`t0 q=5a`, guscio `t0 q=00`. Dopo `#1` tutti e due danno `5a`. In Verilator l'`initial` del banco gira prima di
quello del guscio. RISULTATI.md dice "Prima del primo fronte le uscite valgono il valore iniziale dei registri": non è
vero al tempo 0. Basta scriverlo fra i limiti (o dare il valore iniziale nella dichiarazione delle uscite
`reg ... = valore`, che il generatore conosce già: è quello di `fnxg_iniziali`).

### B2, BASSO: frase sul tempo

"In tutto circa 3 h 15 min di lavoro mio: un quarto della stima bassa, ancora molto meno: per la regola del
progetto ...": 3,25 h su 11 h fa il 30%, non un quarto. Il resto della frase è spezzato ("ancora molto meno: per
la regola del progetto il codice va riletto da capo ...").

### B3, BASSO: "le uscite si leggono sempre dalla fotografia" non vale per il guscio

La frase sta nel riquadro "NON verificato", dove si parla del guscio. Ma il guscio non legge le porte di uscita
dalla voce OUT. `testo_cpp` mette `TIPO_OUT = FNXN_REG` e i nomi dei registri (`NOMI_OUT`). Quindi `fnxn_leggi`
legge il padrone con `fnxm_leggi_v`, non la fotografia: è la cosa giusta (confermato 2, `f2/`). La fotografia per
le uscite la usa solo G2 (`prova_nomi.py`). In più, con questo compilatore, il ramo "registro letto dalla
fotografia" non si può raggiungere. I posti di arrivo dello scambio sono solo i posti degli ingressi `x:NOME`
(`compila_fpga.py` r. 9-12 e 110-122: `scambi[...].append(con_f(p, posto))` per i posti di `x:NOME`), mai il
padrone di un registro. "Mai eseguito con un caso vero" è quindi vero per costruzione, non solo per caso. Basta
scriverlo così.

## Aperti (non provati come errori)

- Collegamento delle porte per posizione: dichiarato come limite. Però l'ordine del sorgente è nello stesso albero
  di Verilator, quindi tenerlo costerebbe poco. Con un chip che alterna ingressi e uscite, un banco collegato per
  posizione collega male. Non l'ho provato oltre, perché è un limite scritto.
- `genera.py` non ha opzioni per `-D` e `-I`: un chip che le vuole non passa (si ferma, non sbaglia).
- Il ramo X/Z in un simulatore a 4 stati e il fronte al tempo 0 in altri simulatori restano non verificati, come
  dice RISULTATI.md.

## Prove eseguite (cartella `/home/claude/agw/rev-g12-est2/`)

| Prova | Cosa | Risultato |
| --- | --- | --- |
| `rifai/` | `rifai_g12.sh` da zero | 7/7, uscita 0, 1.611 s, numeri uguali |
| `asc/` | porte `[0:7]` e `[8:1]`, bit gerarchici | porte uguali, `dut.q[0]` 0 contro 1 (M1) |
| `nonansi/` | porte dichiarate e poi ridichiarate `reg`/`wire` | generatore fermato, convertitore va (M2) |
| `t0/` | lettura al tempo 0 | `5a` contro `00` (B1) |
| `tdef/`, `intp/` | `typedef signed`, `integer`/`byte`/`int` | uguali |
| `kw/` | costanti da 100, 70 (con segno), 1, 8 bit | uguali |
| `f2/` | 2 FPGA, 13 scambi, 2.000 cicli | uguali |
| `fb/`, `e0/`, `race/` | catena con il clock da un'uscita, fronte al tempo 0, assegnamenti bloccanti | uguali |
| `mut/l2/` | copia rotta con lo stato in comune fra istanze | presa alla riga 4 |
| `neg/`, `meminit/`, `undr/`, `pk/`, `defp/` | negedge, `$readmemh`, uscita senza assegnamento, porte a più dimensioni, default su una porta | convertitore fermato (visibile) |

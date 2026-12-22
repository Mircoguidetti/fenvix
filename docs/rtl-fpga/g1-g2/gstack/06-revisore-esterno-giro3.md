# G1-G2, revisore esterno, giro 3 (22/12/2026)

Revisore: un'altra istanza di Claude, indipendente (ha ricevuto solo i file e la domanda, nessuna skill usata).
Oggetto: `lab/rtl-fpga/g1-g2/` al commit d676fbc1 (ramo `claude/agenti`, albero di lavoro uguale al commit per
quei file). Prove solo in `/home/claude/agw/rev-g12-est3/` (chip in `chip/`, banchi in `banco/`, script
`script/prova.sh`: genera il guscio, costruisce chip e guscio con lo stesso banco in Verilator e confronta le
tracce riga per riga). Nessun file del repository cambiato tranne questo rapporto.

**Esito: PULITO** (0 CRITICO, 0 ALTO provati). Rilievi provati: 2 MEDIO, 2 BASSO.

Non ho trovato un chip legale che il convertitore accetta con cui il **valore di una porta** collegata per nome
sia sbagliato senza fermarsi. Ho trovato due casi dove il guscio dà valori sbagliati senza nessun messaggio con un
banco legale: un bit letto con un nome gerarchico su una porta con un `typedef` (M1), e una scrittura gerarchica
del registro di un'uscita (M2).

## Rifatto da zero

`bash lab/rtl-fpga/g1-g2/rifai_g12.sh /home/claude/agw/rev-g12-est3/rifai` (12:18-12:47 UTC):

- 7 passi su 8 come attesi: nomi 425 s, nomi-rotto 365 s, largo 59 s, largo-piu 85 s, segno 47 s, x 38 s,
  vecchio 31 s. Numeri uguali a RISULTATI.md: tabella di `prova_nomi.py` (6.600/105, 6.600/123, 2.400/60,
  39.600/84, 39.600/105; 89 scambi), versione rotta presa ai cicli 8, 7, 47, 49 (`gerarchia` saltato), `largo`
  rotto diverso alla riga 5 e in ritardo alla riga 1, `.fnxm` sbagliato fermato, segno (`nosegno` diverso dalla
  riga 1, `fffd` contro `00fd`), X e Z (48.108 bit, 18.000 pezzi, le due copie rotte prese ai cicli 3 e 0),
  `vecchio` (tempo 1 `t1 5a 81 3c`, `intervalli` diversa).
- passo `pico`: uscita 1, ma **non per il guscio**: la costruzione del banco UVM si è fermata per disco pieno
  (`costruisci-gus-uvm17.log`: "No space left on device"; `df -h /`: 605 MB liberi, il disco è pieno di file
  che non sono miei). Le altre 6 varianti danno quello che dice RISULTATI.md: `rtl-porte`, `gus-porte` e
  `gus2-porte` (89 scambi) `tutto 05a0b1b32028b015`, `altre 232cf090af3908ad`, 621.533 Vcycle; `ritardo-porte`
  "G0 base: ERRORE: nessun trap"; `rotto-porte` `altre ee8cbafef9e9b8f5`; `gus-base` OK. Ho riprovato la sola
  costruzione UVM con `-j 1`: si ferma di nuovo per disco pieno (`ar: ... No space left on device`, 582 MB scritti).
  Il banco UVM dietro il guscio resta **aperto** per me (vedi "Aperti").

## Confermati (veri, con la prova)

1. **Righe citate**: `picorv32.v` r. 1038 (`pcpi_insn <= WITH_PCPI ? mem_rdata_q : 'bx;`), 1476, 1512, 1668
   (`eoi`); `picorv32.fnx` r. 2313 e 2316 (`out pcpi_insn %174`, `out eoi %174`) con `%174 = const 32 #0`;
   `adder.fnx2` r. 10, 19, 34; `g0-u0/RISULTATI.md` r. 106 (37,561 µs); `g0-u0/risultati/rifai.txt` r. 11
   (`tutto 05a0b1b32028b015`). Tutte giuste.
2. **Guscio uguale al chip su chip nuovi miei** (traccia uguale riga per riga):
   - intervalli con parametri: `input [W-1:0] d; output reg [0:W-1] q; output reg [W:1] r;` con
     `initial q = S` e `S = -3` (`parm/`): il guscio ha `[0:7] q = 8'hfd`, `[8:1] r`; `q`, `r`, `dut.q[0]`,
     `dut.r[1]` uguali;
   - ingressi `[0:7]`, `[8:1]` e `signed [3:-4]` usati bit per bit nel chip (`inr/`): uguali;
   - porte alla vecchia maniera con `signed` solo nella dichiarazione `reg` (`output [7:0] q; reg signed [7:0] q;`,
     `vsig/`): il guscio le scrive `signed`, uscite su fili da 16 bit uguali;
   - `typedef` di un `typedef logic signed [7:0]`, porta `enum` (`tdef2/`); `byte`, `int` (`tdef/`): segno giusto,
     valori uguali;
   - clock usato anche come dato (`q <= d + {7'b0, clk}`, `ckd/`): uguale;
   - registro che non cambia mai (`k <= k`, `reg [7:0] k = 8'h77`, `kreg/`): il convertitore lo fa costante, il
     guscio dà `77` anche al tempo 1;
   - tre istanze in catena, la terza con il clock preso da un'uscita della prima, un ingresso legato in giro
     (`cat3/`, valore iniziale nella dichiarazione): uguale;
   - programma diviso su 2, 3 e 4 FPGA con 6 registri da 64 bit incrociati (`croce2/3/4`, 20, 24 e 24 scambi,
     300 cicli): uguale;
   - chip chiamato `x` (nessuno scontro fra `fnxg_x_*` generato e `fnxg_x_ferma` comune): uguale.
3. **Il convertitore o `genera.py` si fermano con un messaggio** (nessun guscio sbagliato) su: reset asincrono
   (`ares/`: "1 uscite non sono registri né costanti ... q"), `always @(negedge clk)` (`neg/`), due clock (`due/`),
   memoria con valori iniziali (`initial` con `for`, `$readmemh`, `mem[0] = ...`: `meminit/`, `memhex/`,
   `meminit2/`), porta `logic [3:0][1:0]`, porta `struct packed` ("registro q di tipo !hw.struct ... non
   supportato", `sts/`), porta `inout` (`io/`, `io2/`), valore iniziale su una porta ANSI.

## Rilievi (provati)

### M1, MEDIO: una porta con un `typedef` di un vettore (`typedef logic [0:7] rev_t`) perde l'intervallo; un bit letto con il nome gerarchico è sbagliato senza messaggio

`porte_da_verilog` (genera.py r. 91-92) legge `range` dal tipo puntato da `dtypep`. Per una porta con un
`typedef` quel tipo è un `REFDTYPE`, che non ha `range` (ha solo `signed`, che Verilator copia: per questo il
segno va). Quindi l'intervallo diventa `None` e il guscio scrive `[w-1:0]`.

Prova (`w-tdef/`, chip `chip/tdef.sv`, banco `banco/tb_tdef.sv`):
- `typedef logic [0:7] rev_t; ... output rev_t r; ... r <= b;`, il banco stampa `r` e `dut.r[0]`;
- albero di Verilator (`--json-only`): `r {'type': 'REFDTYPE', 'name': 'rev_t', 'range': None, ...}`, mentre
  `b {'type': 'BASICDTYPE', 'range': '7:0'}`;
- resoconto di `genera.py`: `intervalli diversi da [w-1:0]: []`; nel modulo: `output reg [7:0] r = 8'h0`;
- traccia, riga 3: chip `r=0d r0=0`, guscio `r=0d r0=1` (anche alla riga 5: `r=27`, 0 contro 1). Uscita 0 di
  tutti e due, nessun messaggio.

È lo stesso guasto chiuso al giro 2 per `[0:7]` scritto a mano, che resta aperto quando l'intervallo arriva da un
`typedef` (molto comune in SystemVerilog). RISULTATI.md dice "Segno e intervallo di ogni porta (`[0:7]`, `[8:1]`)
si leggono dal sorgente" e fra i limiti mette solo "struct impacchettate, typedef di struct", che il convertitore
non accetta nemmeno (`sts/`). MEDIO e non ALTO, come al giro 2: il valore della porta è giusto, serve un
riferimento gerarchico a un suo bit. Come si sistema: seguire `refDTypep` del `REFDTYPE` (e i `typedef` in catena)
fino al tipo con l'intervallo; oppure fermarsi quando il tipo di una porta più larga di 1 bit non ha un intervallo
letto.

### M2, MEDIO: una scrittura gerarchica del registro di un'uscita (`dut.q = ...`) si perde senza messaggio

Il guscio tiene lo stato nel motore; la porta `q` del modulo generato è solo una copia. Un banco che scrive la
porta con un nome gerarchico (legale: `q` nel chip è un `reg`, e anche nel guscio) cambia la copia, non il
registro del motore; al fronte dopo il guscio rimette il valore del motore.

Prova (`w-acc/`, chip `chip/acc.v`: `reg [7:0] q = 8'h00; always @(posedge clk) q <= q + d;`, banco
`banco/tb_acc.sv`: `d = 1`, `initial begin #1 dut.q = 8'h40; end`):
- chip: `1 q=41`, `2 q=42`, `3 q=43`, `4 q=44`;
- guscio: `1 q=01`, `2 q=02`, `3 q=03`, `4 q=04`; uscita 0, nessun messaggio.

I riferimenti gerarchici a un registro interno (`dut.u0.cnt = ...`) non si costruiscono (il guscio non ha quel
nome), quindi si vedono; quelli alle porte a registro invece si costruiscono e danno valori sbagliati. RISULTATI.md
non lo dice fra i limiti. Lo stesso dovrebbe valere per `force`/`release` su una porta a registro, ma **non l'ho
provato**. MEDIO e non ALTO: serve un banco che scriva dentro il chip; i banchi normali (e quelli di G0) non lo
fanno. Come si sistema: al fronte, prima di `fnxg_..._ciclo`, confrontare ogni porta a registro con l'ultimo valore
scritto dal guscio (`fnx_t_NOME`); se è diversa, scriverla nel registro del motore con `fnxn_scrivi` (G2 lo sa già
fare, con le copie) oppure fermarsi con un messaggio; e scriverlo fra i limiti.

### B1, BASSO: un'uscita con il valore iniziale dato in un `initial`, usata come clock di un'altra istanza, dà un fronte in meno al tempo 0

La correzione del giro 2 mette il valore iniziale nella dichiarazione della porta (`output reg t = 1'h1`): al tempo
0 non c'è nessun cambio. Nel chip con `initial t = 1;` il valore passa da 0 (o da X) a 1 al tempo 0, e Verilator ci
vede un fronte di salita.

Prova (`w-cat2/` contro `w-cat3/`, banco `banco/tb_cat.sv`: tre istanze, la terza con `.clk(t1)`):
- chip con `output reg t; initial t = 1;` (`chip/cat.v`): tracce **diverse in tutte le 40 righe** (riga 1: chip
  `5d 03 03 000`, guscio `5d 03 00 001`; la terza istanza resta sfasata);
- stesso chip con `reg t = 1'b1;` nella dichiarazione (`chip/cat3.v`): tracce uguali.

BASSO e non MEDIO: per lo standard, al tempo 0 l'ordine fra un `initial` e un `always @(posedge t)` non è fisso
(il fronte c'è o non c'è a seconda del simulatore), quindi il chip ha già una corsa e quello che dà il guscio è uno
dei risultati possibili. Ma in Verilator, il simulatore delle prove, il risultato è diverso, la differenza è nata
con la correzione del giro 2 (il banco `fb/` del giro 2 dava tracce uguali) e RISULTATI.md non la dice. Come si
sistema: scriverlo fra i limiti; oppure leggere dall'albero di Verilator se il valore iniziale è nella
dichiarazione o in un `initial`, e metterlo nella dichiarazione solo nel primo caso.

### B2, BASSO: la sezione "Tempo" non conta le correzioni del giro 2

"In tutto circa 3 h 15 min di lavoro mio, il 30% della stima bassa" conta la prima versione (6:30-8:20) e le
correzioni del giro 1 (8:40-10:50). Le correzioni del giro 2 vanno dal commit 6876c057 (10:53:12 UTC) al commit
d676fbc1 (12:08:46 UTC), circa 1 h 15 min di orologio (`git log --date=iso -- lab/rtl-fpga/g1-g2`), e non sono
contate. Con quelle il totale arriva fino a circa 4 h 30 min, cioè fino al 41% della stima bassa (4,5 su 11 h):
ancora molto meno della stima, ma il numero scritto è vecchio. Come si sistema: aggiungere il giro 2.

## Aperti (non provati da me)

- **Banco UVM dietro il guscio**: non costruito per disco pieno (sopra). Non dico che va né che non va; la riga di
  RISULTATI.md (UVM_ERROR 0, impronta 68aff4b0567ced7e) resta da rifare quando il disco ha spazio (la costruzione
  scrive più di 600 MB).
- `force`/`release` su una porta a registro (vedi M2).
- Simulatori a 4 stati: come RISULTATI.md, non provati.

## Riassunto per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 2 | M1 intervallo perso con un `typedef`; M2 scrittura gerarchica della porta a registro persa |
| BASSO | 2 | B1 fronte al tempo 0 in meno con `initial`; B2 tempo del giro 2 non contato |

Nota per chi lancia le prove: il disco `/` è pieno (605 MB liberi su 252 GB, con 69 GB usati secondo `df`); le
prove grandi (UVM) non si costruiscono finché qualcuno non libera spazio. Ho cancellato solo le mie cartelle di
costruzione.

# G1-G2: revisione da capo, revisore esterno (23/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude): ho ricevuto solo i file e le domande, non le conclusioni
di chi ha scritto il codice. Nessuna skill usata (come chiesto). Nessun file del repository cambiato tranne questo.
Prove in `/home/claude/agw/rev-dacapo-est/` (cartelle `obj-*` cancellate alla fine).

Commit: in checkout c'è `6c0e3a98` (un merge sopra `6db27969`); `git diff 6db27969 HEAD --stat -- lab/rtl-fpga/g1-g2`
è vuoto, quindi la cartella è quella di `6db27969`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054):** letti da capo `genera.py`, `programma.py`, `confronto_casuale.py`,
  `guscio_comune.cpp/.h`, l'inizio di `nomi.cpp`, `rifai_g12.sh`, l'inizio di `prova_vecchio.sh` e le sezioni
  "Cosa ha verificato", "Come funziona" e i limiti di `RISULTATI.md`. Provati 19 chip miei con banchi miei (chip in
  Verilator contro guscio generato da `genera.py`, stesso banco): 1 rilievo provato (sotto), 11 chip fermati con un
  messaggio, 7 con le stesse righe del chip.
- **NON verificato:** `rifai_g12.sh` non rifatto (come chiesto); `nomi.cpp` letto solo in testa; nessun simulatore a 4
  stati; i casi fuori da Verilator (per esempio un simulatore che arrotonda i ritardi come dice lo standard) non
  provati.

## Esito in breve

1. **Struttura: regge nel nucleo, è a toppe nella parte delle direttive.** Il guscio SV e la parte C++ sono piccoli e
   puliti. La strada dei controlli è a strati e coerente (convertitore che rifiuta ogni operazione che non conosce,
   controlli dall'albero di Verilator, confronto a ingressi a caso, fermate nel modulo generato), senza controlli che si
   contraddicono. La parte che rifà l'ambiente del file del chip (`direttive_da_verilog`, `macro_controllate`, circa 250
   righe di espressioni regolari che rifanno a mano un pezzo del preprocessore) è un insieme di toppe: ogni giro ha
   aggiunto un caso. Il rilievo qui sotto viene proprio da lì.
2. **Sì, un caso:** un `timescale` con una precisione più fine in un sotto-modulo del chip cambia i cicli e le uscite
   del banco, senza nessun avviso (ALTO). `RISULTATI.md` lo scrive fra i limiti, ma dice che "cambia solo il numero
   che stampa `%t` ... non i cicli né le uscite": questo è falso.
3. **Da rifare:** il modo di rifare l'ambiente del chip. Invece di ricostruire una direttiva alla volta, il guscio
   dovrebbe partire dai file del chip copiati byte per byte, cambiando solo i corpi dei moduli (sotto). Per il rilievo
   basta anche una toppa piccola, provata: un modulo vuoto con la precisione più fine dei moduli del chip.

Rilievi: CRITICO 0, ALTO 1, MEDIO 0, BASSO 0.

## Rilievo (ALTO): la precisione di un sotto-modulo cambia i cicli del banco, il guscio no, senza avvisi

**Cosa succede.** In Verilator 5.054 la precisione di tutta la simulazione è la più fine fra tutti i moduli. Un
ritardo del banco (`#1.25`) non si arrotonda alla precisione del banco (come vorrebbe lo standard) ma a quella di tutta
la simulazione. Il chip con un sotto-modulo a `1ps` porta la simulazione a 1 ps; il guscio ha solo il `timescale` del
modulo in cima (`1ns/100ps`), quindi la simulazione resta a 100 ps e lo stesso `#1.25` del banco diventa 1,3 ns.
Il banco con il chip e il banco con il guscio vanno a velocità diverse.

**Forma del chip, legale e comune:** un IP di due file con `timescale` diversi (per esempio un sotto-modulo di un
altro fornitore a `1ns/1ps`) e un banco a `1ns/100ps` con un clock a 400 MHz (`always #1.25 clk = ~clk`).

`c/mf/top.v`:
```
`timescale 1ns/100ps
module prec(input clk, input [7:0] d, output [7:0] q);
  sub u(.clk(clk), .d(d), .q(q));
endmodule
```
`c/mf/sub.v`:
```
`timescale 1ns/1ps
module sub(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
```
`c/tb_prec2.sv`:
```
`timescale 1ns/100ps
module tb;
  reg clk = 0; reg [7:0] d = 0; wire [7:0] q; integer n = 0;
  prec dut(.clk(clk), .d(d), .q(q));
  always #1.25 clk = ~clk;
  always @(posedge clk) begin d <= d + 8'd3; n <= n + 1; end
  initial begin #100; $display("a 100ns: %0d fronti, q %h", n, q); $finish; end
endmodule
```

**Comando e risultato** (`s/prova3.sh`: `genera.py --top prec --verilog c/mf/top.v c/mf/sub.v`, poi Verilator
`--binary` con i file del chip prima del banco, e con il guscio al posto dei file del chip):
```
$ s/prova3.sh mf prec c/tb_prec2.sv c/mf/top.v c/mf/sub.v
genera rc=0
a 100ns: 40 fronti, q 76          <- chip
guscio prec: 38 Vcycle
a 100ns: 38 fronti, q 70          <- guscio
```
`genera.py` esce con 0; il modulo e il resoconto non dicono niente della precisione (in testa al guscio c'è solo
`` `timescale 1ns/100ps``; il `` `timescale 1ns/1ps`` ripetuto alla fine del file non cambia niente, perché dopo non c'è
nessun modulo). Lo stesso con un solo file (`c/prec.v`, banco `1ns/1ns` con `#2.4`): chip 21 fronti `q 3d`, guscio 25
fronti `q 49`. Lo stesso con il banco compilato prima del chip, in un solo file `c/prec2.v` (`s/prova.sh prec2 ...`): chip 40 fronti `q 76`, guscio
38 `q 70`.

**Perché ALTO:** valori diversi in silenzio, con una forma legale e comune, e il testo del limite in `RISULTATI.md`
("cambia solo il numero che stampa `%t` ... non i cicli né le uscite") è falso.

**Come si sistema (provato a mano, una sola prova):** in fondo al guscio, un modulo vuoto mai istanziato con la
precisione più fine dei moduli del chip, e dopo di nuovo le direttive del chip:
```
`timescale 1ns/1ps
module fnx_precisione_prec; endmodule
`timescale 1ns/100ps
`timescale 1ns/1ps
```
Con questa aggiunta (`gen-mf-fix/guscio_prec.sv`) il guscio dà `40 Vcycle` e `a 100ns: 40 fronti, q 76`, come il
chip. La precisione più fine si prende già dall'albero di Verilator (`--json-only` ha la scala di ogni modulo) o dal
testo di `-E`. Non ho provato: `timeprecision` scritto dentro un sotto-modulo (stesso meccanismo, da provare con la
correzione) e un simulatore che non istanzia i moduli che restano senza padre.

## Domanda 1: la struttura

**Regge, a strati:**
- **Il guscio** (`testo_sv`, `testo_cpp`, `guscio_comune.cpp`): un `always @(posedge clk)` che passa gli ingressi, fa un
  Vcycle e scrive le uscite con `<=` (o `=` dove il chip usa `=`), più le fermate se il banco scrive un'uscita da
  fuori. Lo sha256 lega il modulo al suo `.fnxm`. Le parti sono piccole e si leggono bene.
- **Il convertitore** (fase 1, usato da fuori) rifiuta tutto quello che non conosce. Ho provato 11 forme comuni che
  danno un comportamento diverso nel motore, e tutte si fermano con un messaggio: `negedge` ("clock generato"),
  `q <= #1 d` (`llhd.prb`), `assign #2` (`llhd.delay`), `final`, `initial $display`, `$dumpvars`, `$readmemh`, la
  divisione (`divu` non supportata), `** 2` (`math.ipowi`), `$signed(c) + a` (estensione diversa fra circt e Verilator,
  presa) e una porta con un valore di serie (`input logic en = 1'b1`).
- **I controlli di G1** sopra il convertitore (albero di Verilator: uscite scritte con `=`, indici che possono uscire,
  `unique`/`priority`; rapporto del convertitore; confronto a ingressi a caso) si sommano senza contraddirsi: ognuno
  ferma, nessuno ne disfa un altro.
- I parametri sovrascritti dal banco (`#(.PASSO(5))`, `#(5)`, `defparam`) fermano la costruzione (`PINNOTFOUND`): una
  fermata, non valori diversi (provato).

**A toppe: l'ambiente del file del chip** (`PEZZO_TEMPO`, `direttive_da_verilog`, `macro_controllate`, `legami`,
`tolte`, la strada di riserva `NonSeguito`). Il guscio prova a rifare, una direttiva alla volta, quello che i file del
chip lasciano alla compilazione (timescale, timeunit dentro e fuori dai moduli, unconnected_drive, define, undef,
macro provate dal chip, guardie degli header). I commenti nel codice citano 64 volte un giro di revisione; quasi ogni
regola di questa parte viene da un controesempio. Il rilievo di questo giro è un altro pezzo dello stesso ambiente (la
precisione globale) che la ricostruzione non porta. Altro segno della stessa fragilità, **senza valori diversi**
(quindi non è un rilievo): i moduli si riconoscono con un'espressione regolare che vuole `module` all'inizio della
riga o dopo `;`, quindi `(* keep_hierarchy = "yes" *) module ua(...)` non si riconosce. Il resoconto scrive allora il
`timeunit` di dentro il modulo come "in testa" invece di "dentro il modulo" (`gen-ua`); qui il banco dà le stesse righe
(`a 120000: 12 fronti, q 22`), ma la regola dipende dal caso.

**Pezzi morti o mai provati (non sono rilievi):** in `uscite_bloccanti` il ramo che segue `assign porta = var` e le
porte delle istanze non è mai usato da una prova, perché il convertitore ferma prima quei chip (`RISULTATI.md` lo
dice); in `macro_controllate.trova(nome, da)` il parametro `da` non si usa; `except ErroreGuscio: raise` in `genera()`
non fa niente.

## Domanda 2: forme comuni non coperte che danno valori diversi

Una trovata e provata (il rilievo ALTO qui sopra). Le altre provate, con l'esito:

| Chip / banco (in `/home/claude/agw/rev-dacapo-est/c/`) | Esito |
| --- | --- |
| `neg.v` (`always @(negedge clk)`) | fermato dal convertitore |
| `rit.v` (`q <= #1 d`) | fermato |
| `ad.v` (`assign #2 q = r`, `wire #3`) | fermato |
| `fin.v`, `ini.v`, `dump.v`, `rom.v` (`final`, `initial $display`, `$dumpvars`, `$readmemh`) | fermati |
| `dv.v` (divisione e resto, anche per 0) | fermato dal compilatore del motore |
| `op.v` (`>>>`, `<<`, `>>` per valori piccoli e grandi, confronto con segno, prodotto con segno a 64 bit, riduzioni) con un banco a valori scelti (non a caso) | dopo aver tolto `**` e `$signed(c) + a` (fermati), uguale al chip, 40 righe |
| `dflt.sv` (porta con un valore di serie) | fermato |
| `pr.v` con `#(.PASSO(5))`, `#(5)`, `defparam` | il guscio non si costruisce (`PINNOTFOUND`) |
| `semp.v` con un banco che cambia gli ingressi con `=` subito dopo `@(posedge clk)`, anche attraverso un'espressione e con due istanze (`tb_semp.sv`, `tb_semp2.sv`) | uguale al chip |
| `semp.v` con un fronte del clock al tempo 1 (`tb_semp0.sv`) | uguale |
| `fz.v` (`force`/`release` sul filo del banco collegato a un'uscita che il chip rilegge) | uguale |
| `ti.sv` (porte `int`, `integer`, `byte`, `shortint` collegate a fili da 64 bit) | uguale, segno giusto |
| `ud.sv` (`timeunit` dentro un sotto-modulo), `ua.sv` (attributo prima di `module`) | uguali |
| `prec.v`, `mf/top.v` + `mf/sub.v` (precisione più fine in un sotto-modulo) | **diversi, senza avvisi (rilievo)** |

## Domanda 3: cosa rifarei

- **Il nucleo** (guscio SV, C++, nomi, uso del convertitore e del confronto) lo terrei com'è: regge perché la regola
  di fondo è "fermarsi su tutto quello che non si conosce", e il convertitore la segue davvero (11 forme su 11).
- **L'ambiente del chip lo rifarei per costruzione, non per elenco.** Oggi il guscio è un file nuovo a cui si
  aggiungono, una alla volta, le cose che i file del chip lasciano alla compilazione; ogni cosa dimenticata è un
  controesempio nuovo (questo giro: la precisione globale). Proposta: `genera.py` copia ogni file del chip byte per
  byte e cambia solo i corpi dei moduli: il corpo del modulo in cima diventa il guscio, i corpi degli altri moduli
  diventano vuoti (restano l'intestazione e il loro `timeunit`/`timeprecision`). Così `timescale`, precisioni,
  `default_nettype`, `define`/`undef`, le guardie degli header, i package e le dichiarazioni fuori dai moduli restano
  quelli del chip senza ricostruirli; i controlli delle macro provate dal chip servono ancora, ma solo per le macro che
  cambiano i corpi tolti (quelli che sono nel `.fnxm`). Il prezzo da provare: un simulatore che fa girare i moduli
  rimasti senza padre (corpi vuoti, quindi senza effetti) e i file del chip che hanno anche moduli del banco.
- **Se non si rifà:** almeno la toppa del modulo vuoto con la precisione più fine (provata sopra), e il testo del
  limite in `RISULTATI.md` da correggere.

## Conto

Un giro (questo). Rilievi: CRITICO 0, ALTO 1, MEDIO 0, BASSO 0. Esito: **non pulito** (1 ALTO provato).

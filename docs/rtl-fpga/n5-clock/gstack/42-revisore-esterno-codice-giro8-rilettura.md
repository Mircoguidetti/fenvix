# Revisore esterno, codice N5, rilettura dopo il giro 8 (19/12/2026)

## Chi sono e cosa ho letto

Revisore esterno indipendente: un'altra istanza di Claude (Opus 5.5), che ha ricevuto solo i file e la domanda.
Non ho letto gli altri rapporti in `docs/rtl-fpga/n5-clock/gstack/` né cartelle di altri in `/tmp`. Ho lavorato in
`/tmp/rx42` (TMPDIR lì). Nel repo ho scritto solo questo file. Repo al commit 32209875 (ramo `claude/agenti`).

Letti: `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` (tutto), `docs/rtl-fpga/contratti/FNX-IR-v2.md` (tutto),
`git diff e015fe7a 32209875 -- lab/rtl-fpga/fase1/fnxir/converti.py` (funzioni `registri_senza_iniziale`,
`registri_spariti`, `_valori_costanti_dei_registri`, `registri_diversi_da_zero`, chiamata in `mlir_da_verilog`),
`fnxir2/prova2.py`, `fnxir2/banco2.py` (`confronta2`), `fnxir2/converti2.py` (inizio), `fnxir2/test_converti2.py`
(casi nuovi), `fnxir2/test_forme.py`, `fuzz/` (tutti i file), `prova-divisore/controesempi/` (`misura_giro8.sh`,
`misura_q5_giro3.sh`, `rc.v`, `rci.v`, `cz.v`, `k3.v`, file `risultato_*` del giro 8), `q5/risultato_t8_test_fase1.txt`.

Domanda: il convertitore fa quello che dicono RISULTATI e contratto, in particolare il controllo nuovo sui registri
senza valore iniziale? Ci sono casi accettati e sbagliati in silenzio, o fermate di forme giuste? Le misure sono vere?
La prova a caso fa quello che dice?

## Prove rifatte (strumenti: `source /home/claude/strumenti/ambiente.sh`)

| Prova | Comando (in breve) | Esito | Uguale al file? |
|---|---|---|---|
| `misura_giro8.sh` (rc, rci, cz) | `bash .../misura_giro8.sh` | rc.v e cz.v fermati "(Q5)", rci.v 0 differenze in 4 corse, hash ed5d0db4b258f7b2 | Sì (`risultato_giro8.txt`, prima sezione) |
| `misura_q5_giro3.sh` (16 controesempi, anche k3.v) | copia dello script con la cartella temporanea in `/tmp/rx42` | 16 su 16 fermati "(Q5)" | Sì, `diff` vuoto con `risultato_q5_giro3.txt` |
| `test_converti2.py` | `python3 -I fnxir2/test_converti2.py` | 39 su 39 come atteso, 10 accettati e 29 fermati | Sì (`risultato_test_converti2.txt`) |
| `test_forme.py` | `python3 -I fnxir2/test_forme.py /tmp/rx42/forme` | 320 corse, 0 fermate, guasto E=R visto | Sì, `diff` vuoto con `risultato_test_forme.txt` |
| `risultato_fuzz.txt` dagli esiti salvati | `xz -d` dei 4 file di `fuzz/esiti/`, poi `risultato.sh` in una copia della cartella | 2000+2000 casi, 0 DIVERSI con il convertitore di oggi; 1 DIVERSO (1196) con 28663af3 e 1 (1732) con 3abcbe62, tutti e due fermati oggi | Sì, `diff` vuoto con `risultato_fuzz.txt` |
| Conteggi della sezione 9 (537 accettati) | somma delle colonne di `risultato_fuzz.txt` | 63, 80, 256, 177, 61, 64, 178, 127, 84 | Sì, tutti |
| Prova a caso, seme nuovo | `python3 -I fuzz/fuzz_n5.py 300 4242 2 /tmp/rx42/fz/s4242` | 300 casi: 30 accettati e uguali, 270 fermati, 0 DIVERSI, 0 errori | (misura nuova) |
| "Con la versione intermedia il seme 1 dava gli stessi esiti di oggi caso per caso" | 3abcbe62 sui 257 casi del seme 1 che oggi sono accettati (249) o fermati per "tolto da circt-verilog" (8); gli altri 1743 li fermano regole uguali nei due commit (`git diff 3abcbe62 32209875` cambia solo il controllo sul registro) | 249 accettati e uguali, 8 fermati: 0 esiti diversi da oggi | Vero, ma non c'è un file salvato (BASSO 1) |
| PicoRV32, `.fnx` uguale | `converti.py verilog --top picorv32 picorv32.v` | sha256 72a19ad2…cbeb | Sì (`risultato_t8_test_fase1.txt`) |
| PicoRV32, "9 registri spariti, tutti accettati" | `valori_iniziali_non_supportati`, `registri_spariti`, `registri_diversi_da_zero` chiamati a mano | 148 candidati, 9 spariti (eoi, irq_pending, irq_state, mem_16bit_buffer, mem_la_secondword, pcpi_insn, pcpi_timeout_counter, timer, trace_data), 0 da fermare | Sì (RISULTATI §5) |

Forme mie del controllo nuovo che si comportano come dicono RISULTATI e contratto (prova2.py, `--clock clka=2`,
200 tick attivi, semi 1 e 2, modi v2 e v0):
- fermate, e giusto fermarle: porta `output reg` con reset a 13 che tiene se stessa; registro in un sotto-modulo
  (in discesa, reset attivo basso, costante 6); enum con reset a un valore diverso da 0; `reg signed [7:0]` con
  reset a `-8'sd3`, `reg [0:0]` a 1 e `reg [69:0]` a tutti 1 con reset attivo basso; dichiarazione con un commento
  fra il nome e il `;`; registro letto anche da un `always @*`;
- accettate con 0 differenze: `output reg` con reset a 0 che tiene se stessa; `logic [1:0]` con reset a 0 che tiene
  se stesso; registro con la metà bassa costante (`r2 <= {x[1:0], r2[1:0]}`, reset 4'b1010: circt-verilog non lo
  toglie); due registri senza valore iniziale con lo stesso `next`.

## Rilievi

### ALTO 1. Il controllo "registro tolto" si inganna con un nome uguale altrove: accettati e sbagliati in silenzio

`registri_spariti` dice che un registro è ancora nel MLIR se **qualsiasi** attributo `name`/`namehint` del testo
finale vale `NOME`, `prefisso/NOME`, `prefisso.NOME` o `NOME_N`. La regex `(?:name|namehint) = "..."` prende anche
`sym_name` (il nome del modulo). Quindi un registro tolto e sostituito con una costante diversa da 0 non viene visto
quando lo stesso nome c'è in un'altra istanza, in un altro modulo, in un registro `NOME_1`, o quando il registro ha
il nome del modulo. Il registro non va alla sonda e il convertitore accetta.

Quattro controesempi, tutti accettati dal convertitore di oggi. Comando:
`python3 -I fnxir2/prova2.py pN.v --top q --clock clka=2 --reset rst --tick 200 --semi 1,2`.

- **p9.v (lo stesso modulo con parametri diversi; è la forma più comune):**
  ```verilog
  module s #(parameter [3:0] K = 4'd0, parameter D = 0)(input clka, input rst, input [3:0] x, output [3:0] y);
    reg [3:0] r;
    always @(posedge clka or posedge rst) if (rst) r <= K; else if (D) r <= x; else r <= r;
    assign y = r;
  endmodule
  module q(input clka, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
    s #(.K(4'd5), .D(0)) u0(.clka(clka), .rst(rst), .x(x), .y(o0));
    s #(.K(4'd0), .D(1)) u1(.clka(clka), .rst(rst), .x(x), .y(o1));
  endmodule
  ```
  Esito: `seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5, verilator
  0x0`, uguale nei modi v2 e v0 e nei semi 1 e 2. Nomi nel MLIR finale: `['q', 'u1/r']`. `u0/r` è tolto (costante
  5), ma `u1/r` fa credere che ci sia.
- **p2.v:** registro `r2` del top senza valore iniziale, reset a 13 e poi tiene se stesso, più un sotto-modulo `s`
  con un suo registro `r2 = 4'd0` normale. Nomi `['q', 'u/r2']`; `interprete 0xd, verilator 0x0` al tick attivo 0,
  4 corse su 4.
- **p1.v:** lo stesso `r2` più un registro `reg [3:0] r2_1 = 4'd0; always @(posedge clka) r2_1 <= x;`. Nomi
  `['q', 'r2_1']`; `0xd` contro `0x0` al tick attivo 0, 4 corse su 4.
- **p5.v:** registro chiamato `q` nel modulo `q` (reset a 13, tiene se stesso). Nomi `['q', 't']`: `q` è il
  `sym_name` del modulo; `0xd` contro `0x0` al tick attivo 0, 4 corse su 4.

Perché è ALTO: RISULTATI (§1, §5, sezione "Verificato") e contratto (§4) dicono che si ferma ogni registro senza
valore iniziale che circt-verilog sostituisce con una costante diversa da 0. È la condizione di Mirco per chiudere il
giro 8 ("0 differenze silenziose"). Sono forme che il controllo dichiara di coprire (variabili semplici, reset alto,
sotto-moduli), e il cliente non riceve nessun messaggio. La prova a caso non le può trovare: ha un modulo solo, che
si chiama `q`, con registri `r0..r5`.
Come si sistema (proposta, non provata): cercare il registro per posizione (`loc` del `seq.firreg` nel MLIR con
`--mlir-print-debuginfo`) invece che per nome, oppure contare per ogni candidato le istanze attese e quelle trovate;
in ogni caso togliere `sym_name` dalla regex.

### ALTO 2. `struct packed` (e array packed) senza valore iniziale: accettati e sbagliati in silenzio, e il rimedio del messaggio non si può usare

`registri_senza_iniziale` guarda solo `BASICDTYPE` ed `ENUMDTYPE`. Un registro `struct packed` o `logic [1:0][3:0]`
senza valore iniziale, che circt-verilog toglie, non è nemmeno candidato.

- **p7b.v:** `typedef struct packed { logic [3:0] a; logic [3:0] b; } s_t; s_t ps;` con
  `always @(posedge clka or posedge rst) if (rst) ps <= 8'h5a; else ps <= ps;` e `assign o0 = ps;`. Accettato;
  `DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x5a, verilator 0x0`, 4 corse su 4.
- **p7.v:** lo stesso con `logic [1:0][3:0] pa;`: accettato, `0x5a` contro `0x0` al tick attivo 0, 4 corse su 4.
- Il rimedio non c'è: con un valore iniziale (`s_t ps = 8'h00;`, `logic [1:0][3:0] pa = 8'h00;`) il convertitore si
  ferma per Q2d ("valore iniziale su un tipo STRUCTDTYPE" / "PACKARRAYDTYPE"). Per questi tipi non esiste una forma
  accettata e giusta, ma la forma sbagliata passa.

Perché è ALTO per `struct packed`: il contratto §4 dice "variabile semplice, non array" e "Gli array (memorie) senza
valore iniziale non sono controllati". Uno `struct packed` non è un array né una memoria, e nessun limite scritto lo
copre. Per l'array packed il testo "array" si può leggere come limite scritto, ma la spiegazione di RISULTATI ("Una
memoria scritta solo con una costante resta in circt-verilog, `seq.firmem`") vale solo per le memorie: l'array packed
sparisce. Per l'array packed da solo il voto sarebbe MEDIO (limite scritto con una spiegazione sbagliata).
Come si sistema (proposta): fermare ogni registro di tipo non `BASICDTYPE`/`ENUMDTYPE` senza valore iniziale che
circt-verilog toglie (non c'è un rimedio con la sonda); oppure scrivere il limite per `struct packed` e array packed
con la differenza misurata.

### BASSO 1. Enum che vale 0 o tiene se stesso fermato, contro quanto dice il contratto

- **p6b.v:** `typedef enum logic [1:0] {A=2'd0, B=2'd2, C=2'd3} st_t; st_t s1;` con
  `if (rst) s1 <= A; else s1 <= s1;`. Oggi è fermato con "registro senza valore iniziale tolto da circt-verilog:
  s1". Con `converti.py` di 28663af3 (senza il controllo) è accettato con 0 differenze in 4 corse; la stessa forma con
  `logic [1:0]` è accettata oggi con 0 differenze. Causa: la sonda scrive `initial s1 = '0;`, e circt-verilog lo
  rifiuta: `p6b_sonda.sv:3:23: error: no implicit conversion from 'bit[0:0]' to 'st_t'; explicit conversion exists,
  are you missing a cast?`. L'errore diventa uno stop.
- Il contratto dice "si accetta solo se sono tutti 0", e qui è 0. È una fermata prudente e il messaggio dà un
  rimedio che funziona (valore iniziale), per questo il voto è BASSO. Come si sistema: per un enum scrivere
  `initial NOME = TIPO'(0);`, oppure scrivere il limite.

### BASSO 2. Un'affermazione di RISULTATI §9 senza un file salvato

"Con la versione intermedia il seme 1 dava gli stessi esiti di oggi caso per caso": in `fuzz/esiti/` non c'è una
corsa del seme 1 con 3abcbe62, e `risultato_fuzz.txt` non la contiene. L'ho rifatta sui 257 casi che possono
cambiare (sopra): è **vera**, 0 esiti diversi. Il rilievo è solo che il dato non viene da un file salvato (la stessa
classe del basso del giro 8).

## Cosa non ho trovato

- Nessuna misura falsa: ogni misura rifatta è uguale al suo file.
- La prova a caso fa quello che dice, dentro la sua grammatica: 4000 casi salvati e 300 miei con un seme nuovo,
  0 DIVERSI. Ma la grammatica ha un modulo solo, che si chiama `q`, con registri `r0..r5` e solo tipi `reg [w-1:0]`.
  Per costruzione non può vedere i due alti. "0 differenze silenziose" vale per quella grammatica, non per il
  controllo in generale.
- Nessuna differenza nelle forme accettate che non riguardano il registro tolto (forme di `test_forme`, rci.v, i miei
  casi accettati).

## Esito

**Non pulito.** Rilievi provati: 0 CRITICI, 2 ALTI (nome uguale altrove inganna il controllo del registro tolto;
`struct packed` e array packed senza valore iniziale non controllati), 0 MEDI (l'array packed da solo sarebbe MEDIO,
è dentro ALTO 2), 2 BASSI (enum a 0 fermato contro il contratto; affermazione §9 vera ma senza un file salvato).
Le forme dei rilievi sono scritte qui sopra per intero o con le righe che contano. I file erano in `/tmp/rx42/p/`
(`p1.v`, `p2.v`, `p5.v`, `p6b.v`, `p7.v`, `p7b.v`, `p9.v`) e non sono nel repo.

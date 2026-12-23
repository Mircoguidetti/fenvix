# G1-G2, giro 23: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: NON PULITO.** Rilievi provati: CRITICO 0, ALTO 2, MEDIO 1, BASSO 2.

Bersaglio: `git diff 6db27969 c1ad3fd4 -- lab/rtl-fpga/g1-g2` (testo unico di `verilator -E`, opzione `-I`, modulo
vuoto per la precisione dei sotto-moduli, fermata per `timeprecision` più fine dentro un sotto-modulo, 5 chip di prova
nuovi, testi in `RISULTATI.md`). Nel checkout c'è `d5b86913` (un merge sopra `c1ad3fd4`); `git diff --stat c1ad3fd4
HEAD -- lab/rtl-fpga/g1-g2` è vuoto, quindi la cartella è quella di `c1ad3fd4`. Nessun file del repository cambiato
tranne questo rapporto. Prove in `/home/claude/agw/rev-g23-gstack/` (chip in `c/`, banchi in `b/`, script `corri.sh`
copiato da `/home/claude/agw/dc/corri2.sh` con `-j 2`; la versione vecchia `6db27969` estratta con `git archive` in
`old/`; cartelle `obj-*` cancellate alla fine). Verilator 5.054.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** i 5 chip di prova nuovi rifatti da me (stesse righe di `RISULTATI.md`); PicoRV32 rifatto
  (`.fnxm` sha256 `924658ef...`, "ATTENZIONE: 26"); `chip/attributo_include/` con un banco mio (chip = guscio); tre
  forme nuove della precisione del tempo (due danno valori diversi in silenzio: R1, R2); `` `begin_keywords `` con la
  versione nuova e con quella vecchia (R3); la regola della precisione di Verilator 5.054 letta nel sorgente
  (`verilog.y`, `V3ParseImp.cpp`, `verilog.l`, `V3AstNodes.cpp`).
- **NON verificato:** `rifai_g12.sh` non rifatto (vietato: sta girando); simulatori a 4 stati (non ci sono qui); il
  rilievo R2 con il banco compilato prima del chip.

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → `review` con argomenti `full review --all-specialists`. Nel preambolo del
  router c'erano un aggiornamento di gstack disponibile e la domanda sulla telemetria: non seguiti (il compito vieta di
  aggiornare e di chiedere).
- La skill `review` è partita **in modo "forked"** (un sotto-agente suo) e mi ha restituito solo un elenco JSON con un
  rilievo (`genera.py` r. 655, "important": il modulo vuoto di precisione messo anche dopo un `timescale` sotto cui non
  c'è nessun modulo del chip). Non vedo quali sezioni ha seguito né se gli specialisti sono partiti come sotto-agenti:
  il sotto-agente non ha scritto una riga nuova in `~/.gstack/projects/Mircoguidetti-fenvix/claude-agenti-reviews.jsonl`
  (l'ultima è della revisione da capo). Lo scrivo perché sia visibile.
- Il rilievo della skill l'ho rifatto io con Verilator: regge, ma la spiegazione dei numeri nel JSON era a rovescio
  (sotto, R1). Poi ho fatto da me le prove della domanda (chip contro guscio, stesso banco), leggendo il sorgente di
  Verilator per sapere quando una precisione conta.
- Revisore esterno: non è compito di questo passo (lo lancia chi mi ha chiamato; nella cartella c'è già
  `48-revisore-esterno-giro23.md`, che non ho letto).

## Come Verilator 5.054 calcola la precisione di tutta la simulazione (letto nel sorgente)

- `verilog.y` r. 1097-1099, 1237-1239, 1642-1644, 7690-7692: a ogni `module`/`interface`/`program`/`package`/`checker`
  si fa `timeprecisionMerge(PARSEP->timeLastPrec())`, cioè conta la precisione dell'ultimo `` `timescale `` **solo se
  dopo c'è un modulo**.
- `V3ParseImp.cpp` r. 215: ogni `timeunit`/`timeprecision`, ovunque, fa `timeprecisionMerge`.
- `V3AstNodes.cpp` r. 2430-2438: si tiene la più fine.
- `verilog.l` r. 1170-1175: `` `resetall `` chiama `v3Global.rootp()->timeInit()`, che (`V3AstNodeOther.h` r.
  1678-1681) **rimette la precisione di tutta la simulazione a quella di serie**: tutto quello che è stato unito prima
  si perde.

Il guscio unisce la precisione del suo modulo in testa al file, poi ripete le righe del chip dopo il modulo. Quindi
regge solo se le righe ripetute danno lo stesso stato finale del chip. R1 e R2 sono due casi in cui non lo danno.

## Rilievi

| # | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| R1 | **ALTO** | `genera.py` r. 655-663 (nuovo in questo diff) | il modulo vuoto `fnx_precisione_*` si mette dopo ogni `` `timescale `` più fine della cima, anche quando nel chip sotto quel `` `timescale `` non c'è nessun modulo: il guscio ha una precisione più fine del chip. Chip 25 fronti `q 49`, guscio 21 fronti `q 3d`, senza avvisi |
| R2 | **ALTO** | `genera.py` r. 612-663 (`prima`, `righe`; c'era già prima del diff) | un `` `resetall `` prima del modulo in cima (nello stesso file) azzera in Verilator la precisione già unita; nel guscio il `` `resetall `` ripetuto dopo il modulo azzera anche quella del guscio. Chip 21 fronti `q 3d`, guscio 25 fronti `q 49`, senza avvisi |
| R3 | MEDIO | `genera.py` r. 94-114 (`testo_unico`) e `RISULTATI.md` r. 402-407 | un chip con `` `begin_keywords `` (forma sostenuta dalla fase 1, Q2f-bis) prima passava, ora si ferma sempre; `RISULTATI.md` ("Due chip prima accettati ora vanno diversamente: ...") non lo dice |
| R4 | BASSO | `chip/precisione.v` r. 1-3 | il commento dà i numeri a rovescio: dice "25 fronti con il chip, 21 con un guscio che ripete solo 1ns/1ns"; misurato: chip 21, guscio senza il modulo vuoto 25 |
| R5 | BASSO | `chip/attributo_include/attributo_include.v` r. 1-2 e `prova_vecchio.sh` r. 50-51 | i commenti dicono ancora "genera.py si deve fermare"; ora passa (e la prova controlla che passi, r. 409-410) |

### R1 (ALTO): modulo vuoto anche dove il chip non ha moduli

Forma comune: un file di `define` con il suo `` `timescale `` (molti IP mettono `` `timescale 1ns/1ps `` in testa a
ogni file), dato prima del file del modulo in cima che ha un altro `` `timescale ``.

`c/defs/defs.v`:
```
`timescale 1ns/1ps
`define PASSO 8'd1
```
`c/defs/top.v`:
```
`timescale 1ns/1ns
module prec(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + `PASSO;
endmodule
```
`b/tb_24.sv`: `` `timescale 1ns/1ns ``, `always #2.4 clk = ~clk`, conta i fronti in 100 ns e stampa `q`.

```
$ ./corri.sh defs prec "c/defs/defs.v c/defs/top.v" b/tb_24.sv
genera defs: uscita 0 ...
rtl: 0 tb: a 100ns 25 fronti, q 49
gus: 0 guscio prec: 21 Vcycle tb: a 100ns 21 fronti, q 3d
```
Il guscio ha, dopo il modulo, `` `timescale 1ns/1ps `` / `module fnx_precisione_prec_1; endmodule` / `` `timescale
1ns/1ns ``: il modulo vuoto porta la simulazione a 1 ps, il chip no (nessun suo modulo è sotto `1ns/1ps`), quindi
`#2.4` resta 2,4 ns nel guscio e diventa 2 ns nel chip. Il resoconto non dice niente.

Lo stesso con un solo file che finisce con un `` `timescale `` (il caso trovato dalla skill): `c/coda.v` (`1ns/1ns`,
modulo, poi `` `timescale 1ns/1ps `` in fondo): chip `25 fronti, q 49`, guscio nuovo `21 fronti, q 3d`. Con la
versione vecchia (`6db27969`, `old/`) il guscio dava `25 fronti, q 49` come il chip: il rilievo nasce con questo diff.
(La skill aveva gli stessi numeri ma attribuiti a rovescio nel testo della spiegazione; il verso giusto è questo.)

Come si sistema: mettere il modulo vuoto solo per un `` `timescale `` sotto cui il chip apre davvero un
modulo/interface/program/package/checker (come `verilog.y`), cioè seguire nel giro di `PEZZO_TEMPO` la precisione in
vigore a ogni `apre`.

### R2 (ALTO): `` `resetall `` prima del modulo in cima

Forma comune nei file Verilog: `` `resetall `` e poi `` `timescale `` in testa al file.

`c/reset.v`:
```
`resetall
`timescale 1ns/100ps
module prec(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
```
```
$ ./corri.sh reset prec c/reset.v b/tb_24.sv
genera reset: uscita 0 ...
rtl: 0 tb: a 100ns 21 fronti, q 3d
gus: 0 guscio prec: 25 Vcycle tb: a 100ns 25 fronti, q 49
```
Perché: nel chip `` `resetall `` azzera, poi il modulo unisce 100 ps, il banco 1 ns: la simulazione va a 100 ps e `#2.4`
resta 2,4. Il guscio ha in testa `` `timescale 1ns/100ps `` (il modulo del guscio unisce 100 ps), poi ripete dopo il
modulo `` `resetall `` (azzera anche i 100 ps del guscio) e `` `timescale 1ns/100ps `` senza nessun modulo dopo (non
unisce niente; nessun modulo vuoto perché non è più fine della cima): resta 1 ns dal banco, e `#2.4` diventa 2. La
versione vecchia fa lo stesso guscio (stesse righe in testa e in fondo, `old/`): il rilievo c'era già, ma rientra nella
domanda ("ogni caso che `genera.py` accetta") e nella correzione della precisione di questo diff, che `RISULTATI.md`
r. 338-346 descrive come chiusa. Lo stesso vale con due file se il file del modulo in cima comincia con `` `resetall ``
e un file prima ha una precisione qualsiasi (stesso meccanismo; non costruito a parte).

Come si sistema (non provato): calcolare lo stato della precisione come Verilator (unione a ogni apertura di modulo e a
ogni `timeunit`/`timeprecision`, azzeramento a `` `resetall ``) sul testo del chip e sulle righe del guscio, e fermarsi
(o aggiungere un modulo vuoto alla fine delle righe ripetute) se lo stato finale è diverso.

### R3 (MEDIO): `` `begin_keywords `` ora si ferma sempre

`c/bk.v`: `` `begin_keywords "1364-2005" `` in testa, un `reg [7:0] logic;` nel modulo, `` `end_keywords `` in fondo.
```
$ genera.py --top bk --verilog c/bk.v -o gen-bk
genera.py: convertitore o FNX-IR: ErroreConversione: `begin_keywords solo su una parte di gen-bk/chip-bk.e.v: non supportato (Q2f-bis)
$ old/.../genera.py --top bk --verilog c/bk.v -o gen-bk-old       # 6db27969
... file .fnxm .../gen-bk-old/bk.fnxm, sha256 f9141421...          (uscita 0)
```
Causa: `verilator -E` lascia la riga `` `begin_keywords `` ma mette prima `` `line 1 "c/bk.v" 1 ``; il controllo
`_lingua_begin_keywords` della fase 1 (`fase1/fnxir/converti.py` r. 88) vuole il file che comincia con
`` `begin_keywords ``. È una fermata, non valori diversi; ma una forma sostenuta prima si perde e `RISULTATI.md`
r. 402-407 elenca come cambiati solo `attributo_include` e il `timeprecision` dentro un sotto-modulo. È uno dei passi
che la revisione da capo (`45-...`, "Aperti") chiedeva di controllare.

### R4 (BASSO): numeri a rovescio nel commento di `chip/precisione.v`

```
$ ./corri.sh prep prec chip/precisione.v banco/tb_precisione.sv            # guscio nuovo
rtl: 0 tb_prec: a 100ns 21 fronti, q 3d
gus: 0 guscio prec: 21 Vcycle tb_prec: a 100ns 21 fronti, q 3d
$ NOGEN=1 ./corri.sh prepold prec chip/precisione.v banco/tb_precisione.sv # guscio di 6db27969, senza modulo vuoto
rtl: 0 tb_prec: a 100ns 21 fronti, q 3d
gus: 0 guscio prec: 25 Vcycle tb_prec: a 100ns 25 fronti, q 49
```
Il commento dice "25 fronti ... con il chip, 21 con un guscio che ripete solo 1ns/1ns": è il contrario.
`RISULTATI.md` (21 con tutti e due) e il controllo di `prova_vecchio.sh` sono giusti.

### R5 (BASSO): commenti superati su `chip/attributo_include/`

`chip/attributo_include/attributo_include.v` r. 1-2 ("G1 non lo sa togliere e genera.py si deve fermare") e
`prova_vecchio.sh` r. 50-51 ("genera.py si deve fermare (giro 16)"); misurato: `genera.py` esce con 0 e il guscio dà
le righe del chip (sotto). La riga nuova r. 65 di `prova_vecchio.sh` e `RISULTATI.md` r. 384-388 dicono il vero.

## Confermati (provati, reggono)

| Prova (in `/home/claude/agw/rev-g23-gstack/`) | Risultato |
| --- | --- |
| `chip/ordine/` + `banco/tb_ordine.sv` (rilievo R1 di `45`) | chip `q 42`, guscio `q 42`: chiuso |
| `chip/precisione_due/` + `banco/tb_precisione_due.sv` (rilievo di `46`) | chip `40 fronti, q 76`, guscio `40 fronti, q 76`: chiuso per questa forma |
| `chip/precisione.v` + `banco/tb_precisione.sv` | chip e guscio `21 fronti, q 3d` |
| `chip/precisione_dentro.sv` | fermata: "precisione del tempo più fine del modulo in cima dentro un altro modulo del chip (timeprecision 1ps;)" |
| `chip/separati/` con `-I .../include` (R3 di `45`) | chip `q 43`, guscio `q 43`; il resoconto elenca `ic.v` e `ic_cfg.vh` con lo sha256 |
| R2 di `45` (header scelto dal `-I` del banco) | scritto fra i limiti in `RISULTATI.md` r. 390-400, con l'elenco dei file letti nel resoconto: il testo dice il vero (il guscio non compila i file del chip) |
| PicoRV32 (`--senza mem_la_*`) | `.fnxm` sha256 `924658ef9f28...`, "ATTENZIONE: 26 `full_case`/`parallel_case` tenuti": come `RISULTATI.md` r. 385 |
| `chip/attributo_include/` con `b/tb_rb.sv` (wdata 03, 02, 00) | chip e guscio `q 11`, `q 22`, `q 00` |
| `c/cima_grossa.sv` (`` `timescale 1ns/1ps `` e dentro la cima `timeprecision 1ns`; il modulo vuoto si mette) | chip e guscio `21 fronti, q 3d` (in Verilator il `` `timescale `` sopra il modulo conta lo stesso) |
| `c/tro.v` (`// synopsys translate_off` intorno a un secondo `<=`) | chip e guscio `q 45` (né Verilator né il testo unico tolgono il pezzo) |
| `c/sfc.v` (`// synopsys full_case parallel_case` come commento) | fermata con il messaggio del `case` full/parallel |

## Aperti

- R1 e R2 da correggere, con la regola di Verilator scritta sopra; R3 da correggere o da scrivere fra i cambiamenti;
  R4 e R5 testi. Le correzioni vanno a un revisore nuovo.
- Non provato: R2 con il banco compilato prima del chip; precisioni in un `package` o `interface` del chip.

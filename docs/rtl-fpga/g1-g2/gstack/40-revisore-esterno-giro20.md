# G1-G2, revisore esterno del giro 20 (23/12/2026)

Chi scrive: un revisore indipendente, cioè un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit 96917f2e: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e
`RISULTATI.md`. Ho guardato soprattutto la parte nuova del giro 19: `GUARDIA` con un valore, la prova con `-D`/`-U` in
`direttive_da_verilog` e `definizioni_per_convertitore`. La domanda: il guscio generato è giusto, e `RISULTATI.md` dice
il vero?

Le mie prove sono in `/home/claude/agw/rev-g19-est20/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: è quello del revisore del giro 19, con la cartella cambiata. Prima `genera.py` con le
  opzioni di serie (con il confronto a ingressi a caso), poi chip + banco e guscio + banco in Verilator 5.054
  (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`, come `prova_vecchio.sh`), con il chip prima del banco. `VLX` passa
  argomenti in più a Verilator (`+define+`, `+incdir+`). `NOGEN=1` usa il guscio già fatto, `SUF` dà un nome ai log.
- `oldg/`: una copia di `genera.py` e `programma.py` del commit d9c882bd (giro 18), con i percorsi verso il repository,
  per vedere come si comportava prima.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` le ho cancellate. `rifai_g12.sh`
intero non l'ho rifatto: ho letto la corsa in `/home/claude/agw/g19r1`.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO)

## Rilievi

### ALTO 1: la forma comune "valore di serie" (`ifndef X` / `define X valore` / `endif`) ora non è controllata: un `+define+X=...` del banco dà valori diversi senza fermarsi

**Dove.** `genera.py` r. 401: dal giro 19 `GUARDIA` prende `` `ifndef X `` seguito da `` `define X `` **con qualsiasi
valore** (`\1\b[^\n]*`). In `macro_controllate` (r. 425-427) una macro così è tolta prima della prova con `-D`/`-U` di
`direttive_da_verilog` (r. 508-516), che invece la prenderebbe. Ma questa è anche la forma più comune per dare a una
macro un valore che il banco può cambiare con `+define+`, non solo la guardia di un include. Lo stesso vale dentro un
header di configurazione e anche nel file del chip, non solo negli include.

**Prova.** `c/pd.v`:
```
`ifndef PASSO
`define PASSO 8'h01
`endif
module pd(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
```
con il banco `c/tb_pd.sv` (4 fronti, stampa `q`):
```
./corri.sh pd pd c/pd.v c/tb_pd.sv
genera pd: uscita 0 ... macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: nessuna
rtl: 0 tb_pd: q 11 tb_pd: q 21 tb_pd: q 31 tb_pd: q 41
gus: 0 guscio pd: 4 Vcycle tb_pd: q 11 ... q 41
VLX="+define+PASSO=8'h05" SUF=-def NOGEN=1 ./corri.sh pd pd c/pd.v c/tb_pd.sv
rtl: 0 tb_pd: q 15 tb_pd: q 25 tb_pd: q 35 tb_pd: q 45
gus: 0 guscio pd: 4 Vcycle tb_pd: q 11 tb_pd: q 21 tb_pd: q 31 tb_pd: q 41
```
Chip `q 15`, guscio `q 11`, e il guscio compila e gira. L'unico segno è un `%Warning-DEFOVERRIDE` nella costruzione del
guscio, per il `` `define PASSO 8'h01 `` copiato in fondo al guscio (riga 39-40 di `gen-pd/guscio_pd.sv`), che con
`-Wno-fatal` non ferma niente.
- **Senza nessun avviso**: `c/pu.v`, uguale ma con `` `undef PASSO `` in fondo al file (il chip pulisce le sue macro):
  stesso risultato (chip `q 15 25 35 45`, guscio `q 11 21 31 41`), `grep -c Warning` dà 0 per il chip e 0 per il guscio.
- **In un header di configurazione**: `c/inc/cfg.vh` (guardia `CFG_VH`, dentro `` `ifndef PASSO `` /
  `` `define PASSO 8'h01 ``) incluso da `c/inc/pi.v`: con `+define+PASSO=8'h05` chip `q 15`, guscio `q 11`.
- **È una regressione del giro 19**: con il `genera.py` del giro 18 (`oldg/genera.py`) lo stesso `c/pd.v` dà
  "il guscio si ferma se il banco le cambia: PASSO" e il guscio comincia con
  `` `ifdef PASSO `` / `` `FNX_GUSCIO_FERMO_la_macro_PASSO_e_definita_nel_banco_ma_il_guscio_e_fatto_senza ``.
- La prova con `-D` da sola la prenderebbe: `diff <(verilator -E -P c/pd.v) <(verilator -E -P -DPASSO c/pd.v)` dà
  `q <= d + 8'h01;` contro `q <= d + ;`. La macro non ci arriva perché `GUARDIA` l'ha già tolta.

**Perché ALTO.** Valori diversi senza fermarsi, con una forma che si trova anche nei sorgenti pubblici che il progetto
usa: `src-picorv32/picosoc/picosoc.v` r. 28-30 ha proprio `` `ifndef PICOSOC_MEM `` / `` `define PICOSOC_MEM
picosoc_mem `` / `` `endif `` (e r. 20-26 la stessa cosa per `PICORV32_REGS`). Un banco con `+define+X=...` è il modo
normale di usare questa forma. **Il testo non lo dice**: `RISULTATI.md` r. 43-48 dice che "dal giro 18 un banco che
definisce una macro controllata dal chip ferma il guscio alla compilazione", con due sole eccezioni scritte (un
`define` senza `ifdef`, e r. 322-325 la guardia di un header definita dal banco). R. 310-311 dice "senza le guardie
`ifndef X` / `define X` degli include, anche con un valore": parla di guardie di include, non dice che anche un valore
di serie nel file del chip non è controllato, né che allora il banco ha valori diversi in silenzio.
**Correzione possibile.** Togliere solo le guardie vere (per esempio: il `ifndef X` è la prima direttiva di un file
incluso e il suo `endif` è l'ultima), e lasciare tutte le altre alla prova con `-D`/`-U`; oppure scrivere il caso fra i
limiti, con la prova.

### MEDIO 1: la prova con `-D` è fatta una macro alla volta: due `ifdef` uno dentro l'altro sfuggono, e con le due macro insieme il guscio dà valori diversi senza fermarsi

**Dove.** `genera.py` r. 508-516: per ogni macro si prova solo `-D{n}` (o `-U{n}`) da sola. Se il ramo interno conta
solo quando anche la macro esterna è definita, e il ramo esterno da solo non cambia il testo, nessuna delle due passa
la prova.

**Prova.** `c/nn.v`:
```
`ifdef FPGA
 `ifdef USA_DSP
  always @(posedge clk) q <= d + 8'h02;
 `else
  always @(posedge clk) q <= d + 8'h01;
 `endif
`else
  always @(posedge clk) q <= d + 8'h01;
`endif
```
```
./corri.sh nn nn c/nn.v c/tb_nn.sv
genera nn: uscita 0 ... il guscio si ferma se il banco le cambia: nessuna
VLX="+define+FPGA +define+USA_DSP" SUF=-def NOGEN=1 ./corri.sh nn nn c/nn.v c/tb_nn.sv
rtl: 0 tb_nn: q 12 tb_nn: q 22 tb_nn: q 32 tb_nn: q 42
gus: 0 guscio nn: 4 Vcycle tb_nn: q 11 tb_nn: q 21 tb_nn: q 31 tb_nn: q 41
```
Nessun avviso (`grep -c Warning-` dà 0 per tutti e due). Con il `genera.py` del giro 18 lo stesso chip dava "il guscio
si ferma se il banco le cambia: FPGA, USA_DSP": anche questa è una regressione del giro 19.

**Perché MEDIO e non ALTO.** Sono valori diversi senza fermarsi, ma servono insieme due cose: un `ifdef` dentro un
altro dove il ramo esterno, da solo, non cambia niente, e un banco che definisce tutte e due le macro. Si può fare (per
esempio `` `ifdef SIMULAZIONE `` con dentro solo `` `ifdef GUASTO ``), ma è meno comune dell'ALTO 1. In PicoRV32 non
capita: `PICORV32_TESTBUG_003/004/005` stanno dentro `RISCV_FORMAL`, che da solo cambia il testo ed è controllata, quindi
con le due macro il guscio si ferma lo stesso. **Correzione possibile.** Per una macro che da sola non cambia niente,
riprovarla insieme alle macro che la contengono (o a tutte le altre controllate definite), oppure controllare tutte le
macro che stanno dentro un `ifdef` di una macro controllata. Oppure scrivere il caso fra i limiti.

### BASSO 1: `RISULTATI.md` dice che PicoRV32 ha 15 macro controllate: dopo il giro 19 sono 12

**Dove.** `RISULTATI.md` r. 328: "PicoRV32 ha 15 macro controllate (`DEBUG`, `RISCV_FORMAL`, `PICORV32_TESTBUG_001`...)".

**Prova.** La corsa del giro 19 citata in `RISULTATI.md` (`/home/claude/agw/g19r1/pico/gen/guscio_picorv32.sv`) e
`risultati/risultato-rifai.txt` r. 127 ne hanno 12: `DEBUG, DEBUGASM, DEBUGNETS, DEBUGREGS, FORMAL, PICORV32_REGS,
PICORV32_TESTBUG_001, PICORV32_TESTBUG_002, RISCV_FORMAL, RISCV_FORMAL_ALTOPS, RISCV_FORMAL_BLACKBOX_ALU,
RISCV_FORMAL_BLACKBOX_REGS`. Nella corsa del giro 18 (`g18r1`) erano 15, con in più `PICORV32_TESTBUG_003/004/005`
(che `picorv32.v` r. 2015, 2020 e 2065 ha dentro `RISCV_FORMAL`, quindi da sole non cambiano il testo). La frase di
r. 516-517 sulle "15 macro" parla della corsa del giro 18 e lì è vera. **Perché BASSO.** È solo un numero del testo; la
sicurezza di PicoRV32 non cambia (vedi MEDIO 1).

## Confermati (provati, nessun rilievo)

- **La prova di `macro_header` prende il guasto che dice.** `chip/macro_header/` definisce `MH_VELOCE` nel suo header,
  che anche `banco/tb_macro_header.sv` include, compilato prima. Con il codice del giro 18 `MH_VELOCE` era controllata
  come "fatta senza" e il guscio si sarebbe fermato (il MEDIO 1 del giro 19); `prova_vecchio.sh` controlla
  `rc_mh_gus = 0` e la riga "tb_mh: 5 cicli, q 51" con il chip e con il guscio. Nella corsa `g19r1`,
  `vecchio/prova_vecchio.txt` r. 38 ha le due righe uguali.
- **La prova di `macro_verilator` prende il guasto che dice.** Senza `definizioni_per_convertitore` il FNX-IR prende il
  ramo `else` (q = d + 2) e il confronto a ingressi a caso ferma `genera.py`: `prima()` (r. 163-164 di
  `prova_vecchio.sh`) esce allora con 1. In più la prova chiede "tb_mv: q 41" nel guscio e `VERILATOR` fra le macro
  controllate. `g19r1/vecchio/prova_vecchio.txt` r. 46: "q 41" con il chip e con il guscio.
- **`definizioni_per_convertitore`** passa le macro di Verilator con il loro valore a `_ancora_attributi` e a
  `converti.mlir_da_verilog` (`programma.py` r. 89, 158, 169; `converti.py` r. 66-70 e r. 114, anche al controllo Q2f).
- **`-D` sulla forma dell'ALTO 1** cambia il testo (`q <= d + ;`): il buco è solo in `GUARDIA`, non nella prova `-D`.

## Aperti (non contati)

- `picosoc.v` intero con `+define+PICOSOC_MEM=...` non l'ho provato (il convertitore potrebbe fermarlo per altro): l'ho
  citato solo come prova che la forma dell'ALTO 1 è nei sorgenti pubblici.
- `confronto_casuale.py` e `guscio_comune.cpp` non sono cambiati nel giro 19; non li ho riprovati da capo.
- Un simulatore diverso da Verilator non l'ho provato (qui non c'è).

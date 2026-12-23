# G1-G2, revisore esterno del giro 22 (23/12/2026)

Chi scrive: un revisore indipendente, cioè un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit 803192de: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e
`RISULTATI.md`. La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g21-est22/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: quello dei revisori dei giri 20 e 21, con la cartella cambiata. Prima `genera.py`
  con le opzioni di serie (con il confronto a ingressi a caso), poi chip + banco e guscio + banco in Verilator 5.054
  (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`), chip prima del banco. `PRIMA` dà i file compilati prima del
  chip o del guscio, `VLX` argomenti in più a Verilator;
- `corri2.sh NOME TOP BANCO CHIP...`: lo stesso con più file del chip;
- `mut/g1-g2/`: una copia di `genera.py` rotta apposta (sotto, "Confermati").

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` le ho cancellate. `rifai_g12.sh`
intero non l'ho rifatto: ho letto la corsa in `/home/claude/agw/g21r1` e `/home/claude/agw/g21r1-vecchio`.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO)

## Rilievi

### BASSO 1: un `` `undef `` del file del chip non va nel guscio: un file del banco compilato dopo vede ancora la macro

**Dove.** `genera.py`, `direttive_da_verilog`: dopo il modulo del guscio vanno le direttive di `PEZZO_TEMPO`
(`timescale`, `default_nettype`, `unconnected_drive`, `resetall`, `celldefine`), i `timeunit`/`timeprecision` e le
macro che restano alla fine del chip (`definite`, r. 601; `return ... righe + definite`, r. 606). Un `` `undef `` non
c'è. Se la macro esisteva già prima del chip (un file del banco compilato prima, o `+define+`), nel chip il suo
`` `undef `` la toglie anche per i file dopo; nel guscio resta.

**Prova.** `c/ud.v` (una macro locale `PIU`, tolta alla fine del file con `` `undef PIU ``), `c/pre_ud.sv` (un file del
banco, compilato prima, che definisce anche lui `PIU`), `c/tb_ud.sv` (dopo il chip: `` `ifdef PIU `` stampa una riga, se
no un'altra):
```
PRIMA=c/pre_ud.sv ./corri.sh ud ud c/ud.v c/tb_ud.sv
genera ud: uscita 0 ... macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: nessuna
rtl: 0 tb_ud: q 41, PIU non definita
gus: 0 guscio ud: 4 Vcycle tb_ud: q 41, PIU definita: 46
```
Le uscite del chip sono uguali (`q 41`), ma il banco prende un altro ramo, in silenzio: `grep -n "PIU\|undef"
gen-ud/guscio_ud.sv` non trova niente. Il commento del guscio (`genera.py` r. 666, "le direttive e i `define del file
del chip sono ripetuti alla fine, così valgono per i file compilati dopo come con il chip") e `RISULTATI.md` r. 293
dicono che i file dopo trovano lo stesso ambiente; per `undef` non è vero, e non è scritto fra i limiti.

**Perché BASSO.** Serve che il banco definisca, prima del chip, una macro con lo stesso nome di una che il chip toglie,
e che dopo il chip la provi con `ifdef`: un caso raro. Se il banco dopo la usa invece di provarla, con il chip non si
compila (macro non definita) e con il guscio sì: non sono valori diversi, è il banco che con il chip non va.

**Correzione possibile.** Mettere dopo il modulo del guscio un `` `undef `` per ogni macro che i file del chip
tolgono e che alla fine non è definita (si sa già da `macro_controllate`, che legge gli `undef`), oppure scrivere il
caso fra i limiti.

### BASSO 2: un `timescale` più fine in un sotto-modulo del chip non c'è più, e in Verilator `%t` stampa altri numeri

**Dove.** `RISULTATI.md` r. 305: "Quelli dentro gli altri moduli dei file del chip non si copiano" (per i
`timeunit`); i `timescale` degli altri file vanno dopo il modulo del guscio, ma lì valgono solo per i file compilati
dopo che non hanno un tempo loro. In Verilator l'unità di `%t` (quella di serie di `$timeformat`) è la precisione più
fine fra i moduli che ci sono: con il chip c'è anche il sotto-modulo, con il guscio no.

**Prova.** `c/tp_sub.v` (`` `timescale 1ns/1fs ``, il sotto-modulo con il registro), `c/tp.v` (`` `timescale 1ns/1ps ``,
il chip che lo usa), `c/tb_tp.sv` (`` `timescale 1ns/1ps ``, stampa `q` e `$realtime` con `%t`, compilato dopo):
```
./corri2.sh tp tp c/tb_tp.sv c/tp_sub.v c/tp.v
genera tp: uscita 0 ... in testa `timescale 1ns/1ps, 2 righe dopo il modulo ...
rtl: 0 tb_tp: q 41 a             40000000
gus: 0 guscio tp: 4 Vcycle tb_tp: q 41 a                40000
```
Stesso tempo (40 ns) e stessa `q`, ma la riga stampata è diversa (in fs con il chip, in ps con il guscio), senza
avvisi.

**Perché BASSO.** Cambia solo come si stampa il tempo con `%t` (e il tempo del file VCD): i ritardi del banco usano la
precisione del banco, quindi la simulazione è la stessa. Un banco che confronta il suo log con un log fatto con il chip
vede una differenza. Serve un sotto-modulo con una precisione più fine del chip e del banco (IP di provenienza diversa).

**Correzione possibile.** Scrivere il caso fra i limiti, oppure dare al guscio la precisione più fine dei moduli del
chip (per esempio un `timeprecision` dentro il modulo del guscio, se non cambia l'unità che i file dopo ereditano: da
provare).

## Confermati (provati, nessun rilievo)

- **Le prove nuove del giro 21 prendono il guasto.** Con una copia di `genera.py` senza i `legami` (`mut/g1-g2/genera.py`,
  r. 492 "MUTANTE") il caso di `banco/prima_macro_header_tolta.sv` dà un guscio senza nessuna riga `FERMO`, che si
  costruisce e stampa `tb_mh: 5 cicli, q 51`, dove il chip dà `q 52` (`g21r1-vecchio`): il controllo `[ "$rc_mht_gus"
  -ne 0 ]` di `prova_vecchio.sh` r. 349 fallirebbe. Per `macro_corpo` lo stesso (`genera.py` del giro 20 dava
  "nessuna", revisore del giro 21) con il controllo di r. 347-348.
- **La corsa del giro 21** (`risultati/risultato-rifai.txt`, `g21r1-vecchio`): `esito: 0`; `macro_corpo` con
  `+define+GRANDE` chip `q 42` e guscio non costruito con `GRANDE`; `macro_header` con il file prima chip `q 52` e
  guscio non costruito con `CFG_MH_VH` e `MH_VELOCE`. PicoRV32 ha 15 macro controllate (`g21r1/pico/gen/guscio_picorv32.txt`),
  come scritto.
- **Fermate giuste del convertitore o di `genera.py`, provate:** un chip solo con `negedge` (`c/ng.v`) e uno con
  `negedge` e `posedge` dello stesso clock (`c/pn.v`): "il clock non è un ingresso del modulo"; `q <= #1 d` (`c/dl.v`):
  "llhd.prb"; `/` e `%` (`c/dv.v`): "divisione e resto non supportati"; un valore di serie su una porta di ingresso
  (`c/dp.sv`, `input logic [7:0] d = 8'h55`, che con il banco che non la collega darebbe 55 nel chip): "valore
  iniziale su una porta"; `$readmemh` nel chip (`c/rm.v`): "forma di array non riconosciuta"; un'uscita scritta con
  `=` attraverso un'istanza con un pezzo (`.y(q[7:0])`, `c/bs.v`) o un `assign q = r[7:0]` (`c/ba.v`): il
  convertitore si ferma.
- **Fronte al tempo 0 in Verilator** (`c/t0.v`, banco con `reg clk;` e `initial clk = 1;`): chip e guscio contano tutti
  e due il fronte al tempo 0 (`q 20 30 40 50`, "5 Vcycle"), il guscio è già aperto.
- **`circt-verilog` non ha macro sue oltre a `__slang__`** (`circt-verilog -E c/pd.v`: di `SYNTHESIS`, `VERILATOR`,
  `SYSTEMVERILOG`, `CIRCT`, `COVERAGE` nessuna è definita), come dice il limite scritto.
- **`guscio_comune.cpp`**: le parole da 16 bit, la maschera dell'ultima parola, `a & ~b` per X e Z, i pezzi da 32 bit
  delle uscite e la codifica di `svLogic` (0, 1, Z = 2, X = 3 in aval/bval) letti nel codice: giusti.

## Aperti (non contati)

- **`VERILATOR_TIMING`.** Verilator la definisce con `--timing`, quindi anche con `--binary`, ma non con il `-E` che usa
  `genera.py` (`verilator -E --dump-defines` con e senza `--timing`). Un chip che la prova (`c/vt.v`) fa il guscio con
  il ramo senza; con un banco costruito con `--binary` il chip dà `q 42` e il guscio non si costruisce, con
  `FNX_GUSCIO_FERMO_la_macro_VERILATOR_TIMING_e_definita_nel_banco...`. È una fermata con il messaggio (che dice "nel
  banco", ma la definisce l'opzione di Verilator), e un chip che prova `VERILATOR_TIMING` è raro.
- **Riferimenti gerarchici a segnali interni del chip** (`dut.u_core.pc`, `uvm_hdl_read` di un registro interno): con
  il guscio il banco non si compila, o UVM dà un errore. Non sono valori diversi, ma `RISULTATI.md` non lo dice fra i
  limiti (parla solo della scrittura delle memorie).
- La tabella "Cosa c'è" non elenca i chip `chip/macro_*` e i banchi `banco/tb_macro_*`, `banco/prima_macro_header_tolta.sv`
  (sono descritti nel testo e in `prova_vecchio.sh`).
- Un simulatore diverso da Verilator non l'ho provato (qui non c'è). `confronto_casuale.py` e `programma.py` li ho letti,
  non riprovati da capo: non sono cambiati nel giro 21.

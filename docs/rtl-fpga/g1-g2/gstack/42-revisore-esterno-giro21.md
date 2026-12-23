# G1-G2, revisore esterno del giro 21 (23/12/2026)

Chi scrive: un revisore indipendente, cioè un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit e1042f1d: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e
`RISULTATI.md`. Ho guardato soprattutto la parte nuova del giro 20: `macro_controllate` riscritta con la strada "solo le
forme già provate" (`_senza_commenti`, `_guardia_del_file`, la lettura dei file con gli `include`, il ramo di riserva
`NonSeguito`). La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g20-est21/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: è quello del revisore del giro 20, con la cartella cambiata. Prima `genera.py` con le
  opzioni di serie (con il confronto a ingressi a caso), poi chip + banco e guscio + banco in Verilator 5.054
  (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`), chip prima del banco. `VLX` passa argomenti in più a Verilator,
  `NOGEN=1` usa il guscio già fatto, `SUF` dà un nome ai log;
- `g19/`: `genera.py`, `programma.py`, `confronto_casuale.py` del commit 96917f2e (giro 19), con i percorsi verso il
  repository; per il giro 18 ho usato la copia del revisore del giro 20 (`/home/claude/agw/rev-g19-est20/oldg/`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` le ho cancellate. `rifai_g12.sh`
intero non l'ho rifatto: ho letto la corsa in `/home/claude/agw/g20r1`.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO)

## Rilievi

### MEDIO 1: un `ifdef` dentro il corpo di un `define` non è più controllato: con `+define+` il guscio dà valori diversi senza fermarsi

**Dove.** `genera.py`, `macro_controllate`, funzione `leggi`: dopo un `` `define `` il corpo, con le righe che
continuano con `\`, si salta ("il corpo ... non si legge come direttive", `pos = fine_riga`). Così un `` `ifdef ``,
`` `ifndef `` o `` `elsif `` scritto nel corpo di una macro non entra in `stato`, e la macro che prova non è controllata.
Ma Verilator le direttive nel corpo le esegue quando la macro si usa, con le macro di quel momento (anche quelle del
banco):
```
$ verilator -E -P c/b.v                    ->  (d + 8'h01)
$ verilator -E -P +define+GRANDE c/b.v     ->  (d + 8'h02)
```

**Prova.** `c/mb.v`:
```
`define SOMMA(a) \
`ifdef GRANDE \
  (a + 8'h02) \
`else \
  (a + 8'h01) \
`endif
module mb(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `SOMMA(d);
endmodule
```
con il banco `c/tb_mb.sv` (4 fronti, stampa `q`):
```
./corri.sh mb mb c/mb.v c/tb_mb.sv
genera mb: uscita 0 ... macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: nessuna
rtl: 0 tb_mb: q 11 tb_mb: q 21 tb_mb: q 31 tb_mb: q 41
gus: 0 guscio mb: 4 Vcycle tb_mb: q 11 tb_mb: q 21 tb_mb: q 31 tb_mb: q 41
VLX="+define+GRANDE" SUF=-def NOGEN=1 ./corri.sh mb mb c/mb.v c/tb_mb.sv
rtl: 0 tb_mb: q 12 tb_mb: q 22 tb_mb: q 32 tb_mb: q 42
gus: 0 guscio mb: 4 Vcycle tb_mb: q 11 tb_mb: q 21 tb_mb: q 31 tb_mb: q 41
```
Chip `q 12`, guscio `q 11`; `grep -c Warning` dà 0 per la costruzione del chip e 0 per quella del guscio. Il guscio
non ha nessuna riga `FNX_GUSCIO_FERMO` (`gen-mb/guscio_mb.sv`: il `` `define SOMMA `` con il suo `` `ifdef GRANDE `` è
solo ripetuto dopo il modulo, r. 39-40).

**È una regressione del giro 20.** Con lo stesso `c/mb.v`:
- giro 18 (`oldg/genera.py`, `CONTROLLO.finditer` su tutto il testo): il guscio comincia con `` `ifdef GRANDE `` /
  `` `FNX_GUSCIO_FERMO_la_macro_GRANDE_e_definita_nel_banco_ma_il_guscio_e_fatto_senza `` (`gen-mbold/guscio_mb.sv` r. 2-3);
- giro 19 (`g19/genera.py`, la prova con `-D`): "il guscio si ferma se il banco le cambia: GRANDE" (`genera-mb19.log`);
- giro 20 (e1042f1d): "nessuna".

**Il testo non lo dice, ed è falso su questo punto.** `RISULTATI.md` r. 316-318: "Dal giro 20 si controllano tutte, con
la strada 'solo le forme già provate': non si controllano solo due forme, ognuna con la sua prova", cioè (a) e (b). Una
macro provata solo nel corpo di un `define` è una terza forma, non provata, che esce dal controllo. Lo stesso nella
docstring di `macro_controllate` ("il guscio le controlla tutte").

**Perché MEDIO e non ALTO.** Sono valori diversi senza fermarsi, con un chip e un banco legali, e la forma si trova in
librerie pubbliche molto usate: `prim_assert_standard_macros.svh` di OpenTitan (r. 18-19, 43-44, 89-90:
`` `ifdef FPV_ON `` / `` `ifndef FPV_ON `` dentro `` `define ASSERT_INIT ``, `ASSERT_FINAL`, `ASSERT_KNOWN`) e
`registers.svh` di PULP common_cells (r. 77-80, 91-94: `` `ifndef NO_SYNOPSYS_FF `` dentro `` `define FFSR ``,
`FFSRN`...), scaricati con `curl` da raw.githubusercontent.com. Ma in quei due casi il ramo cambia solo un'asserzione
(che il convertitore ferma già) o un commento, non la logica; e nei 18.136 file `.v/.sv/.vh/.svh` di questa macchina
(`tutti.txt`) un `ifdef` nel corpo di un `define` c'è solo in UVM e nei test di Verilator, non in un chip. Serve un chip
che scelga la logica così e un banco che definisca quella macro: possibile, meno comune del valore di serie dell'ALTO del
giro 20.

**Correzione possibile.** Leggere anche i corpi dei `define` per le prove (`` `ifdef ``/`` `ifndef ``/`` `elsif ``), senza
contarli per `fondo` né per la forma (a): una macro provata in un corpo diventa "controllata" se non è già "fissata"
prima (il corpo si espande più tardi, quindi la scelta più prudente è controllarla sempre). La prova: `c/mb.v` con
`+define+GRANDE` (chip `q 12`, il guscio non si deve costruire). Oppure scrivere la forma fra i limiti, con questa prova.

## Confermati (provati, nessun rilievo)

- **Le prove nuove di `prova_vecchio.sh` prendono il guasto del giro 19.** Con `g19/genera.py`, `chip/macro_serie.v`
  dà "il banco le cambia: nessuna" (`genera-ms19.log`): il guscio si costruirebbe con `+define+PASSO=8'h05` e il
  controllo `[ "$rc_cd_macro_serie_gus" -ne 0 ]` ... `FNX_GUSCIO_FERMO_la_macro_PASSO_e_definita` fallirebbe. Nella
  corsa `g20r1` (`vecchio/prova_vecchio.txt` r. 39-40, 49-50): con i define chip `q 45` e `q 42`, guscio non costruito
  con `PASSO` e `FPGA` nel messaggio; senza define `q 41` con il chip e con il guscio.
- **`macro_dentro`**: con il codice di oggi la macro esterna `FPGA` è controllata e ferma il guscio da sola, quindi la
  coppia del MEDIO del giro 20 non passa più (il controllo chiede `FPGA` nel messaggio: giusto, è la prima).
- **PicoRV32 ha 15 macro controllate** (`g20r1/pico`: `DEBUG` ... `PICORV32_TESTBUG_003/004/005` ... `RISCV_FORMAL_BLACKBOX_REGS`),
  come dice ora `RISULTATI.md` r. 339; la corsa finisce con UVM_ERROR 0 e la stessa impronta del chip.
- **Forma (a) con `` `undef ``.** Verilator 5.054: un `` `undef U `` nel sorgente toglie anche un `+define+U` della riga
  di comando (`verilator -E -P +define+U c/a.v` dà il ramo `else`), quindi "fissata" dopo un `undef` è giusta; un
  `` `define P `` nel sorgente invece perde contro `+define+P=8` (con `%Warning-DEFOVERRIDE`), che è il limite già
  scritto in `RISULTATI.md` r. 46-48 ("in Verilator vince la riga di comando").
- **`_guardia_del_file`** non prende per guardia un header fatto solo di un valore di serie (`` `ifndef PASSO `` /
  `` `define PASSO 8'h01 `` / `` `endif ``: corpo vuoto, quindi non è una guardia) né due valori di serie di fila
  (testo dopo il primo `endif`): letto nel codice.
- **Ricerca degli `include`.** Verilator non cerca nella cartella del file che include (prova in `/tmp`: "Cannot find
  include file"), `trova` sì; ma se i file letti non sono gli stessi il controllo `set(da_verilator) <= letti` manda al
  ramo di riserva, che controlla tutte le macro provate: nessun caso silenzioso trovato lì.

## Aperti (non contati)

- Un banco che include l'header del chip (con la guardia) e poi fa `` `undef `` di una macro dell'header prima del chip:
  la macro è "fissata" (forma a) ma nel chip l'header è saltato per la guardia, quindi il chip vede la macro tolta e il
  guscio no. Letto nel codice, non provato: è della stessa famiglia del limite già scritto (r. 333-335, banco che
  definisce la guardia di un header del chip), e mi pare raro.
- Un banco compilato con un `+incdir+` che fa trovare al chip un header diverso da quello che ha letto `genera.py`
  (cartelle dei file del chip): il chip cambia, il guscio no. È un ambiente diverso da quello del chip dato a
  `genera.py`, come un `-D`; non l'ho provato fino in fondo.
- `confronto_casuale.py`, `programma.py` e `guscio_comune.cpp` non sono cambiati nel giro 20; non li ho riprovati da capo.
- Un simulatore diverso da Verilator non l'ho provato (qui non c'è).

# G1-G2, revisore esterno del giro 19 (23/12/2026)

Chi scrive: un revisore indipendente, cioè un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit f02762d8: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `prova_vecchio.sh` e
`RISULTATI.md`. Ho guardato soprattutto la parte nuova del giro 18 (`macro_controllate` e i controlli delle macro in
testa al guscio). La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g18-est19/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: prima `genera.py` con le opzioni di serie (confronto a ingressi a caso da 8000
  cicli), poi chip + banco e guscio + banco in Verilator 5.054 (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`,
  come `prova_vecchio.sh`), con il chip prima del banco. `VLX` passa argomenti in più a Verilator (`+define+`,
  `+incdir+`), `PRIMA` dà file da compilare prima del chip o del guscio.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` le ho cancellate. `rifai_g12.sh`
intero non l'ho rifatto. Ho letto la corsa in `/home/claude/agw/g18r1`: 8 passi su 8 come attesi,
246 + 239 + 59 + 100 + 46 + 50 + 704 + 676 = 2.120 s, come è scritto. In `vecchio/prova_vecchio.txt` le righe 37 e 44
(`macro_banco`) tornano con `RISULTATI.md`. In `prova_vecchio.sh` le righe 287-289 controllano l'uscita diversa da 0 e
il nome della macro: un guscio senza controlli si costruirebbe e la prova uscirebbe con 1.

## Esito: PULITO (0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO)

Non ho trovato un chip o un banco normale e comune con cui il guscio dà in silenzio valori diversi dal chip. Ho trovato
due casi in cui il controllo nuovo delle macro dice che il guscio è fatto con uno stato della macro diverso da quello
vero. Tutti e due finiscono in una fermata dove il chip va (MEDIO 1 e 2). Ho trovato anche un caso raro di valori
diversi in silenzio, con un banco che definisce la guardia di un include (BASSO 1).

## Rilievi

### MEDIO 1: una macro che il chip definisce da solo (in un suo include) viene presa per "non definita nel guscio": un banco che compila prima lo stesso header si ferma, e il messaggio è falso

**Dove.** `genera.py` r. 499-500: `di_verilator` sono le macro che Verilator ha già da solo (`--dump-defines` su un
file vuoto), e `controllate = [(n, n in di_verilator) ...]`. Con `False` il guscio scrive in testa
`` `ifdef N `` → `` `FNX_GUSCIO_FERMO_la_macro_N_e_definita_nel_banco_ma_il_guscio_e_fatto_senza `` (r. 560-563). Una
macro che il file del chip definisce da solo (con un `define` suo o di un suo include) e poi controlla con `ifdef` è
quindi "fatta senza", ma il FNX-IR è fatto **con** quella macro. Lo stesso dice `RISULTATI.md` r. 304-305 ("fatto
con le macro che ha `genera.py` (solo quelle di Verilator)") e r. 308 ("se nel banco lo stato è diverso, il guscio non
compila").

**Prova.** `c/hdr/cfg.vh` (guardia `CFG_VH`, `` `define USA_PIU ``, `` `define PASSO 8'h03 ``), `c/hdr/hc.v`
(`` `include "cfg.vh" ``, `` `ifdef USA_PIU q <= d + `PASSO; `else q <= d; ``), un pacchetto del banco
`c/hdr/tb_pkg.sv` che include lo stesso `cfg.vh` (la forma comune di un pacchetto UVM che legge le define del DUT),
compilato prima del chip, e `c/hdr/tb_hc.sv`:
```
VLX="+incdir+$PWD/c/hdr" PRIMA="c/hdr/tb_pkg.sv" ./corri.sh hc hc c/hdr/hc.v c/hdr/tb_hc.sv
genera hc: uscita 0 ... macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: USA_PIU
rtl: 0 tb_hc: q 13 (passo 03) tb_hc: q 23 (passo 03) tb_hc: q 33 (passo 03) tb_hc: q 43 (passo 03)
gus: 1  FNX_GUSCIO_FERMO_la_macro_USA_PIU_e_definita_nel_banco_ma_il_guscio_e_fatto_senza
```
Il chip e il FNX-IR hanno tutti e due `USA_PIU` definita (q = d + 3), e il banco ha lo stesso stato. Eppure il guscio
non compila, e il messaggio dice "fatto senza", che è falso.

**Perché MEDIO.** È una fermata con un messaggio e non un valore sbagliato. Ma capita con un banco normale e comune: un
pacchetto del banco che include l'header di configurazione del DUT, compilato prima. Il testo "se nel banco lo stato è
diverso" qui non è vero, perché lo stato è lo stesso. **Correzione possibile.** Come stato "del guscio" usare quello che
le macro hanno nel punto del controllo dentro il file del chip (per esempio definite dal file stesso prima del
controllo), non solo quelle di Verilator. Oppure scrivere fra i limiti che un banco che compila prima lo stesso header
del chip ferma il guscio.

### MEDIO 2: il FNX-IR è fatto dal preprocessore di circt-verilog, non da quello di Verilator: per `VERILATOR` (e `SYSTEMVERILOG`, `verilator`, `verilator3`) il controllo è al contrario

**Dove.** Lo stesso `di_verilator` (r. 499). Il convertitore della fase 1 preprocessa con `circt-verilog`
(`fase1/fnxir/converti.py` r. 66-70 e r. 107-114, Q2f), che non definisce `VERILATOR` né `SYSTEMVERILOG` (definisce
invece `__slang__`). Il guscio scrive invece `` `ifndef VERILATOR `` →
`` `FNX_GUSCIO_FERMO_la_macro_VERILATOR_non_e_definita_nel_banco_ma_il_guscio_e_fatto_con ``. Il commento in testa al
guscio dice "il guscio è fatto con il loro stato in genera.py (definite solo quelle di Verilator)".

**Prova.** Le macro che hanno i due preprocessori, provate con `c/mac.v`:
```
circt-verilog -E c/mac.v | grep yes   ->  slang_yes cov_yes
verilator -E -P c/mac.v | grep yes    ->  sv_yes vl_yes cov_yes vlow_yes cbo_yes
```
`c/vl.v`: `` `ifdef VERILATOR q <= d + 8'h01; `else q <= d + 8'h02; `endif ``.
- `genera.py` di serie si ferma al confronto ("ciclo 0: registro q diverso ... interprete 0x54, verilator 0x53"): il
  FNX-IR ha il ramo `else`. Con `--senza-confronto`, `gen-vl2/vl.fnx` r. 6-7 ha `%2 = const 8 #2`, `%3 = add 8 %0 %2`,
  e il guscio comincia con `` `ifndef VERILATOR `` / `FNX_GUSCIO_FERMO_..._VERILATOR_non_e_definita_nel_banco_ma_il_guscio_e_fatto_con``.
- Con un preprocessore che non definisce `VERILATOR` (qui c'è solo circt-verilog, cioè slang, lo stesso del
  convertitore): `circt-verilog -E gen-vl2/guscio_vl.sv` → `error: unknown macro or compiler directive
  '`FNX_GUSCIO_FERMO_la_macro_VERILATOR_non_e_definita_nel_banco_ma_il_guscio_e_fatto_con'`. Il guscio si ferma proprio
  dove il chip prende lo stesso ramo del FNX-IR.
- In Verilator il controllo passa sempre: con `--senza-confronto` chip `q 11 21 31 41`, guscio `q 12 22 32 42`, senza
  fermarsi (`corsa-vl-*-sc.log`). Qui protegge solo il confronto a ingressi a caso, non il controllo delle macro.

**Perché MEDIO e non ALTO.** Nel flusso di serie in Verilator la differenza la prende il confronto (che si ferma con
"valori diversi", senza dire perché). In un altro simulatore è una fermata con un messaggio: VCS e Xcelium non li ho
provati, qui non ci sono, ma il preprocessore del convertitore mostra lo stesso errore. `ifdef VERILATOR` è comune nei
chip pubblici (lint, aggiramenti): in un simulatore diverso da Verilator ogni chip così ha un guscio che non compila,
anche quando i due rami fanno la stessa cosa. Il testo ("solo quelle di Verilator") è falso per queste macro.
**Correzione possibile.** Prendere lo stato delle macro dal preprocessore del convertitore (`circt-verilog -E`),
oppure fermare `genera.py` (o scrivere un ATTENZIONE) quando il chip controlla una macro che i due preprocessori hanno
in modo diverso.

### BASSO 1: la guardia di un include non è controllata: un banco che la definisce prima dà valori diversi in silenzio

**Dove.** `genera.py` r. 401 e 426-427: le macro "guardia" (`` `ifndef X `` seguito da un `` `define X `` vuoto) non
sono controllate. `RISULTATI.md` r. 306-307 lo scrive ("senza le guardie"), ma non dice cosa succede.

**Prova.** Stesso `c/hdr/hc.v`. Il banco compila prima `c/hdr/tb_cfg_suo.sv` (`` `define CFG_VH `` e
`` `define PASSO 8'h07 ``: la sua configurazione al posto di `cfg.vh`), poi `c/hdr/tb_hc2.sv`, che stampa `` `PASSO ``:
```
rtl: 0 tb_hc2: q 10 (passo 07) tb_hc2: q 20 (passo 07) ...
gus: 0 guscio hc: 4 Vcycle tb_hc2: q 13 (passo 03) tb_hc2: q 23 (passo 03) ...
```
Il chip salta `cfg.vh` (q = d), il guscio no (q = d + 3). In più il `` `define PASSO 8'h03 `` copiato in fondo al guscio
cambia la macro del banco da 07 a 03. Non ci sono avvisi.

**Perché BASSO.** Serve un banco che definisce la guardia di un header del chip per sostituirlo: si può fare, ma non è
comune. Correzione: controllare anche le guardie. La fermata in più che ne viene è lo stesso caso del MEDIO 1, e si
può togliere con la stessa correzione. Oppure scrivere il caso fra i limiti.

## Confermati (provati, nessun rilievo)

- **Fermati con un messaggio dal convertitore** (non sono errori del guscio): una porta di ingresso con un valore di
  serie (`input logic [7:0] inc = 8'h05`, "valore iniziale su una porta", Q2); `input tri1 en` ("forma di llhd.net non
  prevista", Q1); `assign #3 q = r` ("operazione sconosciuta llhd.delay", J2). Il chip in Verilator va in tutti e tre i
  casi (`q 15 25 35 45`; `q 11 21 31 41`; `q 00 11 21 31` a t+1).
- **`chip/macro_banco.v`**: la prova prende il guasto che dice (righe 287-289 di `prova_vecchio.sh`, e la corsa
  `g18r1`).
- **PicoRV32**: le 15 macro controllate in `g18r1/pico/gen/guscio_picorv32.sv` sono tutte `` `ifdef `` di macro del
  sorgente (`DEBUG`, `RISCV_FORMAL`...). Nessuna è `VERILATOR`, quindi il MEDIO 2 non tocca PicoRV32.

## Aperti (non contati)

- **`+define+` che sovrascrive un `define` senza `ifdef`** (fuori da questi rilievi, perché è dentro il limite scritto
  "`define` dati al simulatore: `genera.py` non passa `-D` al convertitore"). `c/ov.v`: `` `define PASSO 8'h01 ``
  senza `ifdef`, `q <= d + `PASSO`. Con `+define+PASSO=8'h05` Verilator tiene il valore della riga di comando
  (`%Warning-DEFOVERRIDE`, anche nel costruire il guscio): chip `q 15`, guscio `q 11`, banco `passo 05` in tutti e due.
  Il controllo del giro 18 non lo vede, perché `PASSO` non è in un `ifdef`. C'è solo l'avviso di Verilator, e lo stesso
  avviso esce sia con il chip sia con il guscio.
- Un simulatore a 4 stati e un simulatore diverso da Verilator non li ho provati (qui non ci sono). Per il MEDIO 2 ho
  usato `circt-verilog -E` come preprocessore senza `VERILATOR`.

# G1-G2, revisore esterno del giro 18 (23/12/2026)

Chi scrive è un revisore indipendente: un'altra istanza di Claude, senza skill. Ho rivisto `lab/rtl-fpga/g1-g2/` al
commit c3837698: `genera.py`, `confronto_casuale.py`, `programma.py`, `guscio_comune.cpp`, `nomi.cpp`,
`prova_vecchio.sh` e `RISULTATI.md`. La domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g17-est18/`:
- `c/`: i chip e i banchi scritti da me;
- `corri.sh NOME TOP CHIP BANCO`: `genera.py` di serie (confronto a ingressi a caso da 8000 cicli), poi chip + banco e
  guscio + banco in Verilator 5.054 (`--binary --x-initial 0 --x-assign 0 -Wno-fatal`, come `prova_vecchio.sh`), con
  il chip compilato prima del banco;
- `fuzz_ar.py` + `corri_fa.sh SEME CARTELLA fuzz_ar.py`: chip a caso con aritmetica larga, risultati in
  `fa-batch1.txt` (F = 1) e `fa2-batch.txt` (F = 2, con `GENOPT="--F 2"`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Ho cancellato le cartelle `obj-*`. Non ho rifatto
`rifai_g12.sh` intero: ho letto la corsa in `/home/claude/agw/g17r1` (8 passi su 8, 400 + 377 + 84 + 141 + 60 + 68 +
838 + 823 = 2.791 s, come scritto; le righe di `vecchio/prova_vecchio.txt` tornano con `RISULTATI.md`: `reset_lungo`
al ciclo 2287 nella corsa "reset attivi bassi, reset rari solo nel primo quarto", `tagliato` al ciclo 3, `unico_tutti`
uscita 0, `attributo_tre` "2 tolti", ecc.).

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO)

Non ho trovato un chip o un banco legale con cui il guscio dà uscite diverse dal chip, per gli stessi ingressi, senza
fermarsi. Ho trovato un caso in cui il banco riceve dal file del guscio un `define` diverso da quello del chip, senza
avvisi, e una frase di `RISULTATI.md` che dice il contrario (MEDIO 1).

## Rilievi

### MEDIO 1: i `define` e il `timescale` del file del chip sono copiati "congelati": se nel file del chip dipendono da un `+define+`, il banco dopo il guscio ne vede un altro, e `RISULTATI.md` r. 297 dice che è lo stesso

**Dove.** `genera.py`, `direttive_da_verilog` (r. 398-465): direttive e `define si leggono con `verilator -E` sui soli
file del chip, senza i `+define+` che l'utente darà al simulatore, e si scrivono nel guscio così come sono venuti, senza
gli `ifdef` intorno. `RISULTATI.md` r. 297: "un `define dato con `+define+` al banco vale per tutti e due ed è lo
stesso". Il commento scritto in ogni guscio: "i `define del file del chip sono ripetuti alla fine, così valgono per i
file compilati dopo come con il chip".

**Prova** (comandi in `/home/claude/agw/rev-g17-est18/`). `c/cf.v`:
```
`ifdef LUNGO
`define N_CICLI 20
`else
`define N_CICLI 5
`endif
module cf(input clk, input [7:0] d, output reg [7:0] q); ... q <= d + 8'h01; ...
```
La logica del chip non usa né `LUNGO` né `N_CICLI`; il banco `c/tb_cf.sv` fa `` `N_CICLI `` cicli. `genera.py` di
serie: uscita 0, e in fondo a `gen-cf/guscio_cf.sv` scrive `` `define N_CICLI 5 `` (senza `ifdef`). Chip e guscio
compilati prima del banco:

| `+define+` al simulatore | chip + banco | guscio + banco |
| --- | --- | --- |
| nessuno | `tb_cf: N_CICLI 5, q 51` | `guscio cf: 5 Vcycle`, `tb_cf: N_CICLI 5, q 51` |
| `+define+LUNGO` | `tb_cf: N_CICLI 20, q 41` | `guscio cf: 5 Vcycle`, `tb_cf: N_CICLI 5, q 51` |

Con `+define+LUNGO` il banco fa 5 cicli invece di 20 e vede `q 51` invece di `41`, senza avvisi (il log di
costruzione del guscio non ha warning). Lo stesso con il `timescale`: `c/ct.v` con `` `ifdef SIM_NS `timescale 1ns/1ps
`else `timescale 1us/1ns `endif ``: con `+define+SIM_NS` il banco dopo il chip ha `Time scale of tb is 1ns / 1ps`
(fine a 20 us), dopo il guscio `1us / 1ns` (fine a 20 ms). È lo stesso guasto del giro 14 (un banco che eredita
dal file del chip), qui con un `ifdef` comandato da `+define+`.

Una variante non è un guasto in Verilator: con `` `ifndef N_CICLI `define N_CICLI 5 `endif `` e
`+define+N_CICLI=20` Verilator tiene il valore della riga di comando (`%Warning-DEFOVERRIDE`) e i due danno 20. In un
simulatore dove un `define nel file vince sulla riga di comando darebbe 5 contro 20: non l'ho verificato (qui c'è
solo Verilator).

**Perché MEDIO e non ALTO.** Il guscio dà le uscite giuste per gli ingressi che riceve; cambia il banco. Serve un
file del chip con `define (o `timescale) dentro un `ifdef` comandato da un `+define+`, usati dal banco, e la logica del
chip che non ne dipende (se ne dipende è il limite già scritto: "un chip la cui logica cambia con un `define` va
convertito con il `define` già scritto nel sorgente"). Non è raro negli header di configurazione degli IP, ma è meno
comune di un banco senza `timescale` (ALTO del giro 14). La frase di r. 297 però è falsa in questo caso.

**Correzione possibile.** Scriverlo fra i limiti (r. 297 e il commento nel guscio): "i `define e le direttive sono
quelli del file del chip senza `+define+`; un `+define+` che nel file del chip cambia un `define o il `timescale non
arriva al banco". Oppure fermare `genera.py` (o scrivere un ATTENZIONE) quando una direttiva o un `define sta dentro un
`ifdef`/`ifndef` nel file del chip. Lo stesso vale, non verificato, per un `ifdef VERILATOR` nel file del chip quando
il guscio gira in un altro simulatore: il preprocessore di `genera.py` è Verilator, quindi si copia il ramo di
Verilator.

### BASSO 1: "o tutti gli stati di un enum" vale solo per un enum che usa tutti i 2^w valori; una macchina a stati con 3 stati e `unique case` senza `default` ferma `genera.py`

**Dove.** `RISULTATI.md` r. 189-191 e `genera.py` r. 219: un `unique`/`priority` `case` senza `default` non ferma
"se i rami costanti e diversi sono tutti i valori del selettore (... 4 valori su 2 bit, o tutti gli stati di un enum)".
Il codice (r. 220-222) chiede `len(set(valori)) == len(valori) == 2 ** w`.

**Prova.** `c/enum3.sv`: `typedef enum logic [1:0] {IDLE, RUN, DONE}`, `st_t st = IDLE`, `unique case (st)` con i tre
stati e senza `default`. `genera.py` di serie esce con 1: "dal sorgente: enum3, case unique (sorgente e,8:17,8:21):
asserzione implicita che il chip in Verilator controlla e il motore no". Il chip con `c/tb_enum3.sv` (2000 cicli, `rst`
e `go` a caso) in Verilator: nessun "Assertion failed", `tb_enum3: 2000 cicli q 15`, uscita 0, anche con
`--x-initial unique --x-assign unique +verilator+rand+reset+2` (lo stato ha il valore iniziale e riceve solo valori
dell'enum).

**Perché BASSO.** È una fermata con un messaggio chiaro, `--accetta-rapporto` c'è, e con un valore fuori dall'enum
(possibile in un registro di 2 bit) l'asserzione potrebbe davvero scattare, quindi fermarsi è prudente. Ma la frase "o
tutti gli stati di un enum" fa credere che una macchina a stati con tutti i suoi stati elencati passi, ed è il caso
comune (3, 5, 6 stati). Correzione: "o tutti gli stati di un enum che usa tutti i 2^w valori; con meno stati si ferma".

## Confermati (provati, nessun rilievo)

- **Motore contro chip, aritmetica larga** (le parole da 16 bit del motore: riporti, prodotti, scorrimenti e confronti
  fra parole; non c'era nei fuzz dei giri 16 e 17, che erano su memorie e catene di mux). `fuzz_ar.py`: 4 ingressi e
  6 registri da 1 a 100 bit (1, 15, 16, 17, 31, 32, 33, 47-49, 63-65, 79, 80, 96, 100), espressioni a caso di
  profondità 2-4 con `+ - * & | ^ ~`, `-x`, `<< >>` di quantità variabile e costante fino a 69, confronti con e senza
  `$signed`, `?:`, concatenazioni, repliche, riduzioni, `&& ||`, pezzi `[a:b]`. Il banco usa un xorshift suo (non
  `$urandom`, vedi sotto) e stampa uscite e ingressi. F = 1: 24 chip in `fa-batch1.txt` più `fa3`, `fa4`, `fa5`;
  F = 2: 12 chip in `fa2-batch.txt` (da 3 a 22 scambi). Tutti: `genera.py` passa (8000 cicli uguali) e 3000 righe
  uguali fra chip e guscio. La prova prende un guasto: lo stesso guscio di `fa45` costruito con `-DFNXG_ROTTO` dà
  la riga 5 diversa (`10000000000000001` contro `00000000000000001`).
- **Fermati con un messaggio** (non sono errori del guscio): `always @(negedge clk)` ("il clock non è un ingresso del
  modulo"); due clock in due blocchi ("due domini di clock"); clock diviso da un registro e clock con porta
  (`clk & en`); `q <= #1 d` (`llhd.prb`); porta `inout` (`!llhd.net`); porte `[1:0][3:0]` (`!hw.array<2xi4>`, come
  scritto in `RISULTATI.md`); un `#(.W(8), .INC(8'h05))` o un `defparam` nel banco: `%Error-PINNOTFOUND` anche con
  `-Wno-fatal` (vero quello che dice `RISULTATI.md`: "un `#(...)` nell'istanza non si costruisce"); `unique case`
  con un ramo `3'd4` su un selettore di 2 bit e con due rami uguali (prudente: non salta il controllo).
- **Clock come dato** (`q <= d + {7'b0, clk}`): stessa traccia (`q 11 21 31 41`).
- **Ingressi non usati** (`spare`, `unused1`): il guscio ha le porte, stessa traccia.
- **Fronte al tempo 0** (`initial begin clk = 1; ...` con `reg clk;`): in Verilator il guscio non si ferma, stessa
  traccia del chip (`t1 q 01 t11 q 02`, `guscio cnt: 2 Vcycle`).
- **`norm.sv`** (`always_ff` con reset sincrono, senza valori iniziali): `genera.py` passa, 5 corse uguali.

## Aperti (non contati)

- **`$urandom` nel banco con Verilator.** Con `$urandom` il banco del chip `fa2` riceveva altri ingressi che con il
  guscio. Causa (provata): Verilator toglie l'assegnamento `i1 = {$urandom, ...}` a un ingresso che il chip non legge
  (codice morto), e con lui le chiamate a `$urandom`; il guscio passa tutti gli ingressi al motore, quindi le chiamate
  restano e la sequenza si sposta. Stampando anche `i1` (che così è vivo) le due corse hanno gli stessi ingressi e le
  stesse uscite. È un comportamento di Verilator, non un valore sbagliato del guscio, ma un banco con `$urandom` può
  dare tracce diverse fra chip e guscio in Verilator. Non l'ho cercato in altri simulatori.
- `ifdef VERILATOR` nel file del chip con il guscio in un altro simulatore (MEDIO 1): non verificato, c'è solo Verilator.
- Non ho provato simulatori a 4 stati.

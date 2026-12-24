# G1-G2, giro 30: revisore esterno (istanza di Claude separata, solo file e domanda)

Domanda: il guscio fatto da `lab/rtl-fpga/g1-g2/genera.py` (commit `5d13fb85`, ramo `claude/agenti`), compilato in
Verilator 5.054 al posto del chip con gli stessi file del banco (prima e dopo), le stesse opzioni `+define+`/`-D`/`-U`
e lo stesso comando, stampa le stesse righe del chip, oppure non si costruisce con un nome `FNX_GUSCIO_FERMO`, oppure
si ferma mentre gira con un suo messaggio, oppure `genera.py` si ferma con un messaggio? E `fuzz_env.py` prova davvero
quello che dice?

**Esito: NON PULITO**: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO. Tutti e due MISURATO, con la prova sotto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054):** ogni caso con `/home/claude/agw/rev29/run_case.sh` (`R` =
  `/home/claude/agw/rev30-est/r`): `genera.py`, poi chip+banco e guscio+banco con le stesse opzioni (`-Wno-fatal
  -Wno-lint -Wno-style --binary --x-initial 0 --x-assign 0 --top-module tb`, più `VLX` dove scritto). Chip e banchi in
  `/home/claude/agw/rev30-est/c/`, log in `/home/claude/agw/rev30-est/r/` (`genera-*.log`, `costr-*.log`,
  `corsa-*.log`; le cartelle `obj-*` sono cancellate). I due rilievi si rifanno con
  `bash /home/claude/agw/rev30-est/repro.sh` (uscita salvata in `repro.out`).
- **Verificato:** `fuzz_env.py` del commit su semi nuovi (`--seeds 3000:3014 --variants 4 -j 1`, 60 casi, cartella
  `/home/claude/agw/rev30-est/fz/`, riassunto in `/home/claude/agw/rev30-est/fz-summary-s3000-3014.txt`):
  discard 18, genera_stop 12, same 14, stop 16, **WRONG 0, WRONG_BUILD 0**. Ho guardato a mano uno degli `stop`
  (`s3003 v0`): il file prima ha davvero un suo `fz_pkg` e un suo `fz_sub`, quindi la fermata è giusta.
- **Verificato leggendo il codice:** `testo_sv`, `testo_cpp`, `guscio_comune.cpp`, `porte_da_verilog`, `_unit_items`,
  `_override_checks`, `_kept_checks`, `fuzz_env.py` (scritto nei rilievi dove serve).
- **NON verificato:** `prova_vecchio.sh`, `rifai_g12.sh` e `prova_pico.sh` (non rifatti: gira un'altra prova lunga);
  simulatori diversi da Verilator; `--F` maggiore di 1 con scambi veri (il mio chip con `--F 2` ha 0 scambi); ogni
  forma possibile dentro le due classi trovate. I voti sono un mio giudizio.

## Rilievi

### R1 — ALTO: un `bind` del banco nel chip, collegato a un segnale interno, dà valori diversi senza avvisi

Legare un monitor o un controllo ai segnali interni del DUT con `bind` è una forma comune nei banchi SystemVerilog. Con
il guscio il nome interno non c'è; nelle connessioni di porta Verilator crea allora un filo implicito di 1 bit
(IEEE 1800-2017 §6.10), che vale sempre 0, e il banco si costruisce e gira. `RISULTATI.md` dice: "Un banco che legge
segnali interni del chip (`dut.u_core.pc`, `uvm_hdl_read`) non si costruisce con il guscio, che non li ha: fermata, non
valori diversi". Con `bind` non è vero.

Chip `c/bd.v`:

```verilog
module bd(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] cnt = 8'h00;
  initial q = 8'h00;
  always @(posedge clk) begin cnt <= cnt + 8'd1; q <= q + d; end
endmodule
```

Banco `c/tb_bd.sv` (pezzo): `module mon(input clk, input [7:0] cnt); always @(negedge clk) $display("mon: %m cnt %0d",
cnt); endmodule` e, dentro `tb`, `bind bd mon u_mon(.clk(clk), .cnt(cnt));`.

```
R=/home/claude/agw/rev30-est/r bash run_case.sh bd bd bd.v tb_bd.sv --cicli-confronto 300
genera bd: uscita 0
rtl: 0 mon: tb.dut.u_mon cnt 1 mon: tb.dut.u_mon cnt 2 mon: tb.dut.u_mon cnt 3 mon: tb.dut.u_mon cnt 4 tb_bd: q 4
gus: 0 guscio bd: 4 Vcycle mon: tb.dut.u_mon cnt 0 mon: tb.dut.u_mon cnt 0 mon: tb.dut.u_mon cnt 0 mon: tb.dut.u_mon cnt 0 tb_bd: q 4
```

Nessun `FNX_GUSCIO_FERMO` e nessun errore. Altre due forme della stessa classe:

- **Un controllo legato (`c/tb_bd3.sv`, modulo `chk3` che confronta `q` e `cnt`):** chip `tb_bd3: q 6` e nessun
  allarme; guscio 5 righe `chk3: q 1 differs from cnt 0 at 15` ... e poi `tb_bd3: q 6`. Il controllo dà un falso
  allarme (o, al contrario, un controllo che col chip fallisce col guscio passa).
- **`bind` su un sotto-modulo del chip (`c/bs.v` + `c/tb_bs.sv`, `bind inc8 mon u_mon(.clk(clk), .seen(seen))`):** il
  `bind` va sul segnaposto `inc8` che il guscio mette dentro di sé (`fnx_dup_0`), dove `clk` e `seen` sono fili
  impliciti. Chip: 4 righe `mon: tb.dut.u_inc.u_mon seen 1` ... `seen 4`, poi `tb_bs: q 5`; guscio: solo
  `tb_bs: q 5` (le 4 righe del monitor spariscono).

Con un comando più stretto (senza `-Wno-lint`, con `-Wno-fatal`) il guscio si costruisce lo stesso: c'è solo
`%Warning-IMPLICIT: tb_bd.sv:8:37: Signal definition not found, creating implicitly: 'cnt'` (MISURATO,
`r/costr-bd-strict.log`), che non nomina il guscio. Con `.*` invece (`bind bd chk u_chk(.*)`, `c/tb_bd2.sv`) il guscio
non si costruisce (`Can't find definition of variable: 'cnt'`, senza nome `FNX`): fermata. Ho provato anche a mettere
`` `default_nettype none `` intorno al modulo del guscio (`r/gen-bd3n/`): non cambia niente, il filo implicito segue
il `default_nettype` del file del banco, dove sta il `bind`.

`PIANO-v4.md` ha il passo U4 ("asserzioni legate al chip con `bind`: restano solo quelle sulle porte, le altre si
elencano"), ma oggi il guscio non le ferma e non le elenca. Voto ALTO: valori diversi senza nessun avviso con il
comando di serie, con una forma comune di banco (ogni `bind` che usa un nome interno), e una frase di `RISULTATI.md`
falsa. Una correzione possibile (non provata): dichiarare nel guscio ogni nome interno del chip (dall'albero di
Verilator, che `porte_da_verilog` già legge) con una forma che non si può collegare senza un errore con un nome
`FNX_GUSCIO_FERMO`, così il filo implicito non nasce; lo stesso nei segnaposto dei sotto-moduli.

### R2 — MEDIO: un parametro del chip cambiato dal banco passa in silenzio con `-Wno-PINNOTFOUND`

`RISULTATI.md` (riga 303) e `genera.py` (riga 26): "nessun parametro (...) un `#(...)` nell'istanza non si
costruisce". Verilator 5.054 dà `%Error-PINNOTFOUND: ... Parameter not found: 'STEP'`, che però è un avviso che si
spegne con `-Wno-PINNOTFOUND`. Con quell'opzione il guscio si costruisce e usa il valore con cui il chip è stato
convertito. `genera.py` stesso considera `-Wno-PINNOTFOUND` un'opzione possibile del banco: per i segnaposto dei moduli
scrive "The checks are hard errors also with -Wno-fatal and -Wno-PINNOTFOUND (MISURATO)" (`testo_sv`); per i parametri
del chip in cima no.

Chip `c/pm.v`: `module pm #(parameter [7:0] STEP = 8'd1) (input clk, input [7:0] d, output reg [7:0] q); ...
q <= q + d + STEP;`. Banchi: `c/tb_pm.sv` (`pm #(.STEP(8'd5)) dut(...)`), `c/tb_pm2.sv` (`defparam dut.STEP = 8'd5;`),
`c/tb_pm3.sv` (`pm #(8'd5) dut(...)`).

```
R=... bash run_case.sh pm pm pm.v tb_pm.sv --cicli-confronto 300
genera pm: uscita 0
rtl: 0 tb_pm: q 24
gus: 1                     (costr-pm-gus.log: %Error-PINNOTFOUND: tb_pm.sv:4:9: Parameter not found: 'STEP')
VLX=-Wno-PINNOTFOUND NOGEN=1 SUF=w bash run_case.sh pm|pm2|pm3 pm pm.v tb_pm*.sv
rtl: 0 tb_pm: q 24     gus: 0 guscio pm: 4 Vcycle tb_pm: q 8
rtl: 0 tb_pm2: q 24    gus: 0 guscio pm: 4 Vcycle tb_pm2: q 8
rtl: 0 tb_pm3: q 24    gus: 0 guscio pm: 4 Vcycle tb_pm3: q 8
```

Voto MEDIO: valori diversi senza avvisi, ma solo con un'opzione che non è di serie. Senza l'opzione è una fermata, ma
senza un nome `FNX_GUSCIO_FERMO` (già scritto come limite, revisore esterno del giro 16). Una correzione possibile (non
provata): dare al guscio gli stessi parametri del chip, con il loro valore di conversione, e un blocco `if` che non
compila con un nome `FNX_GUSCIO_FERMO_parameter_STEP_...` se il valore è diverso, come per le macro.

## Già scritto fra i limiti, o scelta voluta (non contato)

- `force` e `release` su un'uscita che nel chip è un filo (`c/fw.v` + `c/tb_fw.sv`): chip `released q 04`, guscio
  `released q aa`, e il banco finisce prima del fronte dopo, quindi senza fermata. È il BASSO del giro 4 scritto in
  `RISULTATI.md` (righe 59-61, "tiene il valore forzato fino al fronte dopo").
- Il guscio scrive in più, su stderr, la riga `guscio TOP: N Vcycle` alla fine; `fuzz_env.py` e `run_case.sh` la
  tolgono. Scelta del progetto, non la conto.
- Una porta `enum` (BASSO del giro 29) e l'ordine degli `initial` al tempo 0 (BASSO del giro 3): non rifatti.

## Provati e a posto (MISURATO, file in `/home/claude/agw/rev30-est/c/`)

- Ingressi scritti dal banco nello stesso istante del fronte in quattro modi (`always @(posedge clk) d = d + 1`,
  `@(posedge clk); d = ...` in un `initial`, `#15 d = 7` sul fronte, clock e dato nello stesso `initial`:
  `tb_rcA`-`tb_rcD.sv`), un `clocking` con `input #1step` e `output #2` (`tb_cb.sv`), `--x-initial-edge` con il clock
  che parte da 1 (`tb_rcE.sv`), l'ordine degli eventi di uscite registro, filo e sotto-modulo (`ev.v`): stesse righe.
- Il motore: un chip con somma, sottrazione, moltiplicazione larga (33, 65, 100, 128 bit), confronti con segno, shift
  aritmetici, pezzi con indice (`ops/ops.v`, 3000 cicli a caso, anche con `--F 2`), uno con memoria 16x40 e due `case`
  (`ops/mm.v`, 4000 cicli), shift con un ammontare a 128 bit con i bit alti accesi (`sh.v`), `x`/`z` nelle costanti con
  `--x-assign 0` (`xa.v`): stesse righe.
- Macro con argomenti di serie, stringhe con `//`, tab nel corpo (`ma.v`), `$printtimescale(dut)` con `timescale` e
  con `timeunit` dentro il modulo (`ts1.v`, `ts2.sv`): stesse righe.
- `genera.py` si ferma con un messaggio su: valore di serie su una porta d'ingresso (`dv.sv`), divisione e resto
  (`dz.v`), `negedge` (`ng.v`), `posedge` e `negedge` insieme (`mx.v`), `iff` (`cl.v`), ogni `$display`, `$finish`,
  `$stop`, `assert`, `assume`, `cover` nel chip (`sys/a1`-`a9`, `b1`), porte array impacchettati e struct (`p2`-`p5`),
  nomi di porta con escape (`ep.v`), una sezione `` `verilator_config `` (`vc.v`), un'uscita scritta con `=` (`bq.v`).

## `fuzz_env.py`: prova quello che dice?

Sì, per l'ambiente di compilazione, che è quello che dice di provare. Chip e guscio si costruiscono con gli stessi file,
nella stessa cartella e con le stesse opzioni; si tolgono solo le righe di Verilator (`-`) e quelle del guscio
(`guscio `); un caso è "same" solo se tutte le righe sono uguali. Sui miei 60 casi nuovi: 0 sbagliati. Due cose che non
prova e che vanno dette se si cita "0 sbagliati": (1) il banco non usa mai `bind`, parametri del chip né opzioni `-W`,
quindi non poteva trovare R1 e R2; (2) "stop_run" vale per ogni corsa del guscio che esce con errore e ha una riga che
comincia con `guscio fz: `, e la riga `guscio fz: N Vcycle` della chiusura c'è sempre: con il banco di oggi, che non ha
`$fatal` suoi, non cambia niente, ma con un banco che si controlla da solo un errore del banco conterebbe come fermata
del guscio (dal codice, non provato).

## Conteggio

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | R1 (`bind` su un segnale interno) |
| MEDIO | 1 | R2 (parametro del chip con `-Wno-PINNOTFOUND`) |
| BASSO | 0 | |

Esito: **NON PULITO** (1 ALTO provato).

# G1-G2, giro 26: revisore esterno (un'altra istanza di Claude, senza skill gstack)

**PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (tutti provati, sotto).

Cosa ho guardato: `lab/rtl-fpga/g1-g2/` al commit 1fb84deb (uguale a HEAD 4ac7a5f4 per questa cartella: `git diff
--stat 1fb84deb HEAD -- lab/rtl-fpga/g1-g2/` vuoto): `RISULTATI.md`, `genera.py`, `programma.py`,
`confronto_casuale.py`, `prova_vecchio.sh`, `guscio_comune.cpp`, `rifai_g12.sh`. Prove mie in
`/home/claude/agw/rev-g26-est/` (chip in `c/`, banchi in `b/`, `corri.sh` = copia di `/home/claude/agw/dc/corri2.sh`
con `R` cambiato e `-j 2`). Verilator 5.054. Le cartelle `obj-*` sono cancellate; per rifare una prova:
`cd /home/claude/agw/rev-g26-est && [VLX=...] ./corri.sh NOME TOP CHIP BANCO`.

## Confermati (provati, vanno come dice RISULTATI.md)

- Porte `int` e `byte` (signed senza intervallo): il guscio le dichiara `signed [31:0]` e `signed [7:0]`; con
  `dut.q < 0` e una copia in un `longint` le righe del chip e del guscio sono uguali (`c/intero.sv`, "q -2 b -2 neg 1
  l -2" ...).
- Calcoli: un chip con 16 uscite (somma, prodotto con e senza segno, confronti, somme e differenze a 100 bit,
  spostamenti con quantità fino a 70 bit, `>>>`, riduzioni, concatenazioni, prodotto 64x64 su 128 bit, mux, `+:` con
  indice variabile) con 3000 cicli di ingressi a caso: traccia del chip e del guscio uguale byte per byte (`c/ops.sv`,
  `b/tb_ops.sv`, `cmp`). Spostamenti con quantità di 40 e 70 bit con i bit alti accesi: uguali (`c/sposta.v`).
- Memoria 16x32 con scrittura a byte e due letture: 2000 cicli a caso, traccia uguale (`c/ram.sv`).
- Un chip "comune" di due file (package con enum e `localparam`, header con guardia e `define`, `timescale 1ns/1ps`,
  `default_nettype none`/`wire`, `unique case` con `default`, reset `rst_ni`, uscita di tipo enum): stesse righe
  ("20000 st 0 q 00 ... 70000 st 1 q 20") con il chip e con il guscio (`c/comune/`, `b/tb_cm.sv`), con il package
  compilato insieme al guscio.
- Si fermano con un messaggio (non danno valori diversi): `negedge` (`c/neg.v`, "clock generato"), `q <= #2 ...`
  (`c/ritardo.v`), `assign #2` (`c/ritardo2.v`, "llhd.delay"), divisione e resto (`c/divi.v`, "divu ... L6"),
  ROM riempita con un `for` in un `initial` (`c/rom.v`, Q4) e con `$readmemh` (`c/romh.v`), valore di serie su una
  porta di ingresso (`c/difetto.sv`), un'uscita che segue con `always @*`, `always_comb`, `assign` o la porta di un
  sotto-modulo un registro scritto con `=` al fronte (`c/blc.v`, `c/blf.sv`, `c/bla.v`, `c/blsub.v`, tutti Q5).
- Ingressi non usati (`c/inutile.sv`), il clock usato anche come dato (`c/clkdato.v`), un fronte al tempo 0
  (`initial begin clk = 1; ...`, `b/tb_uno.sv`) e un banco che cambia gli ingressi con `=` al fronte
  (`b/tb_corsa.sv`): righe uguali.
- Macro su più righe, con commento `/* */`, con argomenti di serie, `` `" `` e `` `` ``: righe uguali, anche nel banco
  dopo (`c/stili.v`, "q 43 ciao 03"; `c/multi.v`, "q 41 s 07").
- Il guscio si costruisce anche senza `-Wno-fatal -Wno-lint -Wno-style` (`verilator --binary` semplice): righe uguali.
- File con a capo `\r\n`: Python li legge già come `\n`, e `genera.py` si ferma sul parametro di macro come con `\n`
  (`c/crlf_param.v`).

## Rilievi

### R1, MEDIO: un commento `// ... \` dentro una macro su più righe nasconde un `ifdef` sul parametro (chip q 42, guscio q 41)

`genera.py` r. 546 legge i file dopo `_senza_commenti` (r. 460): il commento `// ... \` diventa spazi, e con lui la
barra in fondo. Per Verilator invece la barra dentro il commento continua la macro (provato: con `` `define A 1 //
nota \ `` la riga dopo è dentro la macro, `/tmp/rv26d.v`, `ifdef B` dà `B_NON`). Così il ciclo di r. 587 chiude la
macro una riga prima, e le righe dopo si leggono come direttive vere: un `` `ifdef nome `` sul parametro della macro
diventa la macro controllata "nome" invece della fermata del giro 24.

Chip (`c/commento_param2.v`):
```
`define OPZ(nome, si, no) \
  // vale si se la macro nome e' definita, no altrimenti \
  `ifdef nome si `else no `endif
module ma(...); ... q <= d + `OPZ(VELOCE, 8'd2, 8'd1); endmodule
`undef OPZ
```
Prova: `./corri.sh cpar2 ma c/commento_param2.v b/tb_ma.sv` → `genera.py` uscita 0, resoconto "macro controllate dal
chip con `ifdef ...: nome"; `VLX=+define+VELOCE NOGEN=1 SUF=v ./corri.sh cpar2 ma c/commento_param2.v b/tb_ma.sv` →
**chip `tb_ma: q 42`, guscio `tb_ma: q 41`**, il guscio si costruisce senza messaggi. La stessa macro senza la riga di
commento ferma `genera.py` ("un `ifdef sul parametro nome della macro OPZ", `c/lf_param.v`). Senza l'`undef` finale
`genera.py` si ferma per caso più tardi (R5). È lo stesso tipo dei MEDI dei giri 21-25, e smentisce la frase di
RISULTATI.md r. 354 ("ogni forma che il codice non legge con sicurezza ... ferma `genera.py`"): qui la forma è letta
male e non ferma.

### R2, MEDIO: RISULTATI.md dice "rifatto da zero" per le prove dei giri 23-25, ma al commit non c'è la corsa

RISULTATI.md r. 33: "dal giro 24 anche ... `ifdef VERILATOR_TIMING. Tutto rifatto da zero da `rifai_g12.sh` (sezione
"Rifatto da zero")"; r. 660 (giro 25): "la corsa di questo giro è sotto, 'Rifatto da zero'". Prova: la sezione
"Rifatto da zero" (r. 662 in poi) ha come ultima la corsa del giro 22 (`g22r1`, 15:05-15:44 UTC), e
`risultati/risultato-rifai.txt` è delle 15:45 (`ls -la`, contenuto: 244 s, 233 s, ... 668 s come `g22r1`). Il commit
1fb84deb è delle 19:37. Le corse dopo: `/home/claude/agw/g24r1/risultato.txt` "vecchio: uscita 1, atteso passa, come
atteso: no" (`serie_header: chip uscita 1`, poi `esito: 1`); `/home/claude/agw/g25r1/vecchio.log` vuoto (corsa
fermata a `vecchio`); `g26r1` è partita alle 19:38, dopo il commit, ed è ancora a `nomi-rotto`. Quindi al commit le
prove aggiunte nei giri 24 e 25 in `prova_vecchio.sh` (`eredita`, `undefineall*`, `guardia_provata`,
`include_mancante`, `macro_incollata`...) non hanno nessuna corsa di `rifai_g12.sh` finita bene, e il testo dice il
contrario. È lo stesso BASSO del giro 25 ("rifatto da zero scritto prima della corsa"), che la correzione dice chiuso
ma non lo è; voto MEDIO perché la regola del progetto vuole lo stato delle prove letto dal file dei risultati, e qui
il file è di tre giri prima. Non dico che quelle prove falliscano: lo dirà `g26r1`.

### R3, BASSO: un `` `endif `` (o `` `define ``) dentro una stringa cambia la lettura delle macro (chip q 42, guscio q 41)

`_senza_commenti` lascia le stringhe (r. 457-461) e `DIRETTIVA.search` (r. 553) trova le direttive anche dentro una
stringa; Verilator no (provato: `"`endif"` resta testo). Chip `c/stringa.v`:
```
`ifdef MS_FPGA
  localparam string NOTA = "solo FPGA, vedi `endif";
`define MS_PASSO
`endif
`ifdef MS_PASSO  q <= d + 2  `else  q <= d + 1  `endif
```
Il `` `endif `` della stringa porta `fondo` a 0, quindi `MS_PASSO` è presa per "fissata" (r. 583) e non si controlla
(resoconto: controllata solo `MS_FPGA`). `VLX=+define+MS_PASSO NOGEN=1 SUF=v ./corri.sh str ma c/stringa.v
b/tb_ma.sv` → **chip `q 42`, guscio `q 41`**, nessun messaggio. Voto BASSO: una stringa con una direttiva dentro è
una forma molto rara.

### R4, BASSO: `endmodule module TOP` sulla stessa riga, con un `` `unconnected_drive pull1 `` dopo (chip q 40, guscio q 41)

`PEZZO_TEMPO` (r. 446-448) vede l'inizio di un modulo solo a inizio riga, dopo `;` o dopo `*)`; dopo `endmodule` sulla
stessa riga no. Allora il modulo in cima non è mai "visto", e in testa al guscio va l'ultimo `unconnected_drive` del
file (r. 803), che nel chip vale solo per i moduli dopo (e nasce anche un `fnx_eredita_riga` che non serve). Chip
`c/riga.v`: `module riga_sub(...); ... endmodule module riga(input clk, input [7:0] d, input e, ...)` e in fondo
`` `unconnected_drive pull1 `` + un modulo; il banco `b/tb_riga.sv` lascia `e` scollegato. `./corri.sh riga riga
c/riga.v b/tb_riga.sv` → `genera.py` uscita 0, **chip `tb_riga: q 40`, guscio `tb_riga: q 41`**; il guscio ha
`` `unconnected_drive pull1 `` in testa (riga 4). Le sonde del tempo non lo vedono perché misurano solo il tempo.
Voto BASSO come i casi `unconnected_drive` dei giri 15 e 24 (forma rara).

### R5, BASSO: un chip normale con un commento `// ... \` in una macro su più righe ferma `genera.py` con un errore oscuro

Stessa radice di R1, dall'altra parte: `--dump-defines` di Verilator stampa la riga del commento vuota e senza la
barra, e il `` `define `` ripetuto in fondo al guscio non si compila. Chip `c/comm.v` (`` `define PIU_UNO(a) \ ``
/ `// aggiunge uno \` / `((a) + 8'd1)`), che con il chip vero dà `tb_cm2: q 41`: `genera.py` esce con 1, "Verilator
--cc (sonde del tempo, banco dopo) si è fermato: ... /tmp/fnx_guscio_.../guscio_cm2.sv:41:3: syntax error, unexpected
'('". Non dà valori diversi, ma è un chip comune che si ferma per sbaglio, con un messaggio che parla di un file
temporaneo e non della macro.

## Aperti (non contati)

- Un banco che usa i tipi del package del chip (`cm_pkg::st_t`) non si costruisce con il solo guscio ("Package/class
  ... not found"); con il package compilato prima del guscio va (`c/comune/`). È una fermata, ma RISULTATI.md non dice
  che il package va dato al banco.
- Verilator cerca un `include` anche con `.v` e `.sv` in coda e in `obj_dir` (messaggio "Looked in:" di
  `/tmp/rv26inc`); `trova` in `genera.py` no, quindi `` `include "defs" `` con `defs.v` ferma `genera.py` ("non
  trovato"): fermata prudente, non provata oltre.
- Il confronto a ingressi a caso resta una prova e non una dimostrazione (scritto in RISULTATI.md): non l'ho contato.
- L'esito della corsa `g26r1` (R2) non c'era alla fine di questa revisione.

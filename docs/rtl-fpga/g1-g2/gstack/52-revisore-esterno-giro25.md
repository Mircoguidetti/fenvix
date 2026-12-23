# G1-G2, giro 25: revisore esterno (23/12/2026)

**Esito: PULITO** (zero CRITICO e zero ALTO provati). Conteggi: 0 CRITICO, 0 ALTO, 3 MEDIO, 0 BASSO.

Chi: un'altra istanza di Claude, senza skill gstack, con solo i file e la domanda. Cosa ho letto:
`lab/rtl-fpga/g1-g2/` al commit 0f1a5cb3 (`RISULTATI.md`, `genera.py`, `programma.py`, `confronto_casuale.py`,
`prova_vecchio.sh`) e il sorgente di Verilator 5.054 in `/home/claude/strumenti/src-verilator/src`. Prove in
`/home/claude/agw/rev-g25-est/` (`c/` chip e banchi, `corri.sh` = `/home/claude/agw/dc/corri2.sh` con la mia cartella
e `-j 2`; cartelle `obj-*` cancellate alla fine). Nessun file del repository cambiato, tranne questo.

Domanda: il guscio dà gli stessi valori del chip nel banco (o si ferma con un messaggio) in ogni caso che `genera.py`
accetta? `RISULTATI.md` dice il vero?

Risposta breve: no, non in ogni caso. Ho trovato tre forme che `genera.py` accetta in cui il guscio dà un valore
diverso dal chip senza fermarsi. Sono tutte nel controllo statico delle macro che il chip prova con `ifdef`
(`macro_controllate`). Le stesse forme erano state votate MEDIO nei giri 21-24. La misura con le sonde (tempo e macro
alla fine) ha retto a tutte le mie prove.

## Rilievi (provati)

### R1. MEDIO: nel ramo "NonSeguito" spariscono le protezioni dei giri 21 e 24

`genera.py` r. 617-626. Quando un `include` non si trova da qui, `macro_controllate` passa al ramo prudente. Per
esempio con un `include` di un file del fornitore che manca, in un ramo che non si prende. In quel ramo prudente:
(a) non c'è la fermata dei giri 24 sull'`ifdef` sul parametro di una macro: quel controllo sta solo in `leggi`,
r. 585-593, e il ramo prudente aggiunge il nome del parametro alle macro controllate; (b) la lista `legami` è vuota,
quindi manca la protezione del giro 21 (header già letto dal banco, poi una macro tolta). `RISULTATI.md` r. 343-346
dice "`genera.py` si ferma" senza condizioni, e r. 396 non dice che queste due protezioni si perdono.

Prova (a): `c/mpar_fb.v` = `chip/macro_parametro.v` più tre righe in testa, `` `ifdef FPGA_XILINX `` /
`` `include "xilinx_defs.vh" `` / `` `endif `` (il file non esiste). Banco `c/tb_mpar.sv` (d = 40, 3 fronti).
```
genera mparfb: uscita 0      (resoconto: "macro controllate ...: FPGA_XILINX, nome")
senza define:          rtl q 41, gus q 41
+define+VELOCE:        rtl q 42, gus q 41   (il guscio si costruisce e gira, nessun messaggio)
```
Prova (b): `c/mhf/` = `chip/macro_header/` con le stesse tre righe in testa a `macro_header.v`. Prima viene
compilato `banco/prima_macro_header_tolta.sv`, cioè lo stesso caso che `prova_vecchio.sh` dice fermato dal giro 21.
```
genera mhf: uscita 0  ("macro degli header controllate se il banco ha già letto l'header: nessuna")
banco dopo:                        rtl "5 cicli, q 51", gus "5 cicli, q 51"
prima_macro_header_tolta prima:    rtl "5 cicli, q 52", gus "5 cicli, q 51"  (nessun FNX_GUSCIO_FERMO)
```

### R2. MEDIO: un `ifdef` su un nome incollato con il parametro di una macro non ferma

`genera.py` r. 583-595 e `CONTROLLO`/`NOME_MACRO` r. 454-455. Nel corpo di una macro come
`` `define OPZ(n, si, no) `ifdef USA_``n si `else no `endif ``, l'espressione regolare legge come nome solo `USA_`
(si ferma al primo `` ` ``). `USA_` non è un parametro, quindi la fermata del giro 24 non scatta, e viene controllata
`USA_` invece di `USA_VELOCE`. Verilator incolla il nome: `verilator -E -P +define+USA_VELOCE c/mpaste.v` dà
`q <= d + 8'd2`, e senza il define dà `8'd1`.

Prova: `c/mpaste.v` (modulo `ma`, `q <= d + `OPZ(VELOCE, 8'd2, 8'd1)`), banco `c/tb_mpar.sv`.
```
genera mpaste: uscita 0      (resoconto: "macro controllate ...: USA_")
senza define:            rtl q 41, gus q 41
+define+USA_VELOCE:      rtl q 42, gus q 41   (nessun messaggio)
```
Il ramo normale passa di qui, senza bisogno di un include mancante.

### R3. MEDIO: la guardia di un header provata fuori dall'header

`genera.py` r. 479-501 e r. 614: una guardia (b) è tolta dalle macro controllate se non è mai usata come `` `X ``.
Ma se il chip la prova con `ifdef` in un altro file, il suo stato cambia il chip. Basta che il banco abbia già letto
lo stesso header, che è proprio il caso che `RISULTATI.md` (r. 328-334, giro 19) dice supportato.

Prova: `c/gu/inc/gu_cfg.vh` (`` `ifndef GU_CFG_VH `` / `` `define GU_CFG_VH `` / `` `define GU_BASE 8'h40 `` /
`` `endif ``) e `c/gu/gu.v`, che fa `` `ifdef GU_CFG_VH `define GU_PASSO 8'd2 `else `define GU_PASSO 8'd1 `endif ``,
poi `` `include "gu_cfg.vh" `` e `q <= d + `GU_PASSO`. `genera.py` con `-I c/gu/inc`, banco con `-I` uguale. Il
file compilato prima, `c/gu/prima_gu.sv`, include soltanto lo stesso header.
```
genera gu: uscita 0   ("macro controllate ...: nessuna; macro degli header ...: nessuna")
banco dopo (nessun file prima):   rtl q 41, gus q 41
prima_gu.sv prima:                rtl q 42, gus q 41   (nessun messaggio)
```
Una variante che invece regge: un header con la guardia e un ramo `` `else `` (`c/ge/`) ferma il guscio con
`FNX_GUSCIO_FERMO_la_guardia_GE_CFG_VH_e_definita_ma_la_macro_GE_SECONDA_non_e_definita` (il chip dà q 42).

Perché MEDIO e non ALTO, per tutti e tre: il valore è sbagliato senza messaggio, ma servono forme poco comuni (`ifdef`
nel corpo di una macro con parametri o con un nome incollato; la guardia di un header provata altrove). Ai giri 21 e
24 la stessa famiglia è stata votata BASSO e MEDIO. Una strada per chiudere la famiglia, come per il tempo: misurare
invece di leggere. Per ogni macro che il chip nomina in qualunque punto, e per ogni guardia, si rifà il testo unico con
`-D` (e con l'header già letto prima) e si confronta l'sha256 del testo. Oppure ci si ferma su ogni `ifdef` dentro il
corpo di un `define` e su ogni guardia provata fuori dal suo header.

## Confermati (provati, reggono)

- Misura dello stato del tempo con le sonde. Banco compilato prima senza `timescale`, con un sotto-modulo del chip a
  1us/1ns prima della cima a 1ns/1ps (`c/tsord.v`). Nel sorgente di Verilator (`V3LinkLevel.cpp`, `timescaling`) un
  modulo senza unità prende l'unità del primo modulo con un'unità, in qualunque punto. Con il chip il banco fa 0 fronti
  in 20 ns. `genera.py` si ferma: "stato del tempo diverso fra chip e guscio con le sonde (... timeunit(-6) ...
  timeunit(-9))". Fermata, non valori diversi.
- `resetall` in testa e in fondo (lo stile di verilog-axi, `c/fore.v`), con quattro banchi: dopo con 1ns/1ns, dopo
  senza `timescale`, prima senza, prima con. Chip e guscio danno le stesse righe: 25 fronti `q 59`; 20 `q 54`; 20 `q 54`;
  20 `q 54` a 50000. Nel lexer di Verilator `resetall` chiama `timeInit()` (`verilog.l` r. 1170-1175), e le sonde lo
  vedono.
- Il convertitore ferma prima con un messaggio: un valore di serie su una porta di ingresso
  (`input logic [7:0] d = 8'h05`), `input tri1`, `q <= #3 d`, `assign #3`, `negedge`, due clock in due blocchi, un
  ingresso scollegato dentro il chip, `$readmemh`, `initial for`, due `initial` sulla stessa uscita, `**`. La
  divisione la ferma il compilatore del motore ("divu ... non supportati in v1").
- Operatori (`c/ops.v`, 400 cicli, porte fino a 171 bit: `>>>`, `<<`, `>>` variabili, `*` con e senza segno, `*` largo
  100x71, `^` di riduzione, ripetizione, `$countones`, `<` con segno su 100 bit): chip e guscio hanno righe uguali (il
  diff mostra solo la riga "guscio ops: 399 Vcycle" mescolata).
- Porte `integer`, `byte`, `shortint`, `int` collegate a fili più larghi, e `dut.q < 0` (`c/pint.sv`): il guscio le
  scrive `signed` con la larghezza giusta, righe uguali (`q ffffffffa1 r ffac s fffee4 t fffffffc1d`).
- Il clock usato anche come dato (`c/ckd.v`): righe uguali.
- Un `#(.INC(2))`, un `#(2)` e un `defparam` sull'istanza del guscio: Verilator non costruisce il banco
  (`%Error-PINNOTFOUND`), anche con `-Wno-fatal`. Così il testo "un `#(...)` nell'istanza non si costruisce" è vero.
- Un banco che cambia un ingresso con `=` nello stesso fronte (`always @(posedge clk) d = ...` e
  `@(posedge clk); d = ...`), anche con logica combinatoria nel chip prima del registro (`c/parc.v`): chip e guscio
  danno le stesse righe in Verilator (`d 90 q 91` e `d 90 q 92`).
- `undef` di una macro della riga di comando: Verilator la toglie (`verilator -E +define+X`, poi `` `undef X ``,
  `` `ifdef X `` dà il ramo `else`). Un `define` del chip invece perde contro `+define+` (`Y=9`): è il limite già scritto.

## Aperti (non provati come errore)

- Verilator cerca gli `include` anche nella cartella `-Mdir`, prima della cartella di lavoro (`V3Options.cpp` r. 1686 e
  2403, `m_incDirFallbacks`). Con `--relative-includes` li cerca nella cartella del file che include (r. 667), non in
  quella dei file del chip come fa `genera.py`. Due header con lo stesso nome lì darebbero il limite già scritto ("il
  guscio è il chip fatto con gli header che ha letto `genera.py`"). Non l'ho provato con un banco.
- L'`unconnected_drive` in testa al guscio dipende da `visto` (`PEZZO_TEMPO`), che non vede `module TOP` scritto sulla
  stessa riga dopo `endmodule`. Il tempo lo coprono le sonde, l'`unconnected_drive` no. Non ho costruito un banco che
  mostri valori diversi: la forma è rara.

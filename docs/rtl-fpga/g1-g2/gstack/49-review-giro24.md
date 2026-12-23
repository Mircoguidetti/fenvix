# G1-G2, giro 24: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: NON PULITO.** Rilievi provati: CRITICO 0, ALTO 1, MEDIO 1, BASSO 1.

Bersaglio: `git diff c1ad3fd4 fe96b0c3 -- lab/rtl-fpga/g1-g2`. È il cambio di metodo: lo stato del tempo e le macro
alla fine si misurano con le sonde di Verilator (`SONDE`, `PROVE_TEMPO`, `_stato_tempo`, `controlla_stato`). Poi
`_cartelle` (cartella di lavoro), `begin_keywords` in `testo_unico`, `_guardia_del_file` (solo senza valore), 8 chip di
prova nuovi in `prova_vecchio.sh` e i testi in `RISULTATI.md`. Nel checkout c'è `bdd344a5` (un merge sopra
`fe96b0c3`): `git diff --stat fe96b0c3 HEAD -- lab/rtl-fpga/g1-g2` è vuoto. Ho cambiato solo questo rapporto nel
repository. Le prove sono in `/home/claude/agw/rev-g24-gstack/`: chip in `c/`, banchi in `b/`, e `corri.sh`, copiato
da `/home/claude/agw/dc/corri2.sh` con `-j 2`. La versione `c1ad3fd4` è estratta con `git archive` in `old/`. Verilator
5.054. Le cartelle `obj-*` sono cancellate alla fine.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):**
  - i chip di prova nuovi con i loro banchi;
  - PicoRV32: `.fnxm` sha256 `924658ef9f28...`, sonde "uguali in 6 prove", 141 s;
  - le forme R1 e R2 del giro 23, anche con il banco compilato prima del chip;
  - `chip/macro_header/` e `chip/serie_header/` con i comandi di `prova_vecchio.sh`;
  - la regola dell'unità e della precisione in Verilator 5.054, letta nel sorgente (`V3LinkLevel.cpp` r. 93-155,
    `V3ParseImp.cpp` r. 187-215);
  - un controesempio che passa le 6 sonde e dà valori diversi (R1).
- **NON verificato:**
  - `rifai_g12.sh` e `prova_vecchio.sh` interi non li ho rifatti: `rifai_g12.sh` sta già girando in
    `/home/claude/agw/g24r1`, e `prova_vecchio.sh` usa `-j $(nproc)`. Ho rifatto i loro comandi uno per uno.
  - Non ho provato simulatori diversi da Verilator.

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → `review` con `full review --all-specialists`. Il preambolo del router segnalava
  un aggiornamento di gstack e la domanda sulla telemetria. Non li ho seguiti: il compito vieta di aggiornare e di
  chiedere.
- La skill `review` è partita **"forked"**: un suo sotto-agente mi ha restituito solo un elenco JSON con 2 rilievi
  "important", e non vedo quali sezioni o quali specialisti ha fatto girare. Ho rifatto io i due rilievi con Verilator
  e reggono tutti e due (sotto R2 e R3). Poi ho fatto da me le prove della domanda.
- Revisore esterno: non è compito di questo passo, lo lancia chi mi ha chiamato.

## Rilievi

| # | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| R1 | **ALTO** | `genera.py` r. 600 (`SONDE['prima_scala']`) e r. 611 (`PROVE_TEMPO`) | La sonda "timescale prima" usa `10ns/10ps`. Non vede un chip che unisce la precisione di un `timescale` scritto prima di lui, se quella precisione è più fine di 10ps. Le 6 sonde passano. Con un file `timescale 1ns/1ps` compilato prima: chip 4049 fronti e `q d2`, guscio 4065 fronti e `q e2`. Nessun avviso |
| R2 | MEDIO | `genera.py` r. 467 (`_guardia_del_file`), `RISULTATI.md` r. 328-330, `prova_vecchio.sh` r. 427 e 438 | Un header condiviso con la guardia `define X 1` (`chip/macro_header/cfg_mh.vh`) non è più preso per una guardia. Quando il banco include l'header, il guscio non si costruisce più (`FNX_GUSCIO_FERMO_la_macro_CFG_MH_VH...`). `RISULTATI.md` dice ancora "5 cicli, q 51" con il guscio e cita il vecchio messaggio `la_guardia_CFG_MH_VH...`. I due controlli di `prova_vecchio.sh` falliscono |
| R3 | BASSO | `prova_vecchio.sh` r. 307-311 | `coppia serie_header` e `serie_header_def` costruiscono il chip vero senza `-I .../chip/serie_header`. Verilator non trova `passo.vh` ("Cannot find include file"), quindi `rc_serie_header_rtl` ≠ 0 e lo script esce con `esito: 1`. Con la `-I` i numeri di `RISULTATI.md` reggono |

### R1 (ALTO): la sonda "timescale prima" è troppo grossa

**Cosa fa Verilator** (letto nel sorgente e misurato):

- A ogni `module` unisce la precisione dell'ultimo `` `timescale `` in vigore (`verilog.y` r. 1097: `timeLastPrec`).
- Un modulo del chip che si apre prima del primo `` `timescale `` del chip unisce quello lasciato dal file prima,
  anche se ha `timeunit`/`timeprecision` dentro: l'unione avviene alla parola `module`, prima del `timeprecision`.
- Il guscio non fa lo stesso. In testa ha il `` `timescale `` del chip (`prima`), quindi il suo modulo non vede mai
  quello di prima.

**Perché le sonde non lo vedono.** La sonda `prima_scala` vale 10ps. Se il chip ha già una precisione sua uguale o
più fine (10ps, 1ps), chip e guscio danno lo stesso valore nella sonda. Un banco vero con `timescale 1ns/1ps` (la forma
più comune) prima del chip dà invece valori diversi.

**Il chip** (due file, nell'ordine), in `c/s1/`:

`ca.sv`, stile SystemVerilog, senza `` `timescale ``:
```
module ca(input [7:0] a, output [7:0] b);
  timeunit 1ns;
  timeprecision 10ps;
  assign b = a + 8'd1;
endmodule
```
`cs.v`, il modulo in cima:
```
`timescale 1ns/10ps
module cs(input clk, input [7:0] d, output reg [7:0] q);
  timeunit 1ns; timeprecision 10ps;
  wire [7:0] e; ca u(.a(d), .b(e));
  initial q = 0; always @(posedge clk) q <= e;
endmodule
```

**Il file compilato prima**, `defs.vh`: `` `timescale 1ns/1ps `` e un `define`, senza moduli.

**Il banco** `b/tb_s0.sv`: `` `timescale 1ns/1ns ``, `always #1.2345 clk = ~clk`, conta i fronti in 10000 ns.

```
$ ./corri.sh s1 cs "c/s1/ca.sv c/s1/cs.v" b/tb_s0.sv
genera s1: uscita 0 ... stato del tempo e macro alla fine ...: uguali in 6 prove (...)
rtl: 0 tb_s0: fronti 4065 q e2
gus: 0 guscio cs: 4065 Vcycle tb_s0: fronti 4065 q e2
$ NOGEN=1 SUF=-pre PRIMA=c/s1/defs.vh ./corri.sh s1 cs "c/s1/ca.sv c/s1/cs.v" b/tb_s0.sv
rtl: 0 tb_s0: fronti 4049 q d2
gus: 0 guscio cs: 4065 Vcycle tb_s0: fronti 4065 q e2
$ grep -h '%Warning\|%Error' costr-s1-*-pre.log      # nessuna riga
```

Lo stesso succede con un solo file (`c/s0.v`, chip a 1ps, file prima `` `timescale 1ns/100fs ``): chip 4050 fronti e
`q d3`, guscio 4049 e `q d2`. Anche lì `genera.py` esce con 0 e non c'è nessun avviso.

**Da quando c'è.** La versione `c1ad3fd4` fa lo stesso guscio (stesse righe, `old/`): l'errore c'era già prima. Rientra
però proprio nella classe che il cambio di metodo dice di misurare: la sonda "un `timescale prima senza moduli" esiste
per questo caso. `RISULTATI.md` r. 350-361 dà le 6 sonde come copertura dello stato lasciato dai file prima.

**Come si sistema (provato sul solo caso `s1`).** Con `prima_scala` a `` `timescale 1s/1fs `` (la precisione più fine,
in una copia di `genera.py` in `old/lab/rtl-fpga/g1-g2m/`), `genera.py` si ferma su `s1`:

```
stato del tempo diverso fra chip e guscio con le sonde (timescale prima): chip "... timeprecision(-15) ...",
guscio "... timeprecision(-11) ..."
```

Non ho rifatto con quella copia gli altri chip di prova.

### R2 (MEDIO): la guardia con un valore ferma il guscio con un header condiviso

Il rilievo della skill, rifatto da me:

```
$ VLX="-I$MH" PRIMA=$Q/banco/tb_macro_header.sv ./corri.sh mh mh $MH/macro_header.v ""
genera mh: uscita 0 ...
rtl: 0 tb_mh: 5 cicli, q 51
gus: 1  FNX_GUSCIO_FERMO_la_macro_CFG_MH_VH_e_definita_nel_banco_ma_il_guscio_e_fatto_senza
$ grep -o 'macro controllate[^;]*;[^;]*' gen-mh/guscio_mh.txt
... il banco le cambia: CFG_MH_VH, MH_VELOCE; macro degli header controllate se il banco ha già letto l'header: nessuna
$ old/.../genera.py --top mh --verilog $MH/macro_header.v -o gen-mhold        # c1ad3fd4
... il banco le cambia: nessuna; macro degli header controllate se il banco ha già letto l'header: MH_VELOCE (CFG_MH_VH)
```

Con il file prima che toglie `MH_VELOCE` (`prima_macro_header_tolta.sv`), il chip dà `q 52` e il guscio si ferma. Il
messaggio però è diventato `la_macro_CFG_MH_VH...` al posto di `la_guardia_CFG_MH_VH_e_definita_ma_la_macro_MH_VELOCE`,
che è quello che `prova_vecchio.sh` r. 438 cerca.

**Conseguenze:**

- `prova_vecchio.sh` r. 427 e 438 falliscono, quindi `esito=1`.
- `RISULTATI.md` r. 328-330 non dice più il vero. La r. 31 ("Tutto rifatto da zero da `rifai_g12.sh`") non vale per
  questa versione: l'ultima corsa scritta è quella del giro 22.
- Fra i cambiamenti, `RISULTATI.md` r. 436-437 scrive solo "X fra le macro controllate". Non dice che un banco che
  include l'header ferma sempre il guscio.

**Perché MEDIO e non ALTO.** È una fermata con un messaggio, non un valore sbagliato. Ma una forma che prima andava
(provata dal giro 19), e che è comune (`define X_VH 1`), ora si ferma.

**Come si sistema (non provato).** Tenere X come guardia anche con un valore quando X non è mai usata come `` `X `` nei
file del chip. Controllare solo un valore usato davvero, come `PASSO` in `chip/serie_header/`.

### R3 (BASSO): `serie_header` senza `-I` in `prova_vecchio.sh`

```
$ cd lab/rtl-fpga/g1-g2 && verilator ... --binary ... chip/serie_header/vs.v banco/tb_serie_header.sv
%Error: chip/serie_header/vs.v:4:10: Cannot find include file: 'passo.vh'          (uscita 1)
```

`genera.py` passa lo stesso, perché trova `passo.vh` nella cartella del file del chip (il ripiego di `_cartelle`).

Con `-I .../chip/serie_header` i numeri ci sono:
- senza define: chip `q 41`, guscio `q 41`;
- con `+define+PASSO=8'h05`: chip `q 45`, guscio fermato con `FNX_GUSCIO_FERMO_la_macro_PASSO_e_definita...`.

Quindi è un errore dello script, non di G1. Lo script però esce con 1 (r. 464 e 466).

**Come si sistema:** dare `-I$QUI/chip/serie_header` a tutte e due le `coppia` e alla costruzione del guscio con
`$DEFINE_SH`.

## Confermati (provati, reggono)

| Prova | Risultato |
| --- | --- |
| `chip/precisione_dentro.sv` + `tb_precisione_dentro.sv`, banco dopo e prima | chip e guscio `21 fronti, q 3d` |
| `chip/tempo_coda.v` + `tb_precisione.sv`, banco dopo e prima (R1 del giro 23) | chip e guscio `25 fronti, q 49` |
| `chip/tempo_defs/` + `tb_precisione.sv` (R1 del giro 23) | chip e guscio `25 fronti, q 49` |
| `chip/tempo_resetall.v` + `tb_precisione.sv`, banco dopo e **banco prima** (R2 del giro 23; il caso "banco prima" era aperto) | chip e guscio `21 fronti, q 3d` |
| `chip/parole.v` + `tb_parole.sv` (R3 del giro 23) | chip e guscio `q 42`; `.fnxm` `f9141421902b`, come in `RISULTATI.md` |
| `chip/cartella_lavoro/`, `genera.py` chiamato da lì (R2 esterno del giro 23) | il testo unico ha `8'h05` (legge `./cfg.vh`); il resoconto elenca `chip/cartella_lavoro/cfg.vh` |
| `chip/separati/` senza `-I` | si ferma ancora con "Cannot find include file: 'ic_cfg.vh'" |
| `chip/serie_header/` con la `-I` (R3 esterno del giro 23) | sopra, in R3: regge |
| Commenti di `chip/precisione.v` e `attributo_include` (R4 e R5 del giro 23) | corretti |
| PicoRV32 (`--senza mem_la_*`) | uscita 0, sonde uguali in 6 prove, `.fnxm` `924658ef9f28...`, come in `RISULTATI.md` |
| Primo modulo del chip con un'altra unità (`c/sub1.v`: sotto-modulo `1us/1ns` prima della cima `1ns/1ns`; in Verilator l'unità della simulazione è quella del primo modulo con un'unità, `V3LinkLevel.cpp` r. 110-121) | le sonde la vedono (`timeunit(-6)` contro `timeunit(-9)`) e `genera.py` si ferma |
| `timeunit` fuori dal modulo e poi `` `timescale `` (`c/tu2.sv`, guscio con le due righe in ordine inverso), banco prima senza `timescale` e banco dopo | chip e guscio uguali (`40` e `50` fronti) |
| `` `timescale `` scritto sulla stessa riga dopo `endmodule` (`c/sl.v`, `c/sl2.v`), banco prima e dopo | chip e guscio uguali |
| `` `define `` senza `ifdef` cambiato da `+define+` (`c/dv.v`: chip `q 45`, guscio `q 41`, con l'avviso `DEFOVERRIDE`) | già scritto fra i limiti in `RISULTATI.md` r. 54-56 (revisori del giro 19, aperto): non è un rilievo nuovo |

## Note senza voto

- Il commento di `trova` in `macro_controllate` (`genera.py` r. 505-506) dice "non quella del file né quella di
  lavoro". Ora `_cartelle` le dà tutte e due: con due header diversi con lo stesso nome si va nel ramo che controlla
  tutte le macro, quindi niente valori diversi, ma il commento è vecchio.
- La sonda delle macro (`--dump-defines`) confronta solo lo stato finale quando prima non c'è niente. Lo stato che dipende da
  quello che il banco definisce prima resta affidato alle regole di `macro_controllate` (forme (a) e (b)).
  `RISULTATI.md` r. 360-361 lo scrive così ("le macro che restano alla fine"), quindi il testo è giusto. Il messaggio di
  commit ("stato ... delle macro misurato") dice di più.

## Aperti

- R1: correggere la sonda e rifare tutti i chip di prova con le sonde nuove. Poi cercare con lo stesso schema altre
  dimensioni dello stato di prima che le sonde campionano in un punto solo (per esempio l'unità di prima con una sonda
  libera prima del chip).
- R2 e R3: correggere, poi rifare `prova_vecchio.sh` e `rifai_g12.sh`. Prevedo che la corsa in `/home/claude/agw/g24r1`
  si fermi al passo `vecchio`: l'ho dedotto dai comandi che ho rifatto, non l'ho visto.

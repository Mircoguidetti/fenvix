# Revisore esterno, giro 23 (G1-G2, commit c1ad3fd4)

Revisore esterno indipendente (un'altra istanza di Claude, senza skill gstack). Ho ricevuto solo i file e la domanda.
Domanda: il guscio generato dà gli stessi valori del chip nel banco, o si ferma con un messaggio chiaro, in ogni caso
che `genera.py` accetta? `RISULTATI.md` dice il vero? Guardata in particolare la preparazione del testo del chip.

## Esito: NON PULITO

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 |
| MEDIO | 2 |
| BASSO | 0 |

Prove in `/home/claude/agw/rev-g23-est/` (`corri.sh` è `/home/claude/agw/dc/corri2.sh` con `-j 2` e le uscite in
`out/`; Verilator 5.054, `--binary -Wno-fatal -Wno-lint -Wno-style --x-initial 0 --x-assign 0`, chip prima del banco).
Le cartelle obj-* sono cancellate; nessun file del repository cambiato tranne questo.

## Rilievi

### R1 — ALTO: un `timescale` fine senza un modulo dopo fa un guscio con una precisione che il chip non ha

`genera.py` r. 656-661 (`direttive_da_verilog`): dopo ogni `timescale` ripetuto con una precisione più fine della cima
mette il modulo vuoto `fnx_precisione_TOP_N`, **anche quando nel testo del chip dopo quel `timescale` non c'è nessun
modulo**. Nel chip quella riga non dà la precisione a nessun modulo. Nel guscio la dà al modulo vuoto, e in Verilator
la precisione più fine vale per tutto, anche per i ritardi del banco.

Controesempio con i numeri (`t6/tg.v`, banco `banco/tb_precisione.sv` con il nome cambiato: `timescale 1ns/1ns` e
`#2.4`):

```
`timescale 1ns/1ns
module tg(input clk, input [7:0] d, output reg [7:0] q); ... q <= d + 8'd1; endmodule
`timescale 1ns/1ps
`ifdef SINTESI
module tg_pad(...); ... endmodule
`endif
```

- chip: `tb_prec: a 100ns 25 fronti, q 49`
- guscio: `tb_prec: a 100ns 21 fronti, q 3d`

`genera.py` esce con 0 e il confronto a caso dà 8000 cicli uguali. Nessun avviso: niente in `out/costr-tg-*.log`,
e niente nemmeno con `verilator --lint-only --timing` e gli avvisi di serie. Lo stesso con un `timescale 1ns/1ps`
come ultima riga del file (`t5/tf.v`): chip 25 fronti e `q 49`, guscio 21 fronti e `q 3d`.

È una forma comune: un modulo solo per la sintesi dentro un `ifdef`, con il suo `timescale` fuori. La correzione della
revisione da capo (la precisione dei sotto-moduli) crea questo caso. `RISULTATI.md` r. 341-342 ("dopo ogni
`timescale` ripetuto ... il guscio mette un modulo vuoto") lo descrive come giusto. Controllato che non è questo il
problema: un modulo senza `timescale` non porta una precisione sua (`t3`: 38 fronti); un `package` dopo il `timescale`
sì, e lì chip e guscio sono uguali (`t12`: 21 e 21); un `timeprecision` dentro la cima non cambia l'esito (`t4`: 21 e
21).

### R2 — MEDIO: `genera.py` cerca gli `include` anche nella cartella del file del chip, Verilator no

`genera.py` r. 81-85 (`_cartelle`): a ogni `verilator -E` aggiunge `-I` per le cartelle dei file del chip.
Verilator 5.054 non lo fa: cerca nelle `-I`, poi nella cartella di lavoro, poi nella `-Mdir`. Prova (`t1`):
`verilator -E -P z/top.v a/altro.v` dà `Cannot find include file: 'cfg.vh'` e scrive "Looked in: cfg.vh ...
obj_dir/cfg.vh", cioè non guarda in `z/`. Con `-Iz` e un `cfg.vh` anche nella cartella di lavoro vince `z/`: quindi
prima le `-I`, poi la cartella di lavoro.

Controesempio (`t2`), con la stessa cartella di lavoro, nessuna `-I` né a `genera.py` né al banco (come chiede
`RISULTATI.md`: "gli stessi `-I` del banco"). `rtl/top.v` include `cfg.vh`; `rtl/cfg.vh` ha `PASSO 8'h01`; `./cfg.vh`
ha `PASSO 8'h05`.

- chip: `tb_ord2: q 45` (Verilator legge `./cfg.vh`)
- guscio: `tb_ord2: q 41` (`genera.py` legge `rtl/cfg.vh`)

Nessun avviso, nemmeno con gli avvisi di serie. Il resoconto scrive "file del chip letti da Verilator: ...
rtl/cfg.vh", ma il Verilator del banco legge un altro file. Poi il guscio ripete `define PASSO 8'h01` dopo il modulo,
quindi anche il banco vede un valore diverso.

`RISULTATI.md` r. 391-399 dice che `genera.py` va chiamato "con gli stessi `-I` del banco, come Verilator stesso": non
è vero, perché la ricerca non è quella di Verilator. Voto MEDIO e non ALTO perché serve un header con lo stesso nome
nella cartella di lavoro, e il resoconto elenca i file letti.

### R3 — MEDIO: il valore di serie raccolto in un header intero passa per la guardia (b) e non si controlla

`genera.py` r. 445-463 (`_guardia_del_file`) prende per guardia di un header ogni file della forma
`ifndef X / define X ... / altro / endif`, anche quando `X` è un valore di serie e non una guardia. Così `X` esce dal
controllo delle macro.

Controesempio (`t10`): `passo.vh` =

```
`ifndef PASSO
`define PASSO 8'h01
`define BASE 8'h00
`endif
```

`vs.v` include `passo.vh` e fa `q <= d + PASSO`; il banco usa `+define+PASSO=8'h05`.

- chip: `tb_vs: q 45`
- guscio: `tb_vs: q 41`

Il guscio si costruisce: il resoconto dice "macro controllate dal chip: nessuna", e non c'è nessun
`FNX_GUSCIO_FERMO`. Lo stesso con un file compilato prima che fa `define PASSO 8'h05` (chip `q 45`, guscio `q 41`).

C'è un avviso: Verilator dà `DEFOVERRIDE` (con `+define+`) o `REDEFMACRO` (con il file prima) sulla riga
`define PASSO 8'h01` che il guscio ripete. Con gli avvisi di serie (senza `-Wno-fatal`) la costruzione si ferma
("Exiting due to 1 warning(s)"). Con `-Wno-fatal`, come in `corri2.sh` e `rifai_g12.sh`, resta un avviso solo, e i
valori sono diversi. Per questo MEDIO e non ALTO.

`RISULTATI.md` r. 318-322 dice che dal giro 20 il valore di serie si controlla ("si controllano tutte"): questa forma no.

## Confermati (provati, reggono)

- `chip/precisione_due/` con `banco/tb_precisione_due.sv`: "40 fronti, q 76" con il chip e con il guscio.
- `chip/separati/` con `-I .../include`: "q 43" con tutti e due.
- `chip/ordine/`: "q 42" con tutti e due.
- Macro con argomenti, argomenti di serie, stringhe con `//`, righe che continuano con `\`, macro vuote: il banco dopo
  il guscio dà la stessa riga del chip (`t8`: `q 49 add 3 lunga 9 msg x // y ... <ab>` con tutti e due).
- `undef` del chip contro `+define+` del banco: vince l'`undef` in tutti e due, `q 41` e `q 41` (`t9`).
- Parametri cambiati dal banco (`#(.STEP(5))`, `#(5)`, `defparam`): il guscio non si costruisce (`PINNOTFOUND`), quindi
  niente valori diversi (`t7`). Il chip dà `q 45`.
- Un modulo del chip senza `timescale` non porta una precisione sua (`t3`); un `package` dopo un `timescale` sì, e chip
  e guscio sono uguali (`t12`).

## Aperti (non sono errori provati)

- Un chip con `ifdef VERILATOR_TIMING`: `genera.py` fa `-E` senza `--timing`, e il banco con `--binary` ha la macro.
  Il guscio non si costruisce, con un messaggio chiaro (`FNX_GUSCIO_FERMO_la_macro_VERILATOR_TIMING_e_definita_nel_banco...`,
  `t11`). È una fermata e non un valore sbagliato, ma con `--binary` o `--timing` un chip così non si può mai usare.
- Se i file del chip vanno a `genera.py` in un ordine e al banco in un altro, le macro fra i file possono cambiare
  ramo. Non l'ho provato. Se succede, è un errore di chi lo usa, e `RISULTATI.md` non lo dice.
- I simulatori diversi da Verilator (precedenza fra `+define+` e `define`, precisione globale): non provati.

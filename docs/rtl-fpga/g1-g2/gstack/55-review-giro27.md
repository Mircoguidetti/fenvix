# G1-G2, giro 27: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: NON PULITO** (1 ALTO provato). Rilievi provati: CRITICO 0, ALTO 1, MEDIO 3, BASSO 2.

Il cambio di metodo del giro 26 (misurare le macro del banco con il preprocessore di Verilator) regge sui 10 chip di
prova nuovi e su tutti i casi del giro 26 che ho rifatto. L'ALTO è una **regressione** di questo diff: la regola nuova
di `_espanse` toglie anche un `` `ifndef X `include "h" `endif `` dove X **non** è la guardia di h. Con la versione di
prima (`1fb84deb`) il guscio si fermava; ora dà `q 41` dove il chip dà `q 42`, senza avvisi.

Bersaglio: `git diff 1fb84deb 9ff1648a -- lab/rtl-fpga/g1-g2` (le correzioni del giro 26). Nel checkout c'è
`de02a19d`, un merge sopra `9ff1648a`. Ho cambiato solo questo rapporto nel repository.

Le prove sono in `/home/claude/agw/rev-g27-gstack/`:
- `c/r1/` … `c/r6/`: un chip (con i suoi header in `inc/` e il file prima, quando serve) per ogni rilievo;
  `c/tb_ca.sv` e `c/tb_pa.sv` sono copie di `banco/tb_macro_name.sv` e `banco/tb_undefineall_pa.sv`,
  `c/prima_u.sv` è una copia di `banco/prima_undefineall.sv`;
- `corri.sh`: copia di `/home/claude/agw/dc/corri2.sh` con `R` cambiata e `-j 2`;
- `vecchio/` e `corri_v.sh`: `git archive 1fb84deb lab/rtl-fpga docs/rtl-fpga/contratti`, per vedere come andava la
  versione di prima;
- `sonda.py`: chiama da sola la lettura a mano (`macro_controllate`) e la misura (`_measured_macros`,
  `_measured_undefs`) e stampa cosa trova ognuna; `sonda_undef.py`: la misura degli `undef` su PicoRV32.

Verilator 5.054. Le cartelle `obj-*` sono cancellate. Non ho toccato `/home/claude/agw/g27r1` (`rifai_g12.sh`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):**
  - i 6 rilievi che la skill ha dato: ognuno rifatto con un chip, un banco e Verilator, con la versione nuova e con
    `1fb84deb` (tabella sotto). 5 reggono, 1 regge solo in una forma diversa da quella scritta dalla skill (R1);
  - perché succede: con `sonda.py` ho visto, per ogni chip, quali nomi trova la lettura a mano e quali la misura;
  - 3 chip nuovi del giro 26 con i loro banchi (`guard_around_include` senza niente, con `+define+X_PASSO=8'd5` e con
    il file prima; `macro_name_from_macro` senza e con `+define+VELOCE`; `undef_in_macro` senza e con il file prima):
    tutti come dice `prova_vecchio.sh`;
  - quali nomi Verilator 5.054 rifiuta in un `` `define `` (29 nomi provati, cartella `bi/`): `error`, `inline`,
    `protect`, `verilog` e altri danno "Attempting to define built-in directive"; `coverage_block_off` dà solo un
    avviso;
  - PicoRV32: con tutti i suoi 890 nomi definiti prima (MISURATO), il preprocessore si ferma sul nome `verilog`
    (commento di `picorv32.v` r. 53), quindi `_measured_undefs` prende la strada di riserva anche su PicoRV32.
- **NON verificato:**
  - `prova_vecchio.sh` e `rifai_g12.sh` interi non li ho rifatti. `/home/claude/agw/g27r1.out`, quando l'ho letto,
    aveva 6 passi "come atteso: si" (nomi, nomi-rotto, largo, largo-piu, segno, x); gli altri non erano finiti.
  - Non ho fatto girare PicoRV32 intero con `genera.py` (lo fa `rifai_g12.sh`).
  - `__FILE__` dentro una macro (R5): non l'ho provato, ho provato solo `__LINE__`.
  - Non ho provato simulatori diversi da Verilator.

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → `review` con `full review --all-specialists`. Il preambolo segnalava un
  aggiornamento di gstack (1.113.1.0 → 1.113.3.0) e la domanda sulla telemetria: non li ho seguiti, il compito non
  chiede di aggiornare e non posso chiedere a Mirko (deciso da Claude, da rivedere).
- La skill `review` è partita **"forked"**, come nei giri 23 e 26: ha dato solo un elenco JSON con 6 rilievi
  "important", senza dire quali specialisti ha fatto girare. Le sue "failure_scenario" sono ragionamenti; ho rifatto
  io ogni rilievo con Verilator.
- Il revisore esterno non tocca a questo passo: lo lancia chi mi ha chiamato.

| Rilievo della skill | Rifatto da me | Esito |
| --- | --- | --- |
| `_espanse` toglie `` `ifndef X `include "h" `endif `` senza guardare che X sia la guardia di h | `c/r5/`: chip `q 42`, guscio `q 41`; con `1fb84deb` guscio fermato | **regge**, R1 (ALTO) |
| Nomi che contano solo insieme (A e B), con un terzo che li blocca | la forma della skill (`` `ifdef \ `` a capo) **non** regge: il testo cambia negli spazi e la misura trova NA, NB, NC (`c/r1/n3.v`, guscio fermato). Regge con un `define` dentro il corpo (`c/r1/n3g.v`): chip `q 42`, guscio `q 41` | **regge in un'altra forma**, R2 (MEDIO) |
| Nome fatto con `` `` `` dentro un corpo senza parametri | `c/r4/pa.v`: chip `q 42`, guscio `q 41` | **regge**, R3 (MEDIO) |
| Guardia provata in una forma che le regex non vedono | `c/r6/`: chip `q 42`, guscio `q 41` | **regge**, R4 (MEDIO) |
| `__LINE__` in una macro: il guscio non compila mai | `c/r3/li.v` e `c/r3/af.v`: chip `q 41`, guscio fermato; con `1fb84deb` guscio `q 41` | **regge**, R5 (BASSO) |
| `_measured_undefs` riceve anche i nomi delle direttive: con `protect` in un commento prende la riserva | `c/r2/pa.v`: chip `5 cicli, q 44`, guscio `20 cicli, q 53`; senza la parola `protect` guscio `5 cicli, q 44` | **regge**, R6 (BASSO) |

## Rilievi

| # | Voto | Dove (`genera.py` a `9ff1648a`) | Cosa |
| --- | --- | --- | --- |
| R1 | ALTO | r. 481 (`_espanse`), r. 1043 (`candidates` senza le guardie) | Regressione. `` `ifndef A_VH `include "b.vh" `endif `` con A_VH guardia di **un altro** header (a.vh): con un file prima che include a.vh, chip `q 42`, guscio `q 41`, senza fermata. Con `1fb84deb` il guscio si fermava |
| R2 | MEDIO | r. 785-853 (`_measured_macros`) | Due nomi che cambiano il chip solo se definiti insieme (e un terzo che li blocca): la misura non li trova, la lettura a mano nemmeno. `+define+NA +define+NB`: chip `q 42`, guscio `q 41` |
| R3 | MEDIO | r. 768-782 (`_candidate_names`) | Un nome fatto incollando pezzi (`` `define SCELTA VEL``OCE ``) non è fra i candidati: non è scritto da nessuna parte. `+define+VELOCE`: chip `q 42`, guscio `q 41` |
| R4 | MEDIO | r. 1043 e r. 481-495 (`guardie` da `provate_piu`) | Una guardia provata fuori dal suo header in una forma che le regex non vedono (`` `ifdef \ `` a capo, dentro un `define`) resta "guardia vera" e non si misura. Con un file prima che include l'header: chip `q 42`, guscio `q 41` |
| R5 | BASSO | r. 856-893 (`_override_checks`) | Regressione. Una macro del chip con `` `__LINE__ `` nel corpo: il valore atteso si calcola alla riga 3 del file di prova, il guscio la espande a un'altra riga. Il guscio non compila mai, anche senza `+define+`. Chip `q 41`; con `1fb84deb` guscio `q 41` |
| R6 | BASSO | r. 913-925 (`_measured_undefs`), r. 1053 | `_measured_undefs` riceve anche i nomi che Verilator non lascia definire (`protect`, `verilog`, `error`, `inline`...): con uno di questi scritto in un commento la misura si ferma e si passa alla riserva, che legge gli `undef` solo nei file del chip, non negli header. Con un `undef` dentro una macro di un header: chip `5 cicli`, guscio `20 cicli` |

### R1 (ALTO): la regola nuova di `_espanse` toglie anche il test della guardia di un altro header

La riga nuova (r. 479-482) toglie ogni blocco `` `ifndef X `` / `` `include "h" `` / `` `endif `` prima di contare i
test con `CONTROLLO`, senza guardare se X è la guardia di h. Il commento dice "is the same guard", ma il codice non lo
controlla. Se X è la guardia di **un altro** header, il suo test fuori dall'header non si conta più in `provate_piu`;
X diventa "guardia vera", va in `guardie` ed esce anche dai candidati della misura (r. 1043).

Prova, `c/r5/`:
```
// inc/a.vh                       // inc/b.vh                      // x5.v (il chip)
`ifndef A_VH                      `ifndef B_VH                     `ifndef A_VH
`define A_VH                      `define B_VH                     `include "b.vh"
`define A_UNO 8'd0                `define STEP 8'd1                `endif
`endif                            `endif                           `include "a.vh"
                                                                   `ifndef STEP
// before.sv (file del banco prima del chip)                        `define STEP 8'd2
`include "a.vh"                                                    `endif
module prima5; endmodule                                           ... q <= d + `STEP + `A_UNO;
```
È la forma "config di serie, se il banco non ha già caricato la sua": niente backslash, niente macro dentro macro.

| Comando (`corri.sh r5 ca c/r5/x5.v c/tb_ca.sv -I c/r5/inc`) | Chip | Guscio |
| --- | --- | --- |
| versione nuova, senza file prima | `q 41` | `q 41` |
| versione nuova, con `PRIMA=c/r5/before.sv` | `q 42` | `q 41`, compila e gira |
| `1fb84deb` (`corri_v.sh`), con `PRIMA=c/r5/before.sv` | `q 42` | non compila: `FNX_GUSCIO_FERMO_la_macro_A_VH_e_definita_nel_banco_ma_il_guscio_e_fatto_senza` |

`sonda.py c/r5/x5.v -I.../inc`: lettura a mano `nomi ['STEP']`, `guardie {'B_VH', 'A_VH'}`; misura `before []`. A_VH
non è controllata da nessuno dei due, e i legami di a.vh (A_UNO) non bastano: il banco ha lo stesso A_UNO del chip.

Voto ALTO: il guscio dà un valore diverso dal chip senza fermarsi, con una forma Verilog comune, e il diff ha tolto
una fermata che c'era. Si corregge togliendo il blocco solo quando `_guardia_del_file` dell'header che `trova(h)` dà è
proprio X (come scrive la skill).

### R2 (MEDIO): nomi che contano solo insieme

`_measured_macros` trova un nome se, da solo, cambia il testo del chip, oppure se togliendolo da "tutti definiti" il
testo cambia. Un nome che conta solo insieme a un altro, quando un terzo nome lo blocca con tutti definiti, non lo
trova nessuno dei due passi.

La forma scritta dalla skill (`` `ifdef \ `` a capo dentro un `define`, `c/r1/n3.v`) **non** dà il buco: ogni ramo
lascia spazi e a capo diversi nel testo di `verilator -E -P`, quindi ogni nome cambia il testo da solo. MISURATO:
`sonda.py` trova `NA, NB, NC`; con `+define+NA +define+NB` chip `q 42`, guscio fermato
(`FNX_GUSCIO_FERMO_la_macro_NA_...`).

Il buco c'è quando i rami non lasciano testo, cioè quando fanno solo `` `define ``. Prova, `c/r1/n3g.v`:
```
`define XA NA
`define XB NB
`define XC NC
`define CFG `ifdef `XA `ifdef `XB `ifndef `XC `define STEP 8'd2 \
`endif `endif `endif
`CFG
`ifndef STEP
`define STEP 8'd1
`endif
... q <= d + `STEP;
```
`md5sum` del testo di `verilator -E -P`: uguale senza niente, con NA, con NB e con NA+NB+NC; diverso solo con NA+NB.
`sonda.py`: lettura a mano `nomi ['STEP']`; misura `before ['NC', 'STEP']`. Con `+define+NA +define+NB`: chip `q 42`,
guscio `q 41`, senza fermata. Con `1fb84deb` è lo stesso (chip `q 42`, guscio `q 41`): non è una regressione, è un
buco che la misura nuova non chiude.

Voto MEDIO, come le forme di `ifdef` dentro un `define` del giro 26: valore diverso senza fermata, ma la forma è rara
(un `define` dentro il corpo di una macro, con nomi dati da altre macro).

### R3 (MEDIO): un nome fatto incollando non è fra i candidati

`_candidate_names` prende solo i nomi scritti nei file. In un corpo senza parametri, `` `define SCELTA VEL``OCE `` fa
il nome VELOCE, che non è scritto da nessuna parte. Prova, `c/r4/pa.v`:
```
`define SCELTA VEL``OCE
`define OPZ `ifdef `SCELTA 8'd2 `else 8'd1 `endif
```
Verilator lo legge: con `+define+VELOCE` il testo dà `8'd2`, senza `8'd1`. Con `+define+VELOCE`: chip `q 42`, guscio
`q 41`, senza fermata. Con `1fb84deb` è lo stesso. La lettura a mano si ferma su `` `` `` solo subito dopo un
`` `ifdef `` nome (`chip/macro_incollata.v`), non qui. Voto MEDIO, per lo stesso motivo di R2.

### R4 (MEDIO): una guardia provata in una forma che le regex non vedono non si misura

Una guardia esce dalla misura (r. 1043) se `provate_piu` non vede un altro test di quel nome. `provate_piu` è fatto
con le stesse regex (`CONTROLLO`) che il giro 26 ha mostrato non affidabili. Prova, `c/r6/`:
```
// inc/cfg.vh: `ifndef CFG_VH / `define CFG_VH / `define CFG_UNO 8'd0 / `endif
`define OPZ `ifdef \
  CFG_VH 8'd2 `else 8'd1 `endif
module ca(...);
  localparam [7:0] P = `OPZ;
`include "cfg.vh"
  ... q <= d + P + `CFG_UNO;
```
Con un file prima che include `cfg.vh` (`c/r6/before.sv`): chip `q 42`, guscio `q 41`, senza fermata. Senza file
prima tutti e due `q 41`. `sonda.py`: `guardie {'CFG_VH'}`, misura `before []`. Con `1fb84deb` è lo stesso (chip
`q 42`, guscio `q 41`). Voto MEDIO, come R2 del giro 26 (stessa famiglia: guardia provata fuori dall'header).

### R5 (BASSO): `__LINE__` in una macro ferma sempre il guscio

`_override_checks` calcola il testo atteso della macro in un file di prova, alla riga 3. Il guscio la espande dentro
il suo modulo, a un'altra riga. Con `` `__LINE__ `` nel corpo i due testi sono sempre diversi.

| Chip | Chip | Guscio (versione nuova) | Guscio (`1fb84deb`) |
| --- | --- | --- | --- |
| `c/r3/li.v`: `` `define HERE `__LINE__ `` e `q <= d + 8'd1 + (`HERE - `HERE)` | `q 41` | non compila: `FNX_GUSCIO_FERMO_macro_HERE_overridden_by_a_command_line_define` (il guscio aspetta `"3"`) | `q 41` |
| `c/r3/af.v`: `` `define ADD1(x) ((x) + 8'd1 + 8'd0 * `__LINE__) `` | `q 41` | non compila: `FNX_GUSCIO_FERMO_macro_ADD1_...` (aspetta `"((FNX_ARG0) + 8'd1 + 8'd0 * 3)"`) | `q 41` |

Senza nessun `+define+`. È un chip normale fermato per sbaglio, quindi è dalla parte sicura. Voto BASSO, come la
regressione del giro 26 (R3, fermata senza motivo): l'uso più comune di `__LINE__`, i messaggi di `$display`/`$error`,
non passa comunque dal convertitore (MISURATO: `c/r3/af.v` con un `$display` dà "operazione sconosciuta llhd.prb").
Si corregge mettendo in `fallback` le macro con `__LINE__` o `__FILE__` nel corpo.

### R6 (BASSO): con un nome di direttiva nei file, la misura degli `undef` passa alla riserva

`_measured_macros` mette da parte i nomi che Verilator non lascia definire (`builtin`), ma solo per sé. A
`_measured_undefs` arrivano tutti i `candidates` (r. 1053). Se uno di quei nomi è scritto da qualche parte, anche in
un commento, `measure(candidates)` si ferma sempre e si passa alla riserva, che cerca gli `undef` scritti solo nei file
del chip (r. 917-918), non negli header.

I nomi che Verilator 5.054 rifiuta sono parole comuni: `error`, `inline`, `protect`, `verilog` e altri (MISURATO,
`bi/`). PicoRV32 ne ha uno (`verilog`, commento r. 53): `sonda_undef.py` mostra che con i suoi 890 nomi definiti il
preprocessore si ferma. Quindi la misura nuova degli `undef` non vale su PicoRV32.

Prova, `c/r2/`: `inc/drop.vh` con `` `define DROP `undef TB_LUNGO ``, chip `pa.v` con `// protect this path`,
`` `include "drop.vh" `` e `` `DROP `` in fondo; banco `tb_pa.sv` con il file prima `prima_u.sv` (`` `define TB_LUNGO ``).

| Chip | Chip | Guscio |
| --- | --- | --- |
| `c/r2/pa.v` (con `protect` nel commento) | `5 cicli, q 44` | `20 cicli, q 53`, senza fermata (nel guscio manca `` `undef TB_LUNGO `` dopo il modulo) |
| `c/r2/pa_ctl.v` (stesso chip, commento senza `protect`) | `5 cicli, q 44` | `5 cicli, q 44` |
| `c/r2/pa.v` con `1fb84deb` | `5 cicli, q 44` | `20 cicli, q 53` |

Voto BASSO, come il caso di partenza del giro 26 (R4, `undef` dentro una macro): serve un `undef` dentro una macro di
un header, usata in fondo al chip, su una macro che il banco ha definito prima. Ma `RISULTATI.md` r. 369-371 dice che
il caso è chiuso, e non lo è appena nei file c'è una di quelle parole. Si corregge passando a `_measured_undefs` solo
i nomi `usable` e facendo cercare alla riserva gli `undef` in tutti i file che Verilator legge.

## Confermati (provati, reggono)

| Prova | Risultato |
| --- | --- |
| `chip/guard_around_include/` con `-I inc` | senza niente chip e guscio `q 41`; con `banco/before_guard_around_include.sv` chip e guscio `q 41`; con `+define+X_PASSO=8'd5` chip `q 45`, guscio fermato con `FNX_GUSCIO_FERMO_macro_X_PASSO_overridden_by_a_command_line_define` |
| `chip/macro_name_from_macro.v` + `banco/tb_macro_name.sv` | senza niente chip e guscio `q 41`; con `+define+VELOCE` chip `q 42`, guscio fermato con `FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita_...` |
| `chip/undef_in_macro.v` + `banco/tb_undefineall_pa.sv` | senza niente e con `prima_undefineall.sv`: chip e guscio `5 cicli, q 44` |
| La forma della skill per R2 (`c/r1/n3.v`, `` `ifdef \ `` a capo, tre livelli) | la misura trova NA, NB, NC; con `+define+NA +define+NB` chip `q 42`, guscio fermato |
| `` `ifdef `XA `` fuori da un `define` (`c/r1/n3f.v`) | `genera.py` si ferma: "un `ifdef con un nome che non si legge da qui (`ifdef `XA): forma non provata" |
| Guardia definita con `+define+` (`c/r8/`, header `cfg8.vh` con guardia, `` `ifndef STEP8 `` di serie nel chip) | senza niente chip e guscio `q 41`; con `+define+CFG8_VH` chip `q 42`, guscio fermato con `FNX_GUSCIO_FERMO_la_guardia_CFG...` |
| Header letto solo in un ramo, con il nome scelto da lì (`c/r7/`) | `HH_A` controllata dalla lettura a mano: con `+define+HH_A +define+HH_B` chip `q 42`, guscio fermato |
| Nomi che Verilator non lascia definire (`bi/`, 29 nomi) | tutti danno "Attempting to define built-in directive", tranne `coverage_block_off` (solo avviso `DEFOVERRIDE`): il filtro `builtin` di `_measured_macros` li prende tutti |

## Aperti

- R2, R3 e R4 sono la stessa famiglia dei giri 21-26 (forme che sfuggono), ma ora da un'altra parte: la misura è
  buona sui nomi singoli, mentre i buchi stanno nella scelta dei nomi da misurare (nomi incollati, guardie scelte con
  le regex) e nei nomi che contano solo insieme. Per R3 e R4 una strada è prendere i candidati anche dal testo dopo
  `verilator -E` e misurare anche le guardie insieme alle macro del loro header. Per R2 servirebbe misurare più
  combinazioni. Non l'ho provato e non so quanto costa in tempo su PicoRV32 (oggi 2m52s, RIPORTATO da
  `RISULTATI.md`).
- `rifai_g12.sh` in `g27r1` non era finito: 6 passi "come atteso", gli altri da leggere.

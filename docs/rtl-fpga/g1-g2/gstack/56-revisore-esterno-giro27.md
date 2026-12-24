# G1-G2, giro 27: revisore esterno (istanza di Claude indipendente)

Domanda: il guscio fatto da `lab/rtl-fpga/g1-g2/genera.py`, compilato in Verilator 5.054 al posto del chip in un banco
(anche con `+define+`, `-I`, file compilati prima o dopo il chip), dà sempre le uscite del chip, oppure si ferma
(`genera.py` esce con errore, o il guscio non compila con `FNX_GUSCIO_FERMO_...`)? Quello che `RISULTATI.md` ne dice è
vero? Codice letto al commit `9ff1648a` (ramo `claude/agenti`), modifiche `git diff 1fb84deb 9ff1648a`.

**Esito: PULITO** (0 CRITICO, 0 ALTO, 4 MEDIO, 4 BASSO, tutti provati). I MEDI sono tutti dello stesso tipo dei giri
20-26: chip e guscio danno valori diversi senza fermarsi. Il controllo delle macro del banco ha ancora dei buchi.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054, `corri.sh` copiato da `/home/claude/agw/dc/corri2.sh` con `R` cambiato e
  `-j 2`, tutto in `/home/claude/agw/rev-g27-est/`):**
  - 8 casi nuovi, scritti da me, in cui chip e guscio danno valori diversi senza fermarsi, o in cui un chip normale viene
    fermato (sotto, uno per rilievo);
  - i casi di `RISULTATI.md` che ho rifatto danno quello che `RISULTATI.md` dice:
    - `chip/guard_around_include/`: con il file prima, chip `q 41` e guscio `q 41`; con `+define+X_PASSO=8'd5`, chip
      `q 45` e il guscio non si costruisce (`FNX_GUSCIO_FERMO_macro_X_PASSO_overridden_by_a_command_line_define`);
    - `chip/header_untaken_branch/`: senza define, chip `q 41` e guscio `q 41`; con `+define+HH_A +define+HH_B`, chip
      `q 42` e il guscio non si costruisce (`FNX_GUSCIO_FERMO_la_macro_HH_A_e_definita...`);
  - `chip/eredita/` dopo un file prima con `timeunit 1ns; timeprecision 1ps;` fuori dai moduli (al posto del
    `` `timescale `` di `prima_eredita.sv`): chip e guscio "4065 fronti, q e2" senza file prima e "4049 fronti, q d2" con
    il file prima. Nessuna differenza;
  - PicoRV32 (`genera.py --top picorv32 ... --senza mem_la_*`): uscita 0. Ci sono le 15 macro controllate di
    `RISULTATI.md`, più `FORMAL_KEEP, assert, debug` controllate contro un `+define+`. Lo `.fnxm` ha sha256 `924658ef...`
    come dice `RISULTATI.md`. Tempo 247 s (MISURATO, con `nice` e la macchina carica, load 3,4 su 4 CPU): non si
    confronta con i 2m52s DICHIARATI;
  - un `+define+` sulla riga di comando vince sul `` `define `` del chip (avviso `DEFOVERRIDE`, MISURATO), come dice
    `RISULTATI.md`;
  - `--dump-defines` di Verilator 5.054 con più file stampa un elenco di macro **dopo ogni file**, non uno solo alla fine
    (MISURATO, rilievo M1).
- **NON verificato:**
  - `prova_vecchio.sh` e `rifai_g12.sh` interi. Non li ho fatti girare: in `/home/claude/agw/g27r1` gira una prova lunga
    e non l'ho toccata;
  - un banco che dà i file in un altro ordine, `--timescale`/`--timescale-override` sulla riga di comando, `-U`;
  - altri simulatori;
  - i tempi di `genera.py` DICHIARATI (2m20s, 2m52s);
  - un `-I` del banco che trova un header diverso. Non l'ho provato perché è un limite già scritto in `RISULTATI.md`
    ("Opzione `-I`...", il guscio non lo può sapere).

## Rilievi

Ogni caso ha il chip in `c/` e il banco in `b/` dentro `/home/claude/agw/rev-g27-est/`. I log sono in `r/`
(`corsa-NOME-rtl*.log` per il chip, `corsa-NOME-gus*.log` per il guscio, `costr-...` per la costruzione). Tutti i valori
qui sotto sono MISURATI.

### M1 (MEDIO): chip di più file con un `undef` in un file dopo: il banco dopo il guscio vede la macro, quello dopo il chip no

Caso: `c/tolta/defs.v` (`` `define TB_N 5 ``) e `c/tolta/top.v` (usa `` `TB_N ``, poi `` `undef TB_N `` in fondo, come
si fa con le macro locali). Il banco `b/tb_coda.sv` viene compilato dopo e fa `` `ifdef TB_N `` N = `` `TB_N ``,
altrimenti 20. Nessun define e nessun file prima:

```
./corri.sh tolta pa "c/tolta/defs.v c/tolta/top.v" b/tb_coda.sv
genera tolta: uscita 0
rtl: 0 tb_pa: 20 cicli, q 57
gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 48
```

Chip "20 cicli, q 57", guscio "5 cicli, q 48", senza nessun avviso. Il guscio scrive `` `define TB_N 5 `` dopo il modulo
(riga 47 di `r/gen-tolta/guscio_pa.sv`) e nessun `` `undef ``.

Causa (MISURATA): con più file, `verilator -E -P --dump-defines a.v b.v` stampa un elenco dopo ogni file. Con
`c/f1.v` (`` `define A_UNO 1 ``) e `c/f2.v` (`` `undef A_UNO `` / `` `define B_DUE 2 ``) esce `A_UNO` alla riga 1 (primo
elenco) e `B_DUE` alla riga 22 (secondo elenco). `direttive_da_verilog` (`fine = pre('--dump-defines', *file_v)`) prende
l'unione di tutti gli elenchi come "macro alla fine". Per questo `TB_N` sta in `alla_fine` e il suo `` `undef ``
(misurato da `_measured_undefs`) si salta (`if n in alla_fine: continue`). Anche `controlla_stato` confronta come insiemi
l'unione del chip e l'elenco unico del guscio, quindi non vede la differenza.

`RISULTATI.md` r. 305 ("`--dump-defines` per le macro che restano alla fine dei file") e r. 406 ("devono essere uguali")
dicono un'altra cosa. Anche r. 423 ("`--dump-defines` non vede un `undefineall`, tiene le macro dei file prima") è
probabilmente lo stesso fatto, spiegato in un altro modo (non l'ho verificato).

Voto MEDIO e non ALTO: servono un chip di più file con `undef` e un banco dopo che prova quella macro (con il chip vero
il banco o non la usa, o le dà un valore di serie suo). Non serve nessun define del banco.

### M2 (MEDIO): macro ridefinita nel chip, con un `+define+` uguale all'ultimo valore: chip q 42, guscio q 41

Caso: `c/ridefinita.v`: `` `define PASSO 8'd1 ``, il modulo usa `` `PASSO ``, poi `` `undef PASSO `` /
`` `define PASSO 8'd2 `` dopo il modulo. Banco `b/tb_rd.sv` (3 fronti, d = 40).

```
./corri.sh ridef rd c/ridefinita.v b/tb_rd.sv                                   -> rtl q 41, gus q 41
VLX=+define+PASSO=8\'d2 NOGEN=1 SUF=def ./corri.sh ridef rd c/ridefinita.v b/tb_rd.sv
rtl: 0 tb_rd: q 42
gus: 0 guscio rd: 3 Vcycle tb_rd: q 41
```

`_override_checks` confronta la macro con il suo valore **alla fine** del chip (`8'd2`), non con quello che aveva dove il
chip la usa (`8'd1`). Il controllo nel guscio (`if (fnx_macro_0 != "8'd2")`) passa. `RISULTATI.md` (giro 26: "confronta
il testo della macro ... se è diverso non compila") qui non vale. Lo stesso succede con due file che ridefiniscono la
stessa macro locale, ma lì `genera.py` si ferma prima per M1 (vedi B1).

### M3 (MEDIO): nome dell'`ifdef` fatto con `` `` `` (incollato): chip q 42, guscio q 41

Caso: `c/incolla.v`: `` `define SCELTA VEL``OCE `` e `` `define OPZ `ifdef `SCELTA 8'd2 `else 8'd1 `endif ``, usato
come `q <= d + `OPZ`. Banco `b/tb_ca.sv`.

```
./corri.sh incolla ca c/incolla.v b/tb_ca.sv                                    -> rtl q 41, gus q 41
VLX=+define+VELOCE NOGEN=1 SUF=def ./corri.sh incolla ca c/incolla.v b/tb_ca.sv
rtl: 0 tb_ca: q 42
gus: 0 guscio ca: 3 Vcycle tb_ca: q 41
```

`_candidate_names` prova solo i nomi scritti nei file. `VELOCE` non è scritto da nessuna parte (ci sono `VEL` e `OCE`),
quindi non si misura mai. La lettura con le regole (`CONTROLLO.finditer` nel corpo di un `define`) salta `` `ifdef
`SCELTA `` senza fermarsi. Nel resoconto c'è solo `OPZ` fra le macro controllate contro un `+define+`. È lo stesso tipo
di `chip/macro_incollata.v` del giro 25, che era MEDIO, in una forma che oggi non ferma `genera.py`.

### M4 (MEDIO): una macro del banco cambia le macro che il chip lascia (non il suo testo): il banco dopo fa 20 cicli contro 5

Caso: `c/coda_macro.v`: `` `define SCELTA TB_LUNGO ``, `` `define TOGLI `ifdef `SCELTA `undef TB_N `endif ``,
`` `define TB_N 5 ``, il modulo `pa`, poi `` `TOGLI `` in fondo. File prima `b/prima_lungo.sv` (`` `define TB_LUNGO ``),
banco dopo `b/tb_coda.sv`.

```
./corri.sh coda pa c/coda_macro.v b/tb_coda.sv                                  -> rtl "5 cicli, q 44", gus "5 cicli, q 44"
PRIMA=b/prima_lungo.sv NOGEN=1 SUF=prima ./corri.sh coda pa c/coda_macro.v b/tb_coda.sv
rtl: 0 tb_pa: 20 cicli, q 53
gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 44
```

`_measured_macros` guarda solo se il **testo** del chip cambia. Qui cambia solo la macro che il chip lascia ai file dopo,
quindi `TB_LUNGO` non si misura. La regola scritta a mano non vede `` `ifdef `SCELTA `` dentro un `define`. Le forme che
il giro 26 ha trovato (nome da un'altra macro, `\` a capo) oggi le prende solo la misura del testo: per gli effetti sulle
macro lasciate ai file dopo restano aperte.

### B1 (BASSO): chip di due file che ridefiniscono una macro: `genera.py` si ferma (chip normale fermato)

Caso: `c/due/sub.v` (`` `define W 8'd1 ``, usato nel sotto-modulo) e `c/due/top.v` (`` `define W 8'd2 ``, usato nel
modulo in cima).

```
./corri.sh due wt "c/due/sub.v c/due/top.v" b/tb_wt.sv
genera due: uscita 1 genera.py: macro diverse alla fine del chip e del guscio (`define W 8'd1): il banco dopo vedrebbe macro diverse (forma non provata)
rtl: 0 tb_wt: q 43
```

La causa è la stessa di M1 (un elenco per file: nell'unione del chip c'è anche `W 8'd1`). È una fermata, non un valore
sbagliato, e il messaggio dà la colpa al banco dopo.

### B2 (BASSO): una macro del chip che usa `` `__LINE__ `` (o `` `__FILE__ ``) ferma sempre il guscio

Caso: `c/riga.v`: `` `define DOVE `__LINE__ `` e `localparam integer RIGA = `DOVE;`. Nessun define nel banco:

```
./corri.sh riga rg c/riga.v b/tb_rg.sv
genera riga: uscita 0
rtl: 0 tb_rg: q 41
gus: 1  FNX_GUSCIO_FERMO_macro_DOVE_overridden_by_a_command_line_define
```

Nel guscio c'è `if (fnx_macro_0 != "3")`, ma lì `` `__LINE__ `` vale la riga del guscio. Il guscio non compila mai, e il
messaggio parla di un `+define+` che non c'è. Le macro di asserzione e di messaggio con `__FILE__`/`__LINE__` sono una
forma comune; qui però vale solo se la macro finisce nel testo del chip che il convertitore accetta.

### B3 (BASSO): una macro di Verilator usata come valore e cambiata con `+define+`: chip q 42, guscio q 41

Caso: `c/cov.v`: `q <= d + `SV_COV_OK;` (macro di Verilator, vale 1).

```
VLX=+define+SV_COV_OK=2 NOGEN=1 SUF=def ./corri.sh cov cv c/cov.v b/tb_cv.sv
rtl: 0 tb_cv: q 42
gus: 0 guscio cv: 3 Vcycle tb_cv: q 41
```

La misura con `-D` la trova (il testo del chip cambia). Però `_override_checks` non trova il suo `` `define `` fra quelli del chip
(le macro di Verilator sono tolte), quindi la manda al controllo con `` `ifndef SV_COV_OK ``, che con un `+define+` passa.
È una forma molto rara.

### B4 (BASSO): `RISULTATI.md` dice "Tutto rifatto da zero" anche per i chip dei giri 23-26

In cima, r. 37: "dal giro 26 ... 10 chip di prova nuovi ... danno le righe del chip o fermano il guscio. Tutto rifatto
da zero da `rifai_g12.sh` (sezione "Rifatto da zero")". Ma l'ultima corsa scritta nella sezione "Rifatto da zero" è quella
"dopo le correzioni dei BASSI del giro 22" (`/home/claude/agw/g22r1`). `risultati/risultato-rifai.txt` non nomina
nessuno dei chip del giro 26 (`grep header_untaken_branch` non trova niente). È lo stesso MEDIO del giro 26; da quanto si
vede la corsa nuova gira ora in `g27r1`, e quando finisce va scritta.

## Cose provate che non hanno dato rilievi

- Un `unconnected_drive pull1` di un file prima, con un ingresso di un sotto-modulo lasciato scollegato
  (`c/sotto_scollegato.v`): il chip cambia (q 40 → 41), ma `genera.py` si ferma (il convertitore: "elementi senza
  assegnamento"). È una fermata, quindi va bene.
- `chip/eredita/` con `timeunit`/`timeprecision` in `$unit` in un file prima: uguali.
- `+define+` su una guardia con la macro dell'header sulla riga di comando: fermato (`guard_around_include_def`).

## Riassunto per voto

| Rilievo | Voto | Caso (in `/home/claude/agw/rev-g27-est/`) | Chip | Guscio |
|---|---|---|---|---|
| M1 | MEDIO | `c/tolta/` + `b/tb_coda.sv` | 20 cicli, q 57 | 5 cicli, q 48 |
| M2 | MEDIO | `c/ridefinita.v` + `+define+PASSO=8'd2` | q 42 | q 41 |
| M3 | MEDIO | `c/incolla.v` + `+define+VELOCE` | q 42 | q 41 |
| M4 | MEDIO | `c/coda_macro.v` + `b/prima_lungo.sv` prima | 20 cicli, q 53 | 5 cicli, q 44 |
| B1 | BASSO | `c/due/` | q 43 | `genera.py` uscita 1 |
| B2 | BASSO | `c/riga.v` | q 41 | non compila, `FNX_GUSCIO_FERMO_macro_DOVE_...` |
| B3 | BASSO | `c/cov.v` + `+define+SV_COV_OK=2` | q 42 | q 41 |
| B4 | BASSO | `RISULTATI.md` r. 37 contro la sezione "Rifatto da zero" | - | - |

CRITICO 0, ALTO 0, MEDIO 4, BASSO 4. **Esito: PULITO** (zero CRITICO e zero ALTO provati). I MEDI sono valori diversi
senza avvisi: vanno corretti o scritti fra i limiti, e la correzione va ridata a un revisore nuovo.

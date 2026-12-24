# Revisore esterno, giro 35 (G1-G2)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** ogni riga qui sotto viene da un caso costruito e fatto girare con `run_case.sh` (chip e
  guscio, stesso banco, stesse opzioni). File in `/tmp/rev35/ext/c`, uscite in `/tmp/rev35/ext/r-NOME.txt` (rev35) e
  `/tmp/rev35/ext/r34-NOME.txt` (0197ab0e, worktree `/home/claude/rev34`).
- **Provato, stesse righe del chip:** fronte del clock al tempo 0; driver, monitor e scoreboard a classi con clocking
  block, mailbox, `$urandom`; asserzioni in `bind` con `$past`, `$rose`, `cover` e `--coverage`; `force`/`release` su
  ingressi; interfaccia in `bind` con `virtual interface`; `program`; clock fatti dal banco (invertito, con gate, diviso,
  uscita di un DUT come clock di un altro); array di DUT; banco C++ (`--cc --exe`, con `c/cpp.sh`); opzioni `--public-flat-rw --trace -O0
  --x-assign unique`, `--x-initial-edge`, `-Wall`, `--threads 3 -fno-inline --timescale 1ps/1fs`, file `.vlt`; header con
  `timescale`, package con guardia, macro con argomenti, valori di serie, stringhe, `` `" ``; nomi di celle come le
  scrive Yosys; `genera.py` fermato con INT e TERM (nessun file e nessun processo rimasto).
- **Provato, il guscio si ferma con il suo nome:** macro su più righe cambiate dal banco (`hml__a`, `hml__b`,
  `mix__w`), package dell'header letto prima dal banco (`gpk__p`), nomi interni con escape (`nlb__n`), rete implicita.
- **`fuzz_scope.py`:** semi 9200:9203, `-j 1`: 4 chip, 512 riferimenti (298 fermati, 100 accettati da tutti e due, 114 non
  validi nemmeno con il chip) e 5 cambi di parametro (2 costruiti, 3 fermati); nessun WRONG, nessun WRONG_BUILD, nessun
  `stop_unnamed`. Un chip dà le stesse righe, tre e i due cambi costruiti le stesse righe in un altro ordine
  (`other_order`, limite scritto).
- **NON verificato:** UVM vero (solo classi in stile UVM), simulatori diversi da Verilator, PicoRV32, le prove già in
  corso (`prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh`, `fuzz_env.py`), i numeri scritti in RISULTATI.md. Non ho
  provato correzioni: la causa scritta sotto viene dalla lettura del codice e dal guscio generato.

## 1. ALTO: un segnale con il nome base delle celle di una netlist vale 0 in un `bind`, senza avvisi

**Cosa succede.** Il chip ha le celle `\count_reg[0] `, `\count_reg[1] `, `\count_reg[2] ` (di due tipi, FDSE e FDRE) e il
bus `count_reg`: sono nomi diversi in Verilog, ed è il modo in cui Vivado chiama celle e bus
(da quello che so del formato: non l'ho controllato su una netlist vera). Un `bind` del banco collega
un monitor a `count_reg`. Nel guscio quel nome non c'è e non c'è nemmeno il segno che dovrebbe fermare: Verilator fa un
filo implicito a 0 e il banco va avanti.

Comando: `/tmp/rev35/ext/go.sh vlg__a` (file `vlg.sv`, `vlg__a_tb.sv`, top `vlg`).

    bind vlg cnt_mon u_mon(.clk(clk), .cnt(count_reg), .q(q));

| chip | guscio |
| --- | --- |
| `5 mon cnt 1 q 0` | `5 mon cnt 0 q 0` |
| `15 mon cnt 1 q 1` | `15 mon cnt 0 q 1` |
| `25 mon cnt 2 q 1` | `25 mon cnt 0 q 1` |
| `35 mon cnt 3 q 2` | `35 mon cnt 0 q 2` |
| `45 mon cnt 4 q 3` | `45 mon cnt 0 q 3` |

Altri quattro casi con lo stesso difetto:

- `stk__a` (`stk.v`): checker one-hot in `bind` su `state_reg`, celle `\state_reg[0] ` e `\state_reg[1] `. Chip `one-hot
  errors 0`, guscio 5 errori falsi (`15 state not one-hot: 00`...) e `one-hot errors 5`.
- `viv__a` (`viv.v`): come `vlg`, con il bus scritto `wire [2:0] count_reg = {c2, c1, c0}`. Stesse righe sbagliate.
- `gap__a` (`gap.v`): tutte FDRE ma con gli indici 0, 3, 2. Chip `45 mon cnt 3 q 2`, guscio `45 mon cnt 0 q 2`.
- `ysn__a` (`ysn.v`): celle `\mem_reg[0][0] ` e `\mem_reg[0][1] ` dello stesso tipo, rete `\mem_reg[0] `. Chip `25 row0 3
  q 0`, guscio `25 row0 0 q 0`.

**Perché.** In `_mirror` (`genera.py` r. 518) `direct` tiene per ogni istanza il nome e anche il nome senza l'ultimo
`[n]`; `_marked_names` (r. 1615) toglie il segno a tutti e due. Va bene se le istanze sono scritte come un array
(`count_reg [2:0]`: il nome base è occupato, e infatti `arr__a` si ferma con "Found definition of 'count_reg' as a
CELL"). Dal giro 34 però le celle possono essere scritte una per una (`\count_reg[0]  ();`): allora il nome base è
libero e nessuno lo segna. Nel guscio di `vlg` c'è il segno per `p_0_in`, non per `count_reg`.

**C'era già in 0197ab0e?** No: lì `genera.py` si fermava su tutti e cinque i chip (`vlg`, `stk`, `viv`: "instance array
... with different versions"; `ysn`: "name mem_reg[0]"; `gap`: ValueError del confronto a caso). È nato con le correzioni
di questo giro.

**Quanto è comune.** Una netlist di Vivado con il bus dichiarato `wire` e `.Q(count_reg[0])` oggi la ferma il
convertitore ("uso llhd.net.extract non previsto", provato). Passa se il bus è `logic` (`vlg`) o fatto con `{...}`.

`fuzz_scope.py` non lo trova perché la sua forma `netlist` non dichiara mai un segnale con il nome base delle celle.

## 2. MEDIO: due header del chip letti anche da un file del banco prima del chip fermano il guscio senza motivo

`cfh_cfg.vh` definisce `CFH_REV2`; `cfh_defs.vh` la prova con `` `ifdef `` e sceglie `CFH_TMO`. Il chip include i due
header in quest'ordine, e un file del banco compilato prima (un'interfaccia) fa lo stesso, senza cambiare niente.

Comando: `/tmp/rev35/ext/go.sh cfh__a` (file `cfh.v`, `cfh_pre.sv` prima del chip, `cfh__a_tb.sv`, header in `hml/`).

- chip: `q 60 lim 20`
- guscio: non si costruisce, `` `FNX_GUSCIO_FERMO_la_macro_CFH_CFG_VH_e_definita_nel_banco... `` e lo stesso per
  `CFH_DEFS_VH`

Nessun valore sbagliato: è una fermata falsa su una forma comune (configurazione più definizioni, lette da tutti e due).
`_measured_macros` prova ogni guardia da sola: con una sola delle due il chip cambia davvero, e il guscio vieta la guardia
in ogni caso. **C'era già in 0197ab0e**, stesso messaggio. Non l'ho trovato fra i limiti scritti.

## 3. BASSO: con le celle di una netlist scritte come array il guscio non si costruisce, ma senza un nome FNX

Celle `\state_reg[1] ` e `\state_reg[0] ` dello stesso tipo, un monitor messo con `bind nlb_dff cell_mon u_mon();` e il
banco che ne legge un contatore: `dut.\state_reg[0] .u_mon.k`.

Comando: `/tmp/rev35/ext/go.sh nlb__h` (file `nlb.v`, `nlb__h_tb.sv`).

- chip: `q 111 mon 7 7`
- guscio: `%Error: nlb__h_tb.sv:7:96: Can't find definition of 'state_reg[0]' in dotted scope/variable`

Il guscio scrive le due celle come `state_reg [1:0]`, e in Verilator quel percorso con l'escape non trova un elemento di
un array. Il messaggio non dice `FNX_GUSCIO` e accusa la riga del banco, che è giusta. **In 0197ab0e** si fermava prima
`genera.py`, con il ValueError del confronto a caso. Stesso tipo di messaggio, sul chip di 1: leggere `dut.count_reg`
(`vlg__r`) dà "Can't find definition of 'count_reg'" invece del segno.

## Verdetto

**NON PULITO**: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO.

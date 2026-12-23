# Revisore esterno, giro 24 (G1-G2, commit fe96b0c3)

Revisore esterno indipendente (un'altra istanza di Claude, senza skill gstack). Ho ricevuto solo i file e la domanda.
Domanda: il guscio generato dà gli stessi valori del chip nel banco, o si ferma con un messaggio chiaro, in ogni caso
che `genera.py` accetta? `RISULTATI.md` dice il vero? Ho guardato in particolare la preparazione del testo del chip e
la misura dello stato del tempo e delle macro.

## Esito: PULITO (zero CRITICO, zero ALTO provati)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 2 |
| BASSO | 4 |

Il giro è pulito per la regola (nessun CRITICO o ALTO provato), ma restano 2 MEDIO e 4 BASSO provati, da correggere o
da scrivere con il motivo. Tutti e 6 sono casi in cui il guscio si costruisce **senza avvisi** e dà valori diversi dal
chip (R1-R4), oppure frasi di `RISULTATI.md` che non sono vere (R5, R6).

Prove in `/home/claude/agw/rev-g24-est/`. `corri.sh` è `/home/claude/agw/dc/corri2.sh` con `R` cambiata e `-j 2`
(Verilator 5.054, `--binary -Wno-fatal -Wno-lint -Wno-style --x-initial 0 --x-assign 0 --top-module tb`, chip prima
del banco; con `PRIMA=` un file del banco compilato prima del chip). Le cartelle obj-* sono cancellate. Nessun file del
repository è cambiato, tranne questo.

## Rilievi

### R1 — MEDIO: `` `undefineall `` non è seguito, e una macro della forma (a) cambia con `+define+` senza fermata

`genera.py` r. 452: `DIRETTIVA` riconosce `define|undef|...` con `\b`, quindi `` `undefineall `` non si legge (dopo
`undef` c'è una `i`, niente confine di parola). `macro_controllate` crede allora che una macro definita in cima al file
(forma (a), "fissata") resti definita, e non la controlla. In Verilator 5.054 però `` `undefineall `` toglie solo le
macro del sorgente e **tiene quelle della riga di comando** (`src-verilator/src/V3PreProc.cpp` r. 315-323:
`if (!it->second.cmdline()) m_defines.erase(it)`). Quindi con `+define+` lo stato della macro dipende dal banco.

Controesempio `ua/chip_ua.v`: `` `define VELOCE ``, poi `` `undefineall ``, poi `` `ifdef VELOCE q <= d + 2 `else q <= d + 1 ``.
Banco `ua/tb_ua.sv` (5 cicli, `d = 40`).

```
./corri.sh ua chip_ua ua/chip_ua.v ua/tb_ua.sv
  resoconto: "macro controllate dal chip con `ifdef ...: nessuna"
  rtl: 0 5 cicli, q 41
  gus: 0 guscio chip_ua: 5 Vcycle 5 cicli, q 41
NOGEN=1 SUF=-def VLX=+define+VELOCE ./corri.sh ua chip_ua ua/chip_ua.v ua/tb_ua.sv
  rtl: 0 5 cicli, q 42
  gus: 0 guscio chip_ua: 5 Vcycle 5 cicli, q 41
```

**Chip q 42, guscio q 41**, il guscio si costruisce (l'unico avviso nel log del guscio è `TIMESCALEMOD`, lo stesso del
chip). Contraddice `RISULTATI.md` r. 325-328 ("si controllano tutte ... (a) ... da lì il suo stato non dipende dal
banco"). MEDIO come i casi simili dei giri 21 e 23: valori diversi senza avvisi, forma rara (`` `undefineall `` dopo una
`define` della stessa macro).

### R2 — MEDIO: un `` `ifdef `` sul parametro di una macro controlla il nome del parametro, non la macro vera

`genera.py` r. 550-557: dentro il corpo di un `define` si prendono i nomi dopo `` `ifdef `` così come sono scritti. Se il
nome è un parametro della macro (`` `define OPZ(nome, si, no) `ifdef nome si `else no `endif ``), la macro provata
davvero è l'argomento (`` `OPZ(VELOCE, ...) `` diventa `` `ifdef VELOCE ``), ma il guscio controlla `nome`.

Verilator fa davvero la prova sull'argomento:

```
verilator -E -P arg/chip_arg.v                 -> q <= d +     8'd1 ;
verilator -E -P +define+VELOCE arg/chip_arg.v  -> q <= d +   8'd2   ;
```

Controesempio `arg/chip_arg.v` con `arg/tb_arg.sv`:

```
./corri.sh arg chip_arg arg/chip_arg.v arg/tb_arg.sv
  resoconto: "macro controllate dal chip con `ifdef ...: nome"
  rtl: 0 5 cicli, q 41      gus: 0 ... 5 cicli, q 41
NOGEN=1 SUF=-def VLX=+define+VELOCE ./corri.sh arg chip_arg arg/chip_arg.v arg/tb_arg.sv
  rtl: 0 5 cicli, q 42      gus: 0 guscio chip_arg: 5 Vcycle 5 cicli, q 41
```

**Chip q 42, guscio q 41**, senza fermata. Va oltre il caso del giro 21 (`` `ifdef `` scritto nel corpo con un nome
fisso). Lo stesso succede con un nome fatto con ` `` ` (`` `ifdef USA_``nome ``).

### R3 — BASSO: un `` `undefineall `` in fondo al chip non è ripetuto nel guscio

Stessa causa di R1: `direttive_da_verilog` non ripete `` `undefineall `` (non è in `PEZZO_TEMPO` r. 442, né in `tolte`).
Nel chip toglie le macro che un file del banco compilato prima aveva definito; nel guscio restano. Le sonde non lo
vedono, perché confrontano chip e guscio da soli (`--dump-defines` senza file prima).

Controesempio `ua/chip_ub.v` (finisce con `` `undefineall ``), `ua/prima_ub.sv` (`` `define TB_LUNGO ``) compilato
prima, `ua/tb_ub.sv` dopo (`` `ifdef TB_LUNGO `` 20 cicli, se no 5):

```
PRIMA=ua/prima_ub.sv ./corri.sh ub chip_ub ua/chip_ub.v ua/tb_ub.sv
  rtl: 0 5 cicli, q 44
  gus: 0 guscio chip_ub: 20 Vcycle 20 cicli, q 53
```

BASSO come il caso `` `undef `` del giro 22, che ha la stessa forma.

### R4 — BASSO: un `` `resetall `` (o `` `nounconnected_drive ``) all'inizio del chip non arriva in testa al guscio

`genera.py` r. 716-720: in testa al guscio va solo un `` `unconnected_drive `` attivo. Se il chip lo spegne
(`` `resetall `` o `` `nounconnected_drive `` prima del suo modulo), `spinta` diventa `None` e in testa non va niente.
Allora il guscio prende l'`` `unconnected_drive pull1 `` lasciato da un file del banco compilato prima, e il chip no. Le
sonde misurano solo il tempo, quindi non lo vedono.

Controesempio `nd/chip_nd.v`, scritto nello stile comune `` `resetall `` / `` `timescale 1ns / 1ps `` /
`` `default_nettype none ``, con un ingresso `en` (`q <= en ? d + 1 : d`). `nd/prima_nd.sv` (`` `unconnected_drive pull1 ``
e un modulo vuoto) è compilato prima; `nd/tb_nd.sv` lascia `en` scollegato:

```
PRIMA=nd/prima_nd.sv ./corri.sh nd chip_nd nd/chip_nd.v nd/tb_nd.sv
  rtl: 0 5 cicli, q 40
  gus: 0 guscio chip_nd: 5 Vcycle 5 cicli, q 41
```

La prima riga di `gen-nd/guscio_chip_nd.sv` è `` `timescale 1ns / 1ps ``, senza `` `resetall `` né
`` `nounconnected_drive ``. Contraddice `RISULTATI.md` r. 303-304 ("In testa vanno il `timescale` e
l'`unconnected_drive` che valgono dove comincia il modulo del chip": lì vale "nessuno", e il guscio non lo dice). BASSO
come l'`unconnected_drive` del giro 15: serve un banco che lasci acceso `pull1`, cosa rara.

### R5 — BASSO: con `VERILATOR_TIMING` il ramo non è quello di Verilator, e `genera.py` si ferma con un messaggio sbagliato

`VERILATOR_TIMING` Verilator lo definisce solo con `--timing` (`V3Options.cpp` r. 1105), e `--binary` lo comprende.
`testo_unico` e `direttive_da_verilog` chiamano `verilator -E` senza `--timing`, mentre le sonde (`_stato_tempo`)
usano `--timing`:

```
verilator -E -P --timing vt/chip_vt.v  -> q <= d + 8'd2;     (ramo del banco con --binary)
verilator -E -P vt/chip_vt.v           -> q <= d + 8'd1;     (testo dato al convertitore)
genera.py --top chip_vt --verilog chip_vt.v -o gen   -> uscita 1:
  "genera.py: Verilator --cc (sonde del tempo, banco dopo) si è fermato: %Error: /tmp/fnx_guscio_.../guscio_chip_vt.sv:3:1:
   Define or directive not defined: '`FNX_GUSCIO_FERMO_la_macro_VERILATOR_TIMING_e_definita_nel_banco_ma_il_guscio_e_fatto_senza'"
```

Non dà valori diversi: si ferma sempre, e così un chip che prova `VERILATOR_TIMING` non ha mai un guscio. Però il
messaggio dà la colpa al banco ("e_definita_nel_banco"), e in questa fermata il banco non c'entra: la macro la
definiscono le sonde di `genera.py`. Contraddice anche `RISULTATI.md` r. 380-383 ("le macro di Verilator che il chip
controlla ... prendono il ramo di Verilator come il chip"): per `VERILATOR_TIMING` il convertitore prende l'altro ramo.

### R6 — BASSO: `RISULTATI.md` dice due cose diverse su dove si cercano gli `include`

R. 338: "Gli `include` si cercano solo nelle cartelle `-I` del chip, come fa Verilator". R. 413-418 e il codice dicono
un'altra cosa: prima le `-I`, poi la cartella di lavoro, poi le cartelle dei file del chip. Il commento di `trova`
(`genera.py` r. 505, "non quella del file né quella di lavoro") è vecchio anche lui. Prova:

```
cd /home/claude/agw/rev-g24-est/cw && python -I -c "import genera as G; print(G._cartelle(['rtl/c.v']))"
['-I/home/claude/agw/rev-g24-est/cw', '-I/home/claude/agw/rev-g24-est/cw/rtl']
```

Anche `trova` usa queste cartelle (r. 502). È vera la frase di r. 413-418; quella di r. 338 è falsa.

## Confermati (provati, reggono)

- **Cartelle degli `include` in Verilator 5.054.** Senza `-I`, Verilator non cerca né nella cartella del file del chip
  né in quella del file che fa l'include (`t1/`: "Cannot find include file: 'inc/a.vh'"). Con `-I` e lo stesso header
  anche nella cartella di lavoro vince la `-I` (`t1/w2/`: 9 con `-Iinc`, 7 senza). Quindi le cartelle dei file del chip
  messe in fondo servono solo dove il banco con il chip vero non si costruisce, come dice `RISULTATI.md` r. 415-417.
- **Unità del tempo presa dal chip.** `s1/chip_s1.v` (un sotto-modulo `` `timescale 1us/1ns `` prima della cima a
  `1ns/1ns`): `genera.py` si ferma ("stato del tempo diverso fra chip e guscio con le sonde (banco dopo): chip
  timeunit(-6) ..., guscio timeunit(-9)"). In `V3LinkLevel.cpp` r. 111-122 l'unità dei moduli senza `timescale` è
  quella del primo modulo con un tempo, nell'ordine dei file, e la sonda "banco dopo" la misura (`timeunit(...)`).
  Quindi copre anche un banco senza `timescale` compilato prima del chip: fermata, non valori diversi.
- **Un ritardo nel chip** (`q <= #2 d`, `s2/ritardo.v`): si ferma il convertitore ("operazione sconosciuta llhd.prb").
- **`ifdef` con un'espressione** (`` `ifdef (A && VELOCE) ``): `CONTROLLO` prende tutti e due i nomi. Le parentesi una
  dentro l'altra Verilator 5.054 non le accetta ("Syntax error in `ifdef () expression"), quindi lì si ferma tutto.
- **`define` del sorgente e `+define+`:** in Verilator vince la riga di comando (`V3PreProc.cpp` r. 373-386,
  `DEFOVERRIDE`), come dice `RISULTATI.md` fra i NON verificati; un `` `undef `` del sorgente toglie anche la macro della
  riga di comando (r. 310-313), quindi la forma (a) con `` `undef `` regge.
- **`REDEFMACRO`** non è fra gli avvisi spenti da `-Wno-lint`/`-Wno-style` (`V3Error.h` r. 292-311): il limite "un
  valore diverso dà un avviso `REDEFMACRO`" (`RISULTATI.md` r. 391-392) si vede davvero con i flag di `corri2.sh`.
- **Il modulo in più `fnx_precisione_TOP`:** con più moduli in cima Verilator li mette tutti sotto `$root`
  (`V3LinkLevel.cpp`, `wrapTopCell`), quindi il modulo vuoto non toglie il banco nemmeno senza `--top-module`.

## Aperti (non provati da me)

- Lo stesso R1/R3 nel ramo prudente di `macro_controllate` (`except NonSeguito`): lì `VELOCE` di R1 sarebbe
  controllata, ma `legami` è vuoto, quindi il caso del giro 21 (un file prima che legge l'header e toglie una macro)
  potrebbe tornare quando un `include` non si segue. Non l'ho costruito.
- `__FILE__`, `` `line `` scritti nel chip, `` `begin_keywords `` di versioni diverse dentro un header (le righe
  `` `begin_keywords `` si tolgono tutte, r. 116): non ho trovato un caso che dia valori diversi invece di una fermata.

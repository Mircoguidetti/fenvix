# Rilettura 33: `in_bind`, nel dubbio è un `bind`

## Cosa ha verificato / cosa NON ha verificato

**Verificato**
- Letto `git diff HEAD~1 HEAD -- lab` (commit `cd7e9ccc`) e il resto di `lab/rtl-fpga/g1-g2/list_binds.py`.
- 15 banchi piccoli scritti apposta in `/tmp/rev-ext-c17`. `t1`-`t8` e `b1`-`b3` girano con la versione di prima (`git show HEAD~1:...`) e con quella nuova; `c1`-`c4` solo con quella nuova. Tre (`t5`, `t6`, `t7`) non contano, perché Verilator stesso non li legge.
- Moduli del chip trovati con `-y`, con un pezzo `include`: istanza normale, macro su più righe, macro definita da chi include. Stesso risultato prima e dopo.
- `bind` scritti con una macro in un file di libreria: su una riga, su due, su tre.
- Il guscio vero `/tmp/w/f5/chip/guscio_chip.sv` nei casi `c1`, `c2`, `c3`, `c4`.

**NON verificato**
- Le prove del repo (`prova_binds.py`, `prova_faults.py`) non le ho lanciate: ne girano già due.
- Nessun banco UVM vero di terzi: quanto sono frequenti le forme qui sotto è un mio giudizio, non una misura.
- Non ho provato la correzione consigliata al rilievo 1.
- Non ho letto le altre riletture nella cartella `gstack/`.

## Risposta

- **Il cambio è giusto.** L'ultima riga di `in_bind` ora dice "è un `bind`", e chi non si trova nel testo ferma con un messaggio.
- **Un `bind` si può ancora perdere senza messaggio?** Sì, in una forma rara (rilievo 1). Non viene da questo cambio: succede uguale con la versione di prima. Passa da un'altra riga di `in_bind`.
- **Un banco normale ora si ferma?** Non ne ho trovati. Si ferma una forma rara (rilievo 2), con un messaggio.

## Rilievi

### 1. MEDIO: un `bind` in una macro su più righe manca dall'elenco

`lab/rtl-fpga/g1-g2/list_binds.py`, riga 164: `if any('`' not in x and word.search(x) ...): return False`.

La riga guarda se c'è una macro rimasta **solo sulla stessa riga** del nome. Se la chiamata della macro è su più righe, la riga con il nome non ha l'accento grave: il programma crede che sia un'istanza del chip.

Servono tutte queste cose insieme: il file è trovato con `-y`; il `bind` è in un pezzo `include` con la guardia `ifndef`; la macro è definita dal file che include; il nome del pezzo viene prima in ordine alfabetico; il nome dell'istanza è sull'ultima riga della chiamata, e la macro comincia su una riga prima.

Controesempio `/tmp/rev-ext-c17/b2`, file `lib/all_binds.svh`:

```
`ifndef ALL_BINDS
`define ALL_BINDS
`BIND_CHK(chip,
          check,
          u_inner, (.clk(clk), .a(inner)))
`endif
```

Comando (da `/tmp/rev-ext-c17`): `list_binds.py --top chip --chip b2/chip.sv --bench b2/tb.sv -o ... -- -y b2/lib -Ib2/lib`

```
KEPT /tmp/rev-ext-c17/b2/tb.sv:2 bind chip check u_first
    assert property ap /tmp/rev-ext-c17/b2/lib/check.sv:1
NOT CHECKED with the wrapper: give its files with --wrapper
```

`u_inner` legge `inner`, dentro il chip, e nell'elenco non c'è. Nell'albero di Verilator invece c'è: `"type":"CELL","name":"u_inner",...,"loc":"h,5:17,5:24"`.

Controlli:
- la stessa macro su una riga sola (`b1`): si ferma con il messaggio, giusto;
- lo stesso pezzo con un nome che viene dopo `check.sv` (`c4`): si ferma, giusto;
- `check.sv` dato con `--bench` (`c2`): si ferma, giusto.

Perché MEDIO e non ALTO: la forma è rara, e con `--wrapper` i due casi che leggono dentro il chip si vedono (`c1` e `c2`: `DOES NOT BUILD with the wrapper`, uscita 1). Con `--wrapper` resta muto solo `c3`, un `bind` che legge una porta: manca dall'elenco, uscita 0, ma nel banco resta.

Correzione consigliata, non provata: cercare la macro rimasta non solo sulla riga del nome ma da dove comincia l'istruzione (dal `;` prima), e nel dubbio non dire "è del chip".

### 2. BASSO: una forma rara del chip ora si ferma, e il consiglio può portare fuori strada

`list_binds.py`, righe 171 e 359.

Se un file trovato con `-y` include un'intestazione che rifiuta di essere letta da sola (`` `error `` se manca una macro), la seconda lettura del testo fallisce e il programma resta senza quel testo. Un'istanza normale del chip in un pezzo `include` allora conta come `bind`.

Controesempio `/tmp/rev-ext-c17/t8`:

```
--- t8 old
KEPT /tmp/rev-ext-c17/t8/tb.sv:2 bind chip check u_check
--- t8 new
list_binds.py: line 1: the bind of u_sub is not a plain `bind ... ;`, take it away by hand. If it is an instance of the chip, give its file to --chip
```

Il messaggio non dice quale file. Se si dà a `--chip` il file dove sta l'istanza (`alu_inst.svh`), Verilator non lo legge: `syntax error, unexpected IDENTIFIER-for-instance`. Va dato il file del modulo che lo include (`alu.sv`): con quello funziona, provato.

Perché BASSO: forma rara, si ferma con un messaggio e il rimedio c'è. Basta scrivere nel messaggio il nome del file e "il file del modulo che la contiene".

## Conteggio

CRITICI 0, ALTI 0, MEDI 1, BASSI 1.

**PULITO** (0 critici, 0 alti).

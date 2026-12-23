# G1-G2, revisione gstack, giro 16 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill, router gstack → `review`).
Bersaglio: `git diff b9298e14 6b5f067c -- lab/rtl-fpga/g1-g2` (19 file, 374 righe in più e 116 in meno:
`programma.py`, `genera.py`, `confronto_casuale.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`,
`risultati/risultato-rifai.txt`, i chip nuovi `registro_fisso.v`, `unita.sv`, `spinta.v` con i banchi `tb_registro.sv`,
`tb_unita.sv`, `tb_spinta.sv`, e i chip dei reset con il guasto nuovo). Ho controllato che il diff letto sia questo
(`git diff --stat`). HEAD è `6dde1ee0`, un merge dopo `6b5f067c` che in `lab/rtl-fpga/g1-g2` non cambia niente
(`git diff --stat 6b5f067c HEAD -- lab/rtl-fpga/g1-g2` è vuoto).

Prove in `/home/claude/agw/rev-g15-gstack16/`: chip in `c/`, banchi in `b/`, script in `s/` (`s/riproduci.sh` rifà
tutto in circa 4 minuti), uscite in `p/` (`p/riproduci.txt` è l'ultima corsa). Ho usato le stesse opzioni di Verilator
di `prova_vecchio.sh` (r. 63: `--binary -Wno-fatal -Wno-lint -Wno-style --x-initial 0 --x-assign 0`) e `genera.py` di
serie (confronto a ingressi a caso da 8000 cicli). Non ho cambiato nessun file del repository tranne questo. Non ci sono
cartelle `obj-*` rimaste. Non ho rifatto `rifai_g12.sh` intero: ho letto la corsa in `/home/claude/agw/g15r2`.

Come è andata la skill:
- `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting."
  **Qui non c'è lo strumento Agent, quindi gli specialisti non sono partiti come agenti separati.** Ho fatto io i loro
  controlli, uno per uno (sezione 5). Anche l'edge-case audit l'ho fatto io, nella stessa sessione.
- Gate scan (`gstack-gate-diff b9298e14`): `listed=7`, tutti `RH-13` in `docs/rtl-fpga/core-v4/...` (arrivati con il
  merge, fuori dal bersaglio). Ho letto a mano le modifiche delle prove in `prova_vecchio.sh` (sezione 4).
- Voce esterna della skill (`gstack-codex-probe preflight`): `CODEX_MODE: not_installed`. Il revisore esterno lo
  lancia a parte chi mi ha lanciato (regola del progetto).
- `gstack-review-precision gate` sui due rilievi più gravi: "2 issues (2 critical)", tutti e due "blocking: yes" (nella
  scala di gstack un difetto provato che dà valori sbagliati è sempre CRITICAL; i voti del progetto sono sotto).

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 15 erano veri, e con il codice di oggi sono sistemati tutti (sezione 1).
- **A1 (ALTO).** Un `timeunit` scritto **dentro** il modulo del chip (la forma che consiglia lo standard) in Verilator
  vale anche per il banco senza tempo suo. Il guscio non lo ripete: con il chip il banco fa 12 cicli, con il guscio
  12.000, senza nessun messaggio. `RISULTATI.md` dice che "un `timeunit` dentro un modulo non si copia" come se fosse
  giusto.
- **M1 (MEDIO).** Un `(* full_case *)` che arriva solo da un `include` o da una macro di un header passa in silenzio:
  il guscio dà `22` dove il chip dà `00`. `RISULTATI.md` dice che in questo caso `genera.py` si ferma.
- **B1 (BASSO).** La cartella con i collegamenti rompe un `` `include "../..." ``: il convertitore non trova il file,
  e `programma.py` torna al file vero con gli attributi, con un "perché" sbagliato.
- **B2 (BASSO).** Quando il "perché" del ritorno al file vero ha più righe (un errore di circt-verilog), la riga
  `// ATTENZIONE:` si spezza e il guscio non si costruisce più.
- I chip normali che ho provato non si fermano (sezione 3). I numeri di `RISULTATI.md` tornano con i file dei
  risultati (sezione 4).

## 1. I rilievi del giro 15 erano corretti? (rifatti)

Ho rifatto i casi del revisore esterno del giro 15 (i suoi chip `c/tu.sv`, `c/regblk.v`, `c/ud.v` e i suoi banchi)
con il codice di oggi (`p/riproduci.txt`):

| caso | chip | guscio di oggi | guscio al giro 15 (rapporto 30) |
|---|---|---|---|
| ALTO 1: `timeunit 1ns;` fuori dal modulo | `a 120ns d 41 q 42` | `12 Vcycle`, `a 120ns d 41 q 42` | 12000 Vcycle, `d bd q be` |
| MEDIO 1: `full_case` dietro un indirizzo fisso | scrittura di 04: `q 00` | `q 00` | `q 22` |
| BASSO 1: `unconnected_drive pull1` | `d 41 q 41` | `d 41 q 41` | `d 41 q 00` |

B1 gstack del giro 15 (`REDEFMACRO`): il chip `c/rd.v` (preso da `rev-g14-gstack15`) ora dà `genera.py` uscita 0.
B2 gstack (docstring "circa 40 volte"): ora dice "circa 160 volte in 8000 cicli". I rilievi erano veri e sono sistemati.

## 2. Rilievi nuovi (con la prova)

### A1 (ALTO). Un `timeunit` dentro il modulo del chip cambia il tempo del banco in Verilator, e il guscio non lo ha

`genera.py` r. 425 copia un `timeunit` solo fuori dai moduli:

```
        elif m.group('tempo') and fondo == 0:
```

e `RISULTATI.md` r. 284 lo scrive come una cosa giusta: "un `timeunit` dentro un modulo non si copia". Per lo
standard è così (§3.14.2.3: vale solo per quel modulo). Ma il guscio deve fare come il chip **in Verilator**, e
Verilator 5.054 fa diverso: dà a ogni modulo senza tempo suo l'unità del primo modulo che ce l'ha, in ordine di
gerarchia. Lo dice il sorgente, `src-verilator/src/V3LinkLevel.cpp` r. 111-146:

```
    // Use highest level module as default unit - already sorted in proper order
    ...
        if (modp->timeunit().isNone()) {
            ...   (avviso TIMESCALEMOD)
            modp->timeunit(unit);
```

Prova (`c/tin.sv`: un modulo con `timeunit 1ns; timeprecision 1ps;` **dentro**, poi `q <= d + 1`; il banco è
`banco/tb_unita.sv` del repository, senza tempo suo, `#5` per il clock e lettura a `#120ns`; chip o guscio prima del
banco, come in `prova_vecchio.sh`):

| | Chip in Verilator | Guscio generato |
| --- | --- | --- |
| `genera.py` | - | uscita 0; "in testa niente, 0 righe dopo il modulo"; confronto "8000 cicli uguali" |
| corsa | `tb_tu: a 120ns d 41 q 42` (12 cicli) | `guscio tu: 12000 Vcycle`, `tb_tu: a 120ns d bd q be` |
| tempo del banco nell'albero di Verilator (`--json-only`) | `"name":"tb" ... "timeunit":"1ns"` | - |

Lo stesso con la forma corta `timeunit 1ns/1ps;` (`c/tin2.sv`): chip 12 cicli, guscio 12000. Senza il `timeunit` nel
chip (`c/tnone.sv`) tutti e due fanno 12000 cicli: quindi la differenza viene proprio dal `timeunit` dentro il modulo.
Anche un banco con solo ritardi relativi cambia: con `c/tin.sv` e un banco con `#120` (`b/tb_tu2.sv`) i cicli sono 12
in tutti e due, ma `%0t` stampa `t=120000` con il chip e `t=120` con il guscio.

Una condizione in più rispetto all'ALTO del giro 15: con il chip, Verilator dà l'avviso `TIMESCALEMOD` sul banco, e
con le opzioni di serie (senza `-Wno-fatal`) chip più banco non si costruisce (provato, rc 1). Con `-Wno-fatal` (le
opzioni di `prova_vecchio.sh` e di molti progetti Verilator) il chip va con un avviso, il guscio va **senza nessun
avviso** e con il tempo 1000 volte diverso. Lo conto ALTO, come gli ALTO dei giri 14 e 15: stesso effetto, valori
sbagliati in silenzio nel flusso con il guscio, e `timeunit` dentro il modulo è la forma più comune in SystemVerilog.
Se si giudica che l'avviso `TIMESCALEMOD` del chip basti come messaggio, sarebbe MEDIO.

Come si sistema (provato a mano): basta che dopo il modulo del guscio ci sia il tempo che Verilator dà al banco.
Ho aggiunto `` `timescale 1ns/1ps `` in fondo a `guscio_tu.sv`: `guscio tu: 12 Vcycle`, `a 120ns d 41 q 42`, come il
chip. Il valore si può leggere dall'albero `--json-only` che `genera.py` già fa (l'unità del modulo del chip), oppure
mettere nel guscio lo stesso `timeunit` del modulo del chip.

### M1 (MEDIO). Un `full_case` che arriva solo da un `include` o da una macro passa in silenzio

`programma.py` r. 96 controlla gli attributi rimasti dopo il preprocessore solo se c'è almeno una copia:

```
        resto = _ancora_attributi(usati, definizioni) if copie else []
```

Una copia c'è solo se il file stesso ha `full_case` o `parallel_case` scritti. Se il file non li ha, e l'attributo
arriva da un header, il controllo non parte e l'attributo va al convertitore come prima del giro 15. `RISULTATI.md`
r. 195-196 dice invece: "Se un attributo così arriva da un `include` o da una macro, `genera.py` si ferma con un
messaggio".

Prova (lanciata dalla cartella del chip, perché Verilator cerca gli `include` dalla cartella in cui si lancia;
banco `b/tb_rb.sv`, lo stesso di `banco/tb_registro.sv`):

| chip | `genera.py` | chip | guscio |
| --- | --- | --- | --- |
| `c/t2/rbi.v`: il blocco con `(* parallel_case, full_case *)` in `corpo.vh`, preso con `` `include `` | uscita 0, "0 tolti", "niente che vada diverso", nessun ATTENZIONE | scrittura di 04: `q 00` | `q 22` |
| `c/t2/rbm.v`: `` `define FC (* parallel_case, full_case *) `` in `defs.vh`, usato con `` `FC `` | uscita 0, "0 tolti" | `q 00` | `q 22` |
| `c/t2/rbd.v`: come `rbi.v`, ma con anche un `(* full_case *)` scritto nel file | uscita 1, "viene da un include o da una macro" | `q 00` | - |

Quindi il controllo c'è e funziona (`rbd.v`), ma salta proprio quando il file non ha attributi suoi. È lo stesso
guasto del MEDIO del giro 15 (dietro un indirizzo fisso il confronto a ingressi a caso non arriva), con in più un
testo di `RISULTATI.md` che dice una cosa falsa. Lo conto MEDIO e non ALTO: un attributo che arriva solo da un header
è raro.

Come si sistema: chiamare `_ancora_attributi(usati, definizioni)` sempre, anche senza copie (una corsa di
`verilator -E` in più).

### B1 (BASSO). La cartella delle copie rompe un `` `include "../..." ``, e `programma.py` torna al file vero con un perché sbagliato

`programma.py` r. 90 mette nella cartella della copia un collegamento a ogni file della cartella vera, ma `..` dalla
cartella della copia è la cartella temporanea, non quella sopra il chip. Il convertitore riceve `-I` della cartella
della copia (`converti._argomenti_circt_verilog`), quindi non trova il file.

Prova: `c/t1/sub/rbp.v` è `chip/registro_fisso.v` con `` `include "../inc/par.vh" `` (l'indirizzo in una macro),
lanciato da `c/t1/sub`. Il chip in Verilator va (`q 00` dopo la scrittura di 04). `genera.py` dà uscita 0 con
"ATTENZIONE: 2 `full_case`/`parallel_case` tenuti negli attributi, perché senza il convertitore si ferma
(circt-verilog è fallito (1): ... '../inc/par.vh': No such file or directory": il convertitore senza attributi non si
ferma per gli attributi, ma per la cartella. `RISULTATI.md` r. 193 dice "gli altri file della cartella collegati per
gli `include`", e per un `include` nella stessa cartella o in una sotto è vero (provato con `c/t2`).

È BASSO: non dà valori sbagliati in silenzio (c'è la riga ATTENZIONE), e il caso è raro. Come si sistema: dare al
convertitore anche `-I` della cartella vera (dopo quella della copia), oppure fare la copia accanto al file vero.

### B2 (BASSO). Un "perché" su più righe spezza il commento ATTENZIONE, e il guscio non si costruisce

`genera.py` r. 491 scrive il messaggio in un commento di una riga:

```
        r.append(f'// ATTENZIONE: {m}')
```

e il messaggio contiene `tenuti[1][:160]` (r. 614), cioè il testo dell'errore del convertitore, che per un errore di
circt-verilog ha più righe. Con il chip di B1, `gen-rbp/guscio_rb.sv` r. 6-7 sono:

```
../../../../../../../home/claude/agw/rev-g15-gstack16/c/t1/sub/rbp.v:1:10: error: '../inc/par.vh': No such file or directory
`inclu): dove nessuna voce di quei case vale, ...
```

fuori dal commento: Verilator si ferma (`guscio_rb.sv:6:1: syntax error, unexpected '.'`). `genera.py` dà uscita 0, ma
il guscio non si costruisce. È BASSO: si ferma, con un messaggio poco chiaro, e serve un ritorno al file vero con un
errore su più righe (con il latch, il caso di PicoRV32, il messaggio è di una riga e il guscio va: provato con
`c/latch.v` e `--senza-confronto`). Come si sistema: togliere gli a capo dal messaggio prima di scriverlo (lo stesso
vale per `accettati`, r. 489).

## 3. Le correzioni rompono qualcosa? Fermano chip normali?

| prova | esito |
| --- | --- |
| `(* keep, parallel_case, full_case = 1 *)` (`c/rb_keep.v`) | "2 tolti", `keep` resta, guscio come il chip (`q 00`) |
| `always @(* ) begin` prima del `full_case` (`c/rb_star.v`) | il pezzo `(* ) begin ... full_case *)` si legge come un attributo: "1 tolti" invece di 2, resta `parallel_case`; il guscio dà lo stesso `q 00` come il chip. Nessun rilievo (resta solo `parallel_case`, che qui non cambia niente; la forma è rara) |
| `full_case` per non fare un latch (`c/latch.v`: `case` a 2 bit con 3 voci, senza `default`) | ritorno al file vero con ATTENZIONE di una riga; il confronto a ingressi a caso si ferma al ciclo 10 (la differenza c'è davvero: il chip in Verilator tiene il valore); con `--senza-confronto` il guscio si costruisce |
| `include` nella stessa cartella e la macro definita nello stesso file | i collegamenti funzionano; la macro nel file perde l'attributo come il resto del testo |
| `timeunit` dentro il modulo con un attributo sulla stessa riga di `module` (`c/tin_attr.sv`) | `module` non si riconosce e il `timeunit` va in testa e in fondo: per caso il guscio fa come il chip in Verilator (12 Vcycle). Vedi A1 |
| `REDEFMACRO` (`c/rd.v`) | uscita 0 |
| chip `a5`, `a9`, `a10` del giro 10 (`rev-g12-est10/c`) | uscita 0, "1 tolti", "2 tolti", "2 tolti", "8000 cicli uguali": torna con `RISULTATI.md` |

I chip di prova del repository passano tutti nella corsa da zero `g15r2` (8 su 8).

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g15r2/risultato.txt` (a parte il nome della cartella):
  `diff` vuoto.
- 218 + 216 + 55 + 96 + 42 + 45 + 481 + 555 = 1.708 s. Ore dei file di `g15r2`: `nomi.log` alle 06:18:52 (218 s,
  quindi partenza 06:15), `pico.log` alle 06:43:42. Torna con "06:15-06:43 UTC".
- Ore di lavoro: 1.002 + 55 = 1.057 min, 1.057 / 660 = 160%, 1.057 - 1.020 = 37 min fuori da 17 h ("circa 35
  minuti"). Tornano.
- Riga del giro 15 nella tabella dei giri: 0/0/0/2 e 0/1/1/1, come i rapporti 29 e 30.
- PicoRV32: "26 nomi restano", sha256 `924658ef...`: nel resoconto di `g15r2` e uguale al giro 14.
- Le modifiche alle prove di `prova_vecchio.sh`: `caso_pieno` passa da "si deve fermare" a "deve passare con 2
  tolti". È giusto: Verilator ignora l'attributo (con `chip/registro_fisso.v` il chip dà `00`), quindi la vecchia
  fermata era una differenza vera che ora non c'è più. Le tre prove nuove confrontano le righe `tb_` del chip e del
  guscio e chiedono il valore atteso (`q 00`, `12 Vcycle`, `d 41 q 41`): prendono un ritorno indietro.

Note senza voto (non cambiano numeri né conclusioni): in `chip/reset_axi.v`, `reset_lungo.v`, `reset_ni.v`,
`reset_quattro.v` la riga "Il guasto (giro 15)" è entrata a metà di una frase del commento; la docstring di
`confronto_casuale.py` (r. 3 e r. 111) cita ancora `(* full_case *)` come esempio di quello che il confronto prende;
nel resoconto, dopo un ritorno al file vero, la riga dice "al convertitore il chip senza `full_case`... 0 tolti" e poi
"ATTENZIONE: 26 ... tenuti", che si legge male ma è vera.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: il ramo nuovo "attributo da un include o da una macro" (`programma.py` r. 97-100) non ha una prova nel
  repository; è il ramo di M1. Il ritorno al file vero lo prova solo PicoRV32.
- **security**: la cartella temporanea è privata (`TemporaryDirectory`), i comandi non passano da una shell. Niente.
- **performance**: un collegamento per ogni file della cartella del chip; con migliaia di file è lento, non sbagliato.
  Niente.
- **maintainability**, **simplification** (solo consigli): niente di più delle note della sezione 4.
- **state-machines**, **api-contract**, **data-migration**, **design**: non c'entrano con questo diff. Niente.
- **cross-cutting** (quello che sfugge agli altri): A1 e M1, sopra.
- **edge-case audit**: le prove della sezione 3.

## 6. Aperti (non contati)

- Non ho provato altri simulatori: A1 è il comportamento di Verilator 5.054 (`V3LinkLevel.cpp`); altri simulatori
  seguono lo standard e lì il `timeunit` dentro il modulo non passa al banco.
- Un attributo con un `*)` dentro una stringa (`(* nota = "a*)b", full_case *)`) e un attributo con più di 9 voci
  (la copia diventa più lunga di 1 carattere e le colonne si spostano) li ho solo letti nel codice, senza prova.

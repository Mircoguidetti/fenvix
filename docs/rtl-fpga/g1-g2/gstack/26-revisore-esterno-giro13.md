# G1-G2, revisore esterno, giro 13 (23/12/2026)

Ho rivisto la cartella `lab/rtl-fpga/g1-g2/` al commit 9bb44c28: `genera.py`, `confronto_casuale.py`, `programma.py`,
`guscio_comune.cpp`, `prova_vecchio.sh` e `RISULTATI.md`. Le mie prove sono in `/home/claude/agw/rev-g12-est13/`: i chip
in `c/`, i banchi in `b/`, gli script in `s/` (`gen.sh` lancia `genera.py`; `corri.sh` costruisce il chip in Verilator
e il guscio con lo stesso banco, tutti e due con `--x-initial 0 --x-assign 0` come `prova_vecchio.sh`, e confronta le
tracce). In `copia/` c'è una copia di `g1-g2/` con una riga cambiata, solo per provare una correzione (sotto). Alla fine
ho cancellato le cartelle `obj-*`. Non ho cambiato nessun file del repository, tranne questo.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO)

## Rilievi

### ALTO 1: il confronto a ingressi a caso non tiene mai il chip fuori dal reset per più di circa 170-260 cicli di fila; un guasto che arriva dopo 180 cicli dal reset passa, e il guscio dà valori diversi dal chip senza fermarsi

Il problema è nella regola dei reset di `confronto_casuale.py` r. 60:

```
d[n] = a if (k < 3 or self.r.random() < 0.02) else 1 - a
```

Il reset è attivo nel 2% dei cicli, quindi un tratto senza reset è lungo in media 50 cicli. La probabilità di un tratto
di almeno N cicli è 0,98^N: 0,13 per N = 100, 0,018 per N = 200, 0,0023 per N = 300. Ho rifatto il banco
(`BancoCasuale` di `confronto_casuale.py`, stessi semi) per un chip con un reset (`rst` o `rst_ni`, più un ingresso da
8 bit) e ho misurato il tratto più lungo senza reset:

```
seme 8 attivo 1 (corsa "reset attivi alti"):  tratto più lungo fuori dal reset 264, tratti >= 300: 0, >= 100: 4, tratti 37
seme 9 attivo 0 (corsa "reset attivi bassi"): tratto più lungo fuori dal reset 167, tratti >= 300: 0, >= 100: 5, tratti 41
```

La corsa "a caso" tiene il reset al 50%, quindi lì i tratti sono ancora più corti. Così uno stato che il chip raggiunge
solo dopo 170-260 cicli dal reset non viene mai confrontato. Un banco normale (reset all'inizio, poi il test) ci arriva
sempre. Contatori di questa lunghezza sono comuni: divisori di baud (115200 baud a 50 MHz sono 434 cicli per bit),
timer, watchdog, FIFO profonde, un processore che esegue più di 200 cicli di programma.

**Controesempio 1** (`c/rn300.v`). È `chip/reset_ni.v` del repository con un solo cambio: il contatore passa da 4 a 9
bit e la soglia da 15 a 300 (il `diff` con il file del repository cambia solo le righe di `c`). Il reset `rst_ni` viene
riconosciuto, e il chip ha lo stesso `(* parallel_case, full_case *)` che il giro 11 aveva fermato.

- `s/gen.sh rn300 rn c/rn300.v`: `genera rn300 rc=0`, il guscio viene scritto. Resoconto: `reset riconosciuti
  ['rst_ni'] ...; a caso: 2000 cicli uguali ...; reset attivi alti: 2000 cicli uguali ...` (e anche `reset attivi
  bassi: 2000 cicli uguali`).
- Banco normale `b/tb_rn300.sv` (reset per 3 cicli, poi `d` che sale di 1 a ogni fronte, 400 cicli),
  `s/corri.sh rn300 rn b/tb_rn300.sv c/rn300.v`: il chip e il guscio escono tutti e due con 0 (`guscio rn: 400
  Vcycle`), e le tracce sono diverse:

```
< ciclo 304 rst_ni=1 d=30 q=00     (chip)
> ciclo 304 rst_ni=1 d=30 q=22     (guscio)
```

**Soglia.** Con la soglia a 150 (`c/rn150.v`) `genera.py` si ferma (`corsa "reset attivi bassi", seme 9): ciclo 614`).
Con la soglia a 180 (`c/rn180.v`) non si ferma (`genera rn180 rc=0`). Questo torna con il tratto più lungo di 167 cicli
del seme 9.

**Controesempio 2** (`c/tm.v`, reset `rst` attivo alto). È un divisore (prescaler): `q` prende il valore del mux
`full_case` una volta ogni 300 cicli. `genera.py` passa tutte e tre le corse (`2000 cicli uguali`, 100% stretto). Con
`b/tb_tm.sv` (reset per 2 cicli, `d` che sale di 4 a ogni ciclo) le tracce sono diverse dal ciclo 302: chip `q=00`,
guscio `q=22`. Nessuno dei due si ferma.

**La correzione funziona (provato su una copia).** In `copia/g1-g2/confronto_casuale.py` ho cambiato solo `0.02` in
`0.0`: il reset è attivo solo nei primi 3 cicli, poi la corsa va avanti 2000 cicli senza reset. Con la copia,
`genera.py --top tm --verilog c/tm.v` si ferma: `corsa "reset attivi alti", seme 8): ciclo 1802: registro q diverso su
bit stretti: interprete 0x22, verilator 0x0`. Una correzione possibile: per ogni verso dei reset fare anche una corsa
con il reset solo all'inizio. Il 2% resta utile per provare il reset nel mezzo della corsa.

**Perché è un rilievo e non un limite scritto.** `RISULTATI.md` dice "con i reset attivi nei primi 3 cicli e poi nel 2%",
e anche "una differenza che gli ingressi a caso non toccano in 2000 cicli passa (per esempio uno stato raro)". Non dice
che il chip non resta mai fuori dal reset per più di circa 170-260 cicli. Uno stato che arriva in modo fisso 180 cicli
dopo il reset non è "raro": ogni banco normale lo tocca. È lo stesso guasto che i giri 11 e 12 hanno votato ALTO e
corretto (`reset_ni.v` con `rst_ni` e `aresetn`: guasto dopo 15 cicli). Qui il nome e il verso del reset sono
riconosciuti, ma il tratto senza reset resta troppo corto. Lo voto ALTO come quei due giri: il guscio dà valori diversi
dal chip senza fermarsi, il chip è un chip del repository con un contatore più lungo, e il banco è normale.

## Confermati (provati da me)

- `prova_vecchio.sh` del commit, rifatta da zero in `rev-g12-est13/vecchio`: `esito: 0`, 6 min 44 s. Le prove
  controllano il messaggio giusto, non solo un'uscita diversa da 0: `reset_ni` si ferma nella corsa "reset attivi
  bassi" al ciclo 27, `reset_axi` nella corsa "aresetn basso, sw_rst alto" al ciclo 19, `tagliato` al ciclo 3,
  `caso_pieno` al ciclo 5, `mem_fuori` con `--accetta-rapporto` al ciclo 9; `generato` dice "SOLO SULLE USCITE".
- Il guscio contro il chip, fuori dalle prove del repository:
  - `c/op.v`: operazioni larghe, cioè sottrazione e `&~` su 40 bit, prodotto 40x40 su 80 bit, `<<` e `>>` di una
    quantità variabile fino a 127, `>>>` con il segno, confronti con e senza segno, riduzioni, ripetizioni, `+:`
    dentro il vettore, prodotto con il segno su 48 bit. Banco a xorshift, 3000 cicli: tracce uguali. Il confronto
    passa, 100% stretto.
  - `c/mm.v`: memoria da 16 parole scritta a byte, registro a 4 parole letto e scritto nello stesso ciclo, contatore.
    Tracce uguali su 3000 cicli, con F = 1 e con F = 2.
  - `c/it.v`: porte `byte`, `shortint`, `integer`, `int` e `[3:3]`. Il guscio scrive `signed [7:0]`, `signed [15:0]`,
    `signed [31:0]` e `[3:3]`. Tracce uguali, anche i nomi gerarchici e `dut.q < 0`.
  - `c/un.v`: ingressi che il chip non usa e un'uscita costante. Il guscio viene scritto.
  - `c/sm.v` con due banchi che scrivono l'ingresso con `=` allo stesso fronte (`@(posedge clk); d = d + 1` in un
    `initial`, e `always @(posedge clk) d = d + 1`): tracce uguali fra chip e guscio in Verilator 5.054.
- Fermate giuste, con un messaggio: `negedge clk` (`c/ng.v`, "il clock non è un ingresso del modulo"), `q <= #1 ...`
  (`c/dl.v`, `llhd.prb`), `$readmemh` dentro il chip (`rm/rmh.v`), memoria messa a un valore con un `for`
  nell'`initial` (`rm/mi.v`, Q4), latch (`c/lt.v`, `llhd.prb`). Sono tutte fermate del convertitore, non errori del
  guscio.
- La divisione: `legalizza.py` r. 21 la mette fra le operazioni non supportate, quindi non c'è un modo diverso di
  dividere per zero fra interprete e motore.

## Aperti

- Non ho rifatto tutto `rifai_g12.sh`, come chiesto (l'ho letto in `g12r15`: 8 passi su 8, uscita 0, 2.100 s; la somma
  dei tempi torna).
- Simile al rilievo, ma già nei limiti scritti ("ingressi a caso non toccano"): un guasto che si vede solo con un valore
  preciso di un ingresso largo. Un esempio è un decodificatore di indirizzi a 32 bit con un registro a un indirizzo
  fisso: gli ingressi a caso quasi non lo toccano, un banco normale sempre. Non l'ho provato con un chip e non lo conto
  come rilievo.

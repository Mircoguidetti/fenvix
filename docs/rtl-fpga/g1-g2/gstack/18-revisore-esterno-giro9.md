# G1-G2, revisore esterno, giro 9 (22/12/2026)

Sono un revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda, non le
conclusioni di chi ha scritto il codice; non ho letto la revisione gstack del giro 9 (`17-review-giro9.md`). Ho
rivisto `lab/rtl-fpga/g1-g2/` al commit 7981ade9 (nessuna differenza nella cartella e in `fase1`, `fase2` rispetto a
HEAD, `git diff 7981ade9 --stat`), con attenzione a `genera.py`, `programma.py`, `guscio_comune.cpp`,
`prova_vecchio.sh` e `RISULTATI.md`.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g12-est9/`:
- `prova.sh NOME CHIP TOP BANCO` genera il guscio con `genera.py --verilog`, costruisce con Verilator 5.054 il chip e
  il guscio con lo stesso banco e le stesse opzioni di `prova_vecchio.sh` (`--binary --x-initial 0 --x-assign 0`) e
  confronta le tracce (`cmp`);
- chip e banchi in `c/`, risultati in `o/NOME/` (`genera.log`, `t-rtl.txt`, `t-gus.txt`, `c-rtl.log`, `c-gus.log`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO. Tutti e due provati (sotto).

## Rilievi

### A1 (ALTO): una lettura o una scrittura di un bit di un vettore con un indice che può uscire dà valori diversi dal chip, in silenzio

Il convertitore accetta il chip e il rapporto non ha avvisi ("rapporto del convertitore: niente che vada diverso"),
quindi `genera.py` fa il guscio senza messaggi. Il guscio poi dà valori diversi dal chip in Verilator.

Prova 1, lettura (`c/z8.v`, banco `c/tbz.sv`, porte `d[7:0]`, `q[7:0]`):

```
always @(posedge clk) q <= {4'b0, d[d[3:0]]};
```

`./prova.sh z8b c/z8.v c c/tbz.sv` → `genera rc=0`, `rapporto del convertitore: niente che vada diverso`,
`TRACCE DIVERSE`. Prima riga diversa:

```
fronte 13: d=6b indice=11 -> q dopo il fronte: 01   (chip in Verilator)
fronte 13: d=6b indice=11 -> q dopo il fronte: 00   (guscio)
```

Su 41 fronti, 5 sono diversi (fronti 13, 20, 25, 29, 34: indici 11, 12, 15, 11, 14). Il calcolo: Verilator tronca
l'indice (11 & 7 = 3, bit 3 di 0x6b = 1); il FNX-IR (`o/z8/gen/c.fnx`) fa `shru 8 d {0000, d[3:0]}` e prende il
bit 0, cioè 0 per ogni indice da 8 in su. Per lo standard (IEEE 1800 §11.5.1) il valore sarebbe X: tre risultati
diversi.

Lo stesso con altre forme, tutte con `genera rc=0` e nessun avviso:
- `c/w3.v` (`wire [3:0] i = d[7:4]; q <= {7'b0, d[i]}`): fronte 17, d=87, chip 01, guscio 00;
- `c/w4.v` (`q <= d[d[3:0] -: 3]`, selezione tutta fuori): fronte 4, d=2c, indice 12, chip 03, guscio 00;
- `c/w5.v` (lettura di un registro interno, `q <= {7'b0, r[d[3:0]]}`): fronte 13, chip 01, guscio 00.

Prova 2, scrittura (`c/w6.v`, banco `c/tbz2.sv`, che cambia anche `en`):

```
always @(posedge clk) q[d[3:0]] <= en;
```

`./prova.sh w6b c/w6.v c c/tbz2.sv` → `genera rc=0`, nessun avviso, `TRACCE DIVERSE`:

```
fronte 2: d=1e indice=14 en=0 -> q dopo il fronte: 80   (chip in Verilator)
fronte 2: d=1e indice=14 en=0 -> q dopo il fronte: 00   (guscio)
fronte 3: d=25 indice=5  en=1 -> q dopo il fronte: a0 / 20
```

Il calcolo: prima del fronte q = 80. Per lo standard la scrittura fuori misura non scrive niente (80). Verilator
scrive il bit 14 & 7 = 6 (vale già 0: 80). Il FNX-IR (`o/w6b/gen/c.fnx`) porta l'indice a 7
(`mux 3 %7 %8 %9`, con %9 = 7 quando d[3] = 1) e scrive 0 nel bit 7: 00. Da lì in poi il guscio resta diverso.

Questo è proprio l'esempio della regola H6-bis del convertitore (`fase1/fnxir/converti.py` r. 507-509: "`q[c] <=
...` con q di 8 bit e c di 4 ... tre risultati diversi ... Si ferma"), ma con l'indice preso come pezzo di una porta
(`d[3:0]`) la regola non scatta. Con l'indice in un filo (`c/w7.v`, `wire [3:0] c4 = d[3:0]; q[c4] <= en`) si ferma
("H6-bis ... indice fino a 15"). Una memoria letta fuori misura si ferma anche lei (`c/x11.v`, avviso H6-ter).
Quindi per gli array la protezione c'è, per i bit di un vettore no.

Perché è un errore di G1-G2 e non solo del convertitore: il contratto `docs/rtl-fpga/contratti/FNX-IR.md` r. 181-191
dice che le letture fuori misura le prende **il confronto con Verilator** della fase 1, non il convertitore ("se
CIRCT sceglie un altro valore il confronto si ferma"; "si fermano `-:` in parte fuori sotto (n = 0..2) e le selezioni
tutte fuori"). `RISULTATI.md` r. 160-162 dice lo stesso ("Nella fase 1 queste differenze le prendeva il confronto con
Verilator; dietro il guscio quel confronto non c'è") ma la correzione del giro 8 guarda solo il rapporto del
convertitore, dove queste differenze non sono scritte. `RISULTATI.md` non ha nessun limite su letture o scritture di
bit fuori misura (`grep -n "fuori misura\|full_case" RISULTATI.md genera.py`: niente). Il "Risultato in breve" ("il
guscio generato dà le stesse uscite del chip simulato da Verilator a ogni ciclo", per i chip con un clock e senza reset
asincrono) non è vero per questi chip. È la stessa classe dell'ALTO del giro 8 (memoria con indice più largo: chip
`a8`, guscio `af`), su un costrutto comune (`vec[sel]` con `sel` più largo del necessario).

### A2 (MEDIO): `unique case`, `priority case`, `unique if` e `// synopsys full_case parallel_case` nel chip si perdono: il chip si ferma, il guscio va avanti

`RISULTATI.md` r. 169-170: "`$display`, `$finish` e le asserzioni immediate li ferma già il convertitore". Per le
asserzioni scritte è vero (le ho provate: `assert`, `assert ... else $fatal`, `assume`, `$error` in un blocco con
fronte, `assert` in `always_comb`, `c/a1.sv`-`c/a5.sv`: tutte fermano il convertitore). Ma le asserzioni implicite no.
Esempio `c/x3.sv`:

```
always @(posedge clk) unique case (d[1:0]) 2'd0: q <= 8'h11; 2'd1: q <= 8'h22; endcase
```

`./prova.sh x3 c/x3.sv c c/tbz.sv` → `genera rc=0`, `rapporto del convertitore: niente che vada diverso`. Il chip in
Verilator: `rtl rc=1`, `[15] %Error: x3.sv:4: Assertion failed in tb.dut: unique case, but none matched for '2'h3'`.
Il guscio: `gus rc=0`, 41 fronti, nessun messaggio. Lo stesso con `priority case` (`c/x4.sv`: "priority case, but
non-match found"), `// synopsys full_case parallel_case` (`c/x5.v`) e `unique if` (`c/x7.sv`, fermato al tempo 5).
`unique0 case` (`c/x8.sv`) non ha asserzione e dà tracce uguali.

Un banco che con il chip in Verilator fallisce passa con il guscio, come per le asserzioni concorrenti del giro 8
(`chip/sva.sv`). Voto MEDIO e non ALTO perché le uscite non sono diverse (il guscio tiene q come vuole lo standard
quando nessun ramo vale) e perché per lo standard una violazione di `unique`/`priority` è un messaggio, non
necessariamente una fermata (IEEE 1800 §12.4.2, §12.5.3); ma la frase di `RISULTATI.md` è incompleta, e in Verilator
l'esito del banco cambia senza un messaggio di `genera.py`.

## Confermati (provati da me)

- `prova_vecchio.sh` al commit 7981ade9 rifatto da me: `esito: 0` in 3 min 51 s (`/home/claude/agw/rev-g12-est9/vecchio.out`);
  ho letto i controlli in fondo allo script: ogni riga dichiarata in `RISULTATI.md` (bl, bl_corpo, bl_sempre,
  bl_ombra, bl_funzione, bl_xref, ar, ar_xref, mem_fuori, sva, scrivi, scrivi0, scrivik, pos, tipi, vecchio) ha un
  controllo che fa uscire con 1 se il guasto non è preso.
- Fronti diversi dal fronte di salita, tutti fermati dal convertitore con un messaggio: `negedge` (`c/c1.v`),
  `posedge or negedge` dello stesso clock (`c/c2.v`), `@(negedge clk)` nel corpo (`c/c3.v`), clock invertito verso un
  sottomodulo (`c/c4.v`), `edge` (`c/c6.sv`), un blocco `posedge` e uno `negedge` (`c/c7.v`), ritardo `<= #2`
  (`c/c8.v`), `iff` (`c/c9.sv`), due attese nel corpo (`c/t1.v`), `repeat` (`c/t5.v`), latch (`c/t2.v`, `c/t6.sv`).
  Clock letto come dato (`c/c5.v`) e `initial forever @(posedge clk)` con `<=` (`c/t4.v`): tracce uguali.
- Uscite scritte con `=` dentro un sottomodulo, con `assign q = u.r`, con `assign q = r` e da un array
  (`c/u1.v`-`c/u4.v`): il convertitore si ferma (Q5), quindi nessun caso di `uscite_bloccanti` resta scoperto lì.
- Porte `byte`, `shortint`, `int`, `integer` (con segno implicito) collegate a fili più larghi (`c/s1.sv`, `c/tbs.sv`):
  il guscio le dichiara `signed`, tracce uguali.
- Registro di uscita sempre scritto con una costante, con e senza valore iniziale (`c/k1.v`, `c/k2.v`, `c/k3.v`): resta
  un registro nel FNX-IR, tracce uguali anche prima del primo fronte.
- Fronte del clock al tempo 0 dal banco (`c/tb0.sv`, `c/tb0b.sv` con `#0`): tracce uguali in Verilator.
- `'bx` e `full_case` senza asserzione (`c/x1.v`, `c/x2.v`, `c/x6.v`, `c/x9.v`, `c/x10.v`): tracce uguali; divisione e
  resto (`c/z1.v`-`c/z3.v`) e `**` (`c/z7.v`) fermati con un messaggio; spostamenti e `+:` in parte fuori (`c/z4.v`,
  `c/z5.v`, `c/z6.v`): tracce uguali.

## Aperti

- Non ho rifatto `rifai_g12.sh` intero (37 min: più del limite di 10 minuti di un comando in primo piano e di
  30 minuti di uno in fondo); ho rifatto `prova_vecchio.sh`.
- Non ho cercato perché H6-bis non scatta con `q[d[3:0]]` (probabilmente Verilator unisce i due tagli dell'indice e
  la regola vede 3 bit): la prova del rilievo è la traccia, non la causa.

## Cosa suggerisco (non fatto)

- A1: con `--verilog`, cercare nell'albero di Verilator ogni selezione di bit o di pezzo (lettura e scrittura) con
  un indice variabile che può uscire dal vettore, e fermare `genera.py` come per gli avvisi H6 (o con
  `--accetta-rapporto`); oppure scriverlo fra i limiti con il controesempio. Aggiungere `c/z8.v` e `c/w6.v` alle prove.
- A2: fermare `genera.py` (o scriverlo) sui `unique`/`priority`/`full_case` dell'albero di Verilator, e correggere la
  frase r. 169-170.

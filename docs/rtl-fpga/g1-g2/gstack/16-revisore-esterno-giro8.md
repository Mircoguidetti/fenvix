# G1-G2, revisore esterno, giro 8 (22/12/2026)

Sono un revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda, non le
conclusioni di chi ha scritto il codice; non ho letto la revisione gstack del giro 8 (`15-review-giro8.md`). Ho
rivisto `lab/rtl-fpga/g1-g2/` al commit 5cb45ce3 (la cartella è uguale in HEAD f6a48324, `git diff --stat`), con
attenzione a `genera.py`, `programma.py`, `guscio_comune.cpp`, `nomi.cpp`, `prova_vecchio.sh`, `prova_x.sh` e
`RISULTATI.md`.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g12-est8/`:
- `prova.sh NOME CHIP BANCO TOP` genera il guscio con `genera.py --verilog`, poi costruisce con Verilator 5.054 il
  chip e il guscio con lo stesso banco e le stesse opzioni di `prova_vecchio.sh` (`--binary --x-initial 0
  --x-assign 0`), e confronta le tracce;
- `c/rap.py TOP FILE` stampa il rapporto del convertitore (`converti.converti_testo`, scartate e avvisi);
- chip e banchi in `c/`, risultati in `o/`.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO

0 CRITICO, 2 ALTO, 0 MEDIO, 1 BASSO. Tutti sono provati (prove sotto).

I due ALTI hanno la stessa causa. Il convertitore della fase 1 accetta due cose che nel chip vanno in un altro modo,
e lo scrive nel suo rapporto (`scartate` e `avvisi`). Ma `programma.py` r. 30 butta via quel rapporto
(`f, _r = converti.converti_testo(testo, 'verilog')`). Così `genera.py` scrive il guscio senza nessun messaggio, né nel
resoconto né nel modulo. Nella fase 1 il banco di confronto con Verilator prendeva queste differenze
(`docs/rtl-fpga/contratti/FNX-IR.md` r. 92-97: "il banco lo ferma come differenza"). Dietro il guscio quel confronto
non c'è: il banco del cliente vede solo il guscio.

## Rilievi

### A1 (ALTO). Una scrittura in memoria con un indice più largo della memoria: il guscio dà valori diversi dal chip, senza messaggio

- **Cosa succede.** Prendiamo una memoria di 8 parole scritta con un indice di 4 bit (`mem[wa] <= d`, con `wa` di 4
  bit). Per lo standard, una scrittura con un indice fuori misura (8-15) non fa niente (IEEE 1800 §7.4.6). Verilator
  5.054 qui la porta su `wa` modulo 8. Il convertitore segue CIRCT, che la porta su un altro indirizzo valido. Il
  convertitore lo sa e lo scrive come avviso H6: "memoria mem: scrittura con un indice Verilog più largo della
  memoria, ristretto da CIRCT: fuori misura il Verilog ignora la scrittura, CIRCT la porta su un indirizzo valido,
  quindi può differire da Verilator (H6)". `genera.py` non lo dice e scrive il guscio.
- **Prova.** Chip `c/mw.v`, banco `c/tbmw.sv`: 8 scritture in 0-7, poi solo indirizzi 8-15 e letture di 0-7.
  `CICLI=40 ./prova.sh mw c/mw.v c/tbmw.sv mw` dà `genera rc=0`, `rtl rc=0`, `gus rc=0`, e la traccia è **DIVERSA**
  dalla riga 18:

  | riga | chip (Verilator) | guscio |
  | --- | --- | --- |
  | 18 | `18 9 1 b1 a8` | `18 9 1 b1 af` |
  | 19 | `19 a 2 b2 a9` | `19 a 2 b2 11` |
  | 26 | `26 9 1 b9 b0` | `26 9 1 b9 b7` |

  Un simulatore che segue lo standard darebbe ancora un terzo valore (la memoria resta `10..17`).
  `o/mw/gen/guscio_mw.txt` non ha nessun avviso. `c/rap.py mw c/mw.v` stampa
  `'avvisi': ['memoria mem: scrittura con un indice Verilog più largo della memoria, ristretto da CIRCT: ...']`.
- **Perché ALTO.** È un chip legale. Una memoria piccola indicizzata da un registro o da un indirizzo più largo è una
  forma comune, e scrivere fuori misura è proprio il tipo di errore che un banco cerca. È la stessa classe del rilievo
  ALTO del giro 7 (reset asincrono interno): il convertitore accetta una forma con un comportamento diverso, e
  `genera.py` non si ferma. `RISULTATI.md` non ne parla (nessuna riga con H6, "fuori misura", "avvisi" o "indice").
- **Casi vicini (provati, non sono rilievi).** `c/mw5.v` (6 parole, indice di 3 bit senza controllo) e `c/mw6.v` (con
  il controllo nella logica) danno lo stesso avviso H6 ("indice a 3 bit su 6 elementi, può uscire"), ma la traccia è
  UGUALE al chip. Se `genera.py` si ferma su ogni avviso, si ferma anche su chip normali come questi (è permesso, ma
  va scritto). PicoRV32 non ha avvisi (`c/rap.py picorv32 .../picorv32.v` dà `'avvisi': []`), quindi fermarsi non lo
  tocca.
- **Come si sistema (consiglio).** Tenere il rapporto in `programma.fnx_da_verilog` e, in `genera.py`, fermarsi
  sugli avvisi H6 della scrittura (o su tutti, con un'opzione per andare avanti), oppure almeno scriverli nel
  resoconto e nel modulo. E scrivere il limite in `RISULTATI.md`.

### A2 (ALTO). Un'asserzione SVA dentro il chip si perde: il chip si ferma, il guscio va avanti e passa, senza messaggio

- **Cosa succede.** Il convertitore mette `verif.` fra i dialetti che si possono scartare
  (`fase1/fnxir/converti.py` r. 33, `DIALETTI_SCARTABILI`; r. 2370-2375) e conta le asserzioni concorrenti nelle
  `scartate`. Nel chip l'asserzione è attiva: Verilator la controlla e l'azione `$error` o `$fatal` ferma la corsa.
  Nel guscio non c'è più, e `genera.py` non lo dice.
- **Prova 1.** `c/sy5.sv`: `assert property (@(posedge clk) q != 8'h03) else $error("CHIP sva");` nel modulo top.
  `./prova.sh sy5 c/sy5.sv c/tb1.sv top1` dà `genera rc=0`. Il chip esce con `rtl rc=1`: `[25] %Error: sy5.sv:5:
  Assertion failed in tb.dut: CHIP sva`, poi `Verilog $stop`. Il guscio esce con `gus rc=0`, fa 50 Vcycle e non dà
  nessun messaggio. Traccia: il chip ha 2 righe, il guscio 50.
- **Prova 2.** `c/sy11.sv`: la stessa asserzione, con `$fatal`, in un sotto-modulo `chk` collegato a `q`. Il chip dà
  `rtl rc=1` (`[25] %Fatal: ... Assertion failed in tb.dut.u_chk: CHIP sva sub`), il guscio `gus rc=0` e 50 righe.
  Anche `assume property` (`c/sy9.sv`: chip rc=1, guscio rc=0) e `cover property` (`c/sy8.sv`) si perdono.
  `c/rap.py` dà `'scartate': {..., 'verif.clocked_assert': 1}` e `{..., 'verif.clocked_assume': 1}`.
- **Perché ALTO.** Le porte del chip hanno gli stessi valori, ma l'esito della corsa no. Il chip fallisce e il guscio
  passa, senza una riga. Per un prodotto che fa girare i banchi dei clienti è il caso peggiore: un test che dovrebbe
  fallire passa. Le asserzioni dentro l'RTL (anche sotto `ifndef SYNTHESIS`) sono comuni. Il piano le mette in U4
  (`PIANO-v4.md` r. 517: "restano solo quelle sulle porte, le altre si elencano"), ma oggi `genera.py` non le elenca.
  `RISULTATI.md` non le nomina (nessuna riga con assert, SVA o property).
- **Casi vicini (provati, non sono rilievi).** Un'asserzione immediata o un `$display`, `$error`, `$finish`, `$fatal`
  in un `always` (`c/sy1`-`sy4`, `sy6`, `sy7`, `sy10`) fermano il convertitore con un messaggio ("resta llhd.process",
  "llhd.prb").
- **Come si sistema (consiglio).** Se il rapporto ha delle scartate `verif.*` (o `sim.*`), `genera.py` si ferma, o le
  elenca nel resoconto e nel modulo (come dice U4). E il limite va scritto in `RISULTATI.md`.

### B1 (BASSO). `prova_x.sh` passa anche se una copia rotta non si costruisce, e allora non prova nessuna delle due

- **Cosa succede.** In `prova_x.sh` il ciclo `for v in giusto senza-x senza-maschera; do ... done | tee` gira in una
  sotto-shell. Se una copia rotta non si costruisce, `exit 1` esce solo dalla sotto-shell: la copia dopo non gira
  nemmeno. Il controllo finale cerca solo una riga `^senza-.*: uscita 0;`, che non c'è, quindi la prova dà `esito: 0`.
- **Prova.** Ho fatto una copia di `g1-g2` in `/home/claude/agw/rev-g12-est8/copia/` e nel `sed` della copia
  `senza-x` ho messo una parola che non si compila (`... & mask) SBAGLIO;`). `bash prova_x.sh .../xrotto 3000` dà:
  `giusto: uscita 0; ...`, `senza-x: costruzione fallita`, `esito: 0`, uscita 0. `senza-maschera` non è mai partita.
- **Perché BASSO.** Oggi le due copie rotte si costruiscono, e sono prese davvero (`g12r9/x/prova_x.txt`: `senza-x:
  uscita 1; ciclo 3`, `senza-maschera: uscita 1; ciclo 0`). Diventa un falso "preso" solo se in futuro
  `guscio_comune.cpp` cambia in un modo che rompe la costruzione della copia. Per sistemarlo basta mettere `esito=1`
  quando una costruzione fallisce, fuori dalla sotto-shell (o controllare che ci siano le due righe
  `senza-...: uscita [1-9]`).

## Confermati (provati da me)

- `prova_vecchio.sh` rifatta (3.000 cicli, `/home/claude/agw/rev-g12-est8/vecchio`): esce con 0, e
  `prova_vecchio.txt` è **identico byte per byte** alla parte `--- prova_vecchio` di
  `risultati/risultato-rifai.txt`. Quel file è uguale a `/home/claude/agw/g12r9/risultato.txt` (`diff`).
- I numeri di "Rifatto da zero" e "Tempo" tornano: 371 + 409 + 66 + 95 + 45 + 49 + 214 + 739 = 1.988 s; 105 + 60 +
  90 + 30 + 75 + 45 + 65 + 43 + 45 + 60 = 618 min (circa 10 h 20 min), cioè 10,3 h su 11 h, il 94%. Ho letto i
  risultati di PicoRV32 in `g12r9/pico/prova_pico.txt`: impronte `05a0b1b32028b015` e `232cf090af3908ad`, rotto
  `5ecfc5aeca77d195`, UVM 0 errori con impronta `68aff4b0567ced7e`, 91 scambi: come in `RISULTATI.md`.
- Le prove di `prova_vecchio.sh` prendono i guasti che dicono, e ogni caso ha il suo controllo su `esito`:
  - `ar`: codice di uscita e messaggio "più di un fronte";
  - `bl_ombra`: `grep` di `[]`, quindi è presa una `uscite_bloccanti` che conta tutte le scritture;
  - `bl_corpo`, `bl_sempre`, `bl_funzione`: `grep` di `['q']`;
  - `pos`: `cmp`;
  - `senza-inizio`: il `sed` controlla che ci siano 4 righe cambiate.
- In questi casi nuovi il guscio è UGUALE al chip, ciclo per ciclo:
  - `q++` e `q += 1` nel blocco con il fronte (`pp1`, `pp2`), visti come `=`: `['q']`;
  - `initial forever begin @(posedge clk); q <= ...; end` (`if2`) e una variabile locale del blocco scritta con `=` e
    poi `q <= t + 1` (`if3`), visti come `<=`: `[]`;
  - porte `byte`, `shortint`, `int`, `integer`, collegate a fili di 48 bit e lette con `dut.q < 0` (`it`): segno e
    larghezze giusti;
  - porte con intervalli negativi (`[3:-4]`, `[0:-3]`) e larghezza da parametro (`ng`), con `$left`, `$right` e
    `dut.r[-3]`;
  - `$countones`, `$onehot`, `$onehot0`, `$isunknown` nella logica (`sf3`-`sf5`);
  - `'bx` assegnato in un `case` o in un `if` (`xa`, `xb`): 0 nei due;
  - memoria di 6 parole scritta fuori misura con un indice di 3 bit, con e senza controllo (`mw5`, `mw6`).
- Il guscio non si costruisce (quindi nessun valore sbagliato) con `#(.INC(3))`, `#(3)` e `defparam dut.INC = 3` su
  un chip con parametro (`%Error-PINNOTFOUND`, anche con `-Wno-fatal`): `RISULTATI.md` dice il vero ("un `#(...)`
  nell'istanza non si costruisce").
- Il convertitore si ferma con un messaggio (quindi nessun guscio sbagliato) su:
  - `initial` con fronti senza `forever` (`a`, `a2`) e due attese nello stesso `always` (`b`);
  - due clock e clock generati o invertiti (`c`, `dd`, `e`, `f`, `nv`), `posedge` e `negedge` dello stesso clock,
    `edge`, `posedge clk or posedge d[0]` (`be1`-`be3`), reset asincrono da un filo (`be4`);
  - `=` e `<=` sulla stessa uscita nello stesso blocco (`mx`, `if1`);
  - un registro scritto con `=` e letto da `always @*`, `always_comb`, `assign`, `wire q = r` o da una concatenazione
    (`cm1`-`cm5`);
  - variabile statica in una funzione (`st`), funzione che scrive variabili del modulo (`fw`, `fw2`), task che aspetta
    un fronte (`tw`), task con `ref` (`pp3`, `pp4`);
  - `initial q = d`, `$random`, due scritture in un `initial`, `for` in un `initial` (`in1`-`in5`);
  - `$random`, `$urandom`, `$time` nella logica (`sf1`, `sf2`, `sf6`).

## Aperti (non sono rilievi)

- Non ho cercato altre operazioni che il convertitore scarta o accetta con un avviso, oltre a `verif.*` e agli avvisi
  H6 e H6-ter. H6-ter è la lettura di un array con un indice che può uscire: nel Verilog è X. Non l'ho provato a parte,
  ma ha la stessa causa (il rapporto buttato via). Il consiglio di A1 e A2 la copre.

## Riassunto per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 2 | A1: una scrittura in memoria con un indice più largo della memoria dà valori diversi dal chip senza messaggio (`mw`: riga 18 chip `a8`, guscio `af`); il convertitore lo scrive come avviso H6 ma `programma.py` r. 30 butta via il rapporto. A2: un'asserzione SVA nel chip (`assert`/`assume property`) si perde: il chip si ferma con `Assertion failed` (rc 1), il guscio passa (rc 0) senza messaggio (`sy5`, `sy9`, `sy11`); `verif.*` è fra le scartate del rapporto buttato via |
| MEDIO | 0 | |
| BASSO | 1 | B1: `prova_x.sh` dà `esito: 0` se una copia rotta non si costruisce, e allora la seconda non gira (provato su una copia) |

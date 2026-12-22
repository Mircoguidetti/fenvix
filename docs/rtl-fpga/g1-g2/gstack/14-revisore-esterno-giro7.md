# G1-G2, revisore esterno, giro 7 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda, senza le conclusioni
di chi ha scritto il codice. Ho rivisto `lab/rtl-fpga/g1-g2/` al commit 83ce592e: `genera.py`, `guscio_comune.cpp`,
`prova_vecchio.sh`, `RISULTATI.md`, e anche le altre prove.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g12-est7/`:
- `s/prova.sh LAV TOP CHIP BANCO [CICLI]` genera il guscio con `genera.py --verilog`, poi costruisce il chip e il
  guscio con Verilator 5.054, con lo stesso banco e le stesse opzioni di `prova_vecchio.sh` (`--binary --x-initial 0
  --x-assign 0`), e confronta le righe stampate (la stessa prova del revisore del giro 6);
- chip e banchi in `c/`, risultati in `o/`.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO. Tutti sono provati (prove sotto).

## Rilievi

### A1 (ALTO). Un chip con un reset asincrono su un registro interno passa senza messaggio, e il guscio dà valori diversi dal chip

- **Cosa succede.** Il convertitore v0 accetta il reset asincrono (attivo alto, preso da una porta, valore costante:
  forma S8c-bis, `fase1/fnxir/converti.py` r. 1715-1740 e 1781-1794). Nel FNX-IR v0 il reset diventa un `mux` letto
  solo al fronte del clock (`%3 = mux 8 %0 %2 %1`). Se l'uscita è proprio il registro con il reset, `genera.py` la
  ferma come G3 (lo avevano visto i giri 3 e 5). Ma se il registro con il reset è **interno** e l'uscita è un
  registro normale che lo copia, l'uscita è `out q %r` e `genera.py` scrive il guscio con uscita 0, senza nessun
  avviso, né nel resoconto né nel modulo. Il guscio legge `rst` solo al fronte del clock: un impulso di reset che non
  copre nessun fronte (prima che il clock parta, o più corto di un periodo) nel chip mette il registro al valore di
  reset, nel guscio non succede niente.
- **Prova 1 (reset prima che il clock parta).** `c/ar3.v`:
  ```
  always @(posedge clk or posedge rst)
    if (rst) cnt <= 8'h10;
    else cnt <= cnt + 8'd1;
  always @(posedge clk) q <= cnt;
  ```
  banco `c/tb_ar3.sv`: `initial begin #1 rst = 1; #2 rst = 0; end`, clock `always #5`, primo fronte al tempo 5;
  nessuna corsa (il reset non tocca nessun fronte).
  - Comando: `bash s/prova.sh o/ar3 ar3 c/ar3.v c/tb_ar3.sv 5`
  - `genera.py` esce con 0; resoconto `o/ar3/gen/guscio_ar3.txt`: "uscite a registro 1", nessuna parola sul reset.
  - FNX-IR (`o/ar3/gen/ar3.fnx`): `in %0 rst 1`, `%3 = mux 8 %0 %2 %1`, `next %4 %3`, `out q %4`.
  - Chip: `1 q 10`, `2 q 11`, `3 q 12`, `4 q 13`, `5 q 14`.
  - Guscio: `1 q 00`, `2 q 01`, `3 q 02`, `4 q 03`, `5 q 04`. Esce con 0, senza messaggio: 5 righe su 5 diverse.
- **Prova 2 (impulso corto a metà corsa).** `c/ar2.v` (stessa forma, reset a 0), banco `c/tb_ar2.sv` con
  `#32 rst = 1; #2 rst = 0;` (fronti a 25 e 35, l'impulso non ne tocca nessuno).
  - Comando: `bash s/prova.sh o/ar2 ar2 c/ar2.v c/tb_ar2.sv 8`
  - Chip dal ciclo 4: `00 04 09 0f 16`; guscio: `06 0a 0f 15 1c`. Esce con 0, senza messaggio.
- **Il testo di `RISULTATI.md` e di `genera.py` qui non è vero.**
  - `genera.py` r. 13-14: "Più clock e reset asincrono (FNX-IR v2 di N5) non qui". Ma il reset asincrono arriva
    anche come FNX-IR v0, dal convertitore della fase 1 che `genera.py --verilog` usa, e `genera.py` non lo ferma.
  - `RISULTATI.md` r. 265-270 (dipendenza 3) spiega il reset asincrono con l'adder: "l'uscita non è un registro ...
    Quindi è G3". Vale solo quando l'uscita è il registro con il reset (`c/ar.v`: `genera.py` si ferma, "1 uscite non
    sono registri né costanti ... q"). Con il registro interno no (prove 1 e 2).
  - `RISULTATI.md` r. 58: "Sì, G1 e G2 funzionano sui chip con un clock: il guscio generato dà le stesse uscite del
    chip". `ar3` ha un solo clock, e le uscite non sono le stesse.
  - I revisori dei giri 3 e 5 avevano scritto "reset asincrono: si ferma con un messaggio", ma avevano provato solo
    il reset sull'uscita stessa.
- **Perché ALTO e non MEDIO.** È il patto del guscio ("le stesse uscite, o una fermata con un messaggio") che non
  tiene, su un costrutto molto comune nei chip veri (reset asincrono attivo alto), con un banco semplice e legale.
  Serve solo un impulso di reset che non copre un fronte del clock: per esempio il reset dato prima di far partire il
  clock.
- **Correzione proposta.** In `genera.py`, fermarsi se il chip ha un registro con reset asincrono. Si vede nell'albero
  di Verilator che `genera.py` già legge: un `ALWAYS` con due o più `SENITEM` a fronte su segnali diversi. Oppure il
  convertitore può dire quali registri sono S8c-bis (`reg_asincroni`). In alternativa, il guscio può scrivere da solo
  il valore di reset nel motore a ogni fronte del reset (G2 sa scrivere i registri). Poi aggiungere `ar3` e `ar2` alle
  prove, e correggere le frasi sopra.

### B1 (BASSO). Con `--senza` l'uscita lasciata a X in Verilator vale 0, e il banco non lo vede

- **Prova:** `GENOPT="--senza q" bash s/prova.sh o/ar-senza ar c/ar.v c/tb_ar.sv 5`. Il guscio ha
  `assign q = 'x;`. Chip: `01 03 06`; guscio: `00 00 00`. Esce con 0, senza messaggio.
- `RISULTATI.md` r. 263-264 dice: "Il guscio di G1 le ferma o le lascia a X: non le dà mai sbagliate in silenzio".
  In un simulatore a 2 stati (Verilator, l'unico usato qui) la X diventa 0, quindi il banco legge 0 senza saperlo.
- **Perché BASSO:** `--senza` lo chiede chi usa il guscio, ed è scritto nell'intestazione del modulo generato.
  Basta aggiungere alla frase "in un simulatore a 2 stati, come Verilator, X vale 0".

### B2 (BASSO). Un chip che il compilatore della fase 2 non sa fare ferma `genera.py` con un traceback Python, non con un messaggio

- **Prova:** `c/ops.v` nella prima versione (con `a / b` e `a % b`). `o/ops/genera.log` finisce con
  `legalizza.ErroreLegalizza: %11 = divu: divisione e resto non supportati in v1`, dopo il traceback da
  `genera.py` r. 385 (`PR.prepara`). `genera.py` prende `ErroreGuscio` e gli errori del convertitore (r. 426-431),
  ma non quelli del compilatore.
- **Perché BASSO:** si ferma, e l'ultima riga dice il motivo; non è mai un valore sbagliato. Basta prendere anche gli
  errori di `PR.prepara` e scriverli come messaggio.

## Confermati (provati da me)

- `prova_vecchio.sh` rifatta (3.000 cicli, 198 s): esce con 0, e tutte le righe sono come in `RISULTATI.md`:
  - `t0 5a 81`, `t1 5a 81 3c fd`; `senza-inizio` e `scrivi0-gus` si fermano al tempo 0; `scrivik-gus` e
    `scrivi-gus` si fermano con il messaggio;
  - `bl`, `bl_corpo`, `bl_sempre`: "cambiano con =: ['q']", riga 4 `4 04 06 06`, guscio uguale al chip;
    `bl_ombra`: "[]", riga 4 `4 04 09 09`, uguale al chip; `bl-intervalli` diversa dalla riga 1.
- `prova_pico.sh` rifatta (13 min 24 s): esce con 0, con gli stessi numeri di `RISULTATI.md`: `.fnxm` 924658ef…,
  91 scambi, `tutto` 05a0b1b32028b015, `altre` 232cf090af3908ad, guscio rotto 5ecfc5aeca77d195, ritardo preso dal
  banco ("G0 base: ERRORE"), UVM 0 errori con impronta 68aff4b0567ced7e.
- Le prove prendono i guasti che dicono. In `prova_vecchio.sh` ogni caso ha un controllo che mette `esito=1`: il
  resoconto con `['q']` o `[]`, `cmp` della traccia, il codice di uscita e il messaggio. Una `uscite_bloccanti` che non
  vede il fronte nel corpo dà `[]` per `bl_corpo` e `bl_sempre`; una che guarda i nomi dà `['q']` per `bl_ombra`. Tutte
  e due sono prese dal `grep` del resoconto, e la traccia con `<=` è diversa (`bl-intervalli`).
- La somma dei tempi in "Rifatto da zero" torna: 423 + 412 + 57 + 101 + 51 + 51 + 203 + 775 = 2.073 s, come in
  `risultati/risultato-rifai.txt`. Le righe citate di `g12r6/pico-2/gen/picorv32.fnx` (2297, 2300, 2302; `%168`,
  `%2137`) sono come scritte.
- Guscio uguale al chip, ciclo per ciclo, in questi casi nuovi:
  - porte alla vecchia maniera con l'intestazione `(q2, clk, q1, d2, d1)`, dichiarazioni in un altro ordine e banco per
    posizione (`ord`);
  - porte `signed` su `output` più `reg signed` e su `wire signed` collegati a fili più larghi, con `dut.q < 0` (`so`);
  - valore iniziale negativo (`ni`: `8'hfd`);
  - nomi di porta con `$` (`dol`);
  - tre uscite a registro con la stessa logica, anche con `--F 2` (`dup`);
  - un registro con un valore iniziale che al fronte prende un'altra costante, e uno senza valore iniziale (`k1`);
  - un ingresso non usato e un'uscita costante (`un`);
  - il clock usato anche come dato (`cd`);
  - una variabile locale di un blocco con il nome di un registro del modulo (`nm`);
  - spostamenti, `>>>`, confronti con segno e prodotto su 2.000 cicli a caso (`ops`, seconda versione);
  - tre banchi con il clock che sale al tempo 0 (`reg clk = 1`, `initial clk = 1`, `#0 clk = 1`: `t1`, `t2`, `t3`).
- Il convertitore si ferma con un messaggio (quindi nessun guscio sbagliato) su:
  - `negedge`, `<= #2`, `#2` nel corpo, `assign #1`;
  - `$readmemh`, memoria riempita con un `for`;
  - `always @(clk) if (clk)`, con `=` e con `<=`;
  - un'uscita scritta con `=` in un sotto-modulo (anche per posizione), o in un `initial` che ha anche un fronte;
  - `iff`, un valore di default su una porta d'ingresso, un'uscita senza assegnamento;
  - due registri con lo stesso nome nel FNX-IR (`\u0/q ` e `u0.q`: "registro: nome u0/q ripetuto");
  - `**`.

## Aperti (non sono rilievi)

- Non ho cercato altri costrutti, oltre al reset asincrono, in cui il FNX-IR v0 legge un ingresso solo al fronte
  mentre il chip lo usa fra due fronti. Gli altri che ho provato (latch, ritardi, `always @(clk)`) li ferma il
  convertitore.

## Riassunto per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | A1: con un reset asincrono su un registro interno (forma S8c-bis accettata dal convertitore v0), `genera.py` non si ferma; un impulso di reset che non copre un fronte cambia il chip e non il guscio (`ar3`: chip 10 11 12, guscio 00 01 02; senza messaggio); il testo di `genera.py` r. 13-14 e di `RISULTATI.md` r. 265-270 fa credere che questi chip siano fermati |
| MEDIO | 0 | |
| BASSO | 2 | B1: con `--senza`, in Verilator la X vale 0 e il banco la legge senza saperlo; la frase "non le dà mai sbagliate in silenzio" va precisata. B2: gli errori del compilatore della fase 2 escono come traceback Python, non come messaggio |

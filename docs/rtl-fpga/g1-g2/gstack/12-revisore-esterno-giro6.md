# G1-G2, revisore esterno, giro 6 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude). Ho ricevuto solo i file e la domanda, senza le
conclusioni di chi ha scritto il codice. Ho rivisto `lab/rtl-fpga/g1-g2/` al commit 5921b194: `genera.py`,
`guscio_comune.cpp`, `prova_vecchio.sh`, `RISULTATI.md`, e anche le altre prove.
Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?

Le mie prove sono in `/home/claude/agw/rev-g12-est6/`:
- `s/prova.sh LAV TOP CHIP BANCO [CICLI]` genera il guscio, poi costruisce il chip e il guscio con Verilator 5.054
  con lo stesso banco e le stesse opzioni di `prova_vecchio.sh` (`--x-initial 0 --x-assign 0`), e confronta le uscite
  stampate;
- chip e banchi in `c/`, risultati in `o/`.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO

0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO. Tutti sono provati (prove sotto).

## Rilievi

### A1 (ALTO). Un'uscita scritta con `=` in un blocco che ha il fronte nel corpo non viene riconosciuta: il guscio la scrive con `<=`, e dà valori diversi senza fermarsi

- **Dove:** `genera.py`, `uscite_bloccanti`, ramo `ALWAYS`. Il codice segna un blocco "con fronte" solo se il fronte
  sta nella lista di sensibilità (`sentreep`). Due forme legali hanno il fronte nel corpo:
  - `always begin @(posedge clk); q = q + 1; end`
  - `initial forever @(posedge clk) q = q + 1;`

  In queste forme `sentreep` manca, quindi `a_fronte` resta falso e l'uscita non entra fra quelle "bloccanti". Nel
  guscio diventa `q <= fnx_t_q;`, mentre nel chip cambia con `=`.
- **Il convertitore accetta queste forme e le conosce.** `fase1/fnxir/converti.py` r. 381-382 dice: "il fronte può
  stare nella lista di sensibilità o nel corpo (`always begin @(posedge clk); ... end`, `initial forever
  @(posedge clk) ...`)". Il convertitore cerca i `SENITEM` in tutto il blocco; `genera.py` no.
- **Prova 1: il chip `bl` del repository e il suo banco.** `c/ev/bl.v` è `chip/bl.v` con una sola riga cambiata:
  `always begin @(posedge clk); q = q + 8'd1; end` al posto di `always @(posedge clk) q = q + 8'd1;`. Il banco è
  `banco/tb_bl.sv` del repository: q[0] fa da clock a un'altra istanza e a un processo del banco. L'unica modifica è
  `$fwrite` → `$display`.
  - Comando: `bash s/prova.sh o/repo-ev bl c/ev/bl.v c/ev/tb_bl.sv 8`
  - `genera.py` esce con 0 e scrive `uscite che cambiano con = nel chip (e nel guscio): []`.
  - Chip: `1 01 00 00`, `3 03 06 06`, `5 05 0c 0c`.
  - Guscio: `1 01 03 03`, `3 03 09 09`, `5 05 0f 0f`.
  - Il guscio esce con 0, senza messaggio, e le righe sono tutte diverse. Sono le stesse tracce che il giro 5 aveva
    trovato con `<=` (rilievo A2 di `10-revisore-esterno-giro5.md`).
- **Prova 2: un banco senza corse.** `c/tb0_*.sv` legge q con `#0` subito dopo il fronte, cioè nella regione
  inactive, prima delle `<=` (IEEE 1800 §4.4: active, poi inactive, poi NBA).
  - `bash s/prova.sh o/t0-bl_ev bl_ev c/bl_ev.v c/tb0_bl_ev.sv 6`: chip `snap` = 01, 02, 03; guscio `snap` = 00, 01,
    02 (6 righe su 6 diverse).
  - Lo stesso con `initial forever` (`c/bl_for.v`, `o/t0-bl_for`).
  - Lo stesso con la porta ANSI senza valore iniziale (`c/bl_ev3.v`, `o/t0-bl_ev3`).
  - Controllo: con `always @(posedge clk)` (`c/bl_ref.v`, `c/bl_ansi2.v`) le tracce sono UGUALI. Quindi la differenza
    viene dalla forma del blocco, non dal banco.
- **`RISULTATI.md` dice il falso qui.** Scrive: "Così chi usa l'uscita come clock ... legge gli ingressi nello stesso
  punto del passo del chip". Per queste due forme non è vero.
- **Correzione proposta:** in `uscite_bloccanti` considerare "con fronte" un `ALWAYS` o un `INITIAL` che ha un
  `SENITEM` POS/NEG/BOTH in qualsiasi punto, come fa `converti.py` (`con_fronte`). Aggiungere una prova con `c/ev/bl.v`
  e `banco/tb_bl.sv`.

### M1 (MEDIO). Falso "bloccante": una variabile locale con lo stesso nome della porta fa scrivere l'uscita con `=`, mentre nel chip cambia con `<=`

- **Dove:** `genera.py`, `uscite_bloccanti` e `_lato_sinistro`. Il codice confronta i nomi (`VARREF.name`), non le
  variabili (`varp`). Una variabile locale di un blocco con nome, che si chiama come la porta, segna quindi la porta
  come "bloccante".
- **Prova:** `c/sh/bl.v` ha la porta `q` scritta con `always @(posedge clk) q <= q + 8'd1;`. Un altro blocco,
  `always @(posedge clk) begin : b reg [7:0] q; q = z + 8'd2; z <= q; end`, ha una sua variabile locale `q`. È legale:
  è uno scope nuovo, e il convertitore lo accetta. Il banco è `banco/tb_bl.sv` del repository.
  - Comando: `bash s/prova.sh o/repo-sh bl c/sh/bl.v c/sh/tb_bl.sv 8`
  - `genera.py` scrive `uscite che cambiano con = nel chip (e nel guscio): ['q']`, e il guscio ha `q = fnx_t_q;`.
  - Chip: `1 01 03 03`, `3 03 09 09`. Guscio: `1 01 00 00`, `3 03 06 06`. Il guscio esce con 0, senza messaggio.
  - Con il banco `#0` (`o/t0-fp`): chip `snap` = 00, 01, 02; guscio `snap` = 01, 02, 03.
- **Perché MEDIO e non ALTO:** serve una variabile locale che nasconde il nome della porta. È legale, ma raro.
- **Correzione proposta:** confrontare `varp` (l'indirizzo della variabile), come fa `converti.py`, invece del nome.

### B1 (BASSO). Con il solo `--fnx` il resoconto dice "nessuna uscita cambia con =" anche quando non lo sa

- **Prova:** `r-vecchio/gen-bl-intervalli/guscio_bl.txt`. È il guscio di `chip/bl.v` fatto da `prova_vecchio.sh` con
  `--fnx --nessun-segno`. Scrive `uscite che cambiano con = nel chip (e nel guscio): []`, ma nel chip q cambia con
  `=`. Il guscio ha `q <= fnx_t_q;`, e la traccia è diversa dal chip (è proprio la prova `bl-intervalli`).
- Né l'intestazione del modulo né l'aiuto di `genera.py` (`--nessun-segno` "per dire che nessuna porta ha segno ...")
  dicono che con `--fnx` le uscite scritte con `=` non si vedono. Lo dice solo `RISULTATI.md` ("Con il solo `--fnx`
  non si sa").
- **Perché BASSO:** il limite è scritto in `RISULTATI.md`. Il resoconto però dà un dato sbagliato. Basta scrivere
  "non si sa (manca il sorgente)" nel resoconto e nell'intestazione del modulo.

## Confermati (provati da me)

- `prova_vecchio.sh` rifatta (3.000 cicli, 197 s): esito 0, e tutte le righe sono come in `RISULTATI.md`:
  - `t0 5a 81`, `t1 5a 81 3c fd`;
  - `senza-inizio` si ferma al tempo 0;
  - `scrivi0-gus` si ferma al tempo 0, mentre il chip va da 41;
  - `bl-gus` è uguale al chip; `bl-intervalli` è diverso dalla riga 1;
  - `scrivik-gus` e `scrivi-gus` si fermano con il messaggio.
- `prova_pico.sh` rifatta: esito 0, con gli stessi numeri di `RISULTATI.md`:
  - `.fnxm` 924658ef…, 91 scambi;
  - `tutto` 05a0b1b32028b015, `altre` 232cf090af3908ad;
  - il guscio rotto dà 5ecfc5aeca77d195; il ritardo è preso dal banco;
  - UVM: 0 errori, impronta 68aff4b0567ced7e.
- La somma dei tempi in "Rifatto da zero" (1.876 s) torna con `risultati/risultato-rifai.txt`.
- `uscite_bloccanti` riconosce bene `=` nella lista di sensibilità con le porte alla vecchia maniera (`c/bl_ref.v`),
  con le porte ANSI (`c/bl_ansi2.v`) e dentro un `generate if` (`c/bl_gen.v`): tracce UGUALI al chip.
- Il convertitore si ferma con un messaggio (quindi nessun guscio sbagliato) su queste forme di uscita scritta con `=`:
  - con un task (`c/bl_task.v`) o una `function void` (`c/bl_func.sv`);
  - con `q++` (`c/bl_inc.sv`) o `q += 1` (`c/bl_pe.sv`), quando q è nominata fuori dal blocco;
  - attraverso la porta di un sotto-modulo (`.y(q[7:0])`, `c/bl_sel.v`; `.*`, `c/bl_star.sv`);
  - con `=` e `<=` sulla stessa variabile nello stesso blocco (`c/bl_mix.v`);
  - con un `initial` sulla porta ANSI.

  Quindi la catena "assign / sotto-modulo" di `uscite_bloccanti` oggi non viene raggiunta da un chip che il
  convertitore accetta. Non è un errore.

## Aperti (non sono rilievi)

- **Uscita scritta con `=` e ripresa come ingresso dello stesso chip, nello stesso fronte.** Il chip è `c/fb.v`
  (`q = q + 1; r <= d;`) e il banco `c/tb_fb.sv` collega `.d(q)`.
  - Chip in Verilator: r = 01, 02, 03 (Verilator unisce d e q, quindi `r <= d` legge la q nuova).
  - Guscio: r = 00, 01, 02, anche al fronte di discesa.
  - Per lo standard la porta è un'assegnazione continua, il cui aggiornamento è un evento a parte (IEEE 1800
    §23.3.3). Quindi `r <= d` legge la q vecchia, come il guscio e come il FNX-IR (ingressi presi al fronte).
  - Non lo conto come errore del guscio: è Verilator che si allontana dallo standard. Però è una differenza dal chip
    in Verilator, e `RISULTATI.md` non la scrive. Consiglio di aggiungerla ai limiti.
- **Due fronti del clock nello stesso istante** (per esempio un clock con un impulso di durata zero, `#0`): il
  secondo controllo "scritta da fuori" vedrebbe l'uscita non ancora aggiornata e fermerebbe il guscio con un
  messaggio sbagliato. Non l'ho provato, quindi non è un rilievo.

## Riassunto per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 1 | A1: un'uscita scritta con `=` in `always begin @(posedge clk) ... end` o in `initial forever @(posedge clk)` non viene riconosciuta; il guscio la scrive con `<=` e dà valori diversi senza messaggio (anche con `banco/tb_bl.sv` del repository) |
| MEDIO | 1 | M1: una variabile locale con lo stesso nome della porta, scritta con `=`, fa scrivere l'uscita con `=` mentre il chip usa `<=`; valori diversi senza messaggio |
| BASSO | 1 | B1: con il solo `--fnx` il resoconto dice "nessuna uscita cambia con =" anche quando non lo sa |

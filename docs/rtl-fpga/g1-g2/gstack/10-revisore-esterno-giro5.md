# G1-G2, revisore esterno, giro 5 (22/12/2026)

Revisore esterno indipendente (un'altra istanza di Claude): ha ricevuto solo i file e la domanda. File rivisti:
`lab/rtl-fpga/g1-g2/` al commit 3e411760 (`genera.py`, `guscio_comune.cpp`, `prova_vecchio.sh`, `RISULTATI.md`, e
le altre prove). Domanda: il guscio generato è giusto, e `RISULTATI.md` dice il vero?
Prove mie in `/home/claude/agw/rev-g12-est5/` (`s/prova.sh` costruisce il chip e il guscio con Verilator 5.054 con
lo stesso banco e confronta le tracce; chip e banchi in `c/`). Nessun file del repository cambiato tranne questo.

## Esito: NON PULITO

0 CRITICO, 2 ALTO, 0 MEDIO, 2 BASSO (tutti provati, sotto).

## Rilievi

### A1 (ALTO). Un'uscita a registro scritta dal banco al tempo 0 viene rimessa a posto dal guscio, in silenzio

- **Dove:** `genera.py`, `testo_sv`, nell'`initial` del guscio: `copia_bloccante` (`q = fnx_t_q;`) scrive le uscite a
  registro con il valore del motore, senza controllare se nel frattempo qualcuno le ha scritte.
- **Prova:** `c/tb_scrivi0.sv` è `banco/tb_scrivi.sv` del repository con una sola riga cambiata:
  `initial dut.q = 8'h40;` al posto di `initial #12 dut.q = 8'h40;`. Chip: `chip/vecchio.v` del repository (valore
  iniziale nella dichiarazione, `reg [7:0] q = 8'h5a;`). Comando: `bash s/prova.sh c/o-s0 vecchio
  .../chip/vecchio.v c/tb_scrivi0.sv`. Risultato:
  - chip in Verilator: `ciclo 1 q 41`, `ciclo 2 q 42`, `ciclo 3 q 43`, `ciclo 4 q 44`, uscita 0;
  - guscio generato: `ciclo 1 q 5b`, `ciclo 2 q 5c`, `ciclo 3 q 5d`, `ciclo 4 q 5e`, uscita 0, nessun messaggio.
- **Perché è un errore del guscio:** nel chip il valore iniziale nella dichiarazione è messo prima di ogni `initial`
  (IEEE 1800-2017 §6.8), quindi il chip è deterministico: dopo la scrittura del banco vale 40 e va avanti da lì. Nel
  guscio l'ordine fra l'`initial` del banco e quello del guscio non è fisso; Verilator fa prima quello del banco, poi
  il guscio rimette 5a, e al primo fronte il controllo "scritta da fuori" passa (q è uguale a `fnx_t_q`). Valori
  diversi in silenzio.
- **`RISULTATI.md` dice il falso qui:** "se il banco l'ha scritta da fuori (`dut.q = ...`, `force`) ... il guscio si
  ferma ... invece di andare avanti con valori diversi dal chip" (sezione "Come funziona"). Al tempo 0 non è vero.
- **Correzione proposta:** nell'`initial` del guscio non riscrivere le uscite: controllare che il valore del motore
  sia quello della dichiarazione e, se la porta non ha più il valore della dichiarazione (`q !== 8'h5a`), fermarsi
  con il messaggio "scritta da fuori"; una prova con `initial dut.q = ...` senza ritardo.

### A2 (ALTO). Chip con assegnamento bloccante sul registro di uscita: il guscio cambia l'uscita più tardi nel passo, e chi ha l'uscita come clock vede ingressi diversi

- **Dove:** `genera.py`, `testo_sv`: le uscite cambiano sempre con `<=` (`copia`), cioè nella regione NBA. Il
  convertitore accetta un chip che scrive il registro di uscita con `=` in `always @(posedge clk)` (Verilog legale e
  frequente nel codice vecchio); lì l'uscita cambia nella regione attiva, prima delle `<=` del banco.
- **Prova 1 (processo del banco svegliato dall'uscita):** `c/bl.v` (`always @(posedge clk) q = q + 8'd1;`, `reg [7:0]
  q = 8'h00`), `c/tb_bl.sv` (`always @(posedge clk) d <= d + 8'd3;` e `always @(posedge q[0]) preso <= d;`).
  `bash s/prova.sh c/o-bl bl c/bl.v c/tb_bl.sv 10`:
  - chip: `1 q 01 preso 00`, `3 q 03 preso 06`, `5 q 05 preso 0c`;
  - guscio: `1 q 01 preso 03`, `3 q 03 preso 09`, `5 q 05 preso 0f`; uscita 0, nessun messaggio.
- **Prova 2 (due istanze, il clock della seconda è un'uscita della prima, come chiede la domanda):** `c/due.v` (lo
  stesso `bl`), `c/cb.v` (`always @(posedge clk) rr <= d; assign r = rr;`), `c/tb_due.sv` (`cb b (.clk(q[0]), .d(d),
  .r(r))`, `d <= d + 3` sul clock del banco). Chip e chip: `r` = 00, 00, 06, 06, 0c, 0c, 12, 12; guscio e guscio:
  `r` = 03, 03, 09, 09, 0f, 0f, 15, 15 (8 cicli, tutti diversi), nessun messaggio (`guscio cb: 4 Vcycle`, `guscio bl:
  8 Vcycle`).
- **Perché è deterministico nel chip:** `q` cambia nella regione attiva del fronte di `clk`; il processo svegliato da
  `posedge q[0]` legge `d` prima della regione NBA, dove cambia `d`: sempre il valore vecchio. Nel guscio `q` cambia
  nella regione NBA insieme a `d`, e Verilator dà il valore nuovo.
- **Non coperto da `RISULTATI.md`:** "clock da un'uscita" è provato (revisore esterno del giro 2, `fb/`) solo con chip
  che usano `<=`; nessuna riga dice che un chip con `=` sul registro di uscita dà tempi diversi.
- **Correzione proposta:** `genera.py` legge già l'albero di Verilator: per ogni uscita a registro guardare se nel
  sorgente è scritta con `=` (`ASSIGN`) o con `<=` (`ASSIGNDLY`) in un blocco a fronte, e o scrivere l'uscita con `=`
  nel guscio per quelle uscite, o fermarsi con un messaggio; una prova con `bl.v` e `tb_due.sv`.

### B1 (BASSO). Scrittura da fuori su un'uscita a registro che un'altra uscita copia: fino al fronte l'altra uscita è diversa dal chip

- **Prova:** `c/dq.v` (`output [7:0] q1; reg [7:0] q1 = 8'h00; output [7:0] q2; assign q2 = q1;`; nel FNX-IR `out q1
  %1` e `out q2 %1`), `c/tb_dq.sv` scrive `dut.q1 = 8'h40` al tempo 12 e stampa al tempo 13. Chip: `t13 q1 40 q2 40`;
  guscio: `t13 q1 40 q2 01`, poi al fronte del tempo 15 si ferma ("l'uscita q1 e' stata scritta da fuori").
- BASSO: il guscio si ferma al fronte dopo; prima di quel fronte il banco vede un valore sbagliato su `q2`. `RISULTATI.md`
  dice "Il banco vede il valore scritto fino a quel fronte, come nel chip": vero per `q1`, non per `q2`. Basta
  scriverlo, o fermarsi già nella scrittura (un `always @(q1)` fuori dai fronti nel guscio).

### B2 (BASSO). Chip con un clock e solo uscite costanti: `genera.py` si ferma con un messaggio sbagliato

- **Prova:** `c/solok.v` (`input clk; output [7:0] k; reg [7:0] k = 8'h77; always @(posedge clk) k <= k;`):
  `genera.py: il chip non ha un clock (solo combinatorio): le uscite dipendono dagli ingressi dello stesso istante, è
  G3`. Il chip ha un clock e l'uscita è costante (il convertitore toglie il clock perché non resta nessun registro).
- BASSO: si ferma con un messaggio (non valori sbagliati), ma dove il guscio si poteva fare e con una spiegazione non
  vera.

## Confermati (provati da me)

- Ordine delle porte: con il sorgente alla vecchia maniera e le dichiarazioni in un ordine diverso dall'intestazione
  (`c/ord.v`: `module ord(q, d, clk, e); input clk; input [7:0] d; output e; ... output [7:0] q;`) il guscio ha
  l'ordine dell'intestazione (q, d, clk, e) e il banco per posizione dà la stessa traccia del chip (100 cicli).
- Il convertitore si ferma con un messaggio (quindi nessun guscio sbagliato) su: `negedge`, clock invertito dentro il
  chip, due clock, reset asincrono (qui l'uscita non è un registro: `genera.py` la dà come G3), valore di default su
  una porta d'ingresso, `tri1`, `$readmemh`, `$finish` nel chip, latch, `<= #3` e `assign #3`, `initial` con `#`,
  porte a più dimensioni, uscita senza assegnamento.
- Valore iniziale con segno negativo (`initial q = -8'sd3`): nel guscio `output reg signed [7:0] q = 8'hfd`, giusto.
- Clock usato anche come dato (`q <= q + d + clk`): il convertitore mette 1 (il valore al fronte), giusto.
- Registro senza valore iniziale che tiene il suo valore (`j <= j`): costante 0; registro che prende una costante al
  fronte (`k <= 8'h77`): registro con valore iniziale 0, non una costante (giusto).
- Ingresso non usato: resta nella porta, il guscio si costruisce.
- Fronte del clock al tempo 0 da un `initial` del banco (`initial clk = 1`): stessa traccia del chip.
- Tipi `int`, `byte`, `integer` sulle porte: `signed [31:0]` / `signed [7:0]` nel guscio.
- Prove del repository rifatte da me: `prova_vecchio.sh` (3.000 cicli) esito 0 con tutte le righe come in
  `RISULTATI.md` (`t0 5a 81`, `vecchio-intervalli` e `senza-inizio` diversi, `tipi-intervalli` non si costruisce,
  `pos-intervalli` diverso, `scrivik-gus` e `scrivi-gus` fermati con il messaggio); `prova_largo.sh` (3.000 cicli:
  rotto diverso alla riga 5, ritardo alla riga 1), `prova_segno.sh` e `prova_x.sh` (le due copie rotte prese) esito 0.
  `rifai_g12.sh` intero e `prova_pico.sh` non rifatti (35 minuti; gli altri passi bastano per questa domanda).

## Aperti

- Due `<=` sullo stesso registro di uscita nello stesso fronte (`pulse <= 0; if (c) pulse <= 1;`): in un simulatore
  a eventi può dare un impulso di durata zero che il guscio non dà; in Verilator no. Non provato, quindi non è un
  rilievo.
- `uvm_hdl_deposit` su un'uscita nelle fasi UVM al tempo 0: probabilmente lo stesso caso di A1; non provato con UVM.

## Riassunto per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 2 | A1 scrittura al tempo 0 cancellata dall'`initial` del guscio; A2 uscita scritta con `=` nel chip cambia più tardi nel guscio (clock da un'uscita) |
| MEDIO | 0 | |
| BASSO | 2 | B1 seconda uscita dallo stesso registro sbagliata fino al fronte; B2 messaggio "senza clock" su un chip con solo uscite costanti |

# N5 — revisore esterno del codice (rapporto 26, 18/12/2026)

**Chi sono:** istanza nuova di Claude, revisore esterno indipendente. Ho ricevuto solo i file e la domanda, non le
conclusioni di chi ha scritto il codice. Non ho letto gli altri rapporti in `gstack/` né nulla di `n4-memoria`.
Non ho cambiato nessun file del repo tranne questo; niente pull, commit o push.

**Domanda:** i risultati dichiarati sono veri e il codice è giusto (modello a più clock contro Verilator nei casi
supportati, fermate in quelli non supportati, banco che vede gli errori, regole del guscio, correzione Q5)?

**File letti:** `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
`docs/rtl-fpga/n5-clock/PROGETTO-n5.md`; in `lab/rtl-fpga/n5-clock/`: `fnxir2/` (calendario, fnx2, converti2,
forme_negedge, abbassa, interprete2, banco2, prova2, test e risultati), `guscio/` (guscio.py, misura_t10.py e
risultato), `q5/` (casi_q5.py e risultati), `prova-divisore/controesempi/` (risultato_q5_dopo_D7.txt, banco_q.cpp,
prova_q.py, qc.v, misura_q5.sh); `git diff db4cba6b HEAD -- lab/rtl-fpga/fase1/fnxir/converti.py` e le parti di
`converti.py` della fase 1 usate da N5 (`_usa_clock`, `_stato`, porte di memoria, `memorie_con_clock_diversi`).

**Strumenti:** `source /home/claude/strumenti/ambiente.sh` (Verilator, circt-verilog, firtool già installati).
Tutto il lavoro in `/tmp/rev11e1`.

**Cosa ho rifatto io:**
- `test_guasti.py` (30 su 30 come atteso) e `test_converti2.py` (19 su 19): riprodotti uguali ai file dei risultati.
- `.fnx` di PicoRV32 con il convertitore di oggi e con quello di `db4cba6b`: sha256 `72a19ad2…cbeb` tutti e due
  (T8 confermato).
- `q5/casi_q5.py` con un seme nuovo (120 casi, seme 7): 20 accettati uguali, 100 fermati Q5, 0 diversi.
- Chip di prova miei (Verilog e FIRRTL), con `fnxir2/prova2.py` (modi v2 e v0, confronto stretto con Verilator):
  - accettati e **0 differenze** (2-3 semi × 400-600 tick attivi): reset attivo basso con valore iniziale e in un
    dominio di discesa (c3); memoria scritta in un dominio e letta in due (c5b); stessa porta usata come reset attivo
    alto in un blocco e attivo basso in un altro (c6); sotto-modulo con reset attivo basso istanziato su due clock
    (c7); 3 clock di pari periodo e fasi diverse con salite e discese nello stesso tick (c9); clock rinominato con
    un filo e con `always @(*)` (c10, anche senza `--public-flat-rw`); memoria-array scritta in discesa con reset
    attivo basso altrove (c14, due calendari); FIRRTL con reset asincrono, porta di clock di rocket-chip con
    abilitazione presa da un registro dell'altro clock, memoria con lettura a latenza 1 sull'altro clock (f1 e f2,
    4 calendari ciascuno, cella scaricata con sha256 controllato).
  - fermati con messaggio: `negedge rst` con `if (rst)` (c1), registro senza reset nello stesso blocco di uno con
    reset (c2), `negedge a` con `if (!b)` (c11), due reset nello stesso blocco (c12), memoria scritta da due clock
    (c5).
- Guscio (T10): forma (h) rifatta con 7 ordini diversi dei processi nel banco SV: il guscio si ferma sempre (o, con
  `#0` prima della scrittura, non è più la forma (h) e dà 0 differenze). Uscita `output reg` scritta con `=` e
  campionata dal guscio: 0 differenze su 3 semi.

## Esito

**NON PULITO**: 0 critici, **1 alto**, 0 medi, 4 bassi.

Il cuore del modello a più clock (convertitore v2, abbassamento, Interprete2, calendario, guscio) ha retto in tutti
i miei casi supportati: nessun risultato sbagliato in silenzio trovato lì. L'alto è nella correzione Q5 (D7), che
lascia passare una forma che dichiara di fermare.

## Rilievi

### 1. ALTO — Q5: la porta di uscita di un sotto-modulo scritta con `=` passa, e il risultato è sbagliato

- **Dove:** `lab/rtl-fpga/fase1/fnxir/converti.py:310-370` (`_conta_riferimenti`, `bloccanti_letti_da_altri_blocchi`).
  Contraddice `RISULTATI-n5.md:96` ("si accetta solo se nessun altro la nomina (filo, altro blocco, `always @*`,
  funzione, porta, uscita)") e il §5 "10 controesempi fermati, 0 diversi".
- **Causa (provata):** nell'albero di Verilator il collegamento di una porta a un'istanza è un nodo `PIN` che nomina
  la variabile del sotto-modulo solo con il campo `modVarp`, non con un `VARREF`. Dump di `po2.v` qui sotto:
  `{"type": "PIN", "name": "y", ..., "modVarp": "(OC)", "exprp": [{"type": "VARREF", "name": "yw", ...}]}`.
  Quindi `y` risulta nominata solo dentro il suo blocco e il controllo la accetta.
- **Controesempio** (`/tmp/rev11e1/q5/po2.v`, stessa interfaccia di `controesempi/q.v`):
  ```verilog
  module ch(input clk, input d, output reg y);
    always @(posedge clk) y = d;
  endmodule
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, r3 = 1'b0;
    wire yw;
    always @(posedge clk) r1 <= a;
    ch u(.clk(clk), .d(r1), .y(yw));
    always @(posedge clk) r3 <= yw;
    assign y_o = r3; assign r_o = r1;
  endmodule
  ```
- **Prova 1** (metodo di `misura_q5.sh` e `casi_q5.py`): `converti.py verilog po2.v --top q` → accettato
  ("q: 0 operazioni, 3 registri"); `verilator --cc --exe --build -Wno-fatal -O2 --prefix Vq ... banco_q.cpp`, poi
  `prova_q.py` semi 7/11/23 → **5061 / 5092 / 5006 differenze su 10.000 cicli** (con `-O1`, seme 1: 4981). Il
  convertitore di `db4cba6b` lo accettava già: il buco non è nuovo, ma D7 dichiara di chiuderlo.
- **Prova 2** (strumenti di N5): `prova2.py po2.v --top q --clock clk=2` → 0 differenze nei modi v2 e v0 contro
  Verilator **con** `--public-flat-rw`; con `prova2.prepara_senza_pfrw` + `corsa_senza_pfrw` (il confronto di T5)
  → **differenza ai semi 1, 2, 3** (es. "tick attivo 3 (tick base 6): uscita y_o diversa: interprete 0x0,
  verilator senza --public-flat-rw 0x1"). Quindi passa anche dal convertitore v2 e il banco standard di N5 (solo con
  `--public-flat-rw`) non lo vede: per questa classe di corse Verilator risponde diverso secondo l'opzione.
- **Correzione proposta:** in `_conta_riferimenti` contare anche `modVarp` dei nodi `PIN` come riferimento (o
  fermare ogni variabile scritta con `=` in un blocco con fronte che sia una porta `OUTPUT`/`INOUT` di un modulo
  istanziato); aggiungere al generatore `casi_q5.py` casi con sotto-moduli (porte di uscita e di ingresso) e
  `po2.v` ai controesempi; rifare T8 (sha256 di PicoRV32) dopo la modifica.

### 2. BASSO — messaggio sbagliato "la porta non è usata da niente; togliere --clock"

- **Dove:** `lab/rtl-fpga/n5-clock/fnxir2/converti2.py:137-140`, che usa `self.usi` della fase 1
  (`converti.py:896-899`), dove contano solo gli operandi delle operazioni di primo livello, non quelle dentro un
  `llhd.process` che CIRCT non ha abbassato.
- **Prova:** `converti2.py verilog chip/c2.v --top c2 --clock clka=2 --clock clkb=6@1` (c2: `always @(posedge clka
  or posedge rst) if (rst) q <= 0; else begin q <= x; p <= q; end`) → "ERRORE: --clock clka: la porta non è usata da
  niente; togliere --clock clka". Ma `clka` è usata (`llhd.wait(..., %arg0, ...)` nel MLIR). Se si segue il
  consiglio: "operazione sconosciuta llhd.prb". Stesso messaggio con c11 e c12. La conversione si ferma, quindi
  nessun risultato sbagliato: solo un consiglio sbagliato al cliente.
- **Correzione proposta:** contare anche gli usi dentro le regioni, oppure, quando la porta è un `i1` usato da un
  `llhd.process`, dire "blocco che CIRCT non sa trasformare in registri (forma non supportata)".

### 3. BASSO — memoria scritta da due clock (strada Verilog): fermata con un messaggio che non spiega

- **Dove:** forma assente dall'elenco delle fermate (`RISULTATI-n5.md` §1, contratto §4); il messaggio viene da
  `fnx.py:57` della fase 1.
- **Prova:** c5 (`always @(posedge clka) if (wa) m[ia] <= x; ...` e `always @(posedge clkb) if (wb) m[ib] <= ...`):
  `converti2.py ... --clock clka=4 --clock clkb=6@1` → "ERRORE: memoria: nome m ripetuto" (codice 2). Si ferma
  (niente risultato sbagliato), ma il messaggio non dice che la memoria scritta da due domini non è supportata.
- **Correzione proposta:** fermare la forma in `Convertitore2` con un messaggio chiaro e aggiungerla al §4 del
  contratto.

### 4. BASSO — numeri del guscio non coerenti in RISULTATI

- **Dove:** `RISULTATI-n5.md:22` ("11 forme di banco (8 SystemVerilog, 4 C++ ...)") contro `RISULTATI-n5.md:131`
  ("Totale: 11 forme SV") e la tabella del §6, che ha 11 righe SV (a, b, c, c2, d, e, g, g2, h, k, i) e 5 righe C++
  (a, f, e, c, d), come `guscio/risultato_misura_t10.txt`.
- **Correzione proposta:** scrivere "11 forme SV e 5 C++" (o spiegare il conteggio per lettera).

### 5. BASSO — D8 non seguito alla lettera: la regola del tick 0 non è scritta a parte in Interprete2

- **Dove:** `PROGETTO-n5.md:124` (D8: Interprete2 con "la regola del tick 0 di D6 (stato `Rp` per ogni reset attivo
  basso), scritta a parte da quella di `abbassa.py`"); `interprete2.py:95-100`.
- **Prova:** in `interprete2.py` non c'è uno stato `Rp` (grep di "Rp": nessuna riga di codice); usa `E` già
  calcolato nel FNX-IR (`v[ar[2]]`), cioè il registro `Rp` e il nodo `E` costruiti una volta sola da
  `converti2._reset_basso` e usati uguali da Interprete2 e da `abbassa.py`. Un errore nella costruzione di `Rp`/`E`
  è comune ai modi v2 e v0. Non porta a risultati sbagliati perché Verilator resta il giudice (i 3 guasti di `Rp`
  di `test_guasti.py` sono visti), ma il "secondo modo" di D8 non è indipendente su questo punto e il contratto v2
  §1 ha spostato `Rp` nel formato senza dirlo come scostamento da D8.
- **Correzione proposta:** scriverlo come scostamento deciso (o dare a Interprete2 un suo stato del reset dalla
  porta, ignorando `E`).

## Cose controllate e trovate vere

- Tabelle del §2 (T6, forme, due PicoRV32, guasti, cella) e del §3 (T7) coerenti con i file dei risultati;
  guasti (30/30) e fermate del convertitore (19/19) riprodotti.
- Calendario: `calendario.livello` e `banco2.livello_banco` scritti in due modi diversi e uguali sui miei calendari
  (nessuna fermata del controllo "il banco vede fronti usati...").
- `abbassa.py` segue il §3 del contratto (contatore di `⌈log2 L⌉` bit, `mux(E, V, mux(en, mux(R, V, d), q))`,
  `E = R` per il reset attivo alto); modi v0 e v2 sempre con lo stesso hash finale.
- Guscio: regole del contratto §5 uguali a quelle misurate in `risultato_misura_t10.txt`; la fermata (h) regge
  agli ordini dei processi che ho provato.
- Q5 sui 10 controesempi e sul generatore: vero; T8 (PicoRV32 identico): vero. Il buco è solo nella forma del
  rilievo 1.

# Revisore esterno, giro 41 (cf0acf4f, codice in /home/claude/rev41/lab/rtl-fpga/g1-g2)

## Verdetto: PULITO (0 CRITICO, 0 ALTO provati; 1 MEDIO, 2 BASSO)

Le correzioni del giro 40 fanno quello che dicono: non ho trovato un valore sbagliato nato in questo giro. Il MEDIO c'era già in e85a589d.

## Verificato (eseguito)
- **Interface.** Un ritardo in una interface che il chip non usa non ferma (b1). Un registro dentro una interface ferma sempre nel convertitore (a1 reset asincrono, a2 clock diviso con `=`): quindi non fa danno che `uscite_bloccanti` riceva ancora solo i moduli. `$display`, `assert`, `final`, `initial`, `$finish` in una interface: si fermano. Una funzione di interface mai chiamata non ferma (e8). Chip con interface e modport (m3): 12 righe uguali.
- **Funzioni dei package chiamate dal chip.** L'indice che può uscire si ferma anche in un metodo statico di una classe con parametri (a3), attraverso due package (f4), su una tabella costante (f5, f6), in una classe nel modulo (f7). Si fermano anche `unique if` (f8) e `synopsys full_case` (f9). Le variabili dei package scritte o lette dal chip si fermano (k1-k8).
- **`_counts`.** I commenti in prosa `// Verilator does not ...` contano, ma con quelli Verilator non costruisce nemmeno il chip (BADVLTPRAGMA): non è una fermata sbagliata.
- **Commenti lint intorno ai package**, con save e restore annidati, due package ed etichetta dopo `endpackage` (m1): righe uguali; con `-Wall` il guscio non dà avvisi che il chip non dà.
- **Altre forme**, nascoste dietro una chiave a 32 bit che il confronto a caso non trova: divisione, resto, `**`, `==?`, `inside`, indici in struct e array si fermano; shift enormi e `{<<4{}}` sono uguali. `$urandom`, `$random`, `$time`, `$past`, `$fflush`, `$timeformat`, `$assert*` si fermano.
- **Prove a caso.** `fuzz_env.py` semi 12900-12909 (3 varianti): 0 WRONG, 0 WRONG_BUILD, 0 GENERA_ERROR, 0 PROOF_STOP. `fuzz_scope.py` semi 12950-12953: nessun difetto (4 `other_order`, classe prevista dallo script).
- `prova_casi.sh`: 3 casi del giro 40 su 3 come attesi.

## NON verificato
- Le prove intere (`rifai_g12.sh`, `prova_vecchio.sh`, `prova_pico.sh`) e la corsa su GitHub Actions: non rifatte, come chiede il brief.
- Gli altri 7 casi di `cases/round40`: letti, non eseguiti. `prova_casi.sh` con più `top` e una riga `genera`: solo letto.
- Banchi in C++, `--x-initial unique`, `--public-flat-rw`: non provati in questo giro.

## Rilievi

### 1. MEDIO: `timing_off` scritto prima di un package non arriva al package copiato (valori diversi in silenzio)
Un package fra `/* verilator timing_off */` e `/* verilator timing_on */`: nel chip i ritardi dei suoi task non contano, nel guscio sì. `genera.py` esce con 0 e il guscio si costruisce senza messaggi.

    /* verilator timing_off */
    package h1_pkg;
      localparam logic [7:0] V = 8'd8;
      task automatic settle(); #3; endtask
    endpackage
    /* verilator timing_on */
    module h1(input logic clk, input logic [7:0] d, output logic [7:0] q);
      always @(posedge clk) q <= d + h1_pkg::V;
    endmodule

Banco: `repeat(4) begin @(posedge clk); h1_pkg::settle(); $display("%0t q %0d", $time, q); d = d+7; end`

Comando (da /tmp/rev41/ext/w): `R=$PWD/r bash /home/claude/rev41/lab/rtl-fpga/g1-g2/run_case.sh h1 h1 h1.sv tb_h1.sv`

| chip | guscio |
| --- | --- |
| `5 q 0` | `8 q 11` |
| `15 q 18` | `18 q 18` |
| `25 q 25` | `28 q 25` |
| `35 q 32` | `38 q 32` |

Causa: `directives.py`, `lint_off` (r. 742-745, usata a r. 696). Prima di un package il guscio riscrive solo lo stato dei commenti `lint_*`, non quello di `timing_off`/`timing_on`. `prove` non lo vede: toglie i commenti con `HARMLESS` e guarda il testo del chip, non lo stato in cui finisce il package copiato.
**In e85a589d: sì, stesse righe.** Non è un limite scritto in RISULTATI.md.
Perché MEDIO e non ALTO: serve un package sotto `timing_off`, con un task che aspetta, chiamato dal banco. Il commento dentro il package (h4) dà righe uguali; il commento subito dopo `endpackage` (h2) pure, perché il `lint_restore` del guscio lo annulla.

### 2. BASSO: `$exit` in un task di package che nessuno chiama ferma `genera.py` (nato in questo giro)
Package con `task automatic pause(); $exit; endtask` mai chiamato (n2). Chip: `10 q 11, 20 q 18, 30 q 25, 40 q 32`. Ora `genera.py` si ferma con "$exit in the chip: the wrapper cannot end the program".
**In e85a589d: no**, il guscio si faceva e dava le stesse righe. Causa: `directives.py`, `Skeleton.__init__`: cerca `$exit` in tutto il testo, mentre i controlli nuovi di `genera.py` guardano solo le funzioni chiamate. Forma rara.

### 3. BASSO: `#(10ns)` con le parentesi conta ancora come tempo usato come valore
`task automatic pause(); #(10ns); endtask` in un package (n1): `genera.py` si ferma con "10ns: a time used as a value". `# 10ns`, corretto in questo giro, passa. Il messaggio è sbagliato: è un ritardo, non un valore.
**In e85a589d: sì.** Causa: `TIME` in `directives.py`, che riconosce il ritardo solo se il numero viene subito dopo `#`.

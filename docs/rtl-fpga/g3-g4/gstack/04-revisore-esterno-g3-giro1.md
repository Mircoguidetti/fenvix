# Revisore esterno, G3 giro 1: NON PULITO
0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO. Casi e registri in /tmp/rev48/ext/c.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (casi eseguiti).** Chip e guscio danno le stesse righe in questi casi:
- FIFO con aritmetica signed, shift e indice variabile (`arith`);
- due istanze dello stesso sottomodulo con registri omonimi, memoria con abilitazione per byte, scrittura senza abilitazione, ingresso che va solo a un'uscita, banco con interface virtuale, clocking block e assert (`dp`);
- skid buffer con valid/ready e banco che scrive con `=` dopo `@(posedge clk)`, anche con -fno-dfg (`st`);
- rami con `'x` (`xs`);
- force e release sul filo del banco e su un ingresso del chip (`f2`).

`force` su un'uscita calcolata, al tempo 0 e a metà ciclo: il guscio si ferma con il suo messaggio (`f0`).
Fermate di genera.py con messaggio: lista di sensibilità incompleta, `<= #1`, `and #2`, clock come dato (`clk & e`), memorie con valori iniziali, inout.
`--lint-only -Wall` sui gusci di dp, arith, tri, xs: nessun avviso.

**NON verificato:** PicoRV32, fuzz_comb.py, prova_cone.py e prova_casi.sh (non rilanciati); 2 FPGA; prestazioni; altri simulatori. Porte struct, `.q(y[7:0])` su un'uscita e bufif1 su un bit di un vettore si fermano nel convertitore della fase 1, fuori dal diff: non li conto come rilievi.

## 1. ALTO: un'uscita a tre stati (`'bz`) diventa uno 0 forte, senza messaggio
Forma comune: MISO di uno slave SPI, open drain, bus con pull-up.
Chip `miso.v`: `assign miso = cs_n ? 1'bz : sh[7];`. Banco `tb_miso.sv`: `pullup (miso);`.
Comando: `. /tmp/rev48/ext/c/env.sh; bash $C miso spis miso.v tb_miso.sv` (genera: exit 0)
```
chip:    idle: miso 1
         10100101 idle: miso 1
guscio:  idle: miso 0
         ERROR: miso not released      <- riga del banco, che con il chip non esce
         10100101 idle: miso 0
```
Le righe del chip non cambiano con -fno-dfg e --public-flat-rw. Stesso difetto su 8 bit: `tri.v` con `tb_tri1.sv` (pullup) e `tb_tri2.sv` (`tri1`), chip `10 oe0 dqff`, guscio `10 oe0 dq00`. Senza pull-up e con un altro driver nel banco le righe sono uguali (`tb_tri.sv`).
**Causa:** nel FNX-IR la z è 0 e il confronto a caso legge 0 anche dal chip, perché lì nessuno tira su il filo. `classifica` (genera.py:1078) accetta l'uscita come `comb` e il guscio la pilota sempre. Prima del diff `tri_o` si fermava ("1 uscite non sono registri né costanti: dq", eseguito su d95fc144): per questa forma il difetto è nuovo.
**Variante già presente in G1-G2:** `scl.v`, `assign scl = low ? 1'b0 : 1'bz` con pullup. Il FNX-IR dà una costante 0; chip `10 scl 1 ... 30 scl 0 ... 50 scl 1`, guscio sempre `scl 0`. Anche il genera.py di d95fc144 la accetta come costante.
**Correzione minima:** fermarsi se nell'albero di Verilator del chip c'è una costante con bit z che può arrivare a un'uscita. L'albero la mostra (`"type":"CONST","name":"1'bz"`, visto su miso, scl e tri); va messa accanto al controllo dei ritardi (genera.py:223) e deve lasciar passare le z di casez e dei confronti. Va coperta anche la forma senza z nel testo: `bufif1 b(y, q, en)` con pullup (`buf.v`, `tb_buf.sv`) dà lo stesso difetto, chip `11 en0 y1`, guscio `11 en0 y0`, genera exit 0.

## 2. MEDIO: fermata falsa se un registro ha il primo valore nella dichiarazione e un altro in un `initial`
Chip `p_c.sv`: sottomodulo con `initial r = 1;`, top con `reg [7:0] mask = 8'hf0;`, uscita `grant` da un `always @(*)` con `case`.
Comando: `genera.py --senza-confronto --top p_c --verilog p_c.sv -o g_p_c`
```
genera.py: computed outputs at time 0, chip / wrapper: constant grant f0 changes 0 / constant grant f0 changes 1; ... (form not proven)
```
Lo stesso con `n_b.v`, `n_f.v` e, senza --senza-confronto, con la prima versione di `arith.v` (il file salvato è quello corretto, che passa). Lo stesso chip di `n_b` passa se i due valori sono tutti e due nella dichiarazione (`n_c`) o tutti e due in `initial` (`n_d`). Serve un primo valore diverso da 0 in tutte e due le forme; non tutti i chip misti si fermano (`n_a`, `m_a`, `p_b` passano).
**Causa:** genera.py:2075 prova solo due gusci, con le copie tutte nella dichiarazione o tutte nell'`initial`.
**Correzione, provata su una copia (`c/fix`):** scegliere la forma registro per registro. Con `late_copies` come insieme di nomi, p_c, n_b e n_f passano (`fnx_r_4 = 8'hf0` nella dichiarazione, `fnx_r_3 = 1'h1` nell'`initial`). La copia prova tutte le combinazioni, che con molti registri sono troppe: meglio leggere la forma dal sorgente. Ho provato solo genera.py, non un banco con quei gusci.

## 3. MEDIO: `force` e `release` nello stesso ciclo su un'uscita `assign q = r`: valore sbagliato in silenzio
Chip `g.v`: `assign q = r; assign y = q ^ in;`. Il banco forza `dut.q` fra due fronti e lo rilascia dopo 1 unità.
Comando: `bash $C g g g.v tb_g.sv`
```
chip:    27 y4 qf
guscio:  27 yb qf        (nessun messaggio, exit 0)
```
Il chip dà `y4` anche con -fno-dfg, -fno-gate e --public-flat-rw. Forma rara. Se il force resta fino al fronte, il guscio si ferma al fronte dopo con il suo messaggio, ma ha già stampato le righe sbagliate (`tb_g2.sv`: `27 yb`, `30 yb`, poi Fatal a 35; chip `y4`).
**Causa:** genera.py:1880, `variable[by_name[v]] = value[n]`: per un'uscita dietro un `assign` la logica legge `fnx_o_q` e non la porta `q`. Il piano (punto 2) promette il contrario: "un `force` su di essa arriva dove arriva nel chip".
**Correzione minima:** per le uscite `behind` lette dalla logica, lo stesso controllo a ogni cambio che hanno le uscite calcolate (`always @(q or fnx_o_q) if (q !== fnx_o_q) $fatal`), da riprovare al tempo 0.

## 4. BASSO: RISULTATI-g3.md rimanda a prove che non ci sono
"Verificato (MISURATO): vedi la tabella delle prove; ogni riga ha il comando per rifarla" (riga 6) e "i giri di revisione, in fondo" (riga 8): nel file (22 righe) non c'è nessuna tabella né la sezione dei giri. Oggi il lettore non può controllare il "MISURATO". Correzione: aggiungere la tabella o togliere il rimando.

## 5. BASSO: il piano promette tre cose che non ci sono
- Punto 5: il controllo del `force` "a ogni cambio e a ogni fronte". Il codice lo fa solo a ogni cambio (genera.py:1888; il commento sopra dice perché). Non ho trovato un caso in cui conti: al tempo 0 e a metà ciclo si ferma.
- "Il resoconto scrive quanta è (operazioni, bit, % del chip)": `Cone.size()` scrive operazioni e bit, non la percentuale.
- "Valori X: ... limite scritto": fra i limiti di RISULTATI-g3.md non c'è, e la z non è nominata in nessuno dei due documenti (vedi 1).
Correzione: allineare il testo.

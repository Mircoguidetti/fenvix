# Revisore esterno, giro 2 sul piano "traduttore-radice" (23/12/2026)

Revisore indipendente: ho letto solo il piano, i file indicati nella domanda e il codice. Non ho letto gli altri rapporti in
`gstack/` né le cartelle `/tmp/rev_*`. Nessuno dei 22 chip è stato convertito: su 20 ho lanciato solo
`verilator --json-only` (lettura dell'albero) e ricerche nel testo. File e programmi: `/tmp/rev_g2_est/`.

## Verdetto: NON pulito. 1 critico, 2 alti, 4 medi, 3 bassi

- **La strada tecnica è giusta?** Sì per i valori iniziali (M1): nessun controesempio. Per il verso del fronte (M2) il passo 5,
  fatto alla lettera, apre una forma nuova sbagliata in silenzio (rilievo 1). Si corregge con poco.
- **Il criterio è giusto e raggiungibile?** No, in due punti: la parte 5.3 non si può raggiungere (rilievo 2) e la maschera
  può far passare valori sbagliati (rilievo 3).
- **Dove gira il lavoro?** Scelta giusta (qui, 0 €). Manca solo il conto delle ripetizioni (rilievo 10).

**Come ho provato.** La sonda, copiata e portata al testo del piano (`rp/`): file di `default_nettype` fra i file, valore iniziale
anche sugli array e tolto alla fine, giri ripetuti di `llhd-deseq` con segno e verso in ogni giro, `llhd-deseq` tolto da
`PASSI_CIRCT_OPT`, controllo finale. Confronto con `prova2.py` (semi 1 e 2, modi v2 e v0, 300 tick), runtime di Verilator compilato
una volta. Circa 115 file scritti a mano e 384 casi a caso (`fuzz.py`).

## Rilievi

### 1. CRITICO: un registro nato nel secondo `llhd-deseq` prende il verso sbagliato, in silenzio (passi 4 e 5)
`/tmp/rev_g2_est/c/T5.v` (una forma normale: il filo `rst` nella lista, `!rst_n` nella condizione, più un altro registro):
```
wire rst = ~rst_n;  reg [3:0] q = 4'd3;
always @(posedge clk or posedge rst) if (!rst_n) q <= 4'd9; else q <= x;
always @(posedge clk) k <= x;
```
- Oggi: **fermato**. Con i passi 4 e 5: **accettato e diverso**, tick 0, uscita y: interprete 0x3, Verilator 0x9 (4 corse su 4).
- Perché: al primo giro circt non fa il registro (il fronte è su `rst`, la condizione su `~rst_n`). Il registro nasce al secondo,
  quando i passi in mezzo hanno già sciolto i fili: resta `reset async %2` con `%2 = comb.xor %rst_n, true`. Il filo osservato non
  c'è più, il conto dà 1, cioè "negedge", e manca anche l'avviso del passo 8. MISURATO sul testo del secondo giro.
- Secondo file: `c/S1.v` (stesso errore con un task vuoto come `empty_statement` di PicoRV32). A caso: 3 diversi (casi 55, 95, 106)
  su 69 accettati, tutti di questa forma.
- Per onestà: senza `--public-flat-rw` Verilator dà 3 come "radice" (`nopf.py`), ma il riferimento fissato dal piano è con l'opzione.
- **Correzione.** (a) Leggere il verso **prima del primo `llhd-deseq`**, dal `llhd.wait` di ogni processo, e tenerlo in tabella per
  segnale: lì il filo c'è ancora (`llhd.prb_net %nr`). (b) Finché (a) non copre un registro nato dal secondo giro in poi con clock o
  reset negato, fermarsi. (c) Mettere T5 e S1 in 5.1. Con (b) e il rilievo 8: 109 casi a caso accettati su 240, **0 diversi**.

### 2. ALTO: il criterio 5.3 ("almeno 5 chip, almeno 1 a due clock") non è raggiungibile con le fermate della sezione 4
Ho cercato nell'albero di Verilator, con il top e i parametri del piano, le forme che la sezione 4 dichiara ferme
(`censimento.py`). Ho controllato che si fermino con file piccoli scritti da me (`c/l1`-`l5`, `n2`, `n3`, `p1`, `p2`: tutti fermati).

| Chip | Forma che ferma (prima riga trovata) |
| --- | --- |
| 1 SERV, 4 DarkRISCV, 6 FemtoRV32, 13 I2C | filo assegnato a pezzi (`serv_decode.v:233`, `darkriscv.v:858`, `femtorv32_gracilis.v:387`, `i2c_master_top.v:325`) |
| 2 RISC-V, 3 biRISC-V, 11 SHA-256, 20 axidma | ciclo `for` in un `always` o in una funzione (`riscv_lsu.v:489`, `biriscv_npc.v:315`, `sha256.v:186`, `axidma.v:623`) |
| 7 ZipCPU, 10 AES, 14, 15, 16, 17, 19 | tutte e due (`aes.v:183` e `aes_sbox.v:79`, `axis_async_fifo.v:655` e `:317`, ...) |
| 18 FIFO bidirezionale | memoria scritta da due blocchi con due clock (`fifomem_dp.v:49` e `:55`; stessa forma in `c/p2.v`: fermato) |
| 21 `cc_cdc_fifo_gray` | non si compila con i sorgenti del piano (rilievo 7) |
| 22 `cc_rr_arb_tree` | array packed (`index_nodes`, `data_nodes`) e un ciclo |
| 8 Ibex, 9 CV32E40P | il piano stesso scrive che si fermeranno |
| 5 tinyriscv, 12 UART | nessuna forma nota: possono passare |

- Quindi al massimo **2 chip su 22** possono passare, e **nessuno a due clock** (15, 17, 18 e 21 si fermano tutti). L'esito "Riesce" di
  5.4 è impossibile prima di cominciare, per un motivo che non riguarda la causa che si studia.
- Inoltre 9 dei 22 sono processori con istruzioni a caso. PicoRV32 (non fra i 22) con quel reset e 2000 tick: cambiano 32 fra registri e
  memorie su 143 (22%, sotto la soglia di 1 su 4) e 50 guasti messi apposta su 63 non cambiano niente (`mask_b.py`).
- **Correzione**, una delle due: (a) aggiungere ai lavori le due forme che fermano 15 chip su 22 (fili a pezzi, cicli `for` a numero fisso)
  e lasciare il minimo di 5; oppure (b) tenere i 22 chip come conto delle fermate, senza minimo, e mettere il minimo sui **singoli
  moduli** degli stessi archivi, presi tutti con una regola scritta ora (per esempio almeno 30 accettati, 0 diversi, almeno 3 a due
  clock). Ai processori dare istruzioni valide a caso, non bit a caso.

### 3. ALTO: la maschera X copre anche errori veri; la frase su cui si regge è falsa
Il piano scrive che con `--x-assign 1 --x-initial 0` "cambiano solo i bit che il sorgente scrive come `'bx`". Non è così: Verilator usa
`--x-assign` anche per le letture fuori misura di memorie e vettori, e la differenza si propaga in tutto lo stato che ne dipende.
- `c/x1.v`, **nessun `'bx` nel sorgente**: la maschera copre in media il 50,8% dei bit di un contatore (`xmask.py`).
- `c/x2.v` (memoria da 6 elementi, indice da 3 bit, nessun `'bx`), con un errore vero messo nell'interprete (fuori misura legge l'ultimo
  elemento invece di 0): **1944, 1988 e 1949 valori sbagliati** nei semi 1, 2, 3, tutti sotto la maschera: esito "passa con maschera"
  3 volte su 3 (`xmask2.py`). Il confronto stretto lo vede al tick 8. In 5.3 quell'esito conta come chip passato.
- La maschera serve davvero (PicoRV32 è diverso al tick 65 su `alu_out_q`, rifatto): va stretta, non tolta.
- **Correzione.** (a) Copia 1 = stessi sorgenti con le cifre `x` dei valori scritti cambiate in 1 (non nelle etichette di
  `casex`/`casez`), tutte e due le copie con `--x-assign 0`: le letture fuori misura restano strette. (b) Dopo ogni tick riportare la
  copia 1 (e l'interprete, dove era coperto) allo stato della copia 0: la maschera vale un tick e non cresce. (c) Tetto scritto ora
  (per esempio 5% dei bit); sopra, il chip non conta. (d) In 5.1 "con maschera" non vale come "passa".

### 4. MEDIO: "elencati con il motivo" lascia passare un file con il registro sbagliato
`c/v1.v`: la forma 15 (oggi il registro parte da 8 invece di 9) con un'uscita che la mostra di rado. Convertitore di oggi: "0 differenze"
in 4 corse, **0 registri confrontati**. Con la definizione di *passa* del piano basta scrivere il motivo. Non c'è un tetto.
**Correzione:** in 5.1 nessun registro solo elencato; in 5.3 il chip conta se almeno il 90% dei bit di stato è confrontato.

### 5. MEDIO: il passo 4 alla lettera sbaglia `initial q = 5;`
Il piano dice che ogni registro riceve "il valore iniziale del suo segnale". Con `reg [3:0] q; initial q = 4'd5;` il segnale ha 0 (messo dalla
Modifica 1) e il 5 lo mette già `llhd-deseq` (`preset 5`). Alla lettera: interprete 0x0, Verilator 0x5 (`c/a1.v`, `run_over.py`). La sonda è
giusta perché non tocca un `preset` che c'è già, ma il piano non lo dice. Nessuno dei 26 file ha un `initial`; lo vedrebbero solo i test
della fase 1 (5.2). **Correzione:** scrivere "se `llhd-deseq` ha già messo un valore, si tiene quello" e aggiungere il file a 5.1.

### 6. MEDIO: la fermata sui valori con `z` (passo 7) ferma forme che oggi passano, cosa che 5.2 vieta
Con `z` scritto in un registro danno **0 differenze** oggi: `q <= a ? 4'bz : x`, `q <= 4'bz`, `4'b1z0z`, `4'bz1z1`, un pezzo `2'bz1`,
`initial q = 4'bz`, `= 4'bz0z0` (`c/z1, z2, z9, z15, z10, z11, z14`). È diverso solo il **valore iniziale** che mescola `z` e bit a 1
(`c/z5`, `c/z13`). **Correzione:** fermarsi solo su quello, e mettere questi file in 5.1.

### 7. MEDIO: il chip 21 non si può misurare con i sorgenti scritti nella tabella
`cc_cdc_fifo_gray.sv:330` usa `tc_sync`, che non è in `common_cells` al commit 1adcbe93 né in `/tmp/pub`: Verilator dà `MODMISSING`. Sta in
`tech_cells_generic` (dipendenza 0.2.14 in `Bender.yml`). È uno dei pochi a due clock. Anche `tinyriscv` vuole un file fuori dalla cartella
del top (`rtl/utils/gen_dff.v`). **Correzione:** per ogni chip scrivere ora l'elenco dei file, e provare che Verilator li compila.

### 8. BASSO: il secondo giro del passo 4 vuole prima la pulizia delle chiamate vuote
Fatto alla lettera, PicoRV32 passa da accettato a **fermato** ("operazione sconosciuta llhd.prb alla riga MLIR 151"): fra i due giri restano le
chiamate a `empty_statement`. Togliendole **prima del primo** `llhd-deseq` (con `togli_coroutine_vuote` di oggi) PicoRV32 torna come oggi e
passano anche `c/S1.v` e `c/S4.v`. **Correzione:** scriverlo nel passo 4.

### 9. BASSO: nella sezione 4 mancano tre forme che si fermano
`q <= #1 x` (`c/k5.v`, `c/k6.v`), memoria scritta da due blocchi (`c/p2.v`), ciclo in una funzione che scrive il risultato a pezzi
(`c/p1.v`). La prima è comune nei chip veri. **Correzione:** aggiungerle.

### 10. BASSO: i tempi della sezione 6 contano una corsa sola
5.1 e 5.2 insieme sono 50-65 minuti (somma della tabella) e 5.3 le fa rifare a ogni correzione, fino a 5 volte: 4-5 ore solo di attesa, contro
le 4 ore stimate per tutte le misure. La scelta "qui" resta giusta. **Correzione:** contare le ripetizioni, e dopo una correzione
rifare subito solo i casi che toccano quella parte, tutto il resto una volta alla fine.

## Cosa regge (provato qui)
- I valori iniziali messi sul registro resistono a `canonicalize` e `cse`: reset sempre attivo, registro che tiene se stesso,
  elemento costante di un array, un solo valore scritto (`m3.mlir`). La Modifica 2 è la mossa giusta.
- Registri a pezzi, `{a,b} <= x`, intervalli al contrario, bit basso diverso da 0, `initial` su una parte (`c/n5, n6, n7, U5`): 0
  differenze; con il convertitore di oggi n5, n6 e U5 sono diversi. Memorie in sotto-moduli (`c/M1`, `c/g1`-`g3`): 0 differenze.
- Reset `posedge` di un filo negato al primo giro, anche dentro un sotto-modulo (`c/e14, h2, h5, h6`): 0 differenze.
- PicoRV32 con la copia vicina al piano: stesso esito di oggi, 150 registri confrontati.

## Domande aperte (sospetti, non rilievi)
1. Esistono altri registri che nascono solo dal secondo giro? Test: contare, su tutti i casi di 5.2, i registri nati dopo il primo giro e
   stampare il loro sorgente; ognuno deve avere il verso letto dal primo testo.
2. Tinyriscv e UART passano davvero? Lo dice solo la prova: qui non li ho convertiti.
3. La prova a caso sta davvero in 30-40 minuti con "radice", che accetta più casi di oggi? Test: cronometrare i primi 200 casi.

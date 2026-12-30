> **Quarantatreesima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `beb79f9c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 339-342).

NON PULITO - CRITICO 0, ALTO 2, MEDIO 1, BASSO 0, AVVISO 1

Lettore B, giro 12, lettura 43. Nessun valore diverso da quello di Verilator senza un avviso: i due ALTO sono fermate/tempi/memoria su griglie da chip AI.

| N. | Voto | Che cosa | Dove |
| --- | --- | --- | --- |
| B1 | ALTO | Una griglia a due banchi in un vettore solo, scritta cella per cella (`w[~b][i][j] <= wd[j]`), a 48x48 e 64x64 **non si traduce mai** ("a calculation too deep"); a 32x32 costa 20 s e il tempo cresce come il quadrato delle celle. Lo stesso in logica (`d[~b][i][j] = ...`) | `execute.py` righe 990-993 (`assign`), e per la logica `netlist.py` `find_latches` |
| B2 | ALTO | Una griglia di celle `struct` con due pesi per cella (`p[i][j].w[b] <= w[j]`) a 64x64 **finisce la memoria** (più di 3 GB); a 48x48 24 s e 1,4 GB. Con `if (b) ... w[1] <= ...; else ... w[0] <= ...` sono 14 s e 128 MB | `execute.py` `assign`, ramo `else` di `waits`: `values.get(var)` e `values[var] = new` |
| B3 | MEDIO | Il piano dice che dalla 42ª lettura "resta lento solo un processo che a ogni giro del ciclo legge il vettore intero, o un pezzo a una posizione che cambia, mentre lo sta ancora scrivendo", e che una griglia 64x64 di struct costa 10-18 s e 170 MB. B1 e B2 **scrivono** soltanto (con `<=`) a una posizione che cambia, non rileggono niente, e non passano | `PIANO.md`, sezione 3, "Tempo e memoria di un vettore di più di 4.096 bit" |
| B4 | AVVISO | Manca l'avviso su `w[2'(i)] <= ...` dentro un `generate for` (e su `w[2'(3)]`): per lo standard `2'(i)` ha il segno, 2 e 3 diventano -2 e -1 e la scrittura non fa niente. Lo stesso scritto con un `for` normale, o con un `localparam int`, l'avviso ce l'ha | `standard.py` `cuts`: il numero arriva già piegato, `64'h3`, senza segno e senza la conversione |

## B1 - due banchi di pesi scritti cella per cella (ALTO)

Circuito: `findings/bank2_64.sv` (anche `bank2_40.sv`, `bank2_48.sv`):

    module t(input clk,we,b,input [7:0] row,input [63:0][7:0] wd,input [7:0] r,output logic [63:0][7:0] y);
    logic [1:0][63:0][63:0][7:0] w;
    always_ff @(posedge clk) for(int i=0;i<64;i++) for(int j=0;j<64;j++) if(we&&row==i) w[~b][i][j]<=wd[j];
    assign y=w[b][r[5:0]]; endmodule

È il modo normale di caricare i pesi di un banco mentre si lavora sull'altro. Comando (da `front/`): `python3 -I check.py findings/bank2_64.sv t - clk=2`

| Lato | Esito |
| --- | --- |
| 16 | giusto; traduzione 0,8 s + avvisi 0,4 s (tempo di processore) |
| 32 | 13,0 s + 6,6 s: sedici volte tanto per quattro volte le celle |
| 40 | giusto, il comando dura 102 s |
| 48 | `FERMATO: a calculation too deep for this translator: thousands of steps, each one made from the one before`, dopo 18 s |
| 64 | lo stesso `FERMATO`, dopo 20 s |

Verilator ci mette 1 s. Le stesse celle scritte in altri modi passano a 64x64: `if (b != k) w[k][i][j]` 6,4 s; una riga intera `w[~b][i] <= wd` 0,1 s; `logic [7:0] w[2][64][64]` 4,2 s; `logic [63:0][63:0][7:0] w[2]` 6,3 s.
Stesso difetto con: reset e scambio dei banchi (`loadgrid`, 32: 15,9 s + 7,5 s; 64: `FERMATO` uguale, `findings/loadgrid_64.sv`), somme in due banchi (`bankacc`, 32: 16 s + 7 s; 64: `FERMATO`), un vettore solo con la riga spostata (`g[6'(i+ofs)][j] <= d[i][j]`, `conv2`, 32: 8,5 s + 4,2 s; 64: `FERMATO`), la versione in logica (`findings/bankcomb_64.sv`: `FERMATO` uguale; 32: 13,6 s).
Il messaggio non aiuta: nel circuito non c'è nessun conto di migliaia di passi, sono 4.096 scritture che non dipendono una dall'altra. La versione prima (`base`) fa lo stesso (32: 11,8 s + 6,2 s): non è nato con l'ultima correzione, è la parte che l'ultima correzione non ha coperto.

**Causa.** Per ogni scrittura a posizione variabile `assign` fa `g.extract(old, first, end - first) != g.extract(self.before(...))`, solo per sapere se riempire `rewritten_later` (serve agli avvisi). `old` è una catena di tutte le scritture prima (`or(and(old, mask), ...)`), e `extract` la rifà fino in fondo ogni volta: tempo quadratico e una ricorsione profonda quanto le scritture.
**Prova della causa.** In una copia (`x2/tr/front`) ho cambiato solo la riga 990 in `if old is not None and later and waits:`: 32 -> 0,8 s; 48 -> 2,2 s; 64 -> 3,4 s + 1,2 s di avvisi e 155 MB. Anche `loadgrid` 32 va a 1,5 s, `bankacc` 32 a 2,0 s, `conv2` 32 a 1,5 s. (Non è una correzione: così l'avviso si perde.)
**Come correggere.** Tenere per ogni variabile i bit già scritti (per esempio gli intervalli, o le posizioni di `steady`) invece di rileggere il valore. Per la versione in logica quella modifica non basta (resta 13,5 s): lì l'`extract` lo chiede `find_latches`.

## B2 - celle con due pesi (ALTO)

Circuito: `findings/pegw_64.sv` (anche 16, 32, 48; e `pegrid_*.sv`, una cella intera con prodotto, somma e passaggio al vicino):

    typedef struct packed {logic [1:0][7:0] w; logic [31:0] s;} pe_t; pe_t [63:0][63:0] p;
    always_ff @(posedge clk) for(int i=0;i<64;i++) for(int j=0;j<64;j++) begin
      if(ld) p[i][j].w[b]<=w[j]; if(en) p[i][j].s<=p[i][j].s+1; end

Comando: `(ulimit -v 3145728; python3 -I tools/fam.py time pegw 64)` -> `MemoryError` (nel solo traduttore; 3 GB è il tetto che `check.py` dà a un circuito).

| Lato | traduzione + avvisi | memoria |
| --- | --- | --- |
| 16 | 0,6 + 0,3 s | 62 MB |
| 32 | 3,6 + 1,6 s | 334 MB |
| 48 | 16,6 + 7,8 s | 1.378 MB |
| 64 | non finisce | più di 3 GB |

`pegrid` (cella intera): 32: 10,1 + 4,8 s e 685 MB; 48: 37,6 + 17,9 s e 2,5 GB; 64: `MemoryError` con 3,4 GB.
La stessa cella con `if(b) p[i][j].w[1]<=w[j]; else p[i][j].w[0]<=w[j];` (`pegk`): 64: 9,8 + 3,8 s e 128 MB.

**Causa** (letta nel codice e nel profilo, dove il tempo va in `join`): una scrittura a posizione variabile non "aspetta" (`waits` è falso); `values.get(var)` rimette insieme tutto il vettore e `values[var] = new` lo riscrive, quindi ogni cella crea una concatenazione nuova con migliaia di pezzi: memoria come il quadrato delle celle.
**Come correggere.** `graph.window` sa già che la posizione cade in un pezzo stretto (qui i 16 bit di `w`): far aspettare quel pezzo, letto con `part` e riscritto con `put`, come una scrittura a posizione fissa.

## B4 - avviso mancante su un indice convertito dentro un `generate` (AVVISO)

Circuito `findings/cast_gen.sv`:

    logic [7:0] w[4];
    for(genvar i=0;i<4;i++) always_ff @(posedge clk) if(rst) w[i]<=0; else if(m[i]) w[2'(i)]<=x[i];

| Circuito | `check.py ... t rst clk=2` | Icarus 12 (`other_simulator.py`) |
| --- | --- | --- |
| `cast_gen.sv` (`generate for`) | `0 differenze`, **nessun avviso** | `DIFF q at tick 6: Icarus 8ce9, ours e9008ce9` |
| `cast_loop.sv` (lo stesso con `for (int i...)`) | `0 differenze; NOTE an index with more bits than it needs...` | `noted` |

Perché il valore giusto è un altro: per IEEE 1800-2017, 6.24.1, una conversione di larghezza non cambia il segno; `genvar` e `3` hanno il segno, quindi `2'(3)` è -1, fuori dall'array, e la scrittura si perde. Il testo dello standard lo cito a memoria, non l'ho riaperto; Icarus fa così, e la regola è la stessa che il traduttore usa già per gli altri casi.
Provato su 4 tipi di array (normale, impacchettato, di bit, di struct) per 9 modi (`n/t/`): l'avviso manca in tutti e 4 con il `genvar` da solo (registri e `assign`) e con il numero scritto (`2'(3)`); c'è con `2'(i+4)`, `2'(2*i+j)`, `localparam int K = i`, `for (int i...)`. Con `$unsigned(2'(i))` giustamente non c'è.
Come correggere: in `cuts` guardare se nel testo c'è una conversione intorno a un numero o a un `genvar` con il segno, e rifare il taglio con il segno.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (circa 430 circuiti miei giudicati: 294 a caso, il resto a mano; più le misure di tempo):
- 60 famiglie di pezzi di chip AI scritte da me; 44 giudicate piccole, quasi tutte misurate anche grandi (tempo di processore e memoria): incroci, arbitri, code di riordino, sistoliche a istanze e in un modulo solo, somme ad albero, LZC, compattatori, memorie a banchi, finestre di convoluzione, anelli con interfacce, farfalle, somme in virgola mobile, FIFO, reti di ordinamento, CRC, Booth, banchi di registri vettoriali, requantizzazione. A parte B1 e B2 (e le loro varianti): zero differenze, e nessuna traduzione di minuti alle misure provate.
- 5 generatori nuovi (`tools/b1.py` ... `b5.py`): griglie di struct riscritte a pezzi con `break`, `return` e `task` (86 circuiti), copie di `generate` che scrivono la stessa cosa (112), latch in vettori scritti a pezzi (28, quasi tutti fermati con un messaggio del piano, e 34), piastrelle a banchi con indici che cambiano, anche a due clock (34). Tutti tranne il secondo con `FRONT_WIDE=4`, cioè con la strada nuova di `Values`. Nessuna differenza senza avviso. Le 12 "due risposte" del secondo hanno tutte l'avviso sull'ordine dei processi.
- 22 circuiti a mano di pezzi veri e di forme poco usate: FIFO asincrona, clock fermati e divisi, scan, DDR, interfacce, unioni, `foreach`, ricorsione, tornei con `generate`, SRAM a più porte. Una sola volta due risposte, con l'avviso (memoria scritta da due clock); una mia forma la rifiuta Verilator.
- Il giudice: `unseen.py` su 8 miei circuiti (171 sbagli: 152 visti, 10 non cambiano il circuito, 9 lo strumento non li ha giudicati, nessuno `NOT SEEN`); `misread.py` su 4 circuiti: nessun `EXCUSED`.
- Il cambiamento di `netlist.py` sui campi (`field`): 8 forme di letture tagliate oltre la fine, contro la versione prima: gli avvisi sono gli stessi.
- I tempi di B1 e B2 sono di processore, non di orologio, tranne dove è scritto "il comando dura": la macchina era carica.

**NON verificato:**
- `misread.py` su 12 circuiti a caso l'ho fermato prima della fine: fino a lì un `no witness`, che conta come sbaglio visto, e nessun `EXCUSED`.
- `pegw` a 64x64 oltre 3 GB e `pegrid` a 64x64 oltre 3,4 GB: non so quanta memoria chiedono in tutto, per il limite della macchina.
- La modifica di B1 è una prova della causa, non una correzione finita; quella proposta per B2 non l'ho provata.
- `schedule.turns` nuovo: visto con 112 circuiti a caso, nessun ordine sbagliato senza avviso, ma non ho cercato a mano i casi in cui una copia perde i suoi segni.
- Le note nuove di `standard.py` (`unsigned_`, `given_there`) le ho solo lette. Non ho rifatto le liste intere del progetto.

Nota sui limiti della macchina: per alcuni minuti ho avuto più di 2 processi insieme (`misread.py` ne apre quattro da solo).

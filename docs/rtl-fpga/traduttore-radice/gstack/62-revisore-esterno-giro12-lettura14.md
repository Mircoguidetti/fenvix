> **Quattordicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `c20d7f0d`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass14/reviewer_b/`.

NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO

Lettore B, quattordicesima lettura del giro 12. Codice letto: `c20d7f0d`. Tutto è in `/tmp/rev_g14_b` (`findings/`, `tools/`). **Nessun valore diverso da quello di Verilator con le opzioni del progetto**, in nessuno dei circuiti provati, senza un avviso. I rilievi sono: un avviso che manca (due famiglie), il tempo e la memoria su vettori molto grandi, avvisi falsi.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Ritardi (`#1`): il traduttore li ignora in silenzio, come Verilator con `--no-timing`. Verilator con `--timing`, e lo standard, danno un altro valore. Nessun avviso, e il piano non lo dice | manca in `front/standard.py`; l'opzione è in `front/tree.py:15` | no |
| F2 | MEDIO | Tempo e memoria crescono col quadrato quando un processo solo scrive un vettore grande un bit alla volta: matrice 64 x 64 = 22 s; 80 x 80 = 61 s; 96 x 96 supera 3 GB (esito `slow`). `scale.py` ha già questa famiglia ma si ferma a 2.000 bit, dove non si vede | `front/graph.py:237` (`join`), `:46` (`make`) | no; una parte del costo sì (`holding`, riga 53) |
| F3 | MEDIO | Uscita del modulo più alto con una guida debole (`assign (pull0, pull1) y = 1`) e una forte: per lo standard vince la forte, Verilator e noi diamo sempre 1. L'unico avviso parla d'altro e dice una cosa falsa ("give 0 there") | manca in `front/standard.py` | no |
| F4 | BASSO | Quattro avvisi falsi: ingresso non collegato con un valore di partenza (`input logic [7:0] k = 8'h11`) o `tri1`; filo con `pullup`; moduli del file che il circuito non usa | `front/standard.py:22, 26, 27, 32` | in parte |
| F5 | BASSO | Fermata: `{w, w} = 1` (la stessa variabile due volte nella concatenazione a sinistra) dà "assignment to a REPLICATE", non scritta nel piano | `front/execute.py`, `assign` | no |

Ambiente: `. tools/env.sh`; `tools/j.py FILE...` giudica ogni modulo `t_*` con `FRONT_PLAIN=all`; `tools/timing.sh FILE TOP PRINTF` confronta `--no-timing` e `--timing`; `tools/sim.py` stampa le uscite di 4 Verilator; `tools/t5.py "famiglia=misura"` dà tempo e memoria. Correzione di prova per F1 e F3: `findings/proposed.diff`.

## F1 — ALTO: i ritardi si perdono senza dirlo

`findings/f1/d2.sv`, lo stile più comune (`<= #1`) con un clock diviso:
```verilog
module t_d2(input clk, input [7:0] d, output reg [7:0] a, b, output reg half);
initial half = 0; always @(posedge clk) half <= ~half; always @(posedge clk) a <= #1 d; always @(posedge half) b <= a; endmodule
```
`findings/f1/d1.sv`, un clock ritardato: `assign #1 late = clk; always @(posedge clk) a <= d; always @(posedge late) b <= a;`

Il giudice (`tools/j.py`), su tutti e due: `same | 0 differenze (...)`, **nessuna NOTE**. `bash tools/timing.sh`:
```
d2 --no-timing:   a=10 b=10 | a=11 b=10 | a=12 b=12 | a=13 b=12      <- noi
d2 --timing:      a=10 b=0  | a=11 b=0  | a=12 b=11 | a=13 b=11      (uguale con --timing -O0)
d1 --no-timing:   a=10 b=0  | a=11 b=10 | a=12 b=11 | a=13 b=12      <- noi
d1 --timing:      a=10 b=10 | a=11 b=11 | a=12 b=12 | a=13 b=13      (uguale con --timing -O0)
```
Altri due: `e6.sv` (impulso `clk & ~clk ritardato` fatto con `not #1`: da noi il registro non prende mai niente, 0 operazioni; con `--timing` segue `d`: `q=0 0 0 0` contro `10 11 12 13`) e `s1.sv` (`initial begin rst = 1; #10 rst = 0; end`: da noi il reset non c'è mai; con `--timing` il primo valore è `aa`).

**Perché il valore giusto è l'altro.** In `d2` lo standard scrive `a` un'unità di tempo dopo il fronte: quando `half` sale, `b` legge il valore di prima. È proprio il motivo per cui si scrive `#1`. Se il file ha un ritardo, Verilator 5.054 senza opzioni si rifiuta (`%Error-NEEDTIMINGOPT: Use --timing or --no-timing`): il cliente deve sceglierne una, quindi le due risposte sono tutte e due "normali".

**Perché ALTO e non CRITICO:** è uguale a Verilator con `--no-timing`. È "due risposte di Verilator senza una NOTE", e una forma "come Verilator e non come lo standard" senza avviso (la pagina comune dice che è un rilievo). **Il dubbio, detto chiaro:** `--timing` non è fra le versioni di Verilator elencate nella pagina; chi pensa che non conti può leggerlo come MEDIO. Con `<= #1` e un clock solo il valore è lo stesso: conta solo dove un segnale ritardato incontra un altro clock.
Cercato prima di scriverlo: nel piano, in `CONSEGNA.md` e in `LEGGIMI.md` la parola "ritardo" non c'è in questo senso; solo `gstack/24` lo mette fra le cose non verificate.

**Correzione (provata):** nell'albero `linkwith` il nodo `DELAY` c'è. Una riga in `standard.against` dà l'avviso su tutti e quattro i circuiti (`findings/proposed.diff`). Provata solo su questi: su codice con `<= #1` dappertutto esce sempre, anche dove non serve; meglio limitarla ai circuiti con più di un clock, un clock fatto dentro, o un ritardo in un `initial`. E una riga nel piano, sezione 3.

## F2 — MEDIO: un vettore grande scritto un bit alla volta

`findings/f2/age_matrix_64.sv`: la matrice delle età di una coda di istruzioni (`if (al[i]) m[i][j] <= 1; else if (al[j]) m[i][j] <= 0;`, due cicli `for`). Tempo di processore della sola traduzione (macchina condivisa con altri lettori):

| famiglia | bit | secondi | memoria |
|---|---|---|---|
| matrice delle età | 1.024 / 4.096 / 6.400 | 1,6 / 21,6 / 61,7 | non misurata |
| matrice delle età, 96 x 96 | 9.216 | non finisce: `slow, more than 3 GB of memory` dopo 68 s; con il tetto a 4 GB `MemoryError` | oltre 4 GB |
| `if (s[i]) v[i] <= 1; else if (c[i]) v[i] <= 0;` | 1.024 / 2.048 / 4.096 | 1,0 / 5,1 / 22,8 | non misurata |
| "one process for all the bits" di `scale.py` | 2.000 / 4.000 / 8.000 | 2,6 / 14,2 / 64,5 | 0,26 / 1,0 / 2,7 GB |

L'ultima riga è una famiglia del progetto: `scale.py` prova 500, 1.000 e 2.000, dove dice "ok"; al raddoppio dopo il tempo cresce di 5,5 volte (il suo limite è 3,2) e la memoria di 4.
Il codice di prima (`4b25143b`) ha la stessa curva: 18,8 e 54,4 s per la matrice da 64 e 80, 10,2 s per 4.000 bit. La parte nuova è `holding`: `any(self.holding[a] for a in args)` riguarda tutti i pezzi a ogni concatenazione (nel profilo della matrice da 48 è la voce più cara, 7,2 s su 21,6, in parte gonfiata dal profilo).
**Causa:** a ogni bit scritto `join` rifà la concatenazione intera, e ogni versione resta in memoria con tutti i suoi pezzi.
**Perché MEDIO:** fino a 4.096 bit passa (il giudizio intero della matrice da 64 prende 21 s). I minuti e la memoria finita arrivano sopra i 6.000-8.000 bit scritti uno per uno in un processo solo: esiste nei chip grandi, non è codice di tutti i giorni.
**Correzione possibile (non provata):** tenere i pezzi di una variabile in una struttura che si modifica e fare la concatenazione solo quando qualcuno la legge intera; `holding` guardato solo se nel circuito c'è un latch. In `scale.py`, un raddoppio in più per questa famiglia.

## F3 — MEDIO: guida debole e guida forte sulla stessa uscita

`findings/f3/k4.sv`: `module t_k4(input a, e, output y); assign (pull0, pull1) y = 1'b1; assign y = e ? 1'b0 : 1'bz; endmodule`. `tools/sim.py`, ingressi `e=0;e=1;e=0;e=1`:
```
customer, -O0, -O3, public:  y=1 | y=1 | y=1 | y=1
```
Per lo standard (IEEE 1800, capitolo 28, forze: la più forte vince) con `e=1` è `0`. Con lo stesso codice su un filo interno (`k2.sv`) Verilator dà `1 0 1 0`, che è giusto: sbaglia solo quando il filo è un'uscita del modulo più alto. Anche `pullup(y)` sull'uscita va bene (`k5.sv`).
Il giudice: `same`, con la NOTE `a wire that may be left without a value (z): Verilator and this circuit give 0 there`. Qui è falsa: il valore è sempre 1, e la guida vera è persa.
**Correzione (provata su questo circuito):** un avviso sul nodo `STRENGTHSPEC` (`findings/proposed.diff`).

## F4 — BASSO: avvisi che dicono una cosa falsa

Non spiegano nessuna differenza, quindi non ne nascondono: per questo BASSO.
1. `f4/e3.sv`: `input logic [7:0] k = 8'h11` lasciato scollegato. NOTE: "it is z for the standard, 0 for Verilator and here". Falso: per lo standard, per Verilator (4 versioni: `y=11`, `y=14` con `a=0`, `a=5`) e per noi vale `8'h11`. Uguale per `input tri1 en` (`f4/e11.sv`: vale 1).
2. `f4/k5.sv`: `pullup(y); assign y = e ? 1'b0 : 1'bz;`, la forma normale di I2C. NOTE: "give 0 there". Falso: danno 1.
3. `f4/lib.sv`: il file ha un secondo modulo mai usato con `always @(x) z = x;`. Il circuito `t_lib` (un registro) riceve due NOTE su quel modulo, e una ("a process that starts on a part of a signal") è falsa anche lì: `x` è il segnale intero. Una libreria in un file solo dà avvisi su righe che non fanno parte del circuito.
**Correzione possibile (non provata):** per `PIN`, guardare se la porta ha un `valuep` o un tipo `tri1`; per i fili, saltare quelli con un `PULL`; guardare solo i moduli raggiunti dal modulo più alto.

## F5 — BASSO: `{w, w} = 1`

`logic [23:0] w; always_comb begin w = a; {w, w} = 1; end` si ferma con `assignment to a REPLICATE` (ridotto da `g_typ_730000102`, in `findings/fz/g_typ_730000102_red.sv`). Si ferma con un messaggio, è una forma che quasi nessuno scrive: basta una riga nel piano.

## Cosa ho verificato / cosa NON ho verificato
- **Circuiti scritti a mano, giudicati con `FRONT_PLAIN=all`: circa 165** (`findings/a`, `s`, `r`, `n`, `t`, `fam`; una ventina Verilator li rifiuta). Blocchi veri: FIFO con due clock, SPI, UART, AXI-lite, somma in virgola mobile, SHA-256, CORDIC, divisore, ECC, TLB, RAM a due porte e asimmetriche, FIR, skid buffer con interfacce, VGA; forme rare: `bind`, `let`, `type()`, unioni, indici alla rovescia, `static`, nomi strani, file con CRLF. Nessun valore sbagliato.
- **Circuiti a caso con quattro generatori miei** (`tools/g_*.py`): `g_typ` (struct, unioni ed enum annidati, a caso anche gli intervalli, task e funzioni), 500 semi da 731.000.000: 378 uguali, 1 fermata già nel piano, 121 rifiutati da Verilator; `g_bit` (alberi di operazioni sui bit), 150 semi finiti e uguali, più circa 360 di una corsa che ho fermato io, senza segnalazioni; `g_lat` (latch in catena, porte di clock, più moduli), 190 uguali; `g_mod` (gerarchie con parametri, porte più larghe o alla rovescia): 160 senza segnalazioni (il totale stampato l'ho perso cancellando i file temporanei: lo ricavo dal fatto che i circuiti non uguali restano salvati, e non ce n'è nessuno; gli ultimi 4 li ho rifatti). In una prova prima, con dei `~clk` dentro, 11 danno `two answers`, tutti con la NOTE giusta sui processi che partono prima del primo fronte. Nessun `different`, `unwarned`, `no witness` o guasto.
- **I conti contro lo standard, non contro Verilator:** `tools/ev.py` calcola da solo il valore di espressioni con segni e larghezze mescolati (regole di IEEE 1800, 11.6-11.8): 680 espressioni, 60 prove l'una, contro il Verilator normale e `-O0`: 0 diverse (saltate le divisioni per 0 e il numero più piccolo diviso -1). `tools/exp.py`: 65 forme con il valore scritto a mano; 3 diverse, e in tutte e tre l'errore era nel mio conto.
- **Tempi:** circa 40 famiglie mie, quasi tutte a tre misure (`tools/fam*.py`), e 16 generatori del progetto (più `g_lat`) con 12, 24 e 48 moduli diversi fianco a fianco (`tools/many.py`): solo F2 cresce col quadrato fino a dare fastidio. Una netlist di 4.000 porte e 1.000 registri si traduce in 13 s.
- **L'avviso sugli indici** (`wraps`, nuovo): 16 forme, esce in tutte e 16; su `if (i < 4) m[i] <= d` esce anche se non serve (prudente).
- **Non contato come rilievo:** `assign y = f(a)` dove `f` legge anche `b` (`findings/f5/e1.sv`). Per `always @*` l'avviso c'è, per `assign` no; lo standard parla degli "operandi" e non è abbastanza chiaro per dire che la forma è sbagliata.
- **NON ho verificato:** i casi noti (`known.py`), gli errori messi apposta (`mutants.py`), `by_hand.py` e `guarded.py`; il giudice in sé (l'ho solo usato); i chip interi; i file di ChiBench (mai aperti); un secondo simulatore vero (qui non c'è: i valori con i ritardi vengono da Verilator `--timing`); la correzione di prova sui casi noti. La matrice da 96 l'ho provata solo con i tetti di 3 e 4 GB: con più memoria non so quanto ci metta.
- Una volta un mio programma (trasposta 128 x 128) è arrivato a 7,2 GB, oltre il limite di 3 GB dato ai lettori: l'ho fermato appena visto, dopo circa 5 minuti.

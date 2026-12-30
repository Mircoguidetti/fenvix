> **Quarantaseiesima lettura del giro 12 (30/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `b9720075`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 358-362).

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 3 BASSO, 5 AVVISO

# Lettura 46, revisore A (skill gstack `review`, modo "full review", tutti i passaggi fatti da me uno dopo l'altro)

Codice letto: `HEAD` = b9720075, contro 6f59f27c. I circuiti stanno in `findings/` (`alto/`, `avvisi/`, `p/`, ...), i programmi in `tools/`.

| N. | Voto | Che cosa | Dove | Circuito |
| --- | --- | --- | --- | --- |
| 1 | ALTO | `m[m[h].nxt] = d` con parole di più di 64 bit: Verilator normale e con `-O0` danno due valori, nessun avviso | manca una regola; il posto è `netlist.py:246` | `alto/e3.sv`, `alto/e4.sv` |
| 2 | ALTO | lista di segnali fermi fatti di più di 10 bit: due risposte, nessun avviso. Con 6f59f27c l'avviso c'era (`alto/q1.sv`) | `netlist.py:449-451` (`same_for_ever`), `graph.py:18` | `alto/q1.sv` |
| 3 | AVVISO | `turns.py` toglie un avviso vero se il ciclo ha un `++` dentro un `if` | `turns.py:30-32` e `73` | `avvisi/t1.sv` |
| 4 | AVVISO | `turns.py` toglie un avviso vero se l'indice è stretto e ha il segno | `turns.py:100-105` (`look`) | `avvisi/t2.sv` |
| 5 | AVVISO | `$signed(32'(w)) < 5`: l'avviso sul segno perso non esce più | `standard.py:1941-1951` (`KEEPING`) | `avvisi/r5.sv` |
| 6 | AVVISO | lo stesso avviso manca se il modulo ha due copie con larghezze diverse (mancava anche prima) | `standard.py:1955-1956` | `avvisi/r9.sv` |
| 7 | AVVISO | `m[idx_t'(n)]` con `idx_t` largo `(N > 1) ? $clog2(N) : 1`, o largo quanto dice una funzione | `standard.py:1964-1979` (`number_`) | `avvisi/c1.sv`, `avvisi/c2.sv` |
| 8 | BASSO | avviso falso su un instradatore: `rq[ds[i]][i] = 1` con `ds[i]` che vale solo da 0 a 4 | `execute.py` (`wraps`) | `z1.sv`, `z2.sv` |
| 9 | BASSO | l'avviso su `e10.sv` c'è ma dà la causa sbagliata (dice `split`, la causa è quella del n. 1) | come il n. 1 | `e10.sv` |
| 10 | BASSO | tre frasi dei documenti non vere | `CONSEGNA.md` cause 352, 354, 355; `PIANO.md` riga dello stato | - |

Nessun valore nostro sbagliato: nei due ALTO il nostro valore è quello dello standard (n. 1) o quello di `-O0` (n. 2). Il giudice vede tutti e due i casi: dice DUE RISPOSTE SENZA AVVISO. È il traduttore che non lo dice.

## 1. ALTO: un elemento largo scritto a un posto letto dallo stesso array

```systemverilog
typedef struct packed {logic [63:0] d; logic v; logic [2:0] nxt;} e_t; e_t q [8], n [8];
always_comb begin n = q; if (en) n[n[h].nxt] = '{d: d, v: 1, nxt: ae}; end
always_ff @(posedge clk) q <= n;
```

È una lista concatenata scritta nel modo normale. Comando: `FRONT_PLAIN=all python3 -I check.py findings/alto/e3.sv e3 - clk=2`

```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 14: output o: ours 0x0, Verilator 0x11200000000000 / ...
```

`tools/models.py` (stessi ingressi, un modello alla volta):

```
NOTES []
- public 76 different        -O0 public EQUAL
- plain  76 different        -O0 plain  EQUAL        -fno-expand plain EQUAL
```

**Perché.** Il C++ di Verilator scrive l'elemento una parola di 32 bit alla volta e ricalcola l'indice ogni volta. Dopo la prima parola l'indice può essere cambiato, e le altre finiscono in un altro elemento. Dal C++ di `alto/v3.sv` (`m[m[4][2:0]] = d`):

```
m[(7U & m[4U][0U])][0U] = ...
m[(7U & m[4U][0U])][1U] = ...
m[(7U & m[4U][0U])][2U] = ...
```

Lo standard calcola l'indice una volta sola: ha ragione il nostro valore, e Icarus dà il nostro (`v1`, `v3`, `h1`: `same`).
Succede in `always_ff` con `=` (`e4`), in `always_comb` (`e3`, `h2`), in una funzione (`f9`), in un `task` con argomenti `inout` (`i2`), con una parte dell'elemento (`h1`) e con elementi a due dimensioni (`h4`). Non succede con `<=`, sotto i 65 bit, in un vettore impacchettato, o quando è il lato destro a leggere l'array.
Il difetto c'era già prima di questo giro. L'ha trovato un generatore mio (`tools/rnd.py arr`): 7 circuiti senza avviso, tutti con questa forma, e tutti e 7 uguali con `-fno-expand`.

**Correzione (provata in una copia, `findings/correzioni_provate.diff`).** Un avviso in `all_remarks` quando un `ASSIGN` scrive un elemento di più di 64 bit e l'indice legge lo stesso array. Con la prova l'avviso esce su `e3`, `e4`, `v3`, `h1`, `f9` e l'esito diventa "due risposte". Non copre `e10`, dove l'indice passa da un `wire`: lì serve seguire il filo.

## 2. ALTO: `same_for_ever` si arrende sopra i 10 bit

```systemverilog
logic c; assign c = en & ~en;
wire [31:0] w = a & ~a;
always @(w or posedge c) q = 8'd5;
```

`python3 -I check.py findings/alto/q1.sv q1 - clk=2`:

```
6f59f27c: VERILATOR HA DUE RISPOSTE: ... NOTE a process with a list of signals that never change ...
HEAD:     DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output q: ours 0x0, Verilator 0x5 (316 in all ...
```

La stessa cosa con 4 bit (`alto/b4.sv`) ha l'avviso. Con un registro (`alto/q4.sv`, `r & ~r` di 32 bit) manca, ed è la forma che la causa 352 dice corretta.
**Perché.** `same_for_ever` usa `g.never`, che prova tutti i valori solo se i bit sono al massimo `TRIED = 10`; se sono di più risponde "non lo so", e la regola lo legge come "cambia". Prima `moves` provava 64 valori a caso, senza limite di bit.
**Correzione (provata).** Quando i bit sono troppi, 64 valori a caso: se il segnale non cambia mai si dà l'avviso. Con questa `q1`, `q4` e `q8` tornano "due risposte". Il generatore `ties` fa solo segnali di 1 bit: va allargato.

## 3. AVVISO: `turns.py` e il `++` dentro un `if`

```systemverilog
function automatic logic [7:0] f(input [9:0] y); int k; k = 0; f = 0;
 for (int i = 0; i < 10; i++) if (y[k++]) f[k] = 1; endfunction
```

`check.py findings/avvisi/t1.sv t1 - clk=2`: 6f59f27c dà l'avviso "an index with more bits than it needs", HEAD no. `other_simulator.py`: `DIFF q at tick 5: Icarus 2e, ours 2f`. Per lo standard `f[8]`, `f[9]`, `f[10]` non scrivono niente; tutti i modelli di Verilator, e noi, scriviamo `f[0]`, `f[1]`, `f[2]`.
Lo stesso con `if (k++ != 3)` (`t4`), `if (i > 4 && k++ > 100)` (`t3`), `if (++k == 20)` in un `repeat` (`avvisi/e3`), `if (y[k++])` con `f[k - 1]` (`e7`) e `if (k-- >= 0)` (`avvisi/e8`).
**Perché.** `value` tiene in `self.once` il risultato di un `EXPRSTMT`, ma `once` si svuota solo negli assegnamenti: dal secondo giro l'`if` ritrova il valore vecchio e `k` resta 1.
**Correzione (provata).** Svuotare `self.once` all'inizio di ogni `IF` e `LOOPTEST`.

## 4. AVVISO: `turns.py` e un indice stretto con il segno

`logic signed [2:0] k; ... k = i[2:0]; f[k] = y[i];` (`avvisi/t2.sv`; con un array `avvisi/d4.sv`): Icarus 4, noi a4; l'avviso c'era in 6f59f27c. Per lo standard `k` da 4 a 7 vale da -4 a -1 e non scrive niente. `look` confronta il numero senza segno (`v < 1 << w`).
**Correzione (provata).** Se l'indice ha il segno e il suo bit più alto è 1, non ci sta.

## 5. AVVISO: `$signed(32'(w)) < 5`

`w` è `logic signed [1:0][7:0]` e un suo elemento è letto prima. `check.py findings/avvisi/r5.sv r5 - clk=2`: avviso in 6f59f27c, niente in HEAD; Icarus 1, noi 0. Lo stesso `avvisi/r11.sv`. `KEEPING` prende il confronto con il segno come prova che il segno di `w` c'è ancora, ma qui viene dal `$signed` scritto fuori, dopo che `w` è già stato allargato con zeri.
**Correzione (non provata).** Non aggiungere a `right` un nodo `EXTEND`: è un allargamento senza segno.

## 6. AVVISO: due copie dello stesso modulo

`avvisi/r9.sv`: `sub #(16)` e `sub #(8)` con `32'(w) < 5`. Con una copia sola l'avviso c'è (`p/r10.sv`, `p/r12.sv`), con due no, anche in 6f59f27c. Icarus: `a at tick 12: Icarus 1, ours 0`. Con due larghezze `at["typed"](x)` dà `None`, e la riga dopo salta il caso.
**Correzione (non provata).** Guardare i tipi copia per copia, come fa `each_copy`.

## 7. AVVISO: la misura di una conversione fatta con `?:` o con una funzione

`typedef logic [((N > 32'd1) ? $clog2(N) : 1) - 1:0] idx_t; m[idx_t'(n)] <= d;` (`avvisi/c1.sv`): Icarus 9, noi 8, nessun avviso; con `4'(n)` (`avvisi/c0.sv`) c'è. Lo stesso con `width(9)'(n)` (`avvisi/c2.sv`). `tools/casts.py` prova più di 40 forme: mancano anche `N << 2`, `N % 5`, `N ** 2`, `N & 4`, `-N`, `$size(z)`, `$bits(k.a)`, un elemento di un parametro array e il parametro di un'interfaccia.
**Perché.** `number_` conosce solo `+ - * /` e `$clog2`.
**Correzione (non provata).** Prendere la larghezza della conversione dall'albero del passo `width`, dove Verilator l'ha già calcolata.

## 8, 9, 10. BASSO

- **8.** `z1.sv`, `z2.sv`: `ds[i]` è una scelta fra i numeri 1, 2, 3, 4 (e 0), `rq` è `[4:0][4:0]`: l'indice non esce mai, ma l'avviso c'è. È il modo comune di scrivere un router. Non cambia un valore.
- **9.** `e10.sv`: `wire [2:0] k = q[h].nxt; ... q[k] = '{...}` con `=`. Verilator normale 2 differenze, `-O0` e `-fno-expand` uguali. L'avviso parla del passo `split`.
- **10.** Causa 352: "chiede se il segnale vale sempre lo stesso qualunque cosa valgano registri, clock e ingressi": falso sopra i 10 bit. Causa 354: "Ora i nomi diventano numeri prima di guardare": falso per il n. 7. Causa 355: "Dove non lo sa, l'avviso resta": falso per i n. 3 e 4. `PIANO.md`, riga dello stato: "La quarantaquattresima lettura e le corse su GitHub devono ancora dirlo", ma la lettura da aspettare è la quarantaseiesima.

## Passaggi della skill

- Passo 1 e 3: letto tutto il diff di `front/` (12 file) e i pezzi di codice intorno; poi il traduttore intero **a campione**, non riga per riga (vedi sotto).
- Passo 4, lettore "cross-cutting": fatto da me con `specialists/cross-cutting.md`, l'unico specialista di questa versione di gstack (non c'è una lista a parte). Danni che non si annullano: nessuno trovato (il codice legge file, lancia Verilator e scrive in cartelle temporanee).
- Secondo modello (Codex): non installato, quindi quella copertura manca.
- `gstack-review-precision gate --read-only`: i 2 ALTO passano il controllo, tutti e due "blocking: yes".
- `Gate edits`: 3 punti segnati RH-13, tutti `# noqa: E731` (stile): non nascondono un errore. In `known.tsv` 88 righe tolte: 82 passano da "uguale o due risposte" a "uguale" (più severe), 1 da "stop" a "uguale", 1 a "due risposte", 4 non ricompaiono con la stessa chiave (non ho guardato perché). Nessuna prova allentata, fra quelle viste.
- Non eseguiti: `gstack-skill-start`, `gstack-skill-end`, `gstack-review-log` (manca `~/.claude/skills/gstack`, e scrivono fuori dalla mia cartella), commit, push, domande. Al codice in esame non ho fatto correzioni: le prove sono in una copia.

## Cosa ho verificato / cosa NON ho verificato

**Verificato, e giusto:**

- Circuiti miei a caso, contro Verilator, senza il risolutore: tabelle scritte a pezzi con `if`, `case`, `break`, `continue`, funzioni e indici che cambiano (`rnd.py arr`, circa 660) e liste di struct larghe (`rnd.py lk`, 426). Gli unici problemi sono i 7 del n. 1; dopo aver tolto quella forma dal generatore, 313 su 313 uguali. 2 circuiti su cui il modello di Verilator si ferma da solo.
- `all_written` nuovo: nessun valore sbagliato in quei circuiti, e tempi migliori di prima (512 scritture con condizione: 2,2 s contro 8,0 s).
- Generatori del progetto con semi nuovi, 25 circuiti ciascuno (`ze_pipes`, `zg_next`, `lanes`, `grid`, `zf_mixed`, `zd_ff`, `m_cdc`, `given`): su 200, 185 uguali, 3 due risposte con l'avviso, 7 fermate, 5 che Verilator rifiuta, 0 sbagliati, 0 senza avviso.
- Circa 50 circuiti scritti a mano: forme del linguaggio, clock e reset, un sistolico con interfacce, un sommatore in virgola mobile, banchi con clock spento da un latch, una FIFO con due clock. Tutti uguali o con l'avviso giusto. Un contatore che si azzera da solo con un reset asincrono si ferma con un messaggio: è già nel piano.
- Il giudice: 120 sbagli su 30 circuiti noti, con tipi di sbaglio nuovi (`misread.py` in una mia copia): 80 visti, 34 che non cambiano niente, 6 fermate, **0 scusati**. Altri 87 su 8 circuiti miei, con letture oltre la fine: 59 visti, 26 che non cambiano niente, 2 fermate, 0 scusati. Quindi `can_be` e `unborn` non hanno scusato niente qui.
- Tempi, traduzione e avvisi: 11 blocchi da chip AI (Booth 64 bit, allocatore, compattatore, trasposta 64x64, crossbar 32 x 512 bit, registri vettoriali da 1.024 bit) fra 0,5 e 8 s. Una rete 6x6 di instradatori: 67 s e 1 GB; cresce in modo lineare, circa 1,8 s per instradatore.
- `test_proof.py` (298.115 valori), `test_bounds.py` (1.500), `test_values.py`, `test_log.py`, `test_lanes.py` (8): a posto. `known.tsv` ha davvero 39.880 righe.

**NON verificato:**

- `misread.py memory` (memorie grandi): partito su 10 circuiti, non finito in 9 minuti; non ha stampato scusati, ma non conta come prova.
- La rete 8x8 di instradatori: gli avvisi non erano finiti dopo 280 s su una macchina molto carica. Dalla crescita stimo circa 2 minuti di processore (STIMA).
- Il giudizio di `t/g7.sv` (lista di posti liberi, 128 x 8) non è finito in 95 s: è tradotto in 5 s, ma non confrontato.
- La prova con il risolutore sui circuiti a caso: quasi tutti sono stati confrontati solo con i valori.
- `proof.py`, `solver.py`, `position.py`, `mixed.py`, `schedule.py` non riletti riga per riga. Non provati: la corsa dei casi noti, `table.py`, `starts.py`, `variants.py`, `blind.py`, ChiBench.
- Le correzioni dei n. 1, 2, 3 e 4 sono provate solo sui circuiti di questo rapporto (e `standard_check.py turn` su 200 circuiti, 0 senza avviso): non so se aggiungono avvisi falsi altrove.

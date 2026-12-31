> **Quarantottesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `f0a34d74`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 373-381).

NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 4 BASSO, 0 AVVISO

| n. | voto | dove | cosa |
|---|---|---|---|
| 1 | **ALTO** | `execute.py:950` | manca l'avviso sul pass `dfg` quando il salto (`return`, `disable`, `continue`) sta sotto una condizione che il cammino ha già escluso: Verilator dà due risposte, il circuito esce senza NOTE |
| 2 | MEDIO | `test_folded.py:22` | la prova non parte più: `Runner.made` è nato con l'ultimo commit e la prova non lo prepara |
| 3 | MEDIO | `netlist.py`, `read_of` e il controllo a riga 1604 | falso stop, non scritto nel piano: un processo con clock che usa una variabile locale e legge un registro scritto con `=` da un altro processo |
| 4 | BASSO | `netlist.py`, `find_clocks` | nato con l'ultima correzione: clock e reset scambiati quando nessuno li dice e un segnale di dati è fatto con il clock |
| 5 | BASSO | `netlist.py`, `shared_starts` | nato con l'ultima correzione: avviso falso sulla porta con un valore di partenza |
| 6 | BASSO | `netlist.py`, `undriven` (569-581) | avviso falso "un filo a cui nessuno dà un valore" su una variabile di ciclo |
| 7 | BASSO | avviso "an index with more bits than it needs" | avviso falso sull'ordinamento per inserzione |

I circuiti sono in `/tmp/rev_g48_a/findings/`. Prima di ogni comando: `source /tmp/rev_g48_a/env.sh` (porta in `front/`).

## 1. ALTO — due risposte di Verilator senza avviso

Circuito `findings/j/k8.sv`, una funzione che riguarda per sicurezza un segnale già controllato:

```systemverilog
nx = w;
if (push && !full) begin
  nx = w + 1;
  if (full) return w;          // qui full è già 0: non succede mai
  if (nx == 8'd200) nx = 0;
end
nx = nx ^ (nx >> 1);
```

- `FRONT_PLAIN=all python3 -I /tmp/rev_g48_a/tools/noclk.py /tmp/rev_g48_a/findings/j/k8.sv` → `unwarned DIFFERENZA tick 3: output y: ours 0x8, Verilator 0xe (241 in all)`
- `python3 -I other_simulator.py /tmp/rev_g48_a/findings/j/k8.sv:t` → `{'same': 1}`: Icarus dà il nostro valore. Il nostro è giusto, sbaglia il Verilator del cliente. Quello che manca è l'avviso.
- `FRONT_PLAIN=all python3 -I check.py /tmp/rev_g48_a/findings/j/k6.sv t - clk=2` (un ciclo con `continue`) → `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output y: ours 0x22, Verilator 0x3e (418 in all)`
- Stessa cosa con `j11.sv` (`disable`: 0x2 contro 0x23) e `k5.sv` (0x7c contro 0x20).
- Con un generatore nuovo (`tools/q_ex.py`, salti sotto condizioni prese da pochi segnali): 250 circuiti, 18 con due risposte. Sul codice di oggi uno dei 18 resta senza avviso: `findings/fz/q_ex_2060000078.sv`, `unwarned ... ours 0x5a, Verilator 0x8b`.

Causa, `execute.py:950`:

```python
if n["condp"][0]["type"] != "CONST" and known is None and self.jumps(n): self.jumped.add(jump)
```

`known` è la condizione decisa dal cammino (`decided`). Quando è decisa l'avviso si salta, ma il pass `dfg` di Verilator non sa che quella strada è impossibile e sbaglia lo stesso.

Correzione: `known is None` → `known != 1`. Provata: k8, k5, k6, j11 e il circuito del generatore diventano "due risposte" con l'avviso, e nessuno dei 250 resta senza. Costo: un avviso prudente in più su tre dei miei circuiti (k1, k2, j5) dove i modelli sono d'accordo. Con la condizione sempre vera (`known == 1`) non ho trovato differenze.

Il difetto non è nato con l'ultima correzione: c'è anche nella versione prima.

## 2. MEDIO — `test_folded.py` non parte più

`python3 test_folded.py 5 1` → `AttributeError: 'Runner' object has no attribute 'made'`.

`made` compare 0 volte in `execute.py` al commit 09727540 e 3 volte in f0a34d74. La prova costruisce un `Runner` a mano (`runner()`, riga 22) e non lo riempie. `CONSEGNA.md` (righe 156 e 159) dice "0 errori": sul codice di oggi non si può rifare, e riguarda proprio la parte appena cambiata.

Correzione: `r.made = (None, ())` in `runner()`. Provata: 26.113 scritture e 2.697 letture giuste; con le soglie basse 35.790 e 3.876 giuste. Quindi il codice è giusto, è rotta la prova.

## 3. MEDIO — falso stop con una variabile locale

Circuito `findings/n/o19.sv`:

```systemverilog
always_ff @(posedge clk) if (rst) cr = 0; else begin if (inc) cr = cr + 1; if (dec) cr = cr - 1; end
always_ff @(posedge clk) begin
  logic [3:0] n;
  n = cr > peak ? cr : peak;
  if (rst) n = 0;
  peak <= n; near <= n > lim;
end
```

`python3 -I check.py /tmp/rev_g48_a/findings/n/o19.sv t - clk=2` → `FERMATO: t.cr: made with = by a clocked process and read by another one (the order is not defined)`. Lo stesso con o4, o5, o7, o8, o10, o11, o12, o13, o15, o17, o18. Senza la variabile locale (o1, o6, o9, o14, o16) il circuito si traduce, con l'avviso.

La tabella della sezione 3 del piano (riga 134) dice che questa forma è "fatta", e il limite non è scritto. Fermarsi non dà valori sbagliati e il codice ha una corsa fra processi: per questo non è più di MEDIO, e si può discutere se è BASSO.

Causa vista su o10 stampando `read_of`: Verilator divide il processo in due passi, uno che fa la variabile locale leggendo `z` e uno che fa `y <= s` leggendo solo `s`. Per `y` il traduttore cerca `z` fra le letture di quel passo, non la trova e si ferma. Correzione possibile (non provata): quando un passo legge una variabile scritta con `=` dallo stesso processo, guardare anche i passi che la scrivono. Altrimenti scrivere il limite nel piano.

## 4. BASSO — clock e reset scambiati quando nessuno li dice

Circuiti `findings/n/ddr3.sv`, `ddr4.sv`, `ddr5.sv`. In ddr3 ci sono due `always_ff @(posedge arst or posedge clk)` e `dq = clk ? p : d`. Con `tools/ck.py`:

- oggi: `({'arst'}, {'clk'})`, cioè clock = arst e reset = clk;
- versione prima: `({'clk'}, {'arst'})`, giusto.

Il giudice (`tools/noclk.py`) dice ancora "same", ma muove solo il 33% dei bit. Con `clk=2` scritto a mano è tutto giusto (100%). `misread.py` su questo circuito vede ancora gli sbagli (3 `different`, 1 `no difference`).

Causa: in `find_clocks` (circa 2488-2491) `read` passa ora attraverso la logica e contiene anche il clock, e `data[1:]` scarta il primo. Correzione: quando tutti i segnali sono in `read`, tenere solo quelli letti direttamente, se ce n'è almeno uno. Provata sui 6 circuiti `ddr*.sv`: ddr3, ddr4 e ddr5, oggi scambiati, tornano giusti e gli altri 3 restano giusti.

## 5. BASSO — avviso falso sulle porte con un valore di partenza

Circuito `findings/n/p1.sv`: `input logic rn = 1'b1` collegato a `wire rn = rst_n & ~sft`. Tutti i modelli sono uguali ("0 differenze ... proved for all the states"), ma esce `NOTE variables connected through a port, and one of them has a value where it is declared`. Nella versione prima non usciva. Lo stesso con p2 e p3. Con p5 e p6 l'avviso è giusto: lì i modelli sono diversi.

Correzione: in `shared_starts`, nel ciclo su `self.edge`, saltare i processi che sono in `begun_ids`. Provata: l'avviso sparisce da p1, p2 e p3 e resta su p5 e p6, dove serve.

## 6. BASSO — avviso falso "un filo a cui nessuno dà un valore"

Circuito `findings/n/n2.sv`: `d = 0; y = a; if (d) for (int i = 0; ...) y[i] = a[7-i];`. Esce l'avviso su `t.unnamedblk1.i`, la variabile del ciclo. Lo stesso con n3 e n4, e anche nella versione prima.

Causa: `undriven` prende le letture da tutto il processo e le scritture solo dalle strade eseguite. Correzione possibile (non provata): contare le letture solo sulle strade eseguite.

## 7. BASSO — avviso falso sull'ordinamento per inserzione

Circuito `findings/g/insort_16.sv`: `s[j+1] = k` con `j` da -1 a N-2, quindi l'indice sta sempre fra 0 e N-1. Esce `NOTE an index with more bits than it needs: a write past the end goes to another element`. Tutti i modelli danno gli stessi valori.

## Cosa ho verificato

**Il metodo.** Skill gstack `review` completa, con tutti gli specialisti, fatta da me un passo dopo l'altro: prima la differenza e06e5c23..HEAD, poi il resto del traduttore. Cose che non ho potuto fare come dice la skill:
- gli aiuti `gstack-skill-start`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision` non sono stati lanciati, perché scrivono fuori dalla mia cartella;
- Codex non è installato e altri agenti sono vietati dal compito: la seconda voce e il passo "cross-cutting" li ho fatti da solo, quindi non sono indipendenti;
- in questa versione di gstack non c'è un file "checklist" a parte.

**Le soglie cambiate dalla differenza.** In `scale.py` due soglie sono più larghe (`grids`: `LEAST` per 2; `cost` 8/4 per i cicli) e in `variants.py` c'è un'eccezione nuova in `UNSEEN`. In `unseen.together` il controllo è più severo. Non ho provato che nascondano qualcosa.

**Circuiti giudicati con `FRONT_PLAIN=all` (anche `-O0`).**
- Circa 50 scritti a mano nelle cartelle a, c, d, e, f, w (moltiplicatori in virgola mobile, FIFO, arbitri, latch, clock fermati, AXI, SHA, Keccak, liste, code): 0 differenze.
- 85 forme piccole del linguaggio (`findings/s`): 81 con 0 differenze, 3 fermate in modi già scritti, 1 rifiutata da Verilator.
- 250 di `q_ex`: con la correzione del punto 1 nessuna differenza senza avviso. Con il codice di oggi ho rifatto solo i 18 con due risposte: 1 senza avviso.

**Circuiti giudicati con il giudice normale.**
- 200 di `q_ai`: tutti uguali.
- `q_brk`: i circuiti finiti sono tutti uguali con le soglie normali; con le soglie basse, 1 ha due risposte con l'avviso giusto e gli altri sono uguali.
- 60 di `loops` con le soglie basse: tutti uguali.

**Contro Icarus.** 350 di `q_ai`: 211 uguali, 137 che Icarus non sa leggere, 2 diversi con l'avviso (corsa fra processi). 103 miei: 60 uguali, 42 non letti, 1 con l'avviso (d03, valori x all'inizio). Nessun AVVISO trovato.

**Le scorciatoie nuove.** `twin.py` traduce lo stesso circuito con le scorciatoie mai, normali, sempre, poche e confronta: 576 circuiti di 18 generatori, nessuno diverso.

**Il giudice vede gli sbagli?** Sbagli miei messi nella lettura dell'albero: 13 circuiti miei (57 visti, 56 che non cambiano niente, 4 fermati) 2 circuiti miei più grandi (a04, f05) e una parte dei 35 circuiti noti. Nessuno scusato.

**Prove del progetto rifatte.** `test_values` (72.838 scritture), `test_log` (589.650), `test_graph` (1.500 grafi), `test_bounds` (800 grafi, 2.354 decisi): 0 errori. `test_folded` solo dopo la correzione del punto 2.

**Tempo e memoria.** 57 circuiti di `q_brk` con N = 16 e 32 e i miei più grandi (matrici 32, griglie 64, 256 moltiplicatori bf16, 4.300 porte): tutti sotto il minuto e sotto 1 GB, tranne uno. `findings/big/q_brk_114_32.sv` (codice a caso, un solo processo con cicli su matrici 32x32) chiede 47 s a Verilator, 33 s alla traduzione e 61 s agli avvisi, con 1,06 GB. Non è codice comune, quindi non lo conto come difetto.

## Cosa NON ho verificato

- Le correzioni proposte ai punti 3 e 6: scritte leggendo il codice, non provate. Quelle dei punti 1, 2, 4 e 5 le ho provate solo sui miei circuiti, non sulla lista dei noti. Per il punto 7 non ho cercato la causa fino in fondo.
- `brk1` e `brk_low` si sono fermati a 600 s prima del conto finale: nessun errore stampato, ma non so dire quanti circuiti hanno fatto. `brk2`, `brk3` e gli sbagli sui 35 circuiti noti si sono fermati per tempo prima della fine.
- Su `rot32.sv`, con lo sbaglio messo dentro, 7 prove su 9 sono finite per memoria (oltre 6 GB): il giudice lì non ha risposto.
- La lista intera dei circuiti noti, ChiBench, `blind.py`, `starts.py`, `variants.py` e il controllo a mano di `scale.py`: non rifatti.
- I circuiti con migliaia di processi.

## Nota sulle regole

Una volta ho creato per sbaglio un file di una riga fuori dalla mia cartella (`/tmp/l`) e l'ho cancellato subito. Per il resto ho scritto solo in `/tmp/rev_g48_a`.

Le correzioni provate ai punti 1, 4 e 5 sono in `/tmp/rev_g48_a/tools/corrections.diff`; le uscite delle prove lunghe in `findings/logs/`.

> **Terza lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `0861210a`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. Tutti corretti; i metodi degli array (B1) sono ora fra i limiti del piano. La correzione deve ancora passare da revisori nuovi (quarta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass3/reviewer_a/`, i generatori in `casi/round12/generators/`.

NON PULITO: 2 CRITICI, 2 ALTI, 1 MEDIO, 2 BASSI

# Revisore A, giro 12, terza lettura (traduttore Verilog -> FNX-IR, `front/`)

Ramo letto: `0861210a`. Base `4e21426c`, parte nuova `1502b58d..HEAD`. I percorsi delle prove partono da `/tmp/rev_g12p3_a/`.
Il codice in `repo/` non è stato cambiato. Le correzioni provate stanno in una copia (`fix/`) e in `findings/correzioni_provate.diff`.

| Voto | Sigla | Cosa succede | Dove | Prova |
| --- | --- | --- | --- | --- |
| CRITICO | C1 | Blocco, funzione o task con tre o più uscite (`disable`, `return`, `break`) che scrive un array a posti fissi: l'elemento viene scritto anche sulla strada che era già uscita. Nessun avviso. **Nuovo**: a `1502b58d` il valore era giusto | `execute.py:455` (`leave`) con `joined` | `findings/C1d_reset_disable.sv` e altri 4 |
| CRITICO | C2 | `break` e `continue` nello stesso ciclo (o due `disable` annidati) su un array: una scrittura vecchia viene rimessa dopo quella che la doveva coprire. Nessun avviso nei processi con clock. C'era già a `1502b58d` | `execute.py:473` (`merge`) | `findings/C2_break_continue.sv`, `C2c_disable.sv`, `C2b_comb.sv` |
| ALTO | A1 | `always @(segnale fisso)` che legge gli altri segnali dentro una funzione o un task: due risposte di Verilator senza NOTE | `tree.py:47` (`forgotten`) | `findings/A1_list_function.sv`, `A1b_list_task.sv` |
| ALTO | A2 | Minuti di tempo su codice normale di cifratura: moltiplicatore GF(2^163) oltre 240 s, PRESENT 31 giri 107 s, Keccak 8 giri 108 s, Keccak 24 giri fuori memoria a 3 GB | `execute.py:282` (`read`); `graph.py` (`extract`/`inner`) | `findings/A2*.sv` |
| MEDIO | M1 | Array scritto con `<=` da tre processi, uno in un ciclo: l'ordine degli altri due non è quello di Verilator, e la regola R2 del piano dice di sì. La NOTE c'è | `netlist.py:743` (`check_order`) | `findings/M1_two_tables.sv`, `M1b_three_writers.sv` |
| BASSO | B1 | I metodi degli array (`reverse()`, `sum() with`, `xor()`) si fermano con un messaggio, ma la sezione 3 del piano non li elenca | piano, sezione 3 | `hand/i/s2.sv` |
| BASSO | B2 | Il piano dice che `netlist.py` ha 1.351 righe: sono 1.359 | piano, sezione 2 | `wc -l` |

## C1, CRITICO: tre uscite, l'elemento è scritto anche da chi era già uscito

Circuito (`findings/C1d_reset_disable.sv`):

```verilog
always_ff @(posedge clk) begin : p
  if (rst) disable p;
  if (cmd[0]) begin m[0] <= d; m[1] <= 0; disable p; end
  m[0] <= m[1]; m[1] <= d;
end
```

Comando (prima `. tools/env.sh`): `FRONT_PLAIN=all python3 $C findings/C1d_reset_disable.sv C1d - clk=2`

```
C1d  DIFFERENZA tick 0: register C1d.m[1]: ours 0xa0, Verilator 0x0 / DIFFERENZA tick 8: register C1d.m[0]: ours 0xa0, Verilator 0x0 (321 in all)
```

Gli altri circuiti, stesso comando:

| File | Forma | Differenze in `check.py` |
| --- | --- | --- |
| `C1_three_exits.sv` | tre uscite in un processo con clock | 207 |
| `C1b_comb.sv` | la stessa in logica senza clock | 146 |
| `C1c_task_return.sv` | task con `return` | 298 |
| `C1e_task_put.sv` (modulo `v1`, `clk=2 rst`) | task corto con due `return`, chiamato due volte | 108 |

**Perché ha ragione Verilator.** Con `rst=1` il blocco finisce alla prima riga: per lo standard `m[1]` non cambia. Noi ci scriviamo `d`. Le quattro versioni provate (normale, `-O0`, `-O3`,
`--public-flat-rw`) danno tutte lo stesso valore, diverso dal nostro, su tutti e cinque i circuiti. Nessuna NOTE.

**Causa.** `leave()` unisce le uscite due alla volta, ma a ogni passo dà a `merge` la condizione di **tutte** le uscite. `joined()` (arrivata con `60e0f115`) usa quella condizione per
la scrittura unita: quindi la scrittura vale anche per le uscite non ancora unite. Con il codice di `1502b58d` C1d dà 0 differenze.

**Correzione provata.** A ogni passo passare solo la condizione delle uscite già unite, e quella totale solo all'ultimo:

```python
for k in reversed(range(len(ends) - 1)):
    e = ends[k]; way = path if k == 0 else self.g.either(e.path, out.path)
    out = self.merge(e.path, e, out, way); out.path = way
```

Con questa i cinque circuiti sono uguali alle quattro versioni.

## C2, CRITICO: `break` e `continue` insieme, una scrittura coperta ritorna fuori

Circuito (`findings/C2_break_continue.sv`):

```verilog
for (int i = 0; i < 2; i++) begin
  if (!req[i]) begin t[i] <= 8'h0; continue; end
  t[sel] <= d;
  if (last) begin t[0] <= a; break; end
end
```

`FRONT_PLAIN=all python3 $C findings/C2_break_continue.sv C2 - clk=2`

```
C2  DIFFERENZA tick 43: register C2.t[0]: ours 0xff, Verilator 0x0 (78 in all)
```

`C2c_disable.sv` (due `disable` annidati, senza cicli): 54 differenze, nessuna NOTE. `C2b_comb.sv` (senza clock): 56 differenze; lì c'è la NOTE generica sui salti da due blocchi, ma nessuna versione dà il nostro valore.

**Perché ha ragione Verilator.** Con `req=2, last=1, sel=0, a=1, d=0x20`: il giro 0 scrive `t[0]<=0`; il giro 1 scrive `t[0]<=0x20` e poi `t[0]<=1`. Vince l'ultima: 1. Le quattro versioni danno 1, noi 0x20.

**Causa.** `merge()` mette le due code una dopo l'altra (`p + q[k:]`) e il commento dice che l'ordine non conta perché le strade si escludono. Non è vero per una scrittura fatta **prima** della
divisione: la sua condizione è più larga della strada, quindi vale anche dall'altra parte e, messa in fondo, copre quella giusta.

**Correzione provata.** Stringere la condizione della seconda coda: `p + [Write(g.both(x.cond, b.path), x.address, x.low, x.data) for x in q[k:]]`. Con questa i tre circuiti sono uguali alle quattro versioni.

**Perché le prove del progetto non vedono C1 e C2.** Non ho trovato nei generatori del repo uno che metta insieme un array scritto e più uscite dallo stesso blocco. Il mio `tools/a_jump.py` lo fa: ha trovato C2 al seme 19. Conviene
aggiungerlo, o farne uno simile.

## A1, ALTO: due risposte di Verilator senza NOTE

`findings/A1_list_function.sv`:

```verilog
wire one = 1'b1;
function [3:0] f(input [3:0] x); f = a ^ x; endfunction
always @(one) y = f(4'd3);
```

`FRONT_PLAIN=all python3 $C findings/A1_list_function.sv l1 - clk=2`

```
l1 DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0xb, Verilator 0x0 (283 in all)
```

Con un task (`A1b_list_task.sv`, modulo `l3`) sono 274. Verilator normale segue `a`, con `-O0` resta 0. La stessa forma senza funzione (`A1_paragone_senza_funzione.sv`) ha la NOTE: manca solo questo caso.

**Causa.** `forgotten()` guarda solo le istruzioni del processo, non il corpo delle funzioni e dei task chiamati. **Correzione (non provata):** seguire anche i corpi chiamati, una volta ciascuno.
Il giudice qui fa il suo dovere: grida. È un caso raro nel codice vero, ma la pagina comune mette "due risposte senza NOTE" fra gli ALTI.

## A2, ALTO: minuti di tempo su codice normale

`python3 -I tools/tr.py FILE TOP clk=2` misura la sola traduzione. Verilator legge ognuno in 0,1-0,2 s.

| Circuito | Oggi | Con la correzione di `read()` |
| --- | --- | --- |
| Moltiplicatore GF(2^163), `A2_gf163_multiplier.sv` | verdetto del progetto (`check.apart(60)`): `('slow', 'more than 240 s', 300.2)` | 13,9 s |
| Prodotto senza riporti 128x128, `A2c_clmul_128.sv` | 127,6 s | 7,6 s |
| PRESENT, 31 giri in un clock, `A2d_present_31.sv` | 106,8 s | 3,5 s |
| Keccak-f[1600], 8 giri, `A2_keccak_8_rounds.sv` | 107,8 s | non misurato |
| Keccak-f[1600], 24 giri, `A2b_keccak_24_rounds.sv` | fuori memoria a 3 GB dopo 181 s | non misurato |

**Prima causa**, `execute.py:282`: ogni lettura di una variabile già scritta ripercorre **tutto** il suo valore per cercare se stessa. Il tempo cresce con il quadrato (27 secondi su 32 nel profilo).
**Correzione provata:** ricordare per ogni variabile i nodi già visti (`self.clean`) e passarli a `support`. È una riga.

**Seconda causa**, separata: in Keccak le rotazioni fanno scendere `extract`/`inner` di `graph.py` fino in fondo per ogni fetta diversa. Con 4 giri la correzione sopra porta solo a 10,1 s (erano 12,9). **Non ho trovato una correzione per questa.**

Non è una regressione: con il codice di `1502b58d` il prodotto a 64 bit prende 6,4 s, oggi 7,5.

## M1, MEDIO: tre processi scrivono lo stesso array, uno in un ciclo

`FRONT_PLAIN=all python3 $C findings/M1_two_tables.sv M1 - clk=2`

```
M1  DIFFERENZA tick 16: memory M1.m[0]: ours 0x7e, Verilator 0x52 / ... (56 in all; NOTE 2 values that depend on the order that Verilator gives to the processes: M1.m, M1.n)
```

Lo standard permette qualunque ordine fra processi diversi e la NOTE c'è: per questo non è critico. Però la regola R2 del piano dice che facciamo lo stesso ordine di Verilator, e qui nessuna versione dà tutti i nostri valori.
C'era già a `1502b58d` (43 differenze).

**Causa.** `check_order()` guarda se è "in un ciclo" uno dei **due** processi confrontati. Ma se un qualunque processo scrive quell'array in un ciclo, Verilator usa la coda per tutta la variabile.
**Correzione provata:** `not any(v in o.runner.unordered for o in self.owners[v])`. Dopo, M1 e M1b diventano "VERILATOR HA DUE RISPOSTE" e noi seguiamo la versione di riferimento.

## BASSI

- **B1.** `hand/i/s2.sv` si ferma con "CMETHODHARD is not supported". Basta aggiungere la forma alla sezione 3.
- **B2.** `netlist.py` ha 1.359 righe, la tabella della sezione 2 dice 1.351. Gli altri due conti che ho rifatto (627 e 1.397) sono giusti.

## Skill gstack `review`, full review, tutti gli specialisti

- **Letti:** `SKILL.md`, le sezioni, e la cartella `specialists/`, dove c'è un solo file (`cross-cutting.md`). Liste applicate da me, senza altri agenti, come chiesto.
- **Danni che non si annullano:** niente.
- **Errori silenziosi e strade di rottura:** C1, C2.
- **Limiti e misure grandi:** A2.
- **Pezzi che si parlano:** A1, M1.
- **Prove allentate** (`gstack-gate-diff 1502b58d`): 11 file guardati su 12, nessuna attesa allentata senza motivo; in `known.tsv` solo aggiunte.
- **`gstack-review-precision gate --read-only`:** C1, C2 e A1 accettati come bloccanti. A2 e M1 non bloccanti (A2 perché la riga è di prima di `1502b58d`). Per questo programma ho dato A1 e A2 come "CRITICAL", perché "HIGH" lo rifiuta: il voto vero resta ALTO.
- **Non fatto:** `gstack-skill-start/-end/-load` e `gstack-review-log` (scrivono fuori dalla mia cartella), `gh` e `fetch` (lavoro senza rete), Codex e il lettore trasversale (li lanciano altri, per ordine).

## Cosa ho verificato

- Letto tutto il codice di `front/` (traduttore e giudice), le modifiche `1502b58d..HEAD`, `PIANO.md`, `CONSEGNA`, `LEGGIMI`, i rapporti 25 e 26.
- Il mio giudice (`tools/jj.py`) usa un suo programma di prova e i suoi ingressi, contro quattro versioni di Verilator 5.054.
- **Circa 105 circuiti a mano:** FIFO, arbitri, pipeline, banchi di registri, clock fermati, FIFO a due clock, latch, interfacce, union, UART, decodifica RISC-V e altri. Tutti uguali, tranne i rilievi qui sopra, una gara con NOTE e le fermate.
- **Circa 3.000 circuiti a caso** (un'ottantina rifiutati da Verilator, circa 125 fermati con un messaggio), da sei generatori miei. Dai semi 100 in poi li ho fatti girare quasi tutti sulla copia corretta, così C1 e C2 non nascondevano altro:

| Generatore | Cosa fa | Esito |
| --- | --- | --- |
| `a_jump.py` | salti sopra array e struct | 294 uguali, 78 rifiutati da Verilator, 1 diverso (C2) |
| `b_types.py` | tipi annidati, union, stream | 58 uguali; altri circa 320 senza differenze non spiegate, fermato da me senza totale |
| `c_small.py` | variabili piccole, latch, clock interni | circa 150 uguali e 50 fermate; altri circa 900 senza differenze non spiegate, fermato da me senza totale |
| `f_hidden.py` | funzioni che toccano variabili del modulo | 405 a posto, 57 fermate, 0 senza NOTE |
| `c_multi.py` | array con più processi | 524 a posto, 21 fermate, 1 diverso (M1) |
| `h_idx.py` | posti calcolati sul bordo dei vettori | 18 uguali, 2 rifiutati; altri circa 160 senza differenze, fermato da me senza totale |

- **Tempo di blocchi normali:** giro AES 0,5 s, SHA-256 64 giri 1,6 s, Montgomery 256 6,1 s, scoreboard 1.024 1,5 s, RAM a latch 512x32 6,8 s.

## Cosa NON ho verificato

- `known.py` intero e le corse lunghe: vietate dalla consegna. Quindi **non so se le mie correzioni rompono un caso noto**: vanno rifatte lì prima di usarle.
- `test_graph.py 20000` e `fuzz.py gjump` (50 semi) non hanno finito nel tempo dato: nessun risultato.
- Il rapporto 27 l'ho letto solo in parte.
- I numeri del piano che vengono dalle corse lunghe non li ho rifatti.
- Quanto spesso C1 e C2 capitano nel codice vero: non l'ho misurato.
- La copia di Verilator con `--public-flat-rw` del mio giudice non ha `-fno-life-post`, che il progetto usa: i rilievi li ho rifatti anche con `check.py`.

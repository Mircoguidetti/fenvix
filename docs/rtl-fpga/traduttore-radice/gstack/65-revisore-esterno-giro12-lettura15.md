> **Quindicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `67ec78e0`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass15/reviewer_b/`.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO

Lettore B, quindicesima lettura del giro 12. Codice letto: `67ec78e0`. Tutto è in `/tmp/rev_g15_b` (`findings/`, `tools/`).
**Nessun valore diverso da Verilator, nessun guasto, nessun "senza avviso".** I rilievi sono: posti dove noi e Verilator diamo un valore diverso dallo standard e l'avviso manca, tempi, avvisi falsi.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | `a === 1'bz` su un ingresso o un registro normale: con `a = 0` vale 1 da noi e in Verilator, per lo standard vale 0. `(sda === 1'bz) ? 1 : sda` dà sempre 1: l'ingresso è perso. Nessun avviso | `front/standard.py:31`: i confronti `===` e `!==` sono esclusi apposta dall'avviso sulle cifre `z` | no |
| F2 | MEDIO | `always_comb` (o `always @*`) che legge una variabile e la scrive dopo (`y = en ? r : 0; en = ...;`): per lo standard `y` usa il valore di prima, noi e Verilator quello nuovo. Nessun avviso | manca in `front/standard.py` o `execute.py` | no |
| F3 | MEDIO | L'avviso "scrittura fuori dall'array" sparisce se lo stesso modulo è usato due volte, una con indice costante fuori misura (`m[8]`) e una con indice 0 | `front/standard.py`, `fitting` (ramo `low == high`) | chiuso a metà: prima l'avviso sugli indici costanti non c'era mai |
| F4 | MEDIO | Tempo degli avvisi che cresce circa come il cubo, con molti nomi in un solo `always_comb` insieme a dei latch: 512 latch 24 s, 1.024 oltre 280 s | `front/netlist.py:413` (`seen_through`), `:476` (`closers`) | no |
| F5 | BASSO | Avvisi falsi su codice comune: `##1` in un'asserzione preso per un ritardo `#`; registro a scorrimento usato con due larghezze; `supply0`/`supply1`; `pullup` con `bufif1` | `front/standard.py`, `front/execute.py:372` (`wraps`) | in parte |
| F6 | BASSO | Un filo con due `assign` diversi (`assign w = a; assign w = b;`): vince il primo, per lo standard è x quando sono diversi. Nessun avviso (con due `buf` invece ci si ferma) | manca in `front/standard.py` | no |

Ambiente: `. tools/env.sh`. `tools/jj.py FILE` giudica ogni modulo `t_*` con `FRONT_PLAIN=all`; `tools/sim.py` stampa le uscite di 4 Verilator; `tools/fsim.py` quelle del normale e di `-O0`.

## F1. ALTO: confronto con `z` su un segnale normale

`findings/f1/t_g1.sv`:
```
module t_g1(input clk, input a, output y, z); assign y = (a === 1'bz) ? 1'b1 : a; assign z = a !== 1'bz; endmodule
```
`python3 -I tools/sim.py findings/f1/t_g1.sv t_g1 "a=0;a=1;a=0" y,z` (normale, `-O0`, `-O3`, `--public-flat-rw`: tutti uguali):
```
y=1 z=0 | y=1 z=1 | y=1 z=0          per lo standard: y=0 z=1 | y=1 z=1 | y=0 z=1
```
Il giudice: `same | 0 differenze (0 registers, 0 memories, 3 operations, 50% of the bits moved)`, **nessuna NOTE**.
Lo stesso con un registro (`t_g3.sv`: `if (r === 8'hzz)` è vero quando `r` è 0). In un ricevitore (`t_h1` in `t_h.sv`), `wire s = (sda === 1'bz) ? 1'b1 : sda;` seguito da un registro a scorrimento: il registro prende sempre 1 (`q` = 1, 3, 7 con `sda` = 0, 1, 0; il giusto è 0, 1, 2).

- **Perché il giusto è l'altro.** IEEE 1800, 11.4.5: `===` confronta anche `x` e `z` cifra per cifra. 0 non è `z`, quindi il risultato è 0. Qui il segnale ha sempre un valore certo, non c'è di mezzo nessuna x.
- **Perché manca l'avviso.** Il piano (R5) promette un avviso per le "cifre `z`". `standard.py:31` mette `EQCASE` e `NEQCASE` fra i posti dove una `z` va bene. È vero su un filo interno a tre stati (`t_g2`, `t_g8` in `findings/a/w1.sv`: lì il valore è giusto), non su un segnale normale.
- **Perché ALTO, e il dubbio.** Tutte le versioni di Verilator danno il nostro valore, quindi non è CRITICO. L'elenco dei voti non nomina "uguale a Verilator, diverso dallo standard, senza avviso": dice solo che è un rilievo. Ho messo ALTO perché è un modo comune di scrivere un piedino o un I2C, il valore sbagliato è certo e l'ingresso si perde del tutto. Chi conta solo le differenze fra Verilator può leggerlo come MEDIO.
- **Correzione (provata in una copia, `findings/f1/proposed.diff`):** togliere `EQCASE` e `NEQCASE` da quella riga: `t_g1`, `t_g3` e `t_h1` hanno l'avviso. Esce anche sui fili a tre stati, dove il valore è giusto: meglio darlo solo se l'altro lato non è un filo che può restare a `z`, e con un testo suo. Non provata sui casi noti.
- Vicino a questo: `if (s == 3'b10x)` (`t_g6.sv`) con `s = 4` è vero da noi e in Verilator; per lo standard è x, quindi si va nell'`else`. Nessun avviso sulle cifre `x`.

## F2. MEDIO: `always_comb` con le istruzioni in un altro ordine

`findings/f2/t_o5.sv`:
```
always_comb begin y = en ? r : 8'h00; z = y == 0; en = st & op[0]; r = op[1] ? a + b : a - b; end
```
Con `a=5, b=3`: `st=0,op=0; st=1,op=1; op=3; st=0`:
```
noi e Verilator (normale e -O0):   y = 0, 2, 8, 0
standard:                          y = x, 0, 2, 8
```
Al secondo passo `en` letto da `y` vale ancora 0; poi `y` prende sempre i valori della volta prima. `t_o6.sv` è lo stesso con `always @*` e un registro; `t_e4.sv` è la forma più piccola (`y = t; t = a;`).

- **Perché.** IEEE 1800, 9.2.2.2.1: le variabili scritte dentro un `always_comb` non lo fanno ripartire. Con `always @*` la variabile è nella lista, ma cambia mentre il processo sta girando, e lì nessuno aspetta il suo cambiamento. Quindi c'è un solo passaggio, nell'ordine del testo.
- Verilator lo sa: `--lint-only -Wall` su `t_o5` dice `%Warning-ALWCOMBORDER: always_comb reads 'en' before assigning it later in the same block`. Il traduttore lancia Verilator con `-Wno-lint` e quel messaggio si perde. Il giudice: `0 differenze`, nessuna NOTE. Il piano non ne parla.
- **Perché MEDIO:** il nostro valore è quello che darebbe il chip vero dopo la sintesi; è diverso solo da un simulatore a eventi.
- **Correzione (non provata):** un avviso quando un processo di logica legge una variabile (tutta) prima di scriverla e poi la scrive su ogni strada. Il caso in cui una strada non la scrive si ferma già.

## F3. MEDIO: l'avviso di scrittura fuori misura si perde con due copie del modulo

`findings/f3/`: `module pw #(parameter P=0)(...); logic [7:0] m [8]; always_ff @(posedge clk) m[P] <= d; ...`
```
t_q1: solo pw #(8)              ->  NOTE an index with more bits than it needs ... line 2
t_q2: pw #(8) e pw #(0)         ->  0 differenze, nessuna NOTE
t_q3: generate, m[i*8], i=0,1   ->  solo la NOTE sull'ordine dei processi, non quella sull'indice
```
Con la memoria che parte da 0 (`k1.sv`), `pw #(8)` scrive `m[0]`: `y=5` al primo fronte in Verilator e da noi; per lo standard `m[8]` non esiste e `y` resta 0.

- **Causa.** `fitting` tiene gli indici costanti per posto nel testo e per valore **dopo** il taglio: 8 tagliato a 3 bit è 0, uguale allo 0 giusto dell'altra copia, e basta una copia giusta per spegnere l'avviso.
- **Correzione (non provata):** se per quel valore c'è almeno una copia sbagliata, dare l'avviso (prudente), oppure guardare solo le copie che ci sono davvero nell'albero dopo i `generate`.

## F4. MEDIO: tempi

`T=... bash tools/lim.sh fam_c NOME=MISURA` (secondi di traduzione, poi degli avvisi, senza Verilator); testi in `findings/f5/`:

| famiglia | misure | avvisi, secondi |
|---|---|---|
| `bank`: n latch con nomi separati, abilitazioni e lettura in un solo `always_comb` | 128 / 256 / 512 / 1.024 | 0,4 / 2,4 / 24,4 / **interrotto a 280 s** (tutto il lavoro) |
| `reop_one`: lo stesso, con latch da un bit | 150 / 300 / 450 | 0,5 / 2,7 / 12,5 |
| `reop_chain`: ogni latch chiuso da un filo fatto con quello prima | 60 / 240 / 480 | 0,1 / 2,9 / 21,4 |
| `stages`: tre `always_comb` in fila da n segnali, senza latch | 200 / 400 / 800 | 0,3 / 1,8 / 11,9 |

- **Causa** (profilo di `reop_one`): `seen_through` è chiamata una volta per ogni variabile letta dal processo, e ogni volta ripassa tutte le letture del processo per ognuna delle sue scritture. In `reop_chain` è `closers`. Il codice di prima (`c20d7f0d`) ha tempi uguali (12,1 s per `reop_one=450`, 5,8 s per `reop_chain=300`).
- **Perché MEDIO:** servono centinaia di latch con un nome ciascuno nello stesso processo. Con un array (`latch_rf1`, 512 parole) gli avvisi prendono 0,2 s. `scale.py` non ha famiglie con i latch in un processo solo.
- **Correzione (non provata):** in `seen_through` aprire ogni processo una volta sola per chiamata, e ricordare il risultato per variabile.

## F5. BASSO: avvisi che dicono una cosa falsa

Non spiegano differenze (`set()`), quindi non ne nascondono. File in `findings/f4/`.
1. `t_d1.sv`: `assert property (@(posedge clk) ... |-> ##1 !s)`. NOTE "a delay (#): ... no time goes by there". `##1` è un colpo di clock dentro l'asserzione, il circuito non ha nessun ritardo. Nato con l'ultima modifica (`DELAY`), e le asserzioni con `##` sono dappertutto. Correzione: guardare solo i `DELAY` fuori dalle asserzioni.
2. `t_q4.sv`: `for (int i=0;i<W;i++) q[i] <= ...` in un modulo usato con `W=8` e `W=3`. NOTE "a write past the end goes to another element". Falso: con una copia sola (`t_q5.sv`) non esce. È lo stesso difetto di F3 visto dall'altra parte: l'indice 5 della copia larga è confrontato con l'array della copia stretta.
3. `t_u18.sv`: `supply1 s; supply0 [3:0] g;` da soli danno "a wire driven with a strength".
4. `t_pull` in `findings/a/a1.sv`: `pullup(y); bufif1(y, a, clk);`. NOTE "give 0 there"; il valore è 1, giusto. La correzione della lettura scorsa vale solo per `assign`.

## F6. BASSO: due `assign` sullo stesso filo

`findings/f4/t_d7.sv`: `assign w = a; assign w = b;`. Uscita uguale ad `a` in 4 versioni di Verilator e da noi; per lo standard è x quando `a` e `b` sono diversi. Nessun avviso e nessuna fermata. BASSO perché x non è un altro valore certo ed è un errore di chi scrive il circuito; il piano parla solo del caso con una costante.

## Cosa ho verificato / cosa NON ho verificato

- **Circuiti scritti a mano: circa 210 giudicati con `FRONT_PLAIN=all`** (`findings/a`, copie in `findings/x`; una decina Verilator li rifiuta). Pacchetti, classi con parametri, interfacce in array, strutture come porte di clock, vettori di clock, commenti `verilator` nel testo, macro, RAM a due clock, I2C, UART, FIFO, primitive, array di istanze, intervalli alla rovescia. Nessun "diverso", "senza avviso" o guasto.
- **Valori contro lo standard, rifatti a mano:** 50 espressioni in `b1.sv` (48 giuste; due leggono fuori da un vettore, dove lo standard dà x e l'avviso c'è), più circa 60 forme piccole in `a2`, `n1`, `o1`, `p1`, `u1`, `w1`. Da qui vengono F1 e F2. Di `n1.sv` ho letto solo le uscite fino a `t_e5`, le altre no.
- **Circuiti a caso:** `tools/g_soc.py` (sistemi di blocchi veri, semi da 830.000.000): 251 uguali, 5 "due risposte" con avviso, 1 fermata, 60 rifiutati da Verilator per un mio errore nel generatore. `tools/g_odd.py` (intervalli negativi e alla rovescia, cicli, `break`, pezzi mobili; semi da 831.000.000): 419 uguali, 25 fermate per `{x, x} = ...` (già nel piano), 7 rifiutati. `tools/g_line.py` (16 generatori del progetto con `` `line `` prima di ogni processo, così molti processi hanno lo stesso posto; semi da 832.000.000): 294 uguali, 28 "due risposte", 4 parziali, 58 fermate, tutte con la stessa fermata anche senza `` `line ``. Le "due risposte" non le ho rifatte a mano.
- **Tempi:** 19 famiglie di blocchi veri (`tools/fam_b.py`: AES, ROB, CAM, CRC, arbitri, moltiplicatori, macchine a stati grandi): tutte sotto 5 s, tranne l'ordinamento a bolle di 48 elementi (15 s, vettore scritto a pezzi: già nel piano) e 700 registri in un processo (7 s). Altre 20 in `tools/fam_c.py` (due si fermano): oltre a quelle di F4 cresce col quadrato solo una catena di latch tutti aperti insieme (800: 4 s, 1.600: 15 s). Una prova con molte misure grandi insieme ha finito la memoria della macchina: da lì in poi ho messo un tetto di 3 GB.
- **NON ho verificato:** casi noti, `mutants.py`, `by_hand.py`, `guarded.py`, `scale.py` interi; il giudice in sé; i chip interi; i file di ChiBench (mai aperti). Non c'è un secondo simulatore qui: i valori "per lo standard" di F1, F2, F3 sono calcolati a mano dal testo della regola, e i numeri dei paragrafi sono a memoria. Per `bank=1024` non so quanto ci metta davvero. Per una parte del tempo ho avuto più di due processi insieme (due corse a caso e un giudizio).

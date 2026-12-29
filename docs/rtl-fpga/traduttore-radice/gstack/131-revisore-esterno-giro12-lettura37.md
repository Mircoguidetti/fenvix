> **Trentasettesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `c60d9743`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 288-296).

NON PULITO: CRITICO 0, ALTO 2, MEDIO 1, BASSO 3, AVVISO 0

# Lettore B, trentasettesima lettura

Nessun valore sbagliato del traduttore, nessun blocco. I due alti riguardano il giudice: su circuiti piccoli e comuni la dimostrazione si spegne per TUTTO il circuito, e un errore messo apposta in una parte che non c'entra passa. Il giudice in quei casi scrive `NOT PROVED`, quindi non dice il falso; ma i circuiti sono piccoli e normali, e il PIANO dice che si spegne solo la parte che dipende.

| N. | Voto | Che cosa | Dove |
|---|---|---|---|
| A1 | ALTO | Un vettore che dipende da se stesso bit per bit (catena di priorita', riporto, albero di somme con `generate`, `lzc` di PULP) spegne la dimostrazione di tutto il circuito. In `t11` (202 operazioni) un contatore sbagliato li' accanto non viene visto | `proof.py` 932-950 (`possible`, `until`, `again`) |
| A2 | ALTO | Una memoria scritta su un clock fatto dentro (clock diviso) spegne la dimostrazione di tutto il circuito. In `v4` (45 operazioni) un contatore sbagliato, su `clk`, non viene visto | `proof.py` 1265 |
| M1 | MEDIO | PIANO sezione 4 e CONSEGNA 277 dicono che si spegne solo quello che dipende: falso per A1 e A2. E `too large` non vuol dire solo "piu' di 600.000 operazioni": esce anche a tempo scaduto | `PIANO.md` riga 194, `CONSEGNA.md` riga 478 |
| B1 | BASSO | La risposta del giudice dipende da quanto e' carica la macchina: lo stesso errore in `t6` visto a macchina libera, non visto a macchina carica | `proof.py` 146 e 937 |
| B2 | BASSO | NOTA falsa sul clock spento con un latch (clock gating), quando l'abilitazione e' scritta con valore di partenza e poi `if` | `netlist.py` 295-304 |
| B3 | BASSO | LEGGIMI dice 71 famiglie in `scale.py`; sono 81 | `LEGGIMI.md` riga 34 |

I circuiti sono in `/tmp/rev_g37_b/findings/`. Prima di ogni comando: `source /tmp/rev_g37_b/env.sh; P=/tmp/rev_g37_b/findings`.

## A1 (ALTO). Una catena o un albero in un vettore spegne tutta la dimostrazione

Circuito `p/t11.sv`: 32 richieste con priorita', e accanto un contatore che non le usa.

```
wire [32:0] k; assign k[0]=0;
for(genvar i=0;i<32;i++) begin assign g[i]=r[i]&~k[i]; assign k[i+1]=k[i]|r[i]; end
always_ff @(posedge clk) begin if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
```

`python3 -I check.py $P/p/t11.sv t11 - clk=2`
-> `0 differenze (2 registers, 202 operations, NOT PROVED: the program of Verilator goes round too many times, 195 limits all tried)`

Errore messo nella traduzione: il confronto `x*y==32'h51` (nodo 16) vale sempre 0.
`ONLY="eq always 0 in node 16" python3 -I /tmp/rev_g37_b/tools/unseen3.py $P/p/t11.sv:t11`
-> `not seen, NOT PROVED: the program of Verilator goes round too many times`; stato in cui cambia: `v = 1, x = 3, y = 1b`. x e y sono ingressi, quindi ci si arriva sempre. `unseen3.py` e' il loro `unseen.py` con la scelta di un solo errore.

Controprova: `p/t11c.sv`, stesso contatore, priorita' scritta `r & -r`: dimostrato per tutti gli stati, e lo stesso errore viene VISTO.

Altri circuiti comuni che si spengono interi, rifatti alla fine a macchina quasi libera:

| Circuito | Che cos'e' | Operazioni | Testo |
|---|---|---|---|
| `p/t9` | albero di 16 somme in un array 2-D | 48 | goes round too many times |
| `v/v1` | moltiplicatore 6x6 a riporto salvato | 71 | a loop of the scheduler with no known end |
| `p/p2` | `lzc` di PULP, 23 bit | 135 | a loop of the scheduler with no known end |
| `p/t8` | priorita' a catena, 32 richieste | 187 | goes round too many times |
| `v/v2` | sommatore Kogge-Stone 16 bit | 207 | a loop of the scheduler with no known end |
| `p/p3` | due `rr_arb_tree` di PULP, 5 e 7 ingressi | 215 | too large |
| `p/t3` | riporto a 32 bit | 225 | goes round too many times |
| `v/u1_32` | catena di 32 `ready` | 260 | goes round too many times |

Con 100 secondi invece di 30, `t3`, `t8`, `t9`, `p2` e `p3` restano spenti.

Causa: Verilator ripete il blocco finche' il vettore non cambia piu'. `until`/`again` chiedono al risolutore, a ogni giro, se il giro dopo e' possibile (`possible`). In `t4` 22 secondi su 31 vanno li'. Quando i passi, i giri o il tempo finiscono, `Enough` spegne tutto.

Come correggere (proposta, non provata): (1) ripetere il corpo senza chiedere al risolutore, finche' i termini non cambiano piu', guardando il confronto un pezzo alla volta; (2) quando non basta, dare "qualsiasi numero" solo ai segnali scritti da quel ciclo e continuare con il resto. Il secondo passo da solo basta a far vedere l'errore di `t11`.

## A2 (ALTO). Una memoria su un clock diviso spegne tutta la dimostrazione

Circuito `w/v4.sv`: `d2` e' `clk` diviso per due, `always_ff @(posedge d2) if(we) m[wa]<=d;`, e su `clk` un contatore `c<= x*y==32'h51 ? c+x : c-1`.

`python3 -I check.py $P/w/v4.sv v4 - clk=2`
-> `0 differenze (10 registers, 1 memories, 45 operations, NOT PROVED: writes of a clock made inside, 47 limits all tried ...)`

Errore: `x*y==32'h51` (nodo 40) sempre 0.
`ONLY="eq always 0 in node 40" python3 -I /tmp/rev_g37_b/tools/unseen3.py $P/w/v4.sv:v4`
-> `not seen, NOT PROVED: writes of a clock made inside`. Cambia con `x = 1, y = 51` (esadecimale).

Controprova: `w/v5.sv`, uguale ma con la memoria su `clk`: lo stesso errore (nodo 29) viene VISTO, `proved 27 of 28`.
Anche `w/v3.sv` (23 operazioni) si spegne intero.

Codice, `proof.py` 1265: `if net.late_writes: raise Enough("writes of a clock made inside")`.

Come correggere: confrontare la memoria dopo aver applicato le scritture in ritardo, oppure lasciare aperta solo quella memoria e quello che la legge.

## M1 (MEDIO). I documenti dicono di piu' di quello che succede

- PIANO riga 194: le "scritture di un clock fatto dentro" spengono "solo quello che ne dipende, non tutto il circuito". Falso: `v3` e `v4`.
- PIANO riga 194: "Con piu' di 600.000 operazioni il testo dice `too large`". Lo dice anche quando scadono i 30 secondi (`proof.py` 146, la condizione ha due parti). `p3` ha 215 operazioni nella traduzione; `t4` ne ha 24 e lo ha detto a macchina carica.
- PIANO riga 194: per il tetto di tempo parla solo di "matrici con migliaia di registri". `t9` ha 1 registro e `t11` ne ha 2.
- CONSEGNA 277: "un sommatore fatto con `generate`, un albero di somme" dati per corretti. Alcune forme si' (`t1`, `t2`, `t5`, `t7`, `t10`), altre no (`t3`, `t9`).

Come correggere: chiudere A1 e A2, oppure scrivere questi casi nella sezione 4.

## B1 (BASSO). La risposta dipende dal carico della macchina

`p/t6.sv` (albero di 8 somme e un contatore, 40 operazioni). Stesso circuito, stesso errore (`eq always 0 in node 41`):
- macchina carica (carico circa 5-6): tutto spento (`too large`, un'altra volta `goes round too many times`), errore NON visto;
- macchina quasi libera (carico circa 2,5): `proved 4 of 6`, errore VISTO.

Anche `p/t4` passa da tutto spento a `proved 1 of 2`, e `p/n2` da tutto spento a `proved 9 of 11`. Causa: il tetto e' in secondi di orologio (`time.monotonic()`). Correzione: contare il tempo di processore, o meglio i passi.

## B2 (BASSO). NOTA falsa sul clock gating

`v/w3.sv`:
```
always_comb begin en=0; if(c) en=we; end
always_latch if(!clk) l=en;
wire g=clk&l;
always_ff @(posedge g) q<=d;
```
`python3 -I check.py $P/v/w3.sv w3 - clk=2`
-> `0 differenze (... NOTE a signal that starts processes and that a process writes with = more than once: if it goes up and down again in the same instant, for the standard it is an edge ...: w3.en)`

Il latch lascia passare `en` solo con `clk=0`, e li' `g` vale 0: un salto di `en` non puo' mai diventare un fronte di `g`. Uguale in `v/w1` e `v/w4`. `v/w2`, con l'abilitazione in un solo `assign`, non ha la nota. Non l'ho trovata tra gli avvisi di troppo elencati nel PIANO. Correzione: non seguire la strada che passa da un latch chiuso quando il clock e' alto.

## B3 (BASSO). LEGGIMI, riga 34

Dice 71 famiglie; `len(scale.FAMILIES)` da' 81.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Circa 140 circuiti scritti a mano (moltiplicatori sistolici, bfloat e fp, memorie con byte, FIFO, arbitri, commutatori, clock divisi e spenti, blocchi PULP, stile Chisel e HLS, AXI, CAM). Nessuna differenza con Verilator, tranne le fermate gia' elencate nel PIANO e i circuiti che Verilator rifiuta. Molti anche contro `-O0`.
- 101 circuiti generati con tabelle e vettori: 101 con 0 differenze.
- 143 circuiti generati con clock derivati e memorie: 132 con 0 differenze, 4 "due risposte" di Verilator con la NOTA, 7 fermate dichiarate. In 81 su 143 esce `writes of a clock made inside` (il generatore cerca apposta questa forma: non e' la frequenza nel codice vero)
- 15 tipi di errore messi nel sorgente del traduttore: ognuno che cambiava la traduzione e' stato visto, o ha fatto fermare.
- `test_proof.py 60 777123`: 192.075 valori, tutti giusti.
- Icarus: 38 circuiti uguali; gli altri Icarus non li esegue.
- Tempi: 1.024 celle sistoliche circa 30 s di processore, commutatore 64x64 con arbitri 21 s. Nessun tempo che blocca.
- Letto tutto `proof.py` e le differenze degli altri file.

NON verificato:
- Se le correzioni proposte bastano: non le ho scritte.
- I minuti di `unseen.py` su `p2`, `p3`: finiti fuori tempo, quindi per loro ho solo il `NOT PROVED`, non un errore passato.
- `standard.py` e `netlist.py` interi, `cxx.py`, il primo stato dopo gli `initial`.
- Corse lunghe, elenco noto intero, ChiBench: non aperti, come chiesto.
- Le ultime generazioni (circa 80 circuiti preparati) non le ho giudicate: ho fermato io le corse per finire in tempo.

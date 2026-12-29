> **Trentasettesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `c60d9743`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 288-296).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO, 0 AVVISO

# Lettura 37, lettore C (il cliente)

| N. | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| C1 | ALTO | `proof.py`, `Model.until` e `Model.possible` (circa righe 932-950) | Su alberi e catene scritti in un vettore solo (l'arbitro `rr_arb_tree` di PULP, un massimo ad albero, una somma in fila, un sommatore a prefissi) la dimostrazione non si fa **per niente**, anche con 15 operazioni. Sull'arbitro a 7 porte (166 operazioni) uno sbaglio vero messo nel traduttore passa come `same`, "0 differenze ... 502 limits all tried" |
| C2 | BASSO | `standard.py`, `span` (circa riga 2340) | Avviso falso "an index with more bits than it needs" quando la posizione di una scrittura è un conto con `$clog2(...)` dentro, per esempio `y[$clog2(N)-1-i] = ...` |
| C3 | BASSO | `PIANO.md` sezione 4, `proof.py` riga 146 | Il testo `too large` è spiegato come "più di 600.000 operazioni", ma esce anche quando finiscono i 30 secondi, su circuiti di 166 operazioni |
| C4 | BASSO | `LEGGIMI.md` | Dice che `scale.py` ha 71 famiglie; nel codice sono 81 |

Nel **traduttore** non ho trovato nessun valore sbagliato, nessuna rottura, nessuna fermata fuori dall'elenco del piano e nessun tempo di minuti.

## C1 (ALTO): il giudice non dimostra niente su alberi e catene in un vettore, e lì uno sbaglio passa

**Circuito.** `findings/g/pulp.sv:pulp`: l'arbitro ad albero di `common_cells` (PULP), riscritto da me a memoria, con 7 porte, più il suo `lzc`. 6 registri, 166 operazioni. È uno dei pezzi più usati nei chip aperti.

**Il giudice sul circuito giusto:**
```
FRONT_PLAIN=all python3 -I check.py findings/g/pulp.sv pulp - clk_i=2
0 differenze (6 registers, 0 memories, 166 operations, 100% of the bits moved, NOT PROVED: too large, 509 limits all tried; NOTE a wire, or some of its bits, that nothing gives a value to ...)
```

**Il giudice con un traduttore che sbaglia.** Ho fatto uscire la traduzione con un confronto perso (nodo 57, `ule [43, 30]`, sempre 0) e ho lanciato `check.judge` intero:
```
FRONT_PLAIN=all python3 -I tools/wrong_translator.py findings/g/pulp.sv:pulp 57 ule '[43,30]' 0
same 0 differenze (6 registers, 0 memories, 166 operations, 100% of the bits moved, NOT PROVED: too large, 502 limits all tried; NOTE a wire, or some of its bits, that nothing gives a value to ...)
```

**Lo sbaglio è vero.** Le due reti, partite dall'inizio con gli stessi ingressi e senza stati messi a mano (`tools/two.py`), danno uscite diverse in 145 tick su 4.000 (ingressi scelti da me: `gnt_i` sempre 1, `flush_i` sempre 0):
```
tick 20 req 0b1011000 {'gnt_o': ('0x8', '0x40'), 'q': ('0xdb610487', '0xe2dcaa37'), 'idx': ('0x3', '0x6')}
```
Dà il permesso alla porta sbagliata. Con `unseen.py` (`tools/miss.py`, tempo intero della dimostrazione) lo stesso sbaglio è `not seen, and the judge says that it is not proved`.

**Perché è ALTO anche se il testo dice NOT PROVED.** Il compito dice che è un limite noto "unless it happens on small ordinary circuits". Questo è piccolo e comune. Il testo dice anche "limits all tried", che fa pensare che i confronti siano coperti.

**Quanto è raro.** Sullo stesso arbitro ho provato tutti i 180 sbagli che `unseen.py` sa fare lì (`tools/un.py`, con la dimostrazione fermata prima: tanto non arriva): è sfuggito solo questo. Lo stesso arbitro con 12 porte (120 sbagli) e altri quattro circuiti non dimostrati (`tr1`, `tr2`, `tr3`, `booth`: 220 sbagli): nessuno sfuggito. Quindi è un caso raro, ma il giudice lì non ha una rete di sicurezza.

**Dove succede** (solo `proof.py`, 30 secondi):

| Circuito | Operazioni | Risultato della dimostrazione |
| --- | --- | --- |
| somma in fila di 8 numeri, `s[i+1] = s[i] + x[i]` in un vettore (`g/tree_small.sv:chain`) | 15 | `a loop of the scheduler with no known end` |
| la stessa con 4 numeri (`chain4`) | 7 | dimostrata |
| argmax ad albero di 16 numeri da 8 bit (`g/tr.sv:tr1`) | 171 | `too large` |
| 8 somme con saturazione in fila (`tr2`) | 147 | `the program of Verilator goes round too many times` |
| 16 prodotti e albero di somme (`tr3`) | 159 | `too large` |
| sommatore a prefissi da 32 bit (`k/lt.sv:a4`) | 545 | `too large` |
| moltiplicatore di Booth 16 x 16 (`b/booth.sv`) | 220 | `too large` |
| arbitro di PULP a 7 porte (`g/pulp.sv`) | 166 | `too large` |

Il massimo ad albero semplice, il `lzc` ad albero e gli arbitri senza albero invece si dimostrano.

**Causa** (misurata sull'arbitro con `tools/pp.py`). Verilator tiene il vettore come un anello e rifà la logica finché non cambia più. `until` chiede ogni volta al risolutore se può ancora cambiare (`possible`). La domanda finisce i suoi 20.000 passi senza risposta, "non lo so" vale "sì", e si fa un altro giro. Con 60 secondi di tetto: 51 domande hanno preso 57,4 secondi su 62,3, e il conto delle operazioni era a 122.814, lontano dalle 600.000.

**Come si può correggere** (proposta, non provata): quando la risposta è "non lo so", confrontare i pezzi del vettore uno per uno, dal primo che non dipende dagli altri, e togliere quelli già uguali prima di chiedere; oppure svolgere l'anello nell'ordine in cui i pezzi dipendono uno dall'altro. Come prova: gli otto circuiti della tabella nei casi noti, con la richiesta che siano dimostrati, e una regola in `unseen.py` che conti come errore uno sbaglio non visto sotto, per esempio, 500 operazioni anche se il testo dice NOT PROVED.

## C2 (BASSO): avviso falso con `$clog2` nella posizione di una scrittura

```
module n12 #(parameter int D=16) (input logic [3:0] a, output logic [3:0] y);
  for (genvar l=0;l<$clog2(D);l++) assign y[$clog2(D)-1-l] = a[l];
endmodule
```
`python3 -I check.py findings/b/n1.sv n12 - -` dà 0 differenze, dimostrato, ma con `NOTE an index with more bits than it needs: a write past the end goes to another element ...: line 12`. La posizione va da 0 a 3 e il vettore ha 4 bit: non esce mai. Con `localparam int L = $clog2(D)` e `y[L-1-l]` l'avviso non c'è.
Esce in un `assign`, in `always_comb`, in un `generate`, e in `y[a >> $clog2(4096)]` con `a` di 16 bit (`findings/b/n1.sv`: n1, n3, n12, n13, n14, n15; `findings/b/m.sv`: m12; `findings/b/cam.sv`). È un modo comune di scrivere. Esce anche con un elemento di un parametro array (`y[A[0]-1-l]`, `m.sv:m3`).

**Causa:** `span` non conosce `CLOG2` e risponde "qualsiasi numero". **Correzione provata nella mia copia** (poi tolta), prima di `if op == "ADD"`:
`if op == "CLOG2" and a == b: low = high = max((a & ones(t.shape(n["lhsp"][0]["dtypep"]).width)) - 1, 0).bit_length()`
Con questa l'avviso sparisce negli otto circuiti con `$clog2`; resta `m3`. Non ho rifatto i casi noti con la correzione.

## C3 (BASSO): `too large` vuol dire anche "tempo finito"

`PIANO.md`, sezione 4: "Con più di 600.000 operazioni il testo dice `too large`". La riga 146 di `proof.py` dà lo stesso testo quando finisce il tempo (`self.count > WORK or ... time.monotonic() > self.end`). Sull'arbitro il conto era a 122.814. Chi legge pensa a un circuito enorme e invece ha 166 operazioni. Basta un testo diverso, per esempio `no time left`.

## C4 (BASSO): numero di famiglie

`LEGGIMI.md` dice "71 famiglie di circuiti"; `scale.FAMILIES` ne ha 81.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circa 85 circuiti scritti a mano e giudicati** con `check.py`, quasi tutti con `FRONT_PLAIN=all`: 0 valori diversi, 0 senza avviso, 0 guasti. Fra questi: matrice di moltiplicatori, tile 4 x 4 con istruzioni e memoria, due tile su due clock con FIFO fra i clock e clock spenti, somma e FMA in virgola mobile, conversioni fra formati, Booth, albero di somme, unità vettoriale, finestra di convoluzione, softmax, top-k, router con canali virtuali, crossbar, anello, rete con interfacce, DMA, AXI-lite, FIFO, memorie a banchi con byte e coda di scrittura, CAM, ROB, ECC e CRC, JTAG, divisori e scambio di clock, reset, scan, memoria a latch, stile Chisel, HLS, NVDLA, PULP e CVA6. Una sola fermata: una S-box calcolata in un `initial` con troppi passi (il piano elenca il limite sui passi).
- **98 forme piccole solo tradotte**, per cercare fermate e avvisi: 9 fermate, tutte su forme elencate nella sezione 3 (struct non impacchettate, metodi degli array, code, `p[0] = d` con il resto nei registri, `{<<{array}}`).
- **Circa 220 circuiti a caso** di due generatori nuovi, `tools/gc_wait.py` (tabelle scritte a pezzi in posti fermi e mobili, su e giù, lette in mezzo) e `tools/gc_flat.py` (array letti e scritti con indici che dicono la colonna), fatti per il codice nuovo di `execute.py`, `graph.py` e `moment.py`: nessun valore diverso senza avviso; quattro "due risposte", con l'avviso; una fermata giusta (gara fra due processi). Le due corse sono state fermate dal tempo, quindi non c'è il totale stampato.
- **Icarus** sui circuiti che riesce a leggere, 30: 29 danno gli stessi valori, `cg.sv` è diverso al tick 0 (reset basso all'accensione, già scritto nel piano).
- **Sbagli messi apposta:** circa 1.150 miei (`tools/mut.py`: fili scambiati, registri fermi o su un altro clock, valori iniziali, scritture in memoria perse o spostate) su 23 circuiti, e circa 1.100 di `unseen.py` su 22; 17 di questi non si è riusciti a dire se cambiano qualcosa (`not worked out`): l'unico sfuggito in modo provato è C1.
- **Tempi:** tile 16 x 16 (1.050 registri) 16 s; 64 tile (4.992 registri, 29.862 operazioni) 117 s e 1,8 GB con la macchina carica, 2,4 volte 32 tile (49 s); arbitro di PULP a 128 porte 38 s, quasi tutti per gli avvisi, ma non cresce oltre; coda di emissione a 48 posti, crossbar 32 x 32, vettori da 4.096 bit, matrice 64 x 64: meno di 20 s.
- Ho letto il diff nuovo di `execute.py`, `graph.py`, `moment.py`, e gran parte della `Machine` di `proof.py`: nessuna regola sbagliata trovata a occhio.

NON verificato:
- `proof.py` da circa riga 1010 in poi e la parte di `standard.py` fuori dai punti toccati: non letti per intero.
- Il giudizio completo sui circuiti più grandi (tile 16 x 16, 64 tile): solo la traduzione.
- `chiplet.sv` senza dire i clock: fermato dal mio limite di 110 s.
- La correzione proposta per C1.
- Una FIFO fatta di registri da 16 x 256 bit in su resta in parte `NOT PROVED` (`too hard`, detto nel testo): 80 sbagli, nessuno sfuggito fra i 67 che si sono potuti decidere.
- `unseen.py` sul router (`b/xbar_vc.sv`) non è arrivato in fondo nel mio limite di 500 s.
- I tempi sono presi con altri lavori sulla macchina.

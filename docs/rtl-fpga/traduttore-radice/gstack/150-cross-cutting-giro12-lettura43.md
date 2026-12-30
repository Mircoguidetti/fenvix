> **Quarantatreesima lettura del giro 12 (30/12/2026): questo lettore da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/148` e `149`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `beb79f9c`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 339-342).

PULITO — CRITICO 0, ALTO 0, MEDIO 0, BASSO 5, AVVISO 0

Lettore C, lettura 43 del giro 12. Ho scritto da solo 196 circuiti nello stile di chi fa chip per l'AI (più versioni grandi, solo tradotte) e un piccolo generatore mio di griglie di struct. Nessun valore sbagliato, nessun crollo, nessuna fermata nuova su codice comune, nessun tempo fuori scala, nessun errore scusato dal giudice. Restano avvisi di troppo; i primi due sono nati con le ultime correzioni.

| N. | Voto | Cosa | Dove | Nuovo? |
| --- | --- | --- | --- | --- |
| 1 | BASSO | Avviso falso "a function that is worked out before the circuit is there ... may read past the end": una funzione con un indice (`lane(x, i)`, `width(fmt)`) usata in un parametro o in una larghezza **e** anche in un ciclo | `standard.py`, `given_there` (`if ... in before: continue`) | **Sì**, la versione prima non lo dava |
| 2 | BASSO | Avviso falso "bits read past the end of a vector, at a position that never changes ... with -O0 it reads what lies beyond", stessa causa: `bias(fmt)` usata in un parametro e in un processo | come sopra | **Sì** |
| 3 | BASSO | Avviso falso "a division by a 0 that never changes, or a comparison with a number that has digits x" sulla memoria che scrive Chisel (`assign rd = re ? m[ra] : 16'bx`, con `re` legato a 1): esce per ogni coda | `standard.py`, `still` (`unsure` / `beside`) | No |
| 4 | BASSO | Avviso falso "a process whose signals never change ... with -O0 it never runs" su un banco di registri a latch con la lista scritta a mano (`always @(ra or m[0] ... or m[7]) case (ra)`): `ra` è un ingresso e cambia | `netlist.py`, `lost_starts` | No |
| 5 | BASSO | Avviso falso "a process that an input starts ... may see the old value of the wire" su ogni registro, quando il clock è un bit di un ingresso (`input [0:1] nclk`, `posedge nclk[0]`) | `netlist.py`, `blind` | No |

## 1. Funzione usata in un parametro e in un ciclo

Circuito `findings/m/lane.sv`:

```
function automatic logic [7:0] lane(input logic [63:0] x, input int i); return x[i*8 +: 8]; endfunction
module lane #(parameter logic [7:0] K0 = lane(KEY, 7))(...);
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) q[i*8 +: 8] <= lane(d, i) ^ K0;
```

Comando: `FRONT_PLAIN=all python3 -I check.py findings/m/lane.sv lane -`
Esce: `0 differenze (... proved for all the states; NOTE a function that is worked out before the circuit is there ... may read past the end of something ... line 2)`.
Gli indici sono solo 0..7 su 64 bit: non si legge mai fuori. La versione prima (`base/`), sullo stesso file, non dà avvisi.
Lo stesso su una tabella di formati come quella di fpnew (`findings/m/n0.sv`, moduli `nt`, `nu`, `nv`; `nb.sv` più una `maxw()` che chiama `width(fmt_e'(i))` in un ciclo da 0 a 3): avviso ora, nessuno prima.
Causa: `given_there` adesso rinuncia a tutta la funzione se è chiamata anche in un parametro o in una larghezza. Si perde quindi anche quello che si sa delle altre chiamate.
Come si può correggere: invece di rinunciare, unire ai valori delle chiamate rimaste quelli delle chiamate già calcolate (sono numeri, si leggono nell'albero `cells`), e rinunciare solo se uno di quelli non si sa leggere.

## 2. Lo stesso, con l'altro avviso

Circuito `findings/m/ne.sv`: `bias(f)` legge `ENC[f].e`, con `ENC` di 4 posti e `f` un `enum int unsigned` da 0 a 3. È usata in `parameter Z = bias(BF16)` e in un `always_ff` con `bias(FP16)`.
Esce `0 differenze (... proved for all the states; NOTE bits read past the end of a vector, at a position that never changes ... line 5)`. L'indice è 2 su 4 posti.
Tolto il parametro (`ne2.sv`) l'avviso sparisce; nella versione prima non c'era. Con `enum logic [1:0]` e `[3:0]` non esce, con `enum logic [2:0]` sì.

## 3. Memoria di Chisel

`findings/l/x1.v` (ridotto da `findings/l/chisel.v`): `assign rd = re ? m[ra] : 16'bx;` e l'istanza con `.re(1'h1)`. Esce `0 differenze (... proved for all the states; NOTE a division by a 0 that never changes, or a comparison with a number that has digits x ... line 4)`.
Nel file non c'è nessuna divisione e nessun confronto, e il ramo con le x non si prende mai. Con `16'h0` al posto di `16'bx`, o con `re` che cambia, l'avviso non c'è.
Correzione: non guardare il ramo di un `?:` che la condizione costante esclude; e scrivere nel testo la causa vera.

## 4. Banco a latch con la lista a mano

`findings/d/rf.v`, modulo `rf_latch`: 0 differenze, provato per tutti gli stati, anche con `-O0`; ma l'avviso alla riga 6 dice che i segnali non cambiano mai. Con `case` di 4 posti e `default`, o con la memoria su un clock (`full8.v`), non esce. La causa precisa non l'ho isolata: `lost_starts` conta i segnali della lista persi fra i due alberi, ma non chiede se quelli rimasti cambiano.

## 5. Clock dentro un vettore

`findings/n/v1.v`, modulo `v1`. Ho fatto salire `nclk[0]` e cambiare `a` nella stessa chiamata di `eval`: normale, `-O0`, `-O3` e `--public-flat-rw` danno tutti `q=1`, cioè il valore **nuovo** del filo, come con il clock scalare (`v2`, senza avviso). Provato solo su questa forma.

## Note che non sono rilievi

- `sorting network` in una funzione con `l = i ^ j` (`findings/f/so.sv`): avviso "an index with more bits than it needs", anche se `l` non esce mai. Il testo è prudente e la regola è nota.
- `noc.sv`: l'avviso sul passo `dfg` (`router.gn`, `router.popv`) è a livello di processo; un giro vero non c'è. Prudente.
- Fermate viste, tutte già scritte nella sezione 3 del piano o dello stesso genere: struct non impacchettata con un reset `'{...}` (`s19`), `$rtoi($sin())` in un `initial` (`s26`), un `logic t = a ^ 8'h55` che legge un ingresso all'inizio (`t25`), un vettore scritto da istanze e da un processo che fa anche da clock (prima versione di `clk1.sv`).

## Tempi e memoria (solo traduzione; secondi di processore, la macchina era carica)

| Circuito | Processore | Memoria |
| --- | --- | --- |
| Griglia 64x64 di struct in un processo solo (`f/g1.sv`) | 21 s | 241 MB |
| La stessa 128x128 | 88 s | 700 MB |
| Griglia 32x32 fatta di moduli, 1.024 PE (`a/big/sys32.sv`) | 47 s | 1,3 GB |
| Rete 4x4 di router a 5 porte (`b/big/mesh.sv`) | 31 s | 1,1 GB |
| Crossbar 32x32 da 128 bit | 8 s | 270 MB |
| Ordinamento di 64 numeri, 21 stadi | 16 s | 419 MB |
| 8.000 righe di `wire`/`reg` generate | 20 s | 772 MB |
| Memoria di 512 parole da 4.096 bit con byte enable | meno di 1 s | 46 MB |

Crescono in proporzione alla grandezza. Il piano dice 10-18 s e 170 MB per la griglia 64x64 di struct: qui 21 s e 241 MB su un'altra griglia, con la macchina carica; non lo conto come errore.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 196 circuiti scritti a mano giudicati con `check.py` e `FRONT_PLAIN=all`: tutti "0 differenze", tranne le fermate e i file che Verilator rifiuta. Argomenti: griglie sistoliche, unità vettoriale, tabelle di attivazione, softmax, quantizzazione, bfloat16, fp16 e fp32 (somma, prodotto, FMA, conversioni), DMA, scratchpad, router, arbitri, ROB, coda di emissione, controllore DRAM, TLB, CAM, decoder sparso, ECC, clock gating, divisori e mux di clock, FIFO asincrona, registri APB, modelli di SRAM, stile Chisel, HLS, IBM (`[0:63]`), Verilog vecchio e non pulito, una mini NPU intera.
- 14 di quei circuiti rifatti con `FRONT_WIDE=4`: uguali.
- Griglie di struct a caso, generatore mio (`tools/mygen.py`: `if`, `case`, `break`, `continue`, campi, indici che cambiano): 59 circuiti, 0 diversi, 0 fermate.
- Contro Icarus quelli che Icarus sa leggere (circa 50): uguali, o con l'avviso; al tempo zero le differenze sono quelle già scritte nel piano. Due sole altre differenze, guardate a mano: `s24` (`32'(signed'(campo di 12 bit))` con valore `b67`: per lo standard `fffffb67`, come noi; Icarus dà `b67`) e `sg` (il segno degli elementi di un vettore impacchettato: ha ragione il nostro).
- Errori messi apposta (`unseen.py`, `misread.py`) in circa 40 dei miei circuiti: nessuno "NOT SEEN", nessuno "EXCUSED". Tre non finiti nel tempo dato (`s04`, `s21`, e `sparse` fermato da me); `rob` e `cg2` provati solo in parte.
- Valori fatti a mano per 19 espressioni con streaming, segno e larghezze (`findings/st.sv`): giusti.

**NON verificato**
- I circuiti grandi della tabella sopra sono solo tradotti: il giudizio l'ho fatto sulle versioni piccole (e, a grandezza vera, su `y01`, `y03`, `y05`, `y07`, `y09` e `acc16`).
- Dove il giudice scrive NOT PROVED (router, banco con clock gating, griglie grandi, memoria da 4.096 bit) vale solo quello che dice di aver provato.
- Non ho riletto riga per riga il codice nuovo di `execute.py` e `proof.py`, né rifatto le liste note del progetto.

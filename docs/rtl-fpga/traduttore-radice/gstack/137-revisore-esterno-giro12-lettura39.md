> **Trentanovesima lettura del giro 12 (29/12/2026): il revisore esterno da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/136`, `gstack/138`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `9dc934da`. I rilievi sono corretti dopo questa lettura, o scritti come limiti (`CONSEGNA.md`, cause 310-318).

PULITO — CRITICO 0, ALTO 0, MEDIO 1, BASSO 1, AVVISO 0

# Lettura 39, lettore B (revisore esterno)

| N. | Voto | Che cosa | Dove | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| B1 | MEDIO | Quando i clock non sono scritti a mano (`check.py FILE TOP -`, `public.py`, `sample.py`), un clock spento o un reset fatti da un elemento di una variabile metà registro e metà filo fermano la traduzione. Con `clk=2` scritto a mano lo stesso file passa ed è dimostrato. | `netlist.py:2405`, `clocks_of` | sì: `mixed.py` è chiamato da `made`, non da lì |
| B2 | BASSO | Avviso falso "a word of a vector that is read before it is written: Verilator leaves there whatever was in memory" su una catena di più di 64 bit in un vettore solo (`v[N:1] <= v[N-1:0]` con `assign v[0] = x`) | `cxx.py:272`, `stains` | in pratica sì: prima questi circuiti si fermavano |

## B1, MEDIO: fermata falsa quando i clock si cercano da soli

Circuito (`findings/c/g1.sv`), una cella che spegne il clock accesa dal bit di valido di una catena:

```
module icg(input logic clk, en, output logic g); logic l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module t(input logic clk, rst_n, input logic v, input logic [15:0] d, output logic [15:0] q, output logic vo);
 logic [3:0] vld; logic g; assign vld[0] = v;
 for (genvar i=0;i<3;i++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) vld[i+1] <= 0; else vld[i+1] <= vld[i];
 icg u(clk, vld[2], g);
 always_ff @(posedge g) q <= d;
 assign vo = vld[3];
endmodule
```

Comandi e uscite:

```
python3 -I check.py c/g1.sv t - clk=2   ->  0 differenze (4 registers, ..., proved for all the states, 34 limits all tried)
python3 -I check.py c/g1.sv t -         ->  FERMATO: t.vld: written both on a clock edge and by a combinational process
python3 -I check.py c/g1two.sv t -      ->  0 differenze (..., proved for all the states)      (lo stesso circuito con due variabili)
```

Secondo esempio, comune: il reset sincronizzato (`findings/c/g2.sv`: `assign rs[0] = 1; rs[i+1] <= rs[i]; wire rst_n = rs[2]; always_ff @(posedge clk or negedge rst_n)`). Stesso esito: con `clk=2` 0 differenze, senza si ferma.
Altri 8 dei miei circuiti fanno uguale, e 2 casi noti a cui ho cambiato una variabile (`findings/re_cw5.sv`, `re_case_10404264.sv`, che con la correzione qui sotto passano): `a/m3`, `a/m4`, `pair/arst_m`, `dercl_m`, `gate_m`, `negg_m`, `startck_m`, `startneg_m` (`tools/autof.py`).

Perché è un difetto: PIANO.md, sezione 3 (riga 140), dice che queste variabili "dalla trentottesima lettura" si leggono, e che ci si ferma se la variabile **fa partire** un processo. Qui il processo parte da un altro filo, e il traduttore stesso lo legge quando gli si dà il clock.
Conta per l'esame: `public.py:27` e `sample.py:102` (i lotti di ChiBench) chiamano `check.apart` senza clock, quindi questi file finirebbero fra i "fermati". Nessun valore sbagliato: si ferma con un messaggio.

Causa: `clocks_of` fa `Netlist(tree, {})` e non divide la variabile; `moment.py:122` si ferma appena la legge per risalire al clock. `zf_mixed` non lo vede perché scrive sempre i suoi clock (`//C`).

Correzione provata nella mia copia (`fix/`): alla riga 2405 `n = made(tree, {})` al posto di `n = Netlist(tree, {})`. `g1`, `m3`, `m4`, `g1two` passano tutti senza clock scritto, 0 differenze, dimostrati. Non ho rifatto i casi noti.

## B2, BASSO: avviso falso su catene di più di 64 bit

Circuito (`findings/c/d1.sv`; con dati e reset `findings/k/k2.sv`, `k3.sv`; al contrario `k5.sv`):

```
module t(input logic clk, v, output logic vo);
 localparam N=128; logic [N:0] vl; assign vl[0]=v;
 always_ff @(posedge clk) vl[N:1] <= vl[N-1:0];
 assign vo=vl[N]; endmodule
```

`check.py d1.sv t - clk=2` -> 0 differenze, dimostrato, ma con `NOTE line 2: a word of a vector that is read before it is written: Verilator leaves there whatever was in memory`.
Lo stesso con due variabili (`d6.sv`, `k8.sv`) non ha avvisi.

Perché è falso: nel C++ di `k3.sv`, che ho letto normale, `-O3` e `--public-flat-rw`, la copia è `VlWide<4> __Vdly__t__DOT__p_0; VL_ZERO_W(120, __Vdly__t__DOT__p_0);`: è azzerata prima di essere letta. Con `-O0` la copia è azzerata all'inizio (`Vt_t__0__Slow.cpp`). In più i bit 0-11 passano da una maschera che li toglie.

Causa: `cxx.py:272` conta come sporca una parola locale che legge sé stessa prima di essere scritta, senza guardare se la variabile è `noReset` (le righe 311 e 312 lo guardano).
Correzione provata nella mia copia: contarla sporca solo se la variabile ha `noReset`. L'avviso sparisce su `d1`, `k2`, `k3`, `p1`. Non ho rifatto i casi noti: da controllare che nessun avviso vero sparisca con quello.

## Cose guardate da vicino che NON sono rilievi

- Tre sbagli miei che il giudice chiama "due risposte" (`pass15/.../p5.sv`, `pass31/.../i23.sv`) o "senza avviso" (`pass26/.../ro0.sv`). In `i23` e `ro0` lo sbaglio dà proprio il valore che dà `-O0`; in `p5` è quello che l'avviso descrive (il latch guardato ancora una volta mentre è aperto), e questo l'ho letto dal testo, non misurato.
- `g/g8.sv` (memoria scritta da un clock diviso): tre sbagli non visti. Due cambiano il primo valore di `a~was` e `d~was`: le uscite vere restano uguali per 2.000 tick, cambiano solo le uscite `late~` che il giudice aggiunge per sé (`tools/tog.py`). Il terzo cambia proprio una di quelle uscite `late~`, non il circuito.
- `for (i) r[i] <= r[127-i]` su un vettore oltre 64 bit: Verilator sbaglia e l'avviso c'è (`w/w0.sv`). Pensavo che dividendo la variabile l'avviso si perdesse dove serve. Non l'ho visto succedere: 100 vettori divisi e 60 interi, scritti a pezzi, in 5 modi di Verilator, 0 differenze (`tools/widegen.py`).
- Un latch nello stesso array dei registri, con un ritorno da un registro (`c/r1.sv`), si ferma con "a loop of logic"; con il latch in una variabile sua (`c/r8.sv`) passa. Forma rara, con messaggio: non la conto.

## Cosa ho verificato / cosa NON ho verificato

Verificato, con programmi miei (in `tools/`):

- **Circuiti scritti a mano: circa 165** (52 sono le 26 coppie qui sotto), giudicati con `check.py`, la maggior parte anche contro `-O0`: matrici di moltiplicatori, FIFO, FIFO fra due clock, crossbar, arbitri, bfloat16, saturazione e arrotondamento, memorie con byte enable, doppia porta e due banchi, celle che spengono il clock, reset sincronizzati, scan, crediti con interfacce, struct in array, 1.024 bit, alberi di sommatori. Nessun valore sbagliato.
- **Variabili metà registro e metà filo:** 26 coppie (una variabile o due): nessun avviso perso. 180 circuiti a caso con clock spenti, latch, reset e due clock (`mixgen.py`): tutti dimostrati, nessun avviso perso; altri 252 si fermano, e si fermano anche con due variabili. Circa 100 casi noti con un registro o un filo messo dentro una variabile divisa (`halved.py`, `turnw.py`): nessun avviso perso davvero, letti uno per uno quelli segnalati.
- **Processi che scrivono e rileggono tabelle** (`seqblk.py`, per `Values` e `Log.touching`): 845 circuiti a caso, 844 dimostrati uguali a Verilator, 1 non dimostrato e con l'avviso. Solo traduzione e dimostrazione, senza eseguire il C++.
- **Il giudice:** circa 2.760 sbagli messi nella rete su 37 circuiti (su `g1`, `g5` e `g6` quasi nessuno: il tempo che mi ero dato è finito prima), di tipi che `unseen.py` non ha (reset tolto, primo valore, clock sbagliato, scrittura persa o a un altro indirizzo, argomento scambiato, segno). Non ne ho trovato nessuno che cambi le uscite del circuito e che passi come "uguale" e dimostrato; una ventina di quelli non visti è rimasta uguale al circuito giusto per 2.000 tick dall'inizio, senza una dimostrazione. 92 sbagli veri su casi con due risposte: 88 visti, 4 spiegati sopra.
- **Regole di `proof.py`** (`Machine`): lette una per una, nessuna sbagliata trovata.
- **Avvisi prima e dopo l'ultima modifica:** 153 circuiti a caso, uno solo cambiato (`r_const` 2050000047, riga 6): l'avviso tolto era falso, il divisore è una costante diversa da 0.
- **Tempi della sola traduzione con gli avvisi:** matrice 16x16 18 s, crossbar 16x16 da 64 bit 16 s, 32x32 58 s, catena divisa di 4.096 bit 36 s e 1,4 GB. La macchina era condivisa.

NON verificato: i casi noti e le corse lunghe; le due correzioni sui casi noti; circuiti oltre qualche migliaio di registri; l'esame e le raccolte (di `public.py` e `sample.py` ho letto solo come chiamano il giudice); per lo standard ho usato Icarus solo su una parte dei circuiti miei, quelli che riesce a leggere, senza differenze non spiegate; i numeri delle corse scritti nei documenti.

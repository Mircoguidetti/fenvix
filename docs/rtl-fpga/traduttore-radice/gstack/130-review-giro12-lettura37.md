> **Trentasettesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto chi ha fatto la skill `review`, sul codice `c60d9743`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 288-296).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 4 BASSO, 0 AVVISO

# Lettore A, lettura 37 del giro 12

| n. | voto | cosa | circuito | dove nel codice |
|---|---|---|---|---|
| 1 | **ALTO** | Il giudice guarda le uscite solo nei momenti del NOSTRO circuito. Se la traduzione perde il legame fra un'uscita e il livello del clock, metà del periodo non la guarda nessuno e il testo dice lo stesso `0 differenze ... proved for all the states`, senza NOTE | `r/d1.sv` (uscita DDR), `sw/l2.sv`, `sw/l4.sv`, `sw/l5.sv` (latch o clock verso un'uscita) | `proof.py:1141-1147`, stesso criterio in `bench.compare` e `solver.py:263` |
| 2 | BASSO | NOTE falsa "a variable that a process of logic reads before ... it writes it" su un albero di confronti in un array | `f1/v1.sv`, `np/maxt.sv` | `netlist.py:298-303` |
| 3 | BASSO | NOTE falsa "a vector that does not begin at 0 ... partly outside" su un vettore che comincia da 0 (Booth) | `ai/booth.sv` | `standard.py:2257` (testo della NOTE) |
| 4 | BASSO | NOTE falsa "an index with more bits than it needs" con l'indice già protetto da `?:` | `gwr/case_1.sv` | `execute.py:474` |
| 5 | BASSO | `LEGGIMI.md` riga 34 dice 71 famiglie per `scale.py`, sono 81 | nessuno | `LEGGIMI.md:34` |

Traduzioni sbagliate trovate nel traduttore com'è oggi: **nessuna**. Il n. 1 è un buco del giudice: i quattro circuiti oggi sono tradotti bene.
I circuiti sono in `/tmp/rev_g37_a/findings/`, gli attrezzi in `/tmp/rev_g37_a/tools/`.

## 1. ALTO: il giudice dice "provato" su un'uscita sbagliata per metà del periodo

**Circuito** (`r/d1.sv`), un'uscita DDR comune:

    module d1(input logic clk, input logic [7:0] a,b, output logic [7:0] y, output logic [7:0] z);
     logic [7:0] q0,q1; always_ff @(posedge clk) begin q0<=a; q1<=b; end
     assign y = clk ? q0 : q1; assign z=q0^q1;
    endmodule

**Prova A: un errore di una riga nel traduttore.** In `netlist.py:2024` (`follows_level`) ho messo `return False` al posto di `return True`: il traduttore dimentica che l'uscita segue il livello del clock. Poi il comando normale, `tools/run.sh` (cioè `check.py FILE TOP`):

    r/d1.sv  | 0 differenze (2 registers, 0 memories, 1 operations, 100% of the bits moved, proved for all the states)
    sw/l2.sv | 0 differenze (1 registers, 0 memories, 2 operations, 100% of the bits moved, proved for all the states, 2 limits all tried)
    sw/l4.sv | 0 differenze (2 registers, 0 memories, 9 operations, 100% of the bits moved, proved for all the states, 8 limits all tried)
    sw/l5.sv | 0 differenze (1 registers, 1 memories, 6 operations, 100% of the bits moved, proved for all the states, 2 limits all tried)

Tutte e quattro le traduzioni erano sbagliate. Ho poi rimesso il file com'era: `d1` torna a 4 registri e 6 operazioni, provato.

**Prova B: senza toccare il traduttore.** `swap.py GIUSTO SBAGLIATO TOP` traduce il sorgente sbagliato e lo confronta con il C++ di quello giusto:

    python3 -I /tmp/rev_g37_a/tools/swap.py findings/r/d1.sv findings/sw/d1_lo.sv d1      # y = q1
    ('same', '0 differenze (2 registers, 0 memories, 1 operations, 100% of the bits moved, proved for all the states)')

Lo stesso `same ... proved for all the states` esce per:
- `sw/l2.sv` contro `l2_x.sv`: `always_latch if (!clk) q = d;` diventato `assign q = d;`
- `sw/l4.sv` contro `l4_x.sv`: `clk ? s : ~s` diventato `~s`
- `sw/l5.sv` contro `l5_x.sv`: uscita di una memoria tenuta da un latch, latch perso

L'altra metà invece la vede: `d1_hi.sv` (y = q0) dà `different`, 443 differenze.

**I valori sono davvero diversi.** Icarus, `findings/sw/tb.sv`:

    clk=1: latch giusto q=11, sbagliato q=22 | DDR giusto y=aa, sbagliato y=bb
    clk=0: latch giusto q=22, sbagliato q=22 | DDR giusto y=bb, sbagliato y=bb

**Stessa causa, ma il testo lo dice.** `sw/l1.sv` (latch aperto con clk=1 diventato flip-flop) e `sw/w1.sv` (`clk & e` diventato 0) danno `same` ma con `NOT PROVED q` e `NOT PROVED ck_o`. Qui il banco non vede l'errore e la prova avverte.

**Perché.** `proof.py:1141` prende `used = fnx.domini_usati()`, i fronti usati dal nostro circuito, e a riga 1147 fa solo quei momenti (`calendario.tick_attivi(pattern, used)`). Le uscite si guardano una volta per momento, prima del fronte. Con il solo fronte di salita si vedono solo con clk=0. Se la traduzione perde la metà alta, perde anche il momento in cui si doveva guardare: il controllo dipende da ciò che controlla. Riga 1144 copre già il caso in cui non resta nessun clock, ma non quello in cui ne resta un fronte solo.

**Il limite non è dichiarato.** `PIANO.md` sezione 4 e la nota di `check.py:179` parlano solo di "un'uscita che è il clock stesso". Qui l'uscita è un dato. `unseen.py` e `mutants.py` non lo trovano perché i loro errori lasciano i registri `~up`/`~down`, quindi tutti e due i fronti.

**Quando non succede.** Se un altro pezzo del circuito usa l'altro fronte, il giudice vede l'errore: `d2`, `w2`, `w3`, `l3` danno `different`.

**Come correggere.** I momenti vanno presi da tutti i fronti dei clock, o dall'albero di Verilator, non dal nostro circuito. Ho provato nella prova questa riga dopo `else: pattern = fnx.clocks`:

    if used: used = {x for n in pattern for x in (n, n + "~")}

- I circuiti sbagliati d1, l2, l4, l5 passano da `proved for all the states` a `NOT PROVED y` / `q`.
- I giusti d1, l2, l5, `m/m1`, `r/r2` restano tutti provati, 2 secondi l'uno.
- L'esito resta `same`: la stessa correzione serve anche in `bench.compare` (e va guardata in `solver.py:263`), che non ho provato.
- Da aggiungere a `unseen.py`/`mutants.py`: l'errore "si perde un fronte" (per esempio `follows_level` sempre falso).

Il file `proof.py` della mia copia è tornato com'era.

## 2. BASSO: NOTE falsa sull'albero di confronti

`run.sh findings/f1/v1.sv` → `proved for all the states ... NOTE a variable that a process of logic reads before, in the text, it writes it: ... v1.t at line 3`.
Ogni processo scrive `t[k]` e legge `t[2k+1]` e `t[2k+2]`: posti fissi e diversi. Uguale in `v2`, `v3`, `v4`, `np/maxt.sv`.
Correzione: a `netlist.py:298` confrontare i posti quando sono costanti, non la variabile intera.

## 3. BASSO: NOTE falsa su Booth

`run.sh findings/ai/booth.sv` → `NOTE some bits of a vector that does not begin at 0 or that goes up, partly outside of it ...: line 3`.
Il vettore è `logic signed [15:0] b`, comincia da 0, e `b[2*i-1 +:3]` con i=0 sta nel ramo di `i==0 ? ... : ...` che non si prende mai.
Correzione: non contare il ramo quando la condizione è una costante.

## 4. BASSO: NOTE falsa su un indice protetto

`run.sh findings/gwr/case_1.sv` → `NOTE an index with more bits than it needs: a write past the end goes to another element ...: line 5`. L'indice è `(i1<4?i1:0)`: non esce mai.
Correzione: usare il valore massimo dell'espressione, non solo il numero di bit.

## 5. BASSO: numero vecchio nel documento

`LEGGIMI.md:34` dice "71 famiglie"; `len(scale.FAMILIES)` dà 81.

## Osservazioni, non contate

- **Prova che si ferma su circuiti piccoli, e lo dice.** `s/s2.sv` (conta zeri, 161 operazioni): `NOT PROVED: a loop of the scheduler with no known end`. Anche `np/lzt`, `np/csa4`, `np/csa8`, `big/addtree`. Su `lzt` 60 errori messi apposta: 55 visti, 5 davano lo stesso circuito, 0 non visti.
- **Tempi.** `t/u2.sv` (crossbar a 64 porte): traduzione 13 s e avvisi 90 s, con la macchina carica (carico circa 8 su 4 processori), quasi tutto nelle tre passate in più di Verilator. Griglia di 1.024 elementi: 51 + 51 s contro 36 s di Verilator. Crescita circa lineare sulla griglia. Non lo conto come ALTO perché la macchina era occupata da tre lettori: da rimisurare a macchina libera.
- `t/t3.sv`: il giudice non ha finito in 95 s (il traduttore sì, 6,5 s).

## La skill gstack `review`

- Seguita in modo completo sul diff `ee601d50..HEAD` del traduttore e poi sul resto, con tutti gli specialisti fatti da me uno dopo l'altro.
- Dove chiede un'approvazione ho scelto: sola lettura, nessuna correzione consegnata.
- Non fatto: gli script della skill che scrivono il loro stato, perché scrivono fuori dalla mia cartella; il secondo revisore (Codex non c'è, altri agenti vietati dal compito).

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (135 file `.sv` in `findings/`, circa 75 circuiti scritti a mano e passati dal giudice, più quelli a caso):
- Vecchio e nuovo traduttore su 503 circuiti a caso: 1 differenza, una NOTE tolta con ragione.
- 145 circuiti a caso di vettori e tabelle scritti a pezzi: 0 differenze.
- Errori messi apposta: 70 circuiti noti, 637 visti, 60 stesso circuito, 20 solo in registri che nessuno legge, 1 dichiarato non provato, 0 persi in silenzio (un errore, `e_elem_not`, si è rotto per colpa del mio attrezzo). Circuiti da AI: 129 + 117 visti, 0 persi. Memorie: 192 visti, 0 persi.
- `test_proof.py`, 500 s, seme 90210: 2.419.335 valori giusti in 167.219 espressioni.
- 77 circuiti noti: nessun registro manca dalla prova, 72 provati del tutto.
- Con Icarus 31 circuiti: 17 uguali, 5 diversi con NOTE, 8 non girano, 1 diverso (`scan.sv`) scartato perché è una corsa nel mio banco.
- Tabella delle righe in `PIANO.md`: 13 righe controllate, giuste.

**NON verificato:**
- La correzione del n. 1 nel banco e in `solver.py`, e il suo costo in tempo su tutta la lista nota.
- Quanti circuiti della lista nota hanno un'uscita che segue il livello del clock: non contati.
- Gli errori messi apposta su `np/maxt`, `np/at8`, `np/csa4` (ripetizione), `np/csa8`: non finiti, fermati da me per il tempo.
- I tempi a macchina libera.
- La lista nota intera, le prove lunghe e i file di ChiBench da 4.000 in poi: vietati dal compito, non aperti.

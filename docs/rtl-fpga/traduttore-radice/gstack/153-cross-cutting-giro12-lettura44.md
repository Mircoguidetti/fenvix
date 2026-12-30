> **Quarantaquattresima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `21c64645`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 345-350).

NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 4 BASSO, 0 AVVISO

# Quarantaquattresima lettura, lettore C (il cliente che disegna chip AI)

Codice: commit 21c64645. Nessun valore sbagliato trovato, nessun crash, nessuna fermata nuova, nessun errore messo apposta che il giudice abbia scusato. Il solo rilievo serio è un tempo.

| N. | Voto | Che cosa | Circuito |
| --- | --- | --- | --- |
| A1 | ALTO | Compattatore a stadi tenuto in un array di bus (`logic [N-1:0][W-1:0] st [S+1]`): 128 corsie 112 s di processore, 256 corsie 317 s. Lo stesso circuito con un'altra dichiarazione: 6 s e 10 s. C'era già in beb79f9c | `findings/g1.sv` |
| B1 | BASSO | Avviso falso: un parametro `string` a cui si dà il testo che è già il suo valore di partenza (`#(.MODE("RF"))`) ha l'avviso sui numeri negativi | `findings/n6.sv` |
| B2 | BASSO | Avviso falso di scrittura oltre la fine su `srt[i ^ j] = t` in un ordinatore scritto come funzione; lo stesso codice in un `always_comb` non ce l'ha | `findings/n5.sv` |
| B3 | BASSO | Avviso falso di scrittura oltre la fine su `w = -1; for (...) w = i; if (w >= 0) gn[w] = 1;` | `findings/n7.sv` |
| B4 | BASSO | Avviso falso: `32'(w)` di un vettore già di 32 bit (`logic signed [3:0][7:0] w`): non si allarga niente, il segno non conta | `findings/y1.sv`, top `y1a` |

## A1, ALTO: minuti per un compattatore scritto con un array di bus

Circuito (`findings/g1.sv`, 15 righe): toglie gli zeri da N valori di 8 bit con log2(N) stadi. È un pezzo normale nei chip per matrici sparse.

```
logic [N-1:0][W-1:0] st [S+1]; logic [N-1:0][S:0] mv [S+1];
for (int s = 0; s < S; s++) for (int i = 0; i < N; i++)
  if (i >= (1 << s) && mv[s][i][s]) begin st[s+1][i-(1<<s)] |= st[s][i]; mv[s+1][i-(1<<s)] |= mv[s][i]; end
  else begin st[s+1][i] |= st[s][i]; mv[s+1][i] |= mv[s][i]; end
```

Comando: `python3 findings/timeit.py findings/g1.sv g1 N=128` (secondi di processore: traduzione + avvisi, senza le letture degli alberi di Verilator).

| N | `g1` array di bus | `g3` un vettore solo, `[S:0][N-1:0][W-1:0] st` | `g4` array a due indici, `st [S+1][N]` |
| --- | --- | --- | --- |
| 32 | 2,0 + 1,9 | 0,8 + 0,6 (*) | 0,7 + 0,6 |
| 64 | 10,5 + 9,9 | 1,9 + 1,3 (*) | 1,5 + 1,0 |
| 128 | 57,3 + 54,8 | 4,0 + 2,2 (*) | 2,5 + 0,0 |
| 256 | 160,9 + 156,1 | 6,4 + 3,7 | 7,2 + 0,0 |

(*) secondi di orologio con la macchina carica, quindi al massimo quelli.

Il giudice intero (`FRONT_PLAIN=all check.py`, orologio, macchina carica): `g1` a 128 corsie 329 s, `g3` a 128 corsie 90 s, esito uguale ("0 differenze"). I valori sono giusti: a 32 corsie `proved for all the states`.
La versione prima (`base`) fa 57,3 + 56,7 s a 128 corsie: **non è nato con l'ultima correzione**.

Ho provato a smentirmi: non è Verilator (a 128 corsie leggere i suoi alberi costa meno di 1 s di processore); non è la grandezza della rete (28.013 nodi contro 17.561 e 19.582); una riduzione, un rotatore, un prefisso Kogge-Stone, una rete a scelte e una farfalla negli stessi array vanno bene (`t1a`, `t1b`, `t1d`, `g5`, `t3d`: poco più di 2 s a 128); un ordinatore a stadi (`t1c`) sta in mezzo: 0,3 s a 32 corsie, 12,9 s a 128. Serve che i due rami dell'`if` scrivano elementi diversi dello stesso bus. La sezione 3 del piano non elenca questa forma, e la riga 50 dice che le reti a stadi vanno in pochi secondi.

Causa: `execute.py`, `grown` (398-403) e `after` (1116). Ogni lettura di `st[s][i]`, che vuole 8 bit, rifà tutto il bus passando da tutte le scritture. Il risultato già fatto si ritrova solo se la strada (`path`) è la stessa, e dentro un `if` cambia a ogni giro. Oltre `FEW` = 256 scritture la strada si lascia perdere e il risultato si riusa: per questo a 256 corsie cresce meno.
Prova: con `FEW = 32` in una copia, 128 corsie passano da 112 a 44 s (22,7 + 21,7) e 64 da 20 a 9 s. È una prova della causa, non la correzione.
Come correggere: leggere solo i bit richiesti (come fa `Values.part` per i vettori semplici), oppure tenere la strada nella chiave solo quando `surely` ha davvero deciso qualcosa. Poi aggiungere la forma a `scale.py`.

## B1, BASSO: parametro di testo uguale al suo valore di partenza

`module sm #(..., parameter string MODE = "RF", ...)` usato con `sm #(.MODE("RF"))`. Esce `NOTE a parameter with a type that is given a number less than 0 on less bits...`. Con `parameter MODE = "RF"` senza tipo (`n6b`) o con un testo diverso (`n6c`) non esce. Nelle librerie di memorie si scrive spesso così. Correzione: in `standard.py`, dove nasce `MINUS` (770), saltare i parametri di tipo `string`.

## B2, BASSO: ordinatore scritto come funzione

`for (int j = N/2; j > 0; j = j >> 1) for (int i = 0; i < N; i++) if ((i & j) == 0) ... srt[i ^ j] = t;` con N = 8: `i ^ j` va da 0 a 7, sempre dentro. In una funzione esce `an index with more bits than it needs...`, in un `always_comb` (`n5b`) no. A 64 corsie, in `d1.sv`, l'avviso sparisce. Punto: `Runner.wraps` (`execute.py`, 652).

## B3, BASSO: "nessuno trovato" scritto con -1

Con `if (w >= 0)` esce lo stesso avviso, ma lì `w` vale solo da 0 a N-1. Con `if (w != -1)` a 4 e 6 corsie (`n7b`) non esce, a 64 esce. Senza la guardia (`k1c`) l'avviso è giusto e c'è. Correzione: in `wraps`, contare anche il bit del segno che la condizione ha già escluso.

## B4, BASSO: conversione alla stessa larghezza

`y <= w[1]; t <= 32'(w);` con `t` e `w` di 32 bit: esce l'avviso sul segno perso, ma il risultato è lo stesso con e senza segno. Dove serve l'avviso è preciso: con `40'(w)` scritto prima della lettura di un elemento Verilator dà il valore giusto (`ff80000002`) e non c'è avviso, scritto dopo dà `80000002` e l'avviso c'è (`x2a`, `x2b`). Correzione: in `unsigned_` saltare le conversioni che non allargano.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circuiti scritti da me:** 89 giudizi con `FRONT_PLAIN=all`, tutti "0 differenze". Circa 40 sono pezzi di chip da 10 a 80 righe dense, gli altri piccole prove. Uno è un chip di 299 righe con 7 blocchi insieme e due clock (`c/chip.sv`: 202 registri, 80 s).
- **Che cosa coprono:** griglie sistoliche, bf16, fp8, fp16, tabelle exp, softmax, GeLU e reciproco, DMA e indirizzi a passi, banchi con arbitri, router con canali virtuali e crediti, anello, formati sparsi, ECC, CRC, scan e TAP, clock spenti, divisi e scelti, FIFO fra due clock, reset asincroni, registri a latch, interfacce, tipi come parametri, funzioni e task, asserzioni, misure 1 e 3 dei blocchi generici.
- **Una fermata sola**, `z1b`: metodi degli array (`sum() with`, `xor()`), già scritta nella sezione 3. Senza quelli passa. Una seconda, `cnt[i]++` insieme a `<=`, è pure nella sezione 3.
- **Sbagli messi apposta:** `misread.py` su 7 circuiti miei, 28 sbagli: 17 `different`, 10 che non cambiano niente, 1 fermata, nessuno scusato. `unseen.py` su 2 circuiti, 48 sbagli: 46 visti, 2 che danno lo stesso circuito.
- **Circuiti a caso** (`tools/mine.py`, `mine2.py`, `mine3.py`): circa 320, con scritture e letture in pochi posti possibili, dentro cicli con `break` e `continue`, in vettori e in array di vettori, quasi tutti con `FRONT_WIDE=4`. Nessun valore sbagliato. Una volta "due risposte" con l'avviso giusto (scritture oltre la fine). In una decina Verilator stesso è morto.
- **Icarus** su 4 circuiti: 3 uguali; in `b3` è diverso solo al tick 0, il reset che parte da `x`, scritto nella sezione 3. Gli altri miei che ho provato non li legge.
- **Tempi** a due o tre misure su circa 30 forme: solo A1 cresce troppo.

NON verificato:
- `misread.py` su chip grandi, e gli sbagli dove il testo dice `NOT PROVED` (`h3`, `r2`, `chip`, `a1` 8x8).
- Vettori oltre 512 bit a caso: solo 6 circuiti, sono lenti.
- `a1` a 32x32: fermato a 90 s, quasi tutti di Verilator; a 16x16 la traduzione e gli avvisi fanno 8 s.
- Gli avvisi `registers of more than 64 bits written in pieces that depend on themselves` su `c1`, `h2`, `j2`, `m1`: in `c1` e `m1` mi sembrano di troppo, ma non l'ho provato e una forma simile è già scritta in CONSEGNA.md, quindi non li conto.
- `unseen.py` su `f2` non è finito nel tempo che gli ho dato.
- I numeri di CONSEGNA.md non li ho rifatti.

Circuiti in `/tmp/rev_g44_c/c`, quelli dei rilievi in `findings/`, programmi in `tools/`.

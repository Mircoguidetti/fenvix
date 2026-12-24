> **Terza lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `0861210a`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. A1, A2, M1, M2, M4 corretti; M3, B3 e B4 corretti nel piano; B2 si traduce o si ferma con un messaggio; restano come sono B1 (avviso di troppo, nessun valore sbagliato) e B5 (secondi in più solo per gli avvisi). La correzione deve ancora passare da revisori nuovi (quarta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass3/reviewer_b/`, i generatori in `casi/round12/generators/`.

NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, 5 BASSO

Revisore B, 24/12/2026. Codice letto e provato: copia del repo al commit `0861210a`, cartella `front/`. Il codice sotto esame non è stato cambiato.
I circuiti sono in `/tmp/rev_g12p3_b/findings/`, gli attrezzi in `/tmp/rev_g12p3_b/tools/`.

| # | Voto | Che cosa succede | Prova |
|---|---|---|---|
| A1 | ALTO | Un registro scritto con `<=` e riletto dentro un ciclo che Verilator tiene come ciclo (limite variabile, o più di 64 giri): il Verilator normale e `-O3` danno un altro valore e **non esce nessun avviso** | `F3/min1.sv`: 297 differenze, "DUE RISPOSTE SENZA AVVISO" |
| A2 | ALTO | `$sampled(...)` da cui dipende un ciclo con limite variabile, o una funzione che si richiama: il traduttore si rompe | `s5.sv`: `KeyError: 'sampled'` |
| M1 | MEDIO | `exam.py` butta via un esito "different" se un modulo con la stessa impronta è già passato; l'impronta guarda solo il modulo in cima | `exam/log.txt`: "wrong without a message 0", uscita 0 |
| M2 | MEDIO | Un calcolo che dipende da sé stesso per circa 3.000 giri in un solo colpo di clock rompe il traduttore, invece di fermarlo con un messaggio | `rec9.sv`: `RecursionError` |
| M3 | MEDIO | Le tabelle costanti si fermano molto prima di quanto dice il piano: il limite vero è 65.536 bit, non 4.096 voci | `R1/rom1024x72.sv`: fermata con 1.025 voci |
| M4 | MEDIO | PIANO, R5: "per ognuna di queste forme esce un avviso" non è vero, per via di A1 | `F3/min1.sv` |
| B1 | BASSO | Avviso falso su un latch scritto in un ciclo | `c4/k_lat.sv`: avviso, 0 differenze |
| B2 | BASSO | `if ($sampled(...))` fa fermare un ciclo che senza `$sampled` si traduce | `c2/smp_if.sv` |
| B3 | BASSO | Fermate non elencate nella sezione 3 del piano: `$countbits(x,'0)`, funzione che si richiama dentro `?:`, `while (t!=0) t &= t-1` | `c1/sysf`, `c2/fnrec`, `c4/k_wh` |
| B4 | BASSO | Numeri vecchi nei documenti | sotto |
| B5 | BASSO | `close()` cresce con il quadrato della larghezza: secondi in più solo per gli avvisi | 1.024 bit in catena: circa 9 s |

**Nessun valore sbagliato rispetto allo standard**: in A1 il nostro valore è quello giusto. Manca l'avviso che il Verilator del cliente ne dà un altro.

---

## A1 (ALTO): due risposte di Verilator senza avviso

```verilog
module min1(input clk, input [2:0] n, output reg [7:0] c);
  integer i;
  always @(posedge clk) for (i=0; i<n; i=i+1) c <= c + 1;
endmodule
```

Comando: `python3 -I check.py min1.sv min1 - clk=2`

Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output c: ours 0x1, Verilator 0x4 (297 in all)`

Confronto con sei modi di fare il modello (`tools/four.py`), avvisi scritti dal traduttore: `[]`.

| Modello | Differenze |
|---|---|
| variabili pubbliche | 0 |
| `-O0` con variabili pubbliche | 0 |
| `-O0` | 0 |
| normale con `-fno-life-post` | 0 |
| **normale** | **297** |
| **`-O3`** | **297** |

- **Perché il nostro valore è giusto:** con `<=` il lato destro si legge prima di ogni scrittura (IEEE 1800, 10.4.2). Ogni giro calcola lo stesso `c+1`, quindi `c` sale di 1.
- **Causa in Verilator:** `V3LifePost.cpp` (`squashAssignposts`, `qRdOK`) toglie la variabile d'appoggio guardando la posizione nel testo. Non tiene conto che un ciclo torna indietro.
- **Vale a ogni larghezza.** Altri casi provati:
  - `F3/min5`: `b<=a; a<=d` nel ciclo, 143 differenze.
  - `F3/min6`: rilettura attraverso un filo, 594.
  - `c4/l_rep`: `repeat(n) s <= {s[6:0],d}`, 272.
  - `c4/l_dn`: ciclo `do-while`.
  - `F3/p2`, `p9`, `permr`: più di 64 giri fissi.
  - `F3/w1`, `w2`: registri larghi.
- **Non succede** se ogni lettura viene dopo la scrittura nel testo (`min2`, `min3`), né con gli array (`a1`–`a4`).
- **Riga:** `netlist.py` 133 (`wide`). L'avviso esce solo sopra 64 bit e solo se le scritture non coprono tutto il registro.
- **Correzione possibile:** in `Runner.assign`, quando un `<=` sta dentro un ciclo rimasto nell'albero, segnare la variabile. In `remarks()` scrivere l'avviso se lo stesso processo la legge, direttamente o attraverso fili, a ogni larghezza. Serve anche un generatore con cicli non srotolati.

## A2 (ALTO): il traduttore si rompe con `$sampled`

```verilog
module s5(input clk, input a, input [2:0] n, input [7:0] d, output reg [7:0] q);
  integer i;
  always @(posedge clk) if ($sampled(a)) for (i = 0; i < n; i = i + 1) q[i] <= d[i];
endmodule
```

Comando: `python3 -I check.py s5.sv s5 - clk=2`. Uscita: `KeyError: 'sampled'`. Lo stesso con `s4.sv` (`$sampled` è il punto di partenza di un `while`) e `s7.sv` (funzione che si richiama).

- **Perché è un errore:** Verilator accetta il circuito. Il traduttore dovrebbe tradurlo o fermarsi con un messaggio.
- **Quanto è comune:** `$sampled` nei circuiti veri è raro. Il voto è ALTO perché la pagina dell'incarico conta come ALTO ogni rottura.
- **Riga:** `graph.py` 246, `OPS[op]` in `compute()`. Ci si arriva da `never()`, chiamata in `execute.py` per decidere se un ciclo può continuare.
- **Correzione possibile:** trattare `sampled` come una foglia in `compute()`, oppure far rispondere "non lo so" a `never()`. Sistema anche B2.

## M1 (MEDIO): il totale dell'esame può nascondere un errore

- **Prova:** `findings/exam/log.txt` ha due righe con la stessa impronta, la prima `same` e la seconda `different`. `exam.py log.txt` risponde `compared 1 ... wrong without a message 0`, uscita 0.
- **Può succedere davvero:** due file con lo stesso `top` ma un sottomodulo diverso (`q<=d` e `q<=~d`) hanno la stessa impronta, `82da7b2b38b7`.
- **Perché non è ALTO:** `sample.py` stampa comunque la riga `CASE ... different` ed esce con 1, quindi il lotto risulta rosso. Sbagliato è il totale, che è il numero usato per giudicare l'esame.
- **Riga:** `exam.py`, `if mark in marks: ... continue`, prima di guardare l'esito. Poi `sample.py`, `fingerprint()`.
- **Correzione possibile:** togliere i doppioni solo se l'esito è lo stesso, oppure fare l'impronta di tutti i moduli usati.

## M2 (MEDIO): `RecursionError` su catene molto lunghe

- **Circuito:** `rec9.sv`, un miscuglio di 3.000 bit fatto in un solo colpo di clock: `if (d[i]) h = h ^ (K*i); else h = h | i;`, poi `q <= h[3:0]`.
- **Uscita:** `RecursionError: maximum recursion depth exceeded`. Lo stesso con 4.096 giri (`rec6.sv`), con `rec5.sv` e con un circuito a caso (`my_700020.sv`).
- **Funziona invece** con 2.048 giri (`rec4.sv`) e con uno XOR di 4.096 byte (`rec7.sv`): 0 differenze.
- **Perché non è ALTO:** è una rottura, ma non ho trovato un circuito normale che ci arrivi. Se si applica la regola alla lettera ("rottura = ALTO"), diventa ALTO.
- **Riga:** `graph.py` 146 e 152, `extract` e `inner` si chiamano a vicenda. Il limite è in `check.py` 20.
- **Correzione possibile:** un percorso senza ricorsione, oppure trasformare `RecursionError` in una fermata con messaggio.

## M3 (MEDIO): limite delle tabelle costanti

| Tabella | Bit | Esito |
|---|---|---|
| 2.048 x 32 | 65.536 | tradotta, 0 differenze |
| 3.000 x 32 | 96.000 | fermata |
| 4.096 x 16 | 65.536 (4.097 voci con quella di riserva) | fermata |
| 1.024 x 72 | 73.728 | fermata: `array of 1025 x 72 bits that cannot be a memory` |

- **Il piano dice** (sezione 3) "tabelle costanti sopra 4.096 voci". Chi legge pensa che 1.024 x 72 passi.
- **Riga:** `moment.py`, `MAX_ARRAY_BITS = 1 << 16`.
- **Correzione possibile:** scrivere il limite vero nel piano, oppure alzarlo per le tabelle costanti.

## M4 (MEDIO): frase non vera nel piano

PIANO, R5 (righe 104-108) dice che per ognuna delle forme con due risposte esce un avviso, e tra le forme elenca solo i "registri oltre 64 bit". A1 mostra una forma senza avviso a 8 bit. Si sistema insieme ad A1.

## BASSI

- **B1.** `c4/k_lat.sv` e `perf/latv.sv`: esce l'avviso "a latch in the same vector as the signal that closes it", ma i segnali che lo chiudono sono ingressi. 0 differenze anche con `-O0`.
- **B2.** `c2/smp_if.sv` si ferma con "a loop whose number of rounds is not constant", ma il ciclo fa al massimo 5 giri. Senza `$sampled` (`smp_i2.sv`) passa con 0 differenze.
- **B3.** Tre forme legali e fermate con un messaggio, non elencate nella sezione 3 del piano.
- **B4.** PIANO riga 83 dice `netlist.py` 1.351 righe, sono 1.359. CONSEGNA riga 10 dice 3.801 casi noti, `known.tsv` ne ha 3.902. CONSEGNA non dice che l'ottava corsa ha provato il codice di prima di `0861210a`, che cambia `foreign()`.
- **B5.** `netlist.py` 208, `close()`: su una catena di 1.024 bit con un latch sul clock circa 9 s in più, misurati con il profilatore. Nessun caso pratico trovato.

---

## Cosa ho verificato

| Prova | Quanto | Esito |
|---|---|---|
| Espressioni contro il mio modello, scritto dallo standard | 405 moduli, 30 espressioni l'uno | solo `min / -1` a 64 bit (ha l'avviso) e fermate `x/x` |
| Circuiti a caso contro il mio modello, senza il C++ di Verilator | 180 per mettere a punto il modello, poi 400 piccoli e 400 grandi | 792 uguali, 5 senza riferimento, 2 fermati, 1 differenza che era un errore del mio modello |
| Lo stesso con cicli non srotolati | 110 finiti, più un lotto interrotto dal tempo verso il numero 250 | 0 differenze; 1 rottura (M2), 2 oltre il tempo |
| Circuiti con corse e latch, giudice del progetto anche con `-O0` | 383 | 0 sbagliati, 0 senza avviso, 1 "due risposte" con avviso, 110 fermati, 35 senza riferimento |
| Circuiti puliti e grandi, giudice del progetto | 244 | 234 uguali, 5 "due risposte" con avviso, 5 senza riferimento |
| Circuiti puliti con cicli, giudice del progetto | 400 | 394 uguali, 5 "due risposte" con avviso, 1 senza riferimento |
| Circuiti scritti a mano | circa 200 | solo i rilievi qui sopra |

- **Giudice:** tre errori messi apposta nel traduttore (primo valore a 0, `fits` sempre vero, livello che ignora il primo valore). `fuzz.py` li ha visti tutti e tre come `different`. Ho cercato un modo per farli scusare come "due risposte" o "non definito" e non l'ho trovato.
- **Velocità:** circa 27 circuiti normali (CRC, ordinatori, CAM, AES, bus, banchi di registri, processori PicoRV32), da 1,4 a 36 s. Il più lento è lento perché lo è Verilator (46 s da solo).
- **Documenti:** i totali delle corse 3, 4, 5 e 6, i numeri dei mutanti e le righe degli altri file principali tornano. I comandi `known.py 3/400`, `test_graph`, `cost.py`, `fuzz.py` e `check.py` funzionano come scritto.

## Cosa NON ho verificato

- Tutti i casi noti (3.902) e le corse lunghe: vietati dall'incarico, girano altrove.
- I file di ChiBench dal posto 4.000 in poi: esame chiuso, non aperti.
- La causa esatta delle 10 "due risposte" tra i circuiti puliti. Di una (`cl_300169.sv`) ho controllato che il mio modello dà il nostro valore; delle altre so solo che l'avviso c'è.
- I circuiti a caso che hanno superato il tempo (`my_700202.sv`, 800003, 100110, 100211) o quasi (500316, 162 s in tutto): sono fuori dal codice normale, non li ho ridotti.
- Se A1 compare in circuiti di terzi: non li ho cercati.

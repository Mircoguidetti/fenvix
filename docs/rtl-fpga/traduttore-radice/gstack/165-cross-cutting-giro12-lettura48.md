> **Quarantottesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `f0a34d74`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 373-381).

NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO, 0 AVVISO

Lettura 48, revisore C (il cliente: blocchi di chip per AI scritti come si scrivono davvero). Versione guardata: `f0a34d74`; base: la copia in `base/`.

**Prima il buono.** Nessun valore sbagliato, nessun guasto, nessun avviso mancante trovato. Fra gli sbagli messi apposta che ho giudicato, nessuno che cambia il circuito è passato per dimostrato (il dettaglio, con quello che resta aperto, è in fondo). A misura vera (32x32, 64-256 corsie) quasi tutti i blocchi si traducono in pochi secondi. L'ALTO è un tempo, su una forma sola. C'era già nella versione base.

| n. | voto | cosa | misura o prova |
|---|---|---|---|
| 1 | ALTO | rete di interruttori (omega, butterfly) con gli stadi in un array di righe: ogni corsia scrive in uno di due posti | 64 corsie con registri 35 s, 128 corsie **291 s**; con la correzione provata 4 s |
| 2 | MEDIO | la stessa forma con un processo per interruttore, o per corsia, si ferma; la sezione 3 del PIANO non la elenca | `FERMATO: t.r: bits at a position that changes, written by more than one process` |
| 3 | BASSO | avviso falso "bits read past the end of a vector, at a position that never changes" | `F2/flyp_64.sv` |
| 4 | BASSO | avviso falso "bits that may be read past the end of a field..." in un task chiamato sotto `if (c < 5)` | `d/n2.sv` |
| 5 | BASSO | avviso falso "a wire that a process reads between two =" quando uno stadio si copia intero (`s[k+1] = w`) | `e/stage.sv` |
| 6 | BASSO | avviso "registers ... in pieces that depend on themselves" su ogni pipeline di corsie sopra i 64 bit; CONSEGNA lo descrive molto più stretto | `e/pipe.sv` |
| 7 | BASSO | tempo non scritto fra i limiti: allocatore 32x32 con 32 arbitri a matrice da 32 | 98 s e 845 MB |

I tempi sono di processore (traduzione, più avvisi), con la macchina divisa con altri due revisori. Misura: `tools/tr.sh FILE` (`-b` = base, `-f` = la mia copia corretta in `fix/`). Giudizio: `tools/ck.sh FILE`. Il codice in `repo/` non l'ho toccato. I circuiti sono in `findings/`.

## 1. ALTO - ogni corsia scrive in uno di due posti, in una riga di un array

Circuiti: `findings/F1/omff_64.sv` e `omff_128.sv` (un registro dopo ogni stadio), `F1/omega_256.sv` (tutto in logica). È la rete che porta i dati alle corsie negli acceleratori per matrici sparse.
```systemverilog
p_t [N-1:0] st [S+1];
always_ff @(posedge clk) begin ...
  for (int s = 0; s < S; s++) begin
    for (int k = 0; k < N; k++) st[s+1][k].v <= 1'b0;
    for (int k = 0; k < N/2; k++) begin
      if (st[s][k].v)       st[s+1][2*k + 32'(st[s][k].t[S-1-s])] <= st[s][k];
      if (st[s][k + N/2].v) st[s+1][2*k + 32'(st[s][k + N/2].t[S-1-s])] <= st[s][k + N/2]; end end end
```

| circuito | codice sotto esame | con la correzione |
|---|---|---|
| `omff_32` | 3,1 + 1,6 s | 0,5 + 0,2 s |
| `omff_64` | 23,6 + 11,7 s | 1,1 + 0,5 s |
| `omff_128` | **193,6 + 97,8 s** | 2,8 + 1,3 s |
| `omega_64` (logica) | 3,8 + 3,5 s | 0,8 + 0,6 s (prima prova della correzione) |
| `omega_128` (logica) | 26,5 + 26,0 s | non misurato |
| `omega_256` (logica) | **130,1 + 126,0 s** | 5,1 + 3,2 s |

Il tempo cresce di circa 8 volte quando le corsie raddoppiano; il lavoro vero poco più di 2. La versione base è uguale (`omff_64`: 25,7 + 11,6 s): non è nato con le ultime correzioni.

Non è la forma in sé: la stessa rete con `p_t st [S+1][N]` (`omu_128`) chiede 2,2 s e in un vettore solo (`omp_128`) 3,9 s. Anche i circuiti a caso `gen/L/g109.sv` e `g112.sv` a 128 corsie passano gli 80 s, per la stessa causa.

**Il PIANO qui dice una cosa non vera.** Sezione 3, riga 167: il tempo cresce con i pezzi "anche se il posto cambia, quando i posti possibili sono pochi", e "vale anche per gli array normali di righe larghe". Per un array di righe non vale. Restano dichiarati lenti solo i posti "fra molti possibili": qui sono due.

**Riga.** `execute.py`, `assign`, ramo `ARRAYSEL`, `if at is not None and g.value(at) is None`:
```python
old = after(g, self.element(st, var, address), ...) if later else self.element(st, var, address)
value, position = g.insert_at(old, value, at), 0
```
A ogni scrittura rifà la riga intera, anche con due posti possibili. Il ramo `VARREF` poco sopra usa già `g.spots` e scrive solo i posti possibili.

**Correzione provata** (`findings/fix_execute.diff`): se la riga è fissa e `g.spots` dà pochi posti, si aggiunge una scrittura stretta per ogni posto, con la sua condizione (`assign_lane`). Con la copia corretta: `om_16`, `omff_16` e 11 circuiti a caso di `gen/` a 0 differenze; `fuzz.py` con `lanes`, `grid`, `loops`: 30 su 30 uguali. Non ho rifatto i casi noti. Su `omff_64` la mia versione fa uscire in più l'avviso `life-post`: da guardare prima di tenerla. A `gen_loops.py` manca un passo così: va aggiunto, altrimenti `scale.py loops` non lo vede.

## 2. MEDIO - fermata falsa: un processo per interruttore, o per corsia

`findings/n/two1.sv` (rete di 2 stadi) e `n/two6.sv` (doppio banco, mezza riga scelta da un bit):
```systemverilog
logic [N-1:0][1:0][W-1:0] m [2];
for (genvar i = 0; i < N; i++) always_ff @(posedge clk) if (we[i]) m[a][i][h[i]] <= d[i];
```
```
n/two1.sv FERMATO: t.r: bits at a position that changes, written by more than one process
n/two6.sv FERMATO: t.m: bits at a position that changes, written by more than one process
```
Ogni processo scrive solo le sue corsie, quindi nessun bit è di due processi. Lo stesso circuito passa se la memoria non è un array (`two7.sv`: 0 differenze, dimostrato) o se ogni corsia è un elemento (`two3.sv`). La base si ferma uguale. La sezione 3 del PIANO non lo elenca. La quinta e la sesta lettura avevano segnalato lo stesso messaggio su altri circuiti: questa parte è rimasta.

**Riga.** `netlist.py` 1521: si ferma quando le parti scritte si toccano, ma per una posizione che cambia `execute.py` segna tutto l'elemento (`size = s.width`).
**Correzione.** Segnare solo i posti possibili. Quella del punto 1 basta per `two1` (0 differenze, dimostrato). Non basta per `two6`, dove cambia anche la riga, né per `two4` (righe sotto i 64 bit). Se non si corregge, va scritto nella sezione 3.

## 3. BASSO - avviso falso su un bit che sceglie la corsia

`findings/F2/flyp_64.sv`, anche `F1/fly_128.sv`: `st[s+1][2*k + 32'(c[s][k])] = st[s][k]`, con `c[s][k]` sempre dentro `c`.
```
NOTE bits read past the end of a vector, at a position that never changes: ... line 10, line 9
SEL line 9 position 447 width 1 wide [16, 16, ...] size 448        (tools/dbg_sel.py)
```
La lettura è di 1 bit al posto 447 di 448. Il codice le dà 16 bit, la larghezza della corsia scritta fuori, e conclude che esce.
**Riga.** `netlist.py`, `unfolded`: `for y in walk(x["lsbp"][0]): wide[y["loc"]] = max(...)` scende anche nelle selezioni dentro l'indice.
**Correzione provata** (`findings/fix_netlist.diff`): saltare quello che sta dentro un'altra `SEL` dell'indice. L'avviso sparisce in `flyp_64`, `fly_128` e `om_64`. Non ho controllato se si perde un avviso vero altrove.

## 4. BASSO - avviso falso in un task con l'indice già controllato

`findings/d/n2.sv`: `task col(j, v); for (i...) if (m[i][j]) ...` chiamato con `if (c < 5) col(c, d)`, su `logic [3:0][4:0] m`.
```
NOTE bits that may be read past the end of a field of a struct, or of an element of a vector with more than one dimension: ... line 2
```
Senza il task (`n1.sv`, `n3.sv`) l'avviso non c'è.
**Riga.** `execute.py`, `outside`: con `i = 0` Verilator toglie la somma `0*5 + j`, resta un `EXTEND`, e il codice, che aspetta un `ADD`, avvisa senza guardare i limiti.
**Correzione provata**: in quel caso la riga è la prima, `base = 0`. L'avviso sparisce in `n2.sv` e `tasks.sv`.

## 5. BASSO - avviso falso quando uno stadio si copia intero

`findings/e/stage.sv`: `logic [7:0] s [S+1][N]; ... assign s[k+1] = w;`, con `w` fatto da `s[k]`. È il modo normale di scrivere gli stadi di un ordinatore (`b/bitonic.sv`).
```
NOTE a wire that a process reads between two = to something that the wire is made of: ... t.g[0].w at line 4, ...
```
Il giudice, con `FRONT_PLAIN=all`: 0 differenze, dimostrato per tutti gli stati. Se la copia si scrive un elemento alla volta (`b/bit2.sv`) l'avviso non esce.
**Riga.** `netlist.py` 257-259 (`middle`): conta le scritture di tutta la variabile `s`; `w` viene dallo stadio prima, il processo scrive quello dopo.
**Correzione** (non provata): contare solo gli elementi da cui il filo dipende.

## 6. BASSO - "registers of more than 64 bits written in pieces that depend on themselves"

`findings/e/pipe.sv`, tre registri in fila, 16 corsie da 16 bit: `p1[i] <= a[i] * 3; p2[i] <= p1[i] + 1; q[i] <= p2[i];`. L'avviso nomina `t.p1` e `t.p2`, che non dipendono da sé stessi. Il giudice con `FRONT_PLAIN=all`: 0 differenze, dimostrato. Esce anche su `w[K-1:1] <= w[K-2:0]` (`g/conv.sv`) e su un sistolico (`g/sysgen.sv`).

CONSEGNA (riga 595) lo conosce solo per "un contatore per corsia ... da 65 corsie in su". In realtà esce su quasi ogni pipeline larga, e chi legge gli avvisi smette di guardarli. Non ho cercato se c'è un caso in cui è vero.
**Riga.** `netlist.py` 246-247 (`wide`): basta che il processo legga e scriva la stessa variabile a pezzi.
**Correzione** (non provata): chiedere che il pezzo scritto dipenda da un altro pezzo dello stesso registro. Come minimo, correggere la riga di CONSEGNA.

## 7. BASSO - un tempo da scrivere fra i limiti

`findings/u/vcal.sv` (8 porte per 4 canali: 32 arbitri a matrice da 32 richieste, in un modulo): 75 + 22 s, 845 MB. Cresce circa con il lavoro, che va con il cubo (16 richieste: 11 s, 24: 45 s), e il profilo è piatto: non ho trovato uno spreco da togliere. Manca nella sezione 3.

## Cosa ho verificato

- **Giudizio contro Verilator:** circa 98 circuiti. circa 93 a 0 differenze, 5 fermati (`two1`, `two4`, `two5`, `two6`, `two8`). Una parte anche contro `-O0`.
- **Blocchi:** sistolico con doppio peso e saturazione, bf16 e fp32 (somma, prodotto, fma, divisione), softmax con tabelle, quantizzazione, unità sparsa, NoC con canali virtuali, crossbar, arbitri, HBM, DMA (giudicato a 128 bit, tradotto a 1.024), registri vettoriali, ECC, CRC, Booth, prefix adder, ordinatore, Benes, omega, TLB, code, scoreboard, CSR, processore di comandi, FIFO fra due clock, celle che spengono il clock, scan, cambio di clock, clock divisi, latch, SRAM a due porte. Con package, interfacce con modport, struct, union, enum, tipi come parametri, funzioni, moduli ricorsivi.
- **A caso:** 20 circuiti piccoli di un mio generatore (`tools/gensw.py`), tutti uguali; altri 30 solo per il tempo, a 32, 64 e 128 corsie.
- **Tempi a misura vera**, traduzione più avvisi: sistolico 32x32 38 s (nei limiti scritti), crossbar 64x64 7 s, mesh 4x4 13 s, 64 corsie bf16 3 s, ordinatore a 64 8 s, scheduler a 64 posti 14 s, HBM con 32 richieste 5 s, 64 fma con divisore 5 s.
- **Sbagli messi apposta** (stesso `spoil` di `misread.py`, uno per volta): 135 su 30 circuiti. 83 visti, 22 che fermano la traduzione, 25 senza differenza in 2.000 tick, 5 senza risposta in 120 s (uno guardato: un ciclo che non finisce mai, limite scritto).
- **I 25 senza differenza:** 15 rimessi davanti al giudice intero. 7 li ha visti lo stesso, anche `GT` letto `GTE` nell'ordinatore con chiavi uguali. Degli altri 8, 5 sono dimostrati uguali e 3 hanno `NOT PROVED` nel testo.
- **`decided`, uscite dai cicli:** cicli con più `break`, `continue` e `return` sotto un reset e sotto un `else` (`d/brk.sv`, `d/fnret.sv`, `d/tasks.sv`): 0 differenze.
- **`<=` nella logica che fa un clock:** con una lista (`always @(clk or en)`) l'avviso non c'è ed è giusto così: Icarus dà gli stessi valori. Con `always @*` c'è.

## Cosa NON ho verificato

- I casi noti con le mie correzioni, e `unseen.py`.
- I circuiti grandi solo tradotti, non giudicati: i valori li ho controllati sulle versioni piccole.
- Valori dello standard: Icarus non legge quasi nessuno dei miei circuiti (31 rifiutati), quindi il confronto è quasi solo con Verilator.
- 10 dei 25 sbagli senza differenza, e gli altri 4 senza risposta.
- `mixed.py`, `shared_starts` e `brought`: usati solo di passaggio, senza circuiti cercati apposta.
- ChiBench dal numero 4.000 in poi: mai aperto.

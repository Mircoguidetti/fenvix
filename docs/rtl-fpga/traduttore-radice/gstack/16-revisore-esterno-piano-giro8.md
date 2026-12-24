# Revisore esterno del piano, giro 8 (23/12/2026)

Revisore indipendente: ha ricevuto solo il piano, il codice e la domanda. Non ha letto gli altri rapporti di questa cartella né la sezione 9 del piano.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con una prova eseguita):**
- circa 940 file Verilog scritti apposta, passati dal traduttore (`radice`) e confrontati con Verilator 5.054 (tabella sotto);
- ogni errore elencato qui come valore sbagliato è stato rifatto **da solo** con `bash /tmp/cr/q1/u.sh FILE radice` (la prova vera del progetto, 4 corse), non solo con il mio programma veloce; per almeno un file di ogni causa anche con `oggi`;
- per la causa 1 ho letto anche il testo intermedio di circt-verilog;
- il banco (`prova.py`, `bench_all.py`, `corri.py`, `rifai.py`, `pilota.py`): letto tutto, e provato con file fatti apposta per ingannarlo;
- nel piano (sezioni 1-8): ho rifatto le somme di ore, corse, casi e forme. Tornano (38 ore; 4.000 per corsa; 602 = 430+170+2; 269 costrutti).

**NON verificato:**
- i numeri delle raccolte grandi e delle corse su GitHub (non ho rifatto le corse, né aperto file ChiBench fuori elenco, come da limiti);
- se i costrutti sbagliati compaiono nei progetti veri scelti per il prodotto: non li ho cercati lì (vietato aprirli). Quanto pesano nella pratica è un mio giudizio, non una misura;
- la stima in ore dei passi: non c'è un dato con cui controllarla;
- la riga `NOT COMPARED` contata come "passa" da `corri.py`, `rifai.py` e `pilota.py`: nel codice è così, ma non sono riuscito a produrre un file che la faccia uscire. Quindi non la conto come rilievo.

## File scritti e come sono finiti

| Gruppo | File | Passano | Fermati con messaggio | Diversi | Verilator rifiuta |
|---|---|---|---|---|---|
| scritti a mano (costrutti e stile dei chip veri) | 389 | 186 | 168 | 29 (+1 sotto) | 5 |
| confronti con segno, uno per file | 96 | 92 | 2 | 2 | 0 |
| a caso: flusso, `if`/`case` annidati, funzioni | 200 | 162 | 38 | 0 | 0 |
| a caso: due clock e reset | 140 | 94 | 46 | 0 | 0 |
| a caso: variabili `=` dentro un blocco con clock | 80 | 77 | 2 | 1 | 0 |
| a caso: blocchi `initial` | 30 | 6 | 24 | 0 | 0 |

"+1": un file diverso il cui esito nel mio registro è tagliato, rifatto poi da solo (`z20`). In più 6 file per ingannare il banco e 2 a mano fermati.
I diversi non sono 33 errori: vengono da **cinque cause** (1-5) più due falsi allarmi del banco (9 e 10, nomi con escape).

I file dei rilievi sono in `/tmp/rev_g8_b/findings/`.

## Rilievi

### 1. CRITICO: pezzo di un vettore con segno dichiarato con `typedef` trattato come numero con segno

```verilog
module t1(input clk, input [7:0] d, input [7:0] g, output reg q);
  typedef logic signed [7:0] t8;
  wire t8 w = d;
  always @(posedge clk) q <= w[7:4] > w[3:0];
endmodule
```

`u.sh t1.sv radice` (e uguale con `oggi`):
`DIFFERENZA tick attivo 0: registro q diverso: interprete 0x1, verilator 0x0 / tick attivo 3: interprete 0x0, verilator 0x1`

Per lo standard un pezzo `w[7:4]` è sempre **senza** segno. circt-verilog, se il tipo passa da un `typedef`, lo legge **con** segno: scrive `moore.sgt`; con lo stesso file senza `typedef` scrive `moore.ugt`.
Sbagliano: `>`, `<`, `>=`, `<=`, `/`, `>>>`, il bit singolo `w[7]`, le memorie `m[i][3:0]` e i parametri con quel tipo.
È il modo normale di scrivere filtri e conti con segno (`typedef logic signed [15:0] sample_t;`).

Altri file, tutti sbagliati per la stessa causa: `m8.sv` (rilevatore di picco: `peak` 0x0 contro 0xd), `m9.sv` (`>>>`: 0xc contro 0x4), `m10.sv` (`/`: 0x0 contro 0x2), `m4.sv`, `x_tdparam.sv` (funzione di saturazione: 0x7f contro 0xc8), `x_tdmem.sv` (memoria), `bk6.sv` (trovato dal generatore a caso).

**Causa nel nostro codice:** la tabella prende da Verilator il segno delle **estensioni** (`sonda/tabella.py:913` e seguenti; piano, riga 191) e dei conti negli indici, ma nessuno confronta il segno di `sgt/slt/divs/mods/ashr` con il nodo di Verilator (`GT` o `GTS`, `DIV` o `DIVS`, `SHIFTR` o `SHIFTRS`). Se i due operandi hanno già la stessa larghezza non c'è estensione, e l'errore passa.
**Come si sistema:** lo stesso abbinamento per punto del sorgente, esteso a queste operazioni; se il nodo non si trova, fermarsi. Va aggiunto al passo 5 del piano e alle forme (sarebbe la 25ª), con un generatore che usi `typedef`.

### 2. CRITICO: `<=` e `=` sulla stessa variabile dentro `initial`

`c_init_nb.sv`: `initial begin x <= 5; x = 3; end`, poi un `always @(posedge clk)` legge `x`.
`u.sh`, `radice` e `oggi`: `registro p diverso: interprete 0x3, verilator 0x5` (lo standard dice 5).
Stessa causa: `r_const_nb.sv` (0x3 contro 0x5), `d_nb13.sv` (con reset asincrono: 0x0 contro 0x8).

**Causa:** il controllo che ferma `=` e `<=` mescolati guarda solo i blocchi con un fronte (`fase1/fnxir/converti.py:382`, `con_fronte`). Gli `initial` non li guarda nessuno.

### 3. CRITICO: ordine delle letture perso dentro `initial`

`r_const_order2.sv`: `reg [3:0] k = 4; reg [3:0] l; initial begin l = k; k = 5; end`
`u.sh`, `radice` e `oggi`: `registro p diverso: interprete 0x5, verilator 0x4` (lo standard dice 4).
Stessa causa: `s_seq7.sv` (`if (k==4) l = 1; else l = 2; k = 5;`: 0x2 contro 0x1), `s_seq8.sv` (lettura di un filo: 0x3 contro 0x0, anche con `oggi`), `s_seq6.sv` e `r_const_order.sv` (0x5 contro 0x0; in `r_const_order.sv` sono due `initial` diversi e lo standard non fissa l'ordine).

**Causa:** il passo `llhd-hoist-signals` (`sonda/radice.py:24`) porta la lettura di `k` fuori dal blocco `initial`: così legge il valore finale. Visto stampando il testo dopo ogni passo. Nessun controllo se ne accorge.
**Come si sistemano 2 e 3 insieme:** fermarsi se in un `initial` una variabile è scritta con `<=`, oppure letta e anche scritta da un `initial`; o prendere il valore iniziale già calcolato da Verilator.

### 4. CRITICO: `=== 1'bz` e `!== 1'bz` su un filo a tre stati

`e_z_expr.sv`: `wire [7:0] x = a ? d : 8'hzz;` e `q <= x === 8'hzz;`
`u.sh`, `radice` e `oggi`: `tick attivo 3: registro q diverso: interprete 0x0, verilator 0x1`.
Stessa causa: `z1.sv` (0x0 contro 0x7), `z2.sv` (`!==`: 0x1 contro 0x0), `z20.sv`, `z25.sv` (`bufif1` in un sotto-modulo). `z23.sv` lo fa su un ingresso semplice: lì ha ragione lo standard con noi (un ingresso pilotato non è mai z), ma il valore è comunque diverso da Verilator e nessuno ferma.

**Causa:** circt risponde sempre "falso" al confronto con una costante z. Il controllo "costante con X in un'espressione con variabili" (`sonda/tabella.py:826`) usa l'elenco `MIXED` (`sonda/four_state.py:120`), dove `case_eq` e `case_ne` mancano.
**Frase falsa nel piano**, righe 264-265: "le altre forme con `z` sono giuste e passano". Lo stesso è scritto in testa a `sonda/initial_values.py:2`.

### 5. CRITICO per la regola, raro nella pratica: istruzione dentro `cover`

`h_cover.sv`: `cover (a) q <= d;`
`u.sh`, `radice` e `oggi`: `registro q diverso: interprete 0xb0, verilator 0x0`. Anche Verilator da solo, senza `--no-assert`, lascia `q` a 0. Lo standard dà ragione a noi, ma il piano promette lo stesso valore di Verilator oppure un messaggio.
**Causa:** nessun controllo sulle istruzioni dentro `assert`, `assume` e `cover`. Basta fermarsi.

### 6. ALTO: il "riferimento indefinito" scusa un registro davvero sbagliato

`ub2.sv`: il registro `r` del modulo in cima è sbagliato (causa 4); un sotto-modulo ha un altro registro che si chiama anche lui `r`, scritto con una potenza indefinita in C++.
`u.sh`: `0 differenze (4 corse) RIFERIMENTO INDEFINITO: r, u/r: shift exponent 49 is too large`
`ub4.sv`: `r` è solo **letto** nell'istruzione segnalata, e viene scusato lo stesso: `0 differenze ... RIFERIMENTO INDEFINITO: r, w`.
Il piano (righe 280 e 409) dice il contrario: "solo se la riga segnalata scrive **quel** registro".

**Causa:** `sonda/prova.py:136` cerca il nome in tutta l'istruzione, non solo a sinistra dell'uguale, e accetta qualunque nome che finisce allo stesso modo.

### 7. ALTO: la scusa vale per tutta la corsa, non per il momento in cui il riferimento è incerto

`ub3.sv`: `w <= b ? 4'd2 ** {1'b1,x} : {39'd0, (z === 1'bz)};` Quando `b` è 0 il valore di Verilator è certo e il nostro è sbagliato. Esito: `0 differenze (4 corse) RIFERIMENTO INDEFINITO: w`.
`ub5.sv`: lo stesso con una lettura oltre la fine: `0 differenze (4 corse) RIFERIMENTO INSTABILE: p`.

**Causa:** `sonda/prova.py:89-99` e `sonda/bench_all.py:84-93` tolgono il **nome** dall'elenco degli errori, per tutti i tick. `corri.py` poi li conta a parte e finisce con codice 0 (riga 92); `pilota.py` li elenca a parte (righe 42-43); `rifai.py` se ne accorge solo se l'esito atteso era un altro.
**Come si sistema:** scusare solo i tick in cui i due modelli di Verilator danno valori diversi (per gli instabili il dato c'è già in `unstable`); per gli indefiniti, contare il caso come "da guardare", non come scusato.

### 8. MEDIO: l'ultima corsa a caso non ha più i due generatori di indici

Il piano (riga 402): "il criterio vale sull'**ultima** corsa, con tutti i generatori". Ho contato quale generatore parte per ogni seme (`whichgen.py`):

| Semi | genera1 (indici) | genera2 (indici) | genera3 | costanti | struttura | parametri |
|---|---|---|---|---|---|---|
| 500000-503999 | 500 | 500 | 1.000 | 1.000 | 1.000 | 0 |
| 600000-603999 | **0** | **0** | 1.000 | 1.000 | 1.000 | 1.000 |

**Causa:** `casi/a-caso/corri.py:31`: da 600000 il resto 1 su 4 va tutto ai parametri, cioè proprio i posti dei due generatori di indici (riga 35). Le forme 18 e 19 sono di indici: la corsa 6 non le prova.

### 9. MEDIO: `--no-assert` nel riferimento fa sembrare sbagliata una traduzione giusta

`f_assert_act.sv`: `assert (a) q <= d; else q <= e;` e `h_assume.sv`. `u.sh`: `interprete 0xb0, verilator 0x0`. Verilator con le sue opzioni normali dà il **nostro** valore; lo 0 nasce solo da `--no-assert`, aggiunto da `sonda/prova.py:58`. Quindi il riferimento non è "Verilator non modificato" per questi file. Fermandosi come nel rilievo 5 si risolvono tutti e due.

### 10. BASSO

- **Nomi con escape:** `f_escaped.sv` (`reg [3:0] \x-y ;`) dà `DIFFERENZA copertura dei nomi sotto il 100% (H5): mancano in Verilator ['x-y']`. È un falso allarme, non un errore nascosto; ma il piano (riga 273) dice che il banco legge i nomi con escape.
- **Primo confronto:** il piano (riga 324) dice che lo stato si confronta "prima del primo fronte". `bench_all.run` prima del primo fronte confronta solo le uscite; i registri dal primo fronte in poi.
- **Righe della sonda:** il piano (riga 627) dice 2.857, `wc -l sonda/*.py` dà 2.889.

## Perché le 4.000 prove a caso non li hanno visti

Nessuno dei sei generatori scrive: pezzi di tipi `typedef` con segno, blocchi `initial` con più istruzioni, confronti con `z`, azioni di `assert`/`cover`. Lo "0 su 4.000" è vero, ma non copre queste forme. Vanno aggiunte ai generatori prima della corsa che vale come criterio.

## Cosa ha retto bene

I controlli sull'ordine fra blocchi con clock, sulle variabili statiche, sulle funzioni con effetti, su `++` nelle espressioni e su clock usati in modi strani hanno sempre fermato con un messaggio. Nei file a caso l'unico errore è quello della causa 1.

## Voti

| CRITICO | ALTO | MEDIO | BASSO |
|---|---|---|---|
| 5 | 2 | 2 | 3 |

**Verdetto: NON pulito.** Il disegno del traduttore regge e nessun rilievo chiede di cambiare strada. Prima di scrivere il codice definitivo servono: il controllo del segno su confronti, divisioni e spostamenti (1), quattro stop (2-5), la scusa del banco legata al momento e al registro giusto (6-7), tutti i generatori nell'ultima corsa (8).

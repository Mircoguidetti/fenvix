> **Seconda lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `1502b58d`. Ogni rilievo è stato rifatto da chi scrive il codice. Corretti nel commit `60e0f115`, tranne i registri con una parte fatta da un `assign` (M3 di A, M4 di B) e il messaggio "loop" su una porta di clock dentro un vettore (B3 di A): si fermano con un messaggio, non danno valori sbagliati, e sono scritti fra i limiti del piano (sezione 3). La correzione deve ancora passare da revisori nuovi (terza lettura). I file citati in `/tmp/rev_g12p2_a/` sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass2/` (`reviewer_a/`, `tools_a/`).

# Giro 12, secondo passaggio, revisore A: traduttore da Verilog a FNX-IR (commit `1502b58d`)

## Esito: NON PULITO

Resta un modo di dare un valore sbagliato senza avviso, diverso da **tutte e quattro** le versioni di Verilator provate. Ci sono anche tre difetti alti: un guasto nuovo, nato con queste correzioni; due risposte di Verilator non dichiarate; un punto che il banco non vede.

| Voto | Quanti | Quali |
| --- | --- | --- |
| CRITICO | 1 | C1 variabile letta su una strada che non l'ha scritta, poi riscritta: usiamo il valore nuovo, Verilator quello vecchio |
| ALTO | 3 | A1 `notes()` si rompe se c'è una porta di clock e un filo non traducibile; A2 vettore o struct scritto a pezzi e letto intero: due risposte senza avviso; A3 il banco cambia tutti gli ingressi a ogni istante e non vede A2 |
| MEDIO | 5 | M1 avvisi che non c'entrano coprono una differenza; M2 fermate false nuove; M3 struct con un campo da un clock e uno da un `assign`: fermata non dichiarata; M4 avviso falso su `v[8*i +: 8]`; M5 funzione che non dà sempre un valore: "DIFFERENZA" e valori diversi dal Verilator pubblico |
| BASSO | 3 | B1 avviso falso con la lista in una macro; B2 tabella e stato del piano vecchi; B3 messaggio falso "loop" su una porta di clock dentro un vettore |

Vengono da questo diff: A1, M2 (in parte), B1. C1 e M1 sono rilievi del giro 12 chiusi solo in parte. B2 è un rilievo del giro 12 non corretto. A2 (forma con i bit che nessuno scrive), A3, M3, M4, M5 e B3 c'erano già al commit `312ce890`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (Verilator 5.054, su una copia; le uscite sono confrontate con 4 versioni: normale, `-O0`, `-O3`, `--public-flat-rw`):

- Ogni circuito dei rilievi C1, A1, A2, A3, M1-M5, B1 è stato eseguito. I numeri delle differenze cambiano un po' da una corsa all'altra a seconda degli ingressi; le differenze ci sono sempre.
- Circa 100 circuiti scritti a mano (UDP, `wor`/`tri`, interfacce, classi, FIFO tra due clock, asserzioni...): uguali, tranne quelli dei rilievi.
- Prove note (`known.py`, 1 parte su 40): 95 circuiti, 0 diversi dall'atteso.
- Circuiti a caso, con sei generatori miei:

| Generatore | Circuiti | Uguali | Due risposte | Fermati | Senza riferimento | Problemi |
| --- | --- | --- | --- | --- | --- | --- |
| `garr` (array, più scrittori) | 32 + 131 | 121 | 20 | 19 | 3 | 0 |
| `gcom` (temporanei riusati) | 25 + 176 | 148 | 0 | 47 | 6 | 0 |
| `gclk` (clock, latch) | 224 + 2.096 | 1.645 | 37 | 638 | 0 | 0 |
| `gloop` (bit sparsi) | 288 + 192 | 201 | 0 | 279 | 0 | 0 |
| `gblk` (funzioni, liste) | 144 | 104 | 3 | 36 | 0 | 1 "uguale" per il banco, diverso per il mio giudice |
| `gpart` (vettori a pezzi) | 96 | 73 | 9 | 0 | 0 | 12 senza avviso, 2 "uguale" ma diversi (A2, A3) |

- Tre corse più lunghe di `gcom` le ho fermate io prima della fine, senza totali: hanno trovato C1 (seme 10070) e un caso di A2 (seme 30929). Una corsa lunga di `gblk` l'ho fermata a fine tempo: ha dato 2 guasti (1712 e 2472, tipo A1) e 2 "different" (1942 e 2285, tipo M5).
- Tempi: il predittore di salti con 8.192 contatori si traduce in 7,2 s (prima 260 s). Il rilievo sui tempi del giro 12 è chiuso per quel caso. Una catena di 400 rotazioni da 64 bit chiede 55 s.
- Correzioni di prova, solo nella mia copia `fix/`: fermano C1, tolgono il guasto A1, avvisano su una parte di A2. Le differenze sono in `findings/correzioni_provate.diff` e `findings/A3_banco_ingressi_fermi.diff`.

**NON verificato**:

- La serie intera delle prove note e delle corse lunghe del progetto (vietata dalla consegna); i file di ChiBench non li ho aperti.
- I numeri delle corse scritti nel piano (826 file, 200 circuiti a caso...): non li ho rifatti.
- Quanto costano le correzioni proposte in avvisi e fermate in più su codice vero.
- I generatori del progetto con gli ingressi fermi: provati solo `order` (24) e `clocks` (24), 0 differenze senza avviso; `structure` non finito.
- **Sospetto non provato:** `check.py:88` spegne gli stati a caso per tutto il circuito quando c'è un latch nascosto (`ref.hidden`, `bench.py:159`) e non lo stampa. Ho provato a nascondere così un errore messo apposta: il banco lo ha visto lo stesso con le altre corse. Non lo conto.

## Come rifare le prove

```
. /tmp/rev_g12p2_a/tools/env.sh; cd /tmp/rev_g12p2_a
python3 -I $C findings/NOME.sv MODULO - [clk=2]     # il banco del progetto
python3 -I $J findings/NOME.sv MODULO [clk=2 | -]   # il mio giudice, 4 versioni, solo uscite
```
MODULO è il nome del file, tranne A1 e A1b (`gate`).

## CRITICO

### C1. Una variabile letta su una strada che non l'ha scritta, e poi riscritta da tutte

```verilog
always @* begin y = a; if (s) t = a; else y = t; t = b; end
```
```
C1_ramo_che_legge.sv | DIFFERENZA tick 4: output y: ours 0x2, Verilator 0x0 (141 in all)
giudice: ALLDIFF, y tick 19: nostro 0x3, Verilator 0xe in serie, O0, O3 e pub; NOTES []
```
Con `s = 0`, `y` deve prendere il `t` lasciato dalla volta prima. Le quattro versioni di Verilator fanno così; noi diamo il `t` nuovo (`b`). Nessun avviso.

Altre sei forme, tutte con differenze: ALU con un `case` (C1b), due uscite (C1c, C1d), array (C1e), mezzo vettore (C1f), macchina a stati in un solo processo (C1g). Il banco lo vede; il traduttore da solo non dice niente.

**Causa.** È il C2 del giro 12, chiuso a metà. `execute.py:271-272`, `read()`: se la variabile non è ancora stata scritta, va solo in `reads`. `netlist.py:444`, `check_again`: `held` guarda i latch e `halfway`, non `reads`.

**Correzione provata.** Aggiungere `or v in p.runner.reads` a `held`: tutte e sette le forme vengono fermate. Costo visto: si fermano anche 4 dei miei circuiti a mano che oggi escono giusti (g1, g2, f1, f2). Il costo su codice vero va misurato.

## ALTO

### A1. Una porta di clock e un filo che non si sa tradurre: il traduttore si rompe (nuovo)

```verilog
reg le; always @* if (!clk) le = en;  wire gclk = clk & le;  always @(posedge gclk) q <= d;
real volts; always @* volts = sample * 0.0129;   // solo per le forme d'onda
```
```
1502b58d: tree.Stop: variable gate.volts: its type is not made of bits (eccezione di Python)
312ce890: 0 differenze (1 registers, 0 memories, 1 operations, 100% of the bits moved)
```
Lo stesso con `wire [63:0] stamp = $time;` (A1b) e con una funzione non `automatic` usata da un processo con clock e da un `assign` (A1c). Prima del diff tutti e tre passavano. Nei circuiti a caso è successo due volte (`gblk` 1712 e 2472).

**Causa.** `close()`, `netlist.py:178-190`, chiamata da `remarks()` (riga 123), risolve **tutte** le variabili combinatorie, anche quelle che non servono a nessuna uscita. La fermata non viene presa e diventa un guasto.

**Correzione provata.** Prendere `(Stop, Loop)` dentro `close()` e passare alla variabile dopo: A1, A1b e A1c tornano a "0 differenze".

### A2. Un vettore o una struct scritta a pezzi e letta intera: due risposte senza avviso

Il piano promette (R5) che, se Verilator può dare due risposte, il traduttore lo dice. Qui non lo dice.

**Bit che nessuno scrive** (campo riservato), con il valore letto e poi riscritto:
```
A2_struct_riservato.sv DUE RISPOSTE SENZA AVVISO: output y: ours 0x602, Verilator 0x1602 (93 in all)
giudice: serie e O3 diversi da noi; O0 e pub uguali a noi; NOTES []
```
Con `-fno-dfg` il Verilator normale torna uguale a noi, quindi viene dal passo `dfg`. Uguale in A2b e A2c.

**Un altro processo o un `assign` scrive gli altri bit:**
```verilog
always_latch if (en) p.valid = vld;
always_comb begin p.op = op; p.data = d; y = p ^ 13'h55; end
```
```
A2d_valid_latch.sv, giudice: serie, O0 e O3 diversi da noi (y 0x10f contro 0x110f); solo pub uguale; NOTES []
A2d_valid_latch.sv, banco:   0 differenze (100% of the bits moved)
```
Uguale in A2e, A2f e A2h. In A2g è diverso solo `-O0`.

**Perché ALTO e non CRITICO.** Il nostro valore è quello del Verilator con le variabili pubbliche ed è quello che chiede lo standard: manca l'avviso. È lo stesso metro usato per A1 nel giro 12. Attenzione però: in A2d le tre versioni che userebbe un cliente sono d'accordo tra loro e diverse da noi.

**Causa.** `remarks()` (`netlist.py`, circa 113-140) non ha un avviso per questa forma.

**Correzione.** Provata solo per i bit che nessuno scrive: l'avviso esce su A2, A2b, A2c. Non basta per gli altri. Proposta generale, non provata: avvisare quando un processo combinatorio legge, di un vettore che scrive in parte, bit che non scrive lui.

### A3. Il banco cambia tutti gli ingressi a ogni istante

`bench.py:380`, `given()`, dà un valore nuovo a ogni ingresso di dati a ogni istante. Il caso "cambia un solo ingresso" quasi non succede, e gli errori di "chi riparte quando" si vedono proprio lì.

```
A2d_valid_latch.sv, banco del progetto, anche con FRONT_PLAIN=all: 0 differenze
A2d_valid_latch.sv, banco con ingressi fermi ogni tanto: DUE RISPOSTE SENZA AVVISO: ours 0xfea, Verilator 0x1fea (9 in all)
A2h_latch.sv: 0 differenze -> DUE RISPOSTE SENZA AVVISO (4 in all)
```
**Correzione provata** (`findings/A3_banco_ingressi_fermi.diff`): in 2 istanti su 3 ogni ingresso resta fermo con probabilità 70%. Dopo la modifica vanno rifatte le corse: gli "uguale" ottenuti finora non coprono questa classe.

## MEDIO

**M1. Un avviso che non c'entra copre una differenza.** `explained()`, `netlist.py:144-154`, dice nel commento che un avviso su una parte non dice niente delle altre. Non è sempre vero. In M1_s4 la differenza su `any` viene da un vettore scritto a pezzi, ma il banco la accetta per un avviso sul reset di un registro a monte:
```
M1_s4.sv VERILATOR HA DUE RISPOSTE: output any: ours 0x1, Verilator 0x0 (11 in all; NOTE resets that are active when high: they have to start from 0 (rst))
```
Uguale in M1_s2 (avviso su un `initial` di altre variabili) e M1_s3 (indice di un'altra uscita dello stesso processo). Quando i due pezzi sono del tutto separati, il banco dice giustamente "senza avviso". Correzione: legare l'avviso alla variabile e al bit, non a tutto ciò che il processo tocca.

**M2. Fermate false nuove.** Circuiti giusti, con "0 differenze" al commit `312ce890`, ora fermati con un messaggio che parla di un latch che non c'è:
```
M_falsa_c1.sv FERMATO: line 3: a latch that is read and then written again in the same process
```
`tmp` viene usato solo quando è stato scritto (`y = (s1|s2) ? tmp : 0`). Uguale in M_falsa_c4 (ricerca con un ciclo) e M_falsa_c5 (funzione che azzera il suo temporaneo). M_falsa_a5 e M_falsa_a8 si fermavano già prima. Se la fermata resta, va scritta tra i limiti del piano e il messaggio va corretto.

**M3. Struct con un campo da un clock e uno da un `assign`: fermata.** È una forma comune (`valid` registrato, `data` combinatorio) e non è tra i limiti della sezione 3 del piano.
```
M_struct.sv FERMATO: M_struct.s: written both on a clock edge and by a combinational process
```

**M4. Avviso falso su un indice sempre dentro il vettore.** `v[8*i +: 8]`, con `i` di 2 bit e `v` di 32, non esce mai dalla fine:
```
M_nota_indice.sv | 0 differenze (NOTE line 2: bits that may be read past the end of a vector; NOTE ... written past the end ...)
```
Causa: `execute.py`, `select()`/`furthest()`. Insieme a M1 può nascondere differenze vere.

**M5. Funzione che su una strada non dà un valore, chiamata da un processo con la lista incompleta.** L'avviso c'è, ma il banco dice "DIFFERENZA":
```
M_funzione_senza_valore.sv | DIFFERENZA tick 1: register r: ours 0xf, Verilator 0x0 (185 in all; NOTE ...)
giudice: serie, O3 e pub danno 0x0; solo O0 è uguale a noi
```
Qui è falsa la frase di R5 "noi diamo i valori del Verilator con le variabili pubbliche". I casi 1942 e 2285 di `gblk` hanno la stessa forma e lo stesso avviso.

## BASSO

**B1. Avviso falso se la lista è una macro.** Con ``always @(`SENS)`` e `` `define SENS p or q`` esce "a process with a list of signals that never change". `listed()`, `tree.py:51`, legge il testo senza espandere la macro. Nuovo in questo diff.

**B2. Il piano è rimasto indietro.** La tabella della sezione 2 dice `netlist.py` 1.075 righe (sono 1.309), `execute.py` 549 (543), `schedule.py` 139 (130). La testata dice ancora che i rilievi del giro 11 non sono corretti. Il rapporto `gstack/23` dice invece "tutti confermati, tutti corretti": questo rilievo del giro 12 (B2) non lo è, e C2 e M1 lo sono solo in parte.

**B3. Messaggio falso "loop".** Una porta di clock scritta con il latch e il clock nello stesso vettore da 2 bit viene fermata con "a loop of logic without a register", ma il giro non c'è (`h/j1.sv`, `h/j2.sv`).

## Passi gstack

Skill `review`, giro completo con tutti gli specialisti.

- **Fatti:** lettura della skill e delle sue sezioni; confronto tra piano e codice; lettura del codice cambiato in `front/`; le liste degli specialisti, lette e usate da me (nessuno lanciato come lettore separato); `gstack-review-precision gate --read-only` (4 rilievi confermati: 3 critici in `netlist.py`; quello su `bench.py:380` abbassato solo perché la riga è fuori dal diff); `gstack-gate-diff 312ce890` (7 segnalazioni: 4 `noqa` innocui, 3 negli strumenti dei revisori).
- **Non fatti:** il lettore "cross-cutting", lanciato a parte da chi mantiene il progetto; Codex, non installato; gli script di inizio, fine e registro della skill (`gstack-skill-start`, `gstack-skill-end`, `review-log`, `outside-voice`); le correzioni nel codice (passo 5), perché la consegna era solo di revisione. Nessun commit, push o messaggio fuori.
- La base del confronto è il commit locale `312ce890`: non ho usato la rete.

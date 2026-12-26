> **Diciannovesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `b4d79c16`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass19/reviewer_c/`.

NON PULITO: 0 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO

Lettore C ("cross-cutting"), diciannovesima lettura del giro 12, codice `b4d79c16`. Nessun valore sbagliato rispetto al Verilator di un cliente. I due ALTO vengono tutti e due dall'ultima modifica (`standard.still`, causa 88): una correzione chiusa a metà e un tempo.

| N. | Voto | Cosa | Dove | Nato con l'ultima modifica? |
| --- | --- | --- | --- | --- |
| F1 | **ALTO** | Bit letti oltre la fine a una posizione scritta come numero (o indice di `generate`), e `0 / 0`, quando stanno in un `if`, un `case`, un `for`, un `iff`, un `assert`, o nel collegamento di un modulo: nessun avviso, e `-O0` dà un altro valore (`unwarned`). In un assegnamento l'avviso c'è | `standard.py:488` | è la causa 88 chiusa a metà: guarda solo i nodi `ASSIGN*` |
| F2 | **ALTO** | Tempo e memoria degli avvisi che crescono come il cubo: 256 copie con parametri di un modulo da 5 righe, 269 s di avvisi (prima 3,6 s); nel giudice esce `slow`, più di 3 GB | `netlist.py:335-337`, `carried` (492) | sì |
| F3 | MEDIO | `assert (c);` scritto con una macro, poi `else`: nessun avviso | `standard.py:108` | regola nuova, chiusa a metà |
| F4 | MEDIO | `{<<{a}}` dato a una porta o a una funzione più larga: i bit finiscono a destra invece che a sinistra, nessun avviso | manca in `standard.py` | no |
| F5 | MEDIO | `f(a) ** 0`: Verilator non chiama `f`, che cambia una variabile; nessun avviso su questo | `standard.py`, `dropped` (279-294) | regola nuova, chiusa a metà |
| F6 | BASSO | Avviso falso "bits read past the end ... never changes": basta che una variabile con lo stesso nome, in un altro modulo, sia costante | `netlist.py:375`, `never_moves` | sì |
| F7 | BASSO | `tot.py` e `bad.sh`, con cui CONSEGNA dice di leggere una corsa, non mostrano le righe di `past_end.py` (`WITHOUT A NOTE`) e di `scale.py` (`SLOW`, `STOP`) | `casi/round11/tools/` | no, M1 della lettura 18 chiuso solo per Icarus e `standard_check` |

I circuiti sono in `/tmp/rev_g19_c/findings/`, i comandi in `/tmp/rev_g19_c/tools/` (`go.sh FILE` = `check.py` con `FRONT_PLAIN=all` + Icarus; `models.sh` = lo stesso circuito nei quattro Verilator).

## F1. ALTO: nessun avviso fuori dagli assegnamenti

`findings/e/w1.sv` (cerca una sequenza dentro un numero fisso, una posizione per giro):
```
wire [7:0] pat = 8'hA5;
for (i = 0; i < 8; i++) begin : g
  always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
end
```
`check.py`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 3: output hit: ours 0x80, Verilator 0x0 (150 in all)`. Nessun NOTE.

`findings/e/w2.sv` (lo stesso con un modulo comparatore, `.b(pat[i +: 4])`), valori di `hit` con d=5 e d=1:

| normale | `-O3` | `--public-flat-rw` | `-O0` |
| --- | --- | --- | --- |
| 21, 80 | 21, 80 | 21, 80 | **1, 0** |

Danno `unwarned` anche: `a/pe_if`, `a/pe_case`, `a/pe_pin`, `a/divzero_if`, `a/divzero_pin`, `e/w7`, `l/pe_for`, `l/pe_sens` (`iff`), `l/pe_assert`, `l/pe_task`, `l/zz_if`: 13 circuiti in tutto.

**Prova contraria.** Con la stessa lettura in un `assign` l'avviso c'è (`a/pe_fn`, `c/real4`, `l/zz_tern`). Con la posizione in un filo costante (`o/a9`, `k[i +: 4]` in un `if`) c'è pure. Quindi manca solo la posizione scritta come numero, fuori da un assegnamento. Se il numero arriva da una porta (`d/win_if`, `e/w6`) o da un `localparam` (`e/w5`) i modelli sono d'accordo e l'avviso non serve. La forma non è frequente (Verilator dà SELRANGE), ma è la stessa di F3 della lettura 18, votata ALTO, e la regola del banco è "0 senza avviso".

**Causa.** `still()` cerca solo dentro i nodi `ASSIGN*`. E il posto dell'`if` non c'è più nell'albero di `-O0`: serve quello del processo.
**Correzione provata** (`findings/possible_fix.diff`): cercare dentro `ALWAYS`, `INITIAL`, `ASSIGNW`, `PIN`, `TASK`, `FUNC` e usare il loro posto. Con quella, gli 11 circuiti che ho rifatto passano tutti a "due risposte" con l'avviso. Non ho rifatto i casi noti: va controllato che non nascano avvisi falsi.

## F2. ALTO: tempo come il cubo

`findings/pe16.sv`: matrice 16 x 16 di moltiplicatori-sommatori, ogni cella con i suoi parametri (`#(.ROW(r), .COL(c))`) e una configurazione fissa di 6 bit letta a pezzi di 4:
```
wire [5:0] cfg = 6'h2a;  wire [3:0] sh = cfg[7:4];
```
`tools/t5.py 16` e `tools/t3.py` (solo traduzione e avvisi):

| Circuito | Codice di oggi | Codice prima (`3ee90d10`) |
| --- | --- | --- |
| matrice 8 x 8 | avvisi 5,0 s | non misurato |
| matrice 16 x 16 | **avvisi 269,2 s** (traduzione 2,0) | avvisi 3,6 s |
| 100 moduli in fila | avvisi 5,6 s | non misurato |
| 200 moduli in fila | avvisi 34,8 s | avvisi 1,9 s |

Raddoppiando i moduli il tempo cresce di circa 6 volte.

Cresce anche la memoria (misurata: 2,8 GB dopo 71 s di processore, senza fermarsi). Con il tetto che usa il progetto (`check.once`, 3 GB, `tools/ap.py`) l'esito è `('slow', 'more than 3 GB of memory')` dopo 108 s: il circuito non supera la prova. Con `check.py` a mano, che non ha quel tetto, dopo 5 minuti è uscito `GUASTO: the process of the circuit has died`; penso per la memoria della macchina, divisa con altri, ma non l'ho provato. Con la correzione sotto lo stesso comando dà `0 differenze` in 36 s.

**Prova contraria.** Senza parametri diversi il modulo è uno solo e il tempo resta normale (16 x 16: 9,2 s; 20 x 20: 10,6 s). Se il pezzo oltre la fine viene da un segnale che cambia, normale anche con 800 copie (10,7 s). Serve quindi una lettura oltre la fine di un valore fisso, dentro un modulo con parametri ripetuto molte volte: la forma non è di tutti i giorni, il resto sì. La macchina era divisa con altri lavori e nella misura da 269 s era più carica (Verilator 9,3 s contro 2,2), ma questo spiega un fattore 4 al massimo, non 75; sui 200 moduli in fila il carico era uguale.

**Causa.** `still()` dà una voce per ogni copia, tutte con lo stesso posto; per ognuna si rilegge tutto l'albero e si rifà `carried` per tutte le copie: N x N x N.
**Correzione provata** (stesso file): togliere le voci uguali e tenere un indice posto -> processi. La matrice 16 x 16 passa da 269 a 6,0 s, con lo stesso avviso. `scale.py` non ha una famiglia con una lettura oltre la fine: va aggiunta.

## F3. MEDIO: `assert` dentro una macro

`findings/n/amac.sv`:
```
`define CHECK(c) assert (c);
always @(posedge clk) if (en) `CHECK(ok) else n <= n + 1;
```
Con `en` = 0 per tre fronti lo standard dà `n` = 3 (l'`else` è dell'`if`: `action_block ::= statement_or_null | [statement] else ...`). I quattro Verilator e noi: `n` = 0. Nessun NOTE; scritto senza macro (`f/assert_else`) il NOTE c'è. È lo stesso caso di F5 della lettura 18 (MEDIO). Icarus legge come Verilator.
**Causa.** Il testo passato dal preprocessore si guarda solo se la forma si vede già nel testo grezzo (o c'è un `` `include ``). **Correzione:** entrare anche quando il grezzo ha `assert`, `assume` o `cover` insieme a un `` `define ``.

## F4. MEDIO: bit girati dati a una porta più larga

`findings/n/st_pin.sv`: `s u(.x({<<{a}}), .y(p)); assign q = {<<{a}};` con `a` di 4 bit e `x`, `q` di 8. Con `a` = 1 tutti e quattro i Verilator (e noi, 0 differenze): `p` = 08, `q` = 80. Per lo standard una porta è un assegnamento continuo (23.3.3) e un elenco girato più stretto si allinea a sinistra (11.4.14): devono essere tutti e due 80. Nessun NOTE. Lo stesso per un argomento di funzione (`n/st_arg`: 0 differenze, nessun NOTE; i quattro modelli li ho provati uno per uno solo sulla porta). MEDIO perché la forma è rara. Icarus non legge questa forma, quindi il valore giusto viene solo dal testo dello standard, che cito a memoria.
**Correzione:** in `standard.against`, avviso per `PIN` e `ARG` con dentro `STREAML`/`STREAMR` di larghezza diversa dalla porta.

## F5. MEDIO: `f(a) ** 0`

`findings/a/callsub.sv`: `c = b; q = 8'(f(a) ** 0); n = c;` con `f` che fa `c = c + 1`. Icarus dà `n` = 1 al primo tick (come lo standard: la funzione si chiama), noi e Verilator 0. Nessun NOTE. Con `* 0`, `& 0`, `<< 9` il NOTE c'è (`h/pw0`, `h/sh2`). Anche con un registro (`h/pw1`): lì c'è un NOTE, ma dice che nessuno scrive `n`, che è falso.
**Correzione:** in `dropped`, aggiungere `POW*` con esponente 0.

## F6. BASSO: avviso falso per un nome uguale

`findings/n/fp_name.sv`: `cfg[15:8]` di un `cfg` di 12 bit che cambia sempre; in un altro modulo una porta `cfg` è legata a `4'd3`. Esce "bits read past the end of a vector, at a position that never changes: ... with -O0 ...". Nessuna differenza fra i modelli. L'avviso può scusare una differenza di `-O0` su ciò che dipende da lì; non ho trovato un circuito dove ne nasconde una. **Correzione:** cercare la variabile per modulo, non solo per nome.

## F7. BASSO: i programmi che leggono la corsa

Un registro finto con `WITHOUT A NOTE ...`, `COUNT past the end | ... without a note: 1`, `SLOW ...`, `COUNT scale | ... too slow or stopped: 1`: `tot.py` e `bad.sh` non stampano nessuna delle quattro righe. Non si perde l'errore, perché `corri.sh` fa diventare rossa la parte; si perde il motivo.

## Cosa ho verificato / cosa NON ho verificato

- Verificato: 157 circuiti miei con `check.py` e `FRONT_PLAIN=all`, quasi tutti anche con Icarus; circa 20 misure di tempo. Nessuno "diverso". "Senza avviso": 13, tutti F1.
- Verificato: forme gemelle delle correzioni nuove dove l'avviso c'è o non serve: elenchi `'{...}` in porte, argomenti, `return`, parametri; array riscritti da sé stessi (anche a due dimensioni, con funzioni, con `ref`); `$rose` in `generate`; potenza in `case`, indice e porta; cifre `x` e `z` nei confronti; `repeat` in un `task`.
- Verificato: `other_simulator.py`, `variants.py`, `known.py`, `standard_check.py`, `fuzz.py`, `past_end.py`, `scale.py` e `corri.sh` letti; `variants.py` senza Verilator si rompe con codice 1, non passa in silenzio.
- Verificato: i numeri dei documenti 13.301 casi noti, 229 in `other_known.tsv`, 37 famiglie di `scale.py`.
- NON verificato: corse lunghe, casi noti rifatti, circuiti a caso (girano altrove); i 229 motivi di `other_known.tsv` (ne ho letti 13); la correzione di F1 e F2 sui casi noti; chip interi. I file di ChiBench dal 4.000 in poi non li ho aperti.

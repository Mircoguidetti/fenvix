> **Trentesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `61b55a21`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 201-213).

NON PULITO: 1 CRITICO, 2 ALTO, 1 MEDIO, 1 BASSO, 6 AVVISO

# Trentesima lettura, lettore C: ogni regola in ogni posto

Codice letto: `61b55a21`, con attenzione al diff da `1d814f26`. Tutti i file sono in `/tmp/rev_g30_c`. Le correzioni provate sono in `fixrepo/` (cinque ritocchi piccoli), non nel progetto.

## Tabella dei rilievi

| N. | Voto | Di che tipo | Che cosa | Dove | Nato nel diff nuovo? |
|---|---|---|---|---|---|
| C1 | **CRITICO** | valore sbagliato; l'avviso che esce dice un'altra cosa | Un `initial` che legge una porta con un valore predefinito, collegata a una costante: noi usiamo il predefinito. `start = 9` collegata a 2: noi 9, tutti i modelli di Verilator e Icarus 2 | `netlist.py`, `start()`, righe 758-783 | no (c'era già in `1d814f26`) |
| A1 | **ALTO** | due risposte di Verilator, avviso che manca | La regola nuova sul risultato di una funzione scritto a pezzi (causa 192) tace se su un'altra strada la funzione scrive tutto il risultato in una volta | `cxx.py` 38 (`anywhere`) | sì (regola nuova, incompleta) |
| A2 | **ALTO** | tempo | Una catena di `localparam`, ognuno fatto con quello prima: 12 passi 60 s, 16 passi non finiti in 100 s. Prima 0,2 s | `standard.py` 1053-1120 (`held`, `four`) | sì (causa 197) |
| M1 | MEDIO | avviso che c'è ma non è legato all'uscita | Porta con predefinito collegata a un ingresso del circuito, letta da un latch: il giudice dice "due risposte senza avviso" | `tree.py` 210-232 (`started`) | no |
| B1 | BASSO | avviso falso | Banco di registri impacchettato e protetto: `logic [31:0][31:0] r; if (we && ad[11:2] < 32) r[ad[11:2]] <= d` (causa 196 chiusa a metà) | `execute.py`, `wraps` | no |
| V1 | AVVISO | avviso che manca | `===`, `!==`, `==?`, `inside`, `->`, `<->` in una condizione con una `x`, fuori dal circuito | `standard.py` 939 (`kind`) | sì (regola nuova, incompleta) |
| V2 | AVVISO | avviso che manca | `localparam int L = X ? 8 : 12` in due copie di un modulo, se una ha il valore predefinito | `standard.py` 917 (`live`) | sì (stessa regola) |
| V3 | AVVISO | avviso che manca | Un array con un numero di posti calcolato su pochi bit, in due copie. **Il file di tabella aggiunto in questo diff, con `-copies`, dà 14 `MISSING`** | `standard.py` 588 (`counted`) | sì (causa 197) |
| V4 | AVVISO | avviso che manca | Un parametro che vale `'1` o `'0`, letto fuori dal vettore e messo in un altro parametro | `standard.py`, `four` | sì (stessa regola) |
| V5 | AVVISO | avviso che manca | Un indice fatto di una somma stretta (`q[i + n]`, 3 bit) in un vettore che non comincia da 0 o che va al contrario | `standard.py`, `cuts`/`cut` | no |
| V6 | AVVISO | avviso che manca | Un indice con il segno in un vettore impacchettato che non comincia da 0 (`logic [16:1][3:0] q; q[m] <= d`) | come V5 | no |

## C1 - CRITICO: il predefinito di una porta collegata

`findings/c3.sv`:

```systemverilog
module cnt(input clk, input logic [3:0] start = 4'd9, output logic [3:0] q);
 initial q = start;
 always_ff @(posedge clk) q <= q + 1;
endmodule
module c3(input clk, output [3:0] a);
 cnt u0(.clk, .start(4'd2), .q(a));
endmodule
```

- Comando: `FRONT_PLAIN=all python3 -I check.py findings/c3.sv c3 - clk=2` (l'ho lanciato con `tools/out.py`, che stampa anche l'esito).
- Uscita: `different | DIFFERENZA tick -1: register c3.u0.q: ours 0x9, Verilator 0x2`.
- `tools/models.py findings/c3.sv c3 clk` (normale, `-O0`, `-O3`, `--public-flat-rw`): `a=3` dopo il primo fronte in tutti e quattro, cioè partenza da 2. Icarus: `a at tick 0: Icarus 2, ours 9`.
- **Valore giusto:** 2. Per lo standard il predefinito di una porta conta solo se la porta non è collegata. Il 9 non può uscire in nessun ordine dei processi.
- **L'avviso:** ne esce uno su quella riga, ma dice che "con `-O0`" l'`initial` può partire prima che il filo abbia il valore. È un'altra cosa: con `-O0` Verilator dà 2, e il valore sbagliato è il nostro. Chi legge l'avviso crede che il nostro valore sia quello del Verilator normale. Per questo il voto è CRITICO e non più basso.
- **Il danno può restare per sempre:** in `c14.sv` una tabella riempita da `initial` con `seed = 8'hff` collegata a `8'h10` ha il contenuto sbagliato in tutti i tick (`ours 0xaa, Verilator 0x45`, 450 differenze). Lo stesso in `c7.sv` (una memoria), `c9.sv` (un `if` nell'`initial`), `c1.sv`, `c2.sv`, `c4.sv` (due copie).
- **Senza il predefinito** (`c5.sv`) ci si ferma con un messaggio, come dice il piano: "Un `initial` che legge una porta legata a una costante: è una corsa al tempo zero" è fra le fermate. Con il predefinito la frase non è vera.
- **Causa:** `start()` esegue prima i valori di partenza delle variabili (`INITIALSTATIC`), e lì `start` prende 9. L'`initial` lo legge da quello stato, quindi il controllo di riga 783 ("which is not a register") non lo vede mai.
- **Correzione provata in `fixrepo/`:** finiti gli `INITIALSTATIC`, togliere dallo stato le variabili guidate da un collegamento (`cont_assign`). `c1`, `c3`, `c7`, `c9`, `e1` si fermano con il messaggio che c'è già. Dei 14 casi non buoni del generatore `zc_hier`, 11 si fermano; gli altri 3 sono M1.
- **Stessa radice:** `c12.sv` (`.start(cfg)` con `cfg` un registro che parte da 2). Qui anche Verilator dà 9 e Icarus 2. L'avviso dice "for the standard, and here, it counts only when nothing is connected": la parte "and here" è falsa.

## A1 - ALTO: funzione scritta a pezzi su una strada sola

`findings/p2.sv`:

```systemverilog
module p2(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 function [6:0] f(input [6:0] x, input m); integer k; begin
  if (m) f = x;
  else for (k = 0; k < 7; k = k + 1) f[k] = x[6 - k];
 end endfunction
 always @(posedge clk) begin y <= f(a, m) == b; z <= f(b, m) + 16'd1; end
endmodule
```

- Uscita: `different | DIFFERENZA tick 0: register p2.z: ours 0x1, Verilator 0x81 (6 in all)`, **nessuna NOTE**.
- `tools/models.py` con la memoria sporca: normale e `-O3` `z=24`, `-O0` e `--public-flat-rw` `z=a4`. Con memoria a zero sono tutti uguali.
- **Valore giusto:** il nostro. `f` ha 7 bit, quindi `z` non può superare 128, e 0x81 è 129.
- **Causa:** `anywhere` toglie dal controllo ogni variabile scritta in una volta "da qualcuno". Serviva per non dare un avviso falso quando la scrive un'altra funzione, ma qui la scrive intera la stessa funzione, sull'altra strada.
- **Altri circuiti:** `p13.sv` (due funzioni una dentro l'altra), `fp12`, `fp29`, `fp5017` (funzione in un'interfaccia), `fp5019`: tutti `unwarned`. In 100 circuiti di `zc_fp` sul codice del progetto ce ne sono 5.
- **Correzione provata:** contare come da controllare anche le variabili che la funzione stessa scrive a pezzi. `p2`, `p13` e i quattro `fp` hanno l'avviso. Con questa correzione altri 97 circuiti circa di `zc_fp` (semi da 1800001000 a 1800001096, poi il tempo è finito): nessun "senza avviso". Non ho misurato se porta avvisi falsi sul codice vero.

## A2 - ALTO: tempo che si moltiplica a ogni `localparam`

`findings/t5_12.sv`: dodici passi di un CRC scritti come costanti, più una costante con `?` per un `casez`:

```systemverilog
 localparam logic [2:0] OP_ANY = 3'b1??;
 localparam logic [15:0] C0 = 16'h1234;
 localparam logic [15:0] C1 = C0[0] ? (C0 >> 1) ^ 16'hA001 : C0 >> 1;
 ...  // fino a C12, poi: if (C12[0]) begin : g ... end
```

| Circuito | Codice nuovo | `1d814f26` | Con la correzione |
|---|---|---|---|
| `t5_8` | 0,8 s | - | - |
| `t5_10` | 5,6 s | - | - |
| `t5_12` | 59,9 s | 0,2 s | 0,3 s |
| `t5_16` | non finito in 100 s | - | 0,3 s |
| `t1x_16` (dimezzare un numero 16 volte) | 11,0 s | 0,3 s | 0,3 s |
| `t6_18` (senza cifre `x`: basta un bit letto fuori dal vettore) | 14,8 s | - | 0,3 s |

- Sono i secondi degli avvisi, da `tools/tm.py`. Il tempo cresce di circa 3,3 volte a ogni passo; per 16 passi il conto fa più di un'ora, ma non l'ho aspettata.
- **Causa:** `four` segue ogni parametro con `held` e rifà tutto il conto ogni volta che lo legge. `value` e `worth` tengono quello che hanno già calcolato, `four` no.
- **Quanto è comune:** la catena deve leggere più volte il passo prima, e nel progetto deve esserci una costante con `?`, `x` o `z` (nei decodificatori è normale) o una lettura fuori dal vettore. Con 6-8 passi non si nota.
- **Correzione provata:** tenere i risultati di `four` in `kept`, come fa `worth`. Sono sei righe. Lo stesso va fatto in `digits`, che rifà le strade nello stesso modo (letto, non provato da solo).

## M1 - MEDIO: porta con predefinito, ingresso del circuito e latch

`findings/d5.sv`: `always_latch if (p1) y1 = p0;` con `input p0 = 1'b1, input p1 = 1'b1`, e `.p1(d)` dove `d` è un ingresso del circuito.

- Uscita: `unwarned | DIFFERENZA tick 0: output o0: ours 0x0, Verilator 0x1 (24 in all; NOTE line 1: the default of a port that is connected ...)`.
- Con `FRONT_PLAIN=0` è `same`: la differenza è nel modello del cliente. Il nostro valore è giusto.
- Il testo dell'avviso c'è e spiega la causa, quindi non è un avviso mancante. Però è segnato come "non tocca nessuna variabile" (`None`), e il giudice dà un falso allarme.
- Il commento di `started` dice "nothing that is compared depends on it, because the inputs are set again before every step". È falso: alla prima chiamata il predefinito copre l'ingresso, e un latch se lo tiene.
- **Correzione provata:** dare il nome della variabile anche per gli ingressi. `d5` e `h12` diventano "due risposte". Altri due casi: semi 1800060061 e 1800060148 di `zc_hier`.

## B1 - BASSO: avviso falso

`findings/n1.sv` e `n4.sv` (`logic [0:31][31:0] r`): 0 differenze, con la NOTE "an index with more bits than it needs", anche se l'indice è protetto da `ad[11:2] < 32`. Con un vettore semplice (`n2`) o un array (`n3`) non esce. La causa 196 lo dà per tolto.

## AVVISO (Verilator e noi uguali, lo standard diverso, nessun avviso)

- **V1** `findings/a1.sv`: con `P = 4'b1x00`, `if (P[2] && (Q !== 4'd3))` prende l'`if`; per lo standard prende l'`else`. Icarus dà 2 per `y0`, `y2` (`P ==? 4'b11??`) e `y6`. Nessuna NOTE. Causa: `kind` non conosce questi operatori, quindi la larghezza è "non si sa" e la regola tace. Aggiunti in `fixrepo/`: le righe con `===` e `!==` hanno l'avviso (gli altri operatori non li ho rifatti). Tace anche una lettura fuori dal vettore confrontata con `===` dentro il circuito (`assign y = P[6] === 1'b0 ? 1 : 2` con `P` di 5 bit: noi 1, lo standard 2, righe 4-6 di `tmp/d.txt`). Resta anche `return k ? 5 : 2` in una funzione chiamata con una `x`: noi 2, Icarus 0.
- **V2** `findings/a2.sv`, `a3.sv`: Icarus 8, noi 12. La copia con il valore dato non viene guardata, perché lì Verilator ha già tolto l'espressione e la regola crede che quel ramo non ci sia. Con una copia sola l'avviso c'è.
- **V3** `python3 -I table.py 1 ../casi/tables/r29_c.txt -copies`: `COUNT table | 124 lines {'noted': 21, 'refused': 26, 'right': 59, 'not needed': 4, 'MISSING': 14}` (uscita in `tmp/cop.txt`). A mano: `findings/a5.sv`, Icarus 2 posti, noi 18.
- **V4** `findings/a4b.sv`: `localparam logic [8:1] EN = '1; localparam logic K = EN[0]; if (K)`. Icarus 2 e 0, noi 1 e 2. Con `8'hff` al posto di `'1` l'avviso c'è, ma parla di "a digit x or z", che nel testo non c'è.
- **V5** `findings/b6.sv`: `logic [8:1][3:0] q; q[i + n] = 4'hf` con `i` e `n` di 3 bit. Con `i + n = 9` lo standard scrive in `q[1]` (Icarus `0000000f`), Verilator normale, `-O0` e pubblico non scrivono (`00000000`). Anche in lettura: `wire [0:15] v = d; y = v[i + n]` (`a6.sv`). Righe 3, 4, 6, 7, 8, 11 di `tmp/k.txt`. Se il vettore comincia da 0 e va in giù, va bene.
- **V6** `findings/a7b.sv`: con `m` negativo per lo standard non si scrive niente (Icarus 0), noi e Verilator scriviamo (`20000000000000`). Con `[15:0]` (`a8.sv`) l'avviso c'è.

## Quello che dicono i documenti

- `CONSEGNA.md` 190, "`table.py -copies` ... 0 avvisi mancanti": oggi non è più vero, per V3. La frase parla della lettura prima, ma il file aggiunto dopo non è stato provato in quel modo, o il risultato non è scritto.
- `CONSEGNA.md` 192, "Ora c'è": vero solo se nessuna strada scrive il risultato intero (A1).
- `CONSEGNA.md` 196: manca il caso del vettore impacchettato (B1).
- `CONSEGNA.md` 197: le condizioni a quattro valori e l'array "su pochi bit" sono chiusi a metà (V1-V4).
- `PIANO.md`, sezione 3: la fermata sull'`initial` che legge una porta legata a una costante non avviene se la porta ha un predefinito (C1).
- Controllati e veri: le 63 famiglie di `scale.py`, i 165 generatori, le righe dei cinque file principali.

## Cosa ho verificato / cosa NON ho verificato

### Verificato

- **Circuiti a caso con il giudice**, `FRONT_PLAIN=all`, da generatori nuovi miei (sono in `repo/.../casi/round12/generators/`):

| Generatore | Che cosa | Circuiti | Esito |
|---|---|---|---|
| `zc_fp` | funzioni e task scritti a pezzi, in modulo, package, interfaccia, classe, `generate`, `$unit` | 100 | 5 senza avviso (A1) |
| `zc_fp` con la correzione | lo stesso | circa 97 | 0 senza avviso, 1 `different` con gli avvisi giusti (non approfondito) |
| `zc_hier` | porte con predefinito, uno o due moduli, più copie | 160 | 7 diversi e 7 senza avviso (C1, M1) |
| `zc_sel` | pezzi fuori dal vettore accanto a cose ferme | 150 | 0 |
| `zc_x` | gli stessi, confrontati con un bit allargato | 232 | 0 |
| `zc_const` | condizioni costanti, da ogni posto | 150 | 0 |
| `zc_two` | righe intere di un array | 80 | 0 |

- **Condizioni costanti contro Icarus** (`tools/xt.py`): 14 giri da 300 righe (6 sul codice del progetto, 8 con la correzione di V1). Le 32 righe `MISSING` le ho lette: vengono da V1 e V2, oppure è Icarus a sbagliare (soprattutto le espressioni di un `case` portate a 32 bit).
- **Scritture a un indice protetto o no, contro un modello che decodifica tutto l'indice** (`tools/ig.py`): circa 1.700 righe; i `MISSING` sono tutti V5 e V6.
- **Tabelle scritte a mano:** circa 230 righe in `tmp/*.txt`. **Circuiti scritti a mano:** circa 90, in `findings/`.
- **Tempi:** 12 famiglie nuove (`tools/fam.py`) a 100, 200 e 400 pezzi: nessuna oltre 25 s. Più le catene di A2.

### NON verificato

- Se C1 o A2 capitano in codice vero: non li ho cercati nelle raccolte. Le porte con un predefinito esistono solo in SystemVerilog e sono poco usate; con un `initial` che le legge, ancora meno.
- Le correzioni di `fixrepo/`: provate solo su questi circuiti, non sui casi noti né sulle tabelle. Quella di C1 può fermare circuiti che oggi passano.
- `t5_16` fino alla fine: fermato a 100 s.
- `y5` di `findings/w1.sv` e il seme 1800001063 (con la correzione) danno `different` con gli avvisi giusti: credo un falso allarme del giudice, ma non l'ho dimostrato.
- Le eccezioni nuove del giudice (causa 198): le ho lette, non ho costruito un valore sbagliato che riescano a coprire.
- Clock diversi, latch in fila e interfacce con `modport`: poco. Le classi solo in `zc_fp`.
- La lista nota, `scale.py` e le corse lunghe: non rifatte, come chiesto.

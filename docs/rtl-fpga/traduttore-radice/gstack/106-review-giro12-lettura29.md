> **Ventinovesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `1d814f26`. I rilievi sono corretti dopo questa lettura, tranne quelli scritti in `CONSEGNA.md`, causa 199 (cause 191-200).

NON PULITO: CRITICO 1, ALTO 0, MEDIO 1, BASSO 0, AVVISO 2

Lettore A, ventinovesima lettura del giro 12. Codice `1d814f26`, base `5c68040d`. Skill `review` di gstack seguita sezione per sezione, con l'unica lista di specialista che c'è (`specialists/cross-cutting.md`) fatta da me.
Il difetto critico è nato con l'ultima correzione (causa 186, i limiti letti dalle condizioni). Sul codice di prima (`5c68040d`) gli stessi circuiti sono giusti, o hanno l'avviso, o si fermano.

## Tabella

| n | voto | cosa | dove |
|---|---|---|---|
| 1 | CRITICO | valore sbagliato in silenzio: se una condizione confronta un gruppo con lo stesso pezzo in cima e più in basso (`{x, y, x} >= 4`), il traduttore crede `x >= 4`, che non è vero. Una scrittura sparisce. La stessa causa toglie l'avviso della lettura oltre la fine | `graph.py`, `facts` / `learn`, riga 436 |
| 2 | MEDIO | tempo che cresce con il quadrato: una catena di `else if (s == k && i < n)`; 800 rami in 37 s, prima 6 s | `graph.py`, `within` e `facts` |
| 3 | AVVISO | avviso perso: un pezzo di parametro che esce dal vettore, dentro una condizione di `generate if` o di `?:`. `matters` prova solo tutti 0 e tutti 1 | `standard.py`, `matters` e `look` in `partly` |
| 4 | AVVISO | la regola nuova sulla cifra `x` in un `generate if` vale solo per parametri di un bit (`1'bx`), non per `2'bxx` | `standard.py`, `DIGIT` |

## 1. CRITICO: un limite falso da `{x, y, x}`

`findings/c10.sv`:

```
module c10(input clk, input [2:0] x, input [7:0] y, input d, input [3:0] e, output reg [7:0] w);
  always @(posedge clk) begin
    if ({x, y, x} >= 14'd4) w[x] <= d;
  end
  always @(posedge clk) if ({x, y, x} < 14'd4) w[3:0] <= e;
endmodule
```

Comando: `FRONT_PLAIN=all python3 -I check.py findings/c10.sv c10 - clk=2`

Uscita: `DIFFERENZA tick 2: register c10.w: ours 0x10, Verilator 0x11 (34 in all)`. Nessun avviso.

Perché il valore giusto è quello di Verilator:
- Con `x = 0` e `y = 1` la condizione è vera, e `w[0] <= d` si deve fare. Il traduttore crede che `x` sia almeno 4, quindi che i bit da 0 a 3 siano solo dell'altro processo, e la scrittura si perde.
- Le due condizioni sono una il contrario dell'altra: in ogni istante scrive un processo solo, quindi non c'è nessuna corsa e lo standard dà un valore solo.
- Tutti i modelli di Verilator sono diversi da noi. Anche Icarus: `other_simulator.py` dice `DIFF ... w at tick 10: Icarus 1, ours 0`.
- Il codice di prima dà `0 differenze`, con l'avviso sull'ordine dei processi.
- Controllo: con `{x, y}` al posto di `{x, y, x}` (`c11.sv`) tutto torna, con l'avviso.

Altri circuiti con la stessa causa:

| circuito | uscita di adesso | con il codice di prima |
|---|---|---|
| `c7.sv`, `c8.sv` (due processi con clock) | DIFFERENZA senza avviso | `c7`: uguale, con l'avviso sull'ordine (`c8` non provato) |
| `c6.sv` (due `always @*`) | DIFFERENZA senza avviso | fermato: "driven by 2 processes" |
| `c1.sv`, `c2.sv` (`if ({x,y,x} > 6) q <= v[8'(x - 7) +: 2]`, 250 bit) | DUE RISPOSTE SENZA AVVISO (nostro 0x1, Verilator 0x3) | `c2`: due risposte con l'avviso (`c1` non provato) |

`c1` e `c2` da soli sarebbero un ALTO. La causa è una, quindi li conto con il critico.

Limite onesto: è una forma rara. Se il gruppo passa da un filo (`wire key = {a, t, a}`, `c12.sv`) non succede.

Causa: `learn` scende nei pezzi del gruppo dal basso e riconosce quello in cima con `x == args[0]`. È un confronto fra valori: se lo stesso pezzo sta anche più in basso, quello in basso passa per quello in cima e prende il limite di tutto il numero.

Correzione provata (`findings/fix_graph.diff`): guardare la posizione, non il valore.

```
for at_, x in enumerate(reversed(args)): ...
    elif at_ == len(args) - 1: todo.append((x, a, b))
```

Con questa `c2`, `c7` e `c10` riprendono l'avviso e `c6` si ferma. `test_graph.py` dà 0 sbagliati.

La prova a caso di `within` contro tutti i valori (`tools/within2.py`: foglie di 2 bit, prova completa spenta con `TRIED = 0`) trova l'errore da sola, al 187° seme. Con la correzione 72.000 grafi, fatti con lo stesso programma, danno 0 errori. Conviene metterla fra le prove del progetto, con gruppi che ripetono un pezzo.

## 2. MEDIO: tempo che cresce con il quadrato

Circuito `findings/time/g800.sv`: un solo processo, `if (s == 0 && i < 1) begin y <= w[i + 0 +: 16]; v[i] <= a[0]; end else if (s == 3 && i < 2) ...`, con `i` di 8 bit.
Comando: `python3 -I tools/tm.py findings/time/g200.sv ...` (secondi di processore, traduzione + avvisi, senza Verilator).

| rami | ora | codice di prima |
|---|---|---|
| 200 | 1,8 + 1,1 | 0,5 + 0,4 |
| 400 | 6,5 + 3,5 | 1,1 + 0,8 |
| 800 | 24,6 + 12,8 | 3,2 + 2,7 |

- Con la sola scrittura (`h400`, `h800`): 3,1 + 2,0 e 11,7 + 6,1; prima 0,8 + 0,6 e 2,4 + 1,3.
- Per la regola di `scale.py` sarebbe `SLOW` (l'ultimo raddoppio costa 3,8 volte e passa i 5 s). La famiglia "a guard in each branch" non lo vede perché arriva a 200 rami e usa un indice di 5 bit.
- Non è ALTO: 800 rami in una sola catena sono pochi casi, sono decine di secondi e non minuti, e con 1.600 rami è Verilator stesso a rifiutare il file. Con `case (s)` e un `if` dentro 800 voci costano 1,8 + 1,4 s.

Causa, dal profilo di `g400`: `within` prende 45 secondi su 62 (tempi gonfiati dal profilatore). A ogni ramo rilegge tutte le condizioni dei rami prima (`support` 972.000 volte, `facts` 962.000).
Correzione possibile, non provata: tenere `facts` e l'elenco delle parti della strada di prima e aggiungere solo la condizione nuova.

## 3. AVVISO: `matters` prova solo due valori

`findings/m2/u4.sv`:

```
localparam [7:0] P = 8'h35;
for (genvar g=0; g<8; g++) begin if (P[g+1 -: 3] == 3'd2) assign o[g]=a[g]; else assign o[g]=~a[g]; end
```

- `check.py`: `0 differenze`, nessun avviso. Icarus: `o at tick 0: Icarus fb, ours fa`.
- Con `g = 0` si legge `P[1:-1]`, cioè `01x`. Per lo standard `01x == 010` è `x`, che in un `generate if` vale falso: `o[0] = ~a[0]`. Per Verilator e per noi è vero.
- `matters` mette al posto del pezzo prima tutti 0 e poi tutti 1. Se la condizione dà lo stesso risultato le due volte, dice che il pezzo non conta e l'avviso non esce. Ma `== 2` è falso con 0 e con 7.
- Lo stesso con `P[g+:2] <= 2'd3` (`u7`), sempre vero per i numeri ma `x` per lo standard.
- Con `P[9:4] == 6'd3` (`m1.sv`, `m2.sv`) **prima l'avviso c'era e ora non c'è più**: è nato con l'ultima correzione. `u3`, `u4`, `u7`, `m4` e `m7` non l'avevano neanche prima.
- In `findings/w/` (44 forme in 3 posti) 61 circuiti su 132 sono diversi da Icarus senza avviso. Nei posti `if` e `localparam` la causa è questa; nei `?:` fra due numeri Icarus unisce i due valori bit per bit, e lì è solo un indizio.

Correzione: usare `matters` solo quando il risultato è già deciso da altro (`g < 8 && P[g]` con `g < 8` falso), cioè mettere al posto del pezzo un valore "non si sa" e chiedere se il risultato resta noto. Due valori non bastano, e "uguale per tutti i numeri" non vuol dire uguale con `x`.

## 4. AVVISO: cifre `x` in un parametro di più bit

`findings/m3/v55.sv`: `localparam [1:0] X = 2'bxx; if (X) assign o=a; else assign o=~a;`

- `check.py`: `0 differenze`, nessun avviso. Icarus `ff`, noi `0`. Per lo standard la condizione è `x`, quindi falsa.
- Lo stesso con `!X`, `X && 1`, `X || 0`, `~X`, `^X` (`v56`, `v60`, `v61`, `v63`, `v64`) e con `^X` quando `X = 2'bx1` (`v23`).
- Con `X = 1'bx` l'avviso c'è (causa 189): la regola è giusta ma guarda solo i numeri di un bit (`DIGIT`).
- Il codice di prima non aveva l'avviso neanche lui (provati `v23` e `v55`): è la causa 189 chiusa a metà.
- Non conto `if (2'bx1)` e `if (4'b1x01)`: lì lo standard si può leggere in due modi.

Correzione: accettare in `DIGIT` un numero di qualunque larghezza con almeno una cifra `x` o `z`.

## Osservazione, non contata

`never_moves` (`netlist.py`) ora guarda che cosa riceve l'ingresso di una funzione. Se l'argomento è un'espressione che non cambia mai ma nomina una variabile che cambia (`f(a, en ? b : 8'd0)` con `en` sempre 0), l'avviso sulla divisione per uno 0 che non cambia mai è sparito (`findings/f/f1`, `f3`, `f4`, `h1`-`h5`, `h7`, `h8`; prima c'era). Con lo stesso 0 scritto come filo l'avviso resta.
Ho cercato un circuito in cui Verilator dia davvero due risposte senza avviso: circa 460 funzioni a caso e più di 250 a mano, nessuno. Quindi non è un rilievo.

## Cosa ho verificato / cosa NON ho verificato

Circuiti giudicati: circa 2.900, fra scritti a mano e a caso. Dove c'è un numero preciso è contato; dove c'è "circa" il lancio è stato fermato dal tempo.

Verificato:
- **Limiti letti dalle condizioni:** 72.000 grafi a caso contro tutti i valori, dopo la correzione: 0 errori. Circa 440 circuiti con una lettura protetta e circa 35 con più letture: nessun valore diverso senza avviso. `kc_a` e `i_guard` 25 ciascuno, `i_guard` con Icarus 61 semi: niente.
- **Righe di array scritte insieme:** 30 circuiti a mano (`<=`, `=`, latch, `initial`, cicli, versi diversi, tre dimensioni, righe che fanno partire processi). Tutti uguali, uno fermato (`r4`, forma scritta nella sezione 3 del piano).
- **Avviso sui latch:** circa 370 circuiti a caso con il latch e il suo abilitatore in un vettore, 80 con abilitatori di più bit. Dove le risposte sono due, l'avviso c'è.
- **Avvisi per copia e per `genvar`:** 300 circuiti con espressioni costanti dentro un `for` di `generate`, contro Icarus. Le differenze sono la causa 3, oppure sbagli di Icarus rifatti a mano (`g2_68`, `g3_22`, `g3_86`, `g4_91`). 360 circuiti con due copie e misure diverse: nessun avviso mancante.
- **Potenze:** `n_pow` 24 semi, niente.
- **Tempo:** le forme del punto 2, i `case`, le condizioni con `||`, `for` di `generate` annidati fino a 4.096 giri, fino a 64 copie con parametri diversi.
- **Documenti:** 61 famiglie in `scale.py` e il numero di righe dei file del traduttore corrispondono. L'elenco dei casi noti non è stato allentato: è cambiata una sola riga, da "stop" a un altro esito.

NON verificato:
- la corsa intera dei casi noti e le prove lunghe del progetto (girano altrove, come chiesto);
- il giudice (`bench.py`, `check.py`): usato, non attaccato;
- `standard_check.py`, `table.py`, `past_end.py` e `variants.py` non rilanciati;
- la correzione del punto 1 è provata sui circuiti qui sopra, non su tutti i casi noti; quelle dei punti 2, 3 e 4 non le ho scritte.

## Pre-Landing Review (skill gstack)

`Pre-Landing Review: 4 issues (1 critical, 3 informational)`
- [CRITICAL] (10/10) `front/graph.py:436`: il pezzo in cima di un gruppo è riconosciuto dal valore e non dal posto
- [INFORMATIONAL] (9/10) `front/graph.py`, `within`: tempo con il quadrato dei rami
- [INFORMATIONAL] (9/10) `front/standard.py`, `matters`: due valori non bastano
- [INFORMATIONAL] (9/10) `front/standard.py`, `DIGIT`: solo un bit

Gate edits: none: nel diff non ho trovato prove tolte o allentate, guardando gli elenchi dei casi e `n_pow.py`.
Scelte fatte da me: sola lettura, nessuna correzione al codice del progetto. Non ho lanciato i programmi di registro della skill (`gstack-skill-start`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`), perché scrivono fuori dalla mia cartella: il controllo delle prove allentate l'ho fatto a mano. Il danno che un ritorno indietro non toglie: nessuno, quindi la skill non chiede un secondo modello.

# Rilettura esterna: un file incluso due volte con macro diverse si ferma (commit `28fd5c43`)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letti il commit, `list_binds.py` (tutto tranne la parte finale di `run` che confronta la copia e la rilegge con il guscio), `prova_binds.py`, `RISULTATI.md` intero e il paragrafo sui `bind` di `PIANO.md`. Scritti 28 banchi miei in `/tmp/rev-ext-c20`, girati con il guscio vero `/tmp/w/f6/chip/guscio_chip.sv`; dieci confrontati con il programma di prima (`90be074d`).
- **Verificato:** i numeri di `RISULTATI.md` (righe 1, 2, 4, 7, modello UVM, limiti 5 e 6) contro `/tmp/w/f6.log`, `/tmp/w/f6/*.log` e `/tmp/w/pbf.log`. Rifatto da me uno dei guasti di `prova_faults.py`.
- **NON verificato:** le simulazioni di `prova_binds.py` (letto solo `pbf.log`), le righe 5, 8 e `@FIN@` (numeri che devono arrivare), gli altri guasti (letto solo il log), le frasi dei limiti che non hanno un numero nei log.
- Non ho aperto gli altri file di questa cartella. Il testo di `gstack/36` l'ho visto perché è dentro il commit, e il conteggio dei giri l'ho confrontato solo con `PIANO.md`.

## Rilievi

### 1. MEDIO — Una macro su più righe con due `bind` buoni ferma tutto l'elenco
`list_binds.py`, riga 421, la condizione nuova. Verilator dà lo stesso posto (`loc`) anche a due istanze di **una macro su più righe**, se i nomi hanno la stessa colonna e la stessa lunghezza. Non serve nessun file incluso due volte. È un modo normale di scrivere i `bind` con una macro.

Prova, `/tmp/rev-ext-c20/m1.sv` (tutti i `bind` leggono solo porte):
```
`define MULTI(N) \
 bind chip few #(.W(8)) \
   N``_c(.clk(clk), .x(q)); \
 bind chip few #(.W(9)) \
   N``_d(.clk(clk), .x(y));
`MULTI(p)
```
```
list_binds.py: line 10: the bind of p_d comes from a macro (...), take it away by hand. (...)
exit 1
```
I posti nell'albero di `multi.sv`, che ha la stessa macro: `('f,10:4,10:7', ['p_d', 'p_c'])`. Succede anche con una macro di un solo `bind` usata due volte sulla stessa riga (`twoline.sv`) o dentro un'altra macro (`nestml.sv`, `nestml2.sv`).

Prima del commit questi banchi non si fermavano, ma l'elenco era sbagliato: `multi.sv` scriveva `p_d` e `s_d` e taceva `p_c`, `r_c`, `r_d`. Quindi la condizione serve, e il difetto di prima era più comune di quanto scritto in `gstack/36`. Oggi non si perde niente, ma l'elenco intero si ferma per dei `bind` buoni, e il messaggio dice di toglierli a mano. `PIANO.md` parla solo del file incluso due volte; il limite 9 di `RISULTATI.md` solo dei `bind` da togliere.

Rimedio possibile: fare una riga per ogni nome diverso del gruppo, e per ognuno chiamare `after_macros` e `constants_read`. Fermarsi solo se uno dei testi non è chiaro.

### 2. MEDIO — "73 guasti, tutti visti" è falso secondo il log
`RISULTATI.md`, riga 6 della tabella. Durante la mia lettura la corsa dei guasti è finita, e `/tmp/w/f6/faults3.log` dice:
```
NOT SEEN: a macro in a bind that stays stops the list: exit 1, "WRONG" not in the output
NOT SEEN: two instances in a bind with a macro taken for one: exit 0, "WRONG" not in the output
32 of 34 as expected (73 faults in the list)
```
- Il primo è solo una parola attesa sbagliata: la prova si ferma con `BindError` (`faults3/68.txt`), non con `WRONG`. Il guasto fa fallire la prova.
- Il secondo **non è visto davvero**. L'ho rifatto in `/tmp/rev-ext-c20/mut` togliendo `any(has(n, x) for n in others)`: `prova_binds.py --quick` dà `0 wrong`. Il caso `two` si ferma lo stesso, con lo stesso messaggio, perché `constants_read` vede `n` come nome sconosciuto.

La frase è stata scritta prima della fine della corsa. Voto MEDIO e non ALTO: lo strumento non sbaglia, perché c'è una seconda difesa; però una prova di chiusura è dichiarata passata e non lo è. Va corretta la prova o il guasto, non solo il numero. Il guasto nuovo di questo commit ("two binds of a file included twice taken for one") invece è visto.

### 3. BASSO — Un array di istanze con indice negativo e una macro ora si ferma
Stessa riga 421. `/tmp/rev-ext-c20/bindarrneg.sv`: `` bind chip few #(.W(`W)) m[-1:1](.clk(clk), .x(q)); ``. Con il commit: `the bind of m comes from a macro`, uscita 1. Prima: `KEPT`, uscita 0. Nell'albero i nomi del gruppo sono `m`, `m` e `m__BRA__-1__KET__`: in `Bench.__init__` il pezzo `__BRA__..__KET__` si toglie prima di tradurre `__02D` in `-`, quindi con il meno non si toglie. Forma rara, si ferma con un messaggio. Rimedio: tradurre prima e togliere dopo.

## Cosa ho provato e regge
- **La condizione è giusta per lo scopo:** nomi diversi allo stesso posto si fermano sempre (`same`, `viamac`, `twosizes`). Con nomi di lunghezza diversa i posti sono diversi, ed escono tutte e due le righe giuste (`len`, `diffmod`). Se una delle due legge una costante del chip si ferma (`lenbad`, `lenbad2`). Stesso nome su `chip` e su `sub` si ferma (`target`, `target2`).
- **`bind` persi o tenuti a torto senza messaggio:** nessuno trovato.
- **Banchi normali che restano `KEPT`:** due istanze del chip (`insts`), array di chip (`chiparr`), array di `bind` (`bindarr`), nomi con `\` e con `__` (`esc`, `escus`), macro su una riga usata più volte, anche sulla stessa riga (`macro2`). Con più misure del chip (`sizes`, `gen`, `escarr`) il `bind` è `KEPT`; il `DOES NOT BUILD` viene dal guscio, fatto per una misura sola.
- **Già di prima, non contato:** un array a due dimensioni `m[1:0][2:0]` ferma lo strumento anche senza macro (`plain2d`), con un messaggio.
- **`RISULTATI.md`:** a parte la riga 6, i numeri che ho confrontato con i log sono giusti.

## Conteggio
0 CRITICI, 0 ALTI, 2 MEDI, 1 BASSO.

**PULITO**

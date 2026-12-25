# Rilettura esterna: un `bind` con una macro dentro resta se legge solo porte (commit `90be074d`)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letto `list_binds.py` per intero, il diff di `prova_binds.py` e `prova_faults.py`, le frasi nuove di `PIANO.md` e `RISULTATI.md`. Scritti 36 banchi miei in `/tmp/rev-ext-c19` (5 non provano niente perché Verilator non li legge: elenco sotto) e girati con il guscio vero `/tmp/w/f6/chip/guscio_chip.sv`. Cinque (`c1`, `c7`, `b4`, `d1`, `d7`) rifatti anche con il programma di prima (`HEAD~1`).
- **Verificato:** `prova_binds.py` rifatta fino alle simulazioni: nelle ultime 16 righe di controllo, le sole che ho guardato, nessun `WRONG`. Lì si è fermata perché nella mia shell `verilator` non era nel PATH: è un errore mio di ambiente, non un rilievo.
- **NON verificato:** le simulazioni di `prova_binds.py` (stesse righe su chip e guscio), i 72 guasti di `prova_faults.py` (non lanciati, macchina occupata), un banco UVM mio con macro nei `bind`, i file trovati con `-y` che ridefiniscono una macro, le macro definite nei file del chip, due istanze del chip con `bind` su una sola (il mio banco `e2` non è letto da Verilator).
- Non ho letto gli altri file di questa cartella.

## Rilievi

### 1. BASSO — Lo stesso file incluso due volte: un'istanza che resta non è nell'elenco
`list_binds.py`, `run`, righe `m, cell = bench.binds[loc][0]` e `why = bench.constants_read(m, cell, text, names)`. I `bind` sono raggruppati per posto nel file (`loc`). Un file con `` bind chip `MM #(.W(`PP)) `NN(.clk(clk), .x(q)); `` incluso due volte con macro diverse dà due istanze diverse con lo stesso `loc`, se il testo è lungo uguale. Lo strumento guarda e scrive solo la prima del gruppo.

Prova 1, `/tmp/rev-ext-c19/c1.sv` (istanze `m1` con `W`=3 e `m2` con `W`=4):
```
KEPT inc.svh:1 bind chip few m2
    assert property in_few c1.sv:2
exit 0
```
`m1` non è nominata da nessuna parte e non c'è un messaggio. Resta però nel banco, e funziona.

Prova 2, `/tmp/rev-ext-c19/c7.sv` (`m1` con `W`=`TOP`, costante del chip; `m2` con `W`=255):
```
KEPT inc.svh:1 bind chip few m2
    assert property in_few c7.sv:2
DOES NOT BUILD with the wrapper: %Error: inc.svh:1:20: Found definition of 'TOP' as a GENBLOCK but expected a variable
exit 1
```
La costante di `m1` non è vista da `constants_read`; la vede solo la rilettura con il guscio. Con i moduli diversi (`a5.sv`) le asserzioni di tutti e due escono, ma sotto un nome solo.

Prima di questo commit tutti e due i banchi si fermavano con il messaggio "comes from a macro". Voto BASSO: forma rara, nessuna asserzione persa nel banco, e il caso sbagliato dà un messaggio e uscita 1. Rimedio possibile: per i `bind` con macro guardare tutte le istanze del gruppo, o fermarsi se in un gruppo ci sono nomi diversi.

### 2. BASSO — `$bits(u.r)` passato a una macro è scritto `KEPT`
`list_binds.py`, `constants_read` (insieme `known`, che contiene `self.outside`) e `Bench.__init__` (`self.outside`). `self.outside` prende ogni parola fuori dai moduli, quindi anche gli argomenti di una macro usata lì. L'istanza interna `u` diventa così un nome "conosciuto", e `u` non è in `inner` perché le istanze non ci entrano.

Prova, `/tmp/rev-ext-c19/b4.sv`: `` `define B(N,P) bind chip few #(.W(P)) N(.clk(clk), .x(q)); `` e poi `` `B(m1, $bits(u.r)) ``:
```
KEPT b4.sv:5 bind chip few m1
    assert property in_few b4.sv:2
DOES NOT BUILD with the wrapper: %Error: b4.sv:5:28: Found definition of 'u.r' as a GENBLOCK but expected a variable/method
exit 1
```
Lo stesso `bind` senza macro (`d3.sv`) è `REMOVED` con il motivo giusto ed esce 0. Prima del commit `b4.sv` si fermava con il messaggio. Voto BASSO: la parola `KEPT` è sbagliata, ma la riga dopo lo dice e l'uscita è 1. `PIANO.md` promette invece che un `bind` così "ferma con un messaggio".

## Cosa ho provato e regge
- **Registro, costante, tipo, `enum`:** `TOP` dentro una macro (`a2`, `a4`), `$bits(st_t)` (`b3`), `8'(st)` in un `` `ifdef `` (`d5`), `RUN` con nome con `\` (`e6`): si ferma sempre con un messaggio.
- **Due istanze nella stessa istruzione**, una sola buona, anche con array o con un commento all'inizio della riga (`b6`, `d6`): si ferma.
- **Stesso nome `m1` sulla stessa riga**, su `chip` e su `sub` (`e1`): si ferma.
- **`bind` che legge dentro un altro tolto**, con macro (`e3`): si ferma.
- **Banchi normali, tutti `KEPT` e uscita 0:** macro su più righe usata due e tre volte (`d1`, `d2`), due `bind` nella stessa macro (`a3`), `` `ifdef `` nel mezzo delle porte (`b1`), `.*` con `.x(q)` (`e7`), nome dell'istanza da una macro, nome con `\`, array (`b5`), istanza con lo stesso nome del modulo (`d4`). Quando accanto c'è un `bind` da togliere (`b1`, `d1`), la copia è giusta e si costruisce.
- **Fermate nuove:** nessuna trovata. I cinque banchi rifatti con il programma di prima si fermavano già tutti; adesso si ferma solo `d7`, che ha un `bind` da togliere su una riga con una lettera accentata prima.
- **Fermata di troppo già di prima, non è un rilievo:** `.*` tutto dentro una macro con un modulo che ha una porta di nome `TOP` (`e8`) si ferma, ed è giusto.
- Non letti da Verilator, quindi non provano niente: `b2`, `b7`, `e2`, `e4`, `e5`.

## Conteggio
0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI.

**PULITO**

# Revisore esterno sul piano del guscio (RA), versione 1

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** `PIANO.md`, il foglio `CONTROLLO-25-12-sera.md` §1, il contratto `FNX-IR-v2.md`, `abbassa.py`, `interprete2.py`, `calendario.py`, `banco2.py`, la parte sui reset di `converti2.py`, il guscio di prova di N5 e le 25 forme, le parti di `genera.py`, `deposit_check.py` e `guscio_comune.cpp` che fanno passo, uscite e accesso per nome.
- **Fatto girare (Verilator 5.054, Python):**
  - un chip vero in Verilator contro il motore (`converti2.py`, poi `Interprete2` e la forma di `abbassa.py`: danno lo stesso valore fra loro);
  - una copia in Python delle regole del piano (copia di `q`, fermate, scrittura di V) contro un chip a eventi, su `due.v`, `tre.v` e un chip piccolo `fifo1`: 3.000 corse a caso per chip, uscite confrontate dopo ogni cambio di ingresso, reset e orologio;
  - una prova piccola in Verilator della lettura per nome al fronte del reset.
- **Risultato buono:** senza accessi per nome, e senza ingressi cambiati con `=` proprio sul fronte, 9.000 corse e **0 valori diversi**. Regge anche la differenza dal contratto: un reset attivo alto che sale prima del primo passo.
- **NON verificato:** il guscio vero, che non esiste ancora; il banco UVM del sommatore; il Rocket piccolo; il compilatore; le porte di orologio con abilitazione (`EICG_wrapper`); la rilettura veloce e `-D`, solo letti. La copia in Python suppone un banco che rispetta il calendario degli orologi: il controllo dei fronti è solo letto.

## Esito: NON pulito. 1 CRITICO, 1 ALTO, 3 MEDI, 0 BASSI

### 1. CRITICO: un orologio solo, reset messo con `=` sul fronte: valore sbagliato senza messaggio
Il piano dice: con un orologio solo gli ingressi cambiati con `=` sul fronte restano ammessi, perché "chip e guscio leggono nello stesso punto e danno lo stesso valore". Per un reset asincrono **che si attiva** non è vero.

Chip di prova (`chip1`):
```
always @(posedge clk or posedge rst)   if (rst)    rq <= 7; else rq <= rq + d;
always @(posedge clk or negedge rst_n) if (!rst_n) rp <= 0; else rp <= rp + d;
always @(posedge clk) rs <= rs ^ rq ^ {rp[3:0], rp[7:4]};
```
Banco, forma molto comune: `repeat(3) @(posedge clk); rst = 1;`, con `d = 3`. Terzo fronte, 25 ns:

| Reset attivato | `s` nel chip (Verilator) | `s` nel motore |
| --- | --- | --- |
| `rst = 1` | 55 | **54** |
| `rst_n = 0` | 55 | **35** |

La differenza resta anche nei cicli dopo. **Perché:** al fronte `rs` legge nel chip il vecchio `rq` (6), perché `rq <= 7` arriva dopo. Il motore vede il reset già a 1 e legge `mux(E, V, q)` = 7. La copia di `q` non aiuta: l'errore è nel registro `rs`, dentro il motore.

Con `<=` al posto di `=` i registri tornano uguali. Anche **togliere** il reset con `=` va bene. Con due o più orologi il piano si ferma già. Le 25 forme della prova 3 non lo trovano: hanno tutte due orologi.

Nello stesso caso la regola dell'impulso, scritta alla lettera, dà un falso allarme: il passo ha già campionato `rst = 1`, poi il blocco del reset vede "torna al valore dell'ultimo campione". In una prova piccola si è fermata a 25 ns con tutti e due gli ordini dei blocchi.

**Correzione minima:** con un orologio solo, fermarsi quando un reset asincrono si attiva nell'istante del fronte prima del campione. In alternativa si fa il passo con il valore vecchio del reset e poi si mette V nella copia e nel motore: vale solo se nessun'altra logica legge quella porta. Aggiungere la forma alle prove 3 e 4, con attivo alto e attivo basso.

### 2. ALTO: una scrittura per nome fra il reset e il passo dopo rovina le uscite di un altro registro
Il piano scrive V nel motore solo "per i registri con un nome" e dice che la copia cambia al fronte del reset e dopo il passo. Non dice che cosa succede alla copia quando il banco **scrive** un registro. I due modi possibili sono sbagliati:
- **si riusa il codice di oggi:** `fnxg_TOP_refresh()` in `genera.py` rilegge dal motore **tutte** le uscite e le copie dopo ogni scrittura. Un registro con reset asincrono senza nome (limite 7 di `uvm-registers/RISULTATI.md`: per esempio in un array di istanze) nel motore ha ancora il valore vecchio, che torna sull'uscita;
- **la copia non si tocca**, come dice il testo: l'uscita non mostra la scrittura fino al passo dopo.

Controesempi della prova in Python:

| Caso | Che cosa succede | Chip | Guscio |
| --- | --- | --- | --- |
| `fifo1`, `e` senza nome (V = 1) | tick 56, `rst_n` scende, il banco scrive 59 nel registro `b` | `empty` = 1 | `empty` = **0** |
| `due.v`, `d` senza nome (V = 3) | tick 38, `rst_n` scende, il banco scrive 9 in `c` | `yc` = 10 | `yc` = **218** |
| `fifo1`, copia non toccata | dopo il tick 16 il banco scrive 0 in `e` | `empty` = 0 | `empty` = **1** |

Corse diverse su 3.000: primo modo 638 (`due`), 540 (`tre`), 479 (`fifo1`). Con tutti i registri con un nome e la rilettura di tutte le copie: 0.

**Correzione minima:** al fronte del reset scrivere V nel motore per **tutti** i registri di quel reset, anche senza nome. Dopo una scrittura rileggere tutte le copie. Attenzione anche a `g->written` in `guscio_comune.cpp`, che tiene il valore scritto dal banco e lo ridà a chi legge: il reset lo deve cancellare. Prova: un registro senza nome su un'uscita, reset, poi scrittura di un altro registro.

### 3. MEDIO: lettura per nome nell'istante del reset, valore troppo presto
"La lettura è giusta subito" non vale prima che finiscano le `<=`. Registro a 41, V = 7, reset alzato al tempo 3. MISURATO in Verilator con un guscio di prova che scrive V sul fronte:

| Momento della lettura | Chip | Guscio |
| --- | --- | --- |
| in un `always @(posedge rst)` del banco | 41 | **07** |
| dopo `rst = 1; #0` | 41 | **07** |
| 1 ns dopo | 07 | 07 |

Al fronte dell'orologio `genera.py` tratta già questo caso (`fnxg_TOP_moment`); per il reset il piano non lo dice. **Correzione:** stessa regola sul fronte del reset, oppure un messaggio.

### 4. MEDIO: si ferma su un banco comune, e si può evitare
`rst_n = 1; #2 rst_n = 0; #10 rst_n = 1;` prima del primo fronte è una forma comune. Il piano si ferma se anche un solo registro ha V diverso dal valore iniziale, come il segnale "vuota" di una coda (`empty <= 1`). Il contratto lo permette, quindi non è un requisito mancato. Però il piano toglie la fermata per il reset attivo alto "perché è la forma più comune", e per quello attivo basso no.

La fermata non serve se V si scrive nel motore per tutti i registri (correzione del punto 2). In 9.000 corse a caso, con quella scrittura e senza le fermate "attivo basso sceso" e "dato e tolto" prima del primo passo: **0 valori diversi**. Le forme n1, n4, o1 e o3 della prova 3 allora passerebbero invece di fermarsi, mentre il foglio le vuole ferme: è una scelta da scrivere.

### 5. MEDIO: il confronto a caso si ferma sui due PicoRV32, chip richiesto dalla prova 1
Il piano dice "stato e uscite a ogni tick attivo" con `banco2.py`, senza parlare della maschera P1. In `banco2.confronta2` la maschera è spenta di serie. `RISULTATI-n5.md` r. 131: "senza maschera il confronto stretto si ferma al seme 1 su `A/alu_out_0_q`", un bit che dipende da una X. Il chip è giusto e il guscio non si scriverebbe. Non l'ho rifatto girare: la fonte è quella riga. **Correzione:** accendere `maschera_p1` e scrivere nel resoconto i bit non confrontati.

## Requisiti del foglio
Le prove da 1 a 10 sono tutte nominate. Oltre ai punti sopra non ho trovato requisiti mancanti.

## Come si rifà
I programmi di prova stanno in `/tmp/r2`, fuori dal repository, e non restano. Per il punto 1 basta il chip qui sopra con le tre uscite:
```
converti2.py verilog --top chip1 chip1.sv --clock clk=2 -o c.fnx2
verilator --binary --timing -Wno-fatal --top-module tb tb1.sv chip1.sv
```
Il banco scrive a ogni fronte `rst`, `rst_n` e `d` campionati in un `always @(posedge clk)`, e le uscite 1 ns dopo. Gli stessi ingressi vanno a `Interprete2` e all'interprete della versione 0.

Il chip `fifo1` (`clka=2`, `clkb=6@1`; uscite `empty = e`, `yb = b`):
```
always @(posedge clka or negedge rst_n) if (!rst_n) e <= 1'b1; else e <= x[0];
always @(posedge clkb) b <= b + {7'd0, e};
```

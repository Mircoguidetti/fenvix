> **Ventinovesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `1d814f26`. I rilievi sono corretti dopo questa lettura, tranne quelli scritti in `CONSEGNA.md`, causa 199 (cause 191-200).

NON PULITO: 1 CRITICO, 0 ALTO, 1 MEDIO, 6 BASSO, 5 AVVISO

# Ventinovesima lettura, lettore C: ogni regola in ogni posto

Codice letto: `1d814f26`, con attenzione al diff da `5c68040d`. Il CRITICO è nato in quel diff. Tutti i file sono in `/tmp/rev_g29_c`.

## Tabella dei rilievi

| N. | Voto | Di che tipo | Che cosa | Dove | Nato nel diff nuovo? |
|---|---|---|---|---|---|
| C1 | **CRITICO** | valore sbagliato, senza avviso | `if ({i, 1'b0, i} >= 7'd4) v[i] <= e;` con `v` scritto anche da un altro processo: alcune scritture spariscono | `graph.py` 436 (`facts`, `learn`) | sì (causa 186) |
| M1 | MEDIO | avviso che parla d'altro | Per `m [4'(D + X)]` l'avviso esce, ma il testo è quello di un'altra regola: due costanti hanno lo stesso nome | `standard.py` 565 e 609 (`COUNTED`) | no |
| B1 | BASSO | avviso falso | Banco di registri protetto: `if (ad[11:2] < 32) r[ad[11:2]] <= d` con `ad` di 32 bit (causa 188 chiusa a metà) | `execute.py` 406 | no |
| B2 | BASSO | avviso falso | Indice fisso e giusto, ma fatto da un nome di `enum`, da `$clog2`, da una tabella o da una funzione: `nx[RUN] = 1`, `y[rev(g)] = a[g]` | `standard.py`, `span` | no |
| B3 | BASSO | fermata falsa | `m[1] <= m[0]` con righe di più di 256 posti (causa 187 chiusa a metà: si scrive una riga, non si legge) | `execute.py` 584 | no |
| B4 | BASSO | tempo | Catena di `else if` sull'indice, in due processi: da 3 s a 23 s | `graph.py`, `within` | sì |
| B5 | BASSO | giudice, falso allarme | Un latch con due avvisi giusti sul punto dà `different` invece di "due risposte" | `check.py` | no |
| B6 | BASSO | documento | `CONSEGNA.md` 186 dice che `facts` e `ranged` sono "provati contro tutti i valori possibili su 20.000 espressioni a caso": la prova non aveva la forma di C1 | `CONSEGNA.md` 186 | sì |
| V1 | AVVISO | avviso perso | `v[c][i] <= d` con `logic [1:0][7:0][1:0] v` e `i` oltre la fine: prima l'avviso c'era | `standard.py` 1635 e 1865 (`outlines`) | sì |
| V2 | AVVISO | avviso che manca | Lo stesso con il **primo** indice oltre la fine: `v[n][1] <= d` con `logic [3:0][3:0] v` e `n` di 3 bit | `standard.py`, `cuts` e `cut`, causa precisa non isolata | no |
| V3 | AVVISO | avviso che manca | Una cifra `x` come condizione di un `generate if`, se è scritta `'x`, se è in un vettore, se è scritta nell'`if`, o se arriva da un'istanza | `standard.py` 1096 e 1118 | sì (regola nuova, incompleta) |
| V4 | AVVISO | avvisi che mancano | Un parametro preso con `import pa::*` (o `pa::X`), se un altro package ha un parametro con lo stesso nome: alcune regole su quello che si calcola prima del circuito tacciono (visto su due) | `standard.py` 257 | no |
| V5 | AVVISO | avviso che manca | Array con un numero di posti calcolato su pochi bit: `m [D + X]`, `m [D << 1]` | `standard.py` 568 (`counted`) | no |

## C1 - CRITICO: scritture perse

`findings/w/c6.sv`:

```systemverilog
module c6(input clk, input [2:0] i, input [7:0] d, input e, output logic [7:0] v);
 initial v = '0;
 always @(posedge clk) v[0] <= d[0];
 always @(posedge clk) if ({i, 1'b0, i} >= 7'd4) v[i] <= e;
endmodule
```

- Comando (da `front/`): `FRONT_PLAIN=all python3 -I check.py /tmp/rev_g29_c/findings/w/c6.sv c6 - clk=2`
- Uscita: `DIFFERENZA tick 78: register c6.v: ours 0x30, Verilator 0x34 (24 in all)`. **Nessuna NOTE.**
- Icarus (`other_simulator.py`): `DIFF v at tick 24: Icarus 33, ours 31`. Icarus scrive quei bit come Verilator.
- **Valore giusto, a mano:** con `i = 1` la condizione è `1_0_001` = 17, che è almeno 4: quindi `v[1]` si scrive. Lo stesso per 2 e 3. I due processi non scrivono mai lo stesso bit (con `i = 0` la condizione è falsa), quindi non è una corsa. Noi i bit 1, 2 e 3 non li scriviamo mai.
- **Causa:** `learn` ricava i limiti dei pezzi di una concatenazione. Per il pezzo più alto passa i limiti così come sono, e lo riconosce con `x == args[0]`. Ma se lo stesso segnale sta anche più in basso, è lo stesso nodo: riceve i limiti di tutto il numero, non ancora spostati. Qui il traduttore crede `i >= 4`, e assegna al processo solo i bit da 4 a 7.
- **Altri circuiti:** `c7` (`{bank, row, bank} > 8'd2`, con `always_ff`: `ours 0x1, Verilator 0x0`, 126 differenze, nessuna NOTE; qui il bit 0 è anche una corsa fra i due processi, e manca pure quella NOTE, che sul codice vecchio c'era. La prova pulita è `c6`), `c1`, `c3`, `w1`, `w2`, `w3`, `w7`, `w8`, `w9`.
  In `c1` e `c3` esce una NOTE, ma dice una cosa falsa ("a wire, or some of its bits, that nothing gives a value to").
- **Prima non c'era:** sul codice `5c68040d` `c1`, `c3`, `c6`, `c7` e `w1` danno `0 differenze`.
- **Come si corregge (provato in `fix/`):** riconoscere il pezzo più alto dalla posizione, non dal nodo: `for left, x in zip(range(len(args) - 1, -1, -1), reversed(args))` ed `elif not left`. Con questa `c1`, `c3`, `c6`, `c7` e `w1` danno `0 differenze`.
- **Prova che copre la classe:** `tools/within.py` confronta `within` con tutti i valori possibili, con dentro anche lo stesso segnale ripetuto. Oggi: 4 sbagli su 6.000, tutti di questa forma. Con la correzione: 0 su 3.000 (i semi da 3.000 a 5.999, che ne avevano 4).

## M1 - MEDIO: l'avviso parla di un'altra cosa

`findings/v/a2.sv`: `localparam int D = 17, X = 3; logic [7:0] v [4'(D + X)];`

- Uscita: `NOTE a list with places ('{0: a, default: b}) given to some elements of a vector ...: line 3`. Alla riga 3 non c'è nessuna lista.
- Causa: `COUNTED` è scritta due volte in `standard.py` (565 e 609). La seconda copre la prima, e `counted` usa il testo sbagliato. Il testo giusto non esce mai.
- Correzione: un altro nome per una delle due. Ho cercato altri nomi doppi nei sette file delle regole: non ce ne sono.

## BASSO

- **B1** `findings/n/n1.sv`, `n2.sv`: `if (we && ad[11:2] < 32) r[ad[11:2]] <= d;` con `input [31:0] ad`. 0 differenze, con la NOTE "an index with more bits than it needs". Con `ad` di 12 bit (`n3`), o con l'indice in un filo (`n4`), non esce. Ho provato in `fix/` ad aggiungere in `wraps` il controllo `g.within(st.path, a)[1] < 1 << w`: non basta, l'avviso resta. La causa precisa non l'ho trovata.
- **B2** `findings/n/e1.sv`: una macchina a stati con un bit per stato, `nx[RUN] = 1` con `RUN` di un `enum`. Codice molto comune; 0 differenze, con la stessa NOTE. Anche `t1`, `t3` (`w[idx(i,j)]`, `y[rev(i)]`) e le righe 0-4, 9, 15, 20, 21 di `tmp/p8.txt`. Correzione: in `span` dare il valore ai nomi di `enum`, e guardare il valore vero dell'indice quando è fisso.
- **B3** `findings/r/q1.sv`: `logic [7:0] m [2][1024]; ... if (sw) m[1] <= m[0];` → `FERMATO: line 3: array made by a ARRAYSEL`. Con due array separati (`q2`) o con 128 posti (`q3`) passa. Anche `r1`, `r3`, `r4`, `r5`, `r7`, `r8`. Non è nella sezione 3 del piano. Forma poco comune, per questo BASSO. Scrivere una riga intera invece va bene: 14 circuiti senza differenze.
- **B4** `python3 tools/tm.py tmp/fam_two8_98.sv:t` (due processi, 98 rami `if (i >= .. && i < .. && a != ..) v[i] <= ..`): traduzione e avvisi 1,0 + 2,0 s prima, 11,3 + 11,4 s ora. Con 50 rami 2,9 + 2,5 s: cresce con il quadrato. Con un processo e 190 rami (`fam_chain8_190`) 0,9 + 1,9 s prima, 9,9 + 5,8 s ora. Con 200 rami su un indice di 10 bit (`d200`) 26 s, ma era così anche prima. Non sono minuti su codice normale.
- **B5** `findings/lat/lt294.sv`: `different`, con due NOTE giuste sullo stesso latch. Noi e Icarus diamo lo stesso valore, i modelli di Verilator provati un altro. È un valore di passaggio (il dato e l'abilitatore cambiano insieme), quindi non è un errore nostro. C'era già prima.
- **B6** La frase di `CONSEGNA.md` 186 va corretta insieme a C1.

## AVVISO (Verilator e noi uguali, lo standard diverso, nessun avviso)

- **V1** `findings/v/v1.sv`: `logic [1:0][7:0][1:0] v; v[c][i] <= d;` con `i` di 4 bit. Per lo standard con `i >= 8` non si scrive niente; noi e Verilator scriviamo in `v[c][i-8]`. Nessuna NOTE; sul codice `5c68040d` c'era. Righe `tmp/p5.txt`: 9 senza avviso ora, 3 prima. Sei le ha perse la regola nuova `outlines`: la selezione esterna `v[c]`, che è giusta, sta nello stesso punto e fa credere che lo sia anche quella interna. Correzione provata in `fix/`: in `cuts`, salvare quello che si è trovato anche con la forma di tutte le selezioni di `chain(x)`. Le sei tornano.
- **V2** `findings/v/o1.sv`, `o2.sv`: `v[n][1] <= d` e `v[n][c] <= d` con `n` oltre la fine. Con `v[n] <= d` (`o3`) la NOTE c'è, e Icarus conferma che non si scrive. Mancava anche prima. Otto righe in `tmp/p10.txt`, tre in `tmp/p5.txt`.
- **V3** `findings/v/p4.sv` (`#(.X(1'bx))`), `p5.sv` (`localparam logic X = 'x`), `p6.sv` (`M[1]` con `M = 4'b00x0`): noi e Verilator prendiamo l'`if`, Icarus e lo standard l'`else`. Anche `2'b0x`, `if (1'bx)`, e `#(.B(X[0]))` con `X` di `[8:1]` (righe 22 e 23 di `tmp/p9.txt`). La regola conosce solo il numero scritto `1'bx`.
- **V4** `findings/v/p1.sv` e `p3.sv`: due package con una `X`, `import pa::*` (o `import pa::X`), `if (X[0])` con `X` di `[8:1]`. Noi 0, Icarus ff, nessuna NOTE. Senza il secondo package (`p2`) la NOTE c'è. Lo stesso per i valori di un `enum` (`p7` senza, `p8` con). Altre due regole provate con lo stesso caso (`tmp/p13.txt`: il valore dato a un'istanza, la conversione con il segno) danno l'avviso. Correzione, non provata: seguire l'`import` invece di cercare il nome fra tutti i package.
- **V5** `findings/v/a1.sv`: `localparam logic [3:0] D = 15, X = 3; logic [7:0] v [D + X];` Noi e Verilator 18 posti, Icarus e lo standard 2. Anche `D << 1`, `D * 4'd2`, in un'interfaccia, in un `typedef`, in una funzione (`tmp/p11.txt`, 10 righe).

## Cosa ho verificato / cosa NON ho verificato

### Verificato

- **I limiti di un indice protetto** (`within`): 6.000 espressioni contro tutti i valori possibili (trovano solo C1). `lowest`, `highest`, `never`, `steady` e `decided`: 2.500, nessuno sbaglio.
- **Tabelle, ogni forma in ogni posto:** 291 righe scritte a mano (`tmp/p1` ... `p13.txt`) e 1.020 a caso su scritture protette o no, in moduli, copie con parametri diversi, `generate`, funzioni e task (`tools/tg1.py`). Nelle 1.020 mancano 7 avvisi, tutti di V1.
- **Circuiti a caso con il giudice**, `FRONT_PLAIN=all`, tutti da generatori nuovi in `tools/`:

| Generatore | Circuiti | Uguali | Due risposte (tutte con NOTE) | Fermati | Senza riferimento | Diversi |
|---|---|---|---|---|---|---|
| `lat.py` (latch e abilitatori riuniti in vettori) | 300 | 184 | 18 | 97 | 0 | 1 (B5) |
| `lat2.py` (lo stesso con struct, istanze, due clock) | 269 | 266 | 1 | 2 | 0 | 0 |
| `lanes.py` (più processi sullo stesso vettore, indici protetti) | 300 | 247 | 2 | 51 | 0 | 0 |
| `argc.py` (funzioni con argomenti fissi, divisioni, letture oltre la fine) | 300 | 267 | 10 | 20 | 3 | 0 |
| `selc.py` (letture oltre la fine a posizione fissa, vettori larghi) | 320 | 107 | 189 | 0 | 24 | 0 |
| `fuzz.py`: `i_pw`, `i_port`, `i_clk2`, `ka` (60 l'uno), `given` (80), semi nuovi | 320 | 287 | 27 | 6 | 0 | 0 |

  In tutto 1.809 circuiti; nessun "senza avviso", nessun "no witness".
- **Circuiti scritti a mano:** 68, in `findings/` (`w`, `v`, `n`, `r`).
- **Tempi:** 28 famiglie nuove (`tools/fam.py`) a due o tre misure, più cinque circuiti scritti apposta. Il peggio è B4.
- **Regole che ho provato e che tengono:** limiti ricavati da `&&`, `||`, `!`, `?:`, `case`, `casez`, `inside`, `return`, variabili riscritte dopo il controllo; passi del `generate for` di 14 forme (`g++`, `g <<= 3`, `g *= 8`...); righe intere di un array scritte da più processi, latch e reset; i valori di un `enum` in classi, interfacce, package e copie; il predefinito di una porta con più copie; le potenze.

### NON verificato

- Le 51 fermate di `lanes.py` e le 97 di `lat.py`: di `lanes.py` ne ho lette due, giuste (i processi si sovrappongono davvero); le altre no.
- Le "due risposte": ho controllato che la NOTE ci sia, non che spieghi ogni volta proprio quel punto.
- V1 e V2 con Icarus: Icarus 12 non legge `v[c][i]` con `c` variabile. La prova è la regola dello standard, più `o3` e `v6`, che Icarus legge e dove è d'accordo.
- La forma di C1 nel codice vero: non l'ho cercata. È rara (lo stesso segnale due volte in una concatenazione confrontata con un numero), ma è legale e l'errore è in silenzio.
- Le correzioni di `fix/`: provate solo su questi circuiti, non sulla lista nota né sulle tabelle del progetto.
- La lista nota, `scale.py` e i giri lunghi: non rifatti, come chiesto.

> **Nona lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `73232a88`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. F1 corretto. F2 corretto: le due regole vecchie sono tolte. F3 corretto. F4 corretto: ordinamento di 96 valori da 95,7 a 3,5 s, farfalla di 1.024 da 103,4 a 3,9 s.

NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 0 BASSO

Lettore trasversale (C), nona lettura del giro 12. Codice letto: `73232a88`. Tutto quello che ho scritto è in `/tmp/rev_g12p9_c`.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | il traduttore si rompe (`GUASTO … SCOPENAME`) su un modulo messo due volte nel circuito che contiene `unique case`/`unique if`, `assert property` o un messaggio con `%m` | `front/tree.py` riga 140, chiamata dalle righe 50 e 152 | **sì** |
| F2 | MEDIO | NOTE falso, "a negated condition…", su codice normale (`m[i] >> s`): la stessa regola è scritta due volte | `front/execute.py` righe 195 e 206 | no: è rimasto quando `cxx.py` ha preso il suo posto |
| F3 | MEDIO | NOTE falso quando lo stesso `integer i` serve a un `always @(posedge clk)` e a un `always @*`; con un errore piantato apposta, quel NOTE copre una differenza che altrimenti sarebbe "senza avviso" | `front/netlist.py` righe 172 e 225 | no |
| F4 | MEDIO | tempo: circa 100 secondi per tradurre reti a stadi (ordinamento di 96 valori, farfalla di 1024) scritte con una tabella dentro un solo `always_comb` | `front/execute.py` riga 666, `after()` | no |

Nessun valore sbagliato dato in silenzio, in nessuna delle prove.

## F1 — ALTO: si rompe con due istanze dello stesso modulo

Circuito (`findings/x/x3.sv`):

```verilog
module dec(input clk, input [1:0] s, input [7:0] a, output logic [7:0] q);
 always_ff @(posedge clk) unique case (s) 0: q <= a; 1: q <= ~a; 2: q <= a + 1; endcase
endmodule
module x3(input clk, clk2, input [1:0] s, input [7:0] a, output [7:0] q, r); dec d(.*); dec e(clk2, s, a, r); endmodule
```

Comando, da `front/`: `python3 -I check.py /tmp/rev_g12p9_c/findings/x/x3.sv x3 - clk=2`

```
GUASTO: Stop('SCOPENAME at line 2: not supported') __init__:140 < customer:50 < doubts:154
```

Stesso errore, con le opzioni normali, su altri 8 circuiti:
- `findings/x/x4.sv`;
- `findings/x/y1.sv` (assert con `%m`), `y2.sv` (`unique if`, vettore di istanze), `y4.sv` (`$display("%m: full")`), `z4.sv` (interfaccia con un'asserzione);
- `findings/m/m3.sv`: quattro arbitri a turno con una normale asserzione `$onehot0`;
- `findings/w/w1.sv`: tre FIFO con reset e un'asserzione `!(full && empty)`;
- `findings/x/case_999500020.sv`, trovato dal generatore casuale (seme 999500020).

**Perché è un errore.** Verilator accetta questi circuiti. Il codice di prima (`012eea47`) dà "0 differenze" su x3, x4, y1, y2, y4, z4 e m3. Una sola istanza (x1) e tutti i valori di un enum elencati (y3) passano.

**Causa.** `Tree()` controlla i blocchi per l'albero dopo il passo `active`. Ora `customer()` e `doubts()` lo usano anche per l'albero dopo il passo `cast`, dove nello SCOPE ci sono anche i nodi SCOPENAME. Lo `Stop` nasce dentro `net.notes()`, cioè dopo la traduzione, e lì nessuno lo aspetta.

**Perché le prove del progetto non lo vedono.** Con un filtro sul testo (`tools/cand.py`) solo 4 dei 5.002 circuiti noti che danno un confronto hanno più di un modulo e una di queste forme, e nessuno dei 4 cade nel caso. `covered.py` traduce soltanto e non chiama `notes()`.

**Correzione provata** (copia in `fix/`): `Tree(root, last=False)` e il controllo della riga 140 solo se `not last`; `last=True` alle righe 50 e 152. Con questa x3, x4, y1, y2, y4, z4, m3 e w1 danno "0 differenze". Non l'ho provata sulla lista nota. Servono anche circuiti con due istanze nella lista.

## F2 — MEDIO: NOTE falso su `m[i] >> s`

Circuito (`findings/f/f1.sv`):

```verilog
module f1(input clk, we, input [2:0] wa, i, j, input [7:0] d, input [4:0] s, output logic [31:0] y, output logic [31:0] z, output logic lt);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[wa] <= d;
 assign y = m[i] >> s;
 assign z = {24'd0, m[j]} >> s[2:0];
 assign lt = 32'(m[i]) + 32'(m[j]) < 32'(m[wa]) ;
endmodule
```

```
0 differenze (… NOTE line 3: a negated condition shifted right; NOTE line 4: a negated condition shifted right; NOTE line 5: a comparison of negated conditions)
```

**Perché è falso.** Nel circuito non c'è nessuna condizione negata, il bit 31 è sempre 0 e tutte le versioni del giudice sono d'accordo (anche con `FRONT_PLAIN=all`). `cxx.py`, che legge il C++ vero, qui non ha dubbi: i tre NOTE vengono solo dalle due regole vecchie di `execute.py`. `CONSEGNA` al punto 18 presenta il controllo nuovo come quello che sostituisce le forme, ma queste due sono rimaste. Quando `cxx.py` ha davvero un dubbio, l'avviso esce due volte (f2, h1–h7).

**Danno.** Un NOTE falso avvisa di un problema che non c'è, e per tutto quello che dipende da quel processo può trasformare "senza avviso" in "due risposte". Un caso vero in cui F2 copre un errore non l'ho trovato.

**Correzione possibile (non provata sulla lista nota):** togliere le due regole, oppure darle solo quando il bit 31 può valere 1.

## F3 — MEDIO: NOTE falso con la variabile di ciclo in comune

Circuito (`findings/f/i1.sv`), Verilog vecchio stile:

```verilog
module i1(input clk, we, input [2:0] wa, input [7:0] a, output reg [7:0] y, output reg [3:0] n);
 integer i; reg [7:0] m [0:7];
 always @(posedge clk) begin for (i=0;i<8;i=i+1) if (we && wa == i) m[i] <= a; y <= {4'd0, n}; end
 always @* begin n = 0; for (i=0;i<8;i=i+1) if (m[i] == a) n = i; end
endmodule
```

```
0 differenze (… NOTE a wire that a clocked process reads after it has written with = something that the wire is made of: … i1.n at line 3) NOT COMPARED 1: i1.i
```

**Perché è falso.** Il processo `always @*` riscrive `i` prima di usarlo, quindi `n` non dipende da quello che il processo del clock lascia in `i`. Tutte le versioni sono d'accordo (`FRONT_PLAIN=all`).

**Causa.** `seen_through()` segue i nomi scritti nel testo e non guarda se la variabile è riscritta prima di essere letta.

**Prova che può coprire una differenza.** Due circuiti uguali, `findings/f/i2.sv` (`i` in comune) e `i3.sv` (secondo ciclo con `k`), con in più un'uscita `fl` su cui Verilator ha due risposte (`{op, df[31]}` con `df = m[i0] - m[j0]`).

| traduttore | i2 (`i` in comune) | i3 (`k` separato) |
|---|---|---|
| com'è oggi | due risposte: NOTE falso e NOTE giusto | due risposte: solo il NOTE giusto |
| `nod/`: ho tolto apposta gli avvisi di `cxx.py` | **due risposte**: resta solo il NOTE falso | **DUE RISPOSTE SENZA AVVISO**, com'è giusto |

`fl` non dipende né da `n` né da `i`. Con l'errore piantato, il giudice lo vede in i3 e lo scusa in i2. È un errore messo da me: nel codice di oggi un caso vero coperto così non l'ho trovato, perciò il voto è MEDIO.

**Correzione possibile (non provata):** in `stale` non contare le variabili che il processo del filo scrive sempre prima di leggerle.

L'altra riga, `NOT COMPARED: i`, era già stata riportata nel giro 11 e non la conto.

## F4 — MEDIO: circa 100 secondi su reti a stadi

Secondi di CPU della sola traduzione (`tools/tr.py FILE TOP`):

| circuito (`findings/big/`) | misura | secondi |
|---|---|---|
| ordinamento pari-dispari, valori di 16 bit (`s6_32`, `s6`, `s6_96`) | 32 / 64 / 96 valori | 1,7 / 14-17 / **95,7** |
| stesso, `s6_128` | 128 valori | non finito dopo più di 3 minuti, fermato da me |
| farfalla (Walsh–Hadamard) `wht6` … `wht10` | 64 / 128 / 256 / 512 / 1024 | 0,4 / 1,1 / 5,5 / 19-21 / **103,4** |

**Causa.** Per ogni elemento letto, `after()` ripassa tutte le scritture della tabella rimaste nel registro, anche quando i due indirizzi sono costanti e diversi. Il tempo cresce più del quadrato della misura.

**Correzione provata** (copia in `fix/`): saltare le scritture con indirizzo costante diverso. `wht10` scende a 16,3 s, `wht8` da 5,5 a 1,6. L'ordinamento di 64 scende solo a 11,1: lì c'è anche un'altra causa, che non ho cercato.

**Sul voto.** Il codice vecchio ha gli stessi tempi (`wht9` 19,1 s, ordinamento di 64 14,5 s). La sezione 3 del piano non dichiara questa lentezza. Do MEDIO e non ALTO perché reti così grandi in un solo `always_comb` non sono comuni; chi le considera codice normale deve leggerlo come ALTO. I circuiti grandi più comuni vanno bene: vedi sotto.

## Cosa ho verificato

- **Circuiti scritti a mano: circa 82**, con due o tre costrutti insieme (gerarchia, interfacce, più clock e reset, clock spenti, memorie, tipi con segno, funzioni, `generate`). A parte F1–F4: "0 differenze", oppure una fermata scritta nel piano (e1, e3, z1, z2), oppure Verilator stesso li rifiuta (c3, z3), oppure due risposte con il NOTE giusto (b1, h8).
- **Generatore nuovo `ccd`** (vettori e tabelle divisi fra processi, clock e reset): 274 circuiti, tutti uguali; 250 di questi con tutte le versioni del giudice.
- **Ordine del testo** (`perm.py`, 4 ordini per circuito): 348 circuiti, 314 a posto, 33 fermati in ogni ordine, 1 con valore diverso fra gli ordini ma con il NOTE in tutti. Altri 146 circuiti prima: nessuna differenza.
- **Due generatori a caso in catena:** 24 circuiti con il codice di oggi (qui è uscito F1) e circa 140 con F1 corretto: nessun valore sbagliato o senza avviso.
- **Stessa catena, un'uscita per ogni filo** (F1 corretto, semi da 999530000): 700 circuiti: 332 uguali, 222 fermati, 93 due risposte (tutte con un NOTE: in 19 righe il registro era tagliato prima del NOTE, le ho rifatte con l'uscita intera e c'è in tutte e 19), 30 parziali, 23 senza riferimento. Nessuno diverso, senza avviso, rotto o lento.
- **NOTE che dipende da un Verilator che rifiuta il file** (`hunt.py`): 1.668 dei 5.002 circuiti noti, nessun caso.
- **Tempi accettabili** (traduzione + avvisi): 16 PicoRV32 5 + 12 s; griglia 32×32 16 + 11 s; 2.000 istanze 15 + 16 s; 1.000 istanze con clock spento 11 + 14 s; somma di 2.048 bit 17 + 34 s; code di istruzioni 0,2–7 s.
- **Numeri dei documenti:** 5.002 circuiti noti (3.946 uguali, 393 fermati, 566 due risposte, 79 senza riferimento, 18 parziali), 79 generatori, 1.521 righe di prova, 40 parti, 4.757 a `012eea47`: tutti giusti.
- **Letti senza trovare difetti:** lo script e il workflow di GitHub, `tot.py`, `exam.py`, `mutants.py`, `sample.py`.

## Cosa NON ho verificato

- Le correzioni proposte non le ho provate sulla lista nota: i limiti vietano di lanciarla tutta.
- Non ho rifatto le prove lunghe e non ho aperto l'esame chiuso di ChiBench.
- Se `net.notes()` trova un Verilator che rifiuta il file, l'esito diventa "nessun riferimento" e potrebbe coprire una differenza già vista. L'ho solo letto nel codice: nessun circuito lo mostra, quindi non è un rilievo.
- Un errore piantato che finisce "lento" o "rotto" in `mutants.py` non viene contato: solo letto.
- I tempi sono presi su una macchina carica (carico 5-6): sono secondi di CPU, ma possono essere un po' alti.
- **Limite non rispettato:** più volte, per alcuni minuti, ho avuto 3 processi miei insieme invece di 2 (prove a mano mentre girava il generatore).
- Nelle 700 prove della catena non ho controllato uno per uno se ogni NOTE delle "due risposte" sia quello giusto: ho controllato solo che ci sia.

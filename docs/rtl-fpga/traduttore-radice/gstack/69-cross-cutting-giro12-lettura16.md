> **Sedicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `de5c15ca`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass16/reviewer_c/`.

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 3 BASSO

Lettore C (specialista `cross-cutting` di gstack), sedicesima lettura, commit `de5c15ca`, 25/12/2026. Nessun valore **nostro** sbagliato rispetto a Verilator. I quattro alti sono: un avviso perso con l'ultimo diff, un tempo che esplode nato con l'ultimo diff, due avvisi chiusi solo a metà.

| N | Voto | Cosa | Dove | Nato con l'ultimo diff? |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Un segnale **con segno** confrontato con un numero senza segno (`byte cmd; if (cmd == 8'hFF) m[p + 1] <= d`): il controllo crede che il ramo non parta mai e **non dà più** l'avviso sulla scrittura oltre la fine | `standard.py`, `SURE` / `span` / `alive` | sì: `67ec78e0` l'avviso lo dà |
| F2 | ALTO | L'avviso nuovo su `MIN / -1` segue i fili senza ricordare quelli già visti: il tempo si moltiplica per 4 a ogni stadio. Un CORDIC di 10 stadi: 11,5 s di avvisi; di 16 stadi: non finisce | `netlist.py`, `folded`, funzione `leaf` | sì |
| F3 | ALTO | Logica sempre uguale con un `initial`: due risposte **senza avviso** se i segnali da cui dipende sono larghi in tutto più di 12 bit (anche se ne usa pochi) | `netlist.py`, `fixed`, `MAX_SURE` | no, ma la correzione dell'ultimo diff la chiude solo a metà |
| F4 | ALTO (forma rara) | `MIN / -1` con i due numeri presi da pezzi di un filo costante: due risposte **senza avviso** | `netlist.py`, `folded`; `standard.py`, `span` caso `SEL` | la correzione (causa 69) è chiusa a metà |
| F5 | MEDIO | `localparam NONE = 8'hxx; if (d == NONE)`: nessun avviso; con lo stesso numero scritto lì l'avviso c'è | `standard.py`, riga di `EQ`/`NEQ` | la regola è nuova, questa forma è fuori |
| F6 | BASSO | Avviso **falso** "reads before it writes" su codice comune: array azzerato e poi scritto, somme a catena in un array | `execute.py:array` (`seen`), `netlist.py`, `sooner` | sì |
| F7 | BASSO | Il giudice dice "senza avviso" o "diverso" su due forme di `MIN / -1` dove l'avviso c'è e il nostro valore è giusto | `check.py`, `netlist.folded` | in parte |
| F8 | BASSO | Numeri vecchi nei documenti | sotto | in parte |

Comandi: `tools/t.sh FILE...` = `FRONT_PLAIN=all python3 -I check.py FILE TOP - clk=2`. `tools/tt.py FILE` = tempi di traduzione e di avvisi. `tools/vv.sh FILE MAIN.cpp` = Verilator da solo, senza il nostro banco.

## F1 — ALTO: segno e confronto, avviso perso

`findings/s4.sv`:
```
module s4(input clk, input byte cmd, input [3:0] ptr, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (cmd == 8'hFF) m[ptr + 1] <= d;
 assign o = m[ptr[2:0]];
endmodule
```
`t.sh s4.sv`: `0 differenze (0 registers, 1 memories, 6 operations, ...)`, **nessuna NOTE**.
`s6.sv` è quasi lo stesso, con `input [7:0] cmd` senza segno: `NOTE an index with more bits than it needs: a write past the end goes to another element...`.
`s4.sv` con il codice di prima (`67ec78e0`): la NOTE **c'è**.

Verilator da solo (`tools/m4.cpp`: `cmd = FF`, `ptr = 7`, `d = EE`): `m[0] before 00, after writing m[7+1]: ee`, uguale con normale, `-O0`, `-O3`, `--public-flat-rw`. Per lo standard `ptr + 1` vale 8 (32 bit), fuori da un array di 8: la scrittura non fa niente e `m[0]` resta com'era.
Lo stesso, senza avviso, con: `x > 8'h7F` (`s5`), `t >= 8'h80` (`r4`), `c == 32'hFFFFFFFF` con `integer c` (`r3`), `a < 4'd8 ... else` (`s1`).

**Causa.** `span` dà a una variabile con segno i valori da -128 a 127. In un confronto misto lo standard la legge senza segno, quindi -1 è 255. `SURE["EQ"]` confronta -128..127 con 255 e dice "mai vero". `alive` toglie il ramo e `cuts` non guarda l'indice. È la stessa regola scritta in due posti: chi traduce fa il confronto giusto, chi dà gli avvisi no.
**Perché `past_end.py` non lo vede.** I suoi ingressi sono tutti senza segno. Rifatto con `p` e `q` con segno (`tools/past_signed.py`), 471 scritture: 0 senza avviso; il caso a mano è più stretto di quello che capita a caso, quindi serve una forma apposta (confronto con un numero che ha il bit alto acceso).
**Correzione, provata.** Se i due lati non sono tutti e due con segno e un minimo è negativo, il confronto non è sicuro: `low, high = 0, 1`. `findings/fix_F1_F2.patch` (parte `standard.py`): `s1`, `s4`, `s5`, `r3`, `r4` hanno l'avviso, `s6` lo tiene. Non provata sui casi noti.

## F2 — ALTO: il tempo dell'avviso nuovo si moltiplica a ogni stadio

`findings/cor10.sv`, un CORDIC normale con la scala finale legata a 1 (scritto da `tools/cordic.py`):
```
 stage #(0, ...) s0(x0, y0, z0, x1, y1, z1); ... 
 wire signed [31:0] scale = 1; wire signed [31:0] q = x10 / scale;
 // stage: xo = z[31] ? x + (y >>> I) : x - (y >>> I);  yo = ...;  zo = ...;
```
`python3 -I tools/tt.py corN.sv`, secondi per gli avvisi (la traduzione prende sempre 0,1 s o meno):

| Stadi | 7 | 8 | 9 | 10 | 16 |
| --- | --- | --- | --- | --- | --- |
| con `scale = 1` | 0,4 | 1,0 | 2,8 | 11,5 | fermato a 40 s, non finito |
| con `scale` da un ingresso (`cox16`) | | | | | 0,5 |

Cresce di circa 4 volte a stadio: per 16 stadi (la misura normale) sono ore (STIMATO: 11,5 s x 4^6 = 13 ore). A 20 s dall'inizio il programma è dentro `folded` (`tools/prof.py`). Anche `check.py` ci passa: `cor11` 57 s in tutto.
Una catena di somme basta: `w_i = w_{i-1} + (w_{i-1} >>> k)` con `0 / w` alla fine (`c_zero_N`, da `tools/chain.py`): 18 fili 2,3 s, 20 fili 5,2 s, 21 fili 11,3 s, cioè il doppio per ogni filo.

**Quando capita.** Serve una divisione con segno a 32 o 64 bit che Verilator toglie da solo e `-O0` no (divisore costante 1 in un filo, `0 / x`, una divisione saltata da `wire bypass = 1`: `t1`, `t9`, `ta`), con dietro logica che si riunisce.
**Causa.** `leaf` richiama `span` sulla definizione del filo ogni volta che lo incontra; `busy` ferma solo i giri, non le ripetizioni.
**Correzione, provata.** Tenere il risultato per ogni variabile (parte `netlist.py` della stessa patch): `cor10` da 11,5 a 0,2 s, `cor16` 0,3 s. Una famiglia così manca in `scale.py`, che non ha divisioni dietro logica che si riunisce.

## F3 — ALTO: logica sempre uguale, il limite di 12 bit

`findings/j7.sv`:
```
 logic v; initial v = 1; wire any = a[15:0] != 0;
 always_comb if (any) v = 0; else v = any;
 always_ff @(posedge clk) o <= {8{v}} ^ d;
```
`t.sh j7.sv`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: register j7.o: ours 0x0, Verilator 0xff (450 in all)`.
Verilator da solo (`o` in quattro tick, `d` = 0): normale, `-O0`, `-O3`: `00 00 00 00`; `--public-flat-rw`: `ff ff ff ff`.
Lo stesso per `k2` (`(|a) & ~(|a)`), `j6` (`any && !any`), `j9` (`hit || !hit`: noi `ff`, pubblico `00`), `j3`, e `j2`, che guarda **solo 12 bit** (`|a[11:0]`).
**Il nostro valore è giusto:** la logica vale sempre lo stesso, il valore dell'`initial` non può restare.
**Causa.** `fixed` somma la larghezza intera delle foglie (`a` conta 32 anche se se ne usano 12) e sopra 12 rinuncia in silenzio.
**Correzione, non provata.** Contare solo i bit usati; sopra il limite provare un centinaio di valori a caso, più tutti 0 e tutti 1, e se il risultato è sempre lo stesso dare l'avviso per prudenza.

## F4 — ALTO, forma rara: `MIN / -1` da pezzi di un filo

`findings/q4.sv`: `wire [63:0] n = {32'h80000000, 32'hffffffff}; assign o = $signed(n[63:32]) / $signed(n[31:0]);`
`t.sh q4.sv`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x80000000, Verilator 0x0 (300 in all; ...)`; l'unica NOTE parla di `p`, un'uscita senza guida.
Verilator da solo: normale, `-O3`, `--public-flat-rw` `80000000`; `-O0` `00000000`.
**Causa.** `span` per un `SEL` conosce solo il pezzo che parte dal bit 0 e che sta già nella larghezza. Così nessuno dei due numeri è noto e `folded` tace.
**Correzione, non provata.** In `span`, se il valore di dentro è uno solo e la posizione è costante, tagliarlo davvero. ALTO per la regola dei voti; è una forma che pochi scrivono.

## F5 — MEDIO: cifre `x` in un `localparam`

`findings/y9x.sv`: `localparam [7:0] NONE = 8'hxx; always_comb if (d == NONE) o = 8'h55; else o = d;` → `0 differenze`, **nessuna NOTE**.
Per lo standard il confronto con `x` non è mai vero, quindi vale il ramo `else`: con `d = 00` esce `00`. Qui e in Verilator esce `55` (Verilator da solo, sulla forma con `?:`, `y1.sv`: normale, `-O0` e `-O3` danno `d=00 o=55`; `y9x` l'ha confrontato solo il giudice, uguale in tutti i modelli). La regola nuova dà l'avviso solo se il numero è scritto dentro il confronto (`x9`, `en == 1'bx`). Senza avviso anche `d == (en ? 8'hxx : 8'h00)` (`y2`) e `d >= 8'h0x` (`y3`).
**Correzione.** Cercare le cifre `x` anche nel valore del parametro letto, e in tutti i confronti.

## F6 — BASSO: un avviso che dice una cosa falsa

`f2.sv`: `always_comb begin m = '{default: 0}; m[a[1:0]] = d; end`. `f3.sv`, `nb.sv`: lo stesso con un `for`. `f7.sv`: `n[0] = d; for (...) n[i] = n[i-1] + a;`.
Tutti: `NOTE a variable that a process of logic reads before, in the text, it writes it: for the standard it has the value of the time before there`. Non è vero: nessuno di questi legge prima di scrivere. Con un vettore al posto dell'array (`f1`, `f4`, `f5`) l'avviso non esce.
**Causa.** `execute.array` chiama `self.seen(var)` anche quando **scrive** un elemento, e anche se l'array è già stato scritto; `sooner` prende `reads` alla lettera.
Voto basso perché questo avviso non può scusare una differenza (non ha variabili). Ma è codice molto comune, e chi legge crede che il suo circuito sia diverso dallo standard.

## F7 — BASSO: il giudice su `MIN / -1`

- `q9.sv` (64 bit, `assign o = r[63:32]`): l'avviso c'è, ma è legato a `r` e non arriva a `o`: esito "senza avviso". Verilator: solo `-O0` dà 0.
- `q8.sv` (i due numeri da un `initial`): tutti e quattro i Verilator danno 0, noi `80000000`, che è il valore dello standard, e l'avviso c'è. Il giudice dice "diverso" e non "senza testimone".

Sono falsi allarmi, non errori nascosti.

## F8 — BASSO: documenti

- `PIANO.md`, sezione 6: "6.316 righe, 2.464 sono prove e banco". Oggi `wc -l front/*.py` dà 7.180, e prove più banco 2.687 (1.978 + 709, come dice la sezione 2 dello stesso piano).
- `LEGGIMI.md`: "88 generatori (83 scritti dai revisori, 5 nostri)". In `fuzz.py` i nomi in `REVIEWERS` sono 93: mancano gli ultimi (`p_start`, `p_same`, `p_soc`, `p_odd`...).
- `PASSAGGIO.md`: la copia dei casi noti "deve avere 6.305 righe"; i casi noti sono 10.062. I semi riservati "fino a 310.000.000": `corsa_intera.txt` ora arriva oltre 310.700.000.
- `github/corri.sh`, commento: "`past COUNT SEED` (COUNT for each part)". Per `past` COUNT è il totale, diviso fra le parti; per ogni parte vale solo per `graph`.

Giusti: 10.062 casi noti, 34 famiglie, righe dei file nella sezione 2, parti da 0 in `scale.py` e `corri.sh`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- Letto il diff `67ec78e0..HEAD` di `front/` e `github/`; `standard.py`, `check.py` interi (il primo riga per riga); le parti di `execute.py`, `netlist.py`, `graph.py` che il diff tocca.
- 162 circuiti scritti a mano in `findings/`, quasi tutti giudicati anche con `-O0`; alcuni sono serviti solo per misurare il tempo. Oltre ai rilievi: indici in 14 forme, `<=` in logica, latch con `<=`, clock divisi, doppie guide, cifre `x` e `z`. Nessun valore sbagliato.
- 48 circuiti a caso (`twice`, `mix`, `p_ring`, 16 l'uno): nessun errore. 24 circuiti di `past_signed.py`, 4 dei quali senza riferimento: 471 scritture, 0 senza avviso.

**NON verificato.**
- `p_start` e `p_same`: lanciati, fermati a 45 s senza un totale. `p_soc`, `p_odd`, i casi noti e `scale.py` intero: non lanciati.
- Le correzioni di F1 e F2 sono provate solo sui circuiti scritti qui; quelle di F3-F7 non sono provate.
- **Una domanda aperta, non un rilievo:** `assign y = f(d)` con `f` che legge anche `k` (`h1`, `y5`) non ha avviso, mentre `always @*` con la stessa funzione sì (`h2`). Non ho un secondo simulatore, e una ricerca sul web non ha dato una fonte che dica cosa vuole lo standard per `assign`.
- **La corsa intera con 24 parti:** sono circa 334.000 circuiti a caso più le raccolte, con 120 minuti al massimo per parte. Con 1,2-1,9 s di processore a circuito misurati qui (macchina divisa con altri) il conto viene vicino al limite. È una stima: va guardata prima di lanciarla.
- Non riletti riga per riga `moment.py`, `cxx.py`, `early.py`, `schedule.py`, `bench.py`.

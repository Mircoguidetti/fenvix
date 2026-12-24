> **Settima lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `db469845`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto, anche per la concatenazione. 2 corretto: 8.000 istanze da 224 a 62 secondi. 3: il traduttore ora passa, ma con le variabili pubbliche il C++ di Verilator non si compila, quindi il banco dice "senza riferimento". 4 e 5 corretti. La correzione deve ancora passare da revisori nuovi (ottava lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass7/reviewer_b/` (il nome della cartella è diventato l'inizio del nome del file), i generatori in `casi/round12/generators/`.

NON PULITO — 0 CRITICI, 2 ALTI, 0 MEDI, 3 BASSI

Revisore B, giro 12, settima lettura (24/12/2026). Codice letto: `db469845`, cartella `front/`. Cartella di lavoro `/tmp/rev_g12p7_b`. Circuiti in `findings/`, banco mio (solo le porte, 5 versioni di Verilator) in `tools/ver.py`, generatori miei in `tools/gen/`, correzioni provate in `findings/correzioni_provate.diff`.

| N. | Voto | Cosa | Dove | Prova |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Una condizione ripetuta, negata o sottratta su 32 bit e poi usata in un valore più largo (`d64 & {32{op == 2}}`, `{a, 32'(~(a < b))}`, `{a, 32'(m[0] - m[i])}`): Verilator con `-O0` riempie di uno i bit sopra il 31, le altre versioni no. Nessun avviso. Il valore nostro è quello giusto | `execute.py`, `is_int` (riga 613) e il caso `EXTEND` di `expr` (riga 209) | `findings/r1/`, `r2/`, `r3/` |
| 2 | **ALTO** | Il tempo cresce con il quadrato del numero di istanze: 8.000 istanze di un registro prendono 224 s, 4.000 ne prendono 54, Verilator di un cliente 15 s e 3 s | `netlist.py`, `first_evaluation` (1089) e `fired` (1060) | `findings/time/` |
| 3 | BASSO | `specparam` (anche dentro `specify`, come nelle librerie di celle) ferma tutto anche se nessuno lo legge | `execute.py`, `expr`, `CONST` | `findings/k10/a4`, `a5`, `a6` |
| 4 | BASSO | Due `always_comb` che scrivono ognuno la sua metà di un array, a una posizione che cambia dentro la metà: fermata falsa | `execute.py`, `assign`, ramo `ARRAYSEL` (`if self.logic`) | `findings/k10/a1` |
| 5 | BASSO | Un file con un `import "DPI-C"` mai chiamato: il traduttore va bene, il banco muore (`broken`) | `bench.py`, `_load_library` | `findings/k4/c1` |

**Quanto pesa il rilievo 1.** Il Verilator normale, quello di un cliente, è d'accordo con noi: è diverso solo `-O0`. Lo voto ALTO perché la regola del compito dice "due risposte di Verilator senza un avviso" e `-O0` è fra le versioni elencate.
Con le impostazioni normali del banco (`FRONT_PLAIN=1`) non si vede: serve `FRONT_PLAIN=all`.

---

## 1. ALTO: condizioni su 32 bit in un valore più largo, con `-O0`

`r1/mask64.sv` (la maschera più comune che ci sia):
```
module mask64(input clk, input [2:0] op, input [63:0] d, output logic [63:0] y); assign y = d & {32{op == 3'd2}}; endmodule
```
`FRONT_PLAIN=all python3 -I check.py mask64.sv mask64 - clk=2`
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0xc7c02668, Verilator 0xe1ec84d8c7c02668 (150 in all)
```
`r3/q2.sv`: `assign y0 = {a, 32'(-(a < b))}; assign y1 = {a, 32'(~(a < b))}; assign y2 = {a, {32{a < b}}};` -> 530 differenze: `a`, che sta nei bit 39-32, sparisce (`ours 0x7dffffffff, Verilator 0xffffffffff`).

Banco mio, tick su 300 in cui un'uscita è diversa da `-O0`:

| Circuito | normale | `-O3` | `--public-flat-rw -fno-life-post` | `--public-flat-rw` |
| --- | --- | --- | --- | --- |
| `r1/mask64` | 26 | 26 | 26 | 26 |
| `r1/mask_reg` (lo stesso dentro un registro) | 26 | 26 | 26 | 26 |
| `r1/sat33` (`{32{a > b}} + 33'(a)`) | 150 | 150 | 150 | 150 |
| `r3/q2` | 300 | 300 | 300 | 300 |

Le quattro versioni con le ottimizzazioni danno i nostri valori, `-O0` no.

**Perché il nostro valore è giusto.** Un `{32{x}}` ha 32 bit e nessun segno: in un contesto di 64 bit si allarga con zeri (IEEE 1800, 11.4.12 e 11.6). Nella concatenazione ogni pezzo tiene la sua larghezza, quindi `a` non può cambiare.

**Causa.** Con `-O0` il C++ resta `VL_EXTEND_QI(64,32, VL_REPLICATE_IOI(...))`, e `VL_REPLICATE_IOI(x)` è `-(x)`: con `x` di tipo `int` esce un `int` negativo, che allargato a 64 bit porta dentro gli uno. È la stessa famiglia che il traduttore conosce già per
`~(a != b) >> n` e per i confronti (`is_int`), ma mancano tre cose: `REPLICATE` dentro `is_int`; l'allargamento oltre 32 bit (`EXTEND`); la concatenazione (`CONCAT`). Per la prima mancano anche avvisi su forme già previste: `{32{a == b}} >> n` e `{32{a == b}} < {32{c == d}}` (`r1/maskshift`, `r1/maskcmp`).

**Quanto è facile trovarlo.** Con il mio generatore `w_int` (espressioni con confronti e piccoli elementi di array): 6 circuiti `unwarned` su 175 con `FRONT_PLAIN=all`, 0 su 80 con il Verilator di un cliente.

**Correzione provata** (`findings/correzioni_provate.diff`): `REPLICATE` di un `int` su 32 bit è un `int`; quando un valore così, con dentro un NOT, NEGATE, SUB o REPLICATE, si allarga oltre 32 bit esce un avviso. I circuiti sbagliati di `r1/` (`mask*`, `sat33`) e di `r2/`, e 5 dei 6 di `w_int` passano a "due risposte" con l'avviso.
**Non chiude tutto:** manca la concatenazione (`w_int_2060`, `r3/q1`, `r3/q2`), dove va messo lo stesso controllo sul pezzo di 32 bit. Un avviso di troppo l'ho visto: `r1/mask40` lo prende e lì le versioni sono d'accordo.

## 2. ALTO: tempo che cresce con il quadrato delle istanze

`time/chip8000.sv`: un modulo `prim_flop` come quello che si trova nei chip veri (un registro da 8 bit con clock e reset), un po' di logica, 8.000 istanze in tre livelli di gerarchia.
`python3 -I tools/tt.py findings/time/chip8000.sv` (solo la traduzione, senza banco):

| Istanze | Registri | Verilator di un cliente | Verilator con gli alberi | **Traduttore** |
| --- | --- | --- | --- | --- |
| 2.000 | 4.000 | 0,8 s | 11,7 s | 22,0 s |
| 4.000 | 8.000 | 2,7 s | 18,6 s | 54,2 s (103,7 s con la macchina più carica) |
| 8.000 | 16.000 | 14,6 s | 36,3 s | **223,6 s** |

La macchina era divisa con altri due lettori: i numeri valgono come ordine di grandezza. Da 4.000 a 8.000 il tempo cresce di 4 volte. Il piano (sezione "Verificato") dice "cresce un po' più che in proporzione", misurato su 64 PicoRV32: lì i registri sono 11.905 ma le istanze poche.
Conta il numero di istanze con un clock, non quello dei registri: `p1/many` (2.000 istanze, senza reset) fa lo stesso.

**Causa.** Ogni istanza ha la sua variabile `clk_i`, quindi il suo segnale in `self.senses`. `first_evaluation` chiede `fired` una volta per ogni segnale (`beginnings` ne restituisce uno alla volta), e `fired` ogni volta scorre tutti i processi. Con il misuratore, su `p1/many`: 2.005 chiamate a `fired`, 4 milioni di giri, 22 s su 43.

**Correzione provata** (stesso file): quando si chiede un segnale solo, guardare solo i processi che partono da lui. 8.000 istanze: da 223,6 s a 88,1 s; 4.000: da 54,2 (103,7 a macchina carica) a 45,0 s; 2.000: da 22,0 a 16,0 s.
Stesso numero di registri e operazioni in uscita (16.000 e 79.762 con 8.000 istanze), e stessi esiti sui 27 circuiti di `k2` e `k7`. Restano altri pezzi che crescono troppo: `find_levels` scorre tutti i processi per ogni segnale nello stesso modo.

## 3. BASSO: `specparam`

`module a5(input clk, input [7:0] a, output logic [7:0] y); specify specparam tpd = 1; (clk => y) = tpd; endspecify always_ff @(posedge clk) y <= a; endmodule`
-> `FERMATO: line 2: constant 1.0 is not a number of two values`. Senza `specparam`, con `(a *> y) = 3;`, passa (`k4/a3`). Verilator ne fa una variabile con la virgola con un valore iniziale, che nessuno legge. Un `localparam real` non letto passa (`k4/a7`).
Il piano parla di "costante con la virgola" fra le fermate, ma non di `specparam`, che sta in molte librerie di celle. Si può correggere saltando la dichiarazione di una variabile non fatta di bit che nessun altro nomina.

## 4. BASSO: array scritto a metà da due `always_comb`

`k10/a1.sv`: un processo scrive `m[0]`, `m[1]`, `m[{1'b0,i}]`, l'altro `m[2]`, `m[3]`, `m[{1'b1,i}]`.
-> `FERMATO: a1.m: bits 0 to 7 are driven by 2 processes`. Il messaggio non è vero: i bit 0-7 li scrive solo il primo. Lo stesso con `logic [3:0][7:0] m` (`a2`) e con due `always_ff` (`a3`) passa.
**Causa.** L'ultima correzione ha tolto `if self.logic` per i vettori, ma non per gli array (`first, last = (0, s.words()) if self.logic else ...`).

## 5. BASSO: `import "DPI-C"` mai chiamato

`k4/c1.sv`: `broken: OSError(... undefined symbol: foo)`. Nessun valore sbagliato: è il banco che non carica il modello. Meglio "senza riferimento".

---

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- 229 circuiti scritti a mano (alcuni Verilator li rifiuta) (`findings/k1`-`k10`, `p1`-`p3`, `r1`-`r3`), quasi tutti contro il Verilator normale e contro `-O0`: funzioni con effetti in ogni posto di un'istruzione, funzioni che restano funzioni in un'interfaccia o ricorsive, `initial` contro logica costante, vettori e array divisi fra processi, primitive e UDP, tre stati,
  struct e unioni, stream, enum, asserzioni con sequenze, clock derivati, porte di clock, latch, FIFO fra due clock, JTAG, SPI, cache, filtri. Nessun valore nostro sbagliato.
- Quattro generatori miei: `w_int` 255 circuiti (6 `unwarned`, il rilievo 1), `w_sub` 300 (celle collegate a caso), `w_fx` 310 (funzioni con effetti), `w_str` 60 (posizioni con una parte ferma): negli ultimi tre 0 diversi e 0 senza avviso.
- Generatori di altri, semi nuovi da 995.100.000 in su, con `FRONT_PLAIN=all`: `gz`, `gy2`, `pa_mix`, `rb_e` (70 l'uno), `expressions`, `n_wide`, `b_types`, `e_std`, `n_clk`, `gjump` (80 l'uno), `gx`, `gy` (22 l'uno): 0 diversi, 0 senza avviso, 0 guasti.
- Le correzioni della sesta lettura che ho provato a rompere e che tengono: funzioni con salti dentro `'{...}`, l'avviso `initial` contro logica che non cambia, colonne di una tabella (`strides`), parti di un vettore scritte a posizione variabile nella logica, `behind` con le tabelle riempite da un `initial`.
- Tempo su codice pesante ma con poche istanze (CRC su 512 bit, ordinamento, arbitro da 128, Keccak, FSM da 300 stati, registri 1.024 x 32 con reset): tutto sotto 6 s. Una tabella di 4.096 x 32 si ferma, come dice il piano.
- Un errore messo apposta non visto da `mutants.py` (seme 995300002, 1): guardato a mano, cambia solo un registro che vale sempre 5. Non è un difetto del giudice.

**NON verificato.**
- La lista intera dei casi noti e le corse lunghe (vietate dal compito); ChiBench dal posto 4.000 in poi (esame chiuso, mai aperto).
- I numeri delle corse su GitHub scritti nel piano: non li ho rifatti.
- Un chip vero con migliaia di istanze: il rilievo 2 è su un circuito scritto da me con quella forma.
- `mutants.py` più di pochi semi: la corsa è stata tagliata dal mio limite di tempo, quindi non ho un totale mio.
- Il tempo del banco (non della traduzione) su circuiti grandi: solo `p1/many`, 49 s in tutto con 2.000 istanze.
- Le correzioni provate non sono passate dalla lista dei casi noti.

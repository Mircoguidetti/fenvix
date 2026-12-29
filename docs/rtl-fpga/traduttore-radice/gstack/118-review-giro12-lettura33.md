> **Trentatreesima lettura del giro 12 (28/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4496ac3`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 239-247).

NON PULITO: 0 CRITICO, 4 ALTO, 0 MEDIO, 4 BASSO, 0 AVVISO

# Trentatreesima lettura, giro 12: skill gstack `review` completa (lettore A)

Codice letto: `e4496ac3`, contro `bb8dd1ea`, cartella `lab/rtl-fpga/traduttore-radice/front`. I circuiti stanno in `/tmp/rev_g33_a/findings/`, i programmi in `/tmp/rev_g33_a/tools/`.
Prima di ogni comando: `. /tmp/rev_g33_a/env.sh`.

**In breve.** Nel traduttore non ho trovato nessun valore sbagliato e nessuna doppia risposta senza avviso. I 4 ALTI sono tutti nel giudice (`bench.py`): 3 sono confronti che non prova mai (un errore passerebbe come "0 differenze"), 1 è un guasto nato con l'ultima modifica.

| # | Voto | Cosa | Nato con questo diff? | Prova |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Il giudice non prova le somme di tre o più pezzi (`a + b + c == 30`), né i bit alti di una somma o di una differenza (`(a+b+c+d) >> 2 == 1234`, `(a-b)[31:16] == K`): un confronto **perso** passa come "0 differenze" (causa 229 chiusa a metà) | no | `m6/sum3b`, `m6/sum4`, `m7/pkt`, `m7/reg3`, `m5/avg4`, `m5/phase`, `m5/neg` |
| 2 | **ALTO** | Il giudice non prova un conto dove lo stesso segnale compare due volte (`x*x == K`, `(x<<2) + x == K`, `x + (x>>1) == K`): confronto perso, "0 differenze" | no | `m8/sq1`, `sq2`, `sq4`, `tri`, `x5`; `m4/circle`, `square` |
| 3 | **ALTO** | Il giudice non prova il limite di `<` insieme a un'altra condizione che usa lo stesso segnale (`cnt == len - 1 && cnt < max`): `<` al posto di `<=` non si vede | no | `m3/burst`, `base`, `ring`, `timer`, `m2/gdiv` |
| 4 | **ALTO** (guasto; la forma è rara) | Il giudice si rompe su una divisione, o un resto, fra numeri di 1 bit con il segno | **sì** | `s3/c1`, `s3/c2`, `s11/k13` |
| 5 | BASSO | Avviso falso in scrittura su `v[a + b] <= s` e `v[~a] <= s` con `logic [0:15] v` e indice di 4 bit: in lettura è stato tolto (causa 235), in scrittura no | no, chiuso a metà | `s13/p2`, `p8`, `p9` |
| 6 | BASSO | Avviso falso su `m[i] <= d` con `m[-4:3]` e `i` di 3 bit con il segno: tutti i valori sono dentro | no | `s13/p6`, `s4/d6`, `s18/u4` |
| 7 | BASSO | Avviso falso su `if (f[1].i >= 0) m[f[1].i] <= d`: con `f.i` (non in un array) l'avviso non c'è, con un elemento sì | no, chiuso a metà | `s18/u1`, `u2`, contro `s4/d2` |
| 8 | BASSO | Il piano (sezione 4) e la causa 229 dicono che "somme di due cose che cambiano" e "più condizioni insieme" si provano: vale solo per una parte (rilievi 1, 2, 3) | no | come sopra |

I rilievi 1, 2 e 3 li ho rifatti anche con la versione di prima (`/tmp/rev_g33_a/base`, 19 sbagli): non li vedeva nemmeno quella, quindi non sono nati con questo diff.

## 1. ALTO: somme di più pezzi, e bit alti di una somma

```
module t(input clk, input [7:0] a, b, c, output logic hit);
  wire [9:0] s = a + b + c; always_ff @(posedge clk) hit <= s == 10'd30; endmodule
```
Sbaglio messo apposta nella nostra traduzione: il confronto è sempre falso, quindi `hit` resta 0. È lo stesso sbaglio che fa `blind.py` ("lost").

```
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/lost.py /tmp/rev_g33_a/tools/m7.txt pkt reg3
  NOT pkt   lost same lost eq        NOT reg3  lost same lost eq
FRONT_PLAIN=0 python3 /tmp/rev_g33_a/tools/lost.py /tmp/rev_g33_a/tools/m6.txt
  NOT sum4, sum4lt, sum3, sum3b, sum8  lost same
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/one.py /tmp/rev_g33_a/findings/m5/avg4.sv lost 0        150 ticks: same
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/one.py /tmp/rev_g33_a/findings/m5/avg4.sv lost 0 1500  1500 ticks: same
```
- `same` = "0 differenze". Il valore giusto è 1 quando la somma è 30 (10 + 10 + 10): lo sbaglio dà 0. Per `avg4`, con quattro ingressi a 1234, `(1234*4) >> 2 = 1234`: giusto 1, lo sbaglio dà 0.
- `pkt` è il controllo della lunghezza di un pacchetto (`ihl + tl + pl == 1500`), `reg3` la somma di tre campioni, `avg4` una media, `phase` un accumulatore di fase, `neg` i bit alti di `-a` e di `a - b`.
- Una somma di due pezzi intera (`sum2`) e l'indirizzo di pagina (`page`, `page4`, `diffhi`) si vedono. Con l'indirizzo calcolato (`m5/ea`, `m5/eacase`) il confronto perso si vede, ma il permesso di scrittura perso no: `we && ea[31:12] == K` senza `we` passa.
- **Causa** (`bench.py`). Riga 422: per `add`, `sub`, `mul` serve `not low`, cioè solo dal bit 0; altrimenti si arriva a riga 444 ("nobody knows here"). Riga 409: con una costante, se `low` non è 0 la domanda dà "impossibile". Riga 425 e `follows`: un lato prende un numero a caso su tutti i bit, e l'altro deve fare `valore - quello`: con pezzi allargati con degli zeri non ci riesce quasi mai.
- **Correzione provata su una mia copia** (`/tmp/rev_g33_a/tmp/x`, `diff` con `front/bench.py`): (a) se `low` non è 0 si chiede il nodo intero, con i bit sotto a caso: `return self.aim(i, 0, low + w, value << low | bit_a_caso, found)`; (b) per `add`, prima del numero a caso, si divide il valore: `x = randint(0, value)` da una parte e `value - x` dall'altra. Con le due righe `m5` e `m6` si vedono tutti (9 su 9 in `m6`). Non le ho provate sui casi noti.
- `blind.py` non lo vede: "three" ha 32 bit che ricominciano da capo, e nessuna forma prende i bit alti.

## 2. ALTO: lo stesso segnale due volte

```
module t(input clk, input [15:0] x, output logic h); wire [18:0] p = (x << 2) + x; always_ff @(posedge clk) h <= p == 19'd1235; endmodule
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/lost.py /tmp/rev_g33_a/tools/m8.txt
  NOT sq1, sq2, sq4, tri, x5  lost same
```
- Con `x = 247` è 1235: giusto `h = 1`, lo sbaglio dà 0 e il giudice dice "0 differenze". `sq1` è `x*x == 1522756` (1234 al quadrato), `sq2` `x*x + y*y == 25000000`.
- Al limite: `x*x < 1000000` con `<=` al posto di `<` (`m4/square`, con `x = 1000`) e `x*x + y*y <= 10000` (`m4/circle`, il punto dentro un cerchio) passano. In `m2/mulcmp` passa anche il confronto del cerchio perso del tutto.
- **Causa:** `follows` e `divided` danno un valore a un lato e chiedono l'altro all'altro lato: è lo stesso segnale, i due bisogni si contraddicono e la situazione si butta. `alike` risolve solo gli XOR. `climb` cambia un bit alla volta e si ferma prima.
- **Correzione possibile (non provata):** quando tutto quello che sta sotto è un segnale solo, cercare il valore per dimezzamenti (la maggior parte di questi conti cresce con `x`), oppure provare tutti i valori se sono al massimo 16 bit; per `mul` con i due lati uguali, la radice.

## 3. ALTO: il limite di un confronto insieme a un'altra condizione sullo stesso segnale

```
module t(input clk, input [15:0] cnt, len, max, input v, output logic last, output logic [15:0] n);
  always_ff @(posedge clk) if (v) begin last <= cnt == len - 1 && cnt < max; if (cnt == len - 1 && cnt < max) n <= n + 1; end endmodule
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/one.py /tmp/rev_g33_a/findings/m3/burst.sv limit 0        150 ticks: same | ult -> ule
FRONT_PLAIN=all python3 /tmp/rev_g33_a/tools/one.py /tmp/rev_g33_a/findings/m3/burst.sv limit 0 1500  1500 ticks: same | ult -> ule
```
- Con `cnt = 5, len = 6, max = 5`: 5 < 5 è falso, `last` deve essere 0; lo sbaglio dà 1.
- Uguale, `FRONT_PLAIN=all`: `base` (`addr == base + off && addr < top`), `ring` (`wp + 1 == rp && rp < depth`), `timer` (`c == cmp && cmp < per`), `gdiv` (`q*d + r == n && r < d`, il controllo di un divisore).
- Si vedono invece `a == b && a >= c`, `pa == pb && ta < tb` e i confronti che non hanno segnali in comune.
- **Causa:** `limits` prova il limite da solo e lascia la prima condizione a caso; `follow` (riga 587) mette la prima condizione vera, ma poi chiede il confronto solo **vero**: di `cnt < max` vero il limite è `max = cnt + 1`, e il caso `max = cnt`, dove `<` e `<=` sono diversi, non lo chiede nessuno. Le due situazioni fissano `cnt` a due numeri diversi e `scene` non le unisce.
- **Correzione provata sulla mia copia** (funzione `beside_limit`): in `follow`, per ogni `and`/`or`, chiedere i due lati **uguali** insieme all'altra condizione, nei due ordini. `burst`, `base`, `ring`, `timer`, `gdiv` si vedono tutti (da 17 a 121 differenze). Non provata sui casi noti né nel tempo.

## 4. ALTO: guasto del giudice con una divisione di 1 bit con il segno (nato con questo diff)

```
module t(input clk, input signed a, b, input [7:0] d, output logic [7:0] y); wire signed q = a / b;
  always_ff @(posedge clk) if (!q && d == 8'h5a) y <= d; endmodule
check.py s3/c1.sv:                        broken | ValueError('empty range in randrange(1, 1)') randrange < randint < divided:473
la versione di prima (/tmp/rev_g33_a/base): 0 differenze (1 registers, 0 memories, 7 operations, 100% of the bits moved)
```
- **Causa:** `bench.py:473`. Con `divs` e `mods` di 1 bit `top` è 1, `most` è 0 e `chance.randint(1, 0)` si rompe.
- **Correzione provata:** `max(1, min(most, 1 << k))`: `c1` torna uguale e lo sbaglio messo apposta si vede.
- Detto chiaro: la forma è rara e il guasto **si vede** (esito `broken`), non dà un valore sbagliato. Il voto è ALTO solo perché la regola mette lì i guasti.
- Ho cercato altri guasti in `Aims` con 4.380 circuiti a caso scritti direttamente in FNX-IR (`tools/aimsfuzz.py`, tutte le operazioni, 1-100 bit): esce solo questo.

## 5-7. BASSI: avvisi falsi

- `v[a + b] <= s` con `[0:15] v` e `a`, `b` di 4 bit: la somma ha 4 bit per lo standard, quindi è sempre dentro. Tutti i Verilator, noi e Icarus uguali. La regola nuova (`whole_turns` in `standard.py`) guarda solo le letture. Il valore è giusto.
- `m[-4:3]` con un indice di 3 bit con il segno: va da -4 a 3, sempre dentro. Icarus uguale. L'avviso conta come se l'array partisse da 0. Il piano parla solo dell'array che parte da 0.
- `f[1].i >= 0`, poi `m[f[1].i] <= d`: `execute.py`, la riga nuova accetta solo `here["type"] == "VARREF"`.

## Cosa ho verificato / cosa NON ho verificato

**Skill `review`.** Diff letto tutto per i file di `front/`; passata "cross-cutting" (l'unica che la skill ha oggi: `review/specialists` contiene solo quella) fatta da me, senza altri agenti. Controllo delle prove allentate (`gstack-gate-diff`): in `known.tsv` una sola riga cambiata, `c100.sv` da "same" a "two answers"; rifatta: la differenza ha l'avviso giusto (lettura oltre la fine), è il giudice nuovo che ora la vede. `Gate edits: none`.
Pre-Landing Review: 8 issues (4 critical per la skill, gli ALTI; 4 informational). Saltato: richiesta di unione, `git fetch`, registro di gstack, correzioni sul posto (è una lettura), seconda voce Codex (non installato, e non si avviano altri agenti).

**Circuiti:** 372 scritti a mano (`tools/s1.txt` ... `s19.txt`, di cui 54 giudicati due volte) e 684 a caso con tre generatori nuovi (`gen_a`, espressioni di ogni larghezza fino a 200 bit: 341; `gen_b`, moduli, latch, memorie, due clock: 177; `gen_c`, processi che partono dalla logica: 166), tutti con `FRONT_PLAIN=all`. Più 6 circuiti grandi e 25 della prova `given`.
90 circuiti di `gen_a` e circa 180 di quelli a mano confrontati anche con Icarus. 102 circuiti con uno sbaglio messo apposta (`m1` ... `m8`, `slk`), circa 750 sbagli.
Esiti: uguali, oppure due risposte con l'avviso, oppure fermate con un messaggio, oppure file che Verilator stesso rifiuta (una decina); `broken` solo per il rilievo 4; nessun `different`, `unwarned` o `slow`.
Fermate su forme rare che nel piano non ho trovato scritte con queste parole, non contate: una dichiarazione che legge una variabile dichiarata dopo, o dentro un'istanza (`logic [7:0] r = u.z;`): "reads t.u.z before it has a value" (`s10/j5`, `j6`, `j7`, `j8`).

**Cosa ho provato apposta sul diff:** `shared_starts` (porte intere, a pezzi, concatenate, attraverso più livelli, interfacce, `package`, array, struct, predefiniti collegati a costanti e registri, latch), `driven_twice`, `early_numbers`, `hasty` e i processi che partono dalla logica, `decides` (54 forme accanto a una divisione per 0: avviso sempre presente), `signed_bits`, `whole_turns`, `dropped`, `item`, `kept_sign`. Nessun valore nostro sbagliato, nessun avviso che manca.
**Tempo:** 16 circuiti da 200 a 800 pezzi, vecchio e nuovo a confronto: nessuno peggiora (da 0,1 a 5 s la traduzione, fino a 15 s il giudizio). Un core RISC-V, una cache a 4 vie, un router, SHA-256, AES, una coda di 16 istruzioni: tutti uguali, da 3 a 13 s.
**Limiti di Verilator e nostri:** `test_bounds.py` 2.500 grafi, 28.392 espressioni, 0 sbagliate.
**Icarus:** le 9 differenze senza avviso le ho guardate: il segno perso di un campo di `struct`, `$countones` di un confronto (dà 2 o 4 invece di 1), un `case` con un segnale con il segno e una voce senza, un valore letto oltre la fine: errori o scelte di Icarus. Una (`s6/f15`, `always @(a + b)`) è un valore di passaggio: al tick 66 `a` e `b` passano da 8, 14 a 4, 2 e la somma a 4 bit resta 6; il piano lo scrive nella sezione 3.

**Non ho verificato:** `blind.py`, `starts.py`, `table.py`, `known.py`, `standard_check.py`, `mutants.py` per intero; le correzioni proposte sui casi noti; le doppie risposte con più di due clock; circuiti con più di 10.000 operazioni. Uno sbaglio che si vede solo ogni tanto non l'ho contato fra i rilievi (`m2/icgcnt`, `m2/bcd`, `m3/burstreg`, `m4/lzc`).

> **Venticinquesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `d2de953d`. I rilievi sono corretti dopo questa lettura. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass25/reviewer_c/`, righe con il valore giusto in `casi/tables/r25_c.txt`.

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 2 BASSO

# Lettura 25, giro 12: lettore C (tabella "regola per posto")

Codice letto: `d2de953d` (base `e4ce104d`). Circuiti in `/tmp/rev_g25_c/findings/`, programmi in `/tmp/rev_g25_c/tools/`. Prima di ogni comando: `. /tmp/rev_g25_c/env.sh`.
- `FRONT_PLAIN=all python3 -I check.py FILE top - [clk=2]`
- `python3 -I tools/vq.py FILE top "a=10 b=3" uscite...`: quattro Verilator (normale, -O0, -O3, --public-flat-rw).
- `python3 -I table.py findings/NOME.txt -v`: una forma per riga, `y` la forma, `e` il valore giusto.

In F1, F2, F3 e F5 noi diamo lo stesso valore di Verilator, `check.py` dice `0 differenze` e **manca l'avviso** (regola R5). Nessun valore diverso da Verilator trovato.

| n | voto | cosa | circuiti | riga di `front/standard.py` | nuovo? |
|---|---|---|---|---|---|
| F1 | ALTO | `enum` senza segno con un valore fatto da numeri con il segno: `enum logic [15:0] {TRIG = 256 + OFS / 4}` con `OFS = -64` vale 40f0, non 240 | `en2.sv`, `en.txt`, `ev.txt` | 531 (`enums`) | sì: regola nuova, chiusa a metà |
| F2 | ALTO | `x ** 2` con il segno in una somma senza segno, quando la somma è dentro `$signed(...)`, `int'(...)`, `signed'(...)` | `pw2.sv`, `pw.sv`, `g3p.txt` | condizione di `POWER` in `against` (`positive(t.wide, n)`) | no |
| F3 | ALTO | un ciclo che scrive oltre la fine dell'elemento **0** di un vettore a più dimensioni (`lane[0][k]`, `z[0].v[k]`): nessun avviso; con `lane[1][k]` c'è | `f0.sv`, `f1.sv`, `lp.txt`, `mm.txt` | `fields` (`base`), `execute.py` `outside` | sì: regola nuova, chiusa a metà |
| F4 | ALTO | tempo: 4.000 `defparam` (netlist di sintesi con LUT) = 109 s solo di `against`; con `#(...)` 7,6 s. Cresce con il quadrato | `tdef500..4000.sv`, `tdefp*.sv` | 674 (`at_parameters`) | no |
| F5 | MEDIO | due posti dove si calcola prima del circuito non passano da `constant()`: `let` e la misura dei pezzi in `{<<N{x}}` | `let2.sv`, `let.txt`, `ss.txt`, `g2.txt` (posti `lett`, `strm`) | 245 e 296 (`constant`, `SIZES`) | no |
| F6 | BASSO | 18 righe di `casi/tables/cm.txt` (posto `clsp`) non possono fallire: l'avviso che le salva parla d'altro | `clsp.txt` | `table.py`, `cm.txt` | sì |
| F7 | BASSO | `LEGGIMI.md` riga 24 dice che una riga delle tabelle è `forma ~ valore giusto`: il formato è `prima ||| dentro`, con `assign y` e `assign e` | - | `LEGGIMI.md` 24 | sì |

## F1. `enum` senza segno, numeri con il segno (ALTO)

```systemverilog
localparam int CENTRE = 256, OFS = -64;
localparam logic signed [7:0] TRIM = -100;
typedef enum logic [15:0] {TRIG = CENTRE + OFS / 4, LAST = CENTRE} th_t;   // 240
typedef enum logic [7:0]  {T1 = TRIM >>> 2} t_t;                            // e7, stessa larghezza
typedef enum logic [15:0] {T2 = TRIM + 200} u_t;                            // 100
```
- `check.py en2.sv`: `0 differenze`, nessuna NOTE.
- `vq.py en2.sv top "cnt=f0" c d e g ok`: tutti e quattro `c=40f0 d=27 e=e7 g=164`. Giusto: `c=f0 d=e7 g=64` (esadecimale).
- `other_simulator.py`: `DIFF c: Icarus f0, ours 40f0; d: Icarus e7, ours 27; g: Icarus 64, ours 164`.
- **Perché il giusto è quello:** il valore si calcola da solo, con il suo segno, e poi va nel tipo dell'`enum`. 256 + (-64)/4 = 240 sta in 16 bit. Verilator si contraddice: `8'(TRIM >>> 2)` (uscita `e`) è giusto. La soglia di un contatore è sbagliata.
- Attenzione: se il risultato è negativo e più largo dell'`enum` (`-100 / 4` come `int` in 8 bit) lo standard dice che è un errore, e Icarus rifiuta. Quei casi (`en1.sv`, righe 1-3 di `en.txt`) non li conto come prova. Contano quelli positivi (righe 0, 11-13, 15-18) e quelli di pari larghezza (4, 6, 7).
- **Causa:** `enums` rifà il conto di Verilator con `worth(x, to, s)`, cioè ancora con il segno. Verilator lo fa con il tipo dell'`enum`, quindi senza. E con larghezze uguali dice subito `bad = False`.
- **Correzione provata** (`findings/prova_correzioni.diff`): `elif w == to and (sign or s is False): bad = False`, altrimenti `b = worth(x, to, s if sign else False)` e confronto diretto. `en.txt` ed `ev.txt`: tutti con l'avviso (2 di troppo in `ev.txt`).

## F2. Potenza dentro una conversione con il segno (ALTO)

```systemverilog
acc <= $signed(base + x ** 2);     // base: 16 bit senza segno, x: 8 bit con il segno
z   <= int'(base + x ** 2);
```
- `check.py pw2.sv`: `0 differenze`, nessuna NOTE. La stessa somma senza `$signed` ha l'avviso (`pw.sv`: NOTE solo sulla riga 5, le righe 2, 3 e 4 no).
- `vq.py`: con x = -3 e base = 0 tutti e quattro `acc=9 z=9`; giusto `fa09`. Icarus: `DIFF acc: a143, ours 8f43`.
- **Perché il giusto è quello:** in `base + ...` un operando non ha segno, quindi nemmeno `x` ce l'ha (11.8.1): 253 * 253 = fa09. La conversione di fuori non cambia quello che c'è dentro. È la regola `POWER` già scritta.
- **Dove:** `g3.txt`, 32 modi di avvolgere 52 forme in 4 posti: solo la potenza perde l'avviso, in 12 modi con il segno (144 righe). Tutte le altre regole tengono. Vale anche per `if ($signed(...) == ...)`, `case`, valori iniziali (`g2.txt`, forma 6).
- **Causa:** la condizione chiede se la somma ha il segno (`positive(t.wide, n)`) nell'albero dopo `width`; lì `$signed` lo ha già scritto sulla somma stessa.
- **Correzione provata:** chiedere che il segno ce l'abbiano tutti gli operandi. 384 righe su 384 con l'avviso; `a1`, `pm`, `d1` di `casi/tables/` identiche.

## F3. Elemento 0 scritto oltre la fine in un ciclo (ALTO)

```systemverilog
logic [2:0][4:0] lane;
always_ff @(posedge clk) for (int k = 0; k < 8; k++) lane[0][k] <= a[k];   // lane[0] ha 5 bit
```
- `check.py f0.sv`: `0 differenze`, nessuna NOTE. `f1.sv` (uguale, ma `lane[1][k]`): NOTE "bits that may be written past the end of a field...".
- `vq.py f0.sv top "clk=0 a=ff;clk=1 a=ff" z e`: tutti e quattro `z=ff e=1f`: i bit 5-7 finiscono in `lane[1]`. Giusto 1f: per lo standard una scrittura a un indice che non c'è non fa niente (è quello che dice l'avviso stesso). Icarus qui fa come Verilator, quindi non è un testimone.
- **Dove manca:** `z[0][k]`, `z.v[0][k]`, `z[0].v[k]`, `z[1][0][k]` con array, `^=`, `|=` con `+:`, dentro un `task`; e in lettura (`y[k] = z[0][k]`). Con un indice che cambia (`z[0][n]`) o con l'elemento anche lui da un ciclo l'avviso c'è.
- **Causa:** in `fields` l'inizio dell'elemento si legge con `number(f["lsbp"][0])`, che è `None` perché nell'albero `width` c'è ancora un conto (5 * 0). In `outside`, con `base` a `None`, se la posizione è una somma la si divide; con l'elemento 0 la somma non c'è, la posizione è un numero, e la riga `elif g.value(at) is not None: continue` passa oltre.
- **Correzione provata:** calcolare `base` con `span` (se il più piccolo e il più grande sono uguali). `lp.txt`: 19 su 19 con l'avviso.

## F4. `defparam`: minuti (ALTO)

Netlist di LUT, come la scrivono i programmi di sintesi: `defparam u7.INIT = 16'h...;  LUT4 u7(...)`.

| LUT | `against` con `defparam` | `against` con `#(.INIT(...))` |
|---|---|---|
| 500 | 1,6 s | 0,5 s |
| 1.000 | 5,3 s | 1,0 s |
| 2.000 | 30,5 s | non misurato |
| 4.000 | **108,8 s** | 7,6 s |

- Comando: `python3 -I tools/tm.py findings/tdef4000.sv top`. Il resto della traduzione prende 13 s, Verilator 26 s. Le misure da 2.000 in su sono con un altro processo mio acceso.
- **Causa** (`tools/prof.py`, 1.000 LUT): 6,0 s su 8,6 in `at_parameters`: per ogni `defparam` scorre tutti i nodi (`{x["modp"] for x in first if x["type"] == "CELL" and ...}`), e lo rifà per ogni regola che la chiama.
- **Correzione (non provata):** un dizionario nome → istanze fatto una volta sola. Aggiungere la famiglia a `scale.py`, che non ha `defparam`. Lo stesso vale per i riferimenti a una `class` con parametri (0,1 s con 100, 0,9 s con 400: poco, ma cresce uguale).

## F5. `let` e `{<<N{x}}` (MEDIO)

```systemverilog
localparam logic signed [3:0] K = 2;
let near(x) = x inside {[-4:4]};
localparam int W = near(K) ? 3 : 6;      // noi e i quattro Verilator: 6, giusto 3, nessuna NOTE
```
- Lo stesso `inside` scritto direttamente nel `localparam` ha l'avviso.
- `{<<(8'(A2 >> 4) == 8'h30 ? 4 : 8){a}}` con `A2 = 32'h01020304`: y = 6401, giusto 4610, nessuna NOTE; con il numero in un `localparam` prima, l'avviso c'è (`ss.txt`, righe 0 e 1).
- `CONSEGNA.md`, causa 140: "Ora passano tutti da un posto solo (`constant()`)": non è vero per questi due.
- MEDIO perché sono forme rare in un chip.
- **Correzione (non provata):** la misura dei pezzi di `STREAML`/`STREAMR` in `SIZES`; per `let`, il corpo tra le espressioni calcolate prima.

## F6. Righe che non possono fallire (BASSO)

`table.py` conta "noted" con **un avviso qualsiasi** sulla riga. In `cm.txt`, posto `clsp`, la `class` si chiama `k` in tutte le righe (non `k@`): Verilator usa la prima per tutte, e l'avviso giusto esce solo sulla riga 0. 18 righe hanno solo "two classes with parameters that have the same name". Con `k@` (`clsp.txt`) le regole ci sono davvero: oggi il traduttore è giusto, è la prova che non guarda.
Correzione: `k@` nelle 23 righe, e in `table.py` l'avviso atteso scritto accanto alla riga.

## Tabella regola per posto (quello che ho provato io)

| tabella | righe | cosa | senza avviso veri |
|---|---|---|---|
| `g1.txt` | 2.276 | 30 forme in 76 posti mentre il circuito gira (porte, array di istanze, `let`, elenchi, `case`, indici, cicli, interfacce...) | solo F2 |
| `g2.txt` | 1.597 | 24 forme in 68 posti calcolati prima (package, class, interfacce, `enum`, `generate`, misure, valori per difetto...) | F2, F5 |
| `g3.txt` | 6.656 | 52 forme in 32 modi di avvolgerle | F2 |
| `g4.txt`, `g8.txt` | 355 | scritture e letture oltre un campo; funzioni che restano funzioni; `initial` | F3 |
| `g5.txt` | 542 | 29 modi di scrivere `1'('1)` in 20 posti | 0 |
| `g6.txt` | 1.176 | 24 vettori a più dimensioni, 17 conversioni | 0 |
| `g7.txt` | 263 | le forme dentro una macro | 0 |
| `g9.txt` | 324 | 18 parametri dati in 19 modi (`bind`, `extends`, `defparam`, interfacce, class...) | 0 |

## Cosa ho verificato / cosa NON ho verificato

**Verificato** (circa 13.400 circuiti, quasi tutti in tabelle):
- Le quattro prove ALTO con `check.py`; F1, F2 e F3 anche con quattro Verilator e Icarus.
- Le 5.311 righe di `casi/tables/`: 0 "MISSING", 473 rifiutate, 988 avvisi di troppo, come dice `CONSEGNA.md`.
- `by_value/constants.py` (100 semi, 40 con `EXTRA=1`), `functions.py` (30), `standard_check.py` `name`, `place`, `truth` (12 semi in tutto): 0 senza avviso.
- 14 circuiti con variabili locali che tengono il valore: uguali a Verilator, e a Icarus dove Icarus li accetta (in `s10.sv` sbaglia Icarus).
- Tempi di 7 famiglie nuove, 300 e 1.200 pezzi: tutte sotto 3 s.
- **Rilievi che ho buttato:** `int'(B + 16'(O >>> 2))` sembrava sbagliato, ma il conto dentro `int'` si fa su 32 bit e il riporto c'è (anche Icarus); `$signed('1)`; letture oltre la fine che ricominciano da capo con misure potenza di 2 (scritte nella sezione 3 del piano).

**NON verificato:**
- Le correzioni di F1, F2 e F3 le ho provate solo sulle mie tabelle e su `a1`, `pm`, `d1`: non sui casi noti né sulle altre tabelle. La copia del repo è tornata com'era.
- Il giudice (`bench.py`), l'ordine dei processi e i clock: guardati pochissimo.
- `mutants.py`, `known.py`, `variants.py`, `past_end.py`, `scale.py`, `fuzz.py`: non lanciati.
- Moduli in più file, `-G`, `include` dentro un modulo.

> **Quarantesima lettura del giro 12 (29/12/2026): questo lettore da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/140`, `gstack/141`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `40fe3a20`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 320-326).

PULITO: 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI, 4 AVVISI

# Lettura 40, lettore A (skill `review` di gstack, giro completo) — diff `9dc934da..HEAD` (40fe3a20)

Nessun valore nostro diverso da Verilator senza avviso, nessuno sbaglio messo apposta che il giudice abbia scusato. I quattro AVVISI sono indici dove lo standard dà un altro valore e noi facciamo come Verilator senza dirlo. Un solo rilievo (BASSO 1) è una cosa che prima passava e ora si ferma.

| Voto | Dove | Cosa | Nato con questo diff? |
| --- | --- | --- | --- |
| AVVISO 1 | `position.py:203`, `falls` | `v[31 - (a + b)]` con `longint a` e un `[0:31]`: manca l'avviso quando il sorgente ha già lo stesso numero che Verilator aggiunge per la posizione | chiusa a metà la causa 315 (prima mancava anche `v[30 - (a+b)]`) |
| AVVISO 2 | `position.py:168`, `tried` | `v[e - a]` con `int a` ed `e` di 3 bit con segno in un `[1:16]`: c'è solo l'avviso generico "past the end", non quello giusto | no |
| AVVISO 3 | `execute.py:474` `wraps` / `standard.fitting` | scrittura `x[$signed(3'(m))]`: nessun avviso; con `$signed(m[2:0])` o `3'(m)` c'è | no |
| AVVISO 4 | `standard.py`, avviso sulle letture a un numero | `v[f*STRIDE + 15 +: 2]` con `STRIDE = 0` in un `[15:0]`: l'indice diventa un numero solo dopo le semplificazioni di Verilator, e la lettura a metà fuori non ha avviso | no |
| BASSO 1 | `netlist.py:1284` e `:1316` | array di latch con più di 16.384 parole da 1-3 bit: prima si traduceva, ora "a loop of logic without a register" | sì |
| BASSO 2 | `PIANO.md:141`, `CONSEGNA.md` causa 314 | "parole per i posti che le **leggono** con un indice": il codice conta i posti che le **scrivono** | sì |
| BASSO 3 | `standard.py`, `span` | avviso falso su `y[g & e] = 1` con `e` stretto con segno e `g` senza segno | sì |
| BASSO 4 | `standard.py`, avviso sulle potenze | avviso falso su `y + 16'(x ** 2)` con `x` con segno | no |
| BASSO 5 | `position.py:203` | `v[(a - 40'd1) +: 4]` in un `[16:1]`: manca l'avviso giusto (parte fuori dal lato basso), c'è quello generico. Stessa causa dell'AVVISO 1; con `- 40'd2` c'è | chiusa a metà |

I comandi partono da `front/`. I circuiti sono in `findings/`.

## AVVISO 1 — `v[31 - (a + b)]` con un indice di più di 32 bit
- Circuito `avviso2_minus.sv`, `w8`: `input longint a; input logic signed [2:0] b; input logic [31:0] d; wire [0:31] v = d; wire signed [63:0] i = 31 - (a+b); y = v[31 - (a+b)]; z = v[i]`.
- `a=12`, `b=-1`: indice 20, `v[20]` è `d[11]`, cioè 1. `python3 -I tools/val.py avviso2_minus.sv:w8 a=12 b=7 d=0x800 -O0` (e `-O3`): `y=0 z=1 o=14` (esadecimale). `y` e `z` sono la stessa lettura; giusto è 1.
- `python3 -I check.py findings/avviso2_minus.sv w8 -` → `0 differenze (... proved for all the states)`, nessun NOTE. Con `30 - (a+b)` (`findings/a/w1.sv`, `w7`) l'avviso c'è.
- Causa: la riga nuova che riconosce `64'd7 - a` "scritto così" guarda se nel sorgente c'è un numero uguale. Se l'indice del sorgente ha per caso lo stesso numero (31 per `[0:31]`, 1 per `[16:1]`), prende la correzione di Verilator per una cosa scritta dall'utente.
- Correzione provata in una copia: chiedere anche che i due numeri abbiano lo stesso posto nel testo (`own[x][0]["loc"] == c["loc"]`). `w8` e il BASSO 5 (`avviso1_wide_constant.sv`, `x1`) hanno l'avviso; `64'd7 - a` (`x2`, `x3`) resta senza.

## AVVISO 2 — `v[e - a]`
- Circuito `avviso2_minus.sv`, `s1` / `s2`: `input logic signed [2:0] e, input int a, input logic [15:0] d; wire [1:16] v = d; y = v[e - a]`.
- `e=-1`, `a=-3`: indice 2, dentro. `val.py ... e=7 a=0xfffffffd d=0x4000`: `y=0 z=1 o=2` con `-O0` e con `-O3`; `z` è la stessa lettura con l'indice messo prima in un filo. Icarus 12: `y at tick 56: Icarus 1, ours 0`.
- Il giudice dice solo `NOTE line 2: bits that may be read past the end of a vector`, che parla di un'altra cosa (qui il bit è dentro). `v[e + a]` ha l'avviso giusto.
- Causa: con 32 bit o più gli indici si provano a campione, e fra i posti fissi ci sono 0-3 ma dei negativi piccoli solo -1. Correzione provata: aggiungere gli ultimi 20 valori (`*range(max(0, n - 20), n)`); `s2` ha l'avviso, e dei semi 105, 128, 132, 133 di `tools/idx.py` nessuno resta senza.

## AVVISO 3 — `x[$signed(3'(m))] = 1`
- Circuito `avviso3_signed_cast_write.sv`, `n1`: array di 5, `if (m >= 0 && m <= 4) x[$signed(3'(m))] = 1`, `m` da 4 bit con segno.
- `m=4`: `3'(m)` è `3'b100` con segno, cioè -4: fuori dall'array, lo standard non scrive niente. Verilator (`-O0`, `-O3`) e noi scriviamo `x[4]`: `y=10`. `FRONT_PLAIN=all check.py`: 0 differenze, nessun NOTE. `n2`-`n6`, la stessa cosa scritta in altri modi, hanno tutti l'avviso. Icarus non legge il circuito.
- Correzione possibile (non provata): in `standard.fitting` passare attraverso `SIGNED` fino al cast.

## AVVISO 4 — un indice che diventa un numero
- Circuito `avviso4_index_becomes_number.sv`, `k1`: `localparam int STRIDE = 0; wire [15:0] v = d[15:0]; y = v[f*STRIDE + 15 +: 2]`; `z4`: lo stesso con `(f - f) + 15`.
- `f=0`, `d=0x8000`: il bit 15 è dentro e vale 1, quindi `y[0]` è 1 (l'altro è x). Verilator con `-O0`, `-O3` e `--public-flat-rw`, e noi: `y=0`. Icarus 12: `beside x ... y at tick 1: Icarus x1, ours 0`.
- `FRONT_PLAIN=all check.py`: 0 differenze, nessun NOTE. Se il sorgente scrive proprio `v[15 +: 2]` l'avviso c'è.
- Correzione possibile (non provata): dare l'avviso anche quando l'indice è un numero nell'ultimo albero e non lo era nel sorgente.

## BASSO 1 — array di latch grandi
- `basso1_latch_array_16k.sv`, `l2`: `logic m[16400]; always_latch if (!clk) m[5] = d; always_ff @(posedge clk) q <= m[5];`
- Codice vecchio: `0 differenze (... proved for all the states)`. Codice nuovo: `FERMATO: l2.m: a loop of logic without a register`. Uguale per `l4`, `l5`.
- Causa: il limite è passato da bit (65.536) a parole (16.384), e un array da 16.385 a 65.536 bit di parole strette ora resta fuori da `find_latches` e da `differs`. Si vede (si ferma), ed è raro. Correzione: saltare solo se sono superati tutti e due i limiti, come già in `moment.py:143`.

## BASSO 2 — il documento dice "leggono", il codice conta le scritture
- `basso_doc_choices.sv`: `b6`, 4.097 parole lette con un indice in 70 posti (286.790, sopra 262.144) si traduce; `b9`, scritte con un indice in 70 posti e lette una volta sola, si ferma: `written in too many ways`. `moment.py:13` lo dice giusto.

## BASSO 3 e 4 — avvisi falsi
- `basso3_false_notes.sv`, `f1`: `y[g & e] = 1`, `g` da 16 bit senza segno, `e` da 3 bit con segno, `y` da 16. L'espressione è senza segno, quindi `e` vale al massimo 7: mai fuori. Avviso nuovo, il codice vecchio non lo dava. Icarus: uguale.
- `f2`: `y + 16'(x ** 2)`: dentro il cast l'espressione è da sola e tiene il segno. Icarus: uguale. L'avviso c'era anche prima.

## Cosa ho verificato / cosa NON ho verificato
- Le parti nuove del diff, una per una:
  - `misread.py` e le scuse del giudice: 100 prove con gli sbagli del programma (25 circuiti, seme 40140) e 160 con sbagli miei che lui non ha (indice spostato di uno, indice messo a 0, condizione sempre vera, `<=` letto come `=`, segno aggiunto, `~` perso, segnale perso dalla lista, bersaglio scambiato; `tools/misread2.py`) su 40 circuiti noti con due risposte, più 88 su letture oltre la fine e 30 su circuiti "partial". Nessuno `EXCUSED`; 9 sbagli chiamati `unwarned` o `no witness`, che contano come falliti.
  - `in_other_bits`: 17 circuiti a mano e circa 100 blocchi `always_comb` a caso confrontati con Icarus (altri 56 si fermano): nessun `DIFF`.
  - `position.py` / `standard.py`: circa 4.000 indici in lettura (`tools/idx.py`, semi 100-219) e 2.400 in scrittura con cast (`tools/idw.py`, `idw2.py`), con il valore dello standard calcolato dal programma: 10 letture e 1 scrittura senza l'avviso giusto, tutte delle famiglie dei quattro AVVISI. Sui semi rifatti con il codice vecchio nessun avviso vero perso (2 mancanti contro 6), e gli avvisi falsi sulle scritture sono circa la metà.
  - avvisi interi vecchio contro nuovo su 200 circuiti a caso e 150 noti: 18 diversi. Gli avvisi persi che ho guardato (`m_idx` 1 e 12, `soc32_v`) erano falsi; quelli del gruppo `ke` non li ho controllati uno per uno, ma la prova a caso sulle scritture copre la stessa regola.
  - array di registri grandi: 12 forme (reset, byte enable, 64 banchi, valori iniziali, griglia metà registro e metà filo, due clock, latch 80 x 1.024, 8 porte di scrittura): si traducono in 0,3-13 s (24 s con 70 porte di lettura). Quelle giudicate per intero (`b1`, `b4`, `b8`, `g1`-`g5`): 0 differenze. Un banco di 480 x 256 con reset e byte enable costa al giudice 3 minuti a macchina carica, con 8 parti su 485 dimostrate, e il testo lo dice; 256 x 256 è uguale nel codice vecchio.
  - `initial` con `<=` e scritture a pezzi, clock cercati da soli con variabili divise: 12 circuiti, 0 differenze (due divisori di clock in un vettore si fermano, scritto nella sezione 3).
- Pezzi di chip AI scritti a mano (griglia di MAC con struct, bfloat16 e fp16, requantizzazione, softmax a tabella, crossbar, arbitri, FIFO con interfacce e con due clock, memorie a banchi, ring, sort, CRC, vettori fino a 4.096 bit): 26 circuiti, 0 differenze. Uno (compattatore di 64 corsie) e un'uscita dell'ALU con divisione non sono dimostrati, e il testo lo dice.
- `unseen.py` su 7 di questi: nessun `NOT SEEN`. `fuzz.py` con tutti i modelli: 148 circuiti (`beyond`, `m_idx`, `zf_wires`, `ze_forms`, `ze_ai`, `ze_acc`, `s_wide`, `zc_x`): 138 uguali, 8 con due risposte e l'avviso, 2 fermati.
- Attese cambiate in `known.tsv`: guardate `t1a` e `case_274800339`, rifatte: l'esito nuovo è giusto (la seconda dà lo stesso anche con il codice vecchio).
- NON verificato: `test_proof.py`, `blind.py`, `scale.py`, `table.py`, `standard_check.py` non li ho lanciati; le correzioni degli AVVISI 3 e 4; nessun file di ChiBench.
- Skill `review`: passi 1, 3, 4 (lettura trasversale fatta da me, unico specialista della skill: `cross-cutting.md`) e 5 in sola lettura. Gate edits: none (`gstack-gate-diff` ha letto 16 blocchi su 50, tutte segnalazioni di stile `noqa`; gli altri blocchi del diff li ho letti a mano). Saltati: preambolo con telemetria, `gh`, secondo modello (non posso lanciare altri agenti), `gstack-review-precision` e `gstack-review-log`, push.
- I file del traduttore nella copia sono com'erano; le correzioni provate stanno in `front_n/`, una copia a parte.

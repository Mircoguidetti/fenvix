> **Trentanovesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `9dc934da`. I rilievi sono corretti dopo questa lettura, o scritti come limiti (`CONSEGNA.md`, cause 310-318).

NON PULITO: 0 CRITICI, 1 ALTO, 1 MEDIO, 7 BASSI, 1 AVVISO

# Lettura 39, lettore A (skill `review` di gstack, giro completo) — diff `e9593939..HEAD` (9dc934da)

Nessun valore nostro diverso da Verilator, e nessuno sbaglio messo apposta che il giudice abbia lasciato passare. I due rilievi principali sono nel codice nuovo.

| Voto | Dove | Cosa | Nato con questo diff? |
| --- | --- | --- | --- |
| ALTO 1 | `position.py:174` | `OverflowError`: il traduttore si rompe su `en ? v[4'(head - tail)] : 0` con `head` e `tail` da 63 bit in su | sì (prima: 0 differenze) |
| MEDIO 1 | `netlist.py:2405` `clocks_of` | se nessuno dà il clock, i circuiti che `mixed.py` sa dividere si fermano ancora, appena c'è un reset asincrono e un filo da 1 bit fatto con la variabile | sì (la divisione vale solo con il clock dato) |
| AVVISO 1 | `position.py`, `falls` | `v[a + b]` con `longint a` e `b` stretto con segno in un `[0:31]`: lo standard dà 1, tutti i Verilator e noi 0, nessun avviso. Con `int a` l'avviso c'è | no |
| BASSO 1 | `position.py:226-227` | avviso falso su `cnt == 8 ? v[cnt +: 4] : 0` quando `cnt` ha 16 o 32 bit | sì |
| BASSO 2 | `netlist.py:301`, `in_other_bits` | avviso falso "reads before, in the text" su `s.rdy = r \| ~s.v; s.fire = v & s.rdy;` (campi diversi di uno struct) | no, ma ora ci arrivano anche gli struct metà registro |
| BASSO 3 | `proof.py` | una variabile divisa dentro una `interface` non è mai dimostrata (`NOT PROVED q1.b.v`), su 3 righe di circuito | sì |
| BASSO 4 | `netlist.py:1362` | un latch e la logica che lo legge nello stesso array: fermata "a loop of logic without a register", non scritta così nella sezione 3 | no |
| BASSO 5 | `position.py` | `v[a + 1 -: 2]` con `logic [4:1] v`: manca l'avviso giusto (parte fuori dal lato basso); resta quello generico "past the end" | no |
| BASSO 6 | `proof.py` | un giro di logica che tiene un valore, in un circuito di 14 righe: `NOT PROVED: too large` dopo 12 s | no (uguale prima) |
| BASSO 7 | `PIANO.md:141` | dopo il paragrafo rifatto su `mixed.py` è rimasta la frase "Si può fare, ma tocca tutto il traduttore: va dopo l'esame", che valeva per il testo vecchio | sì |

## ALTO 1 — si rompe su un indice fatto con due contatori da 64 bit
- Circuiti: `findings/alto1_64bit_index.sv` (`e1`, `e2`, `e3`, `e5`), `findings/alto1_more_forms.sv` (`w63`, `w64p`, `trace`: un buffer di traccia con contatori a 64 bit).
- `module e2(input logic clk, en, input logic [63:0] head, tail, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; assign y = en ? v[4'(head - tail)] : 1'b0; endmodule`
- Comando: `python3 -I check.py findings/alto1_64bit_index.sv e2 - clk=2`
- Codice nuovo: `GUASTO: OverflowError('Python int too large to convert to C ssize_t') choices:466 < tried:174 < falls:226`
- Codice vecchio (`base/`), stesso comando: `0 differenze (... proved for all the states, 12 limits all tried; NOTE line 2: bits that may be read past the end of a vector)`
- Quando succede: l'indice sta in un lato di un `? :`; i valori di cui è fatto sono almeno due, tutti e due da 63 bit in su (con 62 passa, `w62`); la posizione va corretta (vettore o array che non parte da 0 o che sale) o la lettura è `+:`/`-:` con un indice con segno.
- Causa: `r.choices(both, ...)` chiama `len()` su `range(1 << 64)`. Il commento tre righe sopra dice proprio che `len()` di un `range` si ferma a 63 bit.
- Correzione provata nella mia copia (poi tolta): `*(both[r.randrange(both.stop if isinstance(both, range) else len(both))] for _ in range(2 * STEPS))`. `w63`, `w64p` e `trace` si traducono; `trace` giudicato: 0 differenze, dimostrato.
- L'ha ritrovato da solo anche un generatore a caso (`tools/posfuzz.py`, `x4003_2`).

## MEDIO 1 — senza il clock dato, le griglie si fermano ancora
- Circuito: `findings/medio1_no_clock_given.sv`, `line` (una fila di valid e un filo `go = c[3]`) e `ring` (un anello di 4 nodi).
- `python3 -I check.py medio1_no_clock_given.sv ring -` → `FERMATO: ring.r: written both on a clock edge and by a combinational process`
- `python3 -I check.py medio1_no_clock_given.sv ring - clk=2` → `0 differenze (5 registers, ... proved for all the states, 188 limits all tried)`
- Causa: `clocks_of` fa `Netlist(tree, {})` e non `made(tree, {})`. `find_clocks` guarda, per ogni processo con due segnali (clock e reset), i fili da 1 bit che legge: se uno viene dalla variabile mista, si ferma. Stessa cosa per un clock o un reset che passa da un filo fatto con lei (`a7`, `a10`, `div2`).
- Perché MEDIO: è una forma comune (valid/ready in uno struct, reset asincrono), il piano (riga 140) e la causa 304 dicono che si legge, e i casi noti senza clock scritto passano da questa strada.
- Correzione provata (poi tolta): `n = made(tree, {})`. `line` e `ring` giudicati senza clock: 0 differenze, dimostrati; `afifo`, `scan`, `div2`, `a7`, `a10` si traducono.

## AVVISO 1 — indice da 64 bit con segno
- Circuito: `findings/avviso1_wide_signed_index.sv`, `x9`: `longint a; logic signed [2:0] b; logic [0:31] v; y = v[a + b]`.
- `d=0x00100000`, `a=12`, `b=-1`: l'indice è 11 e `v[11]` è il bit 20 di `d`, cioè 1. `y = 0`. Lo stesso indice messo prima in un filo (`r`) dà 1. Icarus 12: `DIFF y at tick 3: Icarus 0, ours 1` (diverso da noi anche lui).
- `FRONT_PLAIN=all`: 0 differenze con tutti i modelli di Verilator, nessun NOTE. `x11`, uguale ma con `int a`, ha l'avviso "an index made of a sum...". Uguale nel codice vecchio. Anche `x6` di `findings/a/sx.sv` (memoria `[1:8]`) è senza avviso.
- Causa probabile: `falls` non riconosce la correzione della posizione quando l'indice ha più di 32 bit, e non dice niente.

## BASSI
1. `findings/basso1_false_note_equal.sv`: `f1`, `f3`, `f5` hanno l'avviso PART_BELOW; il codice vecchio no. Con `cnt == 8` si leggono i bit 8..11 di un `[16:1]`: tutti dentro. `f2`, uguale con `cnt` da 8 bit, non ce l'ha. Le condizioni sono vere in meno di 16 dei numeri provati, e il conto si rifà senza. Si può correggere dando alla variabile solo il valore del confronto. Stessa famiglia: `findings/a/f2.sv`, `p3` (due variabili messe uguali anche se una è l'indice di un ciclo e non può valere 0).
2. `findings/basso2_false_note_reads_before.sv`, `s2` e `s3`. I bit letti prima (`s[0]`) non li scrive il processo, quelli che scrive li legge dopo. Se `s[0]` lo dà il processo stesso (`s6`) l'avviso non c'è.
3. `findings/basso3_interface_not_proved.sv`: `python3 -I proof.py ...:q1 clk=2` → `differ [('q1.b.v', '0x0', '0x1')]`. `q2` (senza interface) e `q4` (con due variabili) sono dimostrati. Il testo lo dice, e gli sbagli messi apposta in `q1` si vedono tutti (5 su 5).
4. `findings/basso4_latch_and_logic.sv`: `l5`, `l6`, `l9`, `l10`. Il piano scrive solo il caso di due latch in fila.
5. `findings/basso5_part_below.sv`: `o2`, `o6`; `o4` (`v[a -: 2]`) ha l'avviso giusto.
6. `findings/basso6_loop_too_large.sv`: `python3 -I proof.py ...` → `too large`, vecchio e nuovo.
7. Solo testo.

## Le parti del diff che ho guardato
- **`mixed.py`**: 341 coppie a caso (`tools/pair.py`, `pairw.py`, `pairc.py`): lo stesso circuito con una variabile e con due. 231 divise, 110 fermate in tutte e due le forme. Avvisi uguali in 332; 9 diversi, tutti con parole da 16 a 70 bit, e solo negli avvisi sul C++ di Verilator per i conti oltre 64 bit (il suo C++ cambia davvero fra le due forme). Una volta su due anche il giudice: nessuna differenza da spiegare a mano, nessun valore perso. A mano: scritture in posizioni che cambiano, che ricominciano da capo, intervalli che non partono da 0, latch, due e più clock (anche con i fronti insieme), interface, struct, porte, funzioni, `$past`, registri con la parola 0 fissa. Dove le due parti si toccano, si ferma.
- **Avvisi, vecchio contro nuovo**, sui 617 casi noti dell'ultima lettura (senza i suoi gruppi a caso): 46 circuiti cambiano. 21 fermate in meno, 1 fermata con un messaggio diverso, 18 avvisi nati e 6 persi. I 6 persi: 5 sono la conversione con lo shift (guardati quelli di `b6`, `t22`, `t131`: tolti con ragione; `standard_check.py cast`, 300 circuiti, 0 mancanti), 1 la divisione per 0 fissa in una variabile locale (provate 17 forme: tutti i modelli di Verilator danno lo stesso valore, quindi non serve).
- **`check.py`, scusa nuova (`Proof.sure`)**: chiede insieme la dimostrazione, un avviso che spiega quel nome e il modello di un cliente che dà il nostro valore. Letta e non rotta; non ho costruito un circuito che la attraversi.
- **`proof.py`**: 780 traduzioni a caso con la sola dimostrazione (`tools/wrong.py`): 693 dimostrate, nessun `WRONG RULE`, 20 non dimostrate e dette nel testo, 67 fermate. `unseen.py` su 8 circuiti divisi: nessun `NOT SEEN`.
- **Tempi**: griglia 32x32 con tutto in un modulo: traduzione 10 s, avvisi 9 s, come con due variabili. 768 struct metà registro: 12,7 s contro 4,8 s, di cui 3,5 della divisione.
- **Casi noti cambiati** (`known.tsv`): 43 righe vecchie, 42 da `stop` a `same` e 1 da `stop` a `two answers`. Nessuna attesa allentata.

## Cosa ho verificato / cosa NON ho verificato
- Verificato: circa 150 circuiti scritti a mano (quasi tutti giudicati con `FRONT_PLAIN=all`), 341 coppie, 617 casi noti vecchio contro nuovo, 780 dimostrazioni, circa 250 indici a caso con il valore giusto calcolato posto per posto (letture e scritture), 900 circuiti di `standard_check.py` (`cast`, `place`, `early`, `name`): 0 avvisi mancanti.
- NON verificato: `standard_check.py index` non è finito nel tempo; il confronto degli avvisi sui casi noti delle altre letture e sui generatori è stato fermato presto (nessuna differenza fino lì, ma non ho contato quanti); `test_proof.py`, `blind.py`, `scale.py`, `table.py` e la lista intera dei casi noti non li ho lanciati; nessun file di ChiBench; `witness.py` solo letto.
- Skill `review`: fatti i passi 1, 3, 4 (lettura trasversale, fatta da me senza altri agenti) e 5 in sola lettura. La versione della skill ha un solo specialista, `cross-cutting.md`, e l'ho seguito. Gate edits: none (`gstack-gate-diff`: 10 segnalazioni RH-13, tutte `noqa` di stile). Saltati: preambolo con telemetria, domande alla persona, secondo modello (non posso lanciare altri agenti), `gstack-review-precision` e `gstack-review-log`, GitHub e push.
- La copia del repository è tornata com'era: le due correzioni provate sono state tolte.

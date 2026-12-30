> **Quarantaduesima lettura del giro 12 (30/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `2ae6b1f7`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 333-337).

NON PULITO — CRITICO 0, ALTO 1, MEDIO 0, BASSO 2, AVVISO 1

# Lettura 42, lettore A (skill `review` di gstack, giro completo): diff `b4ae973a..HEAD` (2ae6b1f7), poi tutto il traduttore

Nessun valore nostro diverso da Verilator, nessuno sbaglio messo apposta che il giudice abbia scusato. L'ALTO e l'AVVISO nascono con questo diff.

| N. | Voto | Che cosa | Circuito | Dove | Nato con questo diff? |
| --- | --- | --- | --- | --- | --- |
| A1 | ALTO (memoria: si rompe) | griglia 64x64 di `struct` impacchettate, scritta un campo alla volta con l'`if` dentro i cicli: `MemoryError` oltre 3,5 GB. Con il codice di prima finiva in 37 s e 1,5 GB | `a1_grid_of_structs.sv`, `a1_grid_next_state.sv` | `execute.py`, `Values.apart` (177), `there` (181), `put` (187), `merge` (855) | sì per il primo circuito; il secondo si rompeva già |
| V1 | AVVISO | avviso perso: una funzione chiamata nel circuito con numeri buoni e in un `generate if`, o in un parametro, con uno che esce | `a1_function_in_parameter.sv`, `a2_other_forms.sv` | `standard.py`, `given_there` (2012) | sì (causa 331) |
| B1 | BASSO | avviso falso "bits read past the end of a vector" sulla stessa griglia, da 9x9 in su | `b1_false_note.sv` | `standard.py`, `still` | no |
| B2 | BASSO | fermata falsa: `y[(s & 12) \| k]`, un processo per ogni `k`; con `+ k` passa | `h/n7.sv`, v4 | `graph.py`, `_steady` (non conosce `or`) | no |

Circuiti in `/tmp/rev_g42_a/findings/`, strumenti in `/tmp/rev_g42_a/tools/`. Prima di ogni comando: `. /tmp/rev_g42_a/env.sh`.

## A1. ALTO: la griglia di struct impacchettate finisce la memoria
```
typedef struct packed {logic v; logic [7:0] h; logic [31:0] s;} pe_t; pe_t [63:0][63:0] p;
always_ff @(posedge clk) for (int i = 0; i < 64; i++) for (int j = 0; j < 64; j++)
  if (rst) begin p[i][j].v <= 0; p[i][j].h <= 0; p[i][j].s <= 0; end
  else if (en) begin p[i][j].v <= 1; p[i][j].h <= ...; p[i][j].s <= p[i][j].s + 32'(p[i][j].h); end
```
Comando: `bash tools/lim.sh 400 $FR findings/a1_grid_of_structs.sv:t` (solo traduzione e avvisi, tetto di 3,5 GB). Secondi di processore, con altri lettori sulla macchina.

| Circuito | Codice | Clock + traduzione + avvisi | Memoria |
| --- | --- | --- | --- |
| lato 32 | prima (`base/`) | 1,7 + 1,6 + 1,3 s | 153 MB |
| lato 32 | adesso | 2,5 + 2,3 + 2,0 s | 376 MB |
| lato 40 | prima | 3,0 + 3,0 + 2,2 s | 396 MB |
| lato 40 | adesso | 4,6 + 4,7 + 4,0 s | 837 MB |
| **lato 64** | **prima** | 12,9 + 13,5 + 11,0 s | 1.479 MB |
| **lato 64** | **adesso** | **`MemoryError` dopo 68 s**, mentre cerca gli avvisi | **oltre 3,5 GB** |
| lato 64, campi scritti dal basso (`s`, `h`, `v`) | adesso | 7,8 + 7,9 + 5,9 s | 160 MB |
| lato 64, array normale `pe_t p [64][64]` | adesso | 3,4 + 7,2 + 0,0 s | 132 MB |
| lato 64, stato prossimo in `always_comb` (`d = q; ... d[i][j].a = ...`), griglia sistolica (`a1_grid_next_state.sv`) | prima e adesso | `MemoryError` tutti e due | oltre 3,5 GB |

- È lo stesso circuito: cambia solo l'ordine in cui sono scritti i campi. L'ordine che si rompe è quello naturale, dal primo campo della `struct`.
- **Perché:** i pezzi aspettano solo se il nuovo sta sopra a tutti o sotto a tutti. Il primo campo di una `struct` è il più alto: il secondo sta sotto il primo ma sopra l'elemento prima, quindi `apart` dice no e il vettore intero si ricostruisce. Perché adesso la memoria sia più del doppio di prima non l'ho misurato con un profilo; la correzione qui sotto la toglie.
- **I documenti:** `CONSEGNA.md`, causa 327, dice che le griglie in vettori impacchettati con l'`if` dentro i cicli ora passano, e il piano (sezione 3) che resta lento solo un vettore scritto con un riporto. Per questa forma non è vero.
- **Correzione provata** (`tools/fix_a1.diff`): mettere il pezzo al suo posto nell'elenco, cercandolo con `bisect`, se non tocca i vicini. Lato 64: 8,2 + 8,1 + 5,8 s e 157 MB; `always_comb`: 9,3 + 6,1 s e 212 MB. La griglia 8x8 resta uguale a Verilator e dimostrata, e 22 processi a caso danno gli stessi valori. Non l'ho provata sui casi noti. Da aggiungere a `scale.py` una griglia di `struct`.

## V1. AVVISO: un avviso vero perso con quello falso
```
function automatic [7:0] lane(input [31:0] x, input int k); return x[k*8 +: 8]; endfunction
assign y = lane(x, 3);
if (lane(32'h12345678, 4) == 8'h78) assign z = x; else assign z = ~x;
```
- Valore giusto: `lane(..., 4)` legge i bit 32-39 di un vettore da 32, quindi è `x`; il confronto è `x`, un `generate if` con `x` prende l'`else`: `z = ~x`. Con `x = 0` è `ffffffff`, e Icarus dà `ffffffff`.
- `FRONT_PLAIN=all python3 -I check.py findings/a1_function_in_parameter.sv a1 -`
  - adesso: `0 differenze (... proved for all the states)`, nessun NOTE; noi e tutti i Verilator `z = 0`.
  - prima: lo stesso valore, con `NOTE a function that is worked out before the circuit is there ... and may read past the end of something`.
- `python3 -I other_simulator.py findings/a1_function_in_parameter.sv:a1` → `DIFF ... z at tick 0: Icarus ffffffff, ours 0`. Per `a2` (un `localparam`): Icarus 1, noi 3.
- Altre forme che hanno perso l'avviso, in `a2_other_forms.sv`: divisione per 0 (b1), tabella (b2), scrittura oltre la fine (b3), un bit (b4), sotto lo zero (b5), larghezza di un segnale (b6). In b1, b5 e b6 Icarus dà un altro valore. In b3 il valore è uguale; b2 Icarus non lo legge e in b4 non dà un valore, quindi per questi due non ho la prova di una differenza.
- **Causa:** `given_there` prende il minimo e il massimo dalle chiamate che trova nell'albero del passo `width`. Lì la chiamata del parametro non c'è più, perché Verilator l'ha già calcolata: restano solo i numeri buoni.
- **Come correggere:** non stringere gli ingressi di una funzione che nella sorgente ha una chiamata che nell'albero `width` non c'è più. Una prova veloce riporta l'avviso in a1, a2, b5 e b6 ma non in b1-b4: va fatta meglio.

## B1. BASSO: avviso falso sulla griglia
- `b1_false_note.sv`: 9x9 celle, `q[i == 0 ? 0 : i-1][j]` e simili, tutti gli indici stanno dentro. Avviso: `bits read past the end of a vector, at a position that never changes ... with -O0 it reads what lies beyond: line 3`.
- `FRONT_PLAIN=all check.py`: 0 differenze, dimostrate 6 cose su 7. Con 8x8 celle, o con una sola delle tre istruzioni nel ciclo, l'avviso non esce. Il codice di prima fa lo stesso. Non ho trovato la causa esatta.

## B2. BASSO: fermata falsa con `|`
- `for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (x[k]) y[((s[3:0] & 4'd12) | k)] <= x[k+8];` → `FERMATO: v4.y: written by more than one process on the same edge`. I quattro processi non scrivono mai lo stesso bit. Con `(s & 10) + k` (v2) passa, dopo la causa 329. Voto basso perché scriverlo con `|` non è comune.

## Osservazione che non è un difetto
`apart_from_0` (`standard.py`) toglie l'avviso della divisione per 0 anche se la variabile cambia fra la condizione e la divisione: `if (n != 0) begin n = k; y = a / n + 5; end` con `k` che vale 0 (`h/n4.sv` e1). L'avviso prima c'era. In 21 forme provate non ho trovato due risposte di Verilator, e per lo standard il valore è `x`: niente voto.

## Cosa ho verificato
**Le parti nuove del diff**
- `Values` (`joined`, `copy`, `take`, `there`, `alike`): letto tutto. 374 processi a caso con vettori scritti a pezzi (`tools/gen.py`: `if`, `case`, `break`, `continue`, cicli annidati, campi, pezzi che si toccano, indirizzi che cambiano, `=` e `<=`), tradotti con l'elenco sempre acceso (`WIDE = 4`) e sempre spento e fatti girare per 300 tick: stessi valori e stessi avvisi in tutti (`tools/cmps.py`, 26.401 unioni di rami). Con uno sbaglio messo apposta in `joined` la prova lo vede (5 su 12). Altri 23 giudicati contro Verilator con `WIDE = 4`: uguali. 4 circuiti con vettori veri da 4.096 a 8.192 bit: uguali.
- `all_written` e `surely`: letti; 139 circuiti a caso con array scritti per campi e funzioni con più `return` (`tools/gen2.py`): 133 uguali, 6 fermati; ne ho guardati 5, e il latch c'è davvero.
- `steady`: 5 circuiti a mano; dove i processi si incontrano davvero (v3) si ferma ancora.
- Avvisi: circa 70 circuiti a mano prima e dopo, più Icarus. Persi quelli di V1 e quelli dell'osservazione; gli avvisi veri su triangoli e copie di moduli (`h/n9.sv`) e su `'{default: R}` (`h/n3.sv`) ci sono ancora. `standard_check.py early` e `twice`, 400 circuiti: nessuno manca.
- `bench.py` (`align`): 3 circuiti con registri che nessuno scrive e letture oltre la fine; 24 sbagli messi, 22 visti e 2 che non cambiano niente.

**Tutto il traduttore**
- 15 pezzi di chip AI scritti a mano (griglia di MAC con saturazione e arrotondamento, somma fp32, prodotto bf16, FIFO con uno e due clock, interfacce, lane con clock spento, arbitro a turno, due banchi con byte enable, compattatore, crediti, TLB, allineatore, prodotto scalare): uguali a Verilator.
- 56 circuiti di 8 generatori del progetto (semi da 2.033.100.000): 53 uguali, 2 fermati, 1 che Verilator non accetta.
- Sbagli nell'albero (`misread.py`) su 8 di quei pezzi: 20 visti su 20 che cambiano le uscite, nessuno scusato. `misread.py memory` su 5 circuiti noti: 11 visti su 11, nessuno scusato. `unseen.py` su uno: 11 visti su 11.
- Tempi della sola traduzione di 17 famiglie nuove (macchine a stati, alberi di somme, trasposte, banchi, ROB, crossbar, registri a byte, contatori): crescono in modo accettabile tranne A1.
- Documenti: righe dei file nel piano, 88 famiglie di `scale.py`: giusti.

**NON verificato**
- Quanta memoria serve ad A1 per finire: il tetto del compito è 3 GB, e il mio limite era già 3,5.
- `proof.py`, `solver.py`, `netlist.py`: letti solo dove il diff li tocca; il resto provato con circuiti e sbagli. `scale.py`, `table.py`, `blind.py`, `starts.py`, `variants.py` non lanciati. I numeri delle corse su GitHub e i tempi della causa 327 non rifatti. Nessun file di ChiBench aperto.

**La skill.** Letti `SKILL.md`, `sections/`, `specialists/cross-cutting.md` (l'unico specialista che c'è), `gate-integrity.md`. Passo trasversale fatto da me, senza altri agenti. Gate edits: none; il diff toglie una sola riga dai casi noti (`pass4/reviewer_c/v3.sv`, da "stop"), che ora passa: rifatto, 0 differenze e dimostrato per tutti gli stati. Saltati, perché vietati o fuori dalla mia cartella: telemetria, registro delle revisioni, `gh`, correzioni al codice, seconda voce (Codex). Gli strumenti `gstack-*` (`gate-diff`, `precision`) non li ho lanciati.

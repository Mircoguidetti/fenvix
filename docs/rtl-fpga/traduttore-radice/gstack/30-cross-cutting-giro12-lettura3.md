> **Terza lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `0861210a`. Ogni rilievo critico e alto è stato rifatto da chi scrive il codice, ed era vero. Tutti corretti. La correzione deve ancora passare da revisori nuovi (quarta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass3/reviewer_c/`, i generatori in `casi/round12/generators/`.

NON PULITO: 3 CRITICO, 3 ALTO, 0 MEDIO, 1 BASSO

# Giro 12, terza lettura: lettore "cross-cutting" della skill `review` (commit `0861210a`)

| N. | Voto | Che cosa | Circuito | Nato con questo diff? |
| --- | --- | --- | --- | --- |
| C1 | **CRITICO** | Array scritto su strade che finiscono con `continue`, `return` o `disable`: le scritture di una strada valgono anche sulle altre | `C1_continue`, `C1b_return`, `C1c_comb`, `C1d_shared` | **Sì** |
| C2 | **CRITICO** | Una variabile letta in un `if` o in un `case` prima di essere riscritta: la fermata non scatta più | `C2_cond`, `C2b_state` | **Sì** |
| C3 | **CRITICO** | Un pezzo di elemento scritto prima di un salto viene rifatto dopo e rovina il valore finale | `C3_partial` | No, c'era già |
| A1 | **ALTO** | Un ciclo con `$sampled` nella condizione: il traduttore muore (`KeyError`) | `A1_ciclo_sampled` | **Sì** (prima si fermava con un messaggio) |
| A2 | **ALTO** | Lista di segnali incompleta e lettura dentro una funzione o un task: due risposte, il NOTE è sparito | `A2_lista_funzione`, `A2b_lista_task` | **Sì** (prima il NOTE c'era) |
| A3 | **ALTO** | Latch perso dal passo `dfg` quando il processo rilegge la variabile: due risposte senza NOTE | `A3_latch_perso` | No, il NOTE nuovo la copre solo in parte |
| B1 | BASSO | `gen_twice.py` non scrive mai una condizione che dipende da una variabile del processo, quindi non può vedere C2 | - | **Sì** |

I circuiti sono in `/tmp/rev_g12p3_c/findings/`. Copie del codice: `orig/` = commit in esame, `old/` = `1502b58d`, `repo/` = con le mie correzioni di prova (`findings/correzioni_provate.diff`).

Come rifare: `cd /tmp/rev_g12p3_c; V=orig; . tools/env.sh; ck findings/NOME.sv NOME` (è `check.py FILE NOME - clk=2`); `python3 -I $J findings/NOME.sv NOME clk=2` è un secondo giudice (`jd.py` di un revisore di prima, solo uscite, contro quattro Verilator: normale, `-O0`, `-O3`, `--public-flat-rw`).

## C1 (CRITICO) - le scritture di una strada valgono anche sulle altre

```verilog
always_ff @(posedge clk)
  for (int i = 0; i < 4; i++) begin
    if (!valid[i]) continue;
    if (lock[i]) begin q[i] <= 8'hff; continue; end
    q[i] <= d + 8'(i);
  end
```
```
1502b58d: C1_continue.sv | 0 differenze (5 registers, ...)
0861210a: C1_continue.sv | DIFFERENZA tick 0: register q[0]: ours 0xa0, Verilator 0x0 / ... (1043 in all)      nessun NOTE
jd:       DIFF o3 tick 1: nostro 0x3 Verilator 0x0 | O0, O3 e pub uguali a quello normale
```
Con `valid[i] = 0` il registro deve restare com'è. Noi lo scriviamo lo stesso. Stesso errore con `return` in un task (`C1b_return`, 468 differenze) e in un processo combinatorio con `disable` (`C1c_comb`, 137).

**Causa.** `execute.py:455`, `leave()`: per ogni unione passa `path`, cioè la strada di **tutte** le uscite insieme, anche quando ne ha unite solo due. La funzione nuova `joined()` (righe 476-487) usa quella strada come condizione della scrittura unita: diventa vera anche sulle uscite non ancora unite. Prima del diff le scritture tenevano la loro condizione, e quella strada troppo larga non faceva danni qui.

**Seconda metà dello stesso difetto** (`C1d_shared`, 41 differenze, anche questo uguale a Verilator in `1502b58d`): `joined()` tiene così com'è una scrittura fatta prima della divisione, ma ne cambia il posto nell'elenco. L'uscita che la condivide non la riconosce più come "già fatta" e la ripete dopo la sua: `q[0] <= 1; q[1] <= 2; if (b) begin q[i] <= d; return; end` dà `q[1] = 2` invece di `d`.

**Correzione provata.** In `leave()` passare `either(e.path, out.path)` a ogni unione, e `path` solo all'ultima. In `joined()` dare a ogni scrittura tenuta la condizione della sua strada (`one[1]`, `other[1]`). I quattro circuiti tornano a 0 differenze.

## C2 (CRITICO) - la fermata non vede le condizioni

```verilog
always @* begin
  if (load) sel = op;
  case (sel) 2'd0: y = a + b; 2'd1: y = a - b; 2'd2: y = a & b; default: y = a; endcase
  sel = next;
end
```
```
1502b58d: C2b_state.sv FERMATO: line 3: a latch that is read and then written again in the same process
0861210a: C2b_state.sv | DIFFERENZA tick 3: output y: ours 0x0, Verilator 0x37 (58 in all)      nessun NOTE
jd:       y tick 12: nostro 0xa4 Verilator 0x94 | O0 e O3 uguali a quello normale; pub dà un terzo valore
```
Con `load = 0`, `y` deve usare il `sel` lasciato dalla volta prima: lo fanno i Verilator normale, `-O0` e `-O3`. Noi usiamo quello nuovo. Il nostro valore non è quello di nessuna versione. Più corto: `C2_cond` (`if (s) t = a; if (t) y = p; else y = q; t = b;`).

È il critico delle due letture di prima (C2, poi C1), che torna da un'altra porta.

**Causa.** `netlist.py:506`, la condizione nuova toglie le foglie per cui `reached()` è sempre 0. Ma `reached()` (riga 514) di una scelta guarda solo i due valori e non la condizione: una variabile usata **solo** come condizione risulta "mai raggiunta", viene tolta, e la fermata non parte.

**Correzione provata.** In `reached()` aggiungere la condizione: `r = either(reached(args[0]), r)`. I due circuiti si fermano di nuovo; `M1_table_if_else`, `M1b` e `M_falsa_a8` continuano a passare. Va aggiunta a `gen_twice.py` una condizione su `t` (vedi B1).

## C3 (CRITICO, c'era già in `1502b58d`)

```verilog
case (s)
  2'd0: t[0] <= 8'd0;
  default: begin t[0][0] <= d[7]; if (err) begin t[0] <= 8'hf0; return; end end
endcase
done <= ~done;
```
```
0861210a: C3_partial.sv | DIFFERENZA tick 17: register t[0]: ours 0xf1, Verilator 0xf0 (25 in all)      nessun NOTE
jd:       DIFF y tick 8: nostro 0xf1 Verilator 0xf0 | O0, O3 e pub uguali a quello normale
```
**Causa.** `execute.py:473`: il commento dice "the paths exclude each other, so the order between the two tails does not matter". Non è vero per una scrittura fatta **prima** che le due strade si dividano. Il confronto `p[k] is q[k]` la riconosce solo se sta all'inizio di tutti e due gli elenchi. Qui l'altro ramo del `case` ne mette una davanti: la scrittura del bit viene ripetuta dopo `8'hf0`.

**Correzione provata.** Nella coda `q[k:]`, alle scritture che sono anche in `p[k:]` si aggiunge la condizione della seconda strada (`both(w.cond, b.path)`). Serve anche la correzione di `leave()` di C1. 0 differenze.

## A1 (ALTO) - il traduttore muore

`for (int i = 0; i < $sampled(n); i++) y[i] <= d[i];` in un processo con clock:
```
1502b58d: FERMATO: line 4: a loop whose number of rounds is not constant
0861210a: KeyError: 'sampled'      (graph.py:246 < graph.py:293 < execute.py:383)
```
**Causa.** `LOOPTEST` chiama ora `g.never()` su nodi non ancora risolti. `never()` prova tutti i valori con `compute()`, che non conosce l'operazione `sampled`. **Correzione provata:** `never()` risponde "no" se dentro c'è un `sampled`. Poi: 0 differenze.

## A2 (ALTO) - il NOTE sulle liste non guarda dentro funzioni e task

```verilog
wire k = 1'b1;
function [3:0] f(input z); f = a ^ {4{z}}; endfunction
always @(k) y = f(k);
```
`FRONT_PLAIN=all`:
```
1502b58d: VERILATOR HA DUE RISPOSTE: y: ours 0x7, Verilator 0x0 (278 in all; NOTE a process with a list of signals that never change ...)
0861210a: DUE RISPOSTE SENZA AVVISO: y: ours 0x7, Verilator 0x0 (272 in all)
```
Uguale con un task (`A2b_lista_task`). Solo `-O0` è diverso da noi; i Verilator normale, `-O3` e pubblico danno i nostri valori. È ALTO per la regola "due risposte senza NOTE"; la forma è rara.

**Causa.** `tree.py`, `forgotten()`: al passo `linkwith` le funzioni non sono ancora dentro chi le chiama, e il codice guarda solo le istruzioni del processo. **Correzione provata:** seguire anche `FUNCREF` e `TASKREF` (campo `taskp`). Il NOTE torna. Attenzione, non provato: gli argomenti e le variabili della funzione vanno esclusi, altrimenti può uscire un NOTE falso.

## A3 (ALTO) - latch perso dal passo `dfg`, senza NOTE

```verilog
always @* begin if (c) begin y = t + a; u = y; end else u = a; t = b; y[1] = b[1]; end
```
```
0861210a: DUE RISPOSTE SENZA AVVISO: output y: ours 0x3, Verilator 0x2 (161 in all)
jd:       y tick 5: nostro 0x3 Verilator 0x2 | O0 e pub danno il nostro valore; normale e O3 no
```
**Causa probabile.** `netlist.py:168`, `lost()` toglie le variabili che il processo legge, perché "a variable that the process reads stops that pass". Qui il processo legge `y` e il passo la perde lo stesso. Senza `u = y` (`altro/A1_dfg2.sv`) il NOTE esce; senza la lettura di `t` (`altro/A1_dfg.sv`) il latch non si perde. Perché la lettura di `t` faccia la differenza dentro `V3DfgSynthesize.cpp` non l'ho trovato. **Correzione provata:** non togliere le variabili lette. Il NOTE esce, ma esce a torto anche su `altro/A1_e4.sv` e `altro/A1_e5.sv`, dove i quattro Verilator sono d'accordo.

## B1 (BASSO) - la prova nuova non vede C2

In `gen_twice.py` le condizioni sono solo `s[k]`, un ingresso. Per questo i 16.900 processi non trovano C2. Il piano (5.1) e la consegna presentano quella prova come la chiusura di questa classe di errori: finché mancano le condizioni sulle variabili non lo è. Il mio `tools/x_cond.py` le scrive e trova C2 in pochi minuti.

## Cosa ho verificato / cosa NON ho verificato

**Verificato.** Letto tutto il diff di `front/`; di `netlist.py` ho letto le righe 1-900, non il resto (non è cambiato). 11 circuiti dei rilievi, rifatti sui due commit; circa 25 altri scritti a mano; circa 1.700 a caso (sotto).

| Generatore | Codice | Circuiti | Uguali | Fermati | Senza riferimento | Diversi | Senza avviso |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `x_jump` (array, salti) | in esame | circa 190, non finito | | | | **4 visti** | 0 |
| `x_jump` | con le mie correzioni | 700 | 668 | 31 | 1 | **0** | 0 |
| `x_cond` (condizioni su variabili del processo) | in esame | circa 100, non finito | | | | **4 visti** | 2 |
| `x_cond` | con le mie correzioni | 400 | 107 | 281 | 11 | **0** | 1 (A3) |
| `x_lane` (elementi scritti a pezzi da più processi) | in esame | circa 195, non finito | | | | 0 | 0 |

- I tre generatori sono nuovi, in `tools/`. Le corse "non finite" le ho fermate io o il limite di tempo: valgono per quello che hanno trovato, non come totale.
- Il primo passaggio di `x_jump` con la sola correzione di C1 e C2 ha trovato C3 (semi 900100019 e 900100029).
- Con le correzioni: `known.py 7/200`, 20 circuiti, 0 inattesi; `twice` 14 (10 uguali, 4 senza riferimento), `refused` 14 fermati, `n_half` 14 uguali.
- Stesso risultato a ogni corsa: 215 circuiti di sette generatori tradotti tre volte con semi diversi dell'hash di Python. Cambia solo il nome scritto in un messaggio di fermata (2 circuiti `chain`).
- Tempi, solo traduzione: vettore da 1.024 bit 5,2 s (il revisore di prima misurava 525 s); coda da 32 posti 0,3 s; RAM di latch a 4 corsie da 256 parole 2,3 s.
- Danni che non si annullano (prima domanda della lista della skill): nessuno; il codice scrive solo in cartelle temporanee.

**NON verificato.** I casi noti interi, le corse lunghe, ChiBench (mai aperto), chip interi, `mutants.py`. Quanto costano le mie correzioni in fermate, NOTE e operazioni su codice vero. `V3DfgSynthesize.cpp` non l'ho letto (A3). I file di prova del progetto li ho visti solo come elenco.

## Righe JSON per la skill

```json
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/execute.py", "line": 455, "category": "cross-cutting", "summary": "Array writes of one path become valid on the others. leave() merges the exits of a block two at a time but passes the path of ALL the exits; the new joined() uses it as the condition of the joined write, so an exit that wrote nothing (continue/return/disable) gets the value too. joined() also moves writes made before the split, so another exit that shares them repeats them after its own. Wrong value in silence, no NOTE, all four Verilators agree against us. New in this diff.", "evidence": "findings/C1_continue.sv: 0 differences at 1502b58d, 1043 at 0861210a; C1b_return.sv 468; C1c_comb.sv 137; C1d_shared.sv 41.", "fix": "Pass either(e.path, out.path) for every merge except the last one; in joined() give each kept write the path of its own side. Tried: 0 differences.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/execute.py:455:cross-cutting", "specialist": "cross-cutting"}
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 506, "category": "cross-cutting", "summary": "The new filter in check_again drops the leaves that reached() says never arrive, but reached() (line 514) ignores the condition of a mux. A variable read only in an `if` or `case` selector and then written again is dropped, so the stop does not fire and the new value is used in place of the old one.", "evidence": "findings/C2b_state.sv and C2_cond.sv: FERMATO at 1502b58d, DIFFERENZA at 0861210a (58 and 37), no NOTE; default, -O0 and -O3 agree with each other, --public-flat-rw gives a third value, none gives ours.", "fix": "In reached(), for a mux also add reached(args[0]). Tried: both stop again, M1_table_if_else still passes. Add conditions on t to gen_twice.py.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:506:cross-cutting", "specialist": "cross-cutting"}
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/execute.py", "line": 473, "category": "cross-cutting", "summary": "merge() assumes that the two tails of a log exclude each other. A partial write made before the split, shared by both logs but not at the start of the second one (another case branch puts a write in front), is applied again after the final write of the first path. Already there at 1502b58d.", "evidence": "findings/C3_partial.sv: ours 0xf1, all four Verilators 0xf0, no NOTE.", "fix": "For the writes of q[k:] that are also in p[k:], add the path of the second side to their condition, together with the leave() fix. Tried: 0 differences.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/execute.py:473:cross-cutting", "specialist": "cross-cutting"}
{"severity": "CRITICAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/execute.py", "line": 383, "category": "cross-cutting", "summary": "LOOPTEST now calls Graph.never() on nodes that are not resolved yet; compute() does not know the operation `sampled` and the translator dies with KeyError. At 1502b58d it stopped with a message.", "evidence": "findings/A1_ciclo_sampled.sv: KeyError: 'sampled'.", "fix": "never() answers False when the node contains `sampled`. Tried: 0 differences.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/execute.py:383:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/tree.py", "line": 47, "category": "cross-cutting", "summary": "forgotten() looks only at the statements of the process in the linkwith tree, where functions and tasks are still separate: a variable read inside them is not seen and the NOTE that 1502b58d gave has disappeared.", "evidence": "findings/A2_lista_funzione.sv, A2b_lista_task.sv with FRONT_PLAIN=all: 'two answers' with NOTE at 1502b58d, 'unwarned' now (only -O0 differs).", "fix": "Follow FUNCREF/TASKREF through taskp, leaving out arguments and locals of the function. Following them was tried and the NOTE comes back; leaving out the locals was not tried.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/tree.py:47:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/netlist.py", "line": 168, "category": "cross-cutting", "summary": "lost() leaves out the latches that the process reads, but Verilator loses one of them all the same when the process also reads a variable that it writes later. Two answers without a NOTE.", "evidence": "findings/A3_latch_perso.sv: default and -O3 differ from us, -O0 and --public-flat-rw agree, 161 differences, no NOTE.", "fix": "Do not take away the variables read. Tried: the NOTE comes out, but it also comes out, falsely, on altro/A1_e4.sv and A1_e5.sv.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/netlist.py:168:cross-cutting", "specialist": "cross-cutting"}
{"severity": "INFORMATIONAL", "confidence": 10, "path": "lab/rtl-fpga/traduttore-radice/front/gen_twice.py", "line": 12, "category": "cross-cutting", "summary": "Every condition of the generator is an input, never a variable of the process, so the 16,900 processes cannot see the C2 defect that the same commit brought back.", "evidence": "tools/x_cond.py, with such conditions, found it within its first 100 circuits.", "fix": "Add conditions on t[0]/y[0] to TWO.", "fingerprint": "lab/rtl-fpga/traduttore-radice/front/gen_twice.py:12:cross-cutting", "specialist": "cross-cutting"}
```

> **Ventesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `7ac722eb`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass20/reviewer_a/`.

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 1 BASSO

Lettura 20, lettore A. Commit letto: `7ac722eb`. Skill gstack `review`.

| N | Voto | Cosa | Dove | Circuito |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | `unique if` / `unique0 if` con due condizioni vere: Verilator e noi non eseguiamo **nessun** ramo (in un `always_comb` completo il circuito diventa un latch). Lo standard dice di eseguire il primo. Nessuna NOTE | `front/standard.py` riga 31, `against`: la forma non c'è. Verilator: `V3Assert.cpp`, `visit(AstIf)`, riga 914 | `findings/A2_unique_if.sv`, `findings/p/{as6,uq1,uq2,uq3,uq5,uf3,uf4,uf6,xs6}.sv` |
| A2 | **ALTO** | argomento `output` di un `task` o di una funzione statici (senza `automatic`), non scritto su una strada: per lo standard tiene il valore della chiamata prima, Verilator e noi diamo 0. Nessuna NOTE | `front/standard.py` riga 31, `against`: la forma non c'è; lo 0 entra da `execute.py` 319 e 535 (`CRESET`) | `findings/A1_task_output.sv`, `findings/p/{fs3,ta1,ta2,ta5,ta6,ta8,ta9,sl8,sl9,sl10,sl11,xs2,xs3}.sv` |
| A3 | BASSO | tre avvisi di troppo, su codice comune e con il valore giusto | `standard.py`: `kinds` (riga 291), regola "digits z", regola "output with a sign" | `findings/p/{ins1,ins2,cz8,tk5}.sv` |

(I nomi dei file `A1_`/`A2_` sono scambiati rispetto ai numeri della tabella.)

## A1. `unique if` con due condizioni vere (ALTO)

```
always_comb begin
  unique if (a) o = 1;
  else if (b)   o = 2;
  else          o = 0;
end
```
Comando: `FRONT_PLAIN=all python3 -I check.py findings/A2_unique_if.sv t - clk=2`
Uscita: `0 differenze (4 registers, ...)`, nessuna NOTE. Una logica completa (c'è anche l'`else`) è diventata un latch: `findings/p/uf6.sv`, che ha solo quel blocco e nessun processo con clock, dà `2 registers`.

I modelli C++ di Verilator, con (a,b) = 00, 11, 10, 11, 01, 11 (o e q):
- normale, `--no-assert`, `--public-flat-rw`: 0, **0**, 1, **1**, 2, **2**: con a=b=1 resta sempre il valore di prima.
- `-O0` e `-O3`: provati con l'ordine 00, 10, 01, 11; danno la violazione su 11, e sul nostro circuito `check.py` li trova uguali a noi (`-O0`).

Valore giusto: con a=b=1, `o = 1`, sempre. Testo della modifica 1345 allo standard (Accellera, sv-bc, `1345_D4_unique.V2.htm`), punto 12.4.2: "execute the statement associated with the true condition that appears first in the if statement", "but not the statements associated with other true conditions". Ho letto la proposta, non il libro IEEE stampato. Per `unique case` dice lo stesso, e lì Verilator e noi siamo giusti (`as8`, `as9`, `uf5`).

Contro me stesso: il vecchio `PIANO-v1-due-lettori.md` (riga 54) dice che il risultato è libero. Quel testo dello standard dice di no; e "nessun ramo" non sarebbe comunque uno dei rami. Verilator di solito stampa "'unique if' statement violated" e si ferma; noi non diciamo niente. Con `--no-assert` tace anche lui.
Icarus non legge `unique if`.

Correzione: in `against`, una NOTE per ogni `IF` con `unique` o `unique0` e almeno due condizioni, tranne se si prova che non possono essere vere insieme. Una riga nella sezione 3 del piano, e correggere la riga 54 di `PIANO-v1`. La forma va anche nei generatori: `standard_check.py` non la scrive.

## A2. `output` di un task statico non scritto (ALTO)

```
task decode(input [1:0] k, input [7:0] v, output [7:0] r);
  case (k)  2'd0: r = v;  2'd1: r = ~v;  endcase
endtask
always @(posedge clk) decode(k, v, h);
```
`check.py` con `FRONT_PLAIN=all`: `0 differenze`, nessuna NOTE.
Verilator normale, `-O0`, `-O3`, `--public-flat-rw`, `--no-assert`, con v=35 e k = 0, 2, 1, 3: h = 35, **00**, ca, **00**.
Giusto: 35, **35**, ca, **ca**. In un modulo un `task` senza `automatic` è statico, e i suoi argomenti tengono il valore fra una chiamata e l'altra (IEEE 1800, 13.3.1; citato a memoria, non riletto).
Icarus, secondo simulatore: `DIFF h at tick 4: Icarus 19, ours 0`.

Contro me stesso: non è una `x`, perché il valore di prima è noto. Una variabile *interna* dello stesso task Verilator e noi la teniamo (`ta4`, `fs1`, `fs4`: giusti): è solo l'argomento `output` a tornare a 0. Con `automatic` sarebbe `x`, e 0 va bene. Con `inout` è giusto (`xs5`). Una funzione che non dà il risultato su una strada si ferma con un messaggio (`fs2`); un `output` no.
Vale anche per `always @*` (dove lo standard fa un latch, `sl9`), scritture di un solo bit (`sl11`), array (`sl10`), interfacce (`xs2`).
Il voto è ALTO perché un `case` senza `default` in un task è Verilog comune. Chi lo ritiene raro può dargli MEDIO.

Correzione: una NOTE quando un `output` di un task o di una funzione statici può essere letto, all'uscita, senza essere stato scritto tutto (la lettura del `CRESET` arriva fino alla copia di uscita), oppure fermarsi come per le funzioni.

## A3. Avvisi di troppo (BASSO)
- `enum {A,B,C}` e `x inside {A, B}`: esce "a number with a sign and `inside`, with a value that has no sign", ma hanno tutti il segno. `kinds` non sembra conoscere le costanti di un `enum`.
- `localparam P = 4'b1??0; casez (a) P:` (il modo comune di scrivere un decodificatore): esce "a value with digits z: they are 0 for Verilator and here". Qui valgono "qualsiasi", ed è giusto così.
- `output signed` dato a una variabile più larga **con** il segno: l'avviso dice che i bit in più sono 0, invece sono giusti.
Il giudice non usa questi avvisi per scusare una differenza (la lista delle variabili è vuota). `other_simulator.py` invece segna "noted" al posto di `DIFF`.

## Pre-Landing Review: 2 issues (2 critical, 0 informational per la skill), più 1 BASSO
Base coverage: `b4d79c16..HEAD` riga per riga per graph, netlist, scale, tree e variants, e per buona parte di `standard.py`; il resto del traduttore provato con i circuiti, non letto tutto.
Gate edits: none: 5 pezzi segnalati da `gstack-gate-diff` (RH-13), tutti riscritture di `standard.py` e `standard_check.py`, guardati solo nelle prime righe; in `known.tsv` nessuna riga tolta.
Passi saltati: GitHub, push, telemetria, registro (`gstack-review-log`), correzioni (sola lettura), `gstack-review-precision gate`, lettore "cross-cutting" e secondo modello (vietato avviare altri agenti).

## Cosa ho verificato / cosa NON ho verificato
Verificato:
- circa 690 circuiti piccoli scritti a mano (`tools/b*.txt`, con `tools/pair.py`): la stessa cosa scritta due volte, la seconda senza dubbi per lo standard. Espressioni, segni, larghezze, cast, porte, parametri, `generate`, struct, enum, array, interfacce, pacchetti, funzioni e task, cicli, `case`, asserzioni, `$past`, clock, latch, FIFO. Le differenze senza avviso sono A1 e A2; le altre erano errori miei nella seconda forma, rifatti a mano;
- gli stessi circuiti, a parte quelli di A2 e gli ultimi scritti, con Icarus: 20 differenze. Le ho guardate una per una dal testo: errori noti di Icarus, partenza al tempo zero, o errori suoi sulle larghezze;
- circa 1.700 circuiti a caso di processi, funzioni e cicli contro Icarus (`tools/gen.py`, semi da 1.000): nessuna differenza stampata. La corsa è finita per il limite di 600 s, quindi senza il conto finale. Nei primi 120 c'erano 4 differenze: 3 errori di Icarus sugli spostamenti, 1 valore mai scritto;
- `fuzz.py`, 80 circuiti ciascuno: `r_forms` 79 uguali e 1 fermato, `r_const` 79 uguali e 1 senza riferimento; `r_empty` 75 uguali e 5 "due risposte" con avviso; `r_whole` non è arrivato in fondo (1 "due risposte" con avviso);
- tempi: 21 famiglie nuove di circuiti comuni (`tools/times.py`: CAM, arbitri, CRC, registri, divisori...): la traduzione più lunga 1,5 s; una (`cordic`) si ferma, ed è scritta nel piano;
- 14 forme con avviso scritte dentro una macro: dove il valore è diverso l'avviso resta.

NON verificato:
- chip interi, casi noti interi, corse lunghe, file di ChiBench; `variants.py`, `past_end.py`, `typed_check.py`; `standard_check.py` è stato avviato ma non ha stampato niente nel tempo dato, quindi non conta;
- i testi 13.3.1 e 12.4.2 sul libro IEEE stampato;
- i numeri delle corse scritti in `CONSEGNA.md` e `PIANO.md`.

Nota: `gstack-gate-diff` ha scritto un suo file in `/root/.gstack/projects/repo/gate-diff/`, fuori dalla mia cartella.

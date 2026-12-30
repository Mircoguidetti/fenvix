> **Quarantunesima lettura del giro 12 (30/12/2026): questo lettore da solo la dà per PULITA; la lettura nel suo insieme NON è pulita (`gstack/144`).** Rapporto salvato così come l'ha scritto il lettore, sul codice `b4ae973a`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 327-332).

PULITO: 0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI, 1 AVVISO

# Lettura 41, lettore A (skill `review` di gstack, giro completo): diff `40fe3a20..HEAD` (b4ae973a) e poi tutto il traduttore

Nessun valore nostro diverso da Verilator senza avviso, nessun guasto, nessuno sbaglio messo apposta che il giudice abbia scusato, nessun tempo di minuti su codice comune.
L'AVVISO è nato con questo diff: togliendo un avviso falso (causa 324) ne è andato via anche uno vero.

| Voto | Dove | Cosa | Nato con questo diff? |
| --- | --- | --- | --- |
| AVVISO 1 | `standard.py:1303-1310`, `asked_` e `conditions`; riga 302, `there["values"]` | `enum {A = 3, X = 'x}` e poi `if (X == 0)` in un `generate` (o `X == 0 ? 1 : 2` in un parametro): lo standard prende l'altro ramo, Verilator e noi il primo, e l'avviso che prima c'era non c'è più | sì (causa 324) |
| BASSO 1 | `standard.py:1377-1383`, `partly` | avviso falso "a read at a number..." per una copia del modulo che quella lettura non la fa mai (`if (WIDE)` con `WIDE = 0`) | sì (causa 323) |
| BASSO 2 | `standard.py`/`position.py` (`PART_BELOW`), `netlist.py:231` (`unfolded`) | avvisi falsi su codice comune: `x[k*8 +: 8]` in una funzione con `int k`; `int k; k = m*8; d[k +: 8]`; `for (int i = 0, k = 0; ...; k += 8)` | no |
| BASSO 3 | `netlist.py:231` (`unfolded`) | avvisi falsi su una tabella dei reciproci fatta da una funzione che si protegge da sola: `k == 0 ? 16'hffff : ... / k` | no |

I comandi partono da `front/` dopo `source /tmp/rev_g41_a/env.sh; export FRONT_PLAIN=all`. I circuiti sono in `/tmp/rev_g41_a/findings/`.

## AVVISO 1: un avviso vero perso con quello falso
- Circuito `avviso1_enum_x.sv`: `typedef enum logic [3:0] {A = 4'd3, X = 'x} t; if (X == 0) assign y = a; else assign y = ~a;`
- Valore giusto: `X == 0` è `x`, e per lo standard una condizione `x` vale falso: `y = ~a`. Con `a = 0` è `f`. Icarus 12 dà `f`.
- `python3 -I check.py findings/avviso1_enum_x.sv e4 -`
  - codice nuovo: `0 differenze (... proved for all the states)`, nessun NOTE; noi e Verilator (variabili pubbliche, normale, `-O0`) `y = a`.
  - codice di prima (`base/`): lo stesso valore, ma con `NOTE a digit x or z as the condition of a generate if, or of a ?: ... line 1`.
- `python3 -I other_simulator.py findings/avviso1_enum_x.sv:e4` → `DIFF ... y at tick 0: Icarus f, ours 0`.
- Altre forme con lo stesso buco (`findings/a/n8.sv`), tutte con l'avviso prima e senza adesso, dove Icarus dà un altro valore: `localparam int N = X == 0 ? 1 : 2` (e1), `X = 4'bxxxx` (e3), l'`enum` in un package, `subp::X` (e6), `X < A` (e7), `X[0] == 0` con `4'b1xxx` (e9), `i == X` in un `for` di `generate` (e11). `case (X)` di `generate` (e5) ha perso l'avviso, ma lì i valori sono uguali. Con un `localparam X = 'x` (e2) o un `parameter t M = X` (e4) l'avviso c'è ancora.
- Causa: prima l'avviso usciva per caso, dalla voce stessa dell'`enum`, presa per una condizione. Ora la voce non conta più (giusto), ma la condizione vera, `X == 0`, non viene seguita: `digits` guarda dentro i parametri (`VARREF`) e non dentro i nomi di un `enum` (`PARSEREF`).
- Correzione provata in una copia (`tools/fix_avviso1.py`): `digits` conta anche un nome che è una voce di `enum` con cifre `x`. Le sei forme qui sopra e il circuito hanno di nuovo l'avviso; un `enum` con `X = 'x` usato solo mentre il circuito gira (`n7.sv` e5) resta senza. Non l'ho rifatta sui casi noti.

## BASSO 1: avviso falso per una copia che non legge
- Circuito `basso1_dead_copy.sv`: `always_comb begin y = '0; if (WIDE) y = v[i*S + O +: 8]; end`, una copia con `WIDE=1, S=1, O=0` (legge da 0..7, sempre dentro) e una con `WIDE=0, S=0, O=12` (non legge mai).
- `check.py ... d1 -` → `0 differenze ...; NOTE a read at a number of some bits of a vector that are not all inside of it`. Con il codice di prima nessun avviso. Icarus: uguale. Con una copia sola, spenta (`n9.sv` d2, d3), l'avviso non esce.
- Causa: il ciclo nuovo gira su tutto l'albero (`walk(t.wide.root)`) e riconosce la lettura solo dal posto nel testo (`x["loc"] in taken`): la copia accesa rende "viva" anche quella spenta. Correzione possibile (non provata): girare su `alive(t.wide, t.wide.root)`, come fa già `taken`.

## BASSO 2 e 3: avvisi falsi su codice comune (c'erano già)
- `basso2_false_notes.sv`. In tutti `check.py` dice `0 differenze ... proved for all the states`, anche contro `-O0`, e l'indice non esce mai:
  - `u9`, `h6`: `function lane(x, int k); return x[k*8 +: 8];` chiamata con 0..3 su 32 bit → `NOTE bits read past the end of a vector, at a position that never changes ... with -O0 it reads what lies beyond`. Se `k` è `logic [1:0]` non esce.
  - `h8`: `k = m * 8; s = d[k +: 8]` con `int k`, `m` di 2 bit → `NOTE some bits of a vector ... partly outside of it on the side of its lowest number`. Lo stesso per `h11`, e in `a/n3.sv` per un ciclo che salta o esce con `continue`/`break` prima della lettura (f3, f4).
  - `u1`: `k == 0 ? 16'hffff : 16'((65536 + k/2) / k)` in una funzione usata da un `initial` → due avvisi, "a division by a 0 that never changes" e "the smallest number divided by -1". Scritta nel ciclo senza funzione (`a/n6.sv` u4, u5) nessun avviso.
- La sezione 3 del piano ne scrive uno simile (l'indice fatto da una funzione costante in un `generate`), non questi. Non ho provato una correzione.

## Cosa ho verificato / cosa NON ho verificato
**Le parti nuove del diff**
- `Log`/`Segment` (`execute.py`): letto tutto. 84 processi a caso con `if`, `case`, cicli, `break`, `continue`, pezzi di elementi e due array (`tools/glog.py`), tradotti prima e dopo con `SHORT = 0`, così le parti divise si usano sempre: rete identica in tutti (3 hanno superato i 12 secondi con tutti e due i codici). Altri 110 giudicati contro il C++ di Verilator, senza dimostrazione: uguali. 5 a mano (`a/d1.sv`): uguali. `test_log.py`: 788.700 elenchi, giusti.
- Tempi: 9 forme di ciclo con `if` a 512, 1.024 e 2.048 elementi: crescono in proporzione o poco più (da 0,4 a 10,5 s). Griglia di 32x32 istanze: 41 s di Verilator e 26 di traduttore, a macchina carica. Crossbar 32x32 con turno 9,8 s, moltiplicazione di matrici 16x16 2,4 s, banco 256x64 con 8 letture e 4 scritture 0,5 s.
- Avvisi prima e dopo su 252 circuiti a caso di 18 generatori: nessuna differenza. Su 102 circuiti a mano fatti per le regole cambiate: vengono da lì l'AVVISO e i BASSI.
- `check.py` (`mistaken`) e `misread.py`: 52 prove con sbagli messi nell'albero di 8 miei circuiti (memorie oltre 64 parole, letture e scritture oltre la fine, note già presenti): 39 `different`, 13 che non cambiano niente, nessuno `EXCUSED`. `unseen.py` su 7 circuiti: 157 visti, 11 che non cambiano il circuito, nessuno `NOT SEEN`.
- Array di latch grandi: 20.000 x 1 bit si traduce in 16 s, 65.536 x 1 in 35 s (raro, non è un rilievo).
- I sei casi noti con l'esito cambiato in "due risposte": rifatti con i due codici, danno lo stesso esito e hanno l'avviso. I numeri di righe e di famiglie del piano sono giusti.

**Tutto il traduttore**
- 105 circuiti scritti a mano come nei chip AI, giudicati contro tutti i modelli di Verilator: griglie di MAC, requantizzazione, somma, prodotto e FMA in virgola mobile, bfloat16, crossbar, anelli, arbitri, crediti, FIFO con uno e due clock, interfacce, memorie fino a 8.192 parole con byte enable e più porte, divisore, CRC, ECC, sort, code con compattazione, clock fermati e divisi, scambio di clock, latch, scan, vettori fino a 4.096 bit. 104 uguali, 1 con due risposte (lettura oltre la fine, con l'avviso). Per 9 di questi la dimostrazione non copre tutto (`freelist` niente; `hist`, `compact`, `booth`, `l2`, `m3`, `m7`, `b9`, `z1` una parte) e il testo lo dice.
- 152 circuiti a caso di 14 generatori (semi fra 2.041.000.000 e 2.048.000.009): 134 uguali, 3 con due risposte e l'avviso, 6 fermati dicendo perché, 9 che Verilator non accetta.
- Icarus su circa 60 circuiti miei e 96 a caso: le differenze rimaste sono spiegate (Icarus gira al contrario un `foreach` su un vettore e dà il segno a un elemento di un array impacchettato; una divisione per 0 è `x`, sezione 3 del piano).
- `standard_check.py` (`place`, `cast`, `name`, `path`, 1.200 circuiti): nessun avviso che manca. `test_proof.py`: 114.125 valori, giusti.

**NON verificato**
- `proof.py` l'ho letto solo in parte (la fine, da `Ours` in poi, e `ask`); il resto l'ho provato con gli sbagli, non riga per riga. `standard.py` e `netlist.py`: lette le parti cambiate e quelle dei rilievi, non tutto.
- `blind.py`, `starts.py`, `table.py`, `scale.py`, `variants.py`, `by_value/` non li ho lanciati. Un giro di `misread.py memory` su circuiti noti si è fermato per il tempo prima di dare un risultato. Nessun file di ChiBench aperto.
- Nessuna misura di tempo a macchina libera (carico da 4 a 10).

**La skill**: letti `SKILL.md`, `sections/`, `specialists/cross-cutting.md` (l'unico specialista che c'è), `gate-integrity.md`. Passo trasversale fatto da me, senza altri agenti. Gate edits: none (i sei esiti attesi cambiati in `known.tsv` sono giustificati, vedi sopra). Saltati perché vietati o fuori dalla mia cartella: preambolo con telemetria, registro delle revisioni, `gh`, correzioni al codice; Codex non è installato, e gli strumenti `gstack-*` non ci sono in questa macchina, quindi niente `gate-diff` e `precision`: i blocchi li ho letti a mano.

> **Quarantasettesima lettura del giro 12 (30/12/2026): pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `e06e5c23`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 364-367).

PULITO - CRITICO 0, ALTO 0, MEDIO 0, BASSO 3, AVVISO 0

Quarantasettesima lettura, revisore B. Nessun valore sbagliato trovato. Tre difetti piccoli, tutti provati, tutti anche nella versione prima delle ultime correzioni.

Per rifare i comandi: `source /tmp/rev_g47_b/env.sh`. I circuiti sono in `/tmp/rev_g47_b/findings`, gli strumenti in `/tmp/rev_g47_b/tools`.

| n. | voto | cosa | dove | correzione |
| --- | --- | --- | --- | --- |
| F1 | BASSO | avviso falso su un normale decodificatore di indirizzi con piu' di 64 posti | `cxx.py` riga 42, `pieces` | provata, l'avviso sparisce |
| F2 | BASSO | l'avviso dice che una linea open drain vale 0, e vale 1 | `standard.py`, avviso "a wire that may be left without a value (z)" | scritta, non provata |
| F3 | BASSO | il reset viene preso per un clock con il reset software e con il multiplexer di clock; `misread.py` allora salta sbagli veri | `netlist.py`, `find_clocks`, righe 2471-2490 | provata sui 9 circuiti qui sotto |

I file con le correzioni di F1 e F3 gia' scritte: `findings/F1_cxx_corrected.py`, `findings/F3_netlist_corrected.py`.

## F1 (BASSO): avviso falso sui decodificatori grandi

Circuito `findings/F1_decoder.sv`: 100 corsie, un indirizzo di 7 bit confrontato con il numero di ogni corsia (`a == 7'(i)`).

    /tmp/rev_g47_b/tools/notes.sh /tmp/rev_g47_b/findings/F1_decoder.sv
      NOTE line 2: a variable of Verilator's own (...) that is written one piece at a time: the C++ of Verilator never clears it, and what it has past its width is whatever was in memory
      NOTE line 5: (lo stesso)

Perche' e' falso: da 65 confronti in su Verilator (`V3DfgPasses.cpp`, BinToOneHot) fa una tabella `Tab` e un indice `Pre`. L'indice e' scritto tutto intero (`Pre = a`), e tutti e due partono da 0. Nessuno dei due e' "scritto un pezzo alla volta" con dentro memoria a caso. Il giudice dice "0 differenze".

Quando compare: con 65 posti o piu' (`F1c.sv`: avviso) e non con 64 (`F1d.sv`: niente), se la larghezza dell'indirizzo non e' 1, 8, 16, 32 o 64. Compare anche su una griglia 16x16 con i registri di configurazione (`findings/t/t30_16.sv`) e su 6 dei primi 16 circuiti a caso con 65-150 corsie.

Causa: `pieces` raccoglie tutte le variabili nella parte sinistra di un'assegnazione. In `Tab[Pre] = 0` c'e' anche `Pre`, che li' e' solo letto.

Correzione: nella stessa riga, `if x["type"] == "VARREF" and x.get("access") != "RD"`. Provata in una copia: l'avviso sparisce su `F1_decoder` e su `t30_16`, e 63 circuiti a caso con 65-150 corsie restano "same". Non ho rifatto con la correzione tutti i casi noti.

## F2 (BASSO): l'avviso dice 0, il filo vale 1

Circuito `findings/F2_pad.sv`: due pad open drain in un modulo loro (`assign s = d ? 1'bz : 1'b0`), il pull-up fuori (`tri1 sda`).

    /tmp/rev_g47_b/tools/run.sh /tmp/rev_g47_b/findings/F2_pad.sv
      0 differenze (... proved for all the states ...; NOTE a wire that may be left without a value (z): Verilator and this circuit give 0 there: line 2)

Quando nessuno tira giu' la linea il valore e' 1 per lo standard, per Icarus, per Verilator e per noi. Il valore e' giusto, la frase no. Con il pull-up nello stesso modulo l'avviso non c'e' (e' gia' escluso con `pulled`).

Correzione: escludere anche i fili `z` che, passando per una porta `inout`, arrivano a un filo con `tri1`, `tri0`, `pullup` o `pulldown`. Oppure cambiare la frase in "0, or the value of the pull".

## F3 (BASSO): il reset preso per un clock

Due circuiti comuni:
- `findings/F3b_softreset.sv`: reset software, `rn = rst_n & ~sw_r`, usato in `always_ff @(posedge clk or negedge rn)`;
- `findings/F3_clockmux.sv`: multiplexer di clock senza impulsi spuri, `cks = a2 & ck | b2 & ck2`, usato in `always_ff @(posedge cks or negedge rst_n)`.

    python3 -I /tmp/rev_g47_b/tools/clk.py /tmp/rev_g47_b/findings/F3b_softreset.sv /tmp/rev_g47_b/findings/F3_clockmux.sv
      F3b_softreset {'rst_n', 'clk'} (set(),)          <- (clock, reset): nessun reset
      F3_clockmux {'rst_n', 'ck', 'ck2'} (set(),)

Se il clock non e' scritto a mano, le prove fanno battere `rst_n` come un clock (il giudice scrive `[clk=2@0,rst_n=6@1]`), e il circuito torna in reset ogni pochi colpi.

Cosa cambia, misurato con 40 sbagli messi apposta in `F3b_softreset` (`tools/f3b.py`, che chiama `misread.one`):

| sbagli | clock trovato da solo | clock scritto a mano (`clk=2`) |
| --- | --- | --- |
| **19** | **"no difference": saltato** | **mandato al giudice** |
| 15 | mandato al giudice | mandato al giudice |
| 5 | "no difference" | "no difference" |
| 1 | fermato | fermato |

Tra i 19 c'e' il contatore letto come `cnt - 1` invece di `cnt + 1`. `misread.py` li conta come "non cambia niente" e non li prova. E' lo stesso tipo di difetto della correzione 325.

**Il giudice invece non sbaglia**: ho dato a `check.py` 11 di quei 19 sbagli, e li ha visti tutti (`different`). Per questo il voto e' BASSO. Chi scrive il clock a mano non ha il problema.

Causa: `find_clocks` sa che un ingresso e' un reset solo se il processo lo legge direttamente. Con `rn` legge un AND, non l'ingresso. Con `cks`, che dipende da due ingressi, il processo resta con il solo `rst_n`, che diventa clock.

Correzione, provata in una copia:
1. nel ramo `elif len(found) > 1`, dopo `mixed.append(found)`, aggiungere `others = True`;
2. in `read`, invece di `self.root(...)`, prendere tutti gli ingressi da 1 bit nel `g.support(...)` di quello che il processo legge.

Con le due modifiche i clock e i reset sono giusti su `F3b_softreset`, `F3_clockmux`, `v32`, `v08`, `v34`, `v02`, `v11`, `v20`, `v21`. Su 736 circuiti noti presi a caso (`tools/clkcmp.py`) i clock e i reset trovati non cambiano in nessuno. Non ho rifatto con la correzione l'intero giudizio dei casi noti.

## Osservazioni (non contate)

- Con un decodificatore da 65 posti in su la dimostrazione lascia `NOT PROVED` alcuni registri (`findings/c/w01.sv`: 7 provati su 11). Lo dichiara, e i valori sono uguali.
- 6.000 celle che scrivono un bit ciascuna dello stesso vettore da 6.064 bit (`findings/t/t20.sv`) si fermano con "a calculation too deep", anche se i livelli di logica sono 68. Con fili separati lo stesso circuito passa. E' un caso estremo e lo stop e' dichiarato.
- Una rotazione scritta come `o = 32'({o,o} >> 1)` in un ciclo di 20 passi o piu' non finisce: e' Verilator da solo che non finisce, non il traduttore.

## Cosa ho controllato e trovato giusto

- **Lettura** delle ultime correzioni in `standard.py`, `turns.py`, `cxx.py`: nessun errore trovato leggendo.
- **Circuiti scritti a mano**, circa 160: FIFO anche tra due clock, arbitri, banchi di registri AXI-lite, cache a 2 vie, code di istruzioni, TCAM, UART, processore a stack, divisori, moltiplicatori di Booth, FIR, CRC, griglie sistoliche, router con crediti, clock spenti da latch, clock divisi, reset sincronizzati, interface, union, enum, struct. Tutti "0 differenze", oppure due risposte con un avviso vero, oppure uno stop gia' scritto nei documenti.
- **Circuiti a caso** da quattro generatori miei: 250 giudicati uguali (22 `genb`, 58 `genc`, 107 `gene`, 63 `genl`), 0 diversi. Uno si e' fermato con lo stop scritto nel piano (regola R2: `=` in un processo con clock, letto da un altro), uno era lento per colpa di Verilator. Per `genb` gli altri circuiti superavano i 60 secondi e non contano.
- **Contro Icarus**: 119 circuiti a caso dell'ultimo generatore uguali, 0 diversi (22 non girano su Icarus). Sui circuiti a mano le sole differenze erano errori noti di Icarus o forme con avviso.
- **Sbagli messi apposta** (`misread.one`) in 25 circuiti miei: 73 prove, 52 visti, 19 senza effetto, 2 fermati, 0 scusati.
- **Tempi**: circa 30 circuiti grandi (griglie 32x32 e 16x16, mesh 8x8, code da 96 posti, catene da 1.500 stadi). Il piu' lento, la mesh 8x8, 134 secondi e 1,1 GB con la macchina carica; cresce in proporzione ai router. Nessun rilievo.

## Cosa non ho controllato

- La lista intera dei casi noti e le prove del progetto (era chiesto di non farlo).
- Il giudizio dei casi noti con le correzioni proposte; quella di F2 non e' stata scritta in codice.
- I circuiti a mano con porte ad array o con `automatic` nei blocchi non girano su Icarus: li' il confronto e' solo con Verilator.
- Il codice di `solver.py`, `proof.py`, `starts.py` e `schedule.py` riga per riga: li ho provati solo da fuori, con i circuiti.
- `unseen.py` sui miei circuiti.

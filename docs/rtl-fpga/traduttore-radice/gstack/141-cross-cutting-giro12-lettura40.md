> **Quarantesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il lettore, sul codice `40fe3a20`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 320-326).

NON PULITO — CRITICO 0, ALTO 1, MEDIO 0, BASSO 3, AVVISO 0

# Lettura 40, lettore C (trasversale), 29/12/2026, commit 40fe3a20

**In una riga:** il traduttore non ha dato nessun valore sbagliato sui circuiti che ho scritto. L'ALTO è nel **giudice**: la correzione della causa 311 (lettura 39) non funziona per le memorie di più di 64 parole, per un nome scritto in due modi. Una memoria di 128 byte in cui **ogni scrittura è sbagliata** esce `same`.

| N. | Voto | Che cosa | Circuito | Dove |
|---|---|---|---|---|
| C1 | ALTO | Il giudice scusa uno sbaglio nostro in una memoria di più di 64 parole (`same`, "values that the C++ of Verilator does not define") | `findings/f1m.sv`, `j4.sv`, `j14.sv` | `check.py:106` e `:169` |
| C2 | BASSO | Avviso falso su ogni macchina a stati scritta con `XXX = 'x` nell'`enum` | `findings/v01.sv`, `v02.sv` | `standard.py:329` (`SIZES`), `asks` |
| C3 | BASSO | `misread.py` e `unseen.py` chiamano "no difference" sbagli che si vedono appena il reset si spegne | `findings/d03.sv` | `unseen.py`, `together` |
| C4 | BASSO | `misread.py`: su griglie scritte in un modulo solo il giudice riceve uno sbaglio **diverso** da quello che il programma ha controllato | `findings/d04.sv` | `check.py`, `judge` |

Tutto si rifà con `source /tmp/rev_g40_c/env.sh; export FRONT_PLAIN=all`. `tools/hand.py FILE:TOP 'codice' CLOCK` cambia l'albero che legge il traduttore, come `misread.py`, ma con uno sbaglio scelto a mano.

## C1 (ALTO). Memoria di più di 64 parole: lo sbaglio è scusato
```
module f1m (input logic clk, we, input logic [23:0] d, input logic [6:0] a, output logic [7:0] q);
  logic [7:0] mem [128];
  always_ff @(posedge clk) begin if (we) mem[a] <= d[15:8]; q <= mem[a]; end
endmodule
```
Senza sbaglio: `0 differenze (... proved for all the states)`, nessun avviso. Sbaglio nostro: la posizione letta 24 invece di 8.
```
python3 -I ../../../../../tools/hand.py /tmp/rev_g40_c/findings/f1m.sv:f1m "[n['lsbp'][0].update(name=\"5'h18\") for n in nodes if n['type']=='SEL' and n['lsbp'][0]['name']==\"5'h8\"]" clk=2
SAME CIRCUIT IN 2000 TICKS: False
JUDGE: same | 0 differenze (... proved 2 of 3, NOT PROVED f1m.mem; 325 values that the C++ of Verilator does not define, or gets wrong (Runner.junk); NOTE line 4: bits that are read past the end of a vector)
```
- `d[15:8]` ha un valore solo, per lo standard e per ogni Verilator. Noi scriviamo 0 sempre. L'esito è `same`.
- Lo stesso circuito con 64 parole (`f1s.sv`): `different`, 472 differenze.
- **Lo trova anche `misread.py` così com'è:** su `j4.sv` (finestra di 8 bit in una riga da 96, tabella di 128 parole) lo sbaglio numero 578 del seme 0 (un `88` letto `89`) dà `same`, con 111 valori "non definiti" (`tools/turns.py`). Con byte enable (`j14.sv`, 256 parole) lo stesso.
- **Causa:** la dimostrazione lo sa. Ho stampato quello che mette in `Proof.wrong`: `j4.mem`, con `sure` vero. Ma sopra 64 parole la memoria ha un nome solo (`proof.py:1658`, la coppia `net.names[v]`), e il banco chiama la parola `j4.mem[85]`. `n in wrong` non la trova mai. Fino a 64 parole i due nomi sono uguali.
- La stessa ricerca c'è in `hidden` (riga 169, l'altra scusa della causa 311). Lì non sono riuscito a far uscire un esito buono: con una nota "only with -O0" (`j7.sv`) una memoria di 128 parole dà `unwarned`, che conta come errore, e una di 32 (`j8`) dà `different`.
- **Attenuante, detta chiara:** il testo dice `NOT PROVED f1m.mem`. Lo conto ALTO perché l'esito è quello buono, il circuito è una memoria di quattro righe, ed è lo stesso difetto che la lettura 39 ha votato ALTO (`gstack/138`, A2) e `CONSEGNA.md`, causa 311, dice corretto.
- **Le corse non se ne accorgono:** `misread.py` lo chiama `DECLARED`, e quello non fa fallire la prova.
- **Correzione provata** (`tools/fixcheck.py`), riga 106: `n in wrong or n.partition("[")[0] in wrong`. Con questa `f1m` e `j4` con lo sbaglio danno `different`; `f1m`, `j4`, `t01`, `t02`, `r1` senza sbaglio restano `same`. La riga 169 va corretta nello stesso modo (non provato). Non l'ho provata sui casi noti.

## C2 (BASSO). Avviso falso con `XXX = 'x` in un `enum`
```
module v02 (input logic clk, input logic a, output logic b); typedef enum logic [1:0] {A, B, X = 2'bxx} t; assign b = a; endmodule
```
```
python3 -I check.py /tmp/rev_g40_c/findings/v02.sv v02 - clk=2
0 differenze (...; NOTE a digit x or z as the condition of a `generate if`, or of a `?:` that is worked out before the circuit is there: for the standard it is false, for Verilator and here it is true: line 1)
```
- Nel circuito non c'è nessun `generate if` e nessun `?:`. `v01.sv` è la macchina a stati classica con `XXX = 'x`: stesso avviso. È un modo di scrivere molto comune.
- C'era già nel commit di prima (`base/`, provato su `h02.sv`). L'avviso non scusa differenze.
- **Causa:** `SIZES` mette il valore di un `ENUMITEM` fra i posti "dove si chiede un numero" (`ways`), e `conditions` prende ognuno di quei posti per una condizione.
- **Correzione (non provata):** in `conditions` usare solo le condizioni di `GENIF`, i `?:` e quelle dentro le funzioni; per un `ENUMITEM` solo i `?:` che ha dentro.

## C3 (BASSO). "No difference" con il reset quasi sempre acceso
`unseen.together` fa girare i due circuiti 2.000 tick, ma il reset è un ingresso a caso come gli altri: è acceso circa metà del tempo e il circuito non va mai avanti.
```
python3 -I /tmp/rev_g40_c/tools/walk.py /tmp/rev_g40_c/findings/d03.sv:d03 40 rst_n
0 LT read as LTE | with the reset released it differs at tick 161
...
d03 {'LOST': 5, 'seen by together': 26, 'no difference in both': 8, 'stops': 1}
```
- Su `d03` (un sequenziatore con contatori) 5 dei 13 sbagli chiamati "no difference" cambiano le uscite entro 170 tick. Su `f01` 1 di 4, su `b03` 0 di 4.
- Sulle 160 prove di `CONSEGNA.md` riga 117 ("49 che non cambiano niente") l'effetto è piccolo: rifatte, 1 su 51 cambia le uscite (`n5.sv`, prova 1, al tick 8).
- Quelli persi che ho dato al giudice (4) li vede tutti: è lo strumento che conta male, non il giudice.
- **Correzione:** tenere il reset spento dopo i primi tick in metà della corsa.

## C4 (BASSO). `misread.py`: due sbagli diversi con la stessa chiave
`misread.one` mette lo sbaglio in un albero appena letto. `check.judge` chiama prima `netlist.clocks_of(t)`, che da questa versione passa da `made` e quindi da `mixed.py`: l'albero cambia (`d04`: da 701 a 857 nodi), e la stessa chiave sceglie un altro posto.
```
python3 -I /tmp/rev_g40_c/tools/two.py /tmp/rev_g40_c/findings/d04.sv:d04 20
d04 nodes before and after clocks_of: 701 857 | keys with another mistake: 5 of 20
a01 nodes before and after clocks_of: 2649 2673 | keys with another mistake: 2 of 20
```
- Succede solo quando il clock non è scritto (`FILE.sv:TOP`, o una riga dei casi noti senza clock). Tocca proprio le griglie di calcolo.
- Con sbagli miei ha dato un falso `EXCUSED` su `d04`: il giudice aveva ricevuto un altro sbaglio, che non cambia la rete (`tools/judged.py`). Con gli sbagli di `misread.py` così com'è, 14 prove su `d04`: nessun falso `EXCUSED`.
- **Correzione:** in `judge` mettere lo sbaglio prima di cercare i clock, o cercarli su un altro albero.

## Cosa ho verificato
- **105 circuiti scritti da me** (`findings/puliti/`), 74 giudicati interi con `check.py` e `FRONT_PLAIN=all`, gli altri con uno sbaglio messo a mano o solo tradotti. Quelli tradotti danno 0 differenze. Ci sono: matrici sistoliche con i bordi, bfloat16 e fp8 a mano, corsie vettoriali con maschere, softmax con tabella, code di emissione, router con canali virtuali e crediti, SECDED, DMA con descrittori, arbitri, TLB, ROB, FFT, moltiplicatore Booth, decompressore, clock spenti, FIFO asincrone, più clock, latch, trace, BIST, contatori, interfacce.
- **Fermate:** una sola, una `struct` non impacchettata, già nella sezione 3 del piano.
- **Sbagli messi a mano, di tipi che `misread.py` non ha** (senza un segnale nella lista, `if` tolto o rovesciato, un processo perso, `<=` letto come `=`, una posizione più 1, una scrittura in un'altra variabile, `NOT` perso): su 11 circuiti (circa 80 sbagli che cambiano le uscite) il giudice li ha visti tutti, tranne quelli di C1. I pochi "EXCUSED" usciti li ho rifatti: erano C4, o una mia modifica ai file mentre la prova girava.
- Uscite che sono un clock o un clock spento, con sbagli apposta (6): viste tutte.
- `unseen.py` su `d03`, `f01`, `b03`: 64 visti, 8 circuito uguale.
- Icarus 12 su 41 circuiti: circa 22 non li legge. Una differenza sola, il reset attivo basso prima del primo fronte (`b04`), già scritta nel piano.
- **Tempi della sola traduzione:** griglia 16x16 con istanze 18 s, 32x32 in un modulo 32 s, crossbar 32x32 da 64 bit 24 s, router 5 porte e 4 canali 25 s, coda di 64 posti 12 s. Nessuno in minuti, su una macchina carica.
- Documenti: righe dei file del piano e 81 famiglie di `scale.py` controllate, giuste. Non è vero, per le memorie sopra 64 parole, "Corretti" della causa 311 in `CONSEGNA.md`.

## Cosa NON ho verificato
- La correzione di C1 sui casi noti, e quelle di C2, C3 e C4.
- Se la riga 169 può dare un esito buono con uno sbaglio in una memoria grande: non ho trovato un circuito.
- Griglie 64x64 e il giudizio intero dei circuiti ingranditi: solo tradotti.
- Il giudice intero su `w2` (crossbar 16x16) non è finito nel tempo che gli ho dato (circa un minuto, macchina carica).
- I file di ChiBench dal posto 4.000: non aperti.

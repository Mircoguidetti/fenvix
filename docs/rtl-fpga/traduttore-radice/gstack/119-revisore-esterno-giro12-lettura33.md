> **Trentatreesima lettura del giro 12 (28/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `e4496ac3`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 239-247).

NON PULITO: 0 CRITICO, 5 ALTO, 1 MEDIO, 1 BASSO, 1 AVVISO

I cinque ALTO sono tutti nel **giudice** (`bench.py`): non vede uno sbaglio messo apposta in un circuito che un progettista scrive davvero. Nel **traduttore** non ho trovato nessun valore sbagliato, nessuna rottura, nessuna fermata falsa e nessun tempo lungo.

| N. | Voto | Dove | Che cosa succede |
| --- | --- | --- | --- |
| A1 | ALTO | `bench.py:86` e `:774` | Memoria con più di 1.024 parole: non riceve mai i valori cercati. Un processore con SUB che fa ADD passa come uguale (con 1.024 parole si vede, con 2.048 no) |
| A2 | ALTO | `bench.py`, `climb`, `follows`, `leaf` | Il limite di una somma di prodotti, di 5 addendi, o di due parole della stessa memoria contro un numero non si prova: `<` e `<=` scambiati passano (luminanza, Mandelbrot, totale di 5 canali) |
| A3 | ALTO | `bench.py:295` (`CONE = 300`) | Tabella di 512 posti (seno per un PWM) confrontata con un segnale: `>=` scambiato con `>` passa |
| A4 | ALTO | `bench.py:422` (`not low`) | Clock preso da un bit alto di un contatore (`posedge cnt[23]`): il fronte non succede mai. Il giudice dice "uguale, 100% dei bit mossi" anche con tutto quel blocco sbagliato |
| A5 | ALTO | `bench.py:427` e `follow` | Molte condizioni insieme sulle stesse cose (finestra 16 x 16 in un'uscita VGA): mai vere insieme. Con tutte le sottrazioni cambiate in somme il giudice dice "uguale" |
| M1 | MEDIO | `check.py:26` (`TICKS = 150`) | Banco di 160 registri con indirizzi sparsi: 10 confronti persi su 25 non si vedono |
| B1 | BASSO | avviso "writes in part and then reads as a whole" | Avviso falso su `rq[a][k]`, con `k` di 2 bit e 4 posti tutti scritti dallo stesso processo |
| V1 | AVVISO | indice `m[4'(i)]` con `i` con il segno | Per lo standard metà delle scritture non succede; Verilator e noi le facciamo; nessun avviso |

Come rifare tutto: `. /tmp/rev_g33_b/env.sh`, poi da `/tmp/rev_g33_b/findings`:
- `python3 -I ../tools/rulefile.py FILE t "vecchia>nuova[:bit]"` cambia **tutti** i nodi di un tipo, come farebbe una regola sbagliata, e chiama il giudice intero (`check.judge` con `spoil`, come `mutants.py`). `same` = non lo vede.
- `python3 -I ../tools/accuse.py FILE t NODO NUOVO` cambia un nodo solo.
- `python3 -I ../tools/witness_values.py` calcola il circuito giusto e quello sbagliato su valori scelti: dice che lo sbaglio cambia davvero qualcosa.

I circuiti non toccati danno tutti `0 differenze`: il traduttore lì è giusto, è la prova che è debole.

## A1. ALTO: memorie sopra 1.024 parole
Circuito `j08_cpu_async.sv`: piccolo processore a un ciclo, memoria di programma interna da 2.048 parole (8 KB), letta senza registro.
```
j08_cpu_async.sv  sub>add  -> same       (SUB fa ADD)
j08_cpu_async.sv  ult>ule  -> same       (SLTU sbagliato)
j08b_1024.sv      sub>add  -> different  (lo stesso circuito con 1.024 parole)
accuse j08 nodo 96 const0  -> same       (funct7 == 0x20 mai vero)
```
Lo stesso in `k02_dualport_soc.sv` (memoria di 4.096 byte, nodo 17: `x == 8'h1b` perso, `same`) e in `k03_microcode.sv` (microcodice da 2.048 parole, nodo 104: condizione persa, `same`).
Perché: `if v in net.memory_ids and words > LARGE: new[v] = [r.getrandbits(w) ...] if k == 1 else old[v]`. Le parole sono numeri a caso una volta sola, senza `aims` e senza `scene`: un'istruzione precisa non esce mai.
È la causa 218 (trentunesima lettura), chiusa solo fino a 1.024 parole. Il piano, sezione 4, dice "parole di una memoria interna" senza dire il limite: **è una frase non vera sopra 1.024**.
Correzione: a ogni tick scrivere i valori cercati in poche decine di posti (anche quelli che le porte di lettura guardano in quel momento), non in tutti; e dire il limite nel piano.

## A2. ALTO: il limite di somme con più pezzi
```
s08.sv       a + b + c + d + e > 300001        ult>ule -> same
j05_luma.sv  77*r + 150*g + 29*b >= 32769      ule>ult -> same
j04_mandel   x*x + y*y > 4                     slt>sle -> same
j03_twowords m[a] + m[b] < 40001               ugt>uge -> same
s02 (x*z >>> 8) > 1000, s11 x*z < -100000, s20 a*b + c*d < 2000000001, r09 (a > b && a+b > 60001): accuse -> same
```
Il limite si raggiunge: `s08` con 65535 x 4 + 37861; `j05` con r=0 g=197 b=111; `s20` con 39982*50021 + 60379*1; `r09` con 30001 e 30000; `s02` con 16000*16; `s11` con 1000 * -100 (tutti calcolati con `witness_values.py`); a mano: `j04` con x=2, y=0; `j03` con le parole 20000 e 20001.
`s08` non si vede nemmeno con 1.500 tick.
Perché: `follows` manda tutto quello che manca su un pezzo solo; se non ci sta, resta `climb`, un bit alla volta per 200 prove, che si ferma prima. In `j03` tutte le parole di una memoria sono una foglia sola (`("mem", m)`), quindi le due parole sono sempre uguali e la somma è sempre pari.
Correzione: riempire gli addendi uno alla volta (dal più grande al più piccolo); una foglia per ogni porta di lettura. E, più importante: **scrivere nel risultato quanti confronti non sono mai arrivati al limite**. `limits` lo sa già (`met`), ma non lo dice a nessuno. Così il punto cieco si vede da solo.

## A3. ALTO: tabella grande contro un segnale
`j10_wdt.sv`: tabella di 512 x 14 (un quarto di seno), `pwm <= s >= saw`. `uge>ugt -> same`. Testimone: ph=8, saw=507: giusto 1, sbagliato 0.
Lo stesso con 1.024 x 16 e un ingresso (`s22.sv`, nodo 2060, `same`).
Perché: la tabella diventa una catena di `mux` con più di 300 nodi; `cone` dà `None`, quindi `forward` non la calcola e l'altro lato non può seguirla.
Correzione: il tetto a tempo speso, non a numero di nodi (calcolare 2.000 nodi una volta costa poco).

## A4. ALTO: un clock preso da un bit alto di un contatore
`q01.sv`, la cosa più comune che si scrive su una scheda FPGA:
```
always @(posedge clk ...) cnt <= cnt + 1;   wire slow = cnt[23];
always @(posedge slow ...) begin s <= s == 9 ? 0 : s + 1; led <= s[0] ? led ^ sw : {led[6:0], led[7]}; end
```
```
q01.sv xor>or:8    -> same      (tutti gli XOR sui led)
q01.sv add>sub:32  -> same      (s + 1 diventa s - 1)
circuito non toccato: "0 differenze (... 100% of the bits moved)"
```
`askaim.py` sul nodo 53 (il fronte di `slow`): 0 situazioni su 54 lo accendono, e 0 domande dirette su 200.
Perché: il fronte vuole `cnt = 24'h7fffff`. È il bit 23 di una somma, e `aim` entra in una somma solo se il pezzo comincia dal bit 0 (`and not low`); se no risponde "come viene".
Stessa causa: `r10.sv`, `s[32:16] > 100001`, `same`.
Il "100% dei bit mossi" qui inganna: gli stati a caso muovono i bit, ma quel blocco non è mai partito per un fronte vero.
Correzione: per un pezzo alto di una somma, cercare anche i bit bassi (tutti 1 con un `+ 1`); e contare, per ogni processo, quante volte è partito davvero: zero volte va scritto nel risultato.

## A5. ALTO: più condizioni insieme sulle stesse cose
`b06_vga.sv`: uscita VGA 640 x 480 con un quadrato 16 x 16 (`dx >= 0 && dx < 16 && dy >= 0 && dy < 16`, dentro la parte visibile).
```
b06_vga.sv sub>add      -> same   (tutte e due le sottrazioni diventano somme)
nodo 48, sempre fondo   -> same   (il colore del quadrato non esce mai)
```
Con molti più tick la differenza esce (al 913): non è uno sbaglio senza effetto. `askaim.py` sul nodo 47: 0 situazioni su 54, 0 domande dirette su 200.
Perché (probabile, non seguito passo per passo): ogni confronto fissa per conto suo tutti i bit di `x` e `sx`, il secondo non va più d'accordo e la situazione si butta.
Non succede sempre: la stessa finestra scritta su soli ingressi (`j11`, `j14`, `j15`) si vede.
Correzione: quando le condizioni hanno foglie in comune, provare più valori della prima e tenere quello che fa vere anche le altre, valutando in avanti.

## M1. MEDIO: 450 tick in tutto, anche se le situazioni sono migliaia
`m02_csr.sv`: 160 registri a indirizzi sparsi di 12 bit, come i CSR di un RISC-V: 2.825 situazioni. Ho provato 25 confronti persi: 10 non visti; di questi uno rifatto con il giudice intero (nodo 3378, un indirizzo che non risponde più): `same`.
Il limite è scritto in parte (CONSEGNA, causa 204, "con 512 posti se ne provano circa 56"), quindi MEDIO e non ALTO: con 160 posti pesa ancora.
Altri due sbagli rari passano per lo stesso motivo: `c04.sv` (calcolatrice a pila, divisione con il segno che diventa senza: `same`, si vede al tick 738) e tre passi della normalizzazione in un sommatore a virgola mobile (`f05.sv`).
Correzione: numero di tick legato al numero di situazioni.

## B1. BASSO: un avviso falso
`n02.sv`: `rq[a][i]` scritto per tutti i 4 posti e poi letto come `rq[a][k]`, con `k` di 2 bit, nello stesso processo: esce "a vector ... that a process writes in part and then reads as a whole, or in bits that it does not write itself". Il processo legge solo bit suoi; tutti i Verilator danno lo stesso valore. Esce anche su un arbitro a turno normale (`p05_xb.sv`). Con l'indice fisso (`n03.sv`) non esce.

## V1. AVVISO: `m[4'(i)]`
`v12.sv`: `for (int i = 0; i < 16; i++) m[4'(i)] <= 8'h11;`. `i` ha il segno e la conversione di larghezza lo tiene (6.24.1): per `i` da 8 a 15 l'indice è negativo e lo standard non scrive niente. Icarus fa così (0), tutti i Verilator e noi scriviamo (0x11).
L'avviso c'è per `q[i]` con `i` di 2 bit con il segno (`v02`), per `2'(i >>> 3)` (`v09`) e per `2'(of + 1)` (`v10`), ma manca per `2'(i)` con una variabile sola: `v01` (vettore a più dimensioni), `v03` (array), `v07`, `v11`, `v12` (nei cicli). È una forma comune: la chiedono i controlli di stile.

## Cosa ho verificato / cosa NON ho verificato
**Verificato, traduttore**
- Circa 100 circuiti scritti a mano (FIFO fra due clock, arbitri, cache, TLB, CRC, SHA-256, clock spenti, reset asincroni, SPI, I2C, bus con interfacce, pacchetti, `generate`, tabelle iniziali, conti con il segno), quasi tutti con `FRONT_PLAIN=all`: nessun valore sbagliato. Due si fermano, un anello combinatorio e un latch chiuso su sé stesso (`l07`, `l08`), con un messaggio.
- Circa 580 circuiti a caso di un generatore nuovo (`tools/gen_des.py`), dei quali circa 225 anche con `-O0`: nessun `different`, `unwarned`, `broken` o `slow`. Una ventina li rifiuta Verilator con un errore interno suo.
- Circa 260 circuiti a caso contro Icarus (circa 45 non girano): 7 differenze senza avviso. Una è la forma V1 (e da lì l'ho trovata); una è uno sbaglio di Icarus con due `$countones` (rifatto a mano); una (`des8105`) è una lettura con indice negativo, limite già scritto nel piano (capita leggendo il circuito, non rifatta a parte). Vedi sotto per le altre.
- Tempi della sola traduzione su 12 circuiti grandi (CRC su 512 bit, coda di 48 posti con matrice delle età, incrocio 32 x 32, 256 moltiplicatori, vettori di 1.024 bit): al massimo 36 s, e il tempo segue il numero di nodi.

**Verificato, giudice**
- Circa 2.000 sbagli messi in una cinquantina di circuiti. Quelli "non visti" sono finding solo dove ho provato che cambiano qualcosa: molti altri sono copie di un nodo che non servono a niente.
- Scuse per un avviso che parla d'altro: 27 sbagli su circuiti di due risposte con `spoil`, 16 regole sbagliate su circuiti noti e 6 su uno mio passate dal giudice senza `spoil`: nessuno scusato. 3 danno `no witness`, che conta come errore.

**NON verificato**
- Quattro differenze con Icarus non spiegate fino in fondo: `des6024`, `des8079` e le due "after x" (`des8004`, `des8044`). In `des6024` il conto a mano sul primo valore dà il nostro.
- Non ho provato le correzioni proposte, né se questi cinque buchi ci sono anche nella versione di prima (`base`): lì il giudice non parte da solo, manca il modulo `abbassa`.
- Non ho rifatto `blind.py`, `starts.py`, `variants.py`, `known.py`, né i generatori già pronti.
- Non ho riletto riga per riga le correzioni sui valori iniziali (`driven_twice`, `shared_starts`, `early_numbers`): solo 4 circuiti miei le toccano.

Nota sull'indipendenza: una volta, con un comando troppo largo, ho visto una riga dell'uscita di un lavoro che non era mio (forse di un altro lettore), su un circuito `f5`. Non l'ho usata.

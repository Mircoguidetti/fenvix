> **Quarantanovesima lettura del giro 12 (31/12/2026): NON pulita per questo lettore.** Rapporto salvato così come l'ha scritto il lettore, sul codice `898bf37e`. I rilievi sono corretti, o scritti fra i limiti, dopo questa lettura (`CONSEGNA.md`, cause 387-393).

NON PULITO: CRITICO 0, ALTO 2, MEDIO 0, BASSO 2, AVVISO 0

Nessun valore sbagliato, nessun avviso mancante, nessuna rottura, nessuno sbaglio messo apposta che il giudice abbia scusato. I due ALTI sono tempo e memoria su codice normale. Non sono nati con le ultime correzioni: la riga del primo è la stessa in `base/`, il secondo l'ho misurato uguale con `base/`.

| # | Voto | Cosa | Circuito | Misura |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Un rotatore di byte da 512 corsie (4.096 bit), scritto con un `generate for` per stadio, chiede da 2,9 a 4,3 GB. Il giudice si ferma con "more than 3 GB of memory". La causa è una riga sola, e si corregge | `findings/v/v03.sv`, `w1_512.sv` | 74 s e 4.279 MB; Verilator da solo 2,2 s e 161 MB |
| 2 | ALTO | Allocatori con canali virtuali scritti con cicli e un segnale "trovato" in un solo `always_comb`: minuti e gigabyte a misure piccole | `findings/f/f01_16.sv`, `m/m01_8.sv`, `m/m02_4x4.sv` | 16 porte: 149 s e 2,3 GB; quattro router da 4 canali: 74 s e 1,35 GB |
| 3 | BASSO | Avviso falso "bits past the width of a calculation of more than 64 bits" su ogni incrocio di parole larghe con due indici | `findings/q/w2.sv`, `w3.sv` | corretto e provato con mezza riga |
| 4 | BASSO | Avviso falso "a variable that a process of logic reads before, in the text, it writes it" su stadi in un vettore solo | `findings/t/n01.sv`, `n03.sv` | |

I tempi sono di processore (traduzione e avvisi), più la lettura degli alberi, con `tools/tr.py`, che fa gli stessi passi di `scale.py one`.

## 1. ALTO: il rotatore di byte da 512 corsie chiede 4 GB

**Circuito** (`v/w1_512.sv`, la forma più piccola):
```
module w1 #(parameter N = 512, L = $clog2(N))(input clk, input [N-1:0][7:0] d, input [L-1:0] sh, output logic [N-1:0][7:0] o);
  logic [L:0][N-1:0][7:0] t; assign t[0] = d;
  for (genvar i = 0; i < L; i++) for (genvar j = 0; j < N; j++) begin : g assign t[i+1][j] = sh[i] ? t[i][(j + (1 << i)) % N] : t[i][j]; end
  always_ff @(posedge clk) o <= t[L];
endmodule
```
`v03.sv` è lo stesso con la scelta fra rotazione a sinistra, a destra e spostamento, più uno spostamento largo e un conto dei bit: il modo solito di allineare i dati di una memoria di tensori.

**Comando:** `python3 -I tools/tr.py findings/v/w1_512.sv` (e gli altri)

| corsie | `w1` memoria | `v03` memoria | file `sched` di `w1` |
| --- | --- | --- | --- |
| 128 | 189 MB | 280 MB | 53 MB |
| 256 | 678 MB | 1.011 MB | 262 MB |
| 512 | **2.910 MB** (38 s) | **4.279 MB** (74 s) | **1.300 MB** (`v03`: 1.870 MB) |

La memoria cresce di 4 volte a ogni raddoppio. Il giudice con il suo limite (`tools/lim.py`, `check.once(..., check.MEMORY, ...)`): `v03.sv slow | more than 3 GB of memory | 30 s`. Verilator da solo: `Walltime 2.191 s ... allocated 161.016 MB`.
Lo stesso rotatore con un `always_comb` e due cicli (`w3_512.sv`) chiede 3,4 s e 50 MB; con gli stadi in un array normale (`w2_512.sv`) 631 MB.

**Riga:** `schedule.py` 45, `with open(found[0]) as h: root = json.load(h)`. Il file è quasi tutto spazi all'inizio delle righe, uno per ogni livello, e qui i livelli sono migliaia (il più profondo 4.112): a 256 corsie sono 262 MB, e **8 MB senza gli spazi**. `tree.py` (`dumped`) gli spazi li toglie già mentre legge (il motivo l'aveva trovato la quarantasettesima lettura); `schedule.py` legge per conto suo ed è rimasto fuori.

**Correzione provata** (`tools/fix_sched.sed`, poi tolta): `root = json.loads("".join(iter(lambda: "".join(map(str.lstrip, itertools.islice(h, 9999))), "")))`, come in `tree.py`.
`w1_512`: da 2.910 a **506 MB**. `w1_256`: da 678 a 244 MB. `v03`: da 4.279 a 2.186 MB, cioè sotto il limite del giudice ma ancora tanto: il resto non l'ho cercato. Lo stesso `json.load` è in `sample.py` 79. Una famiglia di `scale.py` con questa forma manca: quella che c'è ("lanes that move in stages") usa un array.

## 2. ALTO: allocatori con canali virtuali in un solo `always_comb`

**Circuiti.** `f01`: N porte, 4 canali per porta, 4 priorità; per ogni uscita si cerca dal puntatore a turno il primo ingresso libero, con `break`. `m01`: la parte di controllo di un router da 5 porte e V canali (assegna i canali, poi l'incrocio), con cicli e un segnale `f1` al posto dei `break`. `f06`: l'allocatore di `f01` senza priorità e senza `break`.

**Comando:** `python3 -I tools/tr.py FILE`

| circuito | traduzione | avvisi | memoria |
| --- | --- | --- | --- |
| `f01_8` (8 porte) | 6 s | 23 s | 488 MB |
| `f01_16` (16 porte) | 49 s | 100 s | **2.325 MB** |
| `f06_16` | 7 s | 12 s | 438 MB |
| `f06_32` | 54 s | 31 s | **2.901 MB** |
| `m01_4` (un router, 4 canali) | 4 s | 13 s | 322 MB |
| `m01_8` (un router, 8 canali) | 20 s | 53 s | 1.416 MB |
| `m02_4x4` (quattro router da 4 canali) | 16 s | 57 s | 1.351 MB |

Verilator da solo: 9,5 s su `f01_16`, 6 s su `m01_8`. I valori sono giusti (`f01_4` e `m01_2`: 0 differenze). `f01_8`, `f06_16` e `m01_4` danno gli stessi tempi con `base/`.

**Perché non è già nel piano.** La sezione 3 parla di allocatori 64x64 (56 s e 1,1 GB per un giro) e di un ciclo doppio con un `break` "da 32x32 in su, dove il tempo è di Verilator stesso". Qui bastano 16 porte, il tempo è nostro e non di Verilator, e senza `break` è lento lo stesso (`f06`). `f01_16` ha le stesse 4.096 caselle dell'allocatore 64x64 a un giro, e costa quasi tre volte il tempo. I quattro router fanno pensare a circa 5 minuti e 5 GB per una rete 4x4: è un conto in proporzione, **non misurato**. Se per voi la famiglia è già coperta da quella riga, il voto scende a MEDIO, perché i numeri scritti lì fanno credere che 16 porte costino poco.

**Dove va il tempo** (`tools/pf.py`): in `f01b_8` (come `f01_8`, senza il `%`) gli avvisi rifanno il lavoro sugli alberi (`tree.py` `doubts`, 60 s su 75 con il profilo acceso). Nella traduzione il tempo è sparso: `find_early` fa girare il processo una volta prima di quella vera, e ogni casella con un indice che cambia rifà una scelta fra tutte le porte (`graph.py` `choose`, `extract`, `insert_at`). Non ho trovato una riga sola da cambiare.
**Correzione che farei:** tenere in memoria la scelta già fatta per lo stesso indice e la stessa variabile finché nessuno la riscrive (`rq[i][v]` non cambia mai nel processo, e viene riletta per ogni priorità). Non provata. Se non si fa, scrivere questi numeri nella sezione 3, con le caselle (uscite x ingressi x canali x priorità) e non con le porte.

## 3. BASSO: avviso falso sugli incroci di parole larghe

**Circuito** (`q/w2.sv`): `input [7:0][3:0][128:0] f; ... always_ff @(posedge clk) if (e) o[0] <= f[s][t]; else o[1] <= f[~s][t];`
**Uscita di `check.py` con `FRONT_PLAIN=all`:** `0 differenze (... proved for all the states, 2 limits all tried; NOTE line 2: bits past the width of a calculation of more than 64 bits, that the C++ of Verilator does not take away)`.
**Perché è falso:** il C++ quei bit li toglie: `o[4U] = ((0xfffffffeU & o[4U]) | (1U & __Vtemp_2[4U]))` e `o[8U] = (3U & (... | (2U & (__Vtemp_5[4U] << 1U))))`; con `-O0` li toglie `VL_ASSIGNSEL_WW`. Esce anche su `w3`, `f01` e `m01`.
**Riga:** `cxx.py`, `shift`, il ramo `SHIFTL`: dopo uno spostamento a sinistra i bit giusti restano `right`, invece di `right + first`. Così `2 & (x << 1)`, con un solo bit giusto in `x`, sembra leggere un bit sbagliato.
**Correzione provata, poi tolta:** `right += first * (right < ALL)` prima del `return`. L'avviso sparisce da `w2`, `w3`, `f01_4` e `m01_2`, e su `m01_2` gli altri tre avvisi restano. Non ho rifatto i casi noti: va controllato che non sparisca un avviso vero.

## 4. BASSO: avviso falso sugli stadi in un vettore solo

**Circuito** (`t/n03.sv`): `logic [2:0][3:0] s; for (genvar k = 0; k < 2; k++) ... always_comb begin t = '0; for (int i = 0; i < 4; i++) t[i] = s[k][i] & b[i]; s[k+1] = s[k] ^ w[k]; end`
**Uscita:** `N: a variable that a process of logic reads before, in the text, it writes it: for the standard it has the value of the time before there ...: n03.s at line 4`
**Perché è falso:** il processo legge `s[k]` e scrive `s[k+1]`: sono elementi diversi, e per lo standard (9.2.2.2.1) il processo riparte quando cambia `s[k]`. Senza il ciclo (`n02.sv`, `n04.sv`) l'avviso non esce, e nemmeno con un array normale (`n05.sv`). È il modo solito di scrivere le iterazioni di un arbitro iSLIP (`t01`).
**Riga:** `netlist.py`, `in_other_bits`, `place`: un indice fatto con la variabile di un ciclo dà `None`, e allora conta come letto il vettore intero.
**Correzione:** per un posto che cambia tenere la parte fissa più esterna (`s[k]` intero) invece di tutta la variabile. Non provata.

## Cosa ho verificato

- **Circa 80 circuiti scritti a mano**, come li scriverebbe chi progetta un chip: array sistolici (a pesi fermi e a uscite ferme, con pacchetti, struct, interfacce), moltiplica-accumula bf16, fp32, fp8 e a virgola fissa a blocchi, alberi di somme, softmax con tabella, quantizzazione, unità vettoriali con 3 larghezze, banchi con ECC e arbitri, rete a maglia 2x2 e anello, FIFO fra due clock, clock spenti con latch, scelta fra due clock, AXI con burst, coda di comandi HBM, ROB, coda di emissione, TLB, liste concatenate, DMA, motori sparsi, decodificatori, CRC, SECDED, Booth, divisori, radice. Tutti uguali a Verilator con `FRONT_PLAIN=all`, la maggior parte anche dimostrati per tutti gli stati. Quelli rifiutati da Verilator o fermati li ho riscritti.
- **117 forme piccole e comuni** (`tools/idioms.py`, senza `-O0`): 0 valori sbagliati, 4 fermate, tutte già nella sezione 3 (struct non impacchettate due volte, `$countbits`, code). Una la rifiuta Verilator.
- **Circuiti a caso con generatori miei**: `gen_few.py` (corsie scritte in uno fra pochi banchi, il codice nuovo di `assign`; 416, di cui 222 con `FRONT_WIDE=4`, righe fisse e anche contro `-O0`), `gen_ovl.py` (due o tre processi sugli stessi bit, `=` e `<=` insieme; 187), `gen_two.py` (due clock che si muovono insieme, latch, clock spenti, reset fatti con un clock; 357). Nessun diverso e nessun "senza avviso"; le doppie risposte (39, tutte di `gen_ovl.py`) sono dell'esito "two answers", cioè con l'avviso.
- **Sbagli messi apposta:** `misread.py` su 3 circuiti (12 sbagli: 11 visti, 1 che non cambia niente); `tools/mis2.py`, con altri tipi di sbaglio (bit spostati, `<=` letto come `=`, condizioni negate o perse, segno perso, spostamento girato), su 13 circuiti (74 sbagli: 55 visti, 14 che non cambiano niente, 5 fermati, 0 scusati); `unseen.py` su 3 circuiti (72 sbagli: 60 visti, 12 che non cambiano il circuito).
- **Tempi a misure vere**, sotto 25 s e 1,5 GB: array 64x64 in un processo, 128 corsie di permutazione, unità vettoriale da 4.096 bit, coda da 64 comandi, ROB da 128, ordinatore bitonico da 64, 64 FMA bf16, 64 sommatori fp32, iSLIP 32x32 a 3 giri con parole da 512 bit (28 s), 4 banchi da 4.096 x 1.024 bit, macchina a 120 stati e 80 registri. Più lenti ma in proporzione alla misura: maglia 6x6 di router (76 s, 1,3 GB) e 1.024 celle come istanze (34 s, 1 GB). L'incrocio 32x32 con un arbitro a matrice per uscita (`d06_32`) chiede 104 s e 2,8 GB: il piano ha già una forma simile (`vcal.sv`, 85 s e 0,9 GB), quindi non lo conto, ma qui la memoria è tre volte tanto e andrebbe scritto.

## Cosa NON ho verificato

- Il secondo simulatore: Icarus non legge quasi nessuno dei miei circuiti (interfacce, `automatic` nei blocchi, porte ad array). Dove tutti i Verilator sono d'accordo ma lo standard dice altro mi sono fidato degli avvisi.
- Le correzioni proposte sui casi noti: provate solo sui circuiti scritti sopra, nella mia copia, e poi tolte.
- I circuiti grandi sono solo tradotti, non giudicati (tranne `v03`, che il giudice non finisce). Una rete 4x4 intera non l'ho misurata.
- Le prove del progetto (`known.py`, `standard_check.py`, `scale.py`, `blind.py`) non le ho rifatte.

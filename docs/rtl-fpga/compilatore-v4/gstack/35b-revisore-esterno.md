# Revisione esterna del commit 8b4e1c05

**Ambito A (ultime modifiche alla prima parte): PULITO** (0 critici, 0 alti, 1 medio, 0 bassi)
**Ambito B (lotti e ordine degli invii): NON PULITO** (0 critici, 3 alti, 2 medi, 3 bassi)

Nessun programma con valori sbagliati trovato, in nessuno dei due ambiti.

## Cosa ho verificato
- **A:** diff `e2ac52b3..5714919c` letto. `separate_reads` nuova e vecchia danno lo stesso insieme su 769 chip (`s/separate_same.py`). `own_memories` passa, e i due guasti nuovi più quello cambiato sono presi (`s/scope_a.py`). Numeri 261 guasti, 3.838 e 4.869 cambiamenti a macchina, 242 righe in `mutants.txt`: ricontati, giusti. `coverage_check.py rules`: tutto bene.
- **B, prove rifatte:** `golden.py` 753 su 753; `golden.py --against` 563 su 563 contro `5714919c`; `test_batches.py programs` su 500 semi nuovi e `check` su 100 semi nuovi: passano; 8 guasti scelti, tutti presi.
- **B, chip vero:** PicoRV32 su 4 FPGA con `--exchange 700 --batches 4 --row-cost 4.7`, uguale all'interprete per 200 cicli.
- **B, documenti:** le 20 righe della tabella di `RISULTATI-lotti-invii.md` contro `batches-measure.json`: 0 differenze (`s/tables.py`). Strada B, raccolta, K di serie e `MEM_MASK` 12 × 8 tornano con i log.

## Cosa NON ho verificato
- Le corse intere di guasti e cambiamenti a macchina (si fanno altrove).
- Rocket a 64 core e lr10 non ricompilati: numeri solo contro i log.
- I comandi del LEGGIMI per creare l'ambiente da zero non li ho rifatti.
- I chip dei rilievi B2, B3 e B4 sono costruiti da me: non ho visto quei casi su un chip vero. B1 invece esce sul PicoRV32.

---

## B1. ALTO: `--row-cost` con 16-17 cifre fa cadere il compilatore o sceglie tagli peggiori senza dirlo
**Dove:** `batches.py`, `cut`: `size *= cost.numerator`, `last = ... * cost.denominator` in `int64`, con `FAR = 1 << 60`. Appena cicli × denominatore passa 2^60 i conti sono sbagliati. Un costo scritto come lo stampa Python (235/134 = `1.7537313432835822`) ci arriva con poche centinaia di cicli.

**Regole violate:** §2.5 («i conti si fanno con frazioni esatte», «si scelgono i tagli con la fine più bassa»); §2.1 («con X = 0 si sceglie sempre come oggi, qualunque siano costo e K»), perché cade anche senza `--exchange`.

`bash s/pico_cost.sh` e `bash s/pico_cost0.sh` (PicoRV32 vero, 4 FPGA):
```
cost 1.7537313432 K 2 exit 0         period ... 919.5223880592
cost 1.7537313432835822 K 2 exit 1   ValueError: min() iterable argument is empty
X=0, long cost: exit 1               ValueError: min() iterable argument is empty
```
`python s/cost_overflow.py` (ultimo XSEND a 2.965, come la FPGA 3 del Rocket): stesso costo, tagli peggiori e nessun avviso.
```
1.7537313432835822 -> ([2965], 2993.06) | best [100, 2100, 2965] 2975.52
```
`python s/cost_random.py`, 600 casi: 249 cadono, 96 danno tagli non migliori, 255 giusti.

**Perché le prove non lo vedono:** `COSTS` in `test_batches.py` ha solo denominatori piccoli.
**Rimedio:** interi di Python (`dtype=object`) quando `cicli × denominatore + righe × numeratore` supera un limite sicuro, oppure rifiutare il costo con un messaggio. Aggiungere a `COSTS` `Fraction('1.7537313432835822')`.

## B2. ALTO: con `--exchange` il periodo può uscire più lungo di quello del programma di oggi
**Dove:** `compila4.py`, `candidates`, riga `left = [...]`. La seconda sistemazione delle memorie si prova solo se **nessun** candidato sta. Con X > 0, se quello di oggi non sta ma quello che manda presto sì, la seconda prova non parte e il programma di oggi non è più fra i candidati.

**Regole violate:** §2.4 (il calendario di oggi resta candidato), L5 («mai più lungo»). È falsa anche la frase di `RISULTATI-lotti-invii.md`: «il periodo non è mai più lungo di quello del programma di oggi».

`bash s/level136.sh 3 2x1 3` (3 FPGA, toro 2x1, L 3, R 45, Rn 8, riga di comando vera):
```
senza --exchange: FPGA 1 ErroreParti -> once more with the memories placed in another way -> VCPL 89, ultimo XSEND 86
con --exchange 1: FPGA 1 ErroreParti; early XSENDs: period 96; nessuna seconda prova
program of today, X 1: period 90 | with --exchange 1: period 96
```
**Rimedio, provato su una copia:** calcolare `left` solo sui candidati con `exchange` 0. Lo stesso comando dà periodo 89. Aggiungere questo chip alle prove.

## B3. ALTO: un chip compila senza `--exchange` e con `--exchange` viene rifiutato, anche se il programma di oggi andrebbe bene
**Dove:** `compila4.py`, `choose` e `make_batches`; `check_batches.py`, limite `steps > period`. La scelta guarda solo il periodo. Se il candidato più corto ha più passi di raccolta del periodo, la compilazione si ferma senza provare l'altro.

Chip: 8 FPGA, 100 parole da 16 bit per FPGA, ognuna letta da tutte le altre, toro 4x4.
`python s/exchange_ring.py 100 0 4x4`, poi `... 100 13 4x4`, poi `python s/today_fits.py 13`:
```
X 0:  compiled, vcpl 87 ... run: None        (uguale all'interprete)
X 13: ErroreCompila4 controllo del programma finito: {'batches': {'too many steps of collection': [(0, 100), ...
X 13 program of today: period 100 errors {}  (100 passi, periodo 100: passa il controllo)
```
Il compilatore preferisce un programma più corto che poi rifiuta. Con X 1 non passa nessuno dei due, e il chip viene rifiutato lo stesso; con X 30 compila.
Il §2.8 dice che un errore ferma, ma né LEGGIMI né RISULTATI dicono che `--exchange` può rifiutare un chip che senza compila.

**Rimedio:** se il controllo trova solo limiti del core v4, riprovare con il programma di oggi prima di rifiutare. Se non passa neanche quello, dire di alzare X o compilare con 0, e scriverlo nel LEGGIMI. Aggiungere un chip così alle prove.

## B4. MEDIO: senza `--exchange`, il controllo può costare minuti e GB
**Dove:** `check_batches.py`, `collection`, `for k in range(10000 ...)`. Se i passi superano il periodo il ritardo cresce sempre: il ciclo fa tutti i 10.000 Vcycle e tiene tutti gli eventi in memoria. Il caricatore v4 si ferma prima (`chiede(len(passi) <= p.vcpl)`), qui no. Succede anche con X = 0, dove il limite dovrebbe solo avvisare.

Stesso tipo di chip, toro 12x8, senza `--exchange`; compilatore di `5714919c` (`s/ring_old.py`, `s/ring4g_old.py`) contro quello di oggi (`s/exchange_ring.py`, `s/ring4g.py`):

| Parole per FPGA | Prima | Oggi |
| --- | --- | --- |
| 400 | 8,7 s, 142 MiB | 49,5 s, 1.030 MiB |
| 1.000 | 23,6 s, 288 MiB | 136,5 s, 2.511 MiB |
| 2.000, tetto di 4 GB messo da me | compila, 38,9 s, 526 MiB | **MemoryError** |

I tempi sono con altri lavori sulla macchina. Il numero nell'avviso non ha senso: «96676 valori in coda» dipende solo da dove si ferma il ciclo.
**Rimedio:** se `len(steps) > period` non simulare la coda; il primo limite basta.

## B5. MEDIO: è falsa la frase che giustifica il non aver rifatto il Rocket
**Dove:** `RISULTATI-lotti-invii.md`, §1: «quei giri [10-19] non hanno cambiato nessuno dei casi fissati che già compilavano (L1)».
`golden.txt` di `53cc8cdd` (correzioni del giro 9) contro `6863ab5a` (giro 10): cambia l'impronta del **programma** di tre casi che già compilavano.
```
edge memories placed again, N 4       2d14a85a29ac1d99 -> 84a6f2474547d1fc
edge memories placed again, N 1       1d27a631e99c9c5a -> 4a25a5158be7b67b
edge idle memories placed again, N 1  98836b17082a0fc6 -> eaaeed524ea797fc
```
Inoltre L1 confronta con `5714919c`, cioè dopo quei giri: non può dimostrarlo. Non dico che il programma del Rocket sia cambiato: non è provato né in un senso né nell'altro.
**Rimedio:** correggere la frase, e rifare il Rocket oppure scrivere che non è stato rifatto.

## B6. BASSO: «Più corto in 699, più 23 solo spostando gli alberi»
**Dove:** `RISULTATI-lotti-invii.md`, L5. I 23 sono **dentro** i 699: in `test_batches.py` il secondo contatore è `x['period'] < period and any('spostati' ...)`, cioè la stessa condizione più un'altra.
**Rimedio:** «più corto in 699, 23 dei quali con alberi spostati».

## B7. BASSO: «tutti i 20 tipi di errore del controllo»
**Dove:** `RISULTATI-lotti-invii.md`, L8. Sono 18: `len(test_batches.kinds())` dà 18, e il log `test-batches.txt` ne elenca 18.

## B8. BASSO: «oggi 194 nel programma uscito»
**Dove:** `RISULTATI-lotti-invii.md`, §2, registri di rete. La misura è con N 4, e lì il valore è **193** (`RISULTATI-compilatore-v4.md` §2: `935 / 193`; nel log la FPGA 3, seme 3, ha `(935, 193, 720)`). 194 è quello di N 1.

## A1. MEDIO: il LEGGIMI spiega male `--a-caso`, e il comando con più FPGA fallisce
**Dove:** `LEGGIMI.md` riga 20, aggiunta in `8b4e1c05`: «vuole `--a-caso 10` in `esegui.py` (valori a caso ogni 10 cicli)».
- 10 è il **seme**, non l'intervallo: `r = random.Random(x.a_caso)`. Gli ingressi cambiano a ogni ciclo; i registri si mettono a caso solo all'inizio, se non si dà `--ogni K`. Lo dice anche l'uso in testa a `esegui.py`: `[--a-caso SEME [--ogni K]]`.
- Con il comando scritto subito sopra (`esegui.py CHIP.fnx NOME --tolti ...`) il PicoRV32 passa su 1 e 2 FPGA; su 4 esce:
```
DIVERSO: registri a caso: il chip deve avere anche i registri delle letture anticipate (NOME.lavoro/chip.fnx)
```
Con `NOME.lavoro/chip.fnx` al posto di `CHIP.fnx` esce `UGUALE`. Chi segue il LEGGIMI legge «DIVERSO» su un programma giusto.
**Rimedio:** «vuole `--a-caso SEME --ogni 10`, e come chip `NOME.lavoro/chip.fnx`».

---
Gli script sono in `/tmp/x20-w/s/`, le uscite in `/tmp/x20-w/out/`. `/tmp/x20` non è stato modificato.

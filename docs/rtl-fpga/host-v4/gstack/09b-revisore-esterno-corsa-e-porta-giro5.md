**0 critici, 1 alto, 1 medio, 2 bassi. Corsa (caricatore, run, backend, places): PULITO. Porta (cl.c, aws.c e loro prove): NON PULITO, per 1 alto che sta nelle prove, non in `cl.c`.**

Revisore esterno indipendente, 25/12/2026, copia `/tmp/rev9-ext`. In `src/` non ho trovato nessun difetto: i quattro rilievi riguardano che cosa vedono le prove.

## Cosa ha verificato / cosa NON ha verificato

**Verificato leggendo** (prima di aprire i rapporti 08 e 08b): `src/{cl,aws,backend,run,places,common}.c` interi, buona parte di `image.c` e `check.c`, `include/`, `machines/cl.cpp`, le prove; il circuito dello scambio e della macchina v4; la parte del driver XDMA che muove le parole (`libxdma.c`).

**Verificato con prove mie** (semi e casi nuovi, tutto GIUSTO salvo dove scritto):

| Prova | Esito |
| --- | --- |
| Accessi persi solo sui registri, solo sulla DMA, o su tutti e due; silenzi di 40 µs, 4, 60 e 250 ms (16 sequenze, 25 programmi, 1-3 FPGA) | nessun valore sbagliato, nessun blocco |
| Host fermo 22-62 ms (più dell'attesa di 20 ms) con le FPGA che vanno avanti, in punti a caso di ogni azione (12 sequenze, circa 38 fermate avvenute) | nessun errore falso, nessun lotto o credito perso |
| La DMA muove una parte delle parole e poi dà errore (6 sequenze) | 20 errori dichiarati, nessun valore sbagliato |
| `cl.py --often lost_access`, 12 sequenze da 990000 | GIUSTO |
| `cl.py`, 6 sequenze da 991000 con AddressSanitizer e UBSan | GIUSTO |
| `runs.py`, 150 sequenze da 880000; `reset.py`, 3 casi da 4400 | GIUSTO |
| 25 guasti miei circa in `run.c`, `backend.c`, `cl.c`, `aws.c` | quelli non visti e che contano sono in P2, P3, C1 |

**Rilievi vecchi (08, 08b), riprovati:**
- C1 di 08b (letture perse con una buona in mezzo): **chiuso**. 10.684 scritture di 1-3 parole con disegni a caso di 12 risposte perse e conti vicini a 2^32: 4.302 giuste, 6.382 con errore, 0 sbagliate in silenzio.
- M1 di 08 (`--openings` si fermava presto e dava errori falsi): **chiuso**. 89 punti sparsi su tutta la strada (4.000 punti, 1-3 FPGA): 54 giusti, 35 con errore dichiarato, nessun errore falso. Ma la correzione ha lasciato indietro un numero: vedi P1.
- B1 (segnali che restano bloccati) e B2 (crediti di un lotto di un'altra FPGA): **chiusi**, i due guasti ora sono visti.

**Non verificato:** la FPGA vera (qui non c'è); la prova 8 con il banco a due orologi di E3 (le sue cartelle non sono in questa copia); le prove lunghe di `github/run.txt` intere, che girano altrove; `check.c` prima della riga 150, che non ho letto riga per riga.

## P1. ALTO, porta: due guasti della prova 7 non sono visti, e la prova della terza FPGA non tocca mai la terza FPGA

**Dove:** `lab/rtl-fpga/host-v4/tests/faults.py`, riga 28 (`'third': ... '--among', '988', '1090'`), guasti alle righe 156 e 157.

**Contratto:** incarico §3, prova 7: "guasti messi apposta, tutti visti".

**Prova:**
```
python3 tests/faults.py --only "the registers of the third FPGA" "half of the addresses" --processes 2
right   third   no fault third: RIGHT
MISSED  third   the registers of the third FPGA not looked at: RIGHT
MISSED  third   half of the addresses of the rings not looked at: RIGHT
0 of 2 seen
WRONG
```
Il primo è uscito non visto due volte su due.

**Perché.** I punti di `every_point()` oggi sono 4.000, in quest'ordine:

| Programma | scritture perse | letture perse | silenzi di 4 ms |
| --- | --- | --- | --- |
| 1 FPGA | 0-93 | 94-267 | 268-535 |
| 2 FPGA | 536-769 | 770-1227 | 1228-1919 |
| 3 FPGA | 1920-2285 | 2286-2959 | 2960-3999 |

I punti 988-1089 sono letture perse con **2** FPGA. Il numero 988 torna solo se i silenzi non si contano: 94+174+234+458 = 960, e 988 è la 28ª scrittura con 3 FPGA. È la spiegazione più probabile: l'intervallo è stato calcolato senza i silenzi. In git non si vede: elenco e intervallo sono entrati insieme, nel commit `4c782f5d`.

**Conseguenza:** `faults.py` finisce con `WRONG` (guasti 113 e 114 dell'elenco: parti `2 3` e `0 3` di `github/run.txt`). La prova 7 non chiude. La libreria consegnata è giusta: guarda tutti i registri di tutte le FPGA. Ma se domani si rompe quel controllo, questa prova non lo dice, e il danno sarebbe uno scambio acceso con un indirizzo sbagliato, cioè la FPGA che scrive dove non deve.

**Correzione, provata:** con `--among 1948 2050` tutti e due i guasti sono visti ("FPGA 2 is turned on with an address th..."). Meglio non scrivere numeri a mano: scegliere i punti per programma e tipo (3 FPGA, scrittura persa), e far fallire la prova se nessun punto scelto ha 3 FPGA.

## P2. MEDIO, porta: nessuna prova vede una DMA che si ferma a metà e poi dà errore

**Dove:** `machines/cl.cpp`, funzione `dma` (righe 319-359); la riga di `src/aws.c` che resta scoperta è la 46, `return done == bytes ? 0 : -1;`, **oggi giusta**.

**Contratto:** prova 7 (guasti tutti visti, o scritto perché non contano) e banco fedele al driver.

**Prova:**
1. Il driver vero lo fa: `libxdma.c` righe 3461 e 3696, `return done ? done : rv;`. Una richiesta si divide in più trasferimenti quando l'anello dei descrittori ricomincia (riga 2999). Se il secondo fallisce, il programma riceve prima un conto corto e poi, se richiama, l'errore.
2. Nel banco una DMA o dà errore subito, o va corta e la chiamata dopo continua: "prima corta, poi errore" non è mai simulato apposta.
3. Guasto mio in `aws.c`: `return done ? 0 : -1;`. Le prove `dead`, `lost`, `cl`, `map` e `late` dicono tutte `RIGHT`.
4. Con lo stesso guasto e un banco che fa quel caso (`/tmp/rev9-ext-build/w/host-v4`, `tests/mine.py part 6 780000`):
```
DIFFERENT: sequence 780001 ... WRONG VALUE after a DMA that stops half way: memory m0_2
DIFFERENT: sequence 780003 ... WRONG VALUE after a DMA that stops half way: memory m0_0
```
   Con la libreria consegnata lo stesso comando dice `RIGHT`.

**Conseguenza:** oggi nessuna. Ma una modifica di una parola in quella riga darebbe memorie sbagliate senza errore, con tutte quelle prove verdi.

**Correzione:** aggiungere al banco "una parte mossa, poi EIO" (in lettura e scrittura) e il guasto all'elenco di `faults.py`.

## P3. BASSO, porta: un controllo di `cl_read` che nessuna prova guarda

**Dove:** `src/cl.c` riga 115, `|| *d == UINT64_MAX`. È la seconda strada, la DMA, quando un registro diretto risponde tutti uno.

**Prova:** tolto quel pezzo, `dead`, `lost` e `map` dicono `RIGHT`. Il guasto non è né in `faults.py` né fra quelli spiegati.

**Conseguenza:** la porta darebbe per buono il valore di una scheda che non risponde. Non ho trovato un caso in cui il programma finale dia un risultato sbagliato, per questo è basso.

**Correzione:** il guasto nell'elenco, con una prova che legge un registro diretto a scheda muta e vuole l'errore; oppure la spiegazione.

## C1. BASSO, corsa: l'ordine "prima gli stati, poi gli errori" non è provato

**Dove:** `src/run.c`, funzione `look()`: `v4_errors` si legge dopo gli stati, ed è l'ordine giusto.

**Prova:** spostata la lettura degli errori prima degli stati, `runs` dice `RIGHT`. Il guasto non è in `faults.py` né fra quelli spiegati.

**Conseguenza:** con l'ordine sbagliato, un errore nato fra le due letture sfuggirebbe a quel giro. È un ragionamento sul codice: non ho un caso con un valore sbagliato, per questo è basso.

**Correzione:** un errore acceso dal modello fra le due letture, oppure la spiegazione nell'elenco.

## Risposta alle domande

- **(a) valore sbagliato senza errore, (b) blocchi, errori falsi, lotti o crediti persi o doppi, (c) scritture fuori posto, (d) resti del programma di prima:** non ho trovato nessun modo, né leggendo né provando.
- **Le prove di chiusura:** la 7 oggi non chiude (P1) e ha tre buchi (P2, P3, C1). Sulla 8 non posso dire niente per la parte E3. Sulle altre non ho trovato niente che le smentisca, ma non le ho rifatte intere.
- **Il banco:** fedele in quello che conta, tranne il caso di P2.
- **Per chiudere la porta:** basta correggere P1 e rilanciare `faults.py`.

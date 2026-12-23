# Risultati di O8 (A1): le memorie solo in 1 core su N (22/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a
startup di chip. Qui non ci sono numeri di mercato. Piano: `PIANO-O8.md`. Programmi e uscite: `lab/rtl-fpga/o8-memorie/`
(`esegui.sh` rifà tutto). Costo 0 €. Nessun file di compilatore, motore, ISA o RTL è stato cambiato.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** il VCPL di 217 compilazioni, con le memorie dove le mette il compilatore di oggi oppure solo in 1 core
  su 2, 4 o 8, su tre chip: Gemmini 16×16, Rocket a 64 core su 8 FPGA e **lr10 vero** (tutte le 8 FPGA della versione senza
  lo stato morto; le FPGA 4 e 7 di quella intera). Che i programmi con O8 di Gemmini e del 64 core sono giusti (§5).
  Registri, istruzioni e core usati.
- **STIMATO:** la velocità (formula di `../fase2/NUMERI.md` §1, con 250 MHz e t_x da 0 a 10 µs: nessuno dei due è misurato
  su 8 FPGA; 2,74-6,38 µs è la stima per lr10 di `../lr10-fnxir/RISULTATI-LR10.md` §4); i core per FPGA (URAM, BRAM e LUT
  divisi per quello che usa un core; le LUT vengono da Yosys, non da Vivado).
- **RIPORTATO** da `../lr10-fnxir/RISULTATI-LR10.md` (altro lavoro di stasera): il modo di convertire e dividere lr10 e di togliere lo
  stato morto, usati qui com'è, e i VCPL di lr10 senza O8 a 266 e 320 core (tre FPGA rifatte qui: 1, 5 e 6, stessi numeri).
- **NON verificato, e perché:** i core per FPGA della sintesi vera (serve Vivado, fase 3); il VCPL con il compilatore
  dell'ISA v4 (non esiste ancora: questi sono programmi ISA v1, come i numeri di N4); i programmi di lr10 contro
  l'interprete (si compila una FPGA alla volta, quindi non c'è un programma intero da correre: su lr10 si controlla solo
  che `LLD` e `LST` stiano nei core giusti); lr10 con altri semi della divisione fra FPGA (un seme solo).
- **Accanto al confronto va detto:** Gemmini a 80 core **non passa le regole di oggi sui registri** (1.792 per i calcoli,
  256 per la rete, `compila_v2.py`), e non le passa già senza O8 (§4).

## In breve

1. **Mettere le memorie in 1 core su N costa poco o niente.** A pari core il VCPL cambia in mediana fra −0,3% e +1,8% (stesso
   seme, §1), con N 2, 4 e 8, su tutti e tre i chip; confrontando le mediane fra loro fino a +2,5%. Il caso peggiore è un seme di
   Gemmini a +8,5%, che si evita provando 2-3 semi.
2. **Ma il 58% di core in più dà poca velocità in più.** Su lr10 intero, da 266 a 420 core per FPGA la macchina va **1,08-1,12 volte** più
   veloce; a 331 core, meno core, va uguale o meglio: **1,09-1,15** (STIMATO, con i t_x stimati per lr10; con t_x 0, il limite alto,
   1,13-1,15 e 1,14-1,20). Dal tetto di 320 a 504 core non cambia niente (1,01).
   **Il guadagno di lr10 viene dai core in più, non da O8 in sé.** I 266 / 320 core contano 2 URAM di dati per core, che servono al 64 core e a
   Gemmini. lr10 senza la memoria del banco di prova ne usa 1: un core da 1 URAM di dati starebbe in 331 / 398 anche senza O8, con lo stesso
   VCPL (2.570). O8 serve perché lo **stesso** motore ospiti anche memorie da 64 KiB (il 64 core, Gemmini, la memoria del banco di
   prova di lr10) senza perdere core.
3. **Il motivo più probabile:** in ogni FPGA c'è una fila di 90-99 istruzioni che si aspettano una con l'altra, 1.260-1.386 cicli che nessun numero di
   core toglie (MISURATO, §2); da circa 390-430 core in su pesa più del lavoro da dividere. **La soluzione è un lavoro già fatto in parte:** la
   corsia (`../corsia-calendario/`), che accorcia l'attesa fra due istruzioni in fila. Va provata su lr10 insieme a O8.
4. **Il core di oggi non arriva a 420 core con O8 da solo** (STIMATO, §3): con programma e dati nelle URAM e il buffer degli `XSEND` da 512
   voci si arriva a **331 / 398**. Per lr10 basta così: gli altri core oggi non servono alla velocità.
5. **Raccomandazione: tenere O8, con N = 4, e non spendere giorni per passare da 331 a 420 core** finché la fila di istruzioni non è più corta.
   O8 serve comunque: senza, un motore che ospita anche memorie da 64 KiB ha al più 266 / 320 core, e ogni core in più vale per chip più
   grandi e per più copie insieme.
   N 4 non dà mai meno core di N 2 o di N 8, e nel VCPL costa come loro; N 2 è il piano B, provato anche su lr10. Attenzione: sul 64
   core a k 100 N 4 supera i 256 registri di rete in un seme su 3 (289); il rimedio è al §4.
   **N = 4 è una scelta del coordinatore (23/12/2026), non una decisione di Mirco: Mirco può cambiarla fino alle sintesi.**

## 1. Quanto cresce il VCPL a pari core (MISURATO)

Mediane, minimo e massimo sui semi di KaHyPar. "Costo" confronta la stessa divisione di partenza, seme per seme (mediana;
fra parentesi minimo e massimo). *Questo confronto a coppie è stato aggiunto dopo aver visto i primi numeri; la regola
scritta prima (differenza fra mediane sotto la variazione fra i semi = "non distinguibile") dà "non distinguibile" su Gemmini e
64 core; su lr10, FPGA 4, la differenza si distingue ma è piccola: +17 cicli (N 4) e +13 (N 8) contro 8 di variazione, cioè +0,7% e +0,5%.*

| Chip e core per FPGA | semi | senza O8 | N 2 | N 4 | N 8 |
| --- | --- | --- | --- | --- | --- |
| Gemmini 16×16, k 80 | 8 | 3.962 (3.895-4.257) | 3.960, costo +0,1% (−0,5..+0,4) | 4.063, costo +0,2% (−0,2..+8,5) | 3.994, costo +0,3% (−0,2..+1,6) |
| Gemmini 16×16, k 126 | 3 | 3.864 (3.700-3.901) | | 3.869, costo +0,1% (+0,1..+0,2) | 3.857, costo +0,1% (−0,2..+1,0) |
| Gemmini 16×16, k 266 | 3 | 3.526 (3.489-3.573) | | 3.478, costo −0,3% (−3,2..+0,4) | |
| 64 core, k 126 | 3 | 4.989 (4.876-5.189) | | 5.097, costo +0,7% (−0,4..+4,5) | 5.059, costo +0,4% (+0,3..+1,4) |
| 64 core, k 151 | 3 | 3.992 (3.928-4.231) | | 4.037, costo +1,1% (−0,3..+1,7) | 4.013, costo +0,5% (−2,7..+1,8) |
| 64 core, k 256 | 3 (N 2: 1) | 3.044 (2.927-3.148) | 2.979, costo +1,8% | 3.000, costo +1,1% (−1,4..+2,8) | 3.020, costo +0,5% (−0,8..+1,4) |
| **lr10, FPGA 4, k 320** | 3 | 2.586 (2.585-2.593) | | 2.603, costo +0,4% (−0,2..+0,9) | 2.599, costo +0,5% (−0,5..+0,5) |
| **lr10, FPGA 7, k 320** | 1 | 2.958 | | 2.964, costo +0,2% | |
| **lr10 senza stato morto, FPGA 5, k 331** | 3 | 2.602 (2.570-2.852) | 2.603, costo +0,1% (−0,3..+1,3) | 2.570, costo −0,3% (−1,3..0,0) | |
| **lr10 senza stato morto, FPGA 5, k 420** | 3 | 2.665 (2.535-2.682) | | 2.676, costo +1,0% (+0,4..+1,9) | 2.714, costo +1,2% (1 seme) |

**Le 4 compilazioni previste da N4, seme 1, contro i numeri di allora:** 64 core k 256: 2.927 → N 4 2.958 (+1,1%), N 8 2.942
(+0,5%). Gemmini k 80: 3.969 → N 4 3.963 (−0,2%), N 8 3.961 (−0,2%). Lo strumento, senza O8, ridà 2.927 e 3.969 e mette tutte
le 1.106 memorie nello stesso core di allora.

**Un caso peggiore c'è:** Gemmini k 80 con N 4 ha un seme su 8 a +8,5%. Con N 8 il peggiore è +1,6%. Il rimedio costa solo tempo
di macchina: provare 2-3 semi e tenere il migliore.

## 2. Quanto si va più veloci con i core in più

### lr10 intero, 8 FPGA, senza lo stato morto (MISURATO il VCPL, STIMATA la velocità)

| Core per FPGA | N | VCPL della macchina: seme 1 / mediana / seme migliore | velocità contro 266, t_x 2,74 µs | t_x 6,38 µs | t_x 0 |
| --- | --- | --- | --- | --- | --- |
| 266 (prudente) | senza O8 | 3.074 / 3.074 / 2.929 | 1 | 1 | 1 |
| **331** (§3) | 4 | 2.570 / 2.570 / 2.568 | **1,11-1,15** | 1,09-1,12 | 1,14-1,20 |
| 331, se il core ha 1 URAM di dati | senza O8 | 2.570 / 2.602 / 2.570 | 1,11-1,15 | 1,09-1,12 | 1,14-1,20 |
| 400 | 2 | 2.407 / 2.770 / 2.407 | 1,09-1,22 | 1,07-1,17 | 1,11-1,28 |
| **420** | 4 | 2.710 / 2.676 / 2.584 | **1,11-1,12** | 1,08-1,09 | 1,13-1,15 |
| 320 (tetto) | senza O8 | 2.607 | 1,10-1,14 | 1,08-1,11 | 1,12-1,18 |
| 504 (tetto) | 4 | 2.583 | contro 320: 1,01 | 1,01 | 1,01 |

VCPL di ogni FPGA (seme 1, da 0 a 7): 266 senza O8: 2.796 2.813 2.437 2.801 2.779 2.823 **3.074** 2.811 (RIPORTATO); 331 N 4: 2.517 2.514 2.550 2.540
2.510 **2.570** 2.556 2.534; 331 senza O8: 2.507 2.513 2.548 2.522 2.501 **2.570** 2.568 2.543; 420 N 4: 2.431 2.369 2.188 2.300 2.353 **2.710** 2.691 2.283; 504 N 4: **2.583** 2.335 1.945 2.257 2.320 2.522 2.285 2.355.
Altri semi (2 e 3) solo sulle FPGA 5 e 6, le più lente, a 266, 331 (senza O8 solo la 5), 400 (la 5) e 420 core.

**Una FPGA media guadagna di più della macchina** (la mediana delle 8 va da 2.806 a 2.361, 1,19 con t_x 0), ma la macchina aspetta la più lenta, e a
420 core è la 5 (con il seme 1, quasi uguale la 6). La 5 ha la fila più lunga (99) e manda più parole di tutte (965); perché resti indietro non è
stato misurato. Fra N 2 a 400 e N 4 a 420 non si distingue: la FPGA 5 da sola, cambiando
solo seme, va da 2.382 a 2.788. Il revisore del giro 3 ha rifatto la FPGA 5 con altri 3 semi: con 6 semi la mediana è 2.606 a 331 core (N 4), 2.680 a 400
(N 2) e 2.630 a 420 (N 4) (valori in `gstack/06-esterno-giro3.md`;
non sono in `risultati/` né in `esegui.sh`). L'1,22-1,28 di N 2 viene da un seme solo su 6.

**Perché i core in più servono poco (fila MISURATA, `risultati/minimo-lr10sm.txt`; che sia lei il freno è STIMATO).** In ogni FPGA c'è una fila di 90 istruzioni (99 nella FPGA 5) in cui ognuna aspetta
il risultato di quella prima, e ogni attesa dura 14 cicli: 1.260-1.386 cicli, senza contare i viaggi fra core. Il lavoro invece si divide: circa
487.000 istruzioni per FPGA sono 1.833 per core a 266 core, 1.473 a 331, 1.161 a 420. Da circa 390 core in su la fila
pesa più del lavoro, 430 se si contano anche gli invii e le copie del programma finito (1.289 per core a 420) (nella FPGA 5, che ha 361.000 istruzioni e la fila più lunga, già da 260). Il VCPL resta circa il doppio della fila: il resto sono i viaggi
fra core e le attese, che qui non sono stati separati.

"Stato morto" sono i registri che nessuna uscita del chip legge
(`../lr10-fnxir/RISULTATI-LR10.md` §3); senza toglierli lr10 non arriva all'obiettivo, con o senza O8. Margine sul traguardo (clock × (35,96 µs − t_x) /
VCPL, sopra 1 si arriva a 3 volte Verilator): 2,9-3,2 a 331 core e 2,7-3,1 a 420,
contro 2,4-2,7 a 266 senza O8 (RIPORTATO quest'ultimo; STIMATI).

### Due FPGA di lr10 com'è, con più semi

| FPGA di lr10 | core senza → con O8 | N | VCPL senza → con (mediane) | velocità, t_x 0 | t_x 2 µs | t_x 10 µs |
| --- | --- | --- | --- | --- | --- | --- |
| 4 (3 semi) | 266 → 420 (prudente) | 4 | 2.844 → 2.346 | **1,21** | 1,17 | 1,10 |
| 4 (3 semi) | 266 → 420 | 8 | 2.844 → 2.369 | 1,20 | 1,17 | 1,10 |
| 4 (3 semi; N 8: 1) | 320 → 504 (tetto) | 4 / 8 | 2.586 → 2.359 / 2.364 | **1,10** / 1,09 | 1,08 | 1,05 |
| 4 (331: 1 seme) | 266 → 331 (LUT del core di oggi, §3) | 4 | 2.844 → 2.550 | 1,12 | 1,10 | 1,06 |
| 7 (3 semi) | 266 → 420 | 4 | 2.923 → 2.364 | **1,24** | 1,20 | 1,11 |
| 7 (1 seme) | 320 → 504 | 4 | 2.958 → 2.316 | **1,28** | 1,23 | 1,13 |

- Questa tabella è della versione **intera** di lr10, FPGA 4 e 7 soltanto, e serve per la variazione fra i semi: la sua FPGA 0 ha un
  VCPL di 31.918 per due contatori di debug, e ferma tutto (RIPORTATO). La versione giusta è quella della tabella sopra.
- I numeri sono senza lo spostamento di alberi (−2,5% di VCPL sulla FPGA 1, RIPORTATO): è lo stesso per tutte le forme.

### Rocket a 64 core con il carico che si stimava per lr10 (MISURATO il VCPL, STIMATA la velocità)

Prima di avere lr10 il piano usava il 64 core su pochi core come modello del suo carico (2.298 operazioni per core a 266 core
per FPGA). **lr10 vero ne ha la metà** (1.153, RIPORTATO `lr10-fnxir/risultati/conti-lr10.txt`): questa tabella vale quindi per un chip
grande il doppio di lr10, non per lr10.

| Caso | core per FPGA (k della corsa) | N | VCPL (3 semi) | velocità, t_x 0 | t_x 2 µs | t_x 10 µs |
| --- | --- | --- | --- | --- | --- | --- |
| prudente | 266 (k 80) | senza O8 | 6.084 (5.978-6.361) | 1 | 1 | 1 |
| | 400 (k 120) | 2 | 4.985 (4.884-5.155) | 1,22 | 1,20 | 1,15 |
| | 420 (k 126) | 4 | 5.097 (4.971-5.227) | 1,19 | 1,18 | 1,13 |
| | 420 (k 126) | 8 | 5.059 (4.895-5.202) | 1,20 | 1,18 | 1,14 |
| tetto | 320 (k 96) | senza O8 | 5.689 (5.135-5.969) | 1 | 1 | 1 |
| | 480 (k 144) | 2 | 4.823 (4.049-4.979) | 1,18 | 1,16 | 1,12 |
| | 504 (k 151) | 4 | 4.037 (3.915-4.302) | 1,41 | 1,36 | 1,25 |
| | 504 (k 151) | 8 | 4.013 (3.823-4.309) | 1,42 | 1,37 | 1,26 |
| LUT di oggi (§3) | 331 (k 100), prudente | 4 | 5.681 (5.335-5.819) | 1,07 | 1,07 | 1,05 |
| | 398 (k 120), tetto | 4 | 4.912 (4.791-5.164) | 1,16 | 1,14 | 1,10 |

Il rumore qui è grande: fra k 80 e k 96 i semi cambiano il VCPL del 6-15%, e quasi tutto dipende da una FPGA (la 3).
Se fosse veloce come la seconda più lenta, i guadagni sarebbero 1,25-1,26 nel caso prudente e 1,12-1,14 nel tetto (t_x 0).

### I due chip di prova così come sono

- **Una copia di Gemmini non va più veloce** con più core: VCPL migliore 3.423 entro 266 core, 3.420 entro 420. Ma **ne stanno
  5 invece di 3** in una FPGA (6 invece di 4 nel tetto): più simulazioni insieme allo stesso prezzo. STIMATO (420 / 80). A 331 / 398 core (§3) sono 4 e 4: una in più
  solo nel caso prudente.
- **64 core:** da 256 a 420 core per FPGA il VCPL scende del 6% (3.044 → 2.865, un seme solo a 420: dentro il rumore).

## 3. Il tetto dei core per FPGA: O8 da solo non basta (STIMATO)

N4 contava URAM e BRAM con 4 BRAM per core, perché il core allora non c'era. Il core di oggi (`lab/rtl-fpga/fase3/aws/risultati/stima-yosys.txt`,
Yosys) usa 20 BRAM (programma e dati sono lì), 2.288 LUT di logica, circa 180 di rete, e 3.045 LUT come memoria, di cui 2.560 sono il
buffer degli `XSEND` (4.096 × 32 bit). Prudente / tetto, minimo fra URAM, BRAM, LUT come memoria e LUT in tutto:

| Core | senza O8 | N 2 | N 4 | N 8 | chi finisce prima (N 4) |
| --- | --- | --- | --- | --- | --- |
| di oggi (20 BRAM) | 84 / 100 | 84 / 100 | 84 / 100 | 84 / 100 | BRAM |
| 1. programma e dati nelle URAM (4 BRAM) | 164 / 197 | 164 / 197 | 164 / 197 | 164 / 197 | LUT come memoria |
| **2. e buffer `XSEND` da 512 voci** | 266 / 320 | **331 / 398** | **331 / 398** | **331 / 398** | LUT in tutto |
| 3a. e logica come Manticore (545 LUT) | 266 / 320 | 400 / 480 | **420 / 504** | **420 / 504** | BRAM (N 2: URAM) |
| 3b. come 3a, con la cassetta del v4 (4,5 BRAM) | 266 / 320 | 373 / 448 | 373 / 448 | 373 / 448 | BRAM |
| 3c. come 3b, con la coda `XSEND` in BRAM (5 BRAM) | 266 / 320 | 336 / 403 | 336 / 403 | 336 / 403 | BRAM |

**Soluzione, in ordine:**
1. Programma e dati nelle URAM: è il piano C di P10, +1 g (STIMATO lì).
2. Buffer a 512 voci: nei programmi provati un core fa al più 254 `XSEND` nel 64 core e 68 in lr10, quindi basta. Il core v4 ha già una coda da 512
   (`../core-v4/PROGETTO-core-v4.md` punto 5). 0 giorni in più.
3. Snellire la logica: per 420 core ne restano 2.586 LUT per core in tutto, contro 3.273 dopo il punto 2, cioè la logica deve scendere da
   2.468 a circa 1.780 (−28%; con coda e cassetta del v4 nelle LUT circa 1.720, −30%). I core senza memoria possono anche togliere il circuito di `LLD` e `LST` (non contato qui).
   E tenere nelle LUT, non in BRAM, la cassetta e la coda del v4 (le LUT come memoria bastano per 576 core).
   Lo misura la sintesi della fase 3; se non ci si arriva, resta 331 / 398, il 24% di core in più dei 266 / 320 del piano.

La colonna "senza O8" vale con 2 URAM di dati per core; con 1 sola (chip con memorie fino a 32 KiB) la riga 2 dà 331 / 398 anche senza O8. Le righe 3b e
3c non contano le 88 BRAM comuni della macchina v4: con quelle sono 353 / 428 e 318 / 385, quindi per tenere 331 / 398 con il v4 la coda
`XSEND` va nelle LUT.

Tutto questo si conferma solo con Vivado. Il caso prudente lascia fuori un sesto della FPGA per la shell; il tetto non lascia niente (a 398 core si usa
il 99,9% delle LUT), quindi il numero credibile è quello prudente.

## 4. Registri e programma: O8 non peggiora le regole di oggi (MISURATO)

Registri che servirebbero nelle due parti dell'ISA v2, massimo sui semi (limiti 1.792 calcoli, 256 rete):

| Chip | calcoli: senza O8 / N 4 / N 8 | rete: senza O8 / N 4 / N 8 | core oltre un limite: senza O8 / N 4 / N 8 |
| --- | --- | --- | --- |
| Gemmini k 80 | 2.032 / 2.036 / 2.037 | 98 / 175 / **247** | 1 / 1 / 1 |
| 64 core k 126 (8 FPGA) | 1.961 / 1.961 / 1.961 | 145 / 195 / 152 | 8 / 8 / 8 |
| 64 core k 256 (8 FPGA) | 1.256 / 1.256 / 1.256 | 133 / 131 / 131 | 0 / 0 / 0 |
| **lr10 intero, FPGA 4, k 320** | 618 / 612 / 632 | 78 / 85 / 123 | 0 / 0 / 0 |

- I core oltre il limite dei **calcoli** ci sono già senza O8 e restano lo stesso numero.
- I registri di **rete** crescono con O8. Gemmini N 8 arriva a 247. Su lr10 senza stato morto si arriva al più a 234. Un caso supera 256: 64 core a k 100 con N 4, un seme (289).
  Rimedio: il riparto dei registri oggi guarda solo il totale; nel compilatore v4 deve guardare anche la rete.
- `LLD` + `LST` nel core che ne ha di più raddoppiano con N 8 (Gemmini da 276 a 535), ma il programma del core più lungo resta
  sotto le 4.096 istruzioni di una URAM (al più 3.703).

## 5. I programmi sono giusti? (MISURATO)

- **Modello C++ contro interprete, a ogni ciclo:** Gemmini k 80 senza O8 e con N 2, 4, 8: 400 cicli uguali; 64 core, 5 programmi (k 256 con N 2, 4, 8; k 126 N 4; k 151 N 8): 300 cicli
  uguali (`risultati/modello-gem.txt`, `modello-c64.txt`).
- **Guasto messo apposta:** togliendo le `LST` di un core il confronto se ne accorge al ciclo 90.
- **Regola di O8:** a ogni compilazione si legge il programma finito: nessuna `LLD` o `LST` fuori dai core con memoria, che stanno
  sempre negli stessi posti (la FPGA si sintetizza una volta sola), e mai più di 32.768 parole per core.
- **Prove dello strumento** (`risultati/prove.txt`): stessi posti del compilatore di oggi in 60 casi, 180 casi con il vincolo, 200
  casi di scelta delle memorie, 4 guasti presi su 4.
- **Conti in due modi:** `conti.py` e `conti.sh` (jq, sort, awk) danno gli stessi numeri (`risultati/conti.txt`, `conti-awk.txt`,
  confronto in `confronta.sh`). Non rifatte nel secondo modo: le righe "FPGA piena", le velocità "come la seconda più lenta", i
  registri di lr10 e la fila più lunga (`minimo.py`, che usa la funzione del compilatore).
- **Core usati davvero** (`risultati/usati.tsv`): il toro può avere qualche posto più di k; a k 126 se ne usano fino a 129, a k 96 fino
  a 100. Vale per tutte le forme allo stesso modo.

## 6. Cosa resta

- **N:** per ora 4, scelto dal coordinatore il 23/12/2026 su raccomandazione di questo documento, con N 2 come piano B. Non è una decisione
  di Mirco, che può cambiarlo fino alle sintesi.
- **Compilatore:** non si tocca adesso, lo usano altri lavori aperti. Dopo, la scelta delle memorie di `o8.py` va portata nel compilatore vero; N4 stimava 1-1,5 g. Il modo semplice
  (dividere come oggi, poi spostare le memorie) basta: non serve cambiare KaHyPar.
- **Piano B:** N 2. Nel caso prudente va come N 4 (64 core: 1,22 contro 1,19; lr10: non si distinguono); nel tetto del 64 core va meno (1,18 contro 1,41).
  Poi memorie piccole in BRAM.
- **Provare la corsia su lr10 con O8 a circa 315 core** (con la corsia nella stessa FPGA ne restano 315 / 382 invece di 331 / 398, perché
  prende 53.384 LUT: STIMATO, `../corsia-calendario/registri/RISULTATI.md` §1): sul Rocket a 6 core porta il VCPL da 3.889 a **1.851** (Lf 4, forma scelta, 0 riporti spezzati, RIPORTATO;
  quel 3.889 contiene lo stato morto, quindi su lr10 pulito il guadagno sarà minore). È la prova che dice se i core sopra 331 servono.
- **Togliere lo stato morto** nel compilatore vero: è il primo lavoro da fare per lr10, prima di O8 (`../lr10-fnxir/RISULTATI-LR10.md` §6).

**Durata:** stima del piano 3-5 h; vera circa 7 h con le quattro revisioni, dalle 19:28 del 22/12 ora italiana. In più rispetto al piano ci sono i semi chiesti dalla prima revisione
(46 corse del 64 core da circa 9 minuti, 3 alla volta) e lr10 vero (102 corse), che da stasera si poteva fare.

## 7. Revisioni

| Giro | Cosa | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- | --- |
| 1 | piano e strumento | `plan-eng-review`: 0 CRITICO, 3 ALTO, 4 MEDIO, 3 BASSO (`gstack/01-…`) | 0 / 2 / 1 / 3 (`gstack/02-…`) | NON PULITO, corretto |
| 2 | risultati e codice | `review` completa: 0 / 1 / 6 / 7 (`gstack/03-…`) | 0 / 2 / 3 / 5 (`gstack/04-…`) | NON PULITO, corretto; aggiunte 61 corse di lr10 senza stato morto |
| 3 | tutto, dopo le correzioni | `review` completa: 0 / 0 / 0 / 7 (`gstack/05-…`) | 0 / 0 / 1 / 1 (`gstack/06-…`) | PULITO, ma con un medio: corretto (le URAM di lr10), aggiunte 7 corse |
| 4 | le correzioni del giro 3 | `review` completa: 0 / 0 / 0 / 4 (`gstack/07-…`) | 0 / 0 / 0 / 2 (`gstack/08-…`) | **PULITO**, solo bassi: corretti, prove automatiche rifatte, chiuso |

Dopo il giro 4 è stata aggiunta solo la nota su chi ha scelto N = 4 (In breve 5 e §6): nessun numero cambiato, nessun altro giro.

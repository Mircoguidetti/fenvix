# Risultati di O8 (A1): le memorie solo in 1 core su N (22/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 36-38): ore di simulazione RTL più veloci di Verilator, dentro la CI, a
startup di chip. Qui non ci sono numeri di mercato. Piano: `PIANO-O8.md`. Programmi e uscite: `lab/rtl-fpga/o8-memorie/`
(`esegui.sh` rifà tutto). Costo 0 €. Nessun file di compilatore, motore, ISA o RTL è stato cambiato.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** il VCPL di 149 compilazioni, con le memorie dove le mette il compilatore di oggi oppure solo in 1 core
  su 2, 4 o 8, su tre chip: Gemmini 16×16, Rocket a 64 core su 8 FPGA e **lr10 vero** (2 delle sue 8 FPGA, la 4 e la 7).
  Che i programmi con O8 di Gemmini e del 64 core sono giusti (§5). Registri, istruzioni e core usati.
- **STIMATO:** la velocità (formula di `../fase2/NUMERI.md` §1, con 250 MHz e t_x 0, 2 e 10 µs: nessuno dei due è misurato
  su 8 FPGA); i core per FPGA (URAM, BRAM e LUT divisi per quello che usa un core; le LUT vengono da Yosys, non da Vivado).
- **RIPORTATO** da `lab/rtl-fpga/lr10-fnxir/` (altro lavoro, ancora in corso): il modo di convertire e dividere lr10, usato qui
  com'è (stesso sha256, `7a69877a…`; la FPGA 1 a 320 core ridà il loro VCPL, 2.255), e il VCPL della FPGA 0.
- **NON verificato, e perché:** i core per FPGA della sintesi vera (serve Vivado, fase 3); il VCPL con il compilatore
  dell'ISA v4 (non esiste ancora: questi sono programmi ISA v1, come i numeri di N4); il programma di lr10 contro
  l'interprete (si compila una FPGA alla volta, quindi non c'è un programma intero da correre: su lr10 si controlla solo
  che `LLD` e `LST` stiano nei core giusti); le FPGA 0, 2, 3, 5 e 6 di lr10 con O8.
- **Accanto al confronto va detto:** Gemmini a 80 core **non passa le regole di oggi sui registri** (1.792 per i calcoli,
  256 per la rete, `compila_v2.py`), e non le passa già senza O8 (§4).

## In breve

1. **Mettere le memorie in 1 core su N non costa quasi niente.** A pari core il VCPL cambia fra −0,3% e +1,8% (mediana, stesso
   seme), con N 2, 4 e 8, su tutti e tre i chip. **La domanda di A1 ha risposta: del guadagno di core di O8 (da 266 a 420)
   il VCPL se ne mangia al più il 2%.**
2. **Ma il 58% di core in più non è il 58% di velocità.** Su lr10 vero, passando da 266 a 420 core, una FPGA va **1,21-1,24 volte**
   più veloce; dal tetto di 320 a 504, 1,10-1,28. Il motivo: da circa 400 core per FPGA in su il VCPL di lr10 non scende più
   (fra 2.304 e 2.451 in tutte le corse a 420 e a 504 core). Cosa lo ferma lì non è stato cercato: è la prossima misura utile
   se si vuole velocità dai core in più.
3. **Il core di oggi non arriva a 420 core con O8 da solo:** finiscono prima le LUT (STIMATO, Yosys). Si arriva a 331 / 398
   riducendo il buffer degli `XSEND` da 4.096 a 512 voci (il core v4 lo fa già), e a 420 / 504 solo snellendo anche
   la logica del core (§3). Con 331 core lr10 va 1,12 volte più veloce.
4. **Raccomandazione: tenere O8, con N = 4.** N 2, 4 e 8 sono uguali nel VCPL; N 4 dà gli stessi core di N 8 finché i BRAM
   sono 4 per core, e lascia più spazio ai registri di rete (N 8 arriva a 247 su 256 in Gemmini). N 2 è il piano B, già
   provato: 400 / 480 core, stessa velocità entro il rumore. **N lo decide Mirco.**

## 1. Quanto cresce il VCPL a pari core (MISURATO)

Mediane, minimo e massimo sui semi di KaHyPar. "Costo" confronta la stessa divisione di partenza, seme per seme (mediana;
fra parentesi minimo e massimo). *Questo confronto a coppie è stato aggiunto dopo aver visto i primi numeri; la regola
scritta prima (differenza fra mediane sotto la variazione fra i semi = "non distinguibile") dà la stessa risposta.*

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

**Le 4 compilazioni previste da N4, seme 1, contro i numeri di allora:** 64 core k 256: 2.927 → N 4 2.958 (+1,1%), N 8 2.942
(+0,5%). Gemmini k 80: 3.969 → N 4 3.963 (−0,2%), N 8 3.961 (−0,2%). Lo strumento, senza O8, ridà 2.927 e 3.969 e mette tutte
le 1.106 memorie nello stesso core di allora.

**Un caso peggiore c'è:** Gemmini k 80 con N 4 ha un seme su 8 a +8,5%. Con N 8 il peggiore è +1,6%. Il rimedio costa solo tempo
di macchina: provare 2-3 semi e tenere il migliore.

## 2. Quanto si va più veloci con i core in più

### lr10 vero (MISURATO il VCPL, STIMATA la velocità)

| FPGA di lr10 | core senza → con O8 | N | VCPL senza → con (mediane) | velocità, t_x 0 | t_x 2 µs | t_x 10 µs |
| --- | --- | --- | --- | --- | --- | --- |
| 4 (3 semi) | 266 → 420 (prudente) | 4 | 2.844 → 2.346 | **1,21** | 1,17 | 1,10 |
| 4 (3 semi) | 266 → 420 | 8 | 2.844 → 2.369 | 1,20 | 1,17 | 1,10 |
| 4 (3 semi; N 8: 1) | 320 → 504 (tetto) | 4 / 8 | 2.586 → 2.359 / 2.364 | **1,10** / 1,09 | 1,08 | 1,05 |
| 4 (331: 1 seme) | 266 → 331 (LUT del core di oggi, §3) | 4 | 2.844 → 2.550 | 1,12 | 1,10 | 1,06 |
| 7 (3 semi) | 266 → 420 | 4 | 2.923 → 2.364 | **1,24** | 1,19 | 1,11 |
| 7 (1 seme) | 320 → 504 | 4 | 2.958 → 2.316 | **1,28** | 1,23 | 1,13 |

- Vale per una FPGA alla volta. La velocità della macchina è quella della FPGA più lenta: **oggi è la FPGA 0, con VCPL
  31.918 a 320 core (RIPORTATO, `lr10-fnxir/risultati/compila-10x10-intero-k320.txt`)**, perché riceve quasi tutto lo
  scambio. Finché resta così, i core in più non danno velocità su lr10 intero: prima va corretta quella (il lavoro è
  già in corso, in `lr10-fnxir`). Le altre FPGA misurate da loro e qui stanno fra 2.255 e 3.238.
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
| LUT di oggi (§3) | 331 (k 100), prudente | 4 | 5.681 (5.335-5.819) | 1,07 | 1,06 | 1,05 |
| | 398 (k 120), tetto | 4 | 4.912 (4.791-5.164) | 1,16 | 1,14 | 1,11 |

Il rumore qui è grande: fra k 80 e k 96 i semi cambiano il VCPL del 6-15%, e quasi tutto dipende da una FPGA (la 3).
Se fosse veloce come la seconda più lenta, i guadagni sarebbero 1,25-1,26 nel caso prudente e 1,12-1,14 nel tetto (t_x 0).

### I due chip di prova così come sono

- **Una copia di Gemmini non va più veloce** con più core: VCPL migliore 3.423 entro 266 core, 3.420 entro 420. Ma **ne stanno
  5 invece di 3** in una FPGA (6 invece di 4 nel tetto): più simulazioni insieme allo stesso prezzo. STIMATO (420 / 80).
- **64 core:** da 256 a 420 core per FPGA il VCPL scende del 6% (3.044 → 2.865, un seme solo a 420: dentro il rumore).

## 3. Il tetto dei core per FPGA: con il core di oggi finiscono prima le LUT (STIMATO)

N4 contava URAM e BRAM, non le LUT: il core allora non c'era. Il core di oggi (`lab/rtl-fpga/fase3/aws/risultati/stima-yosys.txt`,
Yosys) usa 2.288 LUT di logica, circa 180 di rete, e 3.045 LUT come memoria, di cui 2.560 sono il buffer degli `XSEND`
(4.096 × 32 bit). Prudente / tetto, minimo fra URAM, BRAM, LUT come memoria e LUT in tutto:

| Core | senza O8 | N 2 | N 4 | N 8 | chi finisce prima (N 4) |
| --- | --- | --- | --- | --- | --- |
| di oggi | 164 / 197 | 164 / 197 | 164 / 197 | 164 / 197 | LUT come memoria |
| buffer `XSEND` da 4.096 in BRAM | 210 / 252 | 210 / 252 | 210 / 252 | 210 / 252 | BRAM |
| **buffer `XSEND` da 512 voci** | 266 / 320 | **331 / 398** | **331 / 398** | **331 / 398** | LUT in tutto |
| buffer da 512 e logica come Manticore (545 LUT) | 266 / 320 | 400 / 480 | **420 / 504** | **420 / 504** | BRAM (N 2: URAM) |

**Soluzione, in ordine:**
1. Buffer a 512 voci: nei programmi provati un core fa al più 254 `XSEND`, quindi basta. Il core v4 lo ha già (coda XF = 512,
   `../core-v4/PROGETTO-core-v4.md` punto 5). 0 giorni in più.
2. Programma e dati nelle URAM invece che nei 20 BRAM di oggi: è il piano C di P10, +1 g (STIMATO lì).
3. Snellire la logica: per 420 core ne restano circa 2.586 LUT per core in tutto, contro 5.513 di oggi e 3.273 dopo il punto 1.
   I core senza memoria possono anche togliere il circuito di `LLD` e `LST` (non contato qui). Lo misura la sintesi della
   fase 3; se non ci si arriva, il risultato resta 331 / 398, cioè il 24% di core in più di oggi.

Tutto questo si conferma solo con Vivado: le LUT di Yosys sono una stima e la parte della shell è dentro le 800 / 960 URAM
ma per LUT e BRAM è presa in proporzione.

## 4. Registri e programma: O8 non peggiora le regole di oggi (MISURATO)

Registri che servirebbero nelle due parti dell'ISA v2, massimo sui semi (limiti 1.792 calcoli, 256 rete):

| Chip | calcoli: senza O8 / N 4 / N 8 | rete: senza O8 / N 4 / N 8 | core oltre un limite: senza O8 / N 4 / N 8 |
| --- | --- | --- | --- |
| Gemmini k 80 | 2.032 / 2.036 / 2.037 | 98 / 175 / **247** | 1 / 1 / 1 |
| 64 core k 126 (8 FPGA) | 1.961 / 1.961 / 1.961 | 145 / 195 / 152 | 8 / 8 / 8 |
| 64 core k 256 (8 FPGA) | 1.256 / 1.256 / 1.256 | 133 / 131 / 131 | 0 / 0 / 0 |
| **lr10 FPGA 4, k 320** | 618 / 612 / 632 | 78 / 85 / 123 | 0 / 0 / 0 |

- I core oltre il limite dei **calcoli** ci sono già senza O8 e restano lo stesso numero.
- I registri di **rete** crescono con O8. Gemmini N 8 arriva a 247. Un caso supera 256: 64 core a k 100 con N 4, un seme (289).
  Rimedio: il riparto dei registri oggi guarda solo il totale; nel compilatore v4 deve guardare anche la rete.
- `LLD` + `LST` nel core che ne ha di più raddoppiano con N 8 (Gemmini da 276 a 535), ma il programma del core più lungo resta
  sotto le 4.096 istruzioni di una URAM (al più 3.703).

## 5. I programmi sono giusti? (MISURATO)

- **Modello C++ contro interprete, a ogni ciclo:** Gemmini k 80 senza O8 e con N 2, 4, 8: 400 cicli uguali; 64 core (corsa in corso mentre si scrive: `risultati/modello-c64.txt`).
- **Guasto messo apposta:** togliendo le `LST` di un core il confronto se ne accorge al ciclo 90.
- **Regola di O8:** a ogni compilazione si legge il programma finito: nessuna `LLD` o `LST` fuori dai core con memoria, che stanno
  sempre negli stessi posti (la FPGA si sintetizza una volta sola), e mai più di 32.768 parole per core.
- **Prove dello strumento** (`risultati/prove.txt`): stessi posti del compilatore di oggi in 60 casi, 180 casi con il vincolo, 200
  casi di scelta delle memorie, 4 guasti presi su 4.
- **Conti in due modi:** `conti.py` e `conti.sh` (jq, sort, awk) danno gli stessi numeri (`risultati/conti.txt`, `conti-awk.txt`).
- **Core usati davvero** (`risultati/usati.tsv`): il toro può avere qualche posto più di k; a k 126 se ne usano fino a 129, a k 96 fino
  a 100. Vale per tutte le forme allo stesso modo.

## 6. Cosa resta

- **N:** decisione di Mirco (raccomandato 4).
- **Compilatore:** la scelta delle memorie di `o8.py` va portata nel compilatore vero; N4 stimava 1-1,5 g. Il modo semplice
  (dividere come oggi, poi spostare le memorie) basta: non serve cambiare KaHyPar.
- **Piano B** se la sintesi dà meno core del previsto: N 2, stessa velocità entro il rumore; poi memorie piccole in BRAM.
- **lr10 intero con O8:** quando la FPGA 0 sarà corretta (`lr10-fnxir`).

**Durata:** stima del piano 3-5 h; vera: vedi §7. In più rispetto al piano ci sono i semi chiesti dalla prima revisione
(46 corse del 64 core da circa 9 minuti, 3 alla volta) e lr10 vero (34 corse), che da stasera si poteva fare.

## 7. Revisioni

Giro 1 (piano e codice): `gstack/01-plan-eng-review.md` e `gstack/02-esterno-piano.md`, NON PULITO, corretto. Giro 2: in corso.

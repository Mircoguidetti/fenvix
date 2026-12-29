# Pacchetti UVM su lr10 intero: risultati (29/12/2026)

**Sì. Con 22 agenti UVM il 4× regge sulla carta anche a 229,9 MHz.** Regola del foglio (mediana di 3 semi, scambio 1.919, sotto 2.447 cicli): 2.286 con la corsia, 2.360 senza.
**Con la seconda divisione del chip e la corsia regge anche con lo scambio più lungo:** 2.132 cicli a 1.919, 2.173 a 2.240, 2.442 a 2.700. Senza corsia: 2.359, 2.439, 2.486; nell'ultimo caso serve un clock di 233,5 MHz.
**UVM attaccato al motore nuovo fa le stesse cose di Verilator su lr10 intero:** 316.253 cicli, 9.019 operazioni, 0 errori, con la corsia e senza.

Piano e regole scritte prima: `PIANO.md`. Codice e numeri: `lab/rtl-fpga/uvm-lr10/`. 0 €: container e 4 macchine gratuite di GitHub.
**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** i cicli di ogni programma, che escono dal compilatore; ogni programma confrontato con il chip da stati a caso (§3); le corse intere con UVM attaccato al motore (§4).
- **DIMOSTRATO per ogni stato:** che il chip ridotto dato al compilatore è il chip intero (`same_circuit.py`, §3).
- **Calcolato due volte:** il 4×, con `cost_lr10.py` e `cost_lr10.sh`, senza codice in comune.
- **RIPORTATO:** il costo di UVM (`../uvm-light-stops/`, `../uvm-ring-sum/`, `../uvm-attach/`), Verilator su lr10 a 19,96 kHz, lo scambio di 2.240 cicli visto dal circuito della corsia in simulazione (`../lane-circuit/RISULTATI.md` §1).
- **NON verificato:**
  - **il clock.** 250 MHz non è mai stato ottenuto. 229,9 MHz è di Vivado, ma con 64 core e 14 stadi, non con 306 core e 5 stadi;
  - **quanto dura lo scambio su FPGA vere.** 1.919 è una stima, 2.240 viene da una simulazione con un viaggio fisso di 2.032 cicli. Per questo i cicli sono dati per tre scambi;
  - il limite prudente dello scambio (`exchange_bound`): per la seconda divisione sta fra 2.674 e 2.823 cicli secondo il programma, quasi sempre sopra i 2.700 provati. Nessun programma delle tabelle è garantito al suo limite;
  - fermare tutte le FPGA nello stesso ciclo (`stop_next`): sulla FPGA può allungare il ciclo, e il compilatore non lo conta;
  - UVM su lr10: il suo costo è misurato sul chip a 22 core. Il motore è un modello, non una FPGA.

## 1. I cicli con lo scambio previsto (1.919)
Mediana dei semi 1, 2, 3; fra parentesi i tre numeri. 8 FPGA, core a 5 stadi, istruzioni di oggi. MISURATO (`results/cycles.csv`).

| Agenti | Con la corsia (306 core) | Senza (324 core) |
| --- | --- | --- |
| 0 (già misurato) | 2.065 (2.064, 2.065, 2.080) | 2.239 (2.228, 2.239, 2.414) |
| 1 | 2.155 (2.146, 2.155, 2.197) | 2.355 (2.331, 2.355, 2.405) |
| 8 | 2.185 (2.182, 2.185, 2.188) | 2.489 (2.320, 2.489, 2.606) |
| **22** | **2.286** (2.262, 2.286, 2.311) | **2.360** (2.338, 2.360, 2.718) |

- **La regola, applicata com'era scritta:** 22 agenti stanno sotto 2.447, con la corsia e senza. Il 4× regge sulla carta anche a 229,9 MHz.
- **Il rallentamento vero** con 22 agenti è +10,7% con la corsia e +5,4% senza. Il conto di prima metteva il 15% e l'1% di operazioni.
- **Lo strumento è giusto:** con 0 agenti ridà 2.064 (corsia, seme 3) e 2.228 (senza, seme 2), i numeri già pubblicati.
- Senza corsia i semi ballano molto: 8 agenti fanno peggio di 22. È la divisione del chip, non la logica.

## 2. Con lo scambio più lungo la prima divisione non bastava
Mediana di 22 agenti; fra parentesi i tre numeri. MISURATO (`results/first-*.csv`, `second-*.csv`).

| Scambio | Prima divisione, corsia | **Seconda, corsia** | **Seconda, senza corsia** |
| --- | --- | --- | --- |
| 1.919, stima | 2.286 | **2.132** (2.100, 2.132, 2.140) | **2.359** (2.311, 2.359, 2.559) |
| 2.240, circuito della corsia in simulazione | 2.602 (solo il seme 2) | **2.173** (2.166, 2.173, 2.190) | **2.439** (2.424, 2.439, 2.575) |
| 2.700, il più lento provato | 3.092 e 3.052 (semi 1 e 2) | **2.442** (2.405, 2.442, 2.472) | **2.486** (2.360, 2.486, 2.583) |

La prima divisione senza corsia, a 2.700, fa 3.070 (solo il seme 1). I semi che mancano non servono: era già sopra ogni soglia.
Con 8 agenti la seconda divisione dà, a 1.919 e a 2.240: 2.100 e 2.160 con la corsia, 2.443 e 2.469 senza.


- **Perché saliva.** Un giro di registri che passa da due FPGA non può essere più corto dello scambio più il suo calcolo. Con la prima divisione il compilatore tagliava proprio lì: tutta la logica dei pacchetti stava in un pezzo solo.
- **Che cosa la teneva insieme:** la porta di lettura `hr_*`, che nessuno usa (UVM legge per nome); la memoria `u_mmio/head`, letta da tutti gli agenti; `stop_next`, che chiede gli errori di tutti nello stesso ciclo.
- **Il rimedio (`near.py`, `split_like.py`):** via la porta; una copia di `head` per ogni core; `stop_next` in un pezzo per agente, messi insieme dal motore. Poi si prende la divisione già misurata del chip senza UVM, e la logica di ogni agente va nella FPGA di quello che guarda. Le parole fra le FPGA scendono da 3.965 a 3.264.
- **Lo stesso rimedio con KaHyPar non basta** (3.101 cicli con lo scambio a 2.700): metteva la logica del bus mmio e la porta di quel bus in due FPGA diverse.
- **Che cosa chiede al guscio:** ogni FPGA dice alle altre i suoi pezzi di `stop_next`. Prima una FPGA diceva a tutte il risultato: un viaggio in tutti e due i casi.
- **Deciso da Claude, da rivedere.** La regola è applicata sulla prima divisione, scritta prima. La seconda è venuta dopo aver visto i numeri: sta accanto.

## 3. I programmi fanno quello che fa il chip
- **Il chip ridotto è il chip intero:** `same_circuit.py` confronta le espressioni di ogni registro, memoria e uscita. Su lr10 con 22 agenti: 184.674 uguali, 12.631 tolti e nessuno della logica dei pacchetti.
- **Ogni programma è uguale al chip** da stati a caso, letture anticipate comprese (`run_early.py`). Nessuna lettura anticipata tocca le memorie dove UVM scrive.
- **La prova è diventata più severa due volte,** perché due revisori hanno trovato cose che in 30 cicli non succedevano mai (`gstack/07`, `08`). Adesso le memorie partono piene di parole a caso, e `reach.py` cerca gli stati in cui **ogni scrittura di ogni memoria** cambia ogni suo pezzo di 16 bit (un pezzo = un'istruzione): @PEZZI@.
- **Chi ha passato la prova più severa:** @RIFATTI@. Gli altri (0, 1 e 8 agenti, e i programmi provati su GitHub) hanno passato solo quella di prima.
- **Che cosa questa prova non vede sempre:** un'istruzione di calcolo sbagliata che conta solo in stati rari. Il revisore ha rotto un'istruzione alla volta nel chip a 6 core: circa metà delle rotture non cambia niente nei 39 stati (tante sono innocue), e 21 di 205 si vedono solo con altri 158 stati. Le corse intere del §4 aggiungono 316.253 cicli veri, ma solo per tre programmi. Una prova con più stati su lr10 costa circa 7 secondi a stato per programma: non fatta.
- Guasti scelti apposta, tutti visti: lettura anticipata vecchia, un bit girato, una scrittura di memoria persa, copie non scritte, un pezzo di `stop_next` fermo.

## 4. UVM attaccato al motore nuovo
MISURATO, solo conteggi e impronte in `results/runs.txt` (cicli finali, bit girato e prova delle scritture compresi).

| Prova | Esito |
| --- | --- |
| 6 core, chip buono, con e senza corsia | 24 corse su 24 uguali al banco di oggi |
| 6 core, 7 guasti con 1, 2, 4, 8 agenti, con e senza corsia | 56 su 56 uguali |
| 6 core, Verilator accanto, 171.084 cicli | registri e uscite uguali a ogni ciclo: programma buono e guasto, con e senza corsia, e il chip di `near.py` con la corsia. Un bit girato è visto |
| Guasti del collegamento | 128 su 128 visti con la corsia, 128 su 128 senza; le 95 nuove, con la corsia, 95 su 95 |
| **lr10 intero, 22 agenti, corsia** | **uguale a Verilator: 316.253 cicli, 9.019 operazioni, 0 errori** |
| lr10 intero, 22 agenti, corsia, seconda divisione | **uguale:** gli stessi numeri |
| lr10 intero, 22 agenti, senza corsia, seconda divisione | **uguale:** gli stessi numeri |

lr10 intero senza corsia con la prima divisione non è stato fatto girare con UVM.

## 5. Il 4×
CALCOLATO su un modello, 22 agenti, numero basso con il caso peggiore del costo di UVM. «Vecchio» è il costo di UVM della regola; «nuovo» quello più leggero di `uvm-light-stops`, che è quello di oggi.

| Programma | Cicli | Volte Verilator a 229,9 MHz (vecchio; nuovo) | A 250 MHz | Clock che basta per 4× |
| --- | --- | --- | --- | --- |
| Prima divisione, corsia, 1.919 | 2.286 | 4,23; 4,36 | 4,52; 4,67 | 214,7; 207,7 |
| Prima divisione, senza, 1.919 | 2.360 | 4,12; 4,24 | 4,41; 4,55 | 221,7; 214,5 |
| Seconda, corsia, 1.919 | 2.132 | 4,47; 4,61 | 4,77; 4,94 | 200,3; 193,7 |
| **Seconda, corsia, 2.240** | 2.173 | **4,40; 4,54** | 4,70; 4,87 | 204,1; 197,5 |
| Seconda, corsia, 2.700 | 2.442 | 4,01; 4,12 | 4,29; 4,42 | 229,4; 221,9 |
| Seconda, senza, 1.919 | 2.359 | 4,12; 4,24 | 4,41; 4,55 | 221,6; 214,4 |
| Seconda, senza, 2.240 | 2.439 | 4,01; 4,13 | 4,29; 4,43 | 229,1; 221,6 |
| Seconda, senza, 2.700 | 2.486 | **3,95**; 4,06 | 4,23; 4,36 | 233,5; 225,9 |

- `cost_lr10.py` e `cost_lr10.sh` danno gli stessi numeri in tutti i 64 casi (24 della prima divisione, 40 della seconda, 8 agenti compresi).
- Due righe stanno sul filo a 229,9 MHz (4,01): lì un clock poco più basso basta a perdere il 4×. Con la corsia e lo scambio di 2.700 il margine sulla regola è di 5 cicli (2.442 contro 2.447).

## 6. Revisione
La tabella dei giri è in `PIANO.md` §9, i fogli in `gstack/`. @REVISIONE@

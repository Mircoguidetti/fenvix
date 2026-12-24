# Caccia agli errori silenziosi del traduttore: risultati

**Il traduttore ha errori silenziosi? Sì, quattro, e vengono tutti dalla stessa radice.**
In tutti e quattro il valore giusto è il nostro: sbaglia Verilator 5.054. L'errore del traduttore è non avvisare che il cliente vedrà un altro numero.

Lavoro in corso. Traduttore provato: commit `1502b58d`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO il 24/12/2026): i circuiti di `lab/rtl-fpga/extra-translator-hunt/cases/`, uno per volta con `front/check.py`. L'esito di ognuno sta in `results.tsv`.
- Verificato: gli stessi circuiti con il C++ compilato come lo compila un cliente (`-Os`), in `results-Os.tsv`. Il giudice normale compila con `-O0`.
- Verificato: ognuno dei quattro errori è stato rifatto da un lettore nuovo, che ha ricevuto solo il file e il comando e ha usato un suo banco di prova.
- In parte: la prova sistematica (`sweep.py`), con le larghezze scritte in `sweep.tsv`.
- NON verificato: gli errori di lettura del Verilog che Verilator fa prima del passo `active`. Il traduttore parte dall'albero di Verilator, quindi sbaglierebbe uguale e il giudice non li vede.
- NON verificato: circuiti grandi. Qui sono tutti piccoli. Quanto spesso queste forme compaiano in un chip vero non l'ho misurato: i chip pubblici non si potevano aprire.
- La causa dentro Verilator viene dalla lettura del codice e dal C++ prodotto. Verilator non è stato corretto e ricompilato.

## Errori, dal più grave

| N. | Che cosa succede | File in `findings/` | Noi | Verilator | Chi ha ragione |
|---|---|---|---|---|---|
| 1 | Scrivo una differenza di 32 bit in un campo di un registro largo: Verilator mette a 1 anche i bit del campo vicino | `int_into_wide.sv` | `78633074b797…` | `78633074ffff…` | Noi |
| 2 | Moltiplico due elementi di memoria da 16 bit e confronto: con la compilazione del cliente il confronto è sbagliato. Il nostro giudice scrive `0 differenze` | `int_multiply.sv` | `1` | `0` | Noi |
| 3 | Metto una differenza di elementi di memoria in un filo, una variabile, una funzione o una porta, poi la sposto a destra o la confronto | `int_wire_shift.sv` | `0x0ffffff1` | `0xfffffff1` | Noi |
| 4 | Come il 3, ma in una sola espressione, con una scelta `c ? a - b : 0` spostata a destra | `int_mux_shift.sv` | `0x0ffffff6` | `0xfffffff6` | Noi |

Comando, da `lab/rtl-fpga/traduttore-radice/front`, con NOME uguale al nome del file:
`python3 -I check.py ../../extra-translator-hunt/findings/NOME.sv NOME - clk=2`

### La radice comune

Gli elementi di una memoria da 8 o 16 bit, in C++, diventano `int`, cioè un numero con il segno. Lo standard Verilog qui vuole numeri senza segno.
Verilator aggiunge la conversione giusta per le variabili semplici (`src/V3Cast.cpp`, righe 216-226), ma non per gli elementi di un vettore (riga 220 e righe 85 e 123-125).
Lo stesso succede con le differenze fra due confronti, come `32'(a < b) - 32'(b < c)`.

Il traduttore conosce già questo difetto, ma lo cerca solo in due posti: uno spostamento a destra e un confronto, quando tutto sta in una sola espressione (`front/execute.py`, `is_int` a riga 511, usata alle righe 172 e 182).

### Errore 1: il campo vicino sporcato

- Esito: `DUE RISPOSTE SENZA AVVISO`, 210 differenze.
- Conto a mano: `m[0]=0`, `m[1]=1`, la differenza è `0xffffffff` e deve finire solo nei bit da 16 a 47 di `q`. Verilator mette a 1 anche i bit da 48 a 63.
- Causa: per scrivere un valore a cavallo di due parole, Verilator lo sposta a destra da solo (`src/V3Expand.cpp`, riga 298). Nel sorgente Verilog non c'è nessuno spostamento, quindi il traduttore non ha niente da riconoscere.
- È il più grave perché rovina un dato che non c'entra con il calcolo.

### Errore 2: il giudice non lo vede

- `check.py` scrive `0 differenze`. Con le opzioni normali di Verilator, `65535 * 65535 >= 0x80000000` dà 0. Lo standard dà 1, perché il prodotto è `0xfffe0001`.
- Causa: il prodotto supera il massimo di un `int`. Per il C++ questo caso non è definito, e il compilatore dà per scontato che non succeda.
- Causa nel giudice: `front/bench.py`, riga 72, compila con `-O0`. Un cliente riceve `-Os`.
- Come rifarlo: `python3 -I run.py -Os int_overflow` in `lab/rtl-fpga/extra-translator-hunt`.

### Errori 3 e 4

- Errore 3, 147 differenze. Con `m[0]=0` e `m[1]=240` la differenza è `0xffffff10`, e spostata di 4 dà `0x0ffffff1`. `is_int` si ferma quando trova una variabile, ma Verilator più tardi sostituisce la variabile con la sua espressione.
- Errore 4, 92 differenze. Verilator porta lo spostamento dentro i due rami della scelta (`src/V3DfgPeephole.cpp`, riga 2991). `is_int` guarda i rami prima di questa modifica e trova una costante, che non è `int`.

## Tabella per argomento

Gli argomenti con gli elementi di memoria sono fatti apposta per l'errore trovato, quindi lì i "diversi" sono tanti ma la radice è una sola.

<!-- tables -->
### Con il giudice normale (`results.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 16 | 2 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 533 | 465 | 38 | 8 | 17 | 1 | 3 | 1 |

### Con il C++ compilato come da un cliente, `-Os` (`results-Os.tsv`)

| argomento | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| segni e larghezze | 28 | 23 | 5 | 0 | 0 | 0 | 0 | 0 |
| assegnamenti parziali | 22 | 22 | 0 | 0 | 0 | 0 | 0 | 0 |
| struct e union | 11 | 8 | 0 | 0 | 2 | 1 | 0 | 0 |
| array a più dimensioni | 27 | 27 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni e task | 23 | 18 | 0 | 0 | 3 | 0 | 2 | 0 |
| generate e parametri | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| case con ? e z | 18 | 18 | 0 | 0 | 0 | 0 | 0 | 0 |
| reset asincroni | 17 | 17 | 0 | 0 | 0 | 0 | 0 | 0 |
| più clock | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0 |
| latch | 18 | 16 | 0 | 0 | 2 | 0 | 0 | 0 |
| memorie | 19 | 19 | 0 | 0 | 0 | 0 | 0 | 0 |
| valori iniziali | 18 | 16 | 0 | 1 | 1 | 0 | 0 | 0 |
| interfacce e package | 14 | 14 | 0 | 0 | 0 | 0 | 0 | 0 |
| funzioni con effetti, ordine | 30 | 29 | 0 | 0 | 0 | 0 | 1 | 0 |
| forme rare (enum, primitive, porte) | 47 | 42 | 0 | 1 | 4 | 0 | 0 | 0 |
| riscritture tarde di Verilator | 54 | 46 | 0 | 2 | 5 | 0 | 0 | 1 |
| elementi di memoria: spostamenti e confronti | 107 | 77 | 26 | 4 | 0 | 0 | 0 | 0 |
| elementi di memoria in vettori larghi | 22 | 17 | 5 | 0 | 0 | 0 | 0 | 0 |
| elementi di memoria: prodotti e somme | 18 | 13 | 5 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 533 | 462 | 41 | 8 | 17 | 1 | 3 | 1 |

### Prova sistematica, coppie "come si fa un valore, come si usa" (`sweep.tsv`)

| larghezza | provati | uguali | **diversi senza avviso** | due risposte, con avviso | fermati | rifiutati da Verilator | uguali solo in parte | prova non riuscita |
|---|---|---|---|---|---|---|---|---|
| 32 bit | 14400 | 14328 | 72 | 0 | 0 | 0 | 0 | 0 |
| 64 bit | 14400 | 14400 | 0 | 0 | 0 | 0 | 0 | 0 |
| **totale** | 28800 | 28728 | 72 | 0 | 0 | 0 | 0 | 0 |
<!-- end -->

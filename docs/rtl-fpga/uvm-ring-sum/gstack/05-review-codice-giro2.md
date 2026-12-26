# Codice, giro 2: gstack `review` completa (4599f7d3..09c027db, solo `uvm-ring-sum/`)

**Esito: NON PULITO.** Critici 0, **alti 1**, medi 0, bassi 2.

Il CRC sugli anelli dei core va bene. Su quelli dei due bus **due bit di dati sbagliati possono non vedersi mai**, mentre piano e bozza scrivono "sempre". L'errore c'era già prima delle correzioni. Le correzioni però ripetono la frase falsa, e le prove nuove non se ne accorgono. La cura è piccola e l'ho provata: +115 operazioni.

## 1. ALTO: due bit di dati sbagliati in due richieste vicine di un bus non si vedono mai
**Dove:**
- logica: `rtl/pk_ring_sum.sv:63` (`sum <= add64(add64(sum, now ? closed : stored), ...)`);
- lettore: `ring_sum.h:31` (`bus_record`);
- frasi false: `PIANO.md:15` ("due bit di dati sbagliati ovunque"), `RISULTATI.md:27` ("ovunque | **sempre**"), `PIANO.md:17` e `RISULTATI.md:32` ("la più corta sono 5 bit").

**Perché.** Una richiesta con 8 parole è lunga 672 bit nel conto (8 × 72 + 96), ma la somma dell'anello avanza solo di 128 bit per pacchetto. Le richieste vicine quindi si sovrappongono nel conto. Un bit sbagliato in una può cancellare un bit sbagliato nella successiva, qualunque siano i dati. Esempio: bit k+16 dell'ultima parola di una richiesta e bit k della terzultima parola di quella dopo (72·2 + k = 128 + k + 16).

Sugli anelli dei core non succede, perché lì il conto avanza di tutta la lunghezza del pacchetto.

**Prova 1, solo `ring_sum.h`** (`/tmp/ua/rv_e/two.cpp`, dati a caso):
```
two wrong data bits in two consecutive bus records: 100000 of 100000 NOT seen
```
**Prova 2, logica vera in Verilator e lettore vero** (copia di `sum_test` in `/tmp/ua/rv_e/c`; il guasto "two wrong bits" colpisce due richieste vicine), `sum_test 0 1 200000 3000`:
```
BAD mode 0 seed 1: 200013 cycles, ...
FAULT two wrong bits | tried 3000 | seen 0 | seen without the sums 0 | nothing changes for UVM 0 | ... | MISSED 3000
```
In modo 1: 161 non visti, 0 visti; gli altri non cambiano niente per UVM, più 1 in un messaggio troppo lungo.

**Perché le prove di oggi restano buone:**
- in `sum_test.cpp` il guasto `BITS2` mette i due bit sempre nello **stesso** pacchetto;
- `check_sum.py` prova uno e due bit solo su un pacchetto di un **core**. Per i bus ha un solo confronto fisso e un gruppo di 5 bit dentro una parola.

**Effetto.** Dati sbagliati arrivano a UVM senza `[LINK]`. Due bit proprio in quei posti sono un caso raro, ma la garanzia scritta è falsa. Un caso uguale (13 bit vicini non visti, con "sempre" nel piano) nel giro 1 del piano era stato votato ALTO.

**Correzione, provata in `/tmp/ua/rv_e/f`.** Prima di prendere una richiesta, moltiplicare la somma dell'anello per x^1024, sia in `pk_bus_sum` sia in `bus_record`. Con questo polinomio x^1024 = x^48+x^16+x^4+x^3+x (rifatto con un programma), quindi bastano pochi XOR e le richieste non si sovrappongono più.
- Stesso guasto, modo 0: **3.000 visti su 3.000**. Modo 1: 162 visti, 0 non visti. Nessun falso allarme nelle due corse da 200.000 cicli.
- Costo con `convert.sh`: **+115 operazioni** con 1, 8 e 22 agenti (2.342 → 2.457, 9.643 → 9.758, 26.640 → 26.755). Registri e memorie uguali.

**Da fare insieme:**
- aggiungere a `sum_test` il guasto "un bit in due pacchetti vicini dello stesso anello";
- aggiungere a `check_sum.py` la stessa prova su più pacchetti di un bus;
- aggiungere a `sum_mutants.sh` lo sbaglio "senza x^1024";
- rifare i risultati che dipendono dalla logica: programmi compilati, guasti, falsi allarmi, costo.

In alternativa si restringe la frase ("due bit di dati di un core") e si scrive il buco dei bus fra i limiti.

## 2. BASSO: "un anello intero al posto di un altro, sempre" vale solo se lo scambio c'è dall'inizio
**Dove:** `PIANO.md:15`, `RISULTATI.md:30`.

`check_sum.py` e il guasto `WHOLE_RING` provano solo il lettore che scambia i due anelli **dal primo ciclo** (lo dice il commento in `sum_test.cpp`: "from the start on"). Se lo scambio comincia a metà corsa, le due somme possono essere già uguali.

**Controesempio con `ring_sum.h`** (`two.cpp`): anello C dei core 2 e 3, un pacchetto ciascuno con la stessa testata e una parola di dati.
```
sums of ring C of cores 2 and 3 after one record each: EQUAL (data 5 and 0000000000001b05)
```
Da lì in poi, con i puntatori uguali, lo scambio non si vede più.

**Effetto:** solo la frase. Con dati come a caso succede 1 volta su 2^64.

**Correzione:** scrivere "scambiato dall'inizio della corsa: sempre; da metà corsa: non visto 1 volta su 2^64".

## 3. BASSO: un rimando porta nel posto sbagliato
**Dove:** `gstack/03-review-codice.md`, secondo medio: "Corretto due volte: vedi `RISULTATI.md` §2".

Il §2 è "Che cosa vede la somma, e che cosa no" e non parla di quello sbaglio. Gli sbagli messi apposta stanno nel §3, che però non racconta le due correzioni.

**Correzione:** scrivere lì che cosa è cambiato (più semi in modo 3, corse da 300.000 cicli) e rimandare al §3.

## Che cosa ho controllato e torna
- **Modello del motore:** `build.sh` si ferma se non è quello del commit fisso (letto, non rieseguito).
- **`sum_all.sh`:** corsa vuota, casi rari mai usciti, guasti troppo pochi e guasto della somma non visto ora danno esito cattivo (letto).
- **`sum_mutants.sh`:** uno sbaglio che non si compila o non parte non conta più come trovato. Controllo su due delle sette corse che usa: senza sbagli il programma dà GOOD, 0 falsi allarmi, 0 non visti.
- **`check_sum.py` e `ring_sum.h`:** `SAME` sul pacchetto di un core e su quello di un bus, rieseguito.
- **Risultati salvati:** 128 su 128 visti fra i vecchi; 95 su 95 fra i nuovi; senza somma 50 passavano e 20 si vedevano già (`lapraw`). Le differenze 270 / 1.136 / 3.152 operazioni e 4 / 28 / 84 registri tornano con i file del commit fisso.
- **`rtl/`:** non è cambiata in questo giro.

## Che cosa non ho fatto
- Non ho rifatto le corse lunghe: 128 guasti, 3×3, milioni di cicli, tutti e 9 gli sbagli. Ho controllato script e file salvati.
- La correzione è provata solo con 2 core e 400.000 cicli in tutto, non sul chip intero.
- In questa versione di gstack c'è un solo specialista (`cross-cutting`): passata fatta da me. Non ho lanciato i programmi di gstack che scrivono registri, né la seconda voce: quella la deve dare il revisore esterno.

**Verdetto: NON PULITO** (critici 0, alti 1, medi 0, bassi 2).

Pre-Landing Review: 3 issues (1 blocking, 2 informational). Gate edits: none: nessuna prova è stata allentata in questo diff.

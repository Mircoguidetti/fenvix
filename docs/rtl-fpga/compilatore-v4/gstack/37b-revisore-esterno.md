# Revisione esterna: lotti e ordine degli invii (commit 63b83e15)

**Verdetto: PULITO** (zero critici e zero alti provati).
CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.

Nessun programma sbagliato, nessun arresto improvviso, nessun periodo più lungo di quello senza l'opzione.

## Rilievi

### 1. MEDIO: i tagli dei lotti possono superare le 1.024 righe da soli, e il chip si rifiuta anche se ci sta
**Dove:** `batches.py:38` (`cut`): guarda il limite di 255 righe per lotto (`short`, riga 59), non quello di 1.024 righe per verso. Messaggio: `compila4.py:268-273`. Testo: `LEGGIMI.md`, "I limiti del core v4".

**Perché succede:** ogni taglio può lasciare una riga mezza vuota in più per ogni coppia. Con un costo per riga il compilatore taglia per finire prima, e le righe in più fanno superare il limite.

**Prova:** 8 FPGA, la FPGA 0 manda le stesse 2.336 parole alle altre 7 (16.352 in tutto, 73 righe per coppia: 73 × 7 × 2 copie = 1.022 righe, sotto 1.024). Comando vero:
```
python compila4.py w.fnx --F 8 --toro 7x7 --memorie-ogni 1 --semi 1 --tieni-stato-morto --divisione w.div.json --uscita w --exchange 2000 --row-cost 1.17 [--batches K]
--batches 1       -> compila: periodo 2717.06, 7 lotti
(di serie, K 2)   -> NON COMPILATO: 'more than 1,024 rows in one direction': [('out', 0, 1036)]
--batches 7       -> NON COMPILATO: uguale, 1036
```
Il programma con K 1 (stesso chip, dalla memoria) è uguale all'interprete. Stessa cosa con 4 FPGA e 5.440 parole per coppia: K 1 e K 2 compilano (1.020 righe), K 3 si rifiuta (1.026).
Con 5.434 parole e K 2 non si rifiuta, ma butta il programma che manda presto e tiene quello di oggi: periodo 2.856,72 contro 2.837,21 con K 1.
Script: `/tmp/x22-w/t/rowsfit.py`, `sv.py`.

**Conseguenza:**
- K vuol dire "al più K lotti", quindi un programma con meno lotti è permesso, e c'è. Il ripiego sul programma di oggi non aiuta, perché usa gli stessi tagli.
- Il messaggio consiglia "more --batches", che qui non serve: il rimedio è meno lotti.
- Il LEGGIMI dice che per le righe succede con più di K × 8.160 parole fra due FPGA. Qui sono 2.336.

**Perché non ALTO:** il LEGGIMI dice che con l'opzione un chip si può rifiutare e nomina le 1.024 righe. Serve una FPGA quasi al tetto (nelle prove dal 99 %); i chip misurati ne mandano al più 4.480. C'è un rimedio (`--batches 1`).

**Rimedio proposto:** quando l'unico limite superato sono le 1.024 righe, rifare i lotti con K più piccolo prima di rifiutare. Correggere messaggio e LEGGIMI ("meno lotti, se sono le righe in tutto"). Una prova con questo chip.

### 2. BASSO: nessuna prova guarda i tagli con più di 13 cicli di invio
**Dove:** `test_batches.py`, `cuts` (al più 10 istanti, come scrive il piano in L4).
**Prova:** nei primi 300 semi di `programs` e nei 190 casi `early` di `golden.py`, `cut` con K > 1 e costo > 0 vede al più 13 cicli diversi (`/tmp/x22-w/t/cap.py`). Ho aggiunto a `cut` la riga `if len(cycles) > 16: return cycles[-1:]`, che spegne i tagli su ogni chip grande. Passano tutte: `golden.py`, e `test_batches.py` `programs`, `same`, `cuts`, `roads`, `disk`, `stopped`, `check`, `command`.
**Conseguenza:** oggi nessuna: il codice è giusto anche lì (589 casi miei fino a 250 cicli, tutti i migliori). Una modifica futura potrebbe rompere la regola 5 sui chip veri senza che una prova lo dica.
**Perché BASSO:** il piano dichiara i 10 istanti, e il guasto è fatto apposta.
**Rimedio proposto:** pochi casi con 100-300 cicli contro un conto esatto scritto a parte. `best` in `/tmp/x22-w/t/fz.py` sono circa 25 righe.

### 3. BASSO: nessuna prova guarda che il costo per riga resti esatto con 9 cifre
**Dove:** `compila4.py:68`; `test_batches.py`, `command`, che con 1.753731343 guarda solo che compili.
**Prova:** con `row_cost.limit_denominator(1000)` in quella riga passano le stesse prove del punto 2, ma `--row-cost 1.753731343` scrive `235/134` invece di `1753731343/1000000000`.
**Rimedio proposto:** confrontare `row_cost` nel file con il valore dato.

## Che cosa ho controllato e trovato giusto
- **Programmi, con generatori e controllo miei** (`fz.py`, `fz2.py`): 1.031 programmi compilati ed eseguiti contro l'interprete, tutti uguali. F 1-8, tori da 1 × 1 a 8 × 4 e 6 × 8, L 1-30, Rn da 1 a 256, X da 1 a 1.000.000, costo da 0 a 1.000 con 9 cifre, K 1-7, con e senza `--sposta`. Nessun arresto.
  Per ognuno ho riletto le istruzioni con codice mio: scambi, parole, posti, ordine, tagli, K, VCPL e periodo della macchina giusti. Il periodo di chi riparte appena può l'ho confrontato con una simulazione solo fino a 3 FPGA e con periodi sotto i 10.000 cicli.
- **Tagli:** i migliori in 589 casi su 589 con 30-250 cicli, e in tutti i programmi con al più 70 cicli di invio.
- **Periodo:** mai più lungo di quello del programma con X = 0, ricalcolato da me.
- **Rifiuti:** 21 rifiuti solo con X > 0, su chip con tanto scambio. In tutti anche il programma di oggi supera i limiti, contati con la raccolta di `carica4.py`.
- **Prove del ramo, semi nuovi:** `test_batches.py programs --count 4000 --from 200000`: tutto bene (3.328 eseguiti).
- **Danni al resto:** `golden.py` 753 su 753; `golden.py --against` con le impronte del commit `5714919c`: 563 su 563; `coverage_check.py rules` e `errors` passano.
- **Motivi in `mutants.txt`** per `batches`, `check_batches`, `compila4`: letti tutti, nessuno falso. I due su `k * period` li ho provati: 5.899 casi, stesso risultato.
- **Numeri dei documenti:** le 20 righe della tabella della misura sono uguali al file `.json`. Tornano anche 4.855 cambiamenti, 294 righe in `mutants.txt`, 86 guasti, 52 pezzi (41 e 11), 87 cicli dell'esempio, il log del Rocket e la maschera 12 × 8.
- **Comandi:** `compila4.py` con le opzioni nuove (anche sbagliate) e `--divisione`, `esegui.py`, `memory_mask.py`, `measure_exchange.py` (su un chip piccolo) funzionano.

## Che cosa NON ho controllato
- La corsa intera dei cambiamenti a macchina (è su GitHub Actions) e `test_batches.py faults` e `reasons`: letti i log, non rifatti.
- La misura su Rocket e lr10: i file di lavoro non ci sono. Ho confrontato i documenti con i log, non rifatto i numeri.
- `prove.py` intero: ho fatto solo `mano`, che passa.
- `coverage_check.py mutants` su `choose`, `today_fits`, `only_v4`, `order_by_period`: partito, fermato dal mio limite di 470 secondi, senza risultato.
- **Tempo su chip grandi:** con 4.000 cicli di invio diversi `cut` prende 33 s e 945 MB con K 7, 2 s e 687 MB con K 2, per ogni candidato. È una misura su dati inventati, non un rilievo.

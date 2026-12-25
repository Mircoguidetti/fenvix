# Revisione esterna: lotti e ordine degli invii (commit 33cb4d88)

**Verdetto: NON PULITO.** Critici 0, alti 2, medi 1, bassi 4.

Il compilatore non ha dato nessun programma sbagliato. I due alti sono nelle prove: due regole del piano si possono rompere e tutte le prove restano verdi.
Tutto è stato eseguito qui, su una copia del commit (`/tmp/x21-w/clone`). I programmi sono in `/tmp/x21-w/my`.

## Alti

### A1. Il programma "di oggi" del ripiego può essere un altro e nessuna prova lo vede
**Dove:** `compila4.py:234` (`choose`, `only_today`); prova `awkward`, `test_batches.py:242-290`. **Regola:** piano §2.8, ultima frase: prima di rifiutare "si prova quello che uscirebbe con X = 0".

**Prova.** Ho cambiato solo il ripiego: sceglie fra i calendari di oggi con il periodo invece che con l'ordine di oggi (`mut.py`, "fallback is not the program of today").
- Prove: `programs` 1.000 semi più 200 da 5000, `same`, `roads` 3.000, `disk`, `stopped`, `check`, `command`, `exact`, `awkward`, `every_error`, `one_fpga_shorter`, e `golden` 689 casi. Risultato: `test_batches wrong 0 ... golden wrong 0 of 689`. Non rifatte `cuts`, `queues`, `pace`, `masks`: non guardano il ripiego né gli errori dei lotti.
- L'effetto è vero (`fall4.py`, 8 FPGA, 3 semi). Il codice giusto compila, quello cambiato rifiuta:
```
4  X 51 steps 101 today period 101 mutated: refused ... too many steps of collection: [(6, 102)]
12 X 46 steps 105 today period 105 mutated: refused ... [(7, 112)]
51 X 48 steps 99  today period 101 mutated: ANOTHER PROGRAM, VCPL 54 instead of 53
```
**Perché sfugge:** `awkward` usa un seme solo, `(1,)`: con una divisione sola il programma di oggi è l'unica scelta possibile. `coverage_check.py mutants` non fa questo cambiamento (ho letto il suo elenco per `choose`), quindi non lo troverà nemmeno la corsa su GitHub.
**Conseguenza:** un errore lì rifiuta chip validi dove il LEGGIMI promette il ripiego. Oggi il codice è giusto: nei 5 ripieghi di `fall4.py` e nei 6 di `fb.py` il programma è uguale a quello senza `--exchange`.
**Rimedio:** in `awkward` un chip con più semi dove le due scelte sono diverse (per esempio il seme 12 di `fall4.py`), in memoria e su disco, più il guasto con la regola 2.8.

### A2. Senza `--exchange` gli errori del controllo dei lotti possono non fermare e nessuna prova lo vede
**Dove:** `compila4.py:244-247`, `make_batches`; prova `stopped` in `test_batches.py`. **Regola:** piano §2.8: controllo "fatto a ogni compilazione", "un errore ferma la compilazione". Con X = 0 solo i limiti del core v4 possono avvisare e basta.

**Prova.** Cambiamento: con X = 0 `make_batches` butta gli errori e tiene gli avvisi. Stesse prove di A1: `test_batches wrong 0 ... golden wrong 0 of 689`.
L'effetto (`effect2.py`: un posto sbagliato nel file dei lotti, X = 0):
```
X 0 real code : stopped, ... 'places different from the exchanges of the program': [(0, 0, 3)]
X 0 X=0: errors of the batches do not stop : COMES OUT, places in the file [[0, 99]]
```
**Perché sfugge:** `stopped` prova solo `o.exchange = 50`. X = 0 è il valore di serie.
**Conseguenza:** un file dei lotti sbagliato potrebbe uscire senza errore. Oggi il codice ferma.
**Rimedio:** `stopped` anche con X = 0, e il guasto nell'elenco.

## Medio

### M1. Due condizioni di `compila4.py` che nessuna prova guarda
Le due righe sotto le trova anche `coverage_check.py`: usciranno `NOT SEEN` nella corsa che non è finita. Per questo il voto è medio.
Prova con lo strumento stesso (`two.py`): `beyond_v4 | without term 2 -> seen by (None, 281 s)` e `Opzioni.__init__ | constant + 1 | 9 -> seen by (None, 284 s)`.
- **"supera solo questi limiti"** (`LIMITS.issuperset(errors)`, `compila4.py:253`). Senza quella condizione, un errore vero dei lotti non ferma: si passa in silenzio al programma di oggi (`effect2.py`: `X 50 ... COMES OUT ... programs tried 2`; il codice vero si ferma).
- **"al più 9 cifre dopo la virgola"** (`10**9`, `compila4.py:63`). Con `10**15` le prove restano verdi, e torna l'errore di Python del giro 1: `--exchange 50 --row-cost 999.999999999999999` dà `batches.py, line 86, in cut ... ValueError: min() iterable argument is empty`. La prova `command` rifiuta solo un numero con 16 cifre.

**Rimedio:** in `stopped` un errore che c'è solo nel primo programma; in `command` un costo con 10 cifre che deve essere rifiutato.

## Bassi
- **B1. `--row-cost 1e99999999` non risponde.** `timeout 60 python compila4.py c1.fnx --F 2 --toro 3x2 --uscita z --row-cost 1e99999999` finisce con `rc 124` dopo 60 s di calcolo; con `1e30` il rifiuto è subito. `_cost` (`compila4.py:455`) fa la frazione prima di guardare il limite. Rimedio: rifiutare gli esponenti grandi prima di `Fraction`.
- **B2. Numeri vecchi in `RISULTATI-compilatore-v4.md` (riga 37).** Dice 4.869 cambiamenti "con i lotti" e "oggi 242" righe in `mutants.txt`. Contati dal codice: 4.851 e 291 (242 era il commit 8b4e1c05).
- **B3. Durata delle prove dei lotti.** Il LEGGIMI (riga 121) dice "un minuto e mezzo con 4 processi" per `python test_batches.py`. Il log `risultati/test-batches.txt` somma 134 s più 120 s di guasti: oltre 4 minuti.
- **B4. Un motivo non vero in `mutants.txt`** (riga 451, `order_by_period | without element 3`): "the schedule of today is made first". Non vale quando il calendario di oggi sta solo con la seconda sistemazione delle memorie. `reason1.py`, seme 6965: i candidati escono in ordine `(3, None, ...)`, `(0, True, ...)`, `(3, True, ...)`, cioè prima quello che manda presto. Non ho trovato un chip dove cambia il risultato (circa 11.000 provati; almeno 5 hanno questo ordine). Rimedio: correggere la frase, o provare la parità con candidati finti.

## Che cosa ho controllato e va bene
- **Programmi:** circa 2.100 circuiti miei con opzioni estreme (L 1-300, R 24-2.048, Rn da 1, X 1-1.000.000, costo da 0,000000001 a 1.000, K 1-7, F 1-8, 1-64 core, `--sposta`, `--tieni-parole`, uno o due passi). 1.255 compilati ed eseguiti: tutti uguali all'interprete. Nessun errore di Python.
- **Periodo:** mai più lungo di quello del programma senza l'opzione; più corto in 1.025.
- **Rifiuti solo con `--exchange`:** 3, tutti per i limiti del core v4 scritti nel LEGGIMI. In 5 casi compila solo con `--exchange`.
- **Riga di comando contro memoria:** 151 circuiti più 23 costruiti vicino ai limiti: stessi programmi, stessi lotti, stessi rifiuti; dopo un rifiuto non resta nessun file.
- **Controllo dei lotti:** mai un rifiuto su lotti giusti in 150 circuiti. Su circa 8.400 danni miei di 17 tipi accetta solo quelli che non cambiano i lotti: ordine fra FPGA che mandano, tagli spostati o aggiunti dove non parte niente, e i due campi informativi `period_per_fpga` e `cycles_above_the_bound`, che il piano non chiede di controllare.
- **Motivi in `mutants.txt`:** le 41 righe di `batches` e `check_batches` confrontate con il codice su un massimo di 3.000 casi l'una (`reas.py`): nessuna differenza. Quelle di `compila4` lette una per una: falsa solo B4.
- **Prove del commit:** `test_batches.py` intero rifatto, stessi conteggi del log e 80 guasti su 80 presi con due gruppi di semi; `golden.py --against` con la prima parte (`5714919c`): 563 uguali; `coverage_check.py rules`: tutto bene; `prove.py mano`, `comando`, `uguale --quanti 200`, `caso --quanti 300`: tutto bene.
- **Comandi del LEGGIMI:** `compila4.py`, `esegui.py` (anche `--a-caso 1`), `memory_mask.py`, `measure_exchange.py` (su due chip piccoli) funzionano. L'esempio delle 100 parole in 87 cicli è vero.
- **Numeri:** tutta la tabella del §2 di `RISULTATI-lotti-invii.md`, strada B, raccolta, code, registri della rete e K di serie corrispondono a `batches-measure.json` e ai log.
- **Resto del compilatore:** letto il diff da 8b4e1c05; nessun danno trovato.

## Che cosa non ho controllato
- La misura su Rocket a 64 core e lr10 non è stata rifatta: i pezzi non sono nel repo. Ho confrontato solo documenti e log.
- La corsa intera dei cambiamenti a macchina, `prove.py guasti`, `coverage_check.py errors` e `reasons`.
- X e il tempo vero dello scambio: nei documenti sono STIMATI.
- Il tempo della scelta dei tagli su programmi molto lunghi: misurato solo fino a 3.000 cicli con invii (1,5 s e 454 MiB con K 2; 6,6 s con 1.500 cicli, K 7 e un costo molto piccolo).
- Le frasi sui giri di revisione passati: i rapporti non erano da leggere.

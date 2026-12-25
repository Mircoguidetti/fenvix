# Review dei lotti e delle correzioni, giro 2 (commit 33cb4d88)

**Verdetto: NON PULITO.** Critici 0, alti 1, medi 1, bassi 4.

Nessun programma sbagliato e nessun periodo più lungo di quello di oggi. L'alto non è un errore del compilatore: è una regola nuova del piano che si può rompere e nessuna prova se ne accorge.
I rilievi del giro 1 (`gstack/35` e `35b`) sono chiusi, tutti ricontrollati. La prima parte non è peggiorata.

Skill: gstack `review`, "full review" con `--all-specialists` (oggi un solo specialista, `cross-cutting`, fatto da chi scrive). Script in `/tmp/g21-w/s/`, uscite in `/tmp/g21-w/out/`.

---

## A1 - ALTO - "Supera **solo** questi limiti" si può rompere e le prove restano verdi
`compila4.py:253` (`beyond_v4`), e le righe che la chiamano: 298 e 434. Regola del piano §2.8: "Un errore ferma la compilazione [...] se il programma scelto supera **solo** questi limiti, prima di rifiutare si prova quello che uscirebbe con X = 0".

Il codice di oggi la rispetta. Ma tolto il controllo sul "solo", un errore vero dei lotti non ferma più: il compilatore passa al programma di oggi e finisce bene.

**Prova 1, con lo strumento del progetto.** `try_mutant` di `coverage_check.py`, con tutte le sue prove, sui due pezzi della condizione (`s/onemut.py beyond_v4 420` e `421`):
```
beyond_v4 | without term 2 | not errors or not check_batches.LIMITS.issuperset(errors) or ...   -> (None, 278 s)    nessuna prova lo vede
beyond_v4 | without term 3 | ...                                                                -> (None, 289 s)    nessuna prova lo vede
```
Il term 2 è la regola. Il term 3 (il programma di oggi esiste) cambia solo il messaggio del rifiuto.

**Prova 2, che cosa succede.** `s/masked.py 16`: nel solo programma che manda presto metto le voci di un lotto al contrario.
```
code as it is | memory e disk | stopped: ... {'words not in order of emission': [0]}
rule broken   | memory e disk | A PROGRAM COMES OUT, VCPL 71 | 'beyond the limits of the v4 core: words not in order of emission; trying the program of today'
```
**Prova 3.** Tolti anche `errori or` (riga 298) e `[*errori] != ['batches'] or` (riga 434), cioè gli errori di `controlla4.py`: `awkward`, `stopped` 6, `disk` 40, `disco_ferma` 25, `program` 40 tutti verdi (`s/both.py`).

**Perché non si vede:** `stopped` rovina tutte e due le volte, quindi anche il secondo tentativo si ferma. `rules_batches.txt` abbina a questa frase solo guasti dove il programma di oggi **non** si prova.
**Conseguenza:** un errore interno del calendario che manda presto resterebbe nascosto. Non uscirebbe un programma sbagliato, perché anche quello di oggi passa il controllo.
**In difesa:** la corsa dei cambiamenti a macchina in corso su GitHub elencherà queste righe, e i documenti dicono che non è finita. Lo segno lo stesso perché è una parola del piano, nuova in questo commit, e l'abbinamento delle regole dice `ALL GOOD`.
**Correzione:** in `stopped`, una variante dove solo il primo controllo dà errore: deve fermarsi, in memoria e su disco, sia con un errore dei lotti sia con uno di `controlla4`. Più un guasto in `FAULTS` abbinato a quella frase.

## B1 - MEDIO - Più di 8.160 parole fra due FPGA: rifiutato, anche se due lotti andrebbero bene, e il consiglio è sbagliato
`batches.py:40` (con costo 0 sempre un lotto per coppia), `compila4.py:269-270` (messaggio), `LEGGIMI.md`, "I limiti del core v4".

`cut` non guarda il limite di 255 righe per lotto. Con il costo di serie (0) fa sempre un lotto solo, qualunque sia `--batches`. Se quel lotto supera 255 righe il chip si rifiuta, e il programma di oggi ha lo stesso lotto.

**Prova:** `python s/rows255.py 9000 16x8 2666 0 2 hand` (2 FPGA, 9.000 parole dalla prima alla seconda):
```
REFUSED ... {'a batch of more than 255 rows': [(0, 9000)]}; these are limits of the v4 core, which cannot carry so many words in so few cycles: a longer --exchange, ...
two batches by hand: [4527, 4473] period 2893 errors {}      stesso programma, stesso X, stesso K, stesso costo
```
- Con `--batches 7`: stesso rifiuto. Con `--exchange 100000`, il rimedio consigliato: stesso rifiuto.
- Con `--row-cost 1.17` compila (lotti da 1.624 e 7.376 parole). Senza `--exchange` compila, con un avviso.

Quindi per questo limite sono false tre frasi: "cannot carry so many words in so few cycles" (il core le porta, con due lotti), "a longer --exchange" e, nel LEGGIMI, "Succede con pochi cicli di calcolo e molto scambio".
**Perché medio e non alto:** il LEGGIMI dice che `--exchange` può rifiutare un chip e nomina le 255 righe; il piano vuole meno lotti a parità di fine. Rocket e lr10 sono lontani (al più 4.480 parole per FPGA sul Rocket). Il chip è costruito da me.
**Correzione:** in `cut`, un gruppo con più di 255 righe per una coppia non è ammesso quando K permette di dividerlo (anche con costo 0). Oppure, più semplice: per quel limite dire `--row-cost` con `--batches` da 2 in su, e correggere la frase del LEGGIMI.

## B2 - BASSO - Un motivo di `mutants.txt` è falso
`mutants.txt`, `order_by_period | without element 3`: "Same result: the schedule of today is made first, and with the same numbers the first candidate wins".

Non è più vero dopo la correzione di questo commit: con la seconda sistemazione delle memorie il calendario di oggi arriva **dopo** quello che manda presto della prima.
**Prova:** `s/level136.sh 3 2x1 3`, ordine dei candidati della FPGA 1: oggi non sta; `early XSENDs: period 96`; poi, alla seconda sistemazione, `VCPL 89` (oggi). A parità di numeri vincerebbe il primo, contro il §2.4.
Inoltre una prova del progetto lo vede: con quel cambiamento `roads` fallisce ai semi 1011, 1189 e 2471, e `test_batches.py` ne fa 3.000 (`s/key.py`).
**Cercato e non trovato:** un chip dove il programma cambia davvero (39 casi con solo il calendario presto al primo colpo, nessun pareggio: `s/ties.py`, `s/tight.py`).
**Correzione:** togliere la riga e mettere uno di quei semi fra le prove di `compila4` in `coverage_check.py`.

## B3 - BASSO - "In `mutants.txt` (oggi 242)" e "4.869 con i lotti" non sono i numeri di oggi
`RISULTATI-compilatore-v4.md:37`. Le righe sono **291** (`grep -vc '^#\|^$' mutants.txt`; 242 era il commit prima). I cambiamenti possibili sono **4.851** (somma di `coverage_check.mutations` sugli 11 moduli). Non sono risultati della corsa in corso: si contano dal codice.
**Correzione:** 291 e 4.851, o togliere i numeri fino alla fine della corsa.

## B4 - BASSO - `test_batches.py` "un minuto e mezzo con 4 processi"
`LEGGIMI.md:121`, e "about two minutes" in testa a `test_batches.py`. Il log di questo commit (`risultati/test-batches.txt`) somma **254 secondi**, senza contare `command`; quello di prima 94. Sono cresciuti soprattutto `queues` (da 1 a 24 s) e i guasti (da 22 a 120 s).
**Correzione:** "circa quattro minuti e mezzo".

## B5 - BASSO - "Corretti i quattro alti": sono cinque
`RISULTATI-lotti-invii.md`, §4, tabella. Gli alti diversi sono memoria del controllo e guasti che non entrano (`35`), più `--row-cost`, periodo più lungo e chip rifiutato (`35b`). L'elenco subito sotto ne segna infatti cinque.
**Correzione:** "cinque".

---

## Rilievi del giro 1: chiusi, uno per uno
| Rilievo | Come l'ho provato |
| --- | --- |
| Memoria del controllo (`35` B1, `35b` B4) | 19.000 registri, 2 FPGA, 32 × 16, divisione a caso: prima `MemoryError`, ora compila in 145 s e 606 MiB. 2.000 parole a tutte le altre FPGA: 615 MiB contro i 528 del compilatore senza lotti |
| Dieci guasti fuori dal codice (`35` B2) | `coverage_check.py rules`: `ALL GOOD`, e ora prova a metterli tutti. I 15 guasti con il testo cambiato sono tutti presi con i semi da 0; i 10 che dipendono dai semi anche da 5.000 |
| `--row-cost` lungo (`35` B3, `35b` B1) | rifiutato con un messaggio chiaro, codice d'uscita 1, nessun programma lasciato |
| Periodo più lungo (`35b` B2) | stesso chip: 89, contro 90 del programma di oggi (prima 96) |
| Chip rifiutato con il programma di oggi buono (`35b` B3) | 100 parole, 8 FPGA: con X 13 esce quello di oggi, periodo 100; con X 1 rifiuto con il consiglio. Altri 51 casi al limite (`s/fall3.py`): 8 volte si torna al programma di oggi, sempre identico, mai un rifiuto sbagliato |
| Frasi e numeri (`35` B4-B8, A1-A3; `35b` B5-B8, A1) | corretti. I log dei guasti ora ne hanno 261, con il commit scritto. Il comando per PicoRV32 funziona |

## Che cosa ho controllato e va bene
- **Senza `--exchange`:** `golden.py` 753 su 753; `--against` 5714919c 563 su 563. Chip minimi (solo fili, costanti, memoria ferma): 20 esiti uguali alla prima parte.
- **Prove con semi nuovi (da 910.000):** `programs` 250, `roads` 3.000, `cuts` 3.000, `queues` 1.500, `check` 60, `disk` 40, `command`: tutto bene.
- **Chip stretti** (tante memorie, pochi registri): 575 compilati con `--exchange`, mai un periodo più lungo, mai un rifiuto che senza l'opzione non c'è.
- **Limiti del core abbassati apposta:** 378 circuiti, mai rifiutato un chip dove il programma di oggi passa; in memoria e su disco lo stesso esito (nei rifiuti può cambiare l'ordine dei motivi elencati).
- **Motivi nuovi di `mutants.txt`:** i 29 di `batches.py` rifatti su 5.790 ingressi, anche con i numeri più grandi ammessi: stessa fine e stesso numero di lotti, sempre. Quelli di `collection` su 28.366 casi, 6.382 con la coda che cresce dopo il primo Vcycle: 0 differenze, compresi i due dell'ultimo gruppo. Gli altri letti contro il codice: falso solo quello di B2.
- **Regole rotte a mano** (`s/hand.py`, `s/hand2.py`): 15, viste 12. Non viste le due di A1 e il consiglio scritto anche su altri rifiuti (solo un messaggio).
- **Comandi del LEGGIMI** in una shell pulita con PicoRV32, 8 FPGA: compilazione, `esegui.py`, `--exchange --batches --row-cost --sposta`, maschera (il valore scritto). `measure_exchange.py` gira (con PicoRV32 al posto dei chip veri).
- **Documenti contro i log:** le 20 righe della misura, 0 differenze; L1-L8, strada B, 1.882 passi e 60 valori, 241 e 193 registri, 17 tipi di errore, 80 guasti, 51 pezzi: giusti. Nel log del Rocket non c'è un secondo tentativo, come scritto.

## Che cosa NON ho controllato
- Le corse intere di guasti, cambiamenti a macchina e motivi: girano su GitHub Actions. Qui solo due cambiamenti di `beyond_v4`.
- Rocket a 64 core e lr10 non ricompilati: numeri solo contro i log.
- L'installazione da zero di `venv-v4`: ho usato quella che c'è.

## Formato della skill
Pre-Landing Review: 6 rilievi (0 CRITICAL, 6 INFORMATIONAL nei termini della skill; i voti sono quelli chiesti per questo giro). `gstack-review-precision gate` non serve con 0 critici.
**Cross-cutting, danni che non si annullano:** nessuno. Nessun segreto nel diff.
**Gate edits:** none: `gstack-gate-diff 8b4e1c05` guarda 13 punti, 0 segnati; nessuna prova allentata.
**Saltato:** preambolo, telemetria e registro (`gstack-review-log`); Codex e secondo modello; altri agenti; aggiornamento della base, PR e rete; correzioni (sola lettura). `/tmp/g21` non è cambiato.

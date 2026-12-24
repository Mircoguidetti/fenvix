# Compilatore v4

Da un FNX-IR a un programma ISA v2 per F FPGA (scambio a fine Vcycle), con: stato morto tolto, parole che nessuno legge non mandate, divisione
fra i core in due passi con più semi, memorie in 1 core su N, registri in due parti (calcoli e rete), controllo del programma finito a ogni
compilazione. Con `--exchange` fa partire presto gli invii alle altre FPGA e sceglie il programma con il ciclo più corto **contando lo scambio**.
Piano e revisioni: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md`. Risultati: `docs/rtl-fpga/compilatore-v4/RISULTATI-compilatore-v4.md`.
Lotti e ordine degli invii: `PIANO-lotti-invii.md` e `RISULTATI-lotti-invii.md`, nella stessa cartella.

La parte del solo core v4 (`XRCV`, scadenze, formato v4) non c'è ancora.

## Uso
```
source /home/claude/strumenti/ambiente.sh        # KaHyPar 1.3.7 nel venv, g++
python compila4.py CHIP.fnx --F 8 --toro 12x8 --memorie-ogni 4 --semi 1 2 3 --uscita NOME
python esegui.py CHIP.fnx NOME --tolti NOME.tolti.txt --cicli 300
```

| Opzione | Che cosa fa |
| --- | --- |
| `--toro NXxNY` | i core di una FPGA; sono tutti, nessun posto vuoto |
| `--memorie-ogni N` | memorie in 1 core su N, in posti fissi. 1 = in tutti i core. Il valore di serie, 4, è provvisorio |
| `--semi 1 2 3` | una divisione fra i core per seme; per ogni FPGA si tiene quella col Vcycle più corto |
| `--passi 1`, `--anche-un-passo` | divisione in un passo solo, o anche quella fra i candidati |
| `--sposta` | sposta alberi di istruzioni fuori dal core più lento della FPGA più lenta |
| `--tieni-stato-morto` | tiene anche lo stato che non arriva a un'uscita (debug) |
| `--osserva NOME ...` | tiene quei registri o quelle memorie, e quello che li calcola |
| `--divisione FILE` | divisione fra le FPGA già fatta (`NOME.lavoro/divisione.json`) |
| `--L --R --Rn` | latenza, registri, registri della rete |
| `--exchange X` | cicli fra l'arrivo dell'ultimo invio e quando l'altra FPGA può cominciare il Vcycle dopo (raccolta, trasporto, consegna). Di serie 0: tutto come senza l'opzione. Con X > 0 il Vcycle del solo calcolo può allungarsi: su una macchina che non manda mentre calcola si compila con 0 |
| `--batches K` | al più K lotti fra due FPGA, da 1 a 7 (di serie 2: sui due chip misurati sta entro l'1 % del meglio) |
| `--row-cost C` | cicli che una riga da 64 byte occupa la linea di chi manda, anche decimale (di serie 0). Se si dà, X è senza quel tempo |
| `--processi` | processi insieme; ogni FPGA ne usa uno per seme |

Un chip con la sola uscita costante (i nostri Rocket) vuole `--tieni-stato-morto` oppure `--osserva`: senza, tutto il suo stato è morto e il
compilatore si ferma.

Due compilazioni insieme con lo stesso `--uscita` non si possono fare: la seconda si ferma subito. Il programma vecchio con quel nome si toglie
all'inizio, anche se poi un parametro è fuori dai limiti. Resta solo se la riga di comando è scritta male (opzione che non esiste, `--passi 3`): in quel
caso il compilatore non parte.

Le memorie si sistemano dalla più grande in giù, ognuna in un core con memoria dove c'è posto, senza provare tutte le sistemazioni. Con poche memorie grandi
rispetto al core il compilatore può quindi dire che non stanno anche se un'altra sistemazione c'è. Visto con 5 memorie da un terzo di core l'una in 2 core: pieni al 90 % se le istruzioni
le usano, all'85 % se non le usa nessuna (capita con `--tieni-stato-morto`). Il motivo è scritto; si rimedia con più core con memoria (toro più grande o `--memorie-ogni` più piccolo).

## File
| File | Che cosa fa |
| --- | --- |
| `compila4.py` | il compilatore: mette in fila i passi e sceglie |
| `morti.py` | stato morto |
| `fronte.py` | fino alle parole di 16 bit e alle LUT, una FPGA alla volta; parole non lette; caselle |
| `dividi4.py` | divisione fra i core in due passi, memorie, posti sul toro |
| `tempi.py` | calendario, con `../quota-scambio/lista.cpp` |
| `registri4.py` | registri in due parti, con i due rimedi quando non bastano |
| `documento.py` | programma e documento ISA v2; una FPGA da sola |
| `processi.py` | un processo per FPGA e seme; se uno muore si ferma tutto e lo dice; se muore il padre muoiono anche i figli |
| `controlla4.py` | controllo scritto a parte del programma finito |
| `batches.py` | in quali gruppi e in che ordine partono le parole per le altre FPGA, e quanto dura il ciclo contando lo scambio |
| `check_batches.py` | controllo scritto a parte dei lotti, dalle istruzioni finite; gira a ogni compilazione |
| `memory_mask.py` | `MEM_MASK` per la sintesi: i core da costruire con la memoria, gli stessi del compilatore |
| `esegui.py` | esegue un programma sul modello C++ e lo confronta con l'interprete |
| `esegui_grande.py` | lo stesso confronto contro il chip di partenza, con modello e interprete uno dopo l'altro, per i chip troppo grandi per l'interprete di serie (lr10 intero) |
| `rocket_piccolo.py` | il Rocket piccolo della fase 1 in FNX-IR, per P3 |
| `prove.py` | prove automatiche: circuiti a caso, confronto con la fase 2, stato morto, guasti |
| `test_batches.py` | prove e guasti dei lotti (L1-L8 del loro piano) e della maschera |
| `golden.py`, `golden.txt` | impronte fissate di quello che il compilatore produce oggi su 743 casi (sotto) |
| `coverage_check.py` | cerca regole, controlli e istruzioni del codice che nessuna prova guarda (sotto) |
| `rules.txt` | tutto il §3 del piano a pezzi, ognuno con i guasti che lo rompono o il motivo per cui non è una regola |
| `rules_batches.txt` | lo stesso per il §2 del piano dei lotti |
| `mutants.txt` | i cambiamenti del codice che nessuna prova vede, ognuno misurato (`reasons`) e con il motivo |
| `confronto_passi.py` | due passi contro uno, dal rapporto di una compilazione con `--anche-un-passo` |
| `measure_exchange.py` | la misura dei lotti su Rocket a 64 core e lr10, dalle divisioni già fatte |
| `misura_c64.py` | il Rocket a 64 core del confronto (contatori impacchettati, divisione di A2) |

Tutto il resto (`fase1`, `fase2/compilatore`, `fase3/modello`, `quota-scambio`, `o8-memorie`) si usa da fuori: nessun file loro cambia.

## I lotti
`NOME.batches.json` (il programma `.fnxp` non cambia): `exchange`, `row_cost`, `batches_per_pair`; `vcpl` del solo calcolo; `period`, il ciclo contando lo scambio
se tutte le FPGA partono insieme; `period_own_pace`, se ognuna riparte appena ha i suoi lotti; `cuts`, i cicli a cui ogni FPGA chiude i suoi gruppi; `lotti`, con i nomi di
`ISA-v4.md` §8 e senza `scadenza`, che metterà `XRCV`.

## Prove
`python prove.py` (circa un quarto d'ora con 4 processi) le fa tutte; `caso`, `uguale`, `mano`, `divisione`, `riparto`, `disco`, `comando`, `morti`, `golden` o
`guasti` una sola. `disco` confronta la strada della riga di comando con quella in memoria; `comando` usa la riga di comando vera, controlla ogni
opzione e uccide il processo a metà.

`python test_batches.py` (circa quattro minuti) fa quelle dei lotti; `programs`, `roads`, `cuts`, `pace`, `queues`, `disk`, `stopped`, `check`, `same`, `masks`, `command` o `faults` una sola.

`golden` (mezzo minuto) ricompila 743 casi piccoli e confronta l'impronta di tutto quello che si vede da fuori: programma, documento, candidati, file
scritti, rapporto, messaggi, rifiuti, codice d'uscita, e che cosa dice il controllo su programmi rovinati. Dice che il compilatore non fa più quello che
faceva quando è stato rivisto; se è giusto lo dicono le altre prove. Dopo un cambiamento voluto: `python golden.py --write`, guardare quali casi sono cambiati
e scrivere nel commit perché proprio quelli. Le impronte valgono con gli strumenti di `ambiente.sh`. Con `--against FILE` si confronta con quelle di prima dei lotti: senza `--exchange` esce tutto uguale, tolto un elenco scritto di cose nuove.

`python coverage_check.py` cerca quello che `prove.py` non guarda. Esce con un errore se trova qualcosa.

| Parte | Che cosa fa fallire | Tempo (4 processi) |
| --- | --- | --- |
| `rules` | una frase cambiata o nuova nel §3 del piano o nel §2 di quello dei lotti, una regola senza un guasto in `prove.py` o `test_batches.py`, un guasto che nessuna regola nomina. Guarda l'abbinamento: che un guasto rompa tutta la regola lo decide chi lo scrive | un attimo |
| `errors` | un errore di `controlla4.py` che non esce mai; un programma rovinato che il controllo accetta e il modello della ISA no | un quarto di minuto |
| `mutants` | un'istruzione che si può cambiare (togliere, saltare, con un termine, un argomento o un elemento in meno, con un altro confine, segno o costante: l'elenco è nella classe `Mutant`) senza che una prova se ne accorga, se non è in `mutants.txt` con il motivo; una prova che fallisce anche senza cambiamenti | circa 3 ore (3 h 11 min, con altre misure in corso); `--modules registri4` ne prova uno solo |
| `reasons` | una riga di `mutants.txt` che un effetto ce l'ha: ognuna si confronta con il compilatore di oggi su altri circuiti che passano davvero da lì (tutti se sono al più 2.500, se no 1.000). Il circuito che la smentisce va in `FOUND` di `golden.py` e la riga esce dall'elenco | circa un'ora e mezza |

`mutants` usa meno circuiti di `prove.py` (per esempio 40 di `riparto` invece di 500): se una riga gli sfugge, la prova intera può vederla.

Chi cambia il §3 del piano aggiorna `rules.txt`, chi cambia il §2 di quello dei lotti `rules_batches.txt`; chi cambia il codice rilancia `mutants` sul modulo cambiato.

`controlla4.py` guarda anche la forma del documento (core o caselle scritti due volte, FPGA e registri che non esistono, parole in più o in meno), ma chi la guarda tutta è il
modello della ISA, che rilegge il documento quando si scrive il file.

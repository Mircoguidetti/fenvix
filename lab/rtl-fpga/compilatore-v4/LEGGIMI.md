# Compilatore v4, prima parte

Da un FNX-IR a un programma ISA v2 per F FPGA (scambio a fine Vcycle), con: stato morto tolto, parole che nessuno legge non mandate, divisione
fra i core in due passi con più semi, memorie in 1 core su N, registri in due parti (calcoli e rete), controllo del programma finito a ogni
compilazione. Piano e revisioni: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md`. Risultati: `docs/rtl-fpga/compilatore-v4/RISULTATI-compilatore-v4.md`.

La parte del solo core v4 (`XRCV`, lotti, scadenze, formato v4) non c'è ancora.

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
| `--processi` | processi insieme; ogni FPGA ne usa uno per seme |

Un chip con la sola uscita costante (i nostri Rocket) vuole `--tieni-stato-morto` oppure `--osserva`: senza, tutto il suo stato è morto e il
compilatore si ferma.

Due compilazioni insieme con lo stesso `--uscita` non si possono fare: la seconda si ferma subito. Il programma vecchio con quel nome si toglie
all'inizio, anche se poi un parametro è fuori dai limiti. Resta solo se la riga di comando è scritta male (opzione che non esiste, `--passi 3`): in quel
caso il compilatore non parte.

Una memoria che nessuna istruzione legge o scrive (capita con `--tieni-stato-morto`) va nel core con memoria più vuoto, dalla più grande in giù. Se
queste memorie riempiono quasi tutto (nel caso trovato, il 98 %), il compilatore può dire che non stanno anche se un'altra sistemazione c'è: servono più core.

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
| `esegui.py` | esegue un programma sul modello C++ e lo confronta con l'interprete |
| `esegui_grande.py` | lo stesso confronto contro il chip di partenza, con modello e interprete uno dopo l'altro, per i chip troppo grandi per l'interprete di serie (lr10 intero) |
| `rocket_piccolo.py` | il Rocket piccolo della fase 1 in FNX-IR, per P3 |
| `prove.py` | prove automatiche: circuiti a caso, confronto con la fase 2, stato morto, guasti |
| `coverage_check.py` | prova che le prove bastano: regole del piano, errori del controllo, righe del codice cambiate a macchina (sotto) |
| `rules.txt` | tutto il §3 del piano a pezzi, ognuno con i guasti che lo rompono o il motivo per cui non è una regola |
| `mutants.txt` | i cambiamenti del codice che nessuna prova vede, ognuno con il motivo per cui non è un errore |
| `confronto_passi.py` | due passi contro uno, dal rapporto di una compilazione con `--anche-un-passo` |
| `misura_c64.py` | il Rocket a 64 core del confronto (contatori impacchettati, divisione di A2) |

Tutto il resto (`fase1`, `fase2/compilatore`, `fase3/modello`, `quota-scambio`, `o8-memorie`) si usa da fuori: nessun file loro cambia.

## Prove
`python prove.py` (circa 7 minuti con 4 processi) le fa tutte; `caso`, `uguale`, `mano`, `divisione`, `riparto`, `disco`, `comando`, `morti` o `guasti` una
sola. `disco` confronta la strada della riga di comando con quella in memoria; `comando` usa la riga di comando vera, controlla ogni
opzione e uccide il processo a metà.

`python coverage_check.py` prova che `prove.py` basta. Esce con un errore se qualcosa manca.

| Parte | Che cosa fa fallire | Tempo (4 processi) |
| --- | --- | --- |
| `rules` | una frase del §3 cambiata o nuova, una regola senza un guasto in `prove.py`, un guasto che nessuna regola nomina | un attimo |
| `errors` | un errore di `controlla4.py` che non esce mai; un programma rovinato che il controllo accetta e il modello della ISA no | un quarto di minuto |
| `mutants` | una condizione, un confine, una costante, un segno o una chiamata che si può cambiare senza che una prova se ne accorga, se non è in `mutants.txt` con il motivo | circa un'ora; `--modules registri4` ne prova uno solo |

Chi cambia il §3 del piano aggiorna `rules.txt`; chi cambia il codice rilancia `mutants` sul modulo cambiato.

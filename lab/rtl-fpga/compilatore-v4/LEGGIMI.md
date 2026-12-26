# Compilatore v4

Da un FNX-IR a un programma ISA v2 per F FPGA (scambio a fine Vcycle), con: stato morto tolto, parole che nessuno legge non mandate, divisione
fra i core in due passi con più semi, memorie in 1 core su N, registri in due parti (calcoli e rete), controllo del programma finito a ogni
compilazione. Con `--exchange` fa partire presto gli invii alle altre FPGA e sceglie il programma con il ciclo più corto **contando lo scambio**.
Piano e revisioni: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md`. Risultati: `docs/rtl-fpga/compilatore-v4/RISULTATI-compilatore-v4.md`.
Lotti e ordine degli invii: `PIANO-lotti-invii.md` e `RISULTATI-lotti-invii.md`, nella stessa cartella.

La parte del solo core v4 (`XRCV`, scadenze, formato v4) non c'è ancora.

## Uso
```
source /home/claude/strumenti/ambiente.sh        # g++ e il file di KaHyPar (lo scrive ../installa.sh)
python3 -m venv /home/claude/strumenti/venv-v4 && /home/claude/strumenti/venv-v4/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6      # solo la prima volta
export PATH=/home/claude/strumenti/venv-v4/bin:$PATH
python compila4.py CHIP.fnx --F 8 --toro 12x8 --memorie-ogni 4 --semi 1 2 3 --uscita NOME
python esegui.py CHIP.fnx NOME --tolti NOME.tolti.txt --cicli 300
```

Un chip che con gli ingressi fermi non fa niente, come PicoRV32, vuole ingressi a caso: `python esegui.py NOME.lavoro/chip.fnx NOME --tolti NOME.tolti.txt --cicli 300 --a-caso 1` (1 è il seme). Senza, la prova dice che non vale.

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
| `--exchange X` | cicli fra l'arrivo dell'ultimo invio e quando l'altra FPGA può cominciare il Vcycle dopo (raccolta, trasporto, consegna). Di serie 0: tutto come senza l'opzione. Con X > 0 il Vcycle del solo calcolo può allungarsi: su una macchina che non manda mentre calcola si compila con 0. **Può rifiutare un chip che senza l'opzione compila** (sotto, "I lotti") |
| `--batches K` | al più K lotti fra due FPGA, da 1 a 7 (di serie 2: sui due chip misurati sta entro l'1 % del meglio) |
| `--row-cost C` | cicli che una riga da 64 byte occupa la linea di chi manda, anche decimale, al più 9 cifre dopo la virgola e 1.000 cicli (di serie 0). Se si dà, X è senza quel tempo |
| `--processi` | processi insieme; ogni FPGA ne usa uno per seme |

Un chip con la sola uscita costante (i nostri Rocket) vuole `--tieni-stato-morto` oppure `--osserva`: senza, tutto il suo stato è morto e il
compilatore si ferma.

Due compilazioni insieme con lo stesso `--uscita` non si possono fare: la seconda si ferma subito. Il programma vecchio con quel nome si toglie
all'inizio, anche se poi un parametro è fuori dai limiti. Resta solo se la riga di comando è scritta male (opzione che non esiste, `--passi 3`): in quel
caso il compilatore non parte. In `NOME.lavoro` possono restare i pezzi e la divisione di una corsa vecchia con più FPGA: non sono il programma.

Le memorie vanno prima dove le vuole il traffico: con N 1 come nella fase 2, con N > 1 prima quelle usate da un'istruzione (`o8.py`), poi le altre dove c'è più posto. Se così non ci stanno, si
sistemano da capo tutte insieme, dalla più grande in giù, in tre modi: nel core più pieno dove entrano, nel più vuoto, un core alla volta. Le istruzioni che le usano si tengono in parti uguali fra i core; lo stesso si prova quando
nessun seme ci sta perché un core ha troppe istruzioni o troppi registri. Con più FPGA, se in una le memorie non stanno, prima si spostano fra le FPGA con quello che le legge (non con `--divisione`). Il programma può venire più lungo.
Il rifiuto dice il motivo:
- "le memorie non stanno": nessuna sistemazione esiste dentro quella FPGA, con quella divisione fra le FPGA. Con più FPGA può esisterne un'altra: si fanno quattro ricerche, e altre quattro anticipando meno letture quando serve; ognuna cambia al più 1.000 scelte, e se non trova niente il compilatore lo scrive ("no partition found").
  **Dove il posto è certo:** se tutte le memorie insieme non superano `F × (C × (S - m) - g)` parole. `C` sono i core con memoria di una FPGA, `S` il loro posto (32.768 parole, 16.384 con `--memorie-ogni 1`), `m` la memoria più grande,
  `g` le parole del gruppo più grande di memorie che devono stare nella stessa FPGA. Due memorie stanno insieme se nello stesso ciclo uno stesso registro, uscita o scrittura le legge tutte e due (anche una per calcolare l'indirizzo dell'altra), o se una si scrive con quello che si legge dall'altra.
  **I legami passano:** se A sta con B e B con C, stanno insieme tutte e tre. Quando non trova posto il compilatore scrive quanto è grande il gruppo più grande che ha tenuto insieme: se supera `C × S`, più scelte non bastano, servono più core con memoria: `--divisione` lì non basta. **Non vuol dire che il chip non ci starebbe:** a volte anticipando altre letture quel gruppo si separa. Con una FPGA sola `g` non conta. Con `--memorie-ogni 1` vale se nessuna memoria supera 16.384 parole. Lo prova `prove.py mano`.
  **Oltre quel limite è una ricerca, e può rifiutare un chip che ci starebbe.** Quanto spesso, su memorie che ci stanno di sicuro (`python memory_limits.py`, 300 casi a caso per riga, 1-8 FPGA, anche con gruppi che devono restare insieme):
  con ogni core riempito a modo suo, posto trovato 300 volte su 300 fino al 94 % delle parole, 295 al 97 %; con lo stesso misto di misure in tutti i core (per esempio una grande e due medie), 300 al 70 %, 299 all'80 %, 298 all'85 %, 292 al 90 %, 267 al 94 %.
  **Le memorie grandi si contano in posti, non in parole:** oltre mezzo core (16.384 parole su 32.768) ce ne sta una per core, oltre un terzo due, oltre un quarto tre. Quando **tutti** i posti di tutti i core con memoria sono occupati, il posto si trova molto meno spesso, con le parole al 67-88 %.
  Con banchi di queste memorie, 8 FPGA e 24 core con memoria per FPGA manca 28 volte su 300 (una per core), 40 su 100 (due), 22 su 40 (tre); con 81 core con memoria (toro 18 × 18) 58 su 100 (una per core). **Con un core con memoria libero per FPGA** manca 0 volte su 440, e 4 su 100 con 81 core; con due liberi mai.
  Si rimedia con più core con memoria (toro più grande o `--memorie-ogni` più piccolo) o con `--divisione`;
- una memoria di più di 32.768 parole si divide da sola in pezzi da un core l'uno (contratto `ISA.md` §6, "Memorie divise fra più core"). Se i pezzi non trovano posto valgono i rimedi scritti qui sopra;
- "none found in two searches of 100000 steps and one core by core: there may be one": tante memorie in core quasi pieni, e la ricerca si è fermata prima di averle provate tutte. Stesso rimedio;
- "programmi oltre" (più di 4.096 istruzioni in un core) e "registri" (più di 1.792 nella pipeline o 256 nella rete): **il compilatore non ha trovato una divisione che ci sta, ma può esistere.** Provarle tutte non si può.
  Conta quanto è pieno il core più pieno, non la media: con `--memorie-ogni 4` le istruzioni di tutte le memorie stanno in un core su quattro. Esempio: 400 memorie piccole in un solo core con memoria si rifiutano, con le istruzioni al 25 % dei programmi dei 4 core.
  **Quanto spesso** (`python memory_limits.py`, `risultati/memory-limits.txt`; memorie da 2 parole di 64 bit, ognuna col suo registro, accanto a 0-4 memorie grandi per core, 3 semi): fino a 60 per core con memoria compilano tutti i 96 chip provati;
  con 80 se ne rifiutano 2 su 32, con 100 3, con 120 12. Sono chip a caso, non una garanzia: uno con 54 per core è stato rifiutato con i semi di serie e compila con il seme 19.
  Si rimedia con altri semi (`--semi 4 5 6 7`) o con più core con memoria.

Con più FPGA e migliaia di memorie la ricerca di un'altra divisione può durare un minuto o più: quando comincia lo scrive.

Con `--memorie-ogni 1` ogni core ha una sola URAM (16.384 parole) se la memoria più grande ci sta, come nella fase 2: tre memorie da 10.000 parole in 2 core si rifiutano, e con
`--memorie-ogni 2` in 4 core compilano (2 core da 32.768 parole).

Con più FPGA un chip può aver bisogno di anticipare certe letture e non altre: il compilatore prova con tutte, poi senza quelle che legano memorie separate, non le vie di mezzo. Se non trova posto lo scrive. Con più FPGA gli ingressi non possono chiamarsi `x:...`, e una memoria di nome `anticipa/` più un numero può fermare il compilatore.

La divisione e il resto (`divu`, `modu` e simili) non ci sono: è un limite della fase 2 (`docs/rtl-fpga/fase2/LEGALIZZAZIONE.md`, L6). Il compilatore si ferma con `NON COMPILATO`, una traccia di Python e, nell'ultima riga, il motivo.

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
| `golden.py`, `golden.txt` | impronte fissate di quello che il compilatore produce oggi su 753 casi (sotto) |
| `github/` | le prove lunghe sulle macchine gratuite di GitHub Actions: partono quando cambia `github/run.txt` (`.github/workflows/compiler-v4.yml`) |
| `coverage_check.py` | cerca regole, controlli e istruzioni del codice che nessuna prova guarda (sotto) |
| `rules.txt` | tutto il §3 del piano a pezzi, ognuno con i guasti che lo rompono o il motivo per cui non è una regola |
| `rules_batches.txt` | lo stesso per il §2 del piano dei lotti |
| `mutants.txt` | i cambiamenti del codice che nessuna prova vede, ognuno misurato (`reasons`) e con il motivo |
| `confronto_passi.py` | due passi contro uno, dal rapporto di una compilazione con `--anche-un-passo` |
| `measure_exchange.py` | la misura dei lotti su Rocket a 64 core e lr10, dalle divisioni già fatte |
| `memory_limits.py` | quante memorie piccole stanno in un core con memoria prima che il chip si rifiuti |
| `misura_c64.py` | il Rocket a 64 core del confronto (contatori impacchettati, divisione di A2) |

Tutto il resto (`fase1`, `fase2/compilatore`, `fase3/modello`, `quota-scambio`, `o8-memorie`) si usa da fuori: nessun file loro cambia.

## I lotti
`NOME.batches.json` (il programma `.fnxp` non cambia): `exchange`, `row_cost`, `batches_per_pair`; `vcpl` del solo calcolo; `period`, il ciclo contando lo scambio
se tutte le FPGA partono insieme; `period_own_pace`, se ognuna riparte appena ha i suoi lotti; `cuts`, i cicli a cui ogni FPGA chiude i suoi gruppi; `lotti`, con i nomi di
`ISA-v4.md` §8 e senza `scadenza`, che metterà `XRCV`.

**I limiti del core v4.** Con X > 0 fermano la compilazione, senza l'opzione avvisano e basta: raccolta al più 4.096 passi e non più lunga del periodo, al più 512 valori in coda in un core, 255 righe per lotto, 1.024 righe per verso contando due copie.
**La coda può essere più corta:** dal 25/12 il circuito si costruisce con 512 o con 256 posti (`FNX_CODA`, `docs/rtl-fpga/fewer-bram/RISULTATI.md`). Il compilatore non sa quale e controlla 512: un programma che ne usa da 257 a 512 si compila, e un circuito da 256 lo rifiuta al caricamento, con il motivo. Il Rocket a 64 core ne usa 72.
Per la raccolta e la coda succede con pochi cicli di calcolo e molto scambio (per esempio 100 parole mandate a tutte le altre FPGA in 87 cicli); per le righe, con troppe parole: più di K × 8.160 da una FPGA a un'altra, o circa 16.000 in tutto che partono da una FPGA o ci arrivano (al più 16.384, 32 per riga; ogni lotto in più può costare una riga: vicino al tetto si prova `--batches 1`, che però non basta se una coppia da sola passa 8.160: lì, oltre circa il 98 % del tetto, resta il rifiuto). Prima di rifiutare si prova il programma di oggi. Si rimedia con meno FPGA, con `--batches` più alto se è la lunghezza di un lotto e più basso se sono le righe per verso, o senza l'opzione; un `--exchange` più lungo aiuta solo la raccolta e la coda, e vale solo se è vero.

## Prove
`python prove.py` (circa un quarto d'ora con 4 processi) le fa tutte (i numeri di `risultati/` escono con `uguale --quanti 1600`, `riparto --quanti 1600`, `caso --quanti 2400`, `room --quanti 1600`, `disco --quanti 2400`, `guasti` e `guasti --da 5000`); `caso`, `uguale`, `mano`, `divisione`, `riparto`, `room`, `disco`, `comando`, `morti`, `golden` o
`guasti` una sola. `room` costruisce chip con tante memorie, tagliate dai core: il posto per le parole c'è di sicuro, e un rifiuto con i semi di serie è un errore (con un seme solo un chip con 126 memorie piccole per core può non stare per le istruzioni). Le memorie piccole con un registro ciascuna sono da 30 a 45 per core con memoria: con 40-60 si arriva al limite scritto sopra (un chip con 54 rifiutato). `disco` confronta la strada della riga di comando con quella in memoria; `comando` usa la riga di comando vera, controlla ogni
opzione e uccide il processo a metà.

`python test_batches.py` (circa cinque minuti con 4 processi) fa quelle dei lotti; `programs`, `roads`, `cuts`, `pace`, `queues`, `disk`, `stopped`, `check`, `same`, `masks`, `command` o `faults` una sola.

`golden` (mezzo minuto) ricompila 753 casi piccoli e confronta l'impronta di tutto quello che si vede da fuori: programma, documento, candidati, file
scritti, rapporto, messaggi, rifiuti, codice d'uscita, e che cosa dice il controllo su programmi rovinati. Dice che il compilatore non fa più quello che
faceva quando è stato rivisto; se è giusto lo dicono le altre prove. Dopo un cambiamento voluto: `python golden.py --write`, guardare quali casi sono cambiati
e scrivere nel commit perché proprio quelli. Le impronte valgono con gli strumenti di `ambiente.sh`. Con `--against FILE` si confronta con quelle di prima dei lotti: senza `--exchange` esce tutto uguale, tolto un elenco scritto di cose nuove.

`python coverage_check.py` cerca quello che `prove.py` non guarda. Esce con un errore se trova qualcosa.

| Parte | Che cosa fa fallire | Tempo (4 processi) |
| --- | --- | --- |
| `rules` | una frase cambiata o nuova nel §3 del piano o nel §2 di quello dei lotti, una regola senza un guasto in `prove.py` o `test_batches.py`, un guasto che nessuna regola nomina. Guarda l'abbinamento: che un guasto rompa tutta la regola lo decide chi lo scrive | un attimo |
| `errors` | un errore di `controlla4.py` che non esce mai; un programma rovinato che il controllo accetta e il modello della ISA no | un quarto di minuto |
| `mutants` | un'istruzione che si può cambiare (togliere, saltare, con un termine, un argomento o un elemento in meno, con un altro confine, segno o costante intera: l'elenco è nella classe `Mutant`) senza che una prova se ne accorga, se non è in `mutants.txt` con il motivo; una prova che fallisce anche senza cambiamenti | circa 3 ore (3 h 11 min, con altre misure in corso); `--modules registri4` prova un modulo solo, `--functions prepara` solo quella funzione |
| `reasons` | una riga di `mutants.txt` che un effetto ce l'ha: ognuna si confronta con il compilatore di oggi su altri circuiti che passano davvero da lì (tutti se sono al più 2.500, se no 1.000). Le righe dove non passa nessun circuito sono segnate `NOT REACHED`: per quelle vale solo il motivo scritto. Il circuito che la smentisce va in `FOUND` di `golden.py` e la riga esce dall'elenco | circa un'ora e mezza |

`mutants` usa meno circuiti di `prove.py` (per esempio 40 di `riparto` invece di 500): se una riga gli sfugge, la prova intera può vederla.

Chi cambia il §3 del piano aggiorna `rules.txt`, chi cambia il §2 di quello dei lotti `rules_batches.txt`; chi cambia il codice rilancia `mutants` sul modulo cambiato.

`controlla4.py` guarda anche la forma del documento (core o caselle scritti due volte, FPGA e registri che non esistono, parole in più o in meno), ma chi la guarda tutta è il
modello della ISA, che rilegge il documento quando si scrive il file.

# lr10 con tutti i 97 core al lavoro: piano corto (24/12/2026)

**Che cosa si fa:** un programma che fa lavorare tutti i 97 core di lr10, eseguito dentro il modello del motore e confrontato con Verilator a ogni ciclo. In più, gratis, si misura se Verilator cambia velocità quando lavorano tutti. Costo 0 €. È un modello in C++, non una FPGA.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione di chip più veloci di Verilator, a startup di chip. Qui nessun numero di mercato.

Da dove viene: `../lavori-lanciabili/CONTROLLO-24-12-lr10-kit.md` (**C**), che fissa ingressi, trappole e ordine delle prove. Parole: **P** = `lab/rtl-fpga/lr10-program/` a 2ea5d561; **3x3** = lo stesso chip con 6 core; **modello** = `run_model.cpp` di P.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo i file:** i commit di partenza sono già tutti su `claude/agenti`; i core hanno l'unità per i numeri con la virgola (FPU), il divisore e le istruzioni compresse, che `mt-mm` quasi non usa; `run_model --save` scrive quali registri e memorie sono cambiati, uno per uno.
- **NON verificato, lo dicono le prove:** cicli e durata del programma nuovo, quanti registri si muovono, se la velocità di Verilator cambia.

## 1. Il programma (`sw/all_cores.S`)
Parte da `traffic.S` del banco UVM (258de858), con questi cambi:
1. **Solo 64 KiB.** Blocchi privati nelle etichette da 2 a 15: fino a 64 core ⌊64/core⌋ gruppi interi da 14 blocchi; oltre, i core h e h+64 si dividono un gruppo, 7 blocchi a testa. Un gruppo della cache ne tiene 4, quindi la cache deve sempre restituirne.
2. **Un pezzo in più a ogni giro**, uguale per tutti i core e ripetuto M volte: divisione e resto, scritture da 1, 2 e 4 byte, `lr`/`sc`, istruzioni compresse, e la FPU (somma, prodotto, prodotto e somma, divisione, radice, doppia e singola precisione). Serve a muovere le parti che `mt-mm` lascia ferme e a far lavorare i core invece di aspettare la memoria. I risultati entrano nell'accumulatore del core. La FPU parte spenta: il programma la accende (`mstatus.FS`), azzera i suoi registri e manda ogni eccezione (`mtvec`) a un'uscita di errore, che scrive un numero diverso da 1.
3. **I risultati vanno in memoria**, non sul bus mmio. Il core 0 li confronta con quelli attesi e scrive su mmio 1 se sono tutti giusti, se no 2 + il numero del primo sbagliato. Così un errore di un core qualunque arriva alle uscite. Il valore si scrive con `sd`.
4. **Alla fine ogni core rilegge i suoi blocchi privati**: se no quello che ha scritto nell'ultimo giro non lo ricontrolla nessuno.
5. **Una parola diversa da zero che nessuno legge**, per il guasto "parola mai letta" di `faults.py`.

**Quanto lavorano davvero.** Ogni core conta i suoi cicli e le istruzioni finite, togliendo quelle passate ad aspettare gli altri. Una versione di prova dello stesso programma, usata solo in Verilator, le manda sul bus mmio dopo la fine del lavoro; fino a lì è uguale ciclo per ciclo. **Soglia fissata prima:** ogni core finisce almeno 0,25 istruzioni utili per ciclo; se no si alza M.

**I risultati attesi** li calcola `make_program.py` senza il chip e li mette nel programma. Secondo calcolo, indipendente: il chip stesso in Verilator, che finisce con 1 solo se sono uguali. Prova contraria: con un valore atteso cambiato apposta deve finire con un numero diverso da 1.

**Giri e M** (`choose_size.sh`): M è il più piccolo fra 1.024, 1.280, 1.536 e 2.048 che su lr10, con 2 giri, passa la soglia. La lista era 128-1.024: cambiata il 24/12 dopo la prima corsa su lr10, dove con M 128 i core finiscono 0,06 istruzioni utili per ciclo, perché in 97 si contendono la cache comune. La soglia non è cambiata. Poi 3 giri se passano ancora la soglia entro 300.000 cicli (non si prova se già 2 giri sono più lunghi), se no 2 (mai meno: un dato privato si rilegge solo dal secondo giro). Lo stesso programma in tutte le prove su lr10. Una corsa che finisce male ferma tutto: non vuol dire "programma troppo piccolo".

**Programma corto per il 3x3:** 2 giri e M 32, sotto la soglia. Serve ai guasti, che sono più di cento corse.

## 2. Le prove, in ordine
| # | Prova | Passa se |
| --- | --- | --- |
| 1 | programma in Verilator, chip pubblicato con 64 KiB, su 3x3 e lr10 | finisce con 1; con un valore atteso sbagliato no |
| 2 | velocità di Verilator | si scrive il rapporto di ogni coppia (§3) |
| 3 | 3x3 nel modello | 40 segnali uguali al chip pubblicato e 43 uscite uguali allo stesso Verilog convertito, a ogni ciclo; alla fine tutti i registri e le memorie uguali, per nome |
| 4 | lr10 intero nel modello, dal reset alla fine | 40 segnali uguali a ogni ciclo, 0 differenze; memoria da 64 KiB uguale; si scrive quanti registri e memorie si muovono, in tutto e core per core |
| 5 | stati a caso su lr10 compilato (`esegui_grande.py --ogni 10`) | almeno 60 cicli uguali all'interprete a ogni ciclo, 0 differenze, in **due** corse: ingressi tutti a caso, e poi chip sempre fuori dal reset (ingresso basso, e a 1 i registri che contano i tre cicli di reset). Con il reset a caso il chip ne è fuori solo per circa un ciclo su sei (trovato dalla revisione) |
| 6 | guasti sul 3x3: le 12 istruzioni di P, poi 100 a caso con altri due semi | nessuna soglia: si scrive quante se ne vedono con `mt-mm_2`, con il programma nuovo, e poi con gli stati a caso. Il programma senza guasti deve passare |
| 7 | gstack e revisore esterno | zero critici e alti |

**Impronte:** il chip convertito e il programma compilato si rifanno e devono avere le impronte salvate in P (`results/lr10-compile.txt`, `results/3x3-convert.txt`). Se sono diverse ci si ferma e si cerca il perché.

**Prova 6, stati a caso.** `esegui_grande.py` non legge un programma guastato. Pezzo nuovo, `run_states.cpp`: usa il motore veloce di `run_model.cpp` senza cambiarlo, legge lo stesso file guastato (`.fnxm`) e un file con stati, ingressi e risposte giuste dell'interprete sul chip riscritto dal compilatore. Così il guasto è proprio lo stesso. 60 cicli, stati nuovi ogni 10, due serie: ingressi tutti a caso (come `esegui_grande.py`) e chip sempre fuori dal reset. In più, una serie da 300 cicli con stati nuovi a ogni ciclo. Un guasto è visto se cambia un'uscita, un registro o una memoria a un ciclo qualunque. Quelli mai visti si elencano.

## 3. La velocità di Verilator (regola fissata prima di misurare)
- Eseguibile: configurazione "guida" di `verilator-lr10/` (stesse opzioni, stesso `harness.cpp`, clang 18), uno per 1, 2 e 4 thread. Lo stesso eseguibile per i due programmi.
- Un solo modo di mettere i thread: "fissato" (`numactl`, un core vero per thread, poi i gemelli).
- 4 coppie intere (3 se la quarta non sta nelle 6 ore della macchina, e si scrive), dal reset alla fine, in ordine alternato: A B, B A, A B, B A. A = `mt-mm_32`, B = programma nuovo. Una coppia vale solo se le due corse finiscono al ciclo giusto con le impronte giuste.
- Per ogni coppia: velocità di B diviso velocità di A. Si scrive ogni rapporto e la mediana.
- **Scarto fra corse uguali** = la più veloce diviso la più lenta dello stesso programma, meno 1; vale il più grande dei due programmi.
- **Si avvisa il coordinatore** se, con un numero qualunque di thread, la mediana dista da 1 più del 10% **e** più dello scarto; **oppure** se tutti e 4 i rapporti distano da 1 più del 10% dalla stessa parte. La seconda parte serve quando la macchina rallenta piano piano: lo scarto cresce, i rapporti no.
- Ogni numero di thread ha una macchina sua: i rapporti valgono dentro una macchina. Le velocità assolute non si confrontano fra macchine e non sono il numero del 5,5×.

## 4. Dove gira
- **GitHub Actions** (regola 4 di Mirco), file nuovo `.github/workflows/lr10-all-cores.yml`, che parte solo quando cambiano lui o `ci-trigger.txt`: 3 macchine per la velocità, 1 per la prova 4, 1 per la prova 5. In tutto 5, il massimo è 6, e un lancio nuovo aspetta la fine di quello prima. Ogni macchina scarica il chip con tutta la storia di git (`fetch-depth: 0`, se no mancano i commit fissati) e si costruisce tutto da sola; escono solo log e impronte.
- **Prima** la prova 1 su lr10, insieme a quelle che non dipendono dalla sua misura: la prova 5 e, su tre macchine, il 3x3 (prove 3 e 6). Dalla prova 1 escono giri, M, ciclo finale e impronte, che si scrivono in `expected.txt`; solo dopo partono le altre 4 macchine. La prova 4 confronta impronte a ogni 10.000 cicli dei 40 segnali invece delle tracce, perché le tracce non passano da una macchina all'altra. `ci-trigger.txt` dice quale dei due lanci è.
- **Questo container:** le prime prove sul 3x3 e quelle degli script.
- Il modello su lr10 può durare più di un'ora: tetto di 6 ore per macchina. Se non basta, i giri sono 2.

## 5. File
`lab/rtl-fpga/lr10-all-cores/`: `sw/`, gli script delle prove, `run_states.cpp`, `results/` (log e impronte). Niente Verilog, programmi compilati o tracce nel repository. I file di P e degli altri lavori si usano e non si cambiano.

## 6. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| La compilazione di lr10 (10,4 GB) non sta in una macchina GitHub da 16 GB | memoria di scambio su disco come nel banco UVM; se no si fa qui |
| Il programma nuovo si blocca su un chip | si prova prima sul 3x3 in Verilator, con un tetto di cicli |
| Verilator e modello diversi | è quello che si cerca: ci si ferma, si scrive il primo ciclo diverso e si cerca la causa; non si cambia programma per farlo passare |
| Il risultato del compilatore cambia da una macchina all'altra | si confrontano le impronte prima di correre |
| Il rumore delle macchine gratuite copre la differenza | lo dice lo scarto; in quel caso si scrive "non si vede con questo rumore", non "non cambia" |

## 7. Revisioni del piano
| Giro | gstack `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 critici, 0 alti, 4 medi, 3 bassi: **PULITO** (`gstack/01-plan-eng-review.md`) | 0 critici, 0 alti, 1 medio, 5 bassi: **PULITO** (`gstack/02-revisore-esterno.md`) | corretti tutti: seconda regola per la velocità, reset basso nella prova 5, quanto lavora ogni core con una soglia, lr10 in Verilator prima del resto, parola mai letta, FPU accesa, ultima rilettura, seme diverso, un lancio alla volta |

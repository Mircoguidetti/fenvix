# Piano: pacchetti UVM su lr10 intero (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
**Incarico:** `../lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md` §1. Regola, trappole e prove di chiusura sono scritte lì e non cambiano. 0 €, nessuna macchina GitHub salvo il §6. Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere".

## 1. La domanda
Con gli agenti UVM dentro, un ciclo di lr10 resta abbastanza corto per il 4× con 22 agenti? Oggi il conto usa un rallentamento del 15% (e +1% di operazioni) che nessuno ha misurato.

**Regola del foglio, su 22 agenti, mediana dei semi 1, 2, 3, scambio 1.919, una volta con la corsia e una senza:** sotto 2.447 cicli regge anche a 229,9 MHz; fra 2.447 e 2.661 solo con un clock più alto, e si scrive quale; sopra 2.661 non regge, e si dice con quanti agenti sì.
**Accanto, non al posto,** lo stesso esito con il costo nuovo di UVM (`../uvm-light-stops/RISULTATI.md` §5): le soglie si calcolano con `light4.py` prima di leggere i cicli e si scrivono nel §7.
L'esito con la corsia vale quando il suo circuito c'è: il 26/12 è su `claude/agenti` (`lane-circuit/`); che cosa prova e che cosa no si legge nel suo foglio e si riporta.

## 2. Pezzo A: i cicli
**I chip.** Una sola conversione per ogni numero di agenti (`chip.sh`): 1 agente = solo i due bus, 8 = 6 core guardati, 22 = 20 core guardati, tutti su lr10 con 97 core. 0 agenti = lr10 di sempre (`219896a3`). La logica riceve `cores` = 97, i core del chip e non quelli guardati, come nella corsa di Verilator.
**I programmi.** 8 FPGA, core a 5 stadi, scambio 1.919, `--levels 3`, memorie in un core su 4, corsia 18x17 (306 core) e senza 18x18 (324), semi 1, 2, 3 uno alla volta. Il compilatore è quello di `multi-fpga/`, non cambiato.
**Lo stato morto.** UVM legge gli anelli per nome, quindi tutti i programmi si compilano con `--keep-dead-state`, anche quello con 0 agenti. Il programma con 0 agenti e senza stato morto è già misurato: la differenza fra i due è il costo dello stato tenuto, e si scrive a parte.
**Cambiato il 26/12 alle 22:18 UTC, prima di leggere un solo numero di cicli con gli agenti dentro.** Il primo programma con 22 agenti e tutto lo stato morto si è fermato a metà (l'ho fermato io): il front end diceva 17.910 parole fra le FPGA contro 2.790 del chip già misurato, e una FPGA sola ne riceveva 12.827, quasi tutte dai registri del centro del chip (`system_bus_noc`), per calcolare registri che nessuno legge. MISURATO. I numeri già pubblicati (2.064 e 2.228) sono senza quello stato, quindi il confronto non sarebbe stato alla pari. Adesso `trim.py` toglie solo lo stato che **né le uscite né UVM** chiedono: tutti i registri e le memorie della logica dei pacchetti (`u_logic/`) contano come uscite. È `morti.togli` del compilatore, con la lista delle cose da osservare. Su 22 agenti toglie 12.631 fra registri e memorie; il peso della divisione scende da 88.759 a 10.201 parole. Il programma si compila con `--keep-dead-state` dal chip così ridotto e **si controlla contro il chip intero**. Con 0 agenti non c'è logica da tenere, quindi il chip ridotto è quello già misurato: i suoi 6 programmi si prendono da `lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt` e non si rifanno (riga 3 della tabella). Le soglie e la regola non cambiano. Per chi usa il motore: un registro tolto non si può guardare per nome da UVM; se serve, si aggiunge alla lista.
**La divisione fra le FPGA:** `words-1`. `github/split.py` toglie lo stato morto prima di dividere, quindi non va bene qui. `split_all.py` fa gli stessi passi senza toglierlo; con l'opzione per toglierlo deve ridare la divisione di `split.py`, byte per byte (`bfb3fb4a…`).

| Ordine | Programmi | Quanti |
| --- | --- | --- |
| 1 | prova dello strumento: 0 agenti, stato morto tolto, seme 3 con la corsia (2.064) e seme 2 senza (2.228) | 2 |
| 2 | **22 agenti**, con e senza corsia: la regola si applica qui | 6 |
| 3 | 0 agenti: già misurati, non si rifanno | 0 |
| 4 | 8 e 1 agenti | 12 |

Se la prova dello strumento non ridà gli stessi cicli ci si ferma e si cerca la causa. L'esito della regola si dice a Mirco appena c'è la riga 2, dicendo che le righe 3 e 4 mancano.
**Se 22 agenti finiscono sopra una soglia di meno del 5%,** prima di dire di no si guarda quanto costa lo stato morto che UVM non legge: è l'unica cosa del programma che si può togliere senza cambiare niente al cliente. È un numero in più, non cambia la regola.

**Seconda divisione, aggiunta il 28/12 dopo aver visto i cicli con lo scambio a 2.240 e 2.700** (saliti fino a 2.602 e 3.092). `near.py` toglie la porta `hr_*` che nessuno legge, dà a ogni core la sua copia di `u_mmio/head` e divide `stop_next` in un pezzo per agente; `split_like.py` prende la divisione del chip senza UVM e mette la logica di ogni agente accanto a quello che guarda. La regola resta applicata sulla prima divisione, scritta prima dei numeri; la seconda si riporta accanto.

## 3. Pezzo A: i programmi fanno quello che fa il chip (prova 2)
`run_chip.py` rifiuta un programma con letture anticipate, perché un registro `anticipa/N` messo a caso non va d'accordo con la memoria. `run_early.py` usa le stesse funzioni e in più:
- dopo ogni registro messo a caso rifà i registri `anticipa/N` con `derived.cones` e `derived.values` (il modo scritto nel contratto, `../isa-v4/ISA-v4.md` §6.3), leggendo le memorie **del programma**;
- a ogni ciclo controlla che ognuno valga la parola di memoria che il suo indirizzo indica;
- gira per 30 cicli su ogni programma, registri a caso ogni 10. Due guasti messi apposta devono essere visti: un registro anticipato non rifatto e un bit di registro cambiato.

**Cambiato il 28 e 29/12, dopo le revisioni 4 e 5.** Prima il chip ridotto si confronta con quello intero per ogni stato, espressione per espressione (`same_circuit.py`, obbligatorio in `cycles.sh`). Poi `run_early.py` confronta il programma con il chip ridotto: le memorie partono piene di parole a caso, i registri a caso ogni 3 cicli, e dopo i 30 cicli `reach.py` cerca altri stati finché **ogni scrittura di ogni memoria** ha cambiato ogni suo pezzo di 16 bit, cioè quello che scrive una sola istruzione. Se uno non cambia mai, la prova si rifiuta. Con i soli stati a caso, nel chip a 6 core avvenivano 680 scritture su 846: un programma senza le altre sarebbe sembrato giusto. Terzo guasto apposta: una scrittura persa.

`early_reads` sul compilatore nuovo: dal front end si prende quale memoria legge ogni registro anticipato. Nessuna deve stare in `u_logic`, dove UVM scrive a motore fermo. Se una c'è, il programma si rifiuta. Su lr10 senza pacchetti le letture anticipate sono 0: zero va bene se è anche il numero del rapporto, e allora il primo dei due guasti si prova solo sul chip a 6 core.

## 4. Pezzo B: il motore del formato nuovo attaccato a UVM
**Che cosa si copia.** `run_v4.cpp` ed `export.py` dal commit `a3d95b49` del ramo `claude/project-thread-jg0mhu` (non ancora su `claude/agenti`), presi da git e non riscritti. `attach_engine.cpp` di `uvm-ring-sum`: messaggi, guasti, confronto con Verilator. `pk_attach.cpp` è quello di `uvm-light-stops`, non cambiato.
**Che cosa si scrive.**
- `names.py`: accanto a `OUT.run`, un file con nome, larghezza e posto di ogni ingresso, uscita, registro e memoria.
- `engine_v4.cpp`: `attach_engine.cpp` con dentro la macchina di `run_v4.cpp` al posto di `Macchina`. Le scritture per nome rispettano tutte le copie e le cassette. Un registro anticipato la cui memoria è scritta dal banco è un errore, non un silenzio.
- `--twin` (confronto con il modello vecchio) non serve più: al suo posto c'è il confronto con Verilator a ogni ciclo, e `run_v4` ha già le sue prove contro l'interprete (`../lr10-v4-run/`, ramo detto sopra).

- Le uscite si leggono come parole da 32 bit, quante ne servono: `run_v4.cpp` le tiene in 64 bit, e `hr_head` ne ha 96.
- `tb_attach.sv` e `build.sh` di `uvm-ring-sum` hanno un numero solo per i core del chip e per quelli guardati. Qui sono 97 e 20: una copia dei due file li separa (97 a UVM, 20 a chi legge gli anelli). `pk_attach.cpp` non cambia.

**`stop_next`** resta un'uscita, letta a fine ciclo come oggi.

| Prova | Passa se |
| --- | --- |
| B1. Chip a 6 core buono e guasto, con e senza corsia (4 programmi), con Verilator accanto | tutti i registri e le uscite uguali a ogni ciclo, le memorie a ogni ciclo per i primi 3.000 e poi ogni 1.000: 1 corsa intera con 8 agenti per ogni programma buono, 1 con un guasto per ogni programma guasto; un bit cambiato apposta è visto |
| B2. `check.sh` | 12 corse buone su 12 e 28 su 28 con i 7 guasti, sia con la corsia sia senza |
| B3. `link_faults.sh old` | 128 su 128 visti, con e senza corsia. Le 95 nuove con la corsia |
| B4. lr10 intero, 22 agenti, seme 1, `+WINDOW=120000 +MAX_OPEN=300000` come nella corsa di Verilator | 316.253 cicli, 9.019 operazioni, 0 errori |
| B5. lr10, riga per riga | si rifà la registrazione in Verilator in questo container (`uvm-packets/build.sh both`, 20 core guardati) e la lista delle operazioni è uguale riga per riga. La registrazione serve comunque a B4, perché le attese devono essere le stesse |

Il programma di lr10 di B4 è quello con la corsia, seme mediano. Quello senza corsia si fa se resta tempo; altrimenti si scrive che manca.
**Tempo.** `run_v4` fa circa 51 cicli al secondo su lr10 con 3 thread (MISURATO nel suo foglio): B4 dura circa 1 ora e 45, quindi si alzano i tempi massimi: `LIMIT=14400` per la corsa, `+WAIT_MS=600000` e `--wait-ms 600000` per una risposta (4.094 cicli fra due fermate sono 80 secondi, e il limite di serie è 60). Sul chip a 6 core si misura prima; se B2 supera 5 ore si traduce il programma in C++ come fa `native_gen.cpp`, e la traduzione si prova contro `run_v4`.

## 5. Il conto del 4×
`cost_lr10.py`: la formula di `light4.py`, con il tempo vero di un ciclo (cicli ÷ clock) al posto di `V / 5,5 × (1 + operazioni) × 1,15`. Dà, per 1, 8 e 22 agenti, con e senza corsia, a 229,9 e 250 MHz: volte Verilator (numero basso e alto), clock più basso che basta per 4×, e il rallentamento vero al posto del 15%. `cost_lr10.sh` lo rifà con awk, senza codice in comune. Con i cicli finti che riproducono il 15% deve ridare 4,16 e 4,13.

## 6. Macchine e tempi
Una compilazione alla volta (8-9 GB, 2 processi). 26 programmi da 25-45 minuti fanno 11-20 ore nel container. Dopo la riga 2 si chiede al coordinatore se ci sono macchine GitHub libere per le righe 3 e 4; senza, si continua qui.

## 7. Soglie con il costo nuovo di UVM, calcolate prima di leggere i cicli
CALCOLATO il 26/12 con `cost_lr10.py --limits`, prima di compilare il primo programma con gli agenti. Con il tempo finto di `light4.py` lo stesso programma ridà i suoi numeri (`--control`: 4,161 e 4,131).

| 22 agenti, cicli al massimo per il 4× | 229,9 MHz, mezzo; peggiore | 250 MHz, mezzo; peggiore |
| --- | --- | --- |
| **regola del foglio** (UVM come in `uvm-ring-sum`) | 2.465; **2.447** | 2.680; **2.661** |
| accanto: UVM più leggero | 2.550; 2.529 | 2.773; 2.751 |

## 8. Limiti già noti
- Il motore è un modello; il clock di 250 MHz non è mai stato ottenuto. Il massimo visto è 229,9 MHz, con 14 stadi e 64 core.
- **I cicli valgono se lo scambio dura davvero 1.919 cicli** (stima). Il limite prudente del circuito, con un trasporto di 2.032, è più alto: `cycles.sh` lo scrive accanto (`exchange_bound`). Per i 6 programmi con 22 agenti si dà anche il ciclo con lo scambio lento (2.700), come in `multi-fpga`.
- La fermata (`stop_next`) è un'uscita: sulla FPGA fermarsi da dentro il chip può allungare il ciclo, e il compilatore non lo conta (`stop_word` falso).
- Il costo di UVM è del nostro banco, misurato sul chip a 22 core e portato su lr10.
- Il chip non ha licenza: Verilog, programmi e registrazioni restano fuori dal repository e dai log.

## 9. Revisione
| Giro | Chi | Critici / alti / medi / bassi | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/01`) | **pulito**: 0 / 0 / 2 / 2 | tempi massimi di B4, uscite oltre 64 bit, zero letture anticipate, una cifra |
| 1 | revisore esterno nuovo (`gstack/02`) | **non pulito**: 0 / 1 / 3 / 2 | l'alto: UVM avrebbe chiesto gli anelli di 97 core e la logica ne ha 20. In più: `cores` = 97 nella logica, le memorie non a ogni ciclo. Corretti tutti |
| 2, codice | gstack `review`, tutti gli specialisti (`gstack/03`) | **pulito**: 0 / 0 / 2 / 1 | un programma bocciato dal controllo non si riusa; accanto ai cicli anche il limite prudente dello scambio; parole sbagliate rifiutate |
| 2, codice | revisore esterno nuovo (`gstack/04`) | **non pulito**: 0 / 1 / 1 / 1 | l'alto: un tipo di lavoro per GitHub non sarebbe mai partito. Corretti tutti |
| 3, correzioni del codice | revisore esterno nuovo (`gstack/05`) | **pulito**: 0 / 0 / 1 / 1 | `run_early.py` anche per i programmi senza stato morto; una riga di lavoro incompleta si ferma |
| 4, seconda divisione e correzioni | gstack `review`, tutti gli specialisti (`gstack/06`) | **non pulito**: 0 / 1 / 2 / 1 | la prova debole dei pezzi nuovi; `six.sh` rotto dal nuovo valore di serie. Corretti tutti |
| 4, seconda divisione e correzioni | revisore esterno nuovo (`gstack/07`) | **non pulito**: 0 / 1 / 3 / 1 | nasce `same_circuit.py`; ogni copia e ogni pezzo di `stop_next` da solo; impronte nei nomi delle corse |
| 5, correzioni | revisore esterno nuovo (`gstack/08`) | **non pulito**: 0 / 1 / 0 / 1 | l'alto: 317 memorie su 837 non si scrivevano mai nei 30 cicli. Cambiato metodo: `reach.py` fa avvenire tutte le scritture |
| 6, codice e risultati | gstack `review`, tutti gli specialisti (`gstack/09`) | **pulito**: 0 / 0 / 1 / 3 | una riga del foglio diceva più di quello che era stato provato; conteggi mancanti in `runs.txt` |
| 6, codice e risultati | revisore esterno nuovo (`gstack/10`) | **pulito**: 0 / 0 / 2 / 2 | ogni pezzo di 16 bit e non solo ogni scrittura; scritto nel foglio che cosa la prova non vede; la corsa del chip dice di quale chip è |
| 7, correzioni | revisore esterno nuovo (`gstack/11`) | **pulito**: 0 / 0 / 1 / 1 | mancavano le 6 righe con 8 agenti; un intervallo sbagliato |
| 8, parte nuova su un motore diverso (29/12) | revisore esterno nuovo (`gstack/12`) | **non pulito**: 0 / 3 / 3 / 2 | tre frasi troppo ottimiste su come si collegano i test dei clienti e sul costo di UVM. Corrette tutte |
| 9, foglio corretto | revisore esterno nuovo (`gstack/13`) | **pulito**: 0 / 0 / 3 / 3 | 10 programmi della prima divisione e non 9; casi in cui il guscio non si ferma; una prova sola su lr10 |
| 10, ultime correzioni | gstack `review`, non completa (`gstack/13`) | **non pulito**: 0 / 1 / 2 / 2 | mancavano le righe dei giri 9 e 10; un banco a metà fra le due strade non è provato |
| 10, ultime correzioni | revisore esterno nuovo (`gstack/13`) | **pulito**: 0 / 0 / 1 / 1 | "rari" non era provato |
| 11, commit 327c6e65e | gstack `review` completa, tutti gli specialisti (`gstack/14`) | **pulito**: 0 / 0 / 2 / 2 | "spesso" e "di solito" non erano misurati; una frase sulla prima divisione a 2.240 non era vera |
| 11, commit 327c6e65e | revisore esterno nuovo (`gstack/14`) | **pulito**: 0 / 0 / 1 / 1 | lo stesso, con il testo proposto da lui |

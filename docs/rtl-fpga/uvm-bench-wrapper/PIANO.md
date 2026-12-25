# Il banco UVM di riferimento sul nostro guscio: piano corto (25/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, paragrafo 3. Costo 0 €. Le 32 corse sul guscio con i guasti (4c) vanno su 4 macchine GitHub gratuite, autorizzate dal coordinatore il 25/12 alle 11:26 UTC; tutto il resto nel container.

**Domanda:** lo stesso banco UVM, senza cambiarlo, dà lo stesso esito sul chip a 6 core in Verilator e sul guscio generato da noi?
**Non è** una misura di velocità del motore: il guscio qui usa il motore simulato in C++.

Parole: **impronta** = un numero calcolato da tutte le porte a ogni ciclo; due corse con la stessa impronta hanno avuto gli stessi valori.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, leggendo:** `genera.py`, `confronto_casuale.py`, `faults.py`, `build.sh`, `tb.sv` al commit 73e28dc2. I 6 fili `z` di `DCache.sv` (r. 985-990) entrano solo in 6 moduli fatti di soli fili, e nessuna delle loro 102 uscite è usata (`z_readers.py` lo conta).
- **Calcolato, non misurato:** una corsa del banco sul guscio dura circa 33-41 minuti (70-88 cicli al secondo, da misure già salvate sul modello del motore: `lr10-program/results/3x3-engine.txt` e `g4/risultati/grande.txt`); le 44 corse sul guscio 24-30 ore di un processore, circa 7 in più per le prove 2b e 5. Misurato il 25/12: 50-55 cicli al secondo da solo, circa 35-40 con 4 processi insieme, quindi 70-85 minuti a corsa.
- **NON verificato, lo dicono le prove:** quanto dura il confronto a ingressi a caso su un chip così grande.

## 1. I chip
Tutto parte da `prepare.sh` del banco, non cambiato, e dal codice al commit 73e28dc2 preso con `git archive`: un altro thread cambia `genera.py`, e così i risultati non dipendono da lui.

| Nome | Che cos'è |
| --- | --- |
| `orig` | il chip del banco, com'è |
| `zero` | `orig` con i 6 fili `z` a 0 |
| `fcount` | i 7 guasti riscritti da noi, con il contatore |
| `fault` | `fcount` senza contatore e con i 6 fili a 0: è quello che si converte |

**I 7 guasti: la scelta è un ingresso del chip** (`fault_sel`, 3 bit; `genera.py` rifiuta i nomi che cominciano con `fnx_`, anche dentro il chip, e `chips.sh` controlla che non ce ne siano), non un valore fisso. Un guscio solo per tutti i 7, e in più lo stesso guscio con guasto 0 fa da controllo. **`tb.sv` non cambia nemmeno di una riga:** le porte dei core arrivano al banco con `tiles_connect.svh`, un file che `prepare.sh` scrive per ogni chip; la riga in più, `.fault_sel(fnx_fault_pkg::sel[2:0])`, va lì. Il numero della risposta da colpire (`nth`) resta fisso a 20, il valore di serie.

## 2. Il guscio
`genera.py` con `--fnx`, `--rapporto`, `--verilog`, `--accetta-rapporto` e **con** il confronto a ingressi a caso. Prima dei file del chip si mette un file con `PRINTF_COND`, `STOP_COND` e `ASSERT_VERBOSE_COND` a 0, gli stessi valori che usa `build.sh`: senza, un `assert` del chip con ingressi a caso ferma il confronto. Si lancia con `genera_fast.py`: `genera.py` resta com'è, cambia solo come si rilegge lo stato del chip in Verilator (solo le righe cambiate, e ogni 50 cicli si ricontrolla con la funzione originale), perché la lettura originale costa più di 1 secondo per ciclo e per modello. Il rapporto del convertitore (che cosa ha buttato, e gli avvisi) si salva con `convert.py`, e in `RISULTATI.md` va solo il conteggio per tipo, perché ogni avviso contiene nomi interni del chip. Cicli del confronto: 1.000 per ognuna delle 5 corse, non gli 8.000 di serie, perché l'interprete è in Python; meno di 1.000 non basta, la L2 si apre solo 128 cicli dopo il reset. I due gusci sono `wrap` (da `zero`) e `wrapf` (da `fault`).

## 3. Come si confronta
1. `run.sh` del banco, non cambiato: esito, ciclo di fine, numero e tipo di errori.
2. **Tutti i messaggi UVM**, con il tempo e il testo, uguali riga per riga (tolti solo tempo di macchina e memoria).
3. **Impronta**, un modulo nostro agganciato con `bind` al chip e al guscio: tutte le porte, subito prima del fronte e a metà ciclo, stampata ogni 1.000 cicli e alla fine. Il banco non la vede. Serve perché due corse possono dare gli stessi messaggi con valori diversi.

Le due costruzioni usano gli stessi flag di `build.sh`; cambia solo la lista dei file del chip.

## 4. Le prove (una per ogni punto dell'incarico)
| # | Prova | Passa se |
| --- | --- | --- |
| 1a | `orig` e `zero` con il banco: 1, 2, 4, 8 agenti, 3 semi | messaggi e impronte uguali, 12 su 12; e `orig` uguale alle righe già salvate in `results/3x3-good.txt` |
| 1b | `orig` e `zero` con ingressi a caso su tutte le porte: 3 modi (tutto a caso; reset solo all'inizio; istruzioni a caso ai 6 core), 3 semi, 20.000 cicli, 40.000 nel terzo modo | impronte uguali, 9 su 9; nel terzo modo almeno 100 richieste alla memoria e 1 sul bus delle periferiche in ogni corsa (50 in 2b, che è lunga la metà). Negli altri due modi il chip lavora poco: provano gli ingressi strani, non il traffico |
| 1c | chi legge i 6 fili `z` | nessuno |
| 2 | i due gusci si generano con il confronto acceso | `genera.py` esce con 0; il resoconto dice 1.000 cicli per corsa e più di zero registri e memorie confrontati. Se dice `SOLO SULLE USCITE`, è un limite e si scrive. Un bit che in Verilator è X non si confronta: si scrive quanti bit si sono confrontati davvero |
| 2b | `orig` e `wrap`, e `fault` e `wrapf` con i guasti da 0 a 7, con gli ingressi a caso di 1b | impronte uguali: 9 su 9 a 10.000 cicli (20.000 nel terzo modo) per il chip buono, 8 su 8 (terzo modo, 50.000 cicli: con meno, i guasti che aspettano la ventunesima risposta non agiscono) per quello con i guasti; ogni guasto cambia almeno un'uscita rispetto al guasto 0 |
| 3 | `orig` e `wrap` con il banco: 1, 2, 4, 8 agenti, 3 semi | messaggi e impronte uguali, 12 su 12 |
| 4a | `fcount` contro `results/3x3-faults.txt`, 32 corse | esito, ciclo di fine, errori per tipo e volte che il guasto agisce uguali |
| 4b | `fault` contro `fcount`, 32 corse | messaggi e impronte uguali, tolta la riga del contatore |
| 4c | `wrapf` contro `fault`, 32 corse | messaggi e impronte uguali; ogni guasto visto dove dice la tabella del banco |
| 5 | guasti messi nel guscio, 8 agenti, bit cambiati in un ciclo in cui quel canale lavora (`valid` e `ready` a 1) | il **banco** dà errori, non solo l'impronta: uscite in ritardo di un ciclo; un bit sbagliato in un solo ciclo su un indirizzo di memoria, su un dato e sulla porta di un core |
| 6 | tempo per ciclo di `orig` e `wrap`, corse alternate, macchina libera, 1 e 8 agenti, 3 volte, fermate a 2.000 e a 12.000 cicli: conta la differenza, così l'avvio del programma non entra | si scrive come costo del guscio |
| 7 | gstack e revisore esterno su codice e risultati | zero critici e zero alti |

Nelle prove 2b, 3, 4c e 5 il file dei risultati dice quanti cicli ha fatto il motore sui due lati (0 = chip in Verilator) e quale guscio era, con la sua impronta: deve essere quello della prova 2.

Le 32 corse sono 8 (guasto 0 e i 7) per 1, 2, 4 e 8 agenti. Lo script che controlla i risultati si prova con file sbagliati apposta.

**Se una prova non passa:** si cerca il primo ciclo diverso. Se la causa è in `genera.py`, non si tocca: si scrive caso, causa e correzione, e si manda al coordinatore.

## 5. File
`lab/rtl-fpga/uvm-bench-wrapper/`: script e risultati. `docs/rtl-fpga/uvm-bench-wrapper/`: questo piano, `RISULTATI.md`, `gstack/`. Il chip non ha licenza: lui, i gusci (che ne copiano i nomi), i `.fnx` e i log interi restano fuori dal repository. Nei risultati vanno solo righe di esito, impronte e conteggi. Gli script contengono i nomi dei pochi moduli che cambiano (6 fili, 7 guasti), non il loro testo.

## 6. Rischi
- **Confronto a ingressi a caso troppo lento** (l'interprete è in Python, 188.842 operazioni a ciclo, e legge tutte le memorie a ogni ciclo): non si scende sotto 1.000 cicli; la prova 2b aggiunge corse più lunghe, solo sulle uscite.
- **Corse sul guscio lente:** una corsa non si può dividere. `LIMIT` di `run.sh` va da 3.600 a 14.400 secondi; massimo 4 insieme; ogni corsa scrive subito la sua riga e una lista interrotta riparte da dove era.
- **Impronta fuori tempo:** le uscite che dipendono da ingressi dello stesso ciclo cambiano dopo l'ingresso. Si legge al fronte, prima che i registri cambino, e a metà ciclo, quando tutto è fermo.

## 7. Revisione del piano
| Giro | Chi | Esito | Correzioni |
| --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/01-plan-eng-review.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO | ALTO: il nome `fnx_fault_sel` era rifiutato da `genera.py`. Corretti tutti |
| 1 | revisore esterno (`gstack/02-revisore-esterno-piano.md`) | PULITO: 0 / 0 / 3 / 2 | corretti tutti |
| 2 | revisore nuovo che ha seguito `plan-eng-review` (`gstack/03-piano-giro2.md`) | **PULITO**: 0 / 0 / 1 / 3 | corretti tutti e quattro |

Dopo la revisione degli script (`gstack/04` … `07`) sono cambiati: macchine GitHub per 4c, `genera_fast.py`, i cicli della prova 6, che cosa si chiede in 2b.

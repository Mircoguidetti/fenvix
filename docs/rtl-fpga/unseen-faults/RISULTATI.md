# Prove più severe per lr10: risultati (25/12/2026)

**Le prove nuove vedono il 97,2 % dei guasti che contano (176 su 181); il traguardo era il 90 %.** Sono 200 guasti mai guardati prima; le prove di prima, sugli stessi, ne vedevano il 79,0 % (143). **lr10 intero passa: 40.000 stati a caso, 0 differenze.** Dei 33 guasti che nessuna prova vedeva, 15 non cambiano niente nel chip e 18 sì; le prove nuove ora ne vedono 17 su 18, ma tutti e 18 erano fra i guasti usati per scegliere gli stati: conta solo l'esame. Costo: 0 €. **È il modello in C++ del motore, non una FPGA.**

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione di chip più veloci di Verilator, a startup di chip. Qui nessun numero di mercato: queste prove servono a non vendere un risultato sbagliato.

Parole: **guasto** = un'istruzione del programma compilato cambiata apposta; **stato** = tutti i registri, le memorie e gli ingressi del chip in un momento; **3x3** = lo stesso chip con 6 core; **risolutore** = programma che cerca fra tutti gli stati possibili uno in cui due formule danno risultati diversi, o dimostra che non c'è.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, 25/12, questo container e macchine gratuite di GitHub):**
- quali dei 112 guasti vecchi e dei 200 nuovi cambiano qualcosa, con due risolutori che non hanno codice in comune (§1). Il secondo ha risposto su tutti; il primo no su 27, tutti visti nel motore (§5);
- quanti ne vedono le prove nuove, contati da due programmi scritti separatamente (§2);
- a quali stati il chip arriva davvero, con corse vere dal reset (§3);
- lr10 compilato, senza guasti, contro il chip di partenza (§4);
- che ogni prova si ferma con un errore messo apposta (§5);
- la riga corretta di `compile.sh` (§6).

**NON verificato:**
- **niente FPGA vera**: né clock, né trasporto, né velocità;
- **i guasti sono di sei tipi** (AND↔OR, XOR→OR, ADD↔SUB, SEQ→SLTU, lati di MUX scambiati, altra tabella di LUT). La percentuale vale per questi, sul 3x3. Un compilatore può sbagliare in altri modi;
- **la percentuale su lr10 non è misurata allo stesso modo**: lì 20 guasti in tutto, solo per sapere che la prova sa fallire;
- **un ciclo per volta**: ogni stato si prova per un ciclo. Quello che serve più cicli lo provano i programmi veri di `../lr10-all-cores/`;
- **un errore uguale nel chip convertito e nel confronto non si vede qui**: il confronto è con il chip in FNX-IR, non con il Verilog. Quello lo fa `../lr10-all-cores/`, con Verilator;
- **due guasti dell'esame, 11-1 e 12-0, sono "non cambia niente" solo dopo altri tentativi**: il primo risolutore non li ha finiti nei 2 minuti dati a tutti; con più tempo sì: 11-1 in 2 minuti e 19 secondi, 12-0 in 30 minuti, al terzo tentativo. Contandoli come persi si avrebbe 176 su 183, il 96,2 %: sempre sopra il 90 %;
- **"cambia qualcosa" è un limite alto**: il risolutore parte da qualunque stato, anche da stati che il chip non avrà mai. Che il chip ci arrivi è stato guardato solo per i 18 vecchi e per i 5 dell'esame non visti (§3).

## 1. I guasti che nessuna prova vedeva
| Guasti vecchi (semi 1, 2, 3) | Quanti |
| --- | --- |
| Già visti dalle prove di prima (tre serie a caso, due programmi, quattro serie a caso in più) | 79 |
| Mai visti, **non cambiano niente**: lo dicono tutti e due i risolutori, da qualunque stato | 15 |
| Mai visti, **cambiano qualcosa**: c'è uno stato in cui il chip guasto finisce diverso, mostrato nel motore | 18 |
| Senza risposta | 0 |

- Quindi le prove di prima ne vedevano 79 su 97, l'**81,4 %**, non il 71 % scritto prima: 15 guasti non si potevano vedere.
- Il controllo del coordinatore ne aspettava 14 e 19: il guasto 0 del seme 2 era senza risposta, e ora è dimostrato che non cambia niente.
- Nessuno dei 79 già visti risulta "non cambia niente".
- **Perché i 18 sfuggivano** (2.000 stati tutti a caso con le memorie piene, seme 1, `unseen-uniform-states.txt`): in 15 l'istruzione dà spesso un valore diverso, ma la differenza si perde quasi sempre prima di arrivare a un registro. In 1 (3-36) lo dà di rado, meno di una volta su 100. In 2 (3-18 e 3-24) mai. In questi 2.000 stati se ne vedono solo 2 (1-8 e 3-36), una volta ciascuno.

## 2. L'esame: 200 guasti nuovi
Semi 11, 12, 13 e 14, scritti nel piano. Il modo di fare gli stati e il loro numero (20.000) erano già salvati nel commit `92a8c014` quando sono stati guardati, una volta sola.

| | Guasti |
| --- | --- |
| Provati | 200 |
| Non cambiano niente (due risolutori) | 19 |
| **Contano** | **181** |
| **Visti dalle prove nuove, solo stati a caso** | **176 (97,2 %)** |
| Cambiano qualcosa e non visti | 5 |
| Non visti e senza risposta | 0 |
| Per confronto: visti da tutte le prove di prima, le stesse di §1 | 143 (79,0 %) |
| di cui da tre serie a caso e due programmi | 140 (77,3 %) |

- Con i due programmi veri di `../lr10-all-cores/` insieme agli stati nuovi: 178 su 181 (98,3 %). Per lr10 conta di più il numero dei soli stati.
- Sui guasti di allenamento, guardati mentre si sceglievano gli stati, il numero è quasi uguale: 175 su 181. Quindi gli stati non sono stati aggiustati solo per loro. Sui vecchi: 96 su 97, ma tutti i vecchi, compresi i 18 mai visti, erano nell'elenco su cui si sono confrontati i modi di fare gli stati, quindi questo numero **non vale come esame**.
- **Che cosa è cambiato.** Prima: 420 stati per tutti i guasti e altri 2.000 solo per quelli non visti; registri a caso, memorie che partono da zero. Ora: 20.000 stati con le memorie piene; e in ogni stato si sceglie qualche istruzione del chip e si sistemano gli altri valori in modo che il suo risultato arrivi fino a un registro. La regola guarda solo com'è fatto il chip.
- **Che cosa sfugge ancora:** i 5 riguardano la decodifica delle istruzioni, la coda di prelievo (4) e la moltiplicazione con la virgola (1). Servono molti valori giusti insieme. 4 su 5 li vedono le corse vere con istruzioni a caso (§3).

## 3. Il chip ci arriva davvero?
Per i 18 guasti vecchi mai visti che cambiano qualcosa: una corsa vera dal reset, con lo stato intero confrontato a ogni ciclo.

**Sì, per tutti e 18** (`results/reach.txt`, con il ciclo di ognuno).

| Programma | Che cosa fa | Guasti visti |
| --- | --- | --- |
| `directed:1` | ROM di avvio, moltiplicazioni e divisioni, conversioni con la virgola, letture piccole | 1-1, 1-8, 2-8, 2-20, 2-30, 2-33, 3-5, 3-12, 3-36 |
| `directed:2` | memoria virtuale e regole di protezione, con pagine grandi e piccole | 2-12, 2-17, 2-18, 2-20, 2-23, 3-3, 3-14, 3-18, 3-24 |
| `wild:21`, `wild:22` | istruzioni a caso | 3-20 (solo `wild:21`), 2-20 |

- Ogni corsa dura 60.000 cicli, senza guasti è uguale all'interprete a ogni ciclo.
- I due `directed` sono stati scritti guardando questi 18 guasti: dicono che il chip ci arriva, **non** quanto sono buone le prove. Quello lo dice solo l'esame.
- Quindi sono guasti che un programma vero può incontrare: le prove di prima lasciavano scoperti casi possibili.
- Dei 5 dell'esame non visti, 4 si vedono in 10.000 cicli di istruzioni a caso (`exam-not-seen-reach.txt`); per 12-30 (moltiplicazione con la virgola) il chip che ci arriva è **non stabilito**. Quindi stati a caso e corse di istruzioni a caso si completano: conviene usare tutti e due.

## 4. lr10
Due corse, ognuna su quattro macchine gratuite di GitHub: ogni macchina compila lr10 da sola e prova un quarto degli stati.
- **Corsa 1** (51739546508, `results/lr10-seed-1.txt`): `hard_states` prima delle correzioni delle revisioni. Non guardava ancora i valori di partenza dei registri e un'uscita scritta due volte.
- **Corsa 2** (51752779608, `results/lr10-seed-2.txt`): `hard_states` di adesso, con altri stati.
- Dopo le due corse, sul ramo comune il modello del motore è cambiato (memorie con un contenuto iniziale). Con quello nuovo sono state rifatte le prove di `hard_states` che devono fallire e l'esame sul 3x3: stesso risultato, riga per riga. **lr10 non è stato rifatto con quello nuovo.**

| | |
| --- | --- |
| Impronte del programma compilato | uguali a quelle salvate in `lr10-program`, su tutte e 8 le macchine |
| Stati a caso, senza guasti | 20.000 + 20.000 |
| Parole confrontate per ogni stato | 2.926.704 (registri, uscite, memorie) |
| **Differenze** | **0 e 0** |
| 20 istruzioni di lr10 cambiate apposta (seme 31) | tutte cambiano qualcosa, **viste 20 su 20** in tutte e due le corse (nella prima, due macchine su quattro da sole ne vedono 19) |
| Interprete in C++ contro quello Python del progetto, su lr10 | uguali, 4 stati |

Il confronto è con il chip **dato** al compilatore, quindi copre anche le sue riscritture. Non si confrontano 12.632 registri e 2 memorie che il compilatore ha tolto perché non arrivano a nessuna uscita: nel programma non ci sono più (`prog.tolti.txt`).

**Il comando unico, pronto per lr10 nella forma finale:** `hard_states.sh`, tre file da cambiare e basta: il programma, il chip dato al compilatore e l'elenco di ciò che il compilatore ha tolto. Se ne manca uno si ferma, non dice "uguale". Se il compilatore legge qualche memoria un ciclo prima (sul 3x3 lo fa, su lr10 di oggi no) si ferma anche lì: allora si dà il chip riscritto dal compilatore, e le sue riscritture non sono coperte. Si ferma anche con una memoria che ha un contenuto iniziale (formato nuovo del 25/12): lr10 non ne ha (`README.md` in `lab/rtl-fpga/unseen-faults/`).

## 5. Le prove sanno fallire
| Errore messo apposta | Chi se ne accorge |
| --- | --- |
| un'operazione sbagliata nell'interprete in C++ (due casi) | il motore e l'interprete Python del progetto |
| un'istruzione cambiata; un valore di partenza cambiato in un registro o in una copia; un'uscita al posto di un'altra | `hard_states` dice DIVERSO o si ferma |
| un programma tagliato, un pezzo mancante, doppio, di un altro programma o senza un guasto | "non confrontato", mai "uguale" |
| due errori nel calcolo veloce dei guasti | il motore |
| OR letto come AND nei due risolutori | guasti già visti che risultano "non cambia niente": ci si ferma |
| lati di MUX scambiati nei due risolutori | lo stato trovato non fa differenza nel motore |

"Cambia qualcosa" è stato mostrato nel motore per tutti i guasti in cui il primo risolutore ha dato uno stato: 158 su 158 nell'esame, 93 su 93 nei vecchi. Il programma buono è uguale all'interprete, quello guasto no. Per altri 27 il primo risolutore non ha finito: 23 dell'esame, con 2 minuti l'uno, e 4 dei vecchi, riprovati con 50 minuti (2-5, 3-11, 3-41) e 32 minuti (3-43). Per questi "cambia qualcosa" lo dice il secondo, e gli stati a caso li vedono già nello stesso motore.

## 6. `compile.sh`
In due cartelle nuove e vuote: la riga di prima si ferma perché manca `isa.csv`; con quella nuova il 3x3 esce con le tre impronte salvate.

## 7. Le prove chieste (`../lavori-lanciabili/CONTROLLO-25-12-lr10-97-core.md` §1)
| Prova | Esito | Dove si legge (`lab/rtl-fpga/unseen-faults/results/`) |
| --- | --- | --- |
| 1. una risposta per i 112 guasti, da due strade | **fatta** (su 4, già visti dalle prove, il primo risolutore non finisce) | `old-effect-1.txt`, `old-effect-2.txt` |
| 2. "cambia qualcosa" mostrato nel motore | **fatta** | `old-shown.txt`, `exam-shown.txt` |
| 3. il chip ci può arrivare? | **fatta: sì per tutti e 18** | `reach.txt` |
| 4. prove migliori, almeno 90 % su guasti nuovi | **fatta: 97,2 %** | `exam-*.txt` |
| 5. lr10 senza guasti, un comando solo | **fatta: 0 differenze** | `lr10-seed-1.txt`, `lr10-seed-2.txt` |
| 6. la riga di `compile.sh` | **fatta** | `test-compile-sh.txt` |
| 7. gstack e revisore esterno puliti | **fatta**: ultimo giro 0 critici, 0 alti (§8) | `gstack/` in questa cartella |

## 8. Revisioni
Critici, alti, medi e bassi provati, in quest'ordine.

| Giro | gstack | Revisore esterno, ogni volta nuovo |
| --- | --- | --- |
| 1, piano | `plan-eng-review`: 0, 0, 1, 4, pulito | 0, 0, 3, 2, pulito |
| 2, codice | `review` completa: 0, 2, 2, 3, **non pulito** | 0, 0, 7, 3, pulito |
| 3, rilettura delle correzioni | non fatto: solo il revisore | 0, 0, 1, 4, pulito |
| 4, risultati | `review` completa: 0, 0, 3, 6, pulito | 0, 0, 3, 5, pulito |
| 5, correzioni e corsa 2 di lr10 | `review` completa: 0, 0, 1, 3, pulito | 0, 0, 1, 3, pulito |
| 6, ultime correzioni di testo | non fatto: solo il revisore | 0, 0, 0, 2, pulito |

Ogni rilievo è stato corretto. I giri 5 e 6 hanno trovato solo dettagli di testo, quindi per i 2 bassi del giro 6 si è cambiato metodo: li controlla un programma (`check_text.py`), non un altro giro.

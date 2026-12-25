# Prove più severe per lr10: piano corto (25/12/2026)

**Che cosa si fa:** di ogni guasto messo apposta si dice se cambia davvero qualcosa nel chip; poi si migliorano le prove da stati a caso finché ne vedono quasi tutti; poi le stesse prove si passano a lr10 intero, senza guasti. Costo 0 €. È un modello in C++ del motore, non una FPGA.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione di chip più veloci di Verilator, a startup di chip. Qui nessun numero di mercato.

Da dove viene: `../lavori-lanciabili/CONTROLLO-25-12-lr10-97-core.md` §1 (**C**), che fissa obiettivo, file permessi, trappole e le 7 prove di chiusura. Questo piano dice solo **come**.

Parole: **guasto** = un'istruzione del programma compilato cambiata apposta; **stato** = tutti i registri, le memorie e gli ingressi del chip in un momento; **3x3** = lo stesso chip con 6 core; **interprete** = il programma Python del progetto che dice che cosa deve fare il chip; **risolutore** = programma che cerca, fra tutti gli stati possibili, uno in cui due formule danno risultati diversi, o dimostra che non c'è.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo i file:** il confronto di oggi guarda ogni registro, uscita e memoria dopo ogni ciclo. Se i registri si rimettono a caso a ogni ciclo, ogni ciclo è una prova a sé: un guasto sfugge solo se in nessuno degli stati provati cambia il risultato di quel ciclo. Quindi contano due cose: **quanti** stati si provano e **come** sono fatti.
- **Verificato nei log:** l'interprete Python e il modello lanciato da Python sono il freno: su lr10 300 stati chiedono 921 s e 990 s (`lr10-states-long.txt`).
- **NON verificato, lo dicono le prove:** quanti stati al secondo fa il programma nuovo, quanti guasti nuovi si vedono, se il chip arriva agli stati dei guasti mai visti.

## 1. I guasti
| Gruppo | Semi | Quanti | A che cosa serve |
| --- | --- | --- | --- |
| vecchi | 1, 2, 3 (quelli di `lr10-all-cores`) | 12 + 50 + 50 | prove 1, 2 e 3 di C |
| di allenamento | 21, 22, 23, 24 | 50 l'uno | guardare perché sfuggono e scegliere gli stati |
| **di esame** | **11, 12, 13, 14** | **50 l'uno, 200** | **il traguardo del 90 %** |

- Stesse regole di `lr10-program/faults.py` (AND↔OR, XOR→OR, ADD↔SUB, SEQ→SLTU, lati di MUX scambiati, altra tabella di LUT). Dal sorteggio nuovo si tolgono prima le copie: AND, OR e MUX con i due ingressi uguali. Un guasto presente in due gruppi si toglie dall'allenamento, così l'esame resta di 200.
- **I guasti di esame si guardano una volta sola**, quando gli stati e il loro numero sono decisi e salvati in un commit. Se dopo si cambia qualcosa nelle prove, servono altri guasti di esame con semi nuovi (15, 16, 17, 18), e si scrivono tutti e due i risultati.
- **Conto:** visti diviso (visti + cambiano qualcosa ma mai visti + senza risposta). **Traguardo: almeno 90 %**, contando tutte le prove (i due programmi e gli stati). Lo contano due programmi scritti separatamente. Si scrive a parte il numero dei soli stati, che è quello che vale di più per lr10, e quanti dei guasti di esame vedevano le prove vecchie.
- Un guasto visto non può mai risultare "non cambia niente": se succede ci si ferma.
- Si guarda anche perché sfuggono i 19 vecchi: l'istruzione non dà mai un valore diverso, oppure lo dà e si perde per strada. Il traguardo resta sui guasti nuovi.

## 2. Due strade per dire "non cambia niente"
1. **`fault_effect.py`**: la prova veloce copiata qui, con z3. In più contano come differenza i due casi in cui il motore si ferma: un indirizzo fuori dalla memoria, e la lettura di una parola con una scrittura ancora in viaggio.
2. **`fault_effect_2.py`**: scritta da capo, senza guardare la prima, da `isa.csv` e `motore.cpp`. Lavora sui singoli bit e usa un risolutore di un'altra famiglia (CaDiCaL).

"Non cambia niente" solo se lo dicono tutte e due, e sempre **con le memorie piene di qualunque valore**: qualche guasto (il 16 del seme 2) si vede solo così. "Cambia" solo se lo stato trovato, dato al motore vero, fa differenza. Se non la fa, è sbagliata la formula: ci si ferma e si corregge. Per ogni strada: guasti facili messi apposta di cui si sa la risposta, e una formula sbagliata apposta che la prova deve scoprire.

## 3. Lo stato trovato nel motore vero
`witness_states.py` scrive lo stato del risolutore nel formato di `states.py`, con la risposta dell'interprete Python; lo legge `run_states` di `lr10-all-cores`, **senza cambiarlo**. Programma buono: uguale. Programma guasto: diverso. Si cerca prima uno stato con le memorie a zero, che `run_states` sa caricare; se non c'è, uno con le memorie piene, che si carica con `hard_states --load`.

## 4. Il chip ci arriva?
Per i guasti vecchi mai visti che cambiano qualcosa (19). Al massimo un giorno.
- **Sì:** una corsa dal reset, o uno stato preso da una corsa vera, in cui il guasto si vede.
- **No:** una dimostrazione: una proprietà vera al reset, che resta vera a ogni ciclo, e con cui il risolutore non trova più stati.
- Altrimenti **non stabilito**.

## 5. Stati migliori
`hard_states.cpp`: un programma solo che fa gli stati, calcola la risposta giusta con un secondo interprete in C++ (`chip.h`) e la confronta con il motore, sullo stesso stato, anche con i guasti. Il motore è quello di `run_model.cpp`, incluso com'è. `chip.h` si controlla contro l'interprete Python del progetto (`check_interpreter.py`), sul 3x3 e su lr10, e deve fallire con un'operazione sbagliata apposta.

Modi di fare gli stati, dal più semplice; si tengono solo quelli che servono, misurati sui guasti di allenamento:
1. molti più stati, con le memorie piene invece che a zero;
2. valori sbilanciati: quasi tutti zeri, quasi tutti uni, pochi valori ripetuti, così due registri sono spesso uguali;
3. valori presi dal chip: se il chip confronta un registro con una costante o con un altro registro, a volte si mette proprio quel valore;
4. stati di una corsa vera, con alcuni registri cambiati a caso.

Le regole si scrivono in generale, guardando il chip e mai il nome di un guasto.

## 6. lr10
Si confronta con il chip **dato** al compilatore (`10x10/chip.fnx`, con l'elenco dei registri tolti), non con quello che il compilatore riscrive: così si provano anche le sue riscritture. Sul 3x3 il chip dato ha 132 registri in meno, quindi lì si usa quello riscritto, e la riscrittura la provano solo i programmi.

Lo stesso comando su lr10 compilato (impronte uguali a quelle salvate), senza guasti: **0 differenze**. Quanti stati: almeno quanti ne servono sul 3x3 per il risultato dell'esame, se stanno in 5 ore per macchina; se sono di meno si scrive accanto la percentuale dei guasti di esame vista con quel numero. Una differenza vera si riduce al caso più piccolo e si scrive subito a Mirco. Prova contraria: 20 istruzioni di lr10 cambiate apposta, scelte con il seme 31: si scrive quante se ne vedono, e con zero la prova non vale. Resta un comando solo per lr10 nella forma finale (L1).

## 7. `compile.sh` (prova 6 di C)
Si aggiunge `docs/rtl-fpga/contratti` alla riga che prende i file da git. Prova in due cartelle nuove e vuote: con la riga di prima si ferma, con quella nuova le impronte del 3x3 sono le stesse.

## 8. Dove gira
In questo container, un lavoro pesante alla volta. GitHub Actions (`unseen-faults.yml`, al massimo 4 macchine standard) solo se fa finire prima la parte lr10. Nel repository: script, log, elenchi e impronte; mai programmi compilati.

## 9. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| `chip.h` e il motore sbagliano allo stesso modo | `chip.h` legge il chip, non il programma compilato, ed è controllato contro Python |
| Gli stati finiscono per vedere solo i guasti di allenamento | esame a parte, guardato una volta |
| Sotto il 90 % | si scrive quanto manca e che cosa servirebbe |
| Il risolutore non finisce | più tempo, poi l'altra strada; se resta senza risposta conta come "cambia qualcosa" |

## 10. Revisioni del piano
| Giro | gstack `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 critici, 0 alti, 1 medio, 4 bassi: **PULITO** (`gstack/01-plan-eng-review.md`) | 0, 0, 3, 2: **PULITO** (`gstack/02-revisore-esterno.md`) | corretti tutti, qui sopra |

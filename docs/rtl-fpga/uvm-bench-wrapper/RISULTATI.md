# Banco UVM di riferimento sul nostro guscio: risultati (25/12/2026)

**Esito: sì.** Lo stesso banco UVM, senza cambiarlo, dà sul nostro guscio lo stesso esito che dà sul chip a 6 core in Verilator: 12 corse su 12 sul chip buono e 32 su 32 sul chip con i guasti (28 con un guasto, 4 di controllo senza), uguali in ogni messaggio e su tutte le porte a ogni ciclo. Delle 28 corse con un guasto il banco ne vede 22, le stesse sul chip e sul guscio; con 4 e con 8 agenti vede tutti e 7 i guasti. Vede anche i quattro guasti messi nel guscio. **Non è una misura di velocità:** qui il motore è simulato, e il guscio costa circa 60 volte il chip in Verilator (prova 6).

Parole: **guscio** = il modulo generato da `genera.py` che al posto del chip chiama il motore; **impronta** = un numero calcolato da tutte le porte a ogni ciclo: due corse con la stessa impronta hanno avuto gli stessi valori su tutte le porte; **guasto 0** = nessun guasto, è la corsa di controllo.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare tutto:** la tabella qui sotto. I file sono in `lab/rtl-fpga/uvm-bench-wrapper/results/`; `check_results.py` li rilegge uno per uno, e `check_results_test.py` lo prova con 63 file sbagliati apposta: li trova tutti. `collect_faults_test.py` prova chi riunisce le corse fatte su macchine diverse, con 358 casi: li riconosce tutti.
- **NON verificato:**
  - **la velocità del motore.** Qui il motore è un programma in C++ che imita quello vero, dentro lo stesso computer. I tempi della prova 6 dicono quanto costa il guscio così, e non vanno mai citati come velocità del prodotto;
  - lr10 (97 core) e il 5×5 sul guscio: solo il chip a 6 core;
  - lo stato interno del chip bit per bit. Il confronto a ingressi a caso di `genera.py` legge tutti i registri (13.607, e 13.608 nel guscio con i guasti) e le 775 memorie, ma salta i bit che in Verilator sono X, cioè mai scritti: ne ha confrontati davvero fra l'1% e il 4%. Le prove 2b, 3 e 4c confrontano le uscite, tutte e a ogni ciclo;
  - 8.000 cicli nel confronto di `genera.py`, il valore di serie: qui 1.000 per corsa, perché quello legge lo stato in Python;
  - il traffico, in molte corse a ingressi a caso. In 3 delle 5 corse della prova 2 il reset a caso non lascia partire il chip, e in 6 delle 9 corse di 1b e di 2b sul guscio buono il chip fa pochissime richieste alla memoria. Quelle corse provano gli ingressi strani. Il traffico vero lo provano 3, 4c e le corse con istruzioni a caso;
  - gli `assert` del chip. Il banco di riferimento li spegne già (`ASSERT_VERBOSE_COND`, `STOP_COND` a 0), quindi mancano dai due lati allo stesso modo: il convertitore non ha dovuto buttare niente (0 operazioni);
  - i 313 avvisi del convertitore, tutti di tipo H6 (un indice che può uscire dalla memoria). Accettati con `--accetta-rapporto`: nessuna prova li ha visti contare, ma non è una dimostrazione.

## Le prove
| # | Che cosa si prova | Esito |
| --- | --- | --- |
| 1a | chip originale e copia con i 6 fili `z` a 0, con il banco: 1, 2, 4, 8 agenti, 3 semi | uguali 12 su 12, e il chip dà le righe già salvate dal banco |
| 1b | gli stessi due con ingressi a caso, fino a 40.000 cicli | uguali 9 su 9 |
| 1c | chi legge i 6 fili `z` | nessuno: 102 uscite collegate, 0 lette |
| 2 | i due gusci fatti da `genera.py`, con il suo confronto a ingressi a caso acceso | passato: 5 corse da 1.000 cicli per ognuno, registri e memorie a ogni ciclo |
| 2b | chip e guscio con ingressi a caso, più a lungo | guscio buono uguale 9 su 9; guscio con i guasti uguale 8 su 8 (guasto 0 e i 7, 50.000 cicli), e ognuno dei 7 guasti cambia almeno un'uscita |
| 3 | **il banco sul chip e sul guscio buono:** 1, 2, 4, 8 agenti, 3 semi, circa 171.000 cicli a corsa | uguali 12 su 12, tutte passate, con le stesse righe già salvate dal banco |
| 4a | i 7 guasti riscritti da noi contro quelli del banco | stesse righe 32 su 32, comprese le volte che il guasto agisce |
| 4b | la copia dei guasti senza contatore e con i 6 fili a 0 (quella da cui si fa il guscio) contro quella con il contatore | uguali 32 su 32 |
| 4c | **i 7 guasti sul guscio:** guasto 0 e gli altri 7, con 1, 2, 4, 8 agenti | uguali 32 su 32. Delle 28 corse con un guasto il banco ne vede 22, le stesse sul chip e sul guscio. Le altre 6 vogliono più agenti: con 1 agente i guasti 2, 3, 4, 6 e 7, con 2 agenti il 6. Con 4 e 8 agenti li vede tutti e 7 |
| 5 | quattro guasti messi nel guscio, non nel chip | il banco li vede tutti e quattro: uscite in ritardo di un ciclo (si ferma dopo 50 errori); un bit sbagliato in un solo ciclo su un indirizzo di memoria (1 errore), su un dato (2), sulla porta di un core (1) |
| 6 | tempo per ciclo, macchina libera | tempo di processore per ciclo: chip in Verilator circa 0,23 millesimi di secondo, guscio con il motore simulato circa 14,5, cioè circa 60 volte tanto (da 57 a 75 nei singoli giri), uguale con 1 e 8 agenti. È il costo della simulazione del motore in C++, non la velocità del motore |
| 7 | gstack e revisore esterno | vedi "Revisioni" in fondo |

"Uguali" vuol dire: stessi messaggi UVM, con tempo e testo, e stessa impronta di tutte le porte ogni 1.000 cicli e alla fine. Nelle corse a ingressi a caso (1b, 2b) il banco UVM non c'è, e si confronta l'impronta. In ogni corsa sul guscio il motore ha fatto tutti i cicli della corsa: lo dice lui alla chiusura.

## Da sapere
- **Prove 1a e 1b: i due programmi sono lo stesso file, byte per byte.** Verilator toglie i 6 fili `z`, perché nessuno li legge (1c), e dal chip originale e dalla copia esce lo stesso programma. È una prova più forte di "12 su 12", ma vuol dire che quelle corse non potevano venire diverse.
- **Con 2, 4 e 8 agenti il chip fa le stesse cose** a parità di seme: gli agenti dei core guardano soltanto. Cambia che cosa si controlla, non il traffico.
- **I 7 guasti sono riscritti da noi:** la scelta è un ingresso del chip, perché il convertitore rifiuta la forma del banco. La copia con il contatore dà le stesse 32 righe già salvate dal banco; la copia da convertire, senza contatore e con i 6 fili a 0, si comporta allo stesso modo. Non avendo il contatore, in `4c-lines.txt` scrive sempre `applied 0 times`: quante volte il guasto agisce si legge in `4a-reference.txt`.
- **`genera.py` non è cambiato.** `genera_fast.py` lo lancia e cambia solo come si rilegge lo stato del chip in Verilator, ricontrollando ogni 50 cicli con la funzione originale. Senza, il confronto sarebbe durato ore.
- **Memoria:** due gusci di questo chip non si generano insieme nel container, che ha un tetto di 14,3 GB: al primo tentativo il sistema ne ha fermato uno. Uno alla volta ci sta.
- **Guscio buono:** lo script `wrapper.sh` è stato cambiato mentre girava e la sua ultima riga si è persa. `genera.py` era arrivato in fondo: stampa il resoconto solo a lavoro finito, e quello stampato è uguale a quello nel file.
- **`genera.py`: nessun errore trovato nei due gusci.** Due cose scomode, da passare a chi lo cambia: rilegge lo stato del chip in Verilator in modo lento, più di 1 secondo a ciclo su questo chip (la lettura veloce è in `genera_fast.py`), e non accetta le definizioni `-D`, quindi i valori come `STOP_COND` si danno con un file in più (`chips.sh`, `conditions.v`).
- **Dove hanno girato le corse:** 30 delle 32 di 4c su macchine GitHub gratuite, le altre 2 (2 agenti, guasti 5 e 7) nel container, perché quella macchina l'ho fermata prima della fine per darla a un altro lavoro; fino a lì erano uguali. Il guscio era lo stesso, byte per byte nel programma del motore. Le 8 corse a caso con i guasti sono partite in tre gruppi e sono in un file solo.

## Revisioni
| Che cosa | Giro | gstack | Revisore esterno |
| --- | --- | --- | --- |
| Piano | 1 | NON PULITO 0/1/3/2 | PULITO 0/0/3/2 |
| Piano | 2 | PULITO 0/0/1/3 | (lo stesso revisore nuovo ha seguito la skill) |
| Script | 1 | NON PULITO 0/1/2/2 | NON PULITO 0/1/3/3 |
| Script | 2 | PULITO 0/0/2/4 | PULITO 0/0/2/4 |
| Script | 3 | PULITO 0/0/3/4 | PULITO 0/0/2/5 |
| Risultati e ultime correzioni | 4 | PULITO 0/0/3/4 | PULITO 0/0/0/3 |
| Rilettura delle correzioni | 5 | PULITO 0/0/0/2 | (lo stesso revisore nuovo ha seguito la skill) |
| Ultime correzioni piccole | 6 | PULITO 0/0/0/1 | (un altro revisore nuovo, con la skill) |
| Il programma che riunisce le corse | 7 | PULITO 0/0/1/1 | (un altro revisore nuovo, con la skill) |

Numeri: critici / alti / medi / bassi. Tutti i rilievi sono corretti. I rapporti sono in `gstack/`. gstack è clonato e non installato, e Codex non c'è: il secondo parere è sempre un'altra istanza di Claude, con solo i file e la domanda.

## Rifare tutto
`chips.sh` fa le quattro copie, `wrapper.sh` i gusci, `build.sh` le costruzioni, `runs.sh` e `random_runs.sh` le corse, `compare.py` e `reference.py` i confronti, `defects.sh` la prova 5, `timing.py` la 6. Le 32 corse di 4c sono in `.github/workflows/uvm-bench-wrapper.yml`. Il chip non ha licenza: lui, i gusci e i log interi non sono nel repository.

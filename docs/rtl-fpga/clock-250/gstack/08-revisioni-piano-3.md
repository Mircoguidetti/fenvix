# Revisioni del codice e dei risultati del piano 3 (28/12/2026)

gstack `review` completa e, in ogni giro, un revisore esterno nuovo: un'altra istanza di Claude che riceve solo i file e la domanda. Codex non è installato. Le scelte sono "decise da Claude, da rivedere".

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack, core, corsia, passo, prove | 0 | 0 | 3 minori | | pulito |
| 1 | esterno, lo stesso | 0 | 0 | 2 | 1 | pulito |
| 2 | esterno, ricerca nuova dei tempi di arrivo (`--more-aims`), prove e risultati di spazio e percorsi | 0 | 0 | 0 | 2 | pulito |
| 3 | gstack, tutto il codice dopo il giro 1 | 0 | 0 | 2 minori | | pulito |
| 4 | esterno, il foglio dei risultati | 0 | 1 | 5 | 5 | non pulito |
| 5 | esterno, il foglio corretto | 0 | 0 | 2 | 5 | pulito |

- **Giro 1, i difetti: nessuno nel circuito, tutti nelle prove e nei testi.** Il circuito apposta lento di `stima_yosys.py --prova-lenti` non era più abbastanza lento; `mailbox_net.py` e `core_alone.py` cercavano righe o parole di prima; una frase del piano sui bit alti lasciati a metà valeva solo con un reset in mezzo. Corretti.
- **Che cosa ha fatto il revisore esterno del giro 1 per conto suo:** ha dimostrato con un risolutore (induzione) che il passo nuovo dei lotti è uguale a quello di prima, e che 12 guasti su 13 rompono la dimostrazione; con banchi suoi, 120.000 istruzioni del core a 5, 6, 7 e 14 stadi e la corsia: 0 differenze. Non ha guardato le liste lunghe dei guasti, lr10 e lo spazio.
- **Regola allargata, da rivedere:** `cl-v4-exchange/space.py` chiedeva che i livelli fino alle copie della cassetta fossero uguali a quelli della forma E2; ora chiede al più 3. Yosys sceglie un livello in più o in meno senza che il percorso si allunghi.
- **Regola allargata, da rivedere:** `lane-circuit/space.py` chiedeva che tutte e due le forme stessero sotto il 90%; ora, come il punto 1 del piano, ne basta una. Con il passo e le memorie locali in tutti i core, la forma con la cassetta nelle LUT e la coda da 256 arriva al 90,9% di LUT in uno dei due conti (88,9% nell'altro); quella con la cassetta in Block RAM e la coda da 512 è all'87,1 e 85,3% (`lane-circuit/results/space.txt`).
- **Giro 2, i due bassi, corretti:** due numeri di spazio di questo foglio non avevano il file dei risultati accanto; `lr10.sh` con una parola sbagliata si fermava tardi. Il revisore ha compilato 1.922 circuiti a caso con e senza la ricerca nuova: 41 più corti, 0 più lunghi; e ha provato 40.000 funzioni inventate per cercare un giro senza fine: nessuno. Ha messo 7 guasti nella ricerca: tutti visti dalla prova `aims`.
- **Giro 3 (gstack), i due minori:** la lista delle prove lunghe rimetteva `stuck.py --part 0/12`, che il 27/12 aveva già superato il tempo massimo di una macchina: va divisa in 0/24 e 12/24 (la lista si cambia quando la corsa in corso finisce, perché ogni cambio la fa ripartire). La seconda corsa porta le macchine a 8 mentre il piano dice 4: è una scelta del 28/12, solo fino alle 23, scritta in `RISULTATI-3.md` §6.
- **Giro 4, l'alto:** `RISULTATI-3.md` diceva in coda su GitHub la prova `prova_rapporti.py`, che non è in nessuna lista. Corretta la frase; la prova entra nella prossima lista, insieme a Tcl.
- **Giro 4, i cinque medi, tutti nel testo, corretti:** i programmi confrontati con il modello sono 383 e non 306 (il conto teneva anche quelli lasciati fuori, e non tutti vengono dal compilatore); il 6,3% sta sotto la regola dell'8% e non era scritto; l'8,3% metteva insieme istruzioni, ricerca e scambio più corto (al suo posto c'è il programma di oggi compilato per 2.300); il compilatore di oggi si può ancora migliorare; il 5,5× vale solo per un chip che lavora da solo. I bassi: quattro prove corrette e non tre, il margine anche del programma da 2.600, il "prima" della CL con la corsia, l'incertezza di quella misura, le 8 macchine. Il revisore ha rifatto da sé la tabella dei tre semi: uguale.
- **Giro 5, tutti nel testo, corretti:** i 25 programmi lasciati fuori rompono una regola del contratto (il foglio diceva che non stanno nel calendario); mancavano i valori di prima del core e della corsia da soli, e il core con il filo da 0,4 ns è peggiorato, da 4,68 a 4,99. I bassi: un limite preso dal programma sbagliato (2.638 invece di 2.636) e quattro frasi troppo larghe.

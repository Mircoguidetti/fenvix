# Consegna: togliere gli errori silenziosi del traduttore (25/12/2026)

**In una riga:** i difetti trovati fino alla tredicesima lettura, e quelli di una ricerca a parte, sono corretti con le prove; **non è finito** finché una lettura (la prossima è la quattordicesima) non dice "pulito" e la corsa su GitHub (la sedicesima, corta) non è a zero.
`PASSAGGIO.md` è il foglio con cui il lavoro è cambiato di mano dopo la dodicesima lettura: i programmi di aiuto e le trappole valgono ancora. Il traduttore non va innestato nel convertitore vero (`converti.py`) senza il sì di Mirco e finché è in corso il lavoro UVM.

## Cosa ha verificato / cosa NON ha verificato

- Verificato, fino alla dodicesima lettura del giro 12: ogni rilievo dei giri 11 e 12 rifatto da chi scrive il codice prima di correggerlo, e il suo circuito rifatto dopo; i circuiti sono in `casi/known.tsv` con l'esito atteso.
- Verificato: i numeri delle corse 5, 6, 7 e 8, letti dai registri di GitHub (`casi/round11/github_runs/totals.txt`, `casi/round12/github_runs/totals.txt`).
- Verificato: dopo le correzioni della settima lettura i 4.505 casi noti si traducono o si fermano come prima, tranne 22 che ora si fermano con un messaggio, tutti scritti dai revisori o dalle prove a caso per quei difetti; con i circuiti nuovi sono 4.757. Dopo le correzioni dell'ottava lettura nessuno dei 4.757 passa da tradotto a fermato o al contrario; con i 245 dell'ottava lettura sono 5.002. Dopo le correzioni della nona lettura nessuno dei 5.002 passa da tradotto a fermato, uno passa da fermato a tradotto; con i circuiti nuovi sono 5.438. Dopo le correzioni della decima lettura nessuno dei casi di prima passa da tradotto a fermato o al contrario; con i circuiti nuovi sono 5.814. Dopo le correzioni dell'undicesima lettura nessuno dei 5.814 passa da tradotto a fermato o al contrario; due si rompevano, per un nome usato due volte nel codice nuovo: li ha trovati questo confronto, e sono corretti; con i circuiti nuovi sono 6.305. Il confronto intero con Verilator di tutti i casi noti lo fa la corsa.
- Una corsa vale per il commit che prova: dopo ogni correzione ne serve una nuova, con semi nuovi.
- NON valido: il conto degli errori messi apposta (`mutants.py`) delle corse 8, 9 e 10: saltava quelli non visti. Corretto, nella dodicesima, sulle parti finite, ne ha visti il 99,0%.
- Verificato: dopo le correzioni della dodicesima lettura e della ricerca a parte nessuno dei 6.305 casi noti passa da tradotto a fermato, uno (`aes.sv`, un AES intero) passa da fermato a tradotto; con i circuiti nuovi sono 7.971. Restano fuori 14 circuiti quasi uguali a tre già rifatti a mano (`pass12/reviewer_b/findings/b6`), e cinque che prendono minuti: tre divisori molto grandi, dove il tempo è quasi tutto di Verilator, e due con un ciclo che non finisce mai.
- Verificato: dopo le correzioni della tredicesima lettura nessuno dei 7.971 casi noti cambia fra tradotto, tradotto in parte e fermato; con i circuiti dei tre revisori sono 8.399.
- Verificato: degli 11 errori silenziosi della ricerca a parte, rifatti uno per uno sul codice di oggi prima di correggere, ne restavano 3.
- NON verificato: la quindicesima corsa, letta a 24 parti su 41; la diciassettesima, sul codice corretto dopo la tredicesima lettura; l'esame ChiBench e i chip interi, che si fanno solo dopo.

## A che punto è

| Cosa | Stato |
| --- | --- |
| Rilievi del giro 11 (5 critici, 1 alto, medi e bassi) e circuito sbagliato `chain_8003987` | corretti (commit `b9dcf793`, `ca172406`, `312ce890`) |
| Giro 12, prima lettura (2 critici, 4 alti, 4 medi, 2 bassi) | corretti (commit `1502b58d`), ma tre solo in parte: chiusi dopo la seconda lettura |
| Giro 12, seconda lettura (tre lettori: 3 critici, 4 alti, 9 medi, 5 bassi, 3 informativi; alcuni sono lo stesso difetto) | corretti (commit `60e0f115`), tranne due forme che si fermano con un messaggio: sezione 3 del piano |
| Giro 12, terza lettura (tre lettori: 3 critici e 5 alti diversi, 5 medi, 8 bassi) | non pulita; corretti critici e alti, i medi e i bassi corretti o scritti con il motivo (`gstack/28`, `29`, `30`) |
| Giro 12, quarta lettura (tre lettori: 3 critici e 5 alti diversi, 7 medi, 3 bassi) | non pulita; corretti critici e alti, i medi e i bassi corretti o scritti fra i limiti (`gstack/31`, `32`, `33`) |
| Giro 12, quinta lettura (tre lettori: 0 critici, 2 alti diversi, circa 8 medi, 4 bassi) | non pulita; corretti tutti, quello che resta una fermata è fra i limiti (`gstack/34`, `35`, `36`) |
| Giro 12, sesta lettura (tre lettori: 0 critici, 6 alti diversi, circa 6 medi, 8 bassi) | non pulita; corretti critici e alti, i medi e i bassi corretti o scritti fra i limiti (`gstack/37`, `38`, `39`) |
| Giro 12, settima lettura (tre lettori: 2 critici e 10 alti diversi, 3 medi, 7 bassi) | non pulita; corretti critici e alti, i medi e i bassi corretti o scritti fra i limiti (`gstack/40`, `41`, `42`) |
| Giro 12, ottava lettura (tre lettori: 0 critici e 7 alti diversi, 4 medi, 9 bassi) | non pulita; corretti gli alti, i medi e i bassi corretti o scritti fra i limiti (`gstack/43`, `44`, `45`) |
| Giro 12, nona lettura (tre lettori: 0 critici e 5 alti diversi, 4 medi, 1 basso) | non pulita; corretti gli alti e i medi, il basso scritto fra i limiti (`gstack/46`, `47`, `48`) |
| Giro 12, decima lettura (tre lettori: 0 critici e 4 alti diversi, 4 medi, 3 bassi) | non pulita; corretti gli alti e i medi, i bassi corretti o scritti fra i limiti (`gstack/49`, `50`, `51`) |
| Giro 12, undicesima lettura (tre lettori: 0 critici e 5 alti diversi, circa 8 medi, 5 bassi) | non pulita; corretti gli alti e i medi, i bassi corretti o scritti fra i limiti (`gstack/52`, `53`, `54`) |
| Giro 12, dodicesima lettura (tre lettori: 1 critico e 7 alti diversi, 3 medi, 1 basso) | non pulita; corretti tutti (`gstack/55`, `56`, `57`); elenco in `PASSAGGIO.md` |
| Giro 12, tredicesima lettura (tre lettori: 0 critici e 6 alti diversi, 1 medio, circa 8 bassi) | non pulita, nessun valore sbagliato; corretti alti e medio, i bassi corretti o scritti fra i limiti (`gstack/58`, `59`, `60`) |
| Ricerca a parte sugli errori silenziosi (ramo `claude/extra-translator-hunt`, fatta sul codice `1502b58d`): 11 errori e 9 forme dove Verilator e noi sbagliamo insieme | rifatta sul codice di oggi: 3 degli 11 c'erano ancora, corretti; le 9 forme hanno ora un avviso. I suoi 1.053 circuiti sono in `casi/round12/hunt/` e fra i casi noti |
| Quinta corsa 51563996605 | finita, non pulita: corretta |
| Sesta corsa 51583075820 | finita, 10 circuiti segnalati su circa 145.000, nessun valore sbagliato del traduttore: corretti |
| Settima corsa 51601031906 | fermata a 8 parti su 17 perché il codice era cambiato; 11 circuiti segnalati, corretti |
| Ottava corsa 51617964605 | fermata a 14 parti su 28 perché il codice era cambiato; 92 circuiti segnalati, rifatti tutti: nessuno sbaglia più |
| Nona corsa 51636623518 | fermata dopo le prime parti su 40 perché il codice era cambiato; 2 circuiti segnalati, corretti |
| Decima corsa 51649665550 | finita, 40 parti; prova il codice `8bc1ff7e`, prima delle correzioni della quinta lettura. 38 circuiti segnalati: 3 errori veri del traduttore, gli altri del giudizio o un avviso che mancava; tutti a posto |
| Undicesima corsa 51687123854 | fermata a 2 parti su 40 perché il codice era cambiato; 0 circuiti segnalati |
| Dodicesima corsa 51699792520 | corta, sul codice `73232a88`: letta a 40 parti su 41. Prova il codice di prima delle correzioni della nona lettura. 43 circuiti segnalati su circa 28.700 a caso, più un caso noto: 32 avvisi che mancavano, 6 rotture su moduli ripetuti, uno lento, 4 dove tutti i modelli di Verilator sbagliano (conto rifatto a mano: il nostro valore è giusto), e il caso noto era un errore del giudice. Nessun valore sbagliato del traduttore. Errori messi apposta visti: 99,0% sulle parti finite |
| Tredicesima corsa 51716395055 | corta, sul codice `12ba1816` (prima delle correzioni della decima lettura): letta a 21 parti su 41, poi fermata perché il codice era cambiato. 6 circuiti segnalati su 25.787 a caso: 5 avvisi che mancavano (stessa causa, la 29), uno dove tutti i modelli di Verilator sbagliano (conto a mano: il nostro valore è giusto). Nessun valore sbagliato del traduttore |
| Quattordicesima corsa 51730470859 | corta, sul codice `13de50bb` (dopo la decima lettura, prima delle correzioni dell'undicesima): letta a 37 parti su 41, poi fermata perché il codice era cambiato. 8 circuiti segnalati su 36.082 a caso: in 5 sbagliano tutti i modelli di Verilator (conto a mano: il nostro valore è giusto), in 3 mancava l'avviso su un errore di Verilator (cause 37 e 38). Nessun valore sbagliato del traduttore. Casi noti: 3.784, nessuno diverso dall'atteso. Errori messi apposta visti: 98,7% |
| Quindicesima corsa 51745653411 | sul codice `2f3b5b1d`, corta, prima delle correzioni della dodicesima lettura; letta a 24 parti su 41: 2 circuiti a caso segnalati, in tutti e due sbagliano tutti i modelli di Verilator (conto a mano: il nostro valore è giusto); fra i casi noti 88 passano da `same` a `two answers` con l'avviso giusto, e 7 altri erano rilievi della dodicesima lettura o forme già note, a posto. Provava: tutti i casi noti, per la prima volta giudicati anche contro il Verilator senza ottimizzazioni (`-O0`), i generatori nuovi `p_div`, `p_mem` e `p_mid` e le parti cambiate. Fra i casi noti ora ci sono davvero i circuiti segnalati dalle corse prima: ne mancavano 82, scritti dalle prove a caso (altri 7 sono file di raccolte pubbliche, che la corsa intera riprova). La corsa intera è pronta in `github/corsa_intera.txt`: tre corse intere su cinque sono state fermate perché il codice era cambiato, quindi ora parte solo quando una lettura è pulita |
| Sedicesima corsa | da lanciare, corta, con i circuiti della dodicesima lettura e della ricerca a parte e il generatore `p_begin`; 24 parti, 4 macchine insieme |
| Esame ChiBench, dal file 4.000 in poi | **mai aperto**. Si apre una volta sola, dopo un giro pulito e una corsa a zero |
| Chip interi (22), tempo su chip grandi, `RISULTATI.md`, proposta di innesto | da fare dopo l'esame |

## Le cause trovate nel giro 12, e come si evita che tornino

1. **Una variabile letta prima che ogni strada l'abbia scritta, e poi riscritta** (critico in tutte e due le letture). Verilator ("dangerous assumption" in `V3OrderGraphBuilder.cpp`) non sa che il processo ha bisogno del valore vecchio.
   Ora ci si ferma. `gen_twice.py` scrive tutti i 136.900 processi di due istruzioni e sa da solo quali hanno un risultato solo.
2. **Il passo `dfg` di Verilator 5.054 sbaglia** con i salti (`return`, `break`) da dentro un `if` e con un latch in un vettore di cui lo stesso processo scrive altri bit: noi diamo il valore giusto e un avviso.
3. **Il banco scusava troppo**: un altro modello di Verilator vale come prova solo se si può mettere negli stessi stati. Gli errori messi apposta (`mutants.py`) passano ora da tutto il giudizio.
4. **Gli ingressi cambiavano tutti insieme a ogni tick**: ora una parte resta ferma.
5. **Tempi**: vettori scritti bit per bit (da 525 s a 3 s), tabelle con due processi che scrivono (da "non finisce" a 1 s), circuiti di cifratura (Keccak di 24 giri: da "memoria finita" a 9 s).
6. **Un latch che aggiunge al suo valore vecchio** (`y = y | t`) dentro un giro di logica può tenere un valore di passaggio: ora ci si ferma.
7. **Scritture `<=` dentro un ciclo che resta ciclo** e rilette nello stesso ciclo: Verilator le scrive subito; noi diamo il valore dello standard e un avviso.
8. **Il giudizio dei "due risultati"** si fa ora un nome alla volta: prima un avviso su un segnale poteva scusarne un altro.
9. **Dalla quarta lettura:** una scrittura fatta prima di un salto e rimessa dopo quella che la copriva (array dentro blocchi annidati); un pezzo di vettore letto e poi riscritto nello stesso processo; `m[a][p] <= d` insieme a `m[a] = y`.
   I primi due erano la stessa causa di prima, chiusa solo in parte: per questo ora c'è `gen_mix.py`, che mescola tutti i modi di scrivere e di uscire.
10. **Il banco dava ingressi diversi ai due modelli** quando uno aveva un registro in meno: un errore raro passava per "due risposte". Ora sono sempre gli stessi. I circuiti "due risposte" delle corse vecchie si rigiudicano con quelli della decima.

11. **L'avviso sui cicli** (quinta lettura): il traduttore stimava quali cicli Verilator tiene come cicli, e sbagliava la stima. Ora li legge dall'albero del Verilator di un cliente.
12. **Quello che una funzione legge o scrive da sola** (quinta, sesta e settima lettura): se la funzione resta funzione (richiama sé stessa, o ha `no_inline_task`), Verilator non lo vede quando mette in ordine i processi. Ogni correzione lasciava un'eccezione, e quella dopo ne trovava una sbagliata.
    Ora la regola è una sola, senza eccezioni: usa i suoi argomenti e le tabelle costanti, altrimenti ci si ferma. Lo stesso per una funzione che cambia un segnale dentro un'espressione.
13. **Tre errori trovati dalla decima corsa:** scrittura oltre la fine di un elemento di array largo, senza avviso; uno spostamento a sinistra dentro un confronto con segno; `=` e `<=` sullo stesso registro con una condizione in corsa.
14. **Il conto degli errori messi apposta** saltava quelli non visti (dal commit `60e0f115`): ora li conta, e la soglia del 95% vale sul totale della corsa (`tot.py`), non parte per parte.
15. **Il giudizio perdeva una differenza già trovata** (settima lettura) se un secondo modello di Verilator non finiva o si fermava. Ora ogni risultato si scrive appena c'è. Se si blocca solo il modello di un cliente, il circuito ha due risposte.
16. **Il `int` del C++ di `-O0`** (settima lettura e corse prima): un valore di 32 bit fatto di confronti o di elementi di array piccoli, portato a più di 32 bit, si porta dietro degli uno. Ora c'è l'avviso in ogni punto dove si allarga.
17. **Il giudizio su un valore che Verilator non definisce** (decima corsa): si provavano valori a caso al posto di quello non definito, e uno solo su molti può dare il bit di Verilator (`a == x`). Ora si provano anche i valori degli ingressi, e la risposta del traduttore conta come una delle prove. Due casi noti su 4.757 lo mostravano, nessuno dei due era un errore del traduttore.
18. **Gli errori del C++ di Verilator** (ottava lettura, e prima di allora uno per volta): Verilator scrive conti dove un numero negativo si porta dietro degli uno, o dove 32 bit non bastano, e il suo cliente vede un valore sbagliato. Il nostro è quello dello standard, ma va detto. Si cercavano le forme del Verilog che portano lì, e ce n'era sempre un'altra. **Metodo nuovo**: `cxx.py` legge l'ultimo albero di Verilator, da cui il C++ esce operatore per operatore, e applica le regole del C++. Sono state tolte due regole vecchie, e con loro un punto cieco del giudice.
19. **Il tempo quando ogni bit o ogni riga ha il suo processo** (ottava lettura): si guardavano tutte le coppie di processi e si riscriveva il vettore intero per ogni bit. Ora si guardano solo le coppie che possono toccarsi, e i pezzi si uniscono una volta sola.
20. **Un errore dei passi in mezzo di Verilator** (nona lettura): il riporto di un conto oltre 64 bit, unito a un altro bit, resta sporco, perché un passo toglie la maschera dall'albero prima dell'ultimo (corretto da Verilator dopo la 5.054). `cxx.py` si fidava di ogni parola. Ora sa quali bit dell'ultima parola sono buoni. Resta vero che `cxx.py` vede solo gli errori che si leggono dall'ultimo albero: un passo in mezzo che cambia il significato e lascia un albero coerente non lo vede, lo può vedere solo il confronto.
21. **Un avviso per una differenza ne nascondeva un'altra** (nona lettura): il modello del cliente si guardava solo se il primo era uguale. Ora si guarda sempre.
22. **L'albero dell'ultimo passo letto come quello di prima** (nona lettura e dodicesima corsa): due copie dello stesso modulo con un `unique case` o un'asserzione rompevano il traduttore. Veniva dalla correzione dell'ottava lettura, e i casi noti non avevano quella forma: ora i circuiti che lo mostrano sono fra i casi noti.
23. **Le macro della libreria di Verilator** (dodicesima corsa): il confronto fra numeri oltre 64 bit dà un `int`, non un numero senza segno. Mancava in `cxx.py`; sono state rilette tutte le macro e le funzioni che danno un valore.
24. **Tutti i modelli di Verilator sbagliano nello stesso punto** (dodicesima corsa, 4 circuiti su circa 28.700): nessuno di loro può dire chi ha ragione. Prima il giudice diceva "diverso". Ora dice "senza testimone" e il conto si fa a mano: i circuiti (undici, con uno della tredicesima, cinque della quattordicesima e uno di un revisore) si rifanno da soli con `front/by_hand.py`, 1.200 prove l'uno, 0 differenze dal nostro valore; con un errore messo apposta ne vede 217.
25. **Memoria che Verilator non pulisce** (dodicesima corsa, un circuito): una variabile di servizio più larga di 64 bit, scritta a pezzi, tiene oltre la sua larghezza quello che c'era in memoria, e uno spostamento a destra lo porta dentro. Il nostro valore è giusto, mancava l'avviso. `cxx.py` ora la segue anche nei due rami di un `if` (prima il secondo ramo cancellava quello che lasciava il primo). Generatore nuovo per tutta la famiglia: `d_part`.
26. **Due modi di fare lo stesso conto dentro Verilator** (decima lettura): il numero più piccolo diviso -1 fa 0 nel C++ e il numero più piccolo nelle tabelle che Verilator riempie da solo. Mancava l'avviso, e il piano diceva il contrario.
27. **Il giudice che scusava troppo** (decima lettura): l'esito "no witness", nato alla nona, copriva tutto quello che scrive lo stesso processo e non contava come errore. Ora è legato alla variabile sbagliata, conta come errore, e i circuiti fatti a mano si rifanno da soli. Un'altra scusa si dava senza aver provato tutti i semi. Gli errori messi apposta (`mutants.py`) non lo vedevano, perché con loro le scuse sono spente.
28. **Il tempo, terza volta** (decima lettura): un processo solo che scrive un bit alla volta. A ogni bit si rifaceva tutto l'elemento. Ora si riguarda solo quello che è cambiato.
29. **Bit sporchi letti da un'operazione intera** (tredicesima corsa): una parola con bit oltre la larghezza si seguiva se letta da sola, non se entrava in uno spostamento o in un confronto del vettore intero.

30. **Verilator che scrive sopra altre sue variabili** (decima lettura): una scrittura oltre l'ultima parola di un vettore largo. Il nostro valore è giusto, ma il giudice dice "diverso" e finora la causa si cercava a mano. Ora `front/guarded.py` rifà il circuito con una copia della libreria di Verilator dove quelle scritture si perdono: 17 circuiti su 17 diventano uguali.

31. **Gli avvisi sulle divisioni, metodo cambiato** (nona, decima e undicesima lettura, tre di fila sulla stessa cosa): `x / x`, `(a + k) / a`, due registri uguali, il numero più piccolo diviso -1. Ogni correzione aggiungeva una forma, e la lettura dopo ne trovava un'altra.
    Ora non si guarda più come è scritta la divisione: `early.py` conta, processo per processo e copia per copia del modulo, quali divisioni della sorgente non ci sono più nell'albero finale di Verilator. Se ne manca una che dipende da un ingresso o da un registro, c'è l'avviso. Generatore nuovo per tutta la famiglia: `p_div`.
32. **Un avviso legato alla riga del testo** (undicesima lettura): scusava anche un'altra uscita scritta sulla stessa riga. Ora vale per le variabili che nomina.
33. **Due differenze insieme** (undicesima lettura): un valore che Verilator non definisce, senza un avviso suo, passava se nel circuito c'era un'altra differenza già spiegata. Ora conta lo stesso.
34. **Tre avvisi o fermate di troppo** (undicesima lettura): una variabile locale di una funzione presa per un latch; i bit sporchi su RAM e registri oltre 64 bit; `life-post` sui registri a scorrimento di più di 64 posti. Un avviso falso non sbaglia il valore, ma può scusare un errore vero.
35. **Il tempo, quarta volta** (undicesima lettura): un moltiplicatore 32 x 32 fatto con `generate`. La traduzione passa da 27 a 11 s, il giudizio da oltre 440 a 138 s: ora i due modelli in più di Verilator si fanno insieme, e il C++ dei circuiti grandi si compila un file alla volta, in parallelo. Quello che resta è tempo di Verilator e di g++.
36. **Un registro che si chiama `q_1` accanto a `q`** (undicesima lettura): il traduttore li confondeva e si fermava. Verilator aggiunge sempre un numero solo al nome delle sue copie, e ora se ne toglie uno solo.
37. **Un filo letto fra due scritture della variabile di cui è fatto** (quattordicesima corsa): `n = a; y = n + u; n = b;` con `u` fatto da `n`. Il passo `dfg` di Verilator mette il conto di `u` in mezzo e il suo cliente vede il valore della prima scrittura. Il nostro è quello giusto, mancava l'avviso.
38. **Un pezzo di un campo di struct preso oltre la fine** (quattordicesima corsa): `s.v[16:5]` quando `v` ha 3 elementi. Oltre 64 bit la libreria di Verilator dà tutti uno, anche per i bit che ci sono. L'avviso c'era solo per le posizioni variabili. Generatore nuovo per le due cause: `p_mid`.
39. **"Senza testimone" quando i tre modelli sbagliano ognuno per un motivo suo** (quattordicesima corsa): il giudice diceva "diverso". Ora guarda la variabile, non il motivo.

40. **Il valore di mezzo di un `initial`** (dodicesima lettura, critico): `en = 1; en <= 0;` con un latch aperto da `en`. Noi vedevamo solo l'ultimo valore. Ora ci si ferma, se qualcuno guarda quella variabile all'inizio.
41. **Quello che Verilator toglie prima del passo che leggiamo** (dodicesima lettura, due alti, e le divisioni dell'undicesima): una guida costante di un filo con due guide, un processo che parte da un segnale che non cambia mai. Le guide si contano nell'albero della sorgente; i processi spariti si trovano confrontando il nostro albero con quello di `-O0`, che li ha ancora.
42. **Due calcoli uguali** (dodicesima lettura): Verilator ne tiene uno e scrive `y = x`. L'avviso copriva solo `x`; ora segue le copie.
43. **Un avviso legato al nome corto** (dodicesima lettura): scusava anche la variabile con lo stesso nome in un altro modulo. Ora vale il posto dove la variabile è dichiarata.
44. **Un filo letto prima di scrivere con `=` ciò di cui è fatto** (ricerca a parte): `y = next; x = x + step;`. Verilator può tagliare il processo in due e dare a `y` il valore nuovo. Il nostro valore è giusto, mancava l'avviso.
45. **Lo stesso clock con due nomi e due `iff`** (ricerca a parte): Verilator ne perde uno. Mancava l'avviso.
46. **Un conto di `int` che esce dai 32 bit** (ricerca a parte): per il C++ non ha un valore, e g++ se ne approfitta. Mancava l'avviso.
47. **Verilator e noi sbagliamo insieme** (ricerca a parte): nove forme dove tutti e due non fanno quello che dice lo standard. Un confronto con Verilator non le può vedere. Il valore resta quello di Verilator, e ora c'è un avviso (`standard.py`).
48. **Il tempo, quinta volta** (dodicesima lettura): il controllo dei registri sempre uguali cresceva col quadrato. Una linea di ritardo di 2.000 passi dietro una divisione: gli avvisi passano da oltre 200 s a 0,1 s.
49. **Il guasto nel fare un avviso** (tredicesima lettura, trovato da due lettori): il confronto con l'albero di `-O0` (causa 41) costruiva un secondo circuito, e se quello non si poteva tradurre si rompeva tutto. Ora in quel caso l'avviso vale per ogni processo sparito.
50. **Un `initial` che legge un filo costante** (tredicesima lettura): `-O0` lo fa partire prima che il filo abbia il suo valore. Stessa famiglia della 41, chiusa allora solo per guide e processi. Si legge dallo stesso albero di `-O0`.
51. **Scrive solo l'ultimo giro** (tredicesima lettura): `initial q <= K` e un ciclo con `<=` che resta ciclo. Verilator tiene un posto solo per la scrittura in attesa. Il nostro valore è giusto (tre circuiti rifatti a mano), mancava l'avviso.
52. **Il tempo, sesta volta** (tredicesima lettura, tre punti, tutti nati con le correzioni della dodicesima): la prima valutazione con molte porte di clock (ora un clock che a riposo vale 0 qualunque cosa ci sia dietro si riconosce subito: 200 porte e 4.000 porte logiche da 301 a 10 s), un conto rifatto per ogni processo (4.000 registri), le catene lunghe di `else if` (1.000 rami: gli avvisi da 96 a circa 3 s).
53. **Gli avvisi sullo standard erano chiusi a metà** (tredicesima lettura): `m[i + 1]`, `always @(s.campo)`, i fili senza guida. Ora la larghezza dell'indice si legge dal passo `width` di Verilator, prima che la tagli.
54. **Il tempo, cambio di metodo** (dopo la tredicesima lettura: per la sesta volta i revisori trovavano un punto lento). Una prova nuova, `scale.py`, raddoppia due volte 20 famiglie di circuiti e dice dove il tempo cresce come il quadrato. Ha trovato tre punti che nessuna lettura aveva visto: molti `initial` (1.200: da 14,6 a circa 4 s), i reset che non arrivano mai (stessa causa) e le porte di clock dietro molta logica (160 porte e 3.200 porte logiche: da 65 a 3,3 s; la logica comune si rifaceva per ogni latch).
55. **Due guasti nati con le correzioni della tredicesima lettura**, trovati rifacendo i casi noti prima di salvare: `m[i]` scritto in un circuito con un processo che `-O0` fa partire prima (`l2.sv`) e un indice che legge un elemento di un altro array (8 circuiti a caso si fermavano). Corretti.

**Limite del giudice trovato con `p_div`:** se in una stessa uscita si mescolano due differenze di Verilator, ognuna in un modello diverso, nessun modello da solo dà il nostro valore, e il giudice dice "diverso". È un falso allarme, si guarda a mano.

## Prossimo passo

1. Leggere la diciassettesima corsa, corta (la sedicesima è partita sul codice di prima e la diciassettesima la sostituisce); quella intera si lancia dopo una lettura pulita, copiando `github/corsa_intera.txt` in `corsa.txt`. Come si legge una corsa: (`casi/round11/tools/pull.sh NUMERO`, poi `tot.py`), correggere quello che segnala.
2. La quattordicesima lettura: skill `review` completa, lettore "cross-cutting" a parte, revisore esterno nuovo. Si ripete finché dice "pulito".
3. Solo dopo un giro pulito e una corsa a zero: esame ChiBench, chip interi, tempo **e memoria** su chip grande (il traduttore ha usato 4,91 GB per 6 core, e lr10 ne ha 97: dato di un altro lavoro, `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, non rifatto qui; la memoria su lr10 si misura presto), `RISULTATI.md`, proposta di innesto a Mirco.

## Comandi per ripartire

```
bash lab/rtl-fpga/installa.sh && source /home/claude/strumenti/ambiente.sh      # Verilator 5.054 e circt, non modificati
export LD_LIBRARY_PATH=/home/claude/strumenti/inst/lib PYTHONDONTWRITEBYTECODE=1
cd lab/rtl-fpga/traduttore-radice/front
python3 -I check.py FILE.sv TOP - clk=2             # un circuito contro Verilator (anche contro quello di un cliente; con FRONT_PLAIN=all anche contro -O0)
python3 -I known.py 0/40 4                          # una parte su 40 dei casi noti; senza parte li fa tutti
python3 -I fuzz.py 200 9000000 0/1 4 corners        # circuiti a caso, semi nuovi
python3 -I fuzz.py all 9100000 0/40 4 moments       # tutte le combinazioni, una parte su 40
python3 -I fuzz.py 200 11000000 0/1 4 twice         # processi che rileggono le loro variabili (generatori: elenco in fuzz.py)
```

**Corsa su GitHub:** parte da sola quando un push cambia `github/corsa.txt` o `github/parti.json` (parti: `github/parti.json`; insieme: `max-parallel` nel workflow, ora 4 perché le macchine gratis sono divise con altri lavori). Per leggerla: `casi/round11/tools/pull.sh NUMERO` scarica i registri, `tot.py NUMERO` fa i totali, `bad.sh NUMERO` stampa le righe
non uguali (cambiare prima i percorsi `/tmp/cr/b3` dentro). I totali sono in `casi/round11/github_runs/totals.txt` (corse 1-5) e `casi/round12/github_runs/totals.txt` (dalla 6).

**Regole da non dimenticare:** scrivere solo in `lab/rtl-fpga/traduttore-radice/` e `docs/rtl-fpga/traduttore-radice/` (e, se il ramo cambia nome, la riga `branches:` di `.github/workflows/traduttore-radice.yml`); non toccare `converti.py`, `n5-clock/`, `g1-g2/`, `g0-u0/`, `fase1/`; Verilator non si modifica;
i file di ChiBench dal numero 4.000 in poi (ordine con seme 20261223) non si aprono prima dell'esame.

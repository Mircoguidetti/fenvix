# Lista di Fable (incollata da Mirko nel progetto il 16/12/2026, 13:39 UTC), copia senza modifiche

Ecco 10 idee nuove, ordinate per costo del test: le prime quattro si provano tutte in un giorno. Ne ho escluse altre 4 perché già fatte nella simulazione RTL (fonti in fondo). Per ogni idea do due probabilità STIMATE: che superi il test, e che diventi un guadagno vero.
Incolla questa premessa in testa a ogni prompt:

```
PREMESSA (vale per ogni test)
- Progetti: PicoRV32 e Rocket, gli stessi Verilog già usati per i confronti con Verilator. Carico: lo stesso programma di prova già usato.
- "Costo" di un'operazione = numero di istruzioni del nostro motore che il compilatore genera per essa. "Costo totale" = somma su tutto il progetto.
- "Registro" = ogni elemento di stato che non è una memoria. Le memorie si contano a parte.
- Ogni strumentazione aggiunta all'interprete è opzionale, spenta di default e non cambia i risultati.
- Se un dato o una funzione che il test richiede non esiste nel repo, fermati e dimmelo. Non inventare valori e non stimare al posto di misurare.
- Alla fine: una tabella markdown con i numeri richiesti e una riga "ESITO: VIVA", "ESITO: MORTA" oppure "ESITO: INCERTA" secondo la regola del test.
```

1. Osservatori fuori dal tempo
Idea. Una parte del chip guarda soltanto: contatori mai riletti, logica di traccia, uscite. Non influenza più niente, quindi non deve tenere il passo: la calcoli dopo, con ritardo, sulle CPU dell'host. Lo stesso vale al contrario per la logica che genera soltanto e si può calcolare in anticipo.
Campo. Finanza ad alta frequenza: sul percorso veloce resta solo ciò che decide l'ordine, registri e report vanno al back office.
Probabilità STIMATA. Test 15%, guadagno vero 10%.

```
TEST 1 - Osservatori. Tempo: 2 ore. Solo analisi statica, Rocket grande.
1. Costruisci il grafo G: un nodo per ogni operazione, registro, memoria, ingresso e uscita top-level. Arco a->b se b legge il valore prodotto da a. Per un registro: arco dall'operazione che calcola il suo prossimo valore al registro, e dal registro a chi lo legge. Aggiungi un arco da ogni uscita top-level a ogni ingresso top-level, esclusi clock e reset.
2. Calcola le componenti fortemente connesse. N = la più grande.
3. Classifica ogni nodo: CODA se da lui non esiste alcun cammino verso N; TESTA se lui raggiunge N ma N non raggiunge lui; NUCLEO negli altri casi.
4. Riporta il costo di CODA, TESTA e NUCLEO in percentuale del costo totale, e i 20 moduli con più costo in CODA.
Regola: CODA + TESTA >= 10% = VIVA; < 3% = MORTA; in mezzo = INCERTA.
```

2. Scheletro di controllo più oracolo
Idea. In un processore corretto i risultati dei calcoli sono quelli di un simulatore di istruzioni, che è molto più veloce dell'RTL. Sulle FPGA simuli solo lo scheletro (tempi, pipeline, code, cache) e prendi i risultati dall'oracolo. Il calcolo vero lo rifai dopo, in parallelo, e lo confronti: se coincide tutto è esatto, se no hai trovato il bug e riparti dal checkpoint.
Campo. Compressione video: strato base più strato di dettaglio. Il parente più vicino passa dall'RTL al livello istruzioni a metà corsa, per l'iniezione di guasti; uno scheletro con verifica differita non l'ho trovato.
Probabilità STIMATA. Test 45%, guadagno vero 7%.

```
TEST 2 - Scheletro di controllo. Tempo: 3 ore. Solo analisi statica, Rocket grande.
1. Elenca i tipi di modulo presenti. Cerca quelli del calcolo dati: attesi ALU, MulDiv, FPU, con i loro sottomoduli. Se non trovi almeno ALU e MulDiv, fermati e mostrami l'elenco.
2. Per ogni istanza di quei moduli: trasforma le sue uscite in ingressi liberi e cancella tutte le operazioni interne.
3. Ripeti fino a punto fisso: cancella ogni operazione il cui risultato non è più letto da nessuno, e ogni registro o memoria non più letto da nessuno insieme alla logica che ne calcola il prossimo valore. Le uscite top-level restano sempre vive.
4. Riporta il costo cancellato in percentuale del costo totale, diviso in "dentro i moduli" e "a monte dei moduli".
Regola: >= 30% = VIVA; < 15% = MORTA; in mezzo = INCERTA.
```

3. Knock-out con revisione differita
Idea. Spegni un modulo intero e metti le sue uscite a valori fissi, quelli che ha sempre avuto. Il modulo vero gira in ritardo sull'host, con gli ingressi registrati, e controlla che le uscite sarebbero state davvero quelle. È diversa dalla S2 di prima: lì servivano registri fermi, qui va bene anche un modulo che dentro lavora ma fuori non cambia mai.
Campo. Genetica: spegnere un gene alla volta per vedere se serve.
Probabilità STIMATA. Test 40%, guadagno vero 18%.

```
TEST 3 - Knock-out. Tempo: 3 ore. Interprete, Rocket grande, N = cicli del carico, K = N/10.
1. Per ogni istanza di modulo, a ogni livello della gerarchia: conta i cicli in [K, N] in cui almeno una porta di uscita cambia valore rispetto al ciclo prima.
2. Un'istanza è SPENTA se il conteggio è 0. Tieni solo le istanze SPENTE più alte nella gerarchia, per non contare due volte i figli.
3. Riporta: costo delle istanze SPENTE in percentuale del costo totale; la parte di quel costo che sta in istanze con almeno un registro che cambia in [K, N]; le 20 istanze SPENTE più costose.
4. Se esiste un secondo carico, ripeti e riporta solo le istanze SPENTE in entrambi.
Regola: costo SPENTO >= 15% = VIVA; < 5% = MORTA; in mezzo = INCERTA.
```

4. Chip senza tick
Idea. In molti cicli cambiano solo contatori: il resto aspetta. Lì il futuro si calcola con una formula, e salti N cicli in un colpo fino al primo evento. Lo stato dopo il salto è identico a quello ottenuto ciclo per ciclo.
Campo. Crittografia: il salto in avanti dei generatori di numeri casuali. Nei simulatori scritti a mano di vecchi computer il salto in forma chiusa sui cicli di attesa esiste già. Per l'RTL ho trovato solo una versione approssimata, per progetti da sintesi ad alto livello.
Probabilità STIMATA. Test 15%, guadagno vero 8%.

```
TEST 4 - Chip senza tick. Tempo: 3 ore. Interprete, PicoRV32 e Rocket, tutto il carico.
1. A ogni ciclo classifica ogni registro: FERMO se il valore non cambia; CONTATORE se (nuovo - vecchio) modulo 2^larghezza è diverso da zero e uguale alla stessa differenza del ciclo precedente; ATTIVO negli altri casi. Una memoria è ATTIVA nel ciclo in cui una scrittura ne cambia il contenuto.
2. Un ciclo è SALTABILE se nessun registro e nessuna memoria è ATTIVO.
3. Riporta: percentuale di cicli SALTABILI; percentuale di cicli dentro sequenze di almeno 8 cicli SALTABILI consecutivi; le 10 sequenze più lunghe con il ciclo di inizio.
4. Solo Rocket, per ogni core: la stessa misura guardando solo registri e memorie di quel core. Riporta la media sui core.
Regola, sul chip intero oppure sulla media dei core: cicli in sequenze >= 8 sopra il 20% = VIVA; sotto il 2% in entrambi = MORTA; in mezzo = INCERTA.
```

5. Letargo e tabella delle trasposizioni
Idea. Un blocco che torna in uno stato già visto, con gli stessi ingressi, farà la stessa cosa: invece di ricalcolare, guardi in tabella. La tabella è una sola per i 64 core identici, così quello che ha imparato un core serve a tutti. Un core che gira a vuoto diventa una riga di tabella.
Campo. Biologia (letargo), motori di scacchi (tabelle delle trasposizioni), motori di ricerca (cache dei risultati).
Probabilità STIMATA. Test 10%, guadagno vero 4%.

```
TEST 5 - Tabella delle trasposizioni. Tempo: mezza giornata. Interprete, Rocket con più core possibile, 200.000 cicli dopo l'avvio.
1. Tre livelli di blocco: (a) ogni core intero; (b) ogni sottomodulo diretto di un core; (c) ogni istanza con costo >= 200 che non contiene altre istanze con costo >= 200.
2. Escludi i contatori liberi: registri che cambiano in più del 90% dei cicli con differenza costante. Riporta quanti sono.
3. A ogni ciclo e per ogni blocco: chiave = hash a 64 bit di (tipo di modulo, valore di tutti i registri del blocco non esclusi, valore di tutte le porte di ingresso). Le memorie dentro il blocco non entrano nella chiave; entrano, come ingressi, i dati letti dalle memorie in quel ciclo.
4. Una tabella per tipo di modulo, condivisa tra tutte le istanze e tutti i cicli. CENTRO se la chiave è già in tabella; poi inserisci la chiave.
5. Per ogni livello riporta: percentuale di CENTRI pesata sul costo dei blocchi; numero di chiavi distinte; percentuale di CENTRI senza contare i casi in cui la chiave è uguale a quella dello stesso blocco al ciclo prima.
Regola: CENTRI pesati >= 60% in almeno un livello = VIVA; < 20% in tutti = MORTA; in mezzo = INCERTA.
```

6. Contagio e riparazione locale
Idea. Nessuna FPGA aspetta lo scambio: calcola il ciclo con i valori di confine vecchi di un ciclo. Quando arrivano quelli veri, ricalcola solo le operazioni "contagiate" e si ferma dove il valore nuovo è uguale al vecchio. Il risultato dopo la riparazione è esatto.
Campo. Fisica statistica (propagazione del danno nelle reti booleane) ed epidemiologia. Le campagne di iniezione di guasti danno un indizio a favore: 95% di errori svaniti in una di IBM, 69% mascherati su LEON3 (RIPORTATI).
Probabilità STIMATA. Test 25%, guadagno vero 8%.

```
TEST 6 - Contagio. Tempo: mezza giornata. Interprete, Rocket grande con la partizione dell'alternativa D, 2.000 cicli scelti a caso dopo l'avvio.
Per ogni ciclo t scelto e per ogni FPGA p:
1. Parti dallo stato esatto al ciclo t.
2. Valuta il ciclo due volte: (A) con i valori importati giusti, quelli del ciclo t; (B) con i valori importati del ciclo t-1.
3. TOCCATE = operazioni di p con almeno un ingresso diverso tra A e B. r(t,p) = costo delle TOCCATE / costo totale di p.
4. d(t,p) = numero di bit di registro di p il cui prossimo valore è diverso tra A e B.
Riporta: media, mediana e 90° percentile di r; percentuale di casi con r = 0; media di d; r medio per FPGA.
Regola: r medio <= 0,2 = VIVA; r medio >= 0,4 = MORTA; in mezzo = INCERTA.
```

7. Il chip compilato insieme al suo programma
Idea. Il chip esegue un programma noto, e pochi stati di controllo coprono quasi tutti i cicli. Per ogni stato frequente compili una versione del chip in cui i segnali di controllo sono costanti: decodifica e selezioni spariscono, resta il calcolo. A ogni ciclo un selettore sceglie la versione giusta; se nessuna corrisponde, gira quella completa.
Campo. Compilatori (valutazione parziale) e machine learning (un gruppo di esperti e un selettore). Nei simulatori di set di istruzioni la valutazione parziale si usa dal 2003; applicata all'RTL di un processore non l'ho trovata.
Probabilità STIMATA. Test 35%, guadagno vero 12%.

```
TEST 7 - Chip compilato col programma. Tempo: 1 giorno. Interprete e compilatore, PicoRV32, tutto il carico.
1. Per ogni registro conta i valori distinti visti (fermati a 257). R = registri con almeno 2 e al massimo 256 valori distinti.
2. Chiave del ciclo = hash dei valori di tutti i registri di R a inizio ciclo. Riporta: numero di chiavi distinte; percentuale di cicli coperta dalle 16, 64 e 256 chiavi più frequenti.
3. Per ognuna delle 64 chiavi più frequenti: costruisci il grafo in cui ogni lettura di un registro di R è la costante data dalla chiave; applica solo le passate già esistenti di propagazione delle costanti ed eliminazione del codice morto; la logica che calcola il prossimo valore di ogni registro resta. costo_k = costo del grafo ottenuto.
4. Costo atteso = somma su k di (frequenza_k x costo_k) + (frazione di cicli fuori dalle 64 chiavi) x costo pieno. Riporta costo atteso / costo pieno.
5. Correttezza: per le 3 chiavi più frequenti esegui il grafo specializzato in tutti i cicli con quella chiave e confronta il prossimo stato con quello normale. Devono coincidere bit per bit; se no, fermati e riporta ciclo e registro.
6. Se resta tempo, ripeti i passi 1-4 su un solo core di Rocket.
Regola: rapporto <= 0,75 = VIVA; > 0,92 = MORTA; in mezzo = INCERTA.
```

8. Simulare con valori ignoti
Idea. Quando i valori di confine non sono ancora arrivati, li tratti come "ignoti" e vai avanti lo stesso. Tutto ciò che esce noto è garantito giusto, qualunque valore arrivi; il resto lo completi dopo. Non si torna mai indietro, e si scopre quali valori da esportare sono già certi con cicli di anticipo.
Campo. Fisica quantistica (sovrapposizione) e giochi online (area di interesse: ricevi solo ciò che ti può toccare).
Probabilità STIMATA. Test 15%, guadagno vero 5%.

```
TEST 8 - Valori ignoti. Tempo: 1 giorno. Interprete, Rocket grande con la partizione dell'alternativa D. Se è troppo lento usa PicoRV32 diviso in 2 parti, e dillo.
1. Aggiungi all'interprete una modalità a tre valori: ogni segnale ha, oltre al valore, una maschera dei bit IGNOTI. Regole bit per bit: in AND uno 0 noto dà 0 noto; in OR un 1 noto dà 1 noto; XOR e NOT sono noti solo se gli ingressi sono noti; il mux con selettore noto prende l'ingresso scelto; il mux con selettore ignoto è noto solo dove i due ingressi sono noti e uguali. Ogni altra operazione: se un bit di un ingresso è IGNOTO, tutta l'uscita è IGNOTA. Lettura da memoria con indirizzo ignoto: uscita IGNOTA. Scrittura con indirizzo, abilitazione o dato ignoti: tutta la memoria diventa IGNOTA.
2. Per 1.000 cicli t scelti a caso e per ogni FPGA p: parti dallo stato esatto al ciclo t, metti IGNOTI tutti i valori importati e simula 8 cicli tenendoli IGNOTI. U_k = percentuale dei bit di registro di p IGNOTI dopo k cicli. E_k = percentuale dei bit esportati da p IGNOTI al ciclo t+k.
3. Controllo: in 100 casi verifica che ogni bit dato per noto sia uguale al valore della simulazione normale. Se uno solo è diverso, fermati.
4. Riporta la media di U_1, U_2, U_4, U_8, di E_1, E_2, E_4, e la percentuale di casi con U_1 = 0.
Regola: U_1 medio <= 10% oppure E_2 medio <= 10% = VIVA; U_1 e E_1 medi entrambi >= 50% = MORTA; in mezzo = INCERTA.
```

9. Rilassamento a finestre
Idea. Ogni FPGA simula da sola una finestra di W cicli con un'ipotesi sui valori di confine. Poi tutte si scambiano le tracce in blocco e rifanno il giro, finché le tracce non cambiano più. Quando si fermano il risultato è esatto, e la latenza non conta più: si potrebbe uscire dalle 8 FPGA e usare molte macchine.
Campo. Meteo (decomposizione del dominio) e simulazione di circuiti analogici. Un rapporto del 1984 su RELAX2 gioca contro: con anelli di retroazione servono tanti giri quanti ne chiede la lunghezza della finestra. Sull'RTL a cicli non l'ho trovato misurato.
Probabilità STIMATA. Test 8%, guadagno vero 3%.

```
TEST 9 - Rilassamento a finestre. Tempo: 1 giorno. Interprete, Rocket grande con la partizione dell'alternativa D, 200 finestre scelte a caso, W in {4, 16, 64} cicli.
Per ogni finestra che parte dallo stato esatto al ciclo t0:
1. Giro 0: ogni FPGA simula da sola i W cicli usando, come valori importati, quelli del ciclo t0 tenuti fermi. Registra i valori che esporta a ogni ciclo.
2. Giro k: ogni FPGA riparte dallo stato a t0 e risimula i W cicli usando come importati i valori esportati dalle altre nel giro k-1.
3. Fermati quando in un giro tutti i valori esportati sono uguali a quelli del giro prima. n = numero totale di giri eseguiti, ultimo compreso.
4. Controllo: lo stato finale deve essere uguale a quello della simulazione normale al ciclo t0+W. Se no, fermati.
Riporta per ogni W: media e 90° percentile di n.
Regola: n medio <= 2,5 per W = 16 oppure W = 64 = VIVA; n medio >= W/2 per tutti i W = MORTA; in mezzo = INCERTA.
```

10. Allineamento tra versioni del chip
Idea. Dopo una modifica la corsa nuova si stacca da quella vecchia, ma spesso ci ritorna, magari sfasata di qualche ciclo. Tieni un indice degli stati della corsa vecchia; quando lo stato nuovo ne ritrova uno, da lì il futuro del resto del chip è già registrato. Simuli per intero solo i tratti davvero diversi.
Campo. Biologia (allineamento di sequenze di DNA) e motori di ricerca (indice invertito).
Probabilità STIMATA. Test 20%, guadagno vero 8%.

```
TEST 10 - Allineamento tra versioni. Tempo: 1 giorno. Interprete, Rocket con 2 core.
1. Prepara 4 modifiche al Verilog, una per volta: (a) valore iniziale di un contatore del predittore di salti; (b) una condizione nella macchina a stati del riempimento della cache dati; (c) divisore di default della UART; (d) numero di cicli dell'uscita anticipata del divisore. Per ognuna riporta file, riga, prima e dopo. Se una non esiste nel Verilog, dillo e saltala. M = modulo modificato.
2. RESTO = tutti i registri e le memorie fuori da M, esclusi i contatori liberi (registri che cambiano in più del 90% dei cicli con differenza costante; elencali).
3. Corsa vecchia, Verilog originale: a ogni ciclo t calcola H(t) = hash a 64 bit dello stato di RESTO. Per le memorie usa un hash incrementale: XOR degli hash di (indirizzo, dato) di ogni parola scritta, aggiornato a ogni scrittura togliendo il vecchio e aggiungendo il nuovo. Salva la mappa H -> t.
4. Corsa nuova, Verilog modificato, stesso carico: calcola H'(t) allo stesso modo. d = primo ciclo in cui H'(t) è diverso da H(t). N = cicli totali.
5. Per ogni ciclo t > d: ALLINEATO se H'(t) è nella mappa della corsa vecchia, a qualunque ciclo. Riporta: d/N; percentuale di cicli ALLINEATI dopo d; tratto ALLINEATO più lungo; scarto in cicli più frequente.
Regola: almeno 2 modifiche con più del 50% di cicli ALLINEATI dopo d = VIVA; tutte sotto il 5% = MORTA; in mezzo = INCERTA.
```

Escluse perché già fatte nella simulazione RTL

* Un bit per core nella stessa parola (crittografia, bitslicing). È il meccanismo di ARMOR (agosto 2026), che allinea i nodi omonimi delle istanze di uno stesso modulo dentro un'unica parola.
* Più test insieme, calcolando solo le differenze (meteo, previsioni d'insieme). Esiste come Multiple Domain Concurrent Simulation e in un brevetto (US 8,156,457).
* Istruzioni fuse scoperte dal grafo (machine learning, tokenizzazione). Ci sono già in Manticore, per le catene di logica bit a bit.
* Il chip come prodotto di tensori (machine learning). La simulazione RTL riscritta come algebra di tensori ha già un nome, RTeAAL Sim (2026).

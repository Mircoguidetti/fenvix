# Pacchetti UVM, prima parte: risultati (24/12/2026)

**In breve.** Il banco a pacchetti funziona e vede le stesse cose di quello di oggi. Il traguardo è **4× il miglior Verilator, banco compreso** (scelto da Mirco il 24/12
alle 18:50 su una scheda del thread della tabella di marcia, a misura già finita); 2,45×, quello chiesto a questo lavoro, è il pareggio.

| Il nostro motore da solo | Fino a quanti agenti si arriva a 4× | Fino a quanti a 2,45× |
| --- | --- | --- |
| **5,5× Verilator** (l'obiettivo) | **22**, tutti quelli provati, contando il lavoro di UVM (caso peggiore 4,40×). Con la regola prudente scritta prima di misurare: per nessun numero di agenti è provato; con 22 il conto dà 3,55-4,14×, e nel caso peggiore no (3,08-3,35×) | **22**, anche con la regola prudente |
| 3× | mai, neanche con un banco a costo zero | 22 contando il lavoro di UVM, di poco (caso peggiore 2,50×). Con la regola prudente: per nessun numero di agenti è provato, e con 22 il caso peggiore è no |

**Perché due risposte.** La regola prudente conta anche un costo che nasce solo perché qui chip e UVM girano nello stesso programma. Con il chip nella FPGA non dovrebbe esserci, ma
la prova che manca è vederlo con il motore vero (sezione 6).

**Quanto costa il banco**, con 22 agenti, in µs per ciclo del chip: quello di oggi **56,9**; quello di oggi corretto 17,1; il lavoro di UVM con i pacchetti **0,8-1,8**, oppure 10,5
se si contano i risvegli che Verilator fa qui. Per arrivare a 4× con il motore a 5,5× UVM può costare **fino a 5,6 µs per ciclo**: circa 3 volte gli 1,8 misurati con l'orologio, ma
la metà dei 10,5 della regola prudente.

Piano: `PIANO.md`. Codice: `lab/rtl-fpga/uvm-packets/`. Tutto in Verilator, 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare i due banchi:** le tabelle delle sezioni 2 e 3. Le righe complete sono in `lab/rtl-fpga/uvm-packets/results/`.
- **Verificato, contando due volte:** i numeri della sezione 4, con due programmi che non hanno codice in comune (`analyze.py`,
  `analyze.sh`): costi, minimi e massimi, rumore, casi di mezzo e peggiori. Tornano a meno di 0,01, tranne il rumore e i casi peggiori che lo usano: lì si pescano numeri a caso, e i rapporti cambiano di 0,05 al massimo.
- **Verificato, con il nostro convertitore:** quanto è grande la logica nuova (sezione 5).
- **NON verificato:**
  - il banco attaccato al nostro motore, al guscio o alla FPGA: qui il "motore" del conto è un numero (3× o 5,5×), non una macchina che gira;
  - il costo del banco su lr10: è misurato sul 5×5 e portato su lr10 come stima, perché con lr10 acceso il banco sparisce nel rumore. C'è solo (a), da una corsa (sezione 2);
  - quanto la logica nuova rallenta davvero la FPGA: il conto usa il 15% in più, stimato;
  - un viaggio da 10 µs e la lettura di tutti gli anelli insieme: sono richieste al guscio, non misure;
  - i 107,87 µs per ciclo di Verilator su lr10: li ha riportati Parendi su **un'altra macchina** con 28 thread. Il banco è misurato qui.

## 1. Che cosa c'è adesso
- **Logica sintetizzabile** (`rtl/`): un `pk_tile` per core, un `pk_slave` per ognuno dei due bus. Ricostruisce le operazioni dai fili, fa a ogni
  ciclo i controlli di protocollo di oggi, risponde al chip e contiene la memoria da 128 KiB. Ferma il chip solo quando serve UVM.
- **UVM** (`uvm/`): scoreboard, modello e configurazione sono i file di oggi, **non cambiati**. Agenti nuovi con gli stessi nomi trasformano i pacchetti
  nelle stesse operazioni, e gli errori della logica negli stessi `UVM_ERROR`.
- **Parte C** (`tb/pk_host.cpp`): usa solo `svdpi.h`. Mette i pacchetti in fila per ciclo e poi nell'ordine di oggi.
- **Banco di oggi corretto** (`uvm/pk_fixed_pkg.sv`): lo stesso codice, che però dorme quando sulle porte non succede niente. Serve per non dare ai pacchetti un
  guadagno che non è loro. Nel conto il banco di Verilator è il più veloce fra i due, o i pacchetti stessi se costano meno.

## 2. Il banco a pacchetti vede le stesse cose
In ogni corsa si confrontano: ciclo finale, tutti i messaggi, il riassunto dei controlli e **la lista delle operazioni riga per riga, dati compresi**.

| Chip acceso in Verilator | Corse | Uguali |
| --- | --- | --- |
| 3×3, agenti 1, 2, 4, 8, semi 1-3 | 12 | **12** |
| 3×3 con i 7 guasti del chip, agenti 1, 2, 4, 8 | 28 | **28** (stessi errori; dove il banco di oggi non vede il guasto, non lo vede neanche il nuovo) |
| 5×5, agenti 14, 22, 24, semi 1-3 | 9 | **9** |
| lr10 (97 core), 22 agenti, seme 1, 316.253 cicli, 9.019 operazioni | 1 | **1** |

La corsa di lr10 usa il commit 3819439d, prima dell'ultima correzione (un avviso che si ripete, sezione 3), che in una corsa senza errori non entra in gioco. Su lr10 il lavoro di UVM,
con lo stesso orologio di (a), è **0,40 µs per ciclo**: una corsa sola, su una macchina di GitHub.

Nella misura della sezione 4, sulla registrazione lunga del 5×5 con 22 agenti: 57.863 operazioni, tutte uguali
(rifatto dai due revisori; la lista contiene dati del chip e quindi non è nel repository).

## 3. Trova gli stessi errori
Si prende una registrazione buona del 3×3, si rovina un messaggio e la si fa rileggere ai due banchi. Devono dare gli stessi errori, con stesso testo,
stesso agente, stesso ciclo e stesso ordine, le stesse operazioni e le stesse risposte al chip in tutti i cicli.

| Registrazione del 3×3 | Rovinate | Pacchetti uguali al banco di oggi | Diverse |
| --- | --- | --- | --- |
| 1 agente | 441 | **438** | 3: 2 sono la misura 7, 1 è `CAPACITY` |
| 8 agenti | 441 | **421** | 20: in 19 la prima differenza è l'errore `CAPACITY` (una tabella piena, detto dal banco stesso), 1 è la misura 7. Sono i limiti della sezione 8 |

- Sono 141 guasti scelti e 300 a caso. Con 1 agente due terzi dei guasti non danno nessun errore, perché i core non sono guardati: la prova che conta è quella con 8 agenti, dove
  quelli senza errori sono circa 1 su 8.
- **Scattano tutti i 44 controlli di protocollo**, le 5 età e le finestre del traffico, ognuno in almeno una prova uguale nei due banchi (`checks_seen.py`). Nessuno è rimasto fuori.
- La prima volta con 8 agenti una prova (`r173`) era diversa senza `CAPACITY`: l'avviso "richiesta aperta da troppo tempo" usciva una volta sola e non a ogni controllo mentre il test si svuota.
  Corretto; adesso è uguale.
- Quando esce `CAPACITY` i messaggi prima sono uguali, quelli dopo possono mancare. Con gli errori veri del chip (sezione 2) non è mai uscito.

## 4. Quanto costa il banco
Uscite registrate del 5×5 (22 core) rilette da file, una corsa alla volta, ordine bilanciato, 10 ripetizioni. µs per ciclo del chip: valore di mezzo e, fra
parentesi, il più basso e il più alto.

| Agenti | Banco di oggi | Banco di oggi corretto | Logica in Verilator (L) | UVM con i pacchetti: (a) orologio attorno al suo lavoro | (b) differenza fra due corse | (c) UVM da solo |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 19,8 [16,4-27,0] | 15,0 [12,2-23,4] | 1,4 [1,2-2,0] | 0,74 [0,56-0,99] | 7,7 [6,6-11,8] | 0,32 [0,31-0,57] |
| 4 | 31,2 [23,1-34,3] | 14,5 [12,5-23,8] | 3,4 [3,1-7,0] | 1,03 [0,83-1,18] | 9,8 [5,6-15,5] | 0,43 [0,41-0,47] |
| 8 | 33,5 [28,4-58,1] | 15,4 [13,6-23,7] | 7,4 [6,6-11,4] | 1,18 [0,92-1,36] | 9,8 [5,5-15,2] | 0,53 [0,50-0,71] |
| 14 | 43,4 [35,7-65,2] | 17,1 [13,8-28,8] | 14,1 [12,4-19,9] | 1,37 [1,05-1,70] | 8,2 [4,6-16,4] | 0,67 [0,62-0,81] |
| 22 | **56,9** [48,7-83,7] | 17,1 [13,8-26,6] | 21,9 [19,7-35,0] | **1,79** [1,37-2,27] | 10,5 [2,1-25,4] | **0,83** [0,79-0,86] |

- **Come si leggono.** Banco di oggi, corretto e logica: tempo in più rispetto alla stessa corsa senza banco. (a): solo il tempo che il computer lavora a chip fermo. (b): corsa
  con i pacchetti meno corsa con la sola logica. (c): tempo del programma con dentro solo UVM. Tutto il banco a pacchetti dentro Verilator, logica compresa, con 22 agenti costa 36 µs. (a) e (b) erano nel piano. **(c) è stata aggiunta dopo i primi risultati**,
  quando (a) e (b) non andavano d'accordo: per questo sta accanto alla regola del piano e non al suo posto.
- **Perché (b) è molto più alta.** Quando UVM sta nello stesso programma del chip, Verilator risveglia tutti i processi di UVM che aspettano a ogni passo del simulatore,
  anche se non hanno niente da fare. Due prove: con UVM nel programma ma spento il tempo torna quello della sola logica, e UVM da solo, con gli stessi pacchetti
  letti da un file, fa tutto il suo lavoro in 0,3-0,8 µs per ciclo. Con il chip nella FPGA quel costo non dovrebbe esserci, perché il clock del chip non è più in quel
  programma. **Non l'abbiamo ancora visto girare con la FPGA.**
- **Il banco di oggi corretto costa 15-17 µs**, molto meno dei 57 di oggi: una buona parte del peso è come è scritto quel banco, non UVM.
- **Il conto è severo con noi.** Anche Verilator può usare i pacchetti. Per questo nel numero basso di ogni riga della sezione 6 gli si mette il meno caro fra il banco corretto e i pacchetti con la logica
  a costo zero. Nel numero alto gli si mette il più veloce fra i 17 µs e i pacchetti con la logica misurata.
- **Rumore:** la prova a vuoto dà fino a 6,2 µs con 22 agenti (95° percentile). La macchina era ferma, tranne pochi secondi in una ripetizione.

## 5. Quanto pesa dentro il chip, e quanti viaggi
| Agenti | Operazioni in più | Rispetto a lr10 (2.416.819) | Rispetto al 5×5 (583.106) | Registri in più | Byte per ciclo, chip verso computer | Anelli da leggere a ogni viaggio |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2.072 | 0,09% | 0,4% | 186 | 2,9 | 1,0 |
| 4 | 4.226 | 0,17% | 0,7% | 424 | 3,4 | 4,0 |
| 8 | 8.507 | 0,35% | 1,5% | 900 | 4,4 | 10,2 |
| 14 | 14.927 | 0,62% | 2,6% | 1.614 | 5,9 | 20,0 |
| 22 | 23.488 | **0,97%** | 4,0% | 2.566 | 7,9 | 31,1 |

- Dal computer al chip: 0,35 byte per ciclo. Un viaggio ogni 1.136-1.200 cicli circa, cioè meno di 0,01 µs per ciclo se un viaggio costa 10 µs.
- La logica è stata convertita da sola e sommata a quella del chip (5×5 da `lr10-fnxir/risultati/conta-5x5.txt`, lr10 da `lr10-program/results/lr10-compile.txt`). Chip e logica **non** sono stati convertiti insieme, come diceva il piano.

## 6. Il conto: fino a quanti agenti si arriva a 2,45× e a 4×
`uvm_verdict.py`, copiato senza cambiarlo. Dà due numeri: il caso peggiore per noi e quello migliore. "Sì" vuol dire che anche il peggiore arriva a 2,45×.

| Agenti | Motore 5,5×: regola del piano (mezzo; peggiore) | Motore 3×: regola del piano (mezzo; peggiore) | Motore 3×, solo (a) (mezzo; peggiore) | Motore 3×, UVM da solo (mezzo; peggiore) |
| --- | --- | --- | --- | --- |
| 1 | **sì** 3,81-4,28; 3,78-4,23 | aperto 2,35-2,68; 2,34-2,66 | **sì** 2,58-3,00; 2,57-2,98 | **sì** 2,59-3,02; 2,58-3,01 |
| 4 | **sì** 3,63-4,11; 3,56-3,97 | aperto 2,30-2,64; 2,27-2,58 | **sì** 2,56-3,03; 2,56-3,03 | **sì** 2,59-3,07; 2,59-3,07 |
| 8 | **sì** 3,63-4,19; 3,52-3,94 | aperto 2,29-2,69; 2,26-2,58 | **sì** 2,55-3,13; 2,55-3,12 | **sì** 2,58-3,17; 2,57-3,16 |
| 14 | **sì** 3,75-4,49; 3,44-3,83 | aperto 2,33-2,83; 2,23-2,53 | **sì** 2,54-3,30; 2,53-3,23 | **sì** 2,57-3,35; 2,56-3,31 |
| 22 | **sì** 3,55-4,14; 3,08-3,35 | aperto 2,26-2,69; **no** 2,08-2,31 | **sì** 2,52-3,31; 2,50-3,18 | **sì** 2,55-3,39; 2,55-3,30 |

- **La lettura raggruppata serve davvero a 3×.** Se ogni anello pieno si legge con un viaggio suo, con 22 agenti il caso peggiore con (a) passa da 2,50 a 2,49. Se si leggono uno per uno
  anche i puntatori, i registri degli errori e le tabelle delle richieste aperte, scende a 2,415, sotto la soglia (conto del revisore esterno, `gstack/07`).

**Il traguardo a 4×**, con lo stesso conto (`analyze.py`, in fondo all'uscita):

| Motore | Regola del piano, 22 agenti (mezzo; peggiore) | Solo (a), 22 agenti (mezzo; peggiore) | 4× con tutti gli agenti da 1 a 22? | UVM può costare fino a |
| --- | --- | --- | --- | --- |
| 3× | 2,26-2,69; 2,08-2,31 | 2,52-3,31; 2,50-3,18 | **no**, mai | – |
| 5,5× | 3,55-4,14; 3,08-3,35 | 4,46-5,83; 4,40-5,56 | regola del piano: aperto con 1 agente, no nel caso peggiore da 4 in su. Solo (a) e UVM da solo: **sì** | 5,6 µs per ciclo |
| 7,8× (stima di oggi, bassa) | 4,45-5,13; 3,71-3,99 | 6,14-7,99; 6,00-7,55 | regola del piano: sì fino a 14, con 22 no nel caso peggiore. Solo (a): **sì** | 14,5 µs per ciclo |
| 10,5× (stima di oggi, alta) | 5,27-6,01; 4,25-4,51 | 7,99-10,35; 7,75-9,69 | **sì** con ogni metodo | 19 µs per ciclo |

- **Quanto pesa il banco.** Qui il banco di oggi è il 35% del tempo di Verilator con 22 agenti, e quello corretto il 14%. Un banco di un cliente può pesare di più: il limite da tenere d'occhio
  è l'ultima colonna, cioè quanto resta in UVM **dopo** i pacchetti.
- Le stime 7,8× e 10,5× vengono da `../obiettivo-uvm/COSTO-CLIENTE.md`, sezione 5, e valgono solo se passa la revisione il programma che manda i dati prima; senza, sono 5,2-6,9×.
  A 5,2× con 22 agenti il caso peggiore con (a) è ancora sopra 4× (4,18); con la regola prudente no (3,42-3,99×), e UVM può costare fino a 3,8 µs
  (conti dei revisori, `gstack/08` e `09`). VCS non è in questo conto: qui non l'abbiamo.
- **A 3× il margine su 2,45× è piccolo.** Regge solo se il costo in più visto in (b) sparisce davvero quando il chip è nella FPGA.
- **Come si chiude:** quando i pacchetti saranno attaccati al motore vero, si misura il programma di UVM da solo mentre il chip gira fuori. È già il passo dopo di questo
  lavoro, non uno in più. Se il motore supera 3× anche di poco il margine cresce.
- Tutto il conto parte dai 107,87 µs per ciclo di Verilator su lr10, che vengono da un'altra macchina.

## 7. Che cosa deve saper fare il guscio
1. "Vai avanti fino a N cicli **o fino a quando l'uscita `stop` è 1**", poi un colpo di `ack` alla ripartenza.
2. **Leggere tutti gli anelli in un viaggio solo**, con le memorie chiamate per nome. Oggi `fnxrt_read` ne legge una per volta.
3. Scrivere per nome, a chip fermo, le tabelle delle attese e di `a_ready`, e la memoria con il programma prima di partire.

Le stesse memorie si leggono e scrivono anche da una porta di `pk_logic`: 18.944 confronti, 0 sbagliati (`ports_test.sh`).

## 8. Limiti
- Richiesta su un bus di misura 7 (vietata, 128 byte): l'errore è giusto, ma il pacchetto porta 8 parole e non 16, e la memoria ripete le prime 8.
- Anelli e tabelle sono finiti: 16 operazioni per canale di un core, 8 `Probe` aperti, 64 richieste per bus. Il chip ne tiene aperte al massimo 16 per bus. Se si
  riempiono esce un `UVM_ERROR` con nome `CAPACITY`, mai un'operazione persa in silenzio.
- Un messaggio che non finisce mai si conta fino a 65.536 passaggi, oggi fino a 4 miliardi: servono 65.000 errori di fila per vedere la differenza.
- Il banco di oggi **corretto** è uguale a quello di oggi su tutte le uscite buone, che sono quelle della misura. Su 3 delle registrazioni rovinate no: dà un errore in più
  (`window_mem+0`, `mmio10`, `mem10`). Il piano voleva liste uguali sempre. I pacchetti in `window_mem+0` e `mmio10` sono uguali al banco di oggi.
- Il traffico è quello del nostro programma. Un test vero che usa di più la memoria manda più pacchetti.

## 9. Quanto manca
Stime mie, da rivedere dopo il primo attacco al motore.

| Pezzo | Stima del piano | Adesso |
| --- | --- | --- |
| questa parte | 15-30 ore | circa 4 ore di lavoro mio, prove comprese |
| attaccare i pacchetti al guscio e al motore | 20-40 ore | 20-40 ore, dopo la chiusura del guscio: servono i 3 punti della sezione 7 |
| prova su FPGA | 10-20 ore | uguale, in fase 4 |

## 10. Revisione
| Giro | gstack `review`, tutti gli specialisti | Revisore esterno nuovo | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1, codice | NON pulito: 0 critici, 1 alto, 2 medi, 2 bassi (`gstack/04`) | pulito: 0 critici, 0 alti, 3 medi, 2 bassi (`gstack/05`) | l'alto: lo script di confronto poteva stampare dati del chip nei log pubblici; ora stampa solo impronte. Corrette le richieste non allineate e gli script che davano per buona una corsa a metà |
| 2, codice, misura e risultati | **pulito**: 0 critici, 0 alti, 2 medi, 5 bassi (`gstack/06`) | **pulito**: 0 critici, 0 alti, 2 medi, 4 bassi (`gstack/07`) | il riassunto in alto, più chiaro sulla regola prudente; tre script più severi; minimi, massimi e casi peggiori contati due volte |
| 3, correzioni e conto a 4× | nel giro 4 | **pulito**: 0 critici, 0 alti, 1 medio, 3 bassi (`gstack/08`) | il riassunto a 5,5×, il limite di UVM a 10,5× (19 µs e non 17), che cosa misurano (a), (b) e (c) |
| 4, ultime correzioni | **pulito**: 0 critici, 0 alti, 0 medi, 2 bassi (`gstack/09`) | lo stesso, revisore nuovo che riceve solo file e domanda | due frasi, con il testo proposto dal revisore: il caso a 5,2× e quale banco si dà a Verilator |

Due giri di fila hanno trovato solo dettagli del testo, quindi non se ne fa un altro uguale (regola del 23/12). I numeri della frase a 5,2× li ho rifatti con un conto a parte.

**Da sapere:** nella storia pubblica di git, al commit 3819439d, il rapporto `gstack/05` contiene tre valori da 64 bit letti nelle corse del 3×3: due sono parole del nostro programma di prova, uno è un
dato scritto durante la corsa. Non c'è Verilog. Dal file sono stati tolti; dalla storia si tolgono solo riscrivendola con `--force`, che è vietato.

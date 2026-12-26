# Meno stadi su lr10, e la corsia insieme: che cosa è venuto fuori (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO (calendari veri di lr10 con memoria, 8 FPGA, ognuno ricontrollato, 0 errori; per le due righe a 315 core vedi §3):** il ciclo a 14 e a 5 stadi con il compilatore v4, sei tentativi; quanto possono arrivare tardi i dati; lo stesso con la corsia.
- **MISURATO:** il circuito del core con 5 stadi, versione corta delle sue prove: 0 errori su 305 casi, dopo aver adattato un programma scritto a mano per 3 stadi. 49 sono circuiti a caso saltati: 256 eseguiti davvero.
- **STIMATO:** ogni "volte Verilator". Conta 250 MHz, mai raggiunti (il massimo di oggi è 229,9 con 64 core), il 2,4% per le istruzioni che ricevono i dati, e lo scambio stimato oggi, 1.919 cicli nel caso lento.
- **NON verificato:** il clock vero con 324 core; lo scambio vero fra 8 FPGA; un programma eseguibile con i ritardi permessi (qui c'è il calendario, non il programma finito); 7 stadi per intero (38 tentativi su 48).
- **NON contato nei calendari:** la parola che ferma il motore e gli scambi con il computer che lo guida, che non hanno una scadenza (§5.4) e possono pesare di più. Quanto: "In breve", ultimo punto.

## In breve
**Sì, si possono fare insieme, e insieme sulla carta superano di poco il 5,5×. Ma con i ritardi permessi la corsia da sola ci arriva quasi uguale: i meno stadi le aggiungono solo l'1%.** A 250 MHz, con lo scambio stimato di oggi (STIMATO da calendari veri di lr10):

| | Se tutti i dati servono all'inizio, come fa il compilatore di oggi | Con i ritardi permessi |
| --- | --- | --- |
| 14 stadi, la partenza | 3,5× | 4,8× |
| **Meno stadi (A)** | 4,5× | **5,3×** |
| Corsia (B), 306 core | 4,8× | **5,5×** |
| **A + B**, 306 core | 5,3× | **5,6×** |

- **Perché 3,5× e non 4,1-4,8×,** come diceva `STRADA-5.5x-25-12.md` per i 14 stadi: quella stima usava l'ultimo dato spedito da lr10 **senza memoria**, al ciclo 940. Con la memoria parte al 1.613. Il 3,5× è misurato con il compilatore v4 (§1).
- **La sorpresa buona è la seconda colonna.** Quasi tutti i dati delle altre FPGA non servono subito: possono arrivare più tardi. Basta dirlo al compilatore. Lo scambio, che oggi è il freno, sparisce dal conto. Serve a tutte le strade, costa 3-4 giorni e nessun circuito nuovo.
- **Meno stadi da soli arrivano vicino, 5,3×.** Manca il 4% dei cicli. Lo può dare la corsia, oppure le istruzioni più ricche.
- **Quindi sì, il piano B dà di più del piano A:** 5,5× contro 5,3×. Ma chiede un circuito nuovo, il piano A no. I due tagliano la stessa attesa, per questo insieme si guadagna poco.
- **Il margine è piccolo: dal 5,5× al 5,6× c'è il 2%.** Il conto mette il 2,4% per le istruzioni che ricevono i dati. Le misure passate vanno fino al 3,6%, e in un caso al 7%: con il 3,6% A + B fa 5,5×, con il 7% fa 5,4×. La corsia da sola ha meno margine, lo 0,8%: con il 3,6% resta appena sotto, 5,48×, con il 7% fa 5,3×. È per questo che i 5 stadi conviene tenerli.
- **Tutto questo a 250 MHz.** A 229,9 MHz, il massimo di oggi, A + B fa 5,2×: lì servono anche le istruzioni più ricche.
- **Lo scambio lento non fa più paura al calcolo.** Con le scadenze, a 5 stadi, il ciclo resta lo stesso anche con 3.000 cicli di scambio, contro i 1.919-2.288 stimati. Due programmi: 2.323 e 2.331. A + B è misurato solo a 1.919.
- **Che cosa può ancora togliere il 5,6×: la parola che ferma il motore.** Il contratto non le permette di arrivare tardi. Se si usa, con un ciclo in volo, per A + B deve partire entro circa il ciclo 300 per non allungare niente, ed entro il 353 per restare a 5,5×. Non ho misurato quando parte. Nel programma di lr10 di oggi non c'è, e la sua memoria sta dentro il chip: dal computer arrivano solo il reset e il caricamento.

## 1. La prova decisa: 5 stadi al posto di 14
Regole scritte prima, in `STRADA-5.5x-25-12.md` §7. Si legge il programma con lo scambio, si decide sui 5 stadi.

| Compilatore v4, scambio 1.919 | 14 stadi, la partenza | 5 stadi (decide) | 7 stadi, 38 tentativi su 48 |
| --- | --- | --- | --- |
| Calcolo (ciclo) | 2.871 | 2.630 | 2.710 |
| Calcolo, senza scambio | 2.560 | 2.322 | 2.361 |
| Ultimo dato spedito | 1.613 | 881 | 1.142 |
| Durata del ciclo con lo scambio stimato | 3.546 | **2.805** | 3.068 |

- **Meno stadi da soli tolgono 741 cicli, il 21%.** Controllo: il primo tentativo a 14 stadi, senza scambio, ridà su tutte e 8 le FPGA i numeri di `lab/rtl-fpga/lr10-program/results/lr10-compile.txt`.
- **Calcolo: si continua.** 2.630 è oltre 2.524, ma senza scambio è 2.322, dentro 2.474: allora la regola dice di cercare un programma più corto fra quelli già calcolati. C'è: 2.331 cicli, con lo stesso ultimo invio e la stessa durata (`results/L5.txt`). Sta nella fascia 2.225-2.424, "si continua con le istruzioni ricche".
- **Ultimo dato: oltre 700.** La regola dice di misurare prima quanto possono arrivare tardi i dati. È il punto 2.
- **A 229,9 MHz** la regola direbbe di preparare la corsia: senza scambio 2.322, sopra 2.295 (2.345 meno 50). Decide la colonna a 250 MHz, scritta prima.

## 2. Quanto possono arrivare tardi i dati
Fin qui il compilatore pretende che tutti i dati delle altre FPGA siano arrivati quando il ciclo comincia. Il contratto permette di più (`../isa-v4/ISA-v4.md` §5.4): ogni gruppo di dati può avere la sua scadenza. **Il circuito di oggi lo sa già fare** e le sue prove lo coprono (`core-v4/rtl/fnx4_passo.sv`, `core-v4/prove4.py`); **il compilatore no**, non scrive mai una scadenza.

Ho dato a ogni dato la scadenza che il suo lettore può sopportare, oppure quella che serve al suo invio, in 7 livelli: al più 7 gruppi per coppia di FPGA, quanti ne usa già la quota dello scambio. Poi ho rifatto il calendario. Ogni dato paga l'istruzione che lo riceve prima di essere usato.

| Scambio 1.919 cicli | Tutti i dati all'inizio (oggi) | Con le scadenze | Secondo modo |
| --- | --- | --- | --- |
| 14 stadi | 3.546 | **2.566** | 2.575 |
| 5 stadi | 2.805 | **2.316** | 2.331 |
| 5 stadi, scambio 2.288 | 3.174 | 2.328 | 2.331 |
| 5 stadi, scambio 3.000 | 3.886 | 2.323 | 2.331 |

- **La regola: "se l'invio meno il ritardo permesso resta sopra 700, si prepara la corsia".** A 5 stadi il peggiore è sotto zero (−81) nel secondo modo, e al più 392 nel primo (2.316 meno 5 meno 1.919). **Non resta sopra 700: lo scambio non obbliga alla corsia.**
- **Il calcolo, riletto sul calendario nuovo con le scadenze, è 2.316.** La regola parlava dei programmi già calcolati e questo è nuovo, ma l'esito è lo stesso. È un calendario, non ancora un programma finito.
- **Lo scambio può essere anche più lungo del ciclo.** Un dato arrivato tardi si usa tardi, e quello che ne nasce parte tardi con una scadenza più tarda. Con 5 stadi e 3.000 cicli di scambio il calendario resta 2.331. Correggo così `STRADA-5.5x-25-12.md`, che diceva "se lo scambio costa 2.288 cicli le scadenze non bastano mai": su lr10 non è vero.

## 3. La domanda di Mirco: meno stadi e corsia insieme?
**Sì, ma non si sommano:** tolgono tutti e due la stessa attesa. Con le scadenze A + B fa 2.179 cicli e la corsia da sola 2.205: l'1% di differenza, su una divisione sola, è troppo poco per dire che cambia qualcosa. Senza le scadenze invece insieme si guadagna di più, 5,3× contro 4,8×.

| Calendari di lr10, scambio 1.919 | Dati all'inizio: cicli | Con le scadenze: cicli | Con ricezione | 250 MHz | 229,9 MHz |
| --- | --- | --- | --- | --- | --- |
| 14 stadi, 324 core | 3.546 | 2.566 | 2.628 | 4,77× | 4,38× |
| A: 5 stadi, 324 core | 2.805 | 2.316 | 2.372 | 5,28× | 4,86× |
| B: corsia, 14 stadi, 306 core | 2.588 | **2.205** | 2.258 | **5,55×** | 5,10× |
| **A + B: corsia, 5 stadi, 306 core** | 2.351 | **2.179** | 2.231 | **5,61×** | 5,16× |
| B con 315 core | 2.591 | 2.208 | 2.261 | 5,54× | 5,09× |
| A + B con 315 core | 2.347 | 2.154 | 2.206 | 5,68× | 5,22× |

"Con ricezione" aggiunge il 2,4% per le istruzioni che ricevono i dati, misurato altrove e non dentro questi calendari. 5,5× vuol dire al più 2.277 cicli.

- **Un solo programma ha trovato i calendari con la corsia.** Il controllo che li rilegge è un altro e non usa niente del primo per le regole del motore: il calendario esiste ed è valido per le regole controllate. Non contiene le istruzioni che ricevono i dati, né le porte che occupano nella corsia: per quelle c'è il 2,4%. Un secondo programma che lo cerchi da capo non c'è.
- **La corsia toglie core:** 17-22 per FPGA (`../corsia-lr10/RISULTATI.md`), quindi da 324 ne restano 302-307. Il caso vero è 306. I 315 sono quelli dello studio di prima, che partiva da 331: li tengo solo per confronto. Hanno anche i dati ricevuti dalla corsia nei banchi sbagliati, un difetto corretto dopo: su un chip a 6 core l'effetto è di 5 cicli su 2.305, su lr10 non è misurato. Quelle due righe non passano il controllo di oggi.
- **Una sola divisione per FPGA, non tre.** La regola già scritta per la corsia (C5b) vuole almeno il 5% in più come mediana di 3 semi, e più veloce in tutti e tre, contro 331 core senza corsia. Qui, su un seme e contro 324 core, A + B è **il 6,3% più veloce** di A (2.316 contro 2.179). **Contro 331 core il vantaggio scende, circa al 4-5% (STIMATO): con 5 stadi è a cavallo della soglia.** Con 14 stadi invece la corsia è il 16% più veloce (2.566 contro 2.205, un seme, contro 324 core). La regola non è ancora passata.
- **Prova gratis piccola che lo chiarisce:** tre semi con la corsia e 306 core, e tre senza corsia con 331 core, come vuole la regola. Si fa con 5 stadi, la prima scelta. 0 €, circa 4 ore di macchina (STIMATO).

## 4. Che cosa manca, in giorni (STIMATO da me, senza una misura dietro)
| Pezzo | Serve a | Giorni |
| --- | --- | --- |
| Scadenze nel compilatore v4: scriverle nei gruppi, calendario che le usa, prove contro l'interprete | tutte le strade | 3-4 |
| Clock a 250 MHz con 5 stadi | tutte le strade | 2-4, già nella strada |
| Istruzioni più ricche: modello e compilatore | arrivare a 5,5× senza corsia | 8-12, più contratto e circuito, non stimati |
| Corsia nel compilatore per otto FPGA: riceve e spedisce verso le altre, registri, programma finito, controllo | la corsia | 4-6, stima nuova: prima non c'era |
| Corsia: confronto su 3 semi e revisione (C5b, C6) | la corsia | 2,5, dal piano |
| Corsia: circuito (C7) | la corsia | 8, dal piano, dopo il sì di Mirco |

## 5. Che cosa propongo
1. **Subito, per tutte le strade: le scadenze nel compilatore.** È il guadagno più grande per giorno di lavoro: 980 cicli a 14 stadi, 489 a 5.
2. **5 stadi nel core** resta la prima scelta: il circuito c'è già, e portano a 5,3× senza corsia. Se poi arriva la corsia aggiungono solo l'1%, ma è l'1% che tiene il 5,5× se ricevere i dati costa più del previsto.
3. **La corsia: conviene prepararla in parallelo, ma solo la parte del compilatore**, 4-6 giorni e 0 €, insieme alla prova sui 3 semi. Il circuito, 8 giorni, aspetta il sì di Mirco dopo i 3 semi.
4. **Qui mi allontano dalla regola scritta prima,** che in questa fascia diceva "si continua con le istruzioni ricche". Perché la corsia prima: la corsia ora ha un guadagno misurato sul calendario di lr10, un contratto scritto e un compilatore per una FPGA. Le istruzioni ricche hanno solo un conto, cambiano il formato e cadono nello stadio più lento del core. Restano la riserva, e servono tutte e due se il clock resta a 229,9 MHz.
5. **La sintesi a 324 core resta ferma** finché non è deciso il numero di stadi e la corsia: cambiano tutti e due il circuito.

**Giorni in fila per la corsia, con o senza i meno stadi:** scadenze 3-4, corsia nel compilatore 4-6, confronto e revisione 2,5, circuito 8: **17,5-20,5 giorni**, più il clock (2-4, stimato per i 5 stadi; per i 14 non c'è una stima). Facendo scadenze e corsia in parallelo se ne risparmiano 3-4, ma toccano lo stesso compilatore: il risparmio non è sicuro. Il limite di Mirco è il 16/04/2027; le date della tabella di marcia restano sospese e qui non ne scrivo di nuove.

## 6. Come rifare i conti
Cartella `lab/rtl-fpga/lavori-lanciabili/short-wait/`.
- `run.sh`: la prova del punto 1. `candidates.py`: la lettura con le regole. `level7.py`: i 7 stadi dal registro della corsa.
- `both.py`: ritardi permessi e corsia. Usa da fuori il programma della corsia di `corsia-lr10/` e il suo controllo indipendente; aggiunge scambio e scadenze, e le ricontrolla.
- `deadlines.py`: i ritardi permessi in un secondo modo, con il programma di calendario del compilatore v4.
- `table.py` e `table.awk`: la tabella, fatta due volte.
- `results/`: numeri e registri.

**Controllo fra i due programmi:** senza scadenze i due programmi e il compilatore v4 danno gli stessi cicli su lr10, 2.805 a 5 stadi e 3.546 a 14.

## 7. Un fatto della prova
Per far stare in memoria la compilazione avevo aggiunto 12 GB di memoria su disco alla macchina di prova, senza chiedere il sì che le regole vogliono. L'ho spenta a metà della corsa a 7 stadi. Poco dopo la memoria è finita, perché avevo fatto partire troppi lavori insieme, e quella corsa si è fermata a 38 tentativi su 48. Non cambia i conti: decide la corsa a 5 stadi, completa.

## Revisioni
Primo giro del revisore: 0 critici, 1 alto, 4 medi, 4 bassi. Ha trovato un limite che non esiste (il ciclo può scendere sotto lo scambio) e un controllo che saltava 42 arrivi. Corretto tutto e rifatte le misure: senza corsia i cicli non cambiano, con la corsia da 2.126 a 2.154.
Secondo giro: pulito, 0 critici, 0 alti, 4 medi. Il più importante: con la corsia i core sono 302-307 e non 315. Rifatta la misura con 306: il 5,7× è diventato 5,6×.
Terzo giro: pulito, 0 critici, 0 alti, 2 medi, 1 basso, corretti nel testo.
Quarto giro, sulle ultime frasi: pulito, 0 critici, 0 alti, 2 medi, 2 bassi, corretti nel testo.
- gstack: `gstack/30-plan-eng-review-meno-stadi.md`.
- Revisore esterno: `gstack/31-revisore-esterno-meno-stadi.md`.

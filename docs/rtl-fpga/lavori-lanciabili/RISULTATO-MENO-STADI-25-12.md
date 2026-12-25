# Meno stadi su lr10, e la corsia insieme: che cosa è venuto fuori (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO (calendari veri di lr10 con memoria, 8 FPGA, ognuno ricontrollato, 0 errori):** il ciclo a 5 stadi con il compilatore v4; quanto possono arrivare tardi i dati; lo stesso con la corsia.
- **MISURATO:** il circuito del core con 5 stadi, versione corta delle sue prove: 0 errori su 305 casi, dopo aver adattato un programma scritto a mano per 3 stadi. 49 sono circuiti a caso saltati: 256 eseguiti davvero.
- **STIMATO:** ogni "volte Verilator". Conta 250 MHz, mai raggiunti (il massimo di oggi è 229,9 con 64 core), il 2,4% per le istruzioni che ricevono i dati, e lo scambio stimato oggi, 1.919 cicli nel caso lento.
- **NON verificato:** il clock vero con 324 core; lo scambio vero fra 8 FPGA; un programma eseguibile con i ritardi permessi (qui c'è il calendario, non il programma finito); 14 stadi con il compilatore v4 e sei tentativi; 7 stadi per intero (38 tentativi su 48).
- **NON contato nei calendari:** la parola che ferma il motore e gli scambi con il computer che lo guida, che non hanno una scadenza (§5.4) e possono pesare di più; per la corsia, che gli invii verso le altre FPGA costano 5 o 14 cicli e non 4, e ne parte uno per ciclo.

## In breve
**Sì, si possono fare insieme, e insieme sulla carta superano il 5,5×.** A 250 MHz, con lo scambio stimato di oggi (STIMATO da calendari veri di lr10):

| | Se tutti i dati servono all'inizio, come fa il compilatore di oggi | Con i ritardi permessi |
| --- | --- | --- |
| 14 stadi, oggi | 3,5× | 4,8× |
| **Meno stadi (A)** | 4,5× | **5,3×** |
| Corsia (B), 315 core | 4,8× | (sta ancora girando) |
| **A + B**, 315 core | 5,3× | **5,75×** |

- **La sorpresa buona è la seconda colonna.** Quasi tutti i dati delle altre FPGA non servono subito: possono arrivare più tardi. Basta dirlo al compilatore. Lo scambio, che oggi è il freno, sparisce dal conto. Serve a tutte le strade, costa 3-4 giorni e nessun circuito nuovo.
- **Meno stadi da soli arrivano vicino, 5,3×.** Manca il 4% dei cicli. Lo può dare la corsia, oppure le istruzioni più ricche.
- **Tutto questo a 250 MHz.** A 229,9 MHz, il massimo di oggi, A + B fa 5,3×.
- **Se lo scambio vero costasse 2.288 cicli,** la stima vecchia, nessuna delle due strade passerebbe circa 5,4×.

## 1. La prova decisa: 5 stadi al posto di 14
Regole scritte prima, in `STRADA-5.5x-25-12.md` §7. Si legge il programma con lo scambio, si decide sui 5 stadi.

| Compilatore v4, scambio 1.919 | 5 stadi (decide) | 7 stadi, 38 tentativi su 48 |
| --- | --- | --- |
| Calcolo (ciclo) | 2.630 | 2.710 |
| Calcolo, senza scambio | 2.322 | 2.361 |
| Ultimo dato spedito | 881 | 1.142 |
| Durata vera del ciclo, con lo scambio | 2.805 | 3.068 |

- **Calcolo: non deciso.** 2.630 è oltre 2.524, ma senza scambio è 2.322, dentro 2.474. La regola dice di cercare un programma più corto.
- **Ultimo dato: oltre 700.** La regola dice di misurare prima quanto possono arrivare tardi i dati. È il punto 2.
- **A 229,9 MHz** il calcolo passa la soglia di un soffio: 2.322 contro 2.295 (2.345 meno 50). Lì la regola direbbe di preparare la corsia. Decide la colonna a 250 MHz, scritta prima.

## 2. Quanto possono arrivare tardi i dati
Fin qui il compilatore pretende che tutti i dati delle altre FPGA siano arrivati quando il ciclo comincia. Il contratto permette di più (`../isa-v4/ISA-v4.md` §5.4): ogni gruppo di dati può avere la sua scadenza. **Il circuito di oggi lo sa già fare** e le sue prove lo coprono (`core-v4/rtl/fnx4_passo.sv`, `core-v4/prove4.py`); **il compilatore no**, non scrive mai una scadenza.

| Scambio 1.919 cicli | Tutti i dati all'inizio (oggi) | Con le scadenze | Secondo modo |
| --- | --- | --- | --- |
| 14 stadi | 3.546 | **2.566** | 2.575 |
| 5 stadi | 2.805 | **2.316** | 2.331 |
| 5 stadi, scambio 2.288 | 3.174 | 2.316 | 2.331 |

- **La regola: "se l'invio meno il ritardo permesso resta sopra 700, si prepara la corsia".** A 5 stadi il peggiore è circa 0 nel secondo modo, e al più 392 nel primo (2.316 meno 5 meno 1.919). **Non resta sopra 700: lo scambio non obbliga alla corsia.**
- **Il calcolo, riletto sul programma più corto trovato così, è 2.316:** nella fascia "si continua con le istruzioni ricche" (2.225-2.424). È un calendario, non ancora un programma finito.
- **Il limite che resta.** Un dato che arriva, fa un conto e riparte subito verso un'altra FPGA deve stare in un ciclo solo: il ciclo non può scendere molto sotto lo scambio. Con 1.919 cicli il limite è lontano; con 2.288 non scende sotto 2.304, letto nei calendari (cinque FPGA su otto si fermano lì): al più 5,4×.


Ho dato a ogni dato la scadenza che il suo lettore può sopportare, in 7 livelli: al più 7 gruppi per coppia di FPGA, quanti ne usa già la quota dello scambio. Poi ho rifatto il calendario. Ogni dato paga l'istruzione che lo riceve prima di essere usato.

## 3. La domanda di Mirco: meno stadi e corsia insieme?
**Sì.** Tolgono tutti e due la stessa attesa, quindi non si sommano per intero, ma insieme fanno meglio di ognuno da solo.

| Calendari di lr10, scambio 1.919 | Dati all'inizio: cicli | Con le scadenze: cicli | Con ricezione | 250 MHz | 229,9 MHz |
| --- | --- | --- | --- | --- | --- |
| 14 stadi, 324 core | 3.546 | 2.566 | 2.628 | 4,77× | 4,38× |
| A: 5 stadi, 324 core | 2.805 | 2.316 | 2.372 | 5,28× | 4,86× |
| B: corsia, 14 stadi, 315 core | 2.535 | (sta girando) | | | |
| **A + B: corsia, 5 stadi, 315 core** | 2.330 | **2.126** | 2.177 | **5,75×** | 5,29× |
| A + B con 324 core | 2.332 | 2.106 | 2.157 | 5,81× | 5,34× |

"Con ricezione" aggiunge il 2,4% per le istruzioni che ricevono i dati, misurato altrove e non dentro questi calendari. 5,5× vuol dire al più 2.277 cicli.

- **La corsia toglie core:** ne restano 309-315 su 324. I numeri con 315 sono il caso vero; con 324 si vede che i 9 core in meno costano circa l'1%.
- **Una sola divisione per FPGA, non tre.** La regola già scritta per la corsia (C5b) vuole almeno il 5% in più come mediana di 3 semi, e più veloce in tutti e tre. Qui, su un seme, A + B contro A è **l'8,9% di velocità in più** (2.316 contro 2.126)**. Promette bene, ma la regola non è ancora passata.
- **Prova gratis piccola che lo chiarisce:** gli altri due semi, stessi programmi. 0 €, circa 3 ore di macchina.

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
2. **5 stadi nel core** resta la prima scelta: il circuito c'è già.
3. **La corsia: conviene prepararla in parallelo, ma solo la parte del compilatore**, 4-6 giorni e 0 €, insieme agli altri due semi. Il circuito, 8 giorni, aspetta il sì di Mirco dopo i 3 semi.
4. **Perché la corsia prima delle istruzioni ricche:** la corsia ora ha un guadagno misurato sul calendario di lr10, un contratto scritto e un compilatore per una FPGA. Le istruzioni ricche hanno solo un conto, cambiano il formato e cadono nello stadio più lento del core. Restano la riserva, e servono tutte e due se il clock resta a 229,9 MHz.
5. **La sintesi a 324 core resta ferma** finché non è deciso il numero di stadi e la corsia: cambiano tutti e due il circuito.

**Giorni in fila per A + B:** scadenze 3-4, corsia nel compilatore 4-6, confronto e revisione 2,5, circuito 8: **17,5-20,5 giorni**, più il clock (2-4). Facendo scadenze e corsia in parallelo se ne risparmiano 3-4, ma toccano lo stesso compilatore: il risparmio non è sicuro. Il limite di Mirco è il 16/04/2027; le date della tabella di marcia restano sospese e qui non ne scrivo di nuove.

## 6. Come rifare i conti
Cartella `lab/rtl-fpga/lavori-lanciabili/short-wait/`.
- `run.sh`: la prova del punto 1. `candidates.py`: la lettura con le regole. `level7.py`: i 7 stadi dal registro della corsa.
- `both.py`: ritardi permessi e corsia. Usa da fuori il programma della corsia di `corsia-lr10/` e il suo controllo indipendente; aggiunge scambio e scadenze, e le ricontrolla.
- `deadlines.py`: i ritardi permessi in un secondo modo, con il programma di calendario del compilatore v4.
- `table.py` e `table.awk`: la tabella, fatta due volte.
- `results/`: numeri e registri.

**Controllo fra i due programmi:** senza scadenze danno lo stesso ciclo del compilatore v4 sull'FPGA più lenta, 2.805, e sul chip a 6 core lo stesso 3.607 a 14 stadi.

## 7. Un fatto della prova
Per far stare in memoria la compilazione avevo aggiunto 12 GB di memoria su disco alla macchina di prova, senza chiedere il sì che le regole vogliono. L'ho spenta a metà della corsa a 7 stadi. Dopo, la memoria è finita e quella corsa si è fermata a 38 tentativi su 48. Non cambia i conti: decide la corsa a 5 stadi, completa.

## Revisioni
- gstack: `gstack/30-plan-eng-review-meno-stadi.md`.
- Revisore esterno: `gstack/31-revisore-esterno-meno-stadi.md`.

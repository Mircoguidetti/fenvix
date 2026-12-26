# Somma di controllo sui pacchetti UVM: piano corto (25/12/2026)

**Che cosa si fa:** ogni anello di pacchetti porta una somma, con dentro il suo nome, calcolata quando il pacchetto viene scritto. Il programma che legge la rifà e si ferma se non torna.
Poi si rifanno i 128 guasti del collegamento e si misura quanto costa. Tutto nel modello, nel container, 0 €, zero macchine GitHub.

Incarico: `../lavori-lanciabili/CONTROLLO-25-12-sera.md` §2. Si scrive solo in `lab/rtl-fpga/uvm-ring-sum/` e `docs/rtl-fpga/uvm-ring-sum/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** il polinomio scelto è primitivo (conto con i fattori di 2^64−1); i punti del codice dove un pacchetto nasce (`uvm-packets/rtl/pk_tile.sv`, `pk_slave.sv`) e dove si legge (`uvm-attach/pk_attach.cpp`).
- **MISURATO, prova di fattibilità** (`rtl/convert.sh`, logica da sola): il convertitore la prende. Operazioni in più: 358 con 1 agente, 1.222 con 8, **3.238 con 22**, cioè lo 0,13% di lr10 (86-88 vengono dalle correzioni dei giri 2-4). Registri in più: 8, 32, 88. Due memorie in più.
- **NON verificato:** tutto il resto, cioè quanti guasti si vedono, i falsi allarmi, quanto rallenta UVM. Sono le prove della sezione 4.

## 1. Quale somma
Un **CRC a 64 bit** (polinomio x^64+x^4+x^3+x+1), tenuto in un registro per anello, che parte dal nome dell'anello e non riparte mai.
- **Vede sempre** (si dimostra, e lo rifà un programma), quando le parole che la testata dice di leggere restano le stesse: una parola di dati di un core sbagliata, in qualunque modo; bit sbagliati tutti entro 64 di fila dentro la stessa testata o la stessa parola con la sua maschera; due bit di dati sbagliati ovunque, anche in due pacchetti diversi; due parole di dati di un core scambiate di posto; la somma stessa rovinata; un anello intero, somma compresa, letto al posto di un altro dall'inizio della corsa.
- **Non vede con probabilità 1 su 2^64** (circa 1 su 18 miliardi di miliardi), se i dati sono come a caso: un pacchetto intero al posto di un altro; un anello intero scambiato a metà corsa; più parole sbagliate insieme; un bit sbagliato nei campi della testata che dicono quante parole ci sono (maschera, misura, operazione, indirizzo di un bus).
- **Esistono combinazioni fisse che non vede mai,** di almeno 3 bit in posti precisi: la più stretta sono 5 bit, distanti fino a 64 (è il polinomio stesso). Ogni somma a 64 bit ne ha.
- **Perché non una più semplice.** Una somma normale o uno XOR non vedono due parole scambiate. Un CRC che avanza di pochi bit per parola costa meno ma non vede certe coppie di bit in parole vicine.
- **Perché 64 bit.** I dati sono parole da 64, e il motore lavora a pezzi da 16: spostare di 32 è gratis, il resto sono pochi XOR. Se con 22 agenti il 4× non regge più per colpa della somma, si prova quella a 32 bit.

## 2. Dove si calcola
- **Anelli di un core (C e D):** la somma prende ogni parola nel ciclo in cui passa, e la testata all'ultima. Due registri: `run`, con dentro il messaggio in corso, e `sum`, che cambia solo quando il pacchetto è finito. Un messaggio che non lascia pacchetto non lascia traccia: il prossimo riparte da `sum`.
- **Anello dei due bus:** chi legge vede solo le richieste già risposte. Ogni richiesta ha quindi una somma sua, che aspetta nel suo posto (una memoria da 64 parole per bus) ed entra nella somma dell'anello quando arriva la risposta, insieme all'evento. Prima di ogni richiesta la somma dell'anello avanza di 1.024 bit, perché una richiesta è lunga fino a 736: così ogni bit ha un posto suo (corretto dopo il giro 2: avanzava di 128, e due bit sbagliati in due richieste vicine potevano annullarsi sempre).
- **Chi legge** riceve le somme nello stesso messaggio dei puntatori, quindi sono della stessa fermata: rifà il conto sui pacchetti letti e confronta **a ogni fermata**, anche se non ce ne sono di nuovi. Se non torna, `UVM_FATAL [LINK]` prima che UVM veda i pacchetti di quella fermata.
- **Ordine:** ogni testata e ogni parola con la sua maschera entra dal bit più alto al più basso, come sta in memoria (corretto dopo il giro 1: prima un gruppo di 13 bit poteva non vedersi).
- **Posto coperto prima di essere letto.** Un chip molto guasto può mandare più richieste dei posti che ci sono (errore 11, `CAPACITY`), o farne scrivere una sopra un'altra ancora da leggere perché ha sbagliato le risposte (errori 7 e 8). Lì chi legge trova un misto di due richieste, e la somma non torna anche se il collegamento è sano. Lo dice la logica, con un bit per bus (`mixed`): da quando chi legge è passato l'ultima volta, un posto è stato riscritto dopo la registrazione della sua risposta, o mentre si registrava. Se `mixed` è acceso e la somma di quella fermata non torna, si scrive nel log e quel bus non si confronta più. Lo stesso se in una fermata ci sono più di 64 risposte nuove: succede solo dopo almeno 128 richieste senza risposta, cioè dopo decine di errori 11. Non basta che lo dicano i puntatori: tutti i 64 posti devono avere un evento di dopo l'ultima fermata (corretto dopo i giri 6 e 7: puntatori vecchi venivano scusati). **In ogni altro caso resta `UVM_FATAL [LINK]`,** tranne il confine raro scritto in §5. (Corretto dopo i giri 1-4: prima lo ricostruiva chi legge, e restava sempre un caso rarissimo di falso allarme. Con un chip buono `mixed` non si accende mai, perché un posto si riusa solo dopo che è stato letto.)
- **Messaggi vietati più lunghi di 8 parole:** scrivono due volte gli stessi posti. Le loro parole non entrano nella somma, solo la testata: se no un errore del chip diventerebbe un falso allarme del collegamento. Per gli anelli dei core lo dice un bit in più nella testata (82 → 83 bit, stessi byte). Sul bus basta la misura 7.

## 3. Che cosa si riusa
Tutto il codice vecchio si estrae al commit df25dcc4 in una cartella fuori dal repository (`base.sh`), modello del motore compreso, e gli script di `uvm-attach` si lanciano da lì senza cambiarli. Copiati e cambiati: `pk_tile.sv`, `pk_slave.sv`, `pk_attach.cpp`, `attach_engine.cpp` (solo guasti nuovi), `link_faults.sh`, `chip.sh`, `build.sh`, `tb_attach.sv` (opzione `+RINGSUM`).

## 4. Prove
1. **La somma da sola** (`check_sum.py`): polinomio primitivo; le garanzie della sezione 1, rifatte.
2. **Falsi allarmi con ingressi a caso** (`sum_test`): `pk_logic` in Verilator riceve messaggi a caso, buoni e vietati, con fermate a caso; il lettore vero legge e controlla. Milioni di cicli, nessun allarme. In più 40 storie con un errore 11 e poi solo traffico buono, per i puntatori vecchi, e 2.002 storie, quasi tutte a caso, di un chip che riusa troppo presto un numero, fatte per riscrivere un posto prima della sua risposta. Il programma conta da solo, parola per parola, quali posti sono stati riscritti, e pretende che `mixed` dica lo stesso a ogni fermata. Contati: messaggi lunghi, richieste non allineate, risposte nello stesso ciclo, anelli pieni, fermate a metà di un messaggio, tabelle piene.
3. **Guasti a migliaia**, stesso programma: bit, parole, pacchetti, pacchetti di un altro anello con lo stesso ciclo, pacchetti del giro prima, un bit in due pacchetti diversi, somma, puntatore. Conta solo un guasto che cambia davvero qualcosa che si consegna; le parole dei messaggi vietati lunghi si contano a parte, come scoperte attese.
4. **I 128 guasti di `uvm-attach` §4**, con gli stessi comandi: tutti visti. Quelli nuovi, con e senza somma, per far vedere che senza passavano.
5. **Stessi errori di prima:** 12 corse buone del 3×3, 28 con i 7 guasti del chip, più le fermate (ogni ciclo, 1-37, 1-500, 1-200 con 1 agente). `check.sh` di prima, non cambiato. Una corsa con Verilator accanto a ogni ciclo, sul chip buono e su uno guasto.
6. **`taps_test`** di prima, con la logica nuova e il controllo della somma spento (i registri lì sono a caso).
7. **Costo.** Operazioni e registri con 1, 8 e 22 agenti (`convert.sh`), e quelli del 3×3 e 5×5 interi. Byte a ogni fermata. Tempo di UVM sul 5×5, 1, 8 e 22 agenti, 5 ripetizioni: **stesso programma, somma accesa e spenta, alternate**, un processore solo per UVM.
   **Regola scritta prima:** nel conto entrano le misure di `uvm-attach` §5 più la differenza misurata qui (mediana di acceso meno spento, per ripetizione; caso peggiore: la differenza più alta). **La differenza la paghiamo solo noi:** Verilator con i pacchetti non ha un collegamento da proteggere (corretto dopo il giro 1). Con lo stesso rapporto 1,768 fra le macchine. Se questa macchina è più lenta di quella di `uvm-attach`, la differenza viene più grande e il conto più prudente. Se è più veloce, si corregge con il rapporto dei tempi a somma spenta.
   La logica in più entra come operazioni nella formula di `table4.py`. Due programmi per il conto, come prima.
   Se con 22 agenti il numero basso a 5,5×, nel caso di mezzo o nel peggiore, scende sotto 4,00, si scrive in cima e si prova la somma a 32 bit.

## 5. Limiti che restano, già noti
- Un errore della logica prima che scriva il pacchetto: la somma prende il dato già sbagliato.
- Le parole dei messaggi vietati più lunghi di 8 e quello che si legge da un bus lasciato senza controllo (§2, posto coperto): arrivano a UVM senza somma. In tutti e due i casi UVM ha già dato l'errore del chip.
- Quello che non sta in un anello: registri di stato (errori, contatori, richieste aperte) e quello che UVM manda al chip. Li copre la somma di ogni messaggio, che sulla FPGA dovrà fare il guscio.
- Il margine sul 4× vale per la forma del motore di oggi: si rifà con quella nuova.
- lr10 intero resta fermo.
- Un messaggio intero di una fermata prima, puntatori e somme compresi, è coerente con se stesso: la somma dell'anello non lo vede, le risposte arrivano solo una fermata dopo. Tocca alla somma e al numero di ogni messaggio.
- Se in una fermata le risposte sono esattamente 64, dopo almeno 128 richieste senza risposta, e proprio lì il collegamento sbaglia un puntatore in più, il lettore dà la colpa al chip: riga nel log e bus lasciato (giro 8). Nessuna prova automatica copre questo confine.
- In una fermata con `mixed` acceso, un guasto del collegamento su quel bus si vede solo come riga nel log, e da lì quel bus non si controlla più. UVM ha già dato l'errore del chip.

## 6. Trappole
- Un programma compilato nuovo chiede `early_reads.py`. La memoria nuova delle somme dei bus la scrive solo il chip: se il compilatore la legge in anticipo non è un errore, ma lo script va guardato.
- Chip, programmi compilati e registrazioni restano fuori dal repository e dai log.

## 7. Revisione del piano
| Giro | Chi | Critici / alti / medi / bassi | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/01`) | **pulito**: 0 / 0 / 3 / 1 | il costo della somma lo paghiamo solo noi; tabella piena; parola "sempre" ristretta; limiti |
| 1 | revisore esterno nuovo (`gstack/02`) | NON pulito: 0 / 1 / 1 / 1 | l'alto: un gruppo di 13 bit vicini poteva non vedersi. Cambiato l'ordine in cui i pezzi entrano nella somma |
| 2-8, codice | `RISULTATI.md` §9 | | giro 2: la somma dei bus avanza di 1.024 bit per richiesta. Giri 2, 3 e 4: un falso allarme sempre più raro con un chip che sbaglia le risposte; al quarto si cambia metodo, lo dice la logica |

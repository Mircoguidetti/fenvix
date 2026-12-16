# Piano del modello C++ del motore (PROGETTO-fase2 T4) e della voce C (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12):** il modello Python di riferimento (`fase2/motore/modello_rif.py`, 508 righe) esegue i
  programmi un ciclo del core alla volta, con un dizionario per ogni effetto in volo; le sue prove sono
  `motore/test/test_modello.py` (27 prove) e `test_guasti.py` (67 guasti nel modello). M-GEN dopo C5: Rocket piccolo
  300 cicli in 14,8 s (circa 20 Vcycle/s), grande 100 cicli in 12,3 s (circa 8 Vcycle/s) (`risultati/m-gen.txt`). La
  prova contro Verilator della fase 1 dura 24.000 cicli: con il modello Python sarebbero circa 20 minuti sul piccolo e
  50 sul grande, e i chip a 64 core non si possono provare.
- **Verificato (MISURATO):** sulla macchina ci sono g++ 13.3 e clang++; 4 core, 15 GB.
- **Non verificato (STIMATO, da misurare nel passo):** la velocità del modello C++ (obiettivo sotto).
- **Voce C (calendario con priorità alla rete):** la soglia della catena (sezione 5 di `COMPILATORE.md`: "VCPL più del 30%
  sopra il cammino × L") dopo C5 è appena passata sul Rocket piccolo (1.531 / 1.162 = 1,318, MISURATO) e non sul
  grande (1.847 / 1.652 = 1,118, MISURATO). Decisione sotto, sezione 4.

## 1. Cosa fa
Esegue gli stessi programmi del modello Python (stesso file `.fnxp.json` + `.fnxp.bin`, ISA §8) con la stessa
semantica e le stesse regole strette (ISA §2 punto 5), e dà lo stesso stato a ogni Vcycle; molto più veloce, così si
possono fare i 24.000 cicli dei Rocket, i chip a 64 core (T6) e il test del debug (T10).

## 2. Come è fatto (`lab/rtl-fpga/fase2/modello/`)
- **Il caricamento resta in Python.** `modello_rif.Programma` legge il JSON e il binario, decodifica le istruzioni
  con `isa.py` e fa tutti i controlli del documento (un solo punto per la codifica e per il formato: il C++ non
  rilegge JSON, che senza librerie esterne vorrebbe un lettore scritto a mano). `modello/esporta.py` scrive da un
  `Programma` già controllato un file nostro, piatto (`.fnxm`): parametri, tabelle, valori iniziali, la lista delle
  emissioni ordinate per ciclo (core, operazione, campi già decodificati), le mappe di ingressi, registri, uscite,
  memorie e scambi. Strumenti esterni: solo g++ di sistema (regola del progetto), e `ctypes` della libreria standard
  di Python.
- **Il C++** (`modello/motore.cpp`, circa 600 righe STIMATO) è una libreria condivisa (`libmotore.so`) con poche
  funzioni C: carica, scrivi un ingresso, un Vcycle, leggi una parola di registro, di uscita e di memoria, ultimo
  errore, un hash dello stato. `modello/veloce.py` la avvolge con la stessa interfaccia di `modello_rif`
  (`Programma`, `Macchina` con `scrivi_ingressi` e `vcycle` che dà lo stesso dizionario dello stato, `ErroreModello`
  con lo stesso testo per lo stesso errore), così le prove esistenti girano su tutti e due cambiando solo il modulo.
  Un programma a riga di comando (`modello/corri`) fa le corse lunghe senza Python per ciclo: ingressi da una tabella
  per ciclo (i Rocket hanno solo `reset`), hash dello stato a ogni ciclo e fotografia completa ai cicli chiesti.
- **Esecuzione veloce, controlli uguali.** Le regole che non dipendono dai dati (letture in volo, un effetto in volo per
  registro, collisioni sui collegamenti e sulle porte di arrivo, effetti dopo VCPL) dipendono solo dal programma
  statico: il C++ le controlla una volta al caricamento con un suo codice (non quello Python), con la stessa
  definizione di ISA §2 e §4. Con queste regole vere, applicare le scritture di un ciclo alla fine di quel ciclo dà lo
  stesso risultato del ritardo di L cicli: chi legge prima di t + L o legge al ciclo t (valore vecchio, giusto) o
  sarebbe un errore già trovato. Le regole che dipendono dai dati restano a ogni Vcycle: indirizzo di memoria ≥ W,
  `LLD` di un indirizzo con un `LST` in volo (finestra per indirizzo), caselle di `XSEND`, bit sopra la larghezza
  negli stati per nome, copie uguali al padrone dopo lo scambio. Questa equivalenza è la parte da provare di più
  (sezione 3).
- **Fra FPGA (F > 1):** `XSEND` e la consegna fra due Vcycle come nel modello Python (T7 li userà).

## 3. Prove (regola del progetto: nessuna prova senza un errore che prenderebbe)
1. `motore/test/test_modello.py` (27 prove) gira due volte: con `modello_rif` e con `veloce`. Stesso stato, stessi
   errori con lo stesso testo.
2. `motore/test/test_guasti.py` resta per il modello Python; in più `modello/test/test_guasti_cpp.py`: guasti messi
   apposta nel sorgente C++ (ricompilato per ogni guasto in una cartella a parte): per ogni regola stretta e per ogni
   operazione almeno un guasto, tutti presi dalle prove del punto 1 o 3.
3. Equivalenza con il modello Python su programmi veri: i circuiti a caso di `compilatore/test/test_compila.py` e i
   casi della fase 1 (`test_compila_fase1.py`) eseguiti in tutti e due i modelli, stato uguale a ogni Vcycle; in più
   programmi scritti apposta per la scorciatoia della sezione 2 (letture al ciclo di emissione, a t + L esatto, `SEND`
   letti all'arrivo, `LST`/`LLD` vicini, `NOP` lunghi).
4. Rocket piccolo e grande (M-GEN): 300 e 100 cicli uguali al modello Python a ogni Vcycle (hash e stato), poi 24.000
   cicli con `corri` contro l'interprete della fase 1 a campione (stato completo ogni 1.000 cicli) e il segno di fine
   del programma di prova (la prova completa contro Verilator è il passo dopo, T5).
5. **Velocità (MISURATO nel passo, numero con etichetta):** Vcycle al secondo e istruzioni del core al secondo su
   Rocket piccolo e grande. Obiettivo (STIMATO): almeno 100 volte il modello Python (2.000 Vcycle/s sul piccolo); il
   numero non entra nell'efficienza (T8 usa il VCPL, non la velocità del modello).

## 4. Voce C: rimandata (*deciso da Claude, da rivedere*)
Il calendario con priorità alla rete toglierebbe al più una parte dei 369 cicli sopra il cammino × L del piccolo
(MISURATO: 1.531 − 1.162), circa il 24% del VCPL; sul grande la soglia non scatta. È un miglioramento del numero, non
della correttezza, e la catena lo mette dopo il resto: si fa dopo T4-T10, quando T8 dirà se l'efficienza ammessa è
raggiunta; se T8 mostra che serve, si fa prima di chiudere la fase. Contro: il numero di T8 esce con il calendario di
oggi (scritto come tale).

## 5. Stima (ritmo misurato) e catena
- Stima: circa 4 h (esportazione 0,5 h; C++ e controlli statici 1,5 h; involucro e prove doppie 1 h; guasti C++ e
  Rocket 1 h), più le revisioni. Base: C5 (circa 250 righe con prove e 5 giri di revisione) 152 min (REGISTRO riga
  55). Fascia per la regola: 2-8 h.
- B: se l'equivalenza della scorciatoia (sezione 2) non regge in un caso, il C++ tiene gli effetti in volo come il
  modello Python (una coda per ciclo): più lento, stessa semantica, +1 h.
- C: se il C++ resta sotto 100 volte il Python, si misura dove va il tempo (callgrind di valgrind, già sulla macchina: `/usr/bin/valgrind`, perf no, MISURATO;
  altrimenti contatori nel codice) e si rifà il ciclo interno, +2 h.
- D: se `ctypes` per ciclo è troppo lento per le prove, le prove lunghe passano da `corri` con il confronto sugli hash.
Tutte a 0 €.

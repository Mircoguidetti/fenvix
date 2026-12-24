# Piano: un programma vero dentro lr10 (24/12/2026)

Lavoro 1 di `../lavori-lanciabili/LAVORI-24-12.md` §1. A 0 €. Codice in `lab/rtl-fpga/lr10-program/`, documenti qui. Nient'altro cambia.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

## 1. Obiettivo
lr10 (`BigRocket10x10CoreMeshConfig`) con la sua memoria da 64 KiB e chi risponde sul bus mmio dentro il motore, acceso dal reset, esegue `mt-mm` nel modello dell'ISA v2 su 8 FPGA e fa **a ogni ciclo** le stesse uscite di Verilator, fino a "test finito".

## 2. Che cosa si costruisce
1. **Conta dei cicli** (`count_cycles.sh`): il Verilog di Parendi com'è, con la memoria portata da 128 a 64 KiB (`n4-memoria/a4/prepara_a4.sh`, non cambiato), in Verilator 5.054 con le opzioni di `corsa_a4.sh`; programmi `mt-mm_2` e `mt-mm_4`. `mt-mm_32` (451.524) è già misurato e non si rifà.
2. **Il chip da convertire** (`harness.py`): dal Verilog di Parendi al commit fissato scrive `FnxTop`, che contiene `TestHarness` com'è (ChipTop, memoria, mmio, sincronizzatori del reset) con queste sole modifiche, ognuna una sostituzione esatta che si ferma se il testo non è quello atteso:
   - `SimRAMLoadHex`: 8.192 voci da 64 bit, senza `$readmemh`, con una **porta di carico** (`load_en`, `load_addr`, `load_data`);
   - `SimMMIOToHostSnooper`: senza stampe e senza `$finish`; escono `test_done` (la stessa condizione della stampa), `test_value` (il valore scritto: 1 = "Test passed") e `mmio_unexpected` (l'altra stampa);
   - i fili per portare questi segnali in cima, e in cima anche tutti i segnali dei due bus, nei due versi;
   - i tre file con reset asincrono resi sincroni, `plusarg_reader` sostituito, stampe e controlli spenti: come `lr10-fnxir/prepara.sh`.
   Se `ChipTop` non si converte (il clock ci passa attraverso), `FnxTop` collega `DigitalTop` direttamente al clock, con il reset che il chip si fa da solo; si scrive quale strada è stata usata.
3. **Conversione** con `lr10-fnxir/converti_lr10.py` e il codice fissato a 8581e1fc; poi compilatore v4 letto ad a5e90ee0 (`git archive`, fuori dal repository), N 4, 8 FPGA: 3x3 con 6x6 core per FPGA, seme 1; lr10 con 18x18, seme 1. Il 3x3 si compila con `--tieni-stato-morto`, così si confronta tutto lo stato. Per lr10 si scrive quanti registri e memorie il compilatore toglie perché non arrivano a nessuna uscita.
4. **Corsa nel modello** (`run_model.cpp`): include `fase3/modello/motore.cpp` com'è. Carico, reset, corsa senza ingressi, un file con le uscite di ogni ciclo, stato salvato e ripreso (le corse lunghe si spezzano), conto di quanti registri e memorie cambiano.
5. **Corsa in Verilator** (`run_verilator.cpp`): lo stesso Verilog `FnxTop` che si converte, stessi ingressi, stesso file di uscite. `--x-assign 0 --x-initial 0`: lo stato parte da 0 come nel FNX-IR.
6. **Confronto** (`compare.py`): i due file ciclo per ciclo e uscita per uscita; il primo ciclo diverso si stampa. Fallisce anche se i file sono lunghi diversi, se mancano uscite, se `test_done` non arriva o se le uscite non cambiano mai. Le uscite si leggono nello stesso punto nei due lati: ingressi del ciclo k, uscite del ciclo k, poi il fronte.

Lo stato salvato porta l'impronta del programma compilato: riprenderlo con un altro programma è un errore.

### Il programma entra dalla porta di carico
Per contratto le memorie partono a 0 e l'host scrive solo registri fra un ciclo e l'altro (`ISA.md` §2 e §6). La porta di carico è quindi il modo che funziona anche sulla FPGA vera, senza cambiare i contratti. Si caricano solo le voci diverse da 0 (378 per `mt-mm_2`, 392 per `mt-mm_4`, 1.835 per `mt-mm_32`), una per ciclo, con il reset alto; poi il reset scende.
**Controllo:** il programma deve finire dopo lo stesso numero di cicli dalla discesa del reset che con il Verilog originale e `$readmemh`. Se non è così si cerca il motivo prima di andare avanti.

## 3. Prove che chiudono
| # | Prova | Passa se |
| --- | --- | --- |
| R1 | Conta dei cicli su lr10, Verilog originale | "Test passed" con `mt-mm_2` e `mt-mm_4`; tempo e memoria scritti |
| R2 | Il chip convertito contro il Verilog originale, 3x3 e lr10 | dalla discesa del reset: tutti i segnali dei due bus uguali a ogni ciclo, stesso ciclo di fine, valore 1. Si scrive quante volte il programma legge e scrive la memoria |
| R3 | 3x3, `mt-mm_2` dal reset alla fine, 8 FPGA | uscite uguali a Verilator a ogni ciclo; alla fine uguali tutti i registri e le memorie, per nome |
| R4 | lr10 intero, 8 FPGA, `mt-mm_2` dal reset a "test finito" | uscite uguali a Verilator a ogni ciclo. Se la velocità misurata non lo permette in un giorno, N cicli dal reset, con N scritto **qui** prima della corsa, e si dichiara che la prova non è intera |
| R5 | `mt-mm_32` su lr10 | la corsa intera se la velocità lo permette in un giorno (copre tutte le finestre); se no finestre da stati salvati da Verilator, compresa l'ultima fino al ciclo 451.524. Con le finestre: almeno 3 (la prima scrittura in memoria, una in mezzo, l'ultima), lunghe almeno 200 cicli l'una, uguali in uscite e stato. Se non si fa né l'una né l'altra cosa, la prova 3 del lavoro resta **aperta** e si scrive così. Si scrive quanti cicli sono coperti e quanti no. Si decide dopo R4: le finestre chiedono uno stato di lr10 intero letto per nome da Verilator, mai provato su un chip così grande |
| R6 | Guasti messi apposta | un'istruzione cambiata nel programma compilato, una voce del programma caricato cambiata (una che il core 0 legge) e un'operazione del chip cambiata: il confronto si ferma e dice dove. Un guasto che non si vede si scrive. Si scrive quanti registri e memorie cambiano davvero in R3 e R4 |
| R7 | gstack e revisore esterno | zero critici e alti |

Se il modello va più in fretta con un ciclo riscritto (per esempio una FPGA per thread), quella versione vale solo se lo stato intero è uguale a quello di `motore.cpp` sugli stessi cicli, all'inizio, in mezzo e alla fine di ogni corsa, e lo si scrive. (Per le corse lunghe: dagli stati salvati, gli stessi cicli con tutti e due i motori.)

## 4. Misure da fare prima di R4 e R5
Tempo e memoria di: Verilator su lr10 (R1), conversione, compilazione, caricamento e cicli al secondo del modello su lr10. Da qui si fissa N.

**Fatto il 24/12, prima delle corse:** il modello su lr10 fa da 31 a 146 cicli al secondo (dipende da che cos'altro gira). Quindi N non serve: `mt-mm_2` (16.271 cicli) e `mt-mm_32` (451.521 cicli) si corrono **interi** e si confrontano tutti i cicli. Le finestre di R5 non si fanno.

## 5. Limiti già noti
- Lavora solo il core 0; gli altri 96 stanno fermi su un salto (`../n4-memoria/N4-MEMORIA.md`). La prova dice poco di loro e della rete: quelli li muove la prova da stati a caso già fatta, su un lr10 quasi uguale ma non su questo programma compilato.
- Il modello non è una FPGA: niente clock, trasporto o velocità vera.
- `mt-mm_2` e `mt-mm_4` leggono la memoria da 64 KiB ma non la scrivono mai dopo il carico (0 scritture sul 3x3): le scritture del programma le prova solo `mt-mm_32` (80 sul 3x3).
- circt-verilog scrive le memorie con gli indici al contrario: il confronto dello stato ne tiene conto (`fase1`, classe `Mappa`).
- Reset sincrono al posto di asincrono, stampe e `$fatal` spenti, `mmio_unexpected` al posto della stampa.
- Il compilatore ad a5e90ee0 può rifiutare chip validi con memorie grandi. La memoria nuova occupa da sola tutti i 64 KiB di un core. Se non sta, si passa al commit che chiude quel giro, e si scrive.

## 6. Fuori
Stampe e `$finish` nel motore, memorie riempite da file, cambi a compilatore, convertitore o contratti, misura di velocità contro Verilator (lavoro 2), forma finale (L1).

## 7. Regole
File scaricati, FNX-IR, programmi compilati e tracce restano in `/tmp/lr10p`. Nel repository: script, log e impronte. Memoria sotto 12 GB.

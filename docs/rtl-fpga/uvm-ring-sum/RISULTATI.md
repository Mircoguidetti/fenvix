# Somma di controllo sui pacchetti UVM: risultati (26/12/2026)

TESTA_DA_SCRIVERE

Piano: `PIANO.md`. Codice: `lab/rtl-fpga/uvm-ring-sum/`. Tutto nel container, 0 €, nessuna macchina GitHub.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui:** le prove delle sezioni 2, 3 e 4, operazioni, byte e tempi della sezione 5. Le righe complete, solo conteggi e impronte, sono in `lab/rtl-fpga/uvm-ring-sum/results/`.
- **DIMOSTRATO con un conto, rifatto da un programma** (`check_sum.py`): le garanzie della sezione 2.
- **Calcolato due volte:** il margine sul 4×, con due programmi senza codice in comune (`cost4.py`, `cost4.sh`), uguali.
- **RIPORTATO dal repository:** il costo di UVM e il rapporto 1,768 fra le macchine (`../uvm-attach/RISULTATI.md` §5), il costo del banco e della logica (`../uvm-packets/RISULTATI.md`), Verilator su lr10 a 19,96 kHz.
- **NON verificato:**
  - **che il prodotto arrivi a 4×:** il motore qui è un modello. Il margine vale per la forma del motore di oggi e si rifà con quella nuova;
  - il guscio e la FPGA vera, e quanto spazio e quanto clock prende la somma lì;
  - lr10 intero (97 core), che resta fermo.

## 1. Che cosa c'è di nuovo
- **Nel chip, accanto a ogni anello:** un CRC a 64 bit, che parte dal nome dell'anello e non riparte mai. Prende ogni parola quando passa e la testata quando il pacchetto è finito.
- **In chi legge** (`pk_attach.cpp`): rifà il conto sui pacchetti letti e lo confronta **a ogni fermata**, anche senza pacchetti nuovi. Se non torna, `UVM_FATAL [LINK]` prima che UVM veda i pacchetti di quella fermata.
- Un registro in più per anello esce con i puntatori. Nessun viaggio in più.

## 2. Che cosa vede la somma, e che cosa no
| Guasto | Si vede? |
| --- | --- |
| una parola di dati di un core sbagliata, in qualunque modo | **sempre** |
| bit sbagliati tutti entro 64 di fila, nella stessa testata o nella stessa parola con la sua maschera | **sempre** * |
| due bit di dati sbagliati, ovunque | **sempre** |
| due parole di dati di un core scambiate di posto | **sempre** |
| la somma stessa rovinata | **sempre** |
| un anello intero, somma compresa, al posto di un altro | **sempre** |
| un pacchetto intero al posto di un altro; più parole sbagliate insieme; un bit sbagliato nei campi che dicono quante parole ci sono | non visto **1 volta su 2^64**, circa 1 su 18 miliardi di miliardi, se i dati sono come a caso |
| certe combinazioni fisse di bit: la più corta sono 5 bit in posti precisi, su 65 di fila | **mai**. Ogni somma a 64 bit ne ha |

\* Quando le parole che la testata dice di leggere restano le stesse; se cambiano, vale la riga da 1 su 2^64.

**Restano fuori dalla somma:**
- un errore della logica **prima** che scriva il pacchetto: la somma prende il dato già sbagliato;
- le parole dei messaggi vietati più lunghi di 8 parole, e quello che si legge da un bus dopo l'errore `CAPACITY`. In tutti e due i casi UVM ha già dato l'errore del chip, e per il secondo una riga nel log lo dice;
- i registri di stato e quello che UVM manda al chip: li copre la somma di ogni messaggio, che sulla FPGA dovrà fare il guscio.

## 3. Guasti messi apposta
**Nel programma del motore, chip a 6 core, 8 agenti:**

TABELLA_GUASTI

**Nella logica da sola, con traffico a caso** (`sum_test`): CAMPAGNA

**La prova sa fallire:** 9 sbagli messi apposta nella somma (nome tolto, ordine tolto, maschera o dati saltati, messaggio non chiuso, risposta nello stesso ciclo, messaggi lunghi, tabella piena), 9 trovati (`sum_mutants.sh`).

## 4. Nessun falso allarme
TABELLA_FALSI

## 5. Quanto costa
COSTO

## 6. Il margine sul 4×
MARGINE

## 7. Limiti
- Il margine è **provvisorio**: vale per il motore di oggi, che è un modello, e somma tempi di macchine diverse (`../uvm-attach/RISULTATI.md` §6).
- Il conto di operazioni è quello del convertitore: spazio e clock sulla FPGA si vedranno solo con una sintesi.
- I guasti nel programma del motore sono provati sul chip a 6 core. Su quello a 22 ci sono le corse buone e le misure.
- Il chip non ha licenza: Verilog, programmi compilati e registrazioni non sono nel repository.

## 8. Che cosa resta
- **Il guscio vero** deve portare a UVM anche le somme, nello stesso messaggio dei puntatori. La richiesta si aggiunge a quelle di `../uvm-attach/RISULTATI.md` §9.
- **Con la forma nuova del motore** si rifà il margine: `cost4.py` con i numeri nuovi. Prove dei guasti e falsi allarmi restano buone.

## 9. Revisione
REVISIONE

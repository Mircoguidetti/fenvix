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
- Una somma in più per anello, e un bit per bus, escono con i puntatori. Nessun viaggio in più.

## 2. Che cosa vede la somma, e che cosa no
| Guasto | Si vede? |
| --- | --- |
| una parola di dati di un core sbagliata, in qualunque modo | **sempre** |
| bit sbagliati tutti entro 64 di fila, nella stessa testata o nella stessa parola con la sua maschera | **sempre** * |
| due bit di dati sbagliati, ovunque, anche in due pacchetti diversi | **sempre** |
| due parole di dati di un core scambiate di posto | **sempre** |
| la somma stessa rovinata | **sempre** |
| un anello intero, somma compresa, al posto di un altro dall'inizio della corsa | **sempre** |
| un pacchetto intero al posto di un altro; un anello intero scambiato a metà corsa; più parole sbagliate insieme; un bit sbagliato nei campi che dicono quante parole ci sono | non visto **1 volta su 2^64**, circa 1 su 18 miliardi di miliardi, se i dati sono come a caso |
| certe combinazioni fisse di almeno 3 bit in posti precisi: la più stretta sono 5 bit su 65 di fila | **mai**. Ogni somma a 64 bit ne ha |

\* Quando le parole che la testata dice di leggere restano le stesse; se cambiano, vale la riga da 1 su 2^64.

**Restano fuori dalla somma:**
- un errore della logica **prima** che scriva il pacchetto: la somma prende il dato già sbagliato;
- le parole dei messaggi vietati più lunghi di 8 parole: UVM ha già dato l'errore del chip;
- un bus dove il chip, molto guasto, ha coperto una richiesta ancora da leggere. Lì chi legge trova un misto di due richieste anche con il collegamento sano. Lo dice la logica con un bit (`mixed`): se in quella fermata la somma non torna, il log lo scrive e quel bus non si controlla più. UVM ha già dato l'errore del chip;
- un messaggio intero di una fermata prima, coerente con se stesso: le risposte arrivano solo una fermata dopo. Tocca alla somma e al numero di ogni messaggio;
- i registri di stato e quello che UVM manda al chip: li copre la somma di ogni messaggio, che sulla FPGA dovrà fare il guscio.

## 3. Guasti messi apposta
**Nel programma del motore, chip a 6 core, 8 agenti:**

| | Provati | Visti senza somma | Visti con la somma |
| --- | --- | --- | --- |
| i 128 guasti di `../uvm-attach/RISULTATI.md` §4 | 128 | 104 | **128** |
| guasti nuovi: parole scambiate, pacchetto di un altro anello con lo stesso ciclo, pacchetto del giro prima | 70 | 20 | **70** |
| guasti nuovi: la somma stessa rovinata | 25 | non esiste | **25** |

- I 24 che prima passavano si vedono tutti, e tutti grazie alla somma. Altri 16 li vede ora la somma, prima degli altri controlli.
- Dei 50 guasti nuovi che senza somma passano, 45 davano errori UVM che **incolpavano il chip**, 5 non dicevano niente.
- Alcune righe ripetono lo stesso pacchetto: i guasti diversi sono 125 su 128 e 89 su 95.

**Nella logica da sola, con traffico a caso** (`sum_test`): 12 corse, 36 milioni di cicli, **480.000 guasti di 18 specie: nessuno perso**. Circa 118.000 non cambiano niente per UVM (per esempio un byte che la maschera dice di non leggere). 1.089 sono in un messaggio vietato lungo, fuori dalla somma (sezione 2).

**La prova sa fallire:** 19 sbagli messi apposta nella somma e nel lettore (nome tolto, ordine tolto, maschera o dati saltati, messaggi lunghi, bus lasciati senza controllo troppo presto o mai…), **19 trovati** (`sum_mutants.sh`).

## 4. Nessun falso allarme
| Prova | Esito |
| --- | --- |
| 12 corse buone, chip a 6 core (1, 2, 4, 8 agenti, 3 semi) | 12 su 12: stesse operazioni ed errori del banco di oggi in Verilator |
| 28 corse con i 7 guasti del chip | 28 su 28: stessi errori di prima |
| fermate a ogni ciclo, 1-37, 1-500 (8 agenti), 1-200 (1 agente) | 4 su 4 uguali |
| 3 corse sul chip a 22 core (1, 8, 22 agenti) | 3 su 3 uguali |
| 2 corse con Verilator accanto a ogni ciclo, chip buono e chip guasto | 2 su 2: registri e memorie uguali a ogni ciclo |
| `taps_test`, 1.000 prove | uguale; con uno sbaglio messo apposta, 418 prove se ne accorgono |
| traffico a caso nella logica, 36 milioni di cicli, anche con messaggi vietati | nessun falso allarme |
| 2.002 storie di un chip che riusa troppo presto un numero | nessun falso allarme; 70 volte un bus resta senza controllo, sempre con ragione |

- **Fermarsi a metà di un messaggio, anello pieno, ripartenza:** ci sono in ognuna di queste prove, contati. Nel traffico a caso: decine di migliaia di fermate a metà messaggio e più di 10.000 con un anello pieno per corsa.
- **Le 28 corse con il chip guasto sono state fatte due volte.** La prima volta due code di prove avevano scritto negli stessi file, e una corsa risultava diversa. Quel risultato è stato buttato.
- Le 12 corse buone e i 223 guasti del collegamento sono fatti con il lettore di prima dell'ultima correzione. La correzione cambia solo un caso che chiede errori 7, 8 o 11 di un bus, e un chip buono non ne ha. Due delle 12 corse sono state rifatte con il lettore finale: uguali. Tutto il resto è con il lettore finale.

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

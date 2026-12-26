# Banchi che rispondono a ogni ciclo: piano dello studio (26/12/2026)

Compito: `../lavori-lanciabili/CONTROLLO-26-12.md` §4, lavoro 5. Solo studio: 0 €, niente GitHub Actions, nessuna modifica a motore, scambio o compilatore. Si scrive solo in `lab/rtl-fpga/reactive-bench/` e in questa cartella.

**Regole scritte prima di classificare.** Finora ho letto solo i nomi delle classi, per sapere quante sono, non che cosa fanno.

## 1. Quali banchi
Non è un campione del mercato. Sono i banchi pubblici già citati nel repository (`../testbench-clienti/STIMA.md`, `../uvm-reference-bench/SCELTA.md`, `lab/rtl-fpga/mercato/dati/github-controllo.md`), più le librerie cocotb che quei banchi usano. Commit fissati in `lab/rtl-fpga/reactive-bench/repos.csv`.
- **UVM:** OpenTitan, Ibex, CORE-V-VERIF, CVA6, Caliptra, VeeR EL2, tvip-axi, dual-core-ooo-riscv, tt-oca-harness di Tenstorrent.
- **cocotb:** cocotbext-axi, -eth e -pcie, cocotb-bus, gli esempi di cocotb, VeeR EL2, tt-oca-harness, sdio-host-model di Morse Micro, corundum, coreblocks.

## 2. Che cosa è un pilota
Un componente riusabile che scrive ingressi del chip.
- **UVM:** ogni classe che deriva da `uvm_driver`, anche passando da una classe base del progetto. Fuori: le basi che non scrivono niente, gli esempi nei commenti di UVM, le copie dello stesso file in un altro repository.
- **cocotb:** ogni classe che scrive un segnale, trovata da `list_cocotb.py`, fuori dai test (`tests/`, `seq_lib/`, classi `TB`, `BaseTest`, `Test*`) e dal codice di cocotb stesso. Una classe con lo stesso nome nello stesso repository conta una volta.
- I test cocotb che scrivono segnali da soli non sono piloti: si contano a parte.

## 3. Le tre domande
**A. Che cosa guarda?**
| Voto | Vuol dire |
| --- | --- |
| 0 | niente: gli ingressi non dipendono dalle uscite del chip (clock e reset del banco non contano) |
| 1 | solo il passo: aspetta un ready, un valid o un ack per andare avanti, ma i valori che scrive li sapeva già |
| 2 | anche il contenuto: quello che scrive dipende dal valore di un'uscita (un indirizzo, un comando, dati) |

**B. Entro quando risponde?** `stesso` ciclo, cioè prima del fronte dopo; `dopo`, al fronte dopo; `lento`, può farlo dopo un ritardo che sceglie il banco.
Un pilota **dipende dalle uscite del ciclo prima** se A vale 1 o 2. `lento` conta come dipendente: il ritardo si può cambiare, ma allora il test non è più lo stesso, ciclo per ciclo.

**C. I pacchetti bastano?** "Pacchetti" = la parte che risponde sta accanto al chip, dentro la FPGA, e il software manda e riceve operazioni intere, come in `../uvm-packets/`.
| Voto | Vuol dire |
| --- | --- |
| non serve | A = 0: basta mandare i valori in anticipo |
| sì | la risposta è una regola fissa, e i dati si sanno prima che l'operazione cominci |
| sì, con memoria | la risposta è una lettura o scrittura in una tabella: la tabella va nella FPGA |
| fermata | la risposta la decide il software, una volta per operazione: i pacchetti funzionano, ma il chip si ferma ogni volta |
| no | il software decide a ogni ciclo, o entra nel chip con un `force` |

Nel dubbio fra due voti si sceglie il peggiore per noi.

## 4. Come si controlla
1. Lettura a mano di ogni pilota; ogni riga di `drivers.csv` ha file, classe, voti e la riga di codice che lo prova.
2. Un programma separato (`check.py`) controlla che file, classe e riga di prova esistano davvero, che non manchi nessun pilota della lista, e rifà i totali. `check.awk` rifà i totali in un secondo modo.
3. Il revisore esterno rilegge un campione scelto a sorte, senza vedere i voti, e poi si confronta.

## 5. Il conto della velocità
- **Cicli:** `cycles` e `cycles_reactive` presi dalle 60 righe vere di `lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`. `cycles_reactive` è STIMATO dal compilatore: ultima uscita + stadi + 2 scambi + 1 − primo ingresso.
- **Il tempo del banco:** quel conto lo mette a 1 ciclo. Qui si aggiunge, da tutte e due le parti, quello MISURATO nel repository (UVM in `../uvm-attach/`, cocotb in `lab/rtl-fpga/cocotb-k0/`).
- **Quanto spesso:** velocità in funzione di quanti cicli passano fra due risposte del computer.
- **Come alzarlo:** risposta nella FPGA, senza campanello, uscite prima e ingressi dopo; ognuna da sola e insieme, con il limite che nessuna può superare.
- Due programmi senza codice in comune, uguali.

## 6. Che cosa lo studio non può dire
Quanti clienti hanno un banco così: i banchi pubblici non lo dimostrano.

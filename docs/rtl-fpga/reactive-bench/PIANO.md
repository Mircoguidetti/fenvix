# Banchi che rispondono a ogni ciclo: piano dello studio (26/12/2026)

Compito: `../lavori-lanciabili/CONTROLLO-26-12.md` §4, lavoro 5. Solo studio: 0 €, niente GitHub Actions, nessuna modifica a motore, scambio o compilatore. Si scrive solo in `lab/rtl-fpga/reactive-bench/` e in questa cartella.

**Regole scritte prima di dare i voti.** La prima versione (commit 2339eabf) è di quando avevo letto solo i nomi delle classi. Questa è la seconda: corregge i 9 rilievi di gstack (`gstack/01-plan-eng-review.md`), arrivati mentre leggevo i primi piloti e prima di dare qualunque voto.

## 1. Quali banchi
Non è un campione del mercato. Li ho scelti io: quelli già citati nel repository (`../testbench-clienti/STIMA.md`, `../uvm-reference-bench/SCELTA.md`, `lab/rtl-fpga/mercato/dati/github-controllo.md`), più tre aggiunti adesso perché sono librerie di piloti molto riusate: tvip-axi, le cocotbext di Forencich con corundum che le usa, e cocotb-bus. Commit fissati in `lab/rtl-fpga/reactive-bench/repos.csv`.
- **UVM:** OpenTitan, Ibex, CORE-V-VERIF, CVA6, Caliptra, VeeR EL2, tvip-axi, dual-core-ooo-riscv, tt-oca-harness di Tenstorrent.
- **cocotb:** cocotbext-axi, -eth e -pcie, cocotb-bus, gli esempi di cocotb, VeeR EL2, tt-oca-harness, sdio-host-model di Morse Micro, corundum, coreblocks.
- **Fuori:** NVDLA (nel ramo letto nessun file nomina `uvm_driver`) e ChiselAIA (scrive i segnali solo da funzioni dentro i test, nessun componente riusabile).

## 2. Che cosa è un pilota
Un componente riusabile che il test usa per muovere gli ingressi del chip, anche se li scrive attraverso un'altra classe o un'interfaccia. **Il voto è del pilota insieme alla sequenza che di solito lo alimenta e alla sua interfaccia (BFM):** da solo un pilota che risponde a una memoria sembra non guardare niente, perché l'indirizzo lo legge la sequenza.
- **UVM:** ogni classe con `driver` o `drv` nella classe da cui deriva, trovata da `list_uvm.py`: prende anche `uvmf_driver_base`, `tue_driver` e le basi dei progetti. Fuori: le basi che non scrivono niente, gli esempi nei commenti di UVM, le copie dello stesso file in un altro repository.
- **cocotb:** ogni classe che scrive un segnale, trovata da `list_cocotb.py`, più le classi che scrivono attraverso quelle (`AxiMaster`, `AxiRam`...), aggiunte a mano e segnate; fuori dai test (`tests/`, `seq_lib/`, classi `TB`, `BaseTest`, `Test*`) e dal codice di cocotb stesso. Due classi con lo stesso nome nello stesso repository contano una volta solo se il testo è identico.
- I test cocotb che scrivono segnali da soli non sono piloti: si contano a parte.

## 3. Le tre domande
**A. Che cosa guarda?**
| Voto | Vuol dire |
| --- | --- |
| 0 | niente: gli ingressi non dipendono dalle uscite del chip (clock e reset del banco non contano) |
| 1 | solo il passo: aspetta un ready, un valid o un ack per andare avanti, ma i valori che scrive li sapeva già |
| 2 | anche il contenuto: quello che scrive dipende dal valore di un'uscita (un indirizzo, un comando, dati) |

**B. Entro quando risponde?** Dal più severo:
- `stesso`: un ingresso del ciclo k dipende da un'uscita dello stesso ciclo k. È fuori dal conto di §5: il motore dà gli ingressi di k solo dopo le uscite di k − 1;
- `dopo`: un ingresso di k + 1 dipende dalle uscite di k. È il caso normale, anche quando il banco legge al fronte e scrive subito dopo;
- `lento`: fra l'uscita e la risposta c'è sempre almeno un ciclo in più.

Un pilota **dipende dalle uscite del ciclo prima** se A vale 1 o 2. `lento` conta come dipendente: il chip non si può mandare avanti senza sapere se la risposta partirà.

**C. I pacchetti bastano?** "Pacchetti" = la parte che risponde sta accanto al chip, dentro la FPGA, e il software manda e riceve operazioni intere, come in `../uvm-packets/`.
| Voto | Vuol dire |
| --- | --- |
| non serve | A = 0: basta mandare i valori in anticipo |
| sì | la risposta è una regola fissa, e i dati si sanno prima che l'operazione cominci |
| sì, con memoria | la risposta è una lettura o scrittura in una tabella: la tabella va nella FPGA |
| fermata | la risposta la decide il software, una volta per operazione: i pacchetti funzionano, ma il chip si ferma ogni volta |
| no | il software decide a ogni ciclo, o entra nel chip con un `force` |

Nel dubbio fra due voti si sceglie il peggiore per noi: per A il più alto, per B il primo dell'elenco, per C l'ultimo della tabella.

## 4. Come si controlla
1. Lettura a mano di ogni pilota; ogni riga di `drivers.csv` ha file, classe, voti e la riga di codice che lo prova.
2. Un programma separato (`check.py`) controlla che file, classe e riga di prova esistano davvero, che ogni classe trovata da `list_uvm.py` e `list_cocotb.py` sia in `drivers.csv` o in `discarded.csv` con il motivo, e rifà i totali. `check.awk` rifà i totali in un secondo modo.
3. Un'altra istanza di Claude rilegge **24 piloti presi a sorte** (12 UVM e 12 cocotb, seme 20261226, `sample.py`) senza vedere i miei voti. Se più del 10% dei voti di A o di C è diverso, si rileggono tutti.

### Dopo la prima rilettura (26/12/2026)
La prima rilettura (seme 20261226) ha dato voti diversi su A per 3 piloti su 24 (12%), su B per 5 (21%; 3 dopo aver unito `lento` a `dopo`) e su C per 8 (33%): sopra il limite. Ogni differenza è stata riguardata sul codice, le regole che la causavano sono state precisate qui, e i 199 piloti sono stati riguardati tutti con queste regole. Poi si estraggono altri 24 piloti (seme 20261227, esclusi i primi 24) per una seconda istanza che non vede né i voti né le differenze di prima.
- **Chi avvolge il pilota conta.** Se la classe che scrive i segnali è cieca, ma quella che le passa le operazioni nello stesso banco aspetta un'uscita del chip, A è almeno 1. Vale anche per il test di base, quando è lui a togliere uno stimolo dopo aver visto il chip.
- **Un numero rimandato indietro uguale** (un id, un tag, un bit di modo) è una regola fissa: A = 2, C = `sì`. `sì, con memoria` solo se serve una tabella di dati.
- **Un contenuto che il software costruisce guardando la richiesta**, oltre a rimandare il numero, è `fermata`. Un contenuto a caso che non dipende dalla richiesta si prepara prima: `sì`.
- **Il piedino che il banco trasforma in un `force` dentro il chip** è `no`, anche se il pilota scrive un piedino normale.
- **`lento` si unisce a `dopo`** nei totali: distinguerli vuol dire contare i registri di ogni banco, le due letture non sono d'accordo, e il conto di §5 dà loro la stessa velocità.

### Dopo la seconda rilettura: si cambia metodo (26/12/2026)
La seconda rilettura ha dato A diverso per 9 piloti su 24 (38%), B per 5 (21%), C per 7 (29%): ancora sopra il limite. Metà delle differenze su A e C (8 su 16) sono la stessa domanda, che le regole non facevano: **il pilota risponde per conto suo sui fili, o conta anche che il test legge un valore e sceglie l'operazione dopo?** Quindi:
- **Il voto riguarda i fili.** La scelta dell'operazione dopo si segna a parte: colonna `reads_back` = `yes` quando il pilota riporta al test un valore letto dal chip, con C = `sì`. I totali di C si danno in due modi, contando quei piloti come `sì` e come `fermata`.
- **Un pilota avvolto da un altro che è già in elenco** vota da solo: altrimenti lo stesso lavoro si conta due volte (`PcieIfSource` dentro `PcieIfDevice`).
- Quando la seconda lettura aveva ragione, o il dubbio restava, è passato il suo voto: 7 piloti cambiati (due di quelli, `uvma_axi_aw` e `uvma_axi_w`, non erano fra i 24: hanno lo stesso codice di `uvma_axi_ar`).
### Dopo il primo giro di revisione (26/12/2026)
Tre lettori (gstack `review`, il suo secondo lettore, un revisore esterno) hanno trovato cinque piloti contati per errore. Quindi:
- **Il segnale guardato deve uscire dal chip.** `GmiiSource`, `MiiSource`, `RgmiiSource` e `XgmiiSource` guardano `enable` e `mii_select`, che in ogni uso nei cloni li muove il banco: A = 0. `AxiStreamSink` ferma il chip solo se si mette un limite alla coda, e nei cloni nessuno lo mette: A = 0, come `push_device_driver`. Ho riguardato con questa domanda la riga di prova di tutti gli altri che dipendono, e cambiato quelle che non nominavano un segnale. I quattro `*Sink` del PCIe restano a 1: la loro libreria mette il limite a 2.
- **`reads_back` vale anche per chi riceve e basta:** cinque piloti in più.
- **Due piloti tolti:** un `BusDriver` di VeeR con lo stesso testo di un altro, e `DataValidDriver`, che è negli esempi di cocotb (§2 li mette fuori). Restano 197.
- **"Almeno" non vale più:** gli errori vanno nei due versi. Si scrive "circa".
- **Terza rilettura alla cieca** di altri 24 piloti (seme 20261228), con le regole finali, per dire quanto sbagliano i voti che si pubblicano. Il risultato si scrive com'è. Esito: A diverso per 2 su 24, C per 4; "dipende o no" per 1. Un voto cambiato dopo, `ucie_fdi_pl_driver` (2, `fermata`: le sue unità portano anche risposte costruite dal software). `SepIcResetTdr` resta a 0: solo un test particolare aspetta il chip.

### Dopo il secondo giro di revisione (26/12/2026)
Pulito, con rilievi medi e bassi, corretti così:
- **Un quarto elenco, `list_uvm_components.py`:** i componenti UVM che scrivono i segnali senza derivare da una classe `driver`. Dodici classi: otto piloti, che dipendono tutti, e quattro scartate.
- **`reads_back`:** cinque tolti, perché il valore letto non arriva al test; quattro aggiunti. Si segna anche con A = 0 (9 piloti), senza contarli fra i dipendenti.
- **Le righe di prova** sono il punto da cui parte il voto, non la prova intera: sei cambiate perché non dicevano niente.
- **La velocità con la risposta nella FPGA** usa anch'essa il valore di mezzo dei programmi, con corsia e senza; i programmi scelti in `../multi-fpga/` sono a parte. Aggiunto lo scambio più basso stimato, 1.636 cicli.

- **Che cosa vuol dire "fuori dai test"**, uguale per tutti: le cartelle `tests/`, `test/`, `seq_lib/`, i file `test_*.py` e `*_test.py`, le classi `TB`, `BaseTest`, `Test*`. Per questo `ClkenDriver` di VeeR esce: restano 204 piloti. Una sola eccezione: `test/sim/cocotb.py` di coreblocks, che è la sua libreria di banco.
- **Numeri del foglio:** `check_sheet.py` rifà dai dati quelli principali, al posto di un altro giro di lettura.

## 5. Il conto della velocità
- **Cicli:** `cycles` e `cycles_reactive` presi dalle 60 righe vere di `lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`. `cycles_reactive` è STIMATO dal compilatore: ultima uscita + stadi + 2 scambi + 1 − primo ingresso, più un passo di pausa non pieno. Mediana ed estremi, separati per lo scambio previsto (1.919, i numeri principali) e lento (2.700).
- **Il tempo del banco:** quel conto lo mette a 1 ciclo. Qui si aggiunge, da tutte e due le parti, quello MISURATO nel repository. Per UVM attaccato ai segnali: 56,9 µs per ciclo, o 17,1 corretto (`../uvm-packets/RISULTATI.md` §4). Per cocotb attivo a ogni ciclo: `lab/rtl-fpga/cocotb-k0/`. I 1,29-2,29 µs di `../uvm-attach/` valgono solo quando la risposta è nella FPGA.
- **Quanto spesso:** velocità in funzione di quanti cicli passano fra due risposte del computer.
- **Come alzarlo:** risposta nella FPGA, senza campanello, uscite prima e ingressi dopo; ognuna da sola e insieme. Quanto si può stringere fra ultima uscita e primo ingresso non è misurato: si scrive "se scende di X". Nessuna di queste può scendere sotto `cycles`.
- Due programmi senza codice in comune, uguali.

## 6. Che cosa lo studio non può dire
Quanti clienti hanno un banco così: i banchi pubblici non lo dimostrano.

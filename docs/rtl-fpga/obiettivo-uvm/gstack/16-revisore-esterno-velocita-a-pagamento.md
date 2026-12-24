# Revisore esterno: velocità dei simulatori a pagamento (24/12/2026)

File letti: `../VELOCITA-SIMULATORI-A-PAGAMENTO.md`, `lab/rtl-fpga/obiettivo-uvm/paid_simulator.py` e le fonti che citano.

## Verdetto: NON PULITO
0 CRITICI, 2 ALTI, 3 MEDI, 1 BASSO.

**La proposta fa sapere prima quanto va un simulatore UVM a pagamento? Solo in parte.** Dà un ordine di grandezza gratis per il solo chip, contro un simulatore senza nome, a un core, su una CPU vecchia. Non dà la velocità con un banco UVM né quella del simulatore di un cliente preciso. L'idea è utile come primo filtro; la frase "il cliente conferma un numero che ci aspettiamo" promette troppo.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** il programma rifatto (5,6-14,3; 2,8-7,2; 4,4-8,0; 2,5-5,3: uguali al documento); gli intervalli della tabella contro il CSV; 3.368 cicli e 160 core in `RISULTATI-GEMMINI.md` L6; 250 MHz / 3.368 = 74,2 kHz.
- **Letto solo con lo strumento che riassume le pagine** (lo scaricamento diretto è bloccato): l'articolo GEM, EULA Siemens V8.0 (§3.3b e §8.1 confermati), condizioni di prova Synopsys (frase confermata), EDA Playground (60 secondi e 100 MB confermati).
- **NON verificato:** la tabella II di GEM riga per riga sull'originale; le condizioni della prova di Synopsys Cloud.

## Rilievi

### 1. ALTO: OpenPiton di GEM non è pubblico, e i quattro chip non sono pronti nell'elenco
- **Il documento dice:** "Chip pubblico: OpenPiton a 8 core"; stima "sui quattro chip di GEM, con la loro configurazione"; "Sono già fra i 300" (e lo mette fra le cose verificate).
- **Prova, articolo GEM:** OpenPiton è "an internal multi-core CPU design derived from OpenPiton". È una versione interna. Per Gemmini, Rocket e NVDLA l'articolo non dà il nome della configurazione; per i primi due dice solo che l'RTL è generato con Chipyard.
- **Prova, `lab/rtl-fpga/chip-campaign/`:** ci sono i nomi, non gli stessi chip. In `names.tsv` Rocket è quello a 64 core; di NVDLA "the random draw reads only a piece (262 cells)"; OpenPiton in `results/sample.tsv` è "not measured" (mancano i file `.tmp.h`). In `chips.tsv`, i 25 già scelti, ci sono solo Rocket a 64 core e Gemmini.
- **Perché conta:** cade proprio il chip più grande, il più vicino a quelli su 8 FPGA che vogliamo vendere.
- **Correzione:** "Tre chip hanno una versione pubblica (Gemmini, Rocket, NVDLA), ma GEM non dice la configurazione: la scegliamo noi confrontando il numero di porte. OpenPiton di GEM è interno a NVIDIA: non si può rifare uguale. Nell'elenco dei 300 ci sono i nomi; pronto è solo Gemmini, NVDLA e OpenPiton non si leggono ancora, e Rocket va generato in un'altra taglia."

### 2. ALTO: la regola "5 volte, poi il cliente conferma" non protegge dalla brutta figura
- **Il documento dice:** al punto 4 si va da chi paga VCS "quando su quei chip siamo almeno a 5 volte, test compreso. Il cliente allora conferma un numero che ci aspettiamo".
- **Prova 1, con i suoi numeri:** il 5 non dice contro quale CPU. Se è contro i numeri pubblicati (Xeon Gold 6136) e la CPU del cliente va il doppio, ipotesi del documento, un motore a 5,0 volte diventa 2,5. È la sorpresa che Mirco vuole evitare.
- **Prova 2, le fonti già nel repository:** in `../../mercato/MERCATO.md` §4 il rapporto fra simulatore a pagamento e Verilator va da 1,09 a 24,3 dentro GEM, da 0,095 a 0,92 in ESSENT, 39,6 in un test di bsg_manycore. Pochi chip e un simulatore senza nome non prevedono quello del cliente.
- **Prova 3:** l'articolo GEM non parla di UVM; usa i carichi ufficiali dei chip. "Test compreso" quindi non si può misurare contro GEM: il peso del banco è un'ipotesi nostra.
- **Correzione:** "Si va da chi paga VCS solo se su quei chip il motore resta sopra la soglia anche con la CPU doppia, cioè almeno 10 volte i numeri di GEM se la soglia è 5, e il banco è contato a parte come stima. Questo abbassa il rischio, non lo toglie: la velocità del suo simulatore sul suo test la sa solo il cliente. Prima della prova gli chiediamo quanti cicli al secondo fa oggi e quanto pesa il banco, se la sua licenza gli permette di dirlo."

### 3. MEDIO: la soglia 5 è quella di 8 FPGA, Gemmini ne usa una
- **Il documento dice:** "La soglia per vendere è 5 (`COSTO-CLIENTE.md`): in bilico".
- **Prova:** `customer_cost.txt` righe 68-69 e 71-72: con 1 FPGA, contro un simulatore a pagamento, servono 2,32-2,41 volte (test da 4 ore) e 2,00-2,05 (8 ore). Il 5 viene dalla riga "Grande, 8 FPGA". La proposta di `COSTO-CLIENTE.md` §1 lo usa per tutti come regola prudente: va detto.
- **Correzione:** "Gemmini sta in una FPGA: lì il cliente ci guadagna da circa 2,4 volte. Il 5 è la soglia dei chip su 8 FPGA, e per quelli Gemmini non dice niente."

### 4. MEDIO: il conto con il banco è solo quello migliore
- **Prova 1:** `customer_cost.py` conta da 0 a 2,5 µs per ciclo per lo scambio con il banco; `paid_simulator.py` conta solo 0. Con 2,5 µs, banco al 20%: 3,9-7,3 invece di 4,4-8,0; con CPU doppia 2,2-4,7 invece di 2,5-5,3.
- **Prova 2:** `COSTO-CLIENTE.md` §3 dice che i casi pubblici del banco stanno "intorno al 50% o sopra, non al 20%". Al 50%, con scambio da 0 a 2,5 µs: 2,7-3,9; con CPU doppia 1,9-3,2. A 5 non si arriva mai.
- **Correzione:** scrivere gli intervalli interi: "banco al 20%: 3,9-8,0, con CPU doppia 2,2-5,3; banco al 50%: 2,7-3,9, con CPU doppia 1,9-3,2", e aggiungere i due casi al programma.

### 5. MEDIO: "valgono le stesse condizioni" per Synopsys Cloud non è provato
- **Prova:** la frase citata viene dal portale di prova (evalportal.synopsys.com). La pagina della prova Cloud (synopsys.com/cloud/free-trial.html) non riporta condizioni e non dice se VCS è compreso. Il documento lo scrive come fatto e non lo mette fra le cose non verificate.
- **Correzione:** "Le condizioni della prova Cloud e del programma startup non le ho trovate, né se VCS è compreso. Prima di usarle serve il permesso scritto di Synopsys."

### 6. BASSO: la licenza Siemens citata non è l'ultima
- **Prova:** il documento cita la EULA V8.0; in rete c'è già la V8.2 (vegaprocessors.in/licenses/EULA-V8-2_EN.pdf). Non ho controllato se quei due articoli sono cambiati.
- **Correzione:** "EULA V8.0; esiste una V8.2, da rileggere prima di decidere."

## Cosa regge
Il conto del solo motore su Gemmini è giusto e dichiarato come stima. È giusto anche sconsigliare la licenza, lanciare prima da chi usa Verilator e non dire mai "più veloci di VCS".

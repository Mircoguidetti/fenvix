# Rilettura, giro 2: velocità dei simulatori a pagamento (24/12/2026)

Revisore nuovo. Skill gstack `review`, letta per intero, applicata da un solo revisore: tutti i controlli, compreso quello trasversale, senza altri agenti. Saltati, come chiesto: telemetria, installazione, registri di gstack, correzioni, commit e push.
Oggetto: `VELOCITA-SIMULATORI-A-PAGAMENTO.md`, `paid_simulator.py`, `paid_simulator.txt`, modifiche non salvate di `COSTO-CLIENTE.md`.

## Verdetto: NON PULITO
**0 CRITICI, 1 ALTO, 3 MEDI, 5 BASSI.**

**Il documento risponde bene alla domanda?** Sì nella sostanza. "Oggi non lo sappiamo, e i dati pubblici non bastano" è vero. È giusto anche confrontare i rapporti e non i kHz, e far fare il confronto al cliente in privato. L'errore alto è in `COSTO-CLIENTE.md`: chiama "misurato" un numero che per metà è una stima.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** `paid_simulator.py` rifatto, uscita uguale a quella salvata; gli stessi conti rifatti da me in awk dal CSV: 74,2 kHz; 1,46-1,68; 93-265 kHz e 0,28-0,80; 10-21 kHz e 3,47-7,30. Verilator 44.199-50.935 nella misura salvata. Il chip è lo stesso nelle due fonti (123.145 operazioni). Le soglie in `customer_cost.txt`. Gli intervalli di `MERCATO.md` §6.
- **Letto con lo strumento che riassume le pagine:** Synopsys Cloud §9.3.5 e §9.3.7, portale di prova Synopsys, Siemens V8.0 §3.3b e §8.1, EDA Playground: confermano il documento.
- **NON verificato:** l'originale dell'articolo GEM; la EULA Siemens V8.2; Verilator a più thread sul nostro Gemmini (nel repository non ho trovato una misura).

## Rilievi

### 1. ALTO. `COSTO-CLIENTE.md` §1 dice "misurato da noi", ma la nostra velocità è una stima
- **Testo:** "Su Gemmini 16×16 facciamo 1,5-1,7× Verilator a un thread, misurato da noi sullo stesso chip".
- **Prova 1:** di misurato c'è solo Verilator. I nostri 74 kHz sono 250 MHz (supposti) diviso 3.368 cicli: `VELOCITA-SIMULATORI-A-PAGAMENTO.md` li segna "STIMATO". Lo stesso `COSTO-CLIENTE.md` scrive in cima "**NON misurato:** la nostra velocità su FPGA".
- **Prova 2:** il paragrafo confronta con la soglia di 2,1×, che vale contro il Verilator più veloce (§2), non contro quello a un thread. Nei dati GEM su Gemmini, 8 thread valgono 3,92-4,16 volte uno (9.638/2.460 e 10.554/2.537). Se valesse anche sul nostro chip saremmo a **0,35-0,43×**: più lenti (STIMATO).
- **Perché è alto:** è il "documento che vale". Chi lo legge crede che un vantaggio sia già provato.
- **Testo proposto:**
> Su Gemmini 16×16 siamo stimati a 1,5-1,7× Verilator **a un thread**: Verilator è MISURATO, la nostra velocità è STIMATA a 250 MHz (`VELOCITA-SIMULATORI-A-PAGAMENTO.md`). È sotto la soglia di 2,1. Contro Verilator a più thread non è misurato: se scalasse come in GEM (3,9-4,2 volte con 8 thread) saremmo a 0,35-0,43×, cioè più lenti.

### 2. MEDIO. Il "Limite" lascia dire "più veloci di Verilator" senza una misura
- **Testo:** "senza una misura si può dire solo «più veloci di Verilator», come dice `../PIANO-v4.md` §2".
- **Prova:** il piano dice un'altra cosa: "Senza **una licenza** si può dire solo «battuto Verilator»", e solo quando è raggiunto "su FPGA vera". Oggi una misura su FPGA non c'è.
- **Testo proposto:**
> **Limite:** oggi non si può dire nemmeno "più veloci di Verilator": prima serve la misura su FPGA, contro il Verilator più veloce. Dopo quella misura, senza una licenza, si può dire "battuto Verilator", mai "battuto VCS" (`../PIANO-v4.md` §2).

### 3. MEDIO. La tabella è senza banco, la soglia è con il banco
- **Testo:** tabella "solo chip, senza banco UVM", poi "La soglia per vendere su una FPGA è 2,3-2,5 volte... La risposta cade sopra o sotto secondo la fonte."
- **Prova:** in `COSTO-CLIENTE.md` §1 la soglia è "banco UVM compreso". Con il caso migliore della tabella (3,47-7,30) e un banco non alleggerito, conto 1 / (b + (1 − b) / k): banco al 20% **2,3-3,2**; al 50% **1,6-1,8**, sempre sotto la soglia. Quindi non dipende solo dalla fonte. È anche la parte non risolta del rilievo 4 del file 16.
- **Testo proposto**, dopo la frase sulla soglia:
> La soglia conta anche il banco UVM, la tabella no. Con i rapporti di Snyder e un banco non alleggerito, 3,5-7,3 diventa 2,3-3,2 se il banco pesa il 20% e 1,6-1,8 se pesa il 50% (STIMATO). La risposta dipende quindi dalla fonte e dal peso del banco.

### 4. MEDIO. Il documento sconsiglia la licenza ma non dice che il piano la prevede
- **Testo:** "Comprare o provare una licenza: sconsigliato".
- **Prova:** `PIANO-v4.md`, P3: "VCS, Xcelium o Questa, una volta... Serve una licenza o un account". L'obiettivo 2, approvato da Mirco, è battere anche VCS, e lì P3 è la prova. `COSTO-CLIENTE.md` §7 cita ancora P3. Il documento non nomina P3: Mirco non vede che le condizioni qui citate toccano un passo del piano.
- **Testo proposto**, sotto la tabella delle strade:
> **Attenzione al piano:** P3 (`../PIANO-v4.md`) prevede di misurare una volta VCS, Xcelium o Questa con una licenza. Con queste condizioni non si fa senza un permesso scritto del venditore. Se non arriva, "battuto VCS" (obiettivo 2) può dirlo solo un cliente, se il suo contratto lo permette. Decide Mirco.

### 5. BASSO. Manca una strada gratis: Questa Starter
- **Prova:** la [pagina di Altera/Intel](https://www.intel.com/content/www/us/en/docs/programmable/730191/25-3/comparing-simulator-versions.html) (letta con lo strumento che riassume) dà la Starter Edition come "Free", ma rallentata: 40% più lenta della versione FPGA a pagamento, a sua volta "2-6X slower than Questa Core", e con un massimo di 5.000 istanze. Non cambia la risposta, ma Mirco chiede proprio se c'è un modo gratis. Anche DSim gratis è finito: è scritto in `MERCATO.md` §7, non qui.
- **Testo proposto**, riga nuova nella tabella:
> | Versioni gratis (Questa Starter, DSim) | non bastano: Questa Starter è rallentata apposta e ha un massimo di 5.000 istanze ([Altera](https://www.intel.com/content/www/us/en/docs/programmable/730191/25-3/comparing-simulator-versions.html)); DSim gratis era supportato fino al 1/9/2026 (`../mercato/MERCATO.md` §7) |

### 6. BASSO. "Confrontava configurazioni diverse" non è provato
- **Prova:** `COSTO-CLIENTE.md` lo scrive come un fatto. Il documento nuovo dice solo "il chip, il test o la macchina sono diversi", e il file 13 "Non ho verificato che la configurazione sia la stessa".
- **Testo proposto:** "il «circa 7×» di `gstack/13-...` metteva insieme kHz di prove non confrontabili (chip, test o macchina diversi) e non vale."

### 7. BASSO. "Prima di parlare con un cliente" vale per tutti, ma i quattro controlli non servono tutti a chi usa Verilator
- **Prova:** il punto 4 (xsim) serve a chi ha un simulatore a pagamento: in `PIANO-v4.md` P2 è il "primo simulatore non Verilator". Subito dopo però il documento dice che si parte da chi usa Verilator.
- **Testo proposto:** "Prima di vendere si controllano le prime tre cose; la quarta serve solo per chi paga un simulatore."

### 8. BASSO. Il conto in awk non è salvato
- **Prova:** nella cartella non c'è `paid_simulator.awk`. Il file 15 dice di aver rifatto in awk la prima versione del programma, non questa. I numeri di adesso li ho rifatti io e tornano.
- **Testo proposto:** salvare `paid_simulator.awk` con la sua uscita, oppure scrivere "rifatti in awk nel giro 2 (`gstack/17-...`), programma non salvato".

### 9. BASSO. La modifica non è nella tabella delle revisioni di `COSTO-CLIENTE.md`
- **Prova:** il §9 si ferma al giro 5, "PULITO", ma dopo sono cambiati il paragrafo sul medio e la proposta 2.
- **Testo proposto:** riga nuova: "| 6 | `gstack/15-...` (sul documento collegato) | `gstack/16-...` e `gstack/17-...` | tolto il «circa 7×» su Gemmini; la soglia contro chi paga il simulatore è divisa per taglia, senza gara dal vivo |".

## I rilievi del giro 1 sono risolti?
| Rilievo | Stato |
| --- | --- |
| 15 n. 1 (CRITICO, kHz non confrontabili) | risolto |
| 15 n. 2 e 16 n. 3 (soglia per taglia) | risolto nei due documenti |
| 15 n. 3 e 16 n. 1 (chip di GEM non pubblici o non pronti) | risolto: quella strada è "solo in parte" e non è più nella proposta |
| 15 n. 4 e 16 n. 2 (brutta figura dal cliente) | risolto: niente gara dal vivo, sotto la soglia non ci si presenta |
| 15 n. 5 (cosa si può dire fuori) | in parte: rilievo 2 |
| 15 n. 6 (fonti contrarie e chip grandi) | risolto |
| 15 n. 7 (awk) | in parte: uscita salvata, awk no: rilievo 8 |
| 15 n. 8 (collegamenti e condizioni Synopsys) | risolto |
| 16 n. 4 (peso del banco) | in parte: rilievo 3 |
| 16 n. 5 (Synopsys Cloud) | risolto: condizioni trovate, VCS nella prova dichiarato non verificato |
| 16 n. 6 (EULA V8.2) | risolto: dichiarato |

## Coerenza fra i due documenti
Soglie, "niente gara dal vivo" e "si parte da chi usa Verilator" sono coerenti. Non lo è l'etichetta della nostra velocità su Gemmini (rilievo 1).

## Pre-Landing Review
9 rilievi: 1 alto, 3 medi, 5 bassi. Programma: nessun errore. Trasversale (danni che non si annullano, dati privati, spese): nessun rilievo. Gate edits: none: sola lettura, nessun controllo allentato. `gstack-review-precision gate` non eseguito: zero critici.

# Tabella di marcia fino al lancio

**Date nuove del 25/12, sera (stimate).** Oggi sulla carta il motore fa 3,5 volte Verilator. C'è una strada che sulla carta arriva a 5,6: dati che possono arrivare tardi, core con 5 stadi, corsia (un core speciale più veloce).

| Con questa strada | Controllo sulla carta | Numero su 8 FPGA vere | Prodotto pronto |
| --- | --- | --- | --- |
| Tutto liscio | 16/01/2027 | 23/02 | **18/03** |
| Con intoppi | 29/01 | 29/03 | **03/05** |

**Il 16 aprile, i tuoi 4 mesi:** il numero ci sta in tutti e due i casi. Il prodotto ci sta se va liscio; con intoppi lo passa di 17 giorni.

**Le date valgono solo se:**
- **dici sì al circuito della corsia**, verso il 4 gennaio. Se lo dici prima, subito dopo la prova su tre divisioni di lr10, si guadagna una settimana: 11 marzo, con intoppi 22 aprile. Il rischio è rifare una parte del circuito. Senza corsia ci fermiamo a 5,3 e una data non c'è. La corsia ha una regola: almeno il 5% più veloce su tre divisioni. La stima è 4-5%, quindi può non passare: allora ti porto i due conti. Il sì comprende la sua sintesi, 9-20 €;
- **il clock arriva a 250 MHz.** Lo dice la sintesi di metà gennaio. Finora il massimo è 229,9: lì si fa 5,2 e una data non c'è;
- **dici sì alle 32 vCPU entro il 10 gennaio.** Usandole solo più avanti: 22 marzo, con intoppi 21 maggio.

Servono più avanti anche le 192 vCPU da AWS (entro il 4 febbraio), il sì a riaprire stampa, fine del test e prove RISC-V (entro il 10 febbraio) e i soldi di ogni tappa. Se la corsia parte prima, le due date diventano 28 gennaio e 3 febbraio. Gratis, o quasi: il via al resto del compilatore (entro l'8 gennaio, o il primo) e la prova nel simulatore di Vivado (entro il 23 febbraio, o il 16).

Il margine è piccolo: da 5,5 a 5,6 c'è il 2%.

**Chiusi il 25/12, gratis:** compilatore con i lotti, orologio scelto per i core, UVM fino a G4, prove più severe su lr10, le prime due parti delle memorie riempite da file, programma host, banco UVM di riferimento, pacchetti UVM attaccati al motore nel modello.

## Le quattro condizioni per andare live
1. **Risultati, la più importante:** zero differenze non segnalate rispetto a Verilator, su chip veri e test UVM veri (confermata da Mirco il 24/12). Finché può dare un risultato sbagliato senza dirlo, non si vende.
2. **Prova su chip diversi (Mirco, 24/12):** alla fine un esame su 60 chip mai visti, medi e grandi, con zero risultati sbagliati e al massimo 1 chip che si ferma, da correggere prima di vendere (tappa 7b).
3. **Motore:** almeno 5,5 volte Verilator, misurato su 8 FPGA vere (tappa 6). Verilator misurato da noi fa 19,96 kHz, quindi servono 109,8 kHz. Oggi sulla carta siamo a 3,5 volte a 250 MHz, 5,6 con la strada nuova (stimato). Vale se 306 core con la corsia stanno in ogni FPGA e reggono quel clock, se lo scambio fra le FPGA dura quanto stimato e se il chip gira da solo, senza un banco che interviene a ogni ciclo.
4. **UVM:** un banco UVM vero gira sul motore, con lo stesso esito di Verilator e almeno 4 volte più veloce del miglior Verilator, banco compreso, misurato da noi, a costo più basso (tappa 7): serve per andare da un cliente. Per vendere sul chip grande servono almeno 5 volte VCS, il concorrente, banco compreso: si prova con il primo cliente, prima di vendergli.

**Deciso da Mirco il 24/12:** il 5,5× vale per il motore da solo; con UVM 4× il miglior Verilator per andare da un cliente e 5× VCS, banco compreso, per vendere sul chip grande. I numeri si scrivono sempre insieme. Il banco UVM gira sul computer, non sulle FPGA. Con un motore da 5,5× e i pacchetti UVM il cliente vedrebbe circa 4 volte se il banco pesa il 20% del tempo, circa 2,8 se pesa il 50% (stimato, un po' meno se i viaggi fra computer e FPGA sono lenti). Con un motore da 5,5× e pacchetti che alleggeriscono il banco 4 volte (ipotesi), il 4× si raggiunge solo se il banco pesa al massimo il 9-27% del tempo (STIMATO).

## Le tappe
Date se tutto va liscio, fra parentesi con intoppi. Valgono alle condizioni in cima.

| Tappa | Fine stimata | Prova che la chiude | Cosa serve da te |
| --- | --- | --- | --- |
| 1. Chiudere il traduttore (compilatore con i lotti, scambio e UVM G1-G4 sono chiusi) | pulito 30/12 (04/01), nel convertitore 02/01 (09/01); in un altro account | revisione pulita | niente |
| 2. Sintesi di prova del core v4 | fatta il 24/12 | 229,9 MHz: si tiene il core v4 | mandare il file intero, quando puoi |
| 3. Motore completo sulla carta | 15/01 (24/01) | chip lr10 uguale a Verilator dal reset | sì o no al circuito della corsia |
| 4. Cancello del 5,5× sulla carta | **16/01 (29/01)** | clock vero per programma vero, almeno 5,5 volte Verilator (oggi 3,5) | lanciare la sintesi di lr10, verso il 15/01 |
| 4b. Usare le 32 vCPU, poi richiedere le 192 | 30/12, risposta verso il 06/01, se il sì è adesso | il motore piccolo gira su una F2 vera | sì a circa 48 € (tetto 73 €) entro il 10/01, poi mandare la domanda ad AWS |
| 5. Una FPGA vera | 09/02 (22/02) | stessi risultati di Verilator a ogni ciclo | sì a 442 €, tetto 714 € |
| 6. Otto FPGA: il numero | **23/02 (29/03)** | almeno 5,5× misurato | quota da 192 entro il 04/02 (tappa 4b), sì del giorno alla misura dello scambio (78 €, tetto 129 €, già approvata), sì a 876 €, tetto 1.436 € |
| 7. UVM sul motore vero | 06/03 (10/04) | stesso esito, almeno 4× Verilator con il banco, costo più basso | sì a 178 € più circa 110 € |
| 7b. Prova su chip diversi: 25 subito, gli altri dopo la tappa 4 | primi 25: 06/01 (14/01), esame 11/03 (25/04) | 60 chip mai visti: 0 sbagliati, al massimo 1 fermo | dopo il 5,5× sì a 246 €, tetto 591 € |
| 8. Prodotto e lancio | **18/03 (03/05)** | un estraneo lo usa senza aiuto | sì a 178 €, prezzo, "live" |

Le tappe 1-4 si sovrappongono. UVM va avanti accanto al motore da oggi, ed è gratis fino alla tappa 7, salvo la prova nel simulatore di Vivado se si fa su AWS (4-7 €).

Servono anche, senza costo: un accesso AWS limitato per le tappe 5-8 (o incolli tu i comandi), il sì a riaprire il lavoro su stampa, fine del test e prove RISC-V fermato il 22/12 (alle memorie riempite da file Mirco ha detto sì il 24/12).

Totale stimato: circa 2.204 €, comprese le sintesi di prova (fino a 75 €). Tetto con le riserve: circa 4.618 €.

## Chi decide cosa
**Claude da solo:** codice, prove gratis, revisioni, correzioni, documenti e passaggio fra tappe gratis. Quale lavoro parte lo dice una sessione gstack.

**Tu:** soldi, quota AWS, thread in corso, cancellazioni, cose pubbliche, cambi di prodotto, prezzo e lancio.

## Tre proposte da rivedere insieme
- Le 30 sintesi (299 €) partono solo se sulla carta c'è il 5,5×, non il 3× di adesso.
- Si pagano a blocchi da 5. Dopo 10 ci si ferma a guardare la prova su una FPGA vera: se va male, le altre 20 non partono.
- Un tuo sì per fase copre la fase fino al suo tetto.

## Sospesa: la sintesi a 324 core
Era proposta per il 31/12. Il circuito cambia con i 5 stadi e la corsia, quindi la sostituisce la sintesi di lr10 di metà gennaio. Adesso non c'è niente da lanciare.

## gstack in ogni tappa
Piano, costruzione, revisione, prova, consegna e bilancio, più un revisore esterno nuovo. Lancio e controllo dopo il lancio solo nella tappa 8.

## Cosa non è verificato
- Il clock vero, se 306 core con la corsia stanno in ogni FPGA, lo scambio fra 8 FPGA.
- Un banco UVM vero sul nostro motore, e quanto pesa.
- Quanto siamo più veloci di VCS: senza licenza non si misura.
- Se i chip grandi pubblici bastano per un secondo esame. Senza, il secondo esame non si può fare.
- Quanto uso delle 32 vCPU basta ad AWS per darne 192.
- Se le licenze UVM dei clienti si possono usare su AWS. Da questo dipendono molti dei clienti possibili.

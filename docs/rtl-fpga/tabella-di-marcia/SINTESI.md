# Tabella di marcia fino al lancio

**Date nuove del 26/12 (stimate).** Hai detto sì alla corsia (un core speciale più veloce) e il compilatore nuovo è finito: il prodotto arriva 9 giorni prima di quanto scritto ieri, 13 con gli intoppi.

| | Controllo sulla carta | Numero su 8 FPGA vere | Prodotto pronto |
| --- | --- | --- | --- |
| Tutto liscio | 07/01/2027 | 13/02 | **09/03** |
| Con intoppi | 16/01 | 16/03 | **20/04** |

**Il 16 aprile, i tuoi 4 mesi:** il numero ci sta in tutti e due i casi. Il prodotto ci sta se va liscio; con intoppi lo passa di 4 giorni.

**La velocità sulla carta:** 6,1 volte Verilator con la corsia, se il motore va a 250 MHz. Al massimo visto finora, 229,9, sono 5,6. Se lo scambio fra le FPGA è lento, 5,8 e 5,4.

**Le date valgono solo se:**
- **il clock regge con la FPGA piena.** Con la corsia servono almeno 227 MHz, 236 se lo scambio è lento. Fra 227 e 236 si aspetta di misurare lo scambio: con il sì alle 32 vCPU il 28 dicembre il prodotto va al 10 marzo (28 aprile con intoppi), con il sì il 2 gennaio al 15 marzo (3 maggio). Lo dice la sintesi di lr10, da lanciare verso il 5 gennaio. Sotto 227 una data non c'è;
- **il circuito della corsia riesce.** È partito il 26 dicembre, 8 giorni. Se nei primi due giorni si vede che rallenta il core, si va senza: 6 marzo, con intoppi 17 aprile, ma allora servono 245 MHz e i sì vanno anticipati di 3 giorni;
- **dici sì alle 32 vCPU entro il 2 gennaio.** Usandole solo più avanti: 13 marzo, con intoppi 8 maggio.

Servono più avanti anche: il sì alla sintesi con la corsia (9-20 €, verso il 5 gennaio), le 192 vCPU da AWS (entro il 26 gennaio), il sì a riaprire stampa, fine del test e prove RISC-V (entro il primo febbraio), la prova nel simulatore di Vivado (entro il 14 febbraio) e i soldi di ogni tappa.

**Chiusi il 25 e 26/12, gratis:** compilatore nuovo con i programmi interi di lr10 per 8 FPGA, orologio scelto per i core, UVM fino ai registri interni, prove più severe su lr10, memorie grandi e le prime due parti delle memorie riempite da file, programma host, banco UVM di riferimento, pacchetti UVM attaccati al motore nel modello.

## Le quattro condizioni per andare live
1. **Risultati, la più importante:** zero differenze non segnalate rispetto a Verilator, su chip veri e test UVM veri (confermata da Mirco il 24/12). Finché può dare un risultato sbagliato senza dirlo, non si vende.
2. **Prova su chip diversi (Mirco, 24/12):** alla fine un esame su 60 chip mai visti, medi e grandi, con zero risultati sbagliati e al massimo 1 chip che si ferma, da correggere prima di vendere (tappa 7b).
3. **Motore:** almeno 5,5 volte Verilator, misurato su 8 FPGA vere (tappa 6). Verilator misurato da noi fa 19,96 kHz, quindi servono 109,8 kHz. Oggi sulla carta siamo a 6,1 volte a 250 MHz con la corsia (clock stimato). Vale se 306 core con la corsia stanno in ogni FPGA e reggono quel clock, se lo scambio fra le FPGA dura quanto stimato e se il chip gira da solo, senza un banco che interviene a ogni ciclo.
4. **UVM:** un banco UVM vero gira sul motore, con lo stesso esito di Verilator e almeno 4 volte più veloce del miglior Verilator, banco compreso, misurato da noi, a costo più basso (tappa 7): serve per andare da un cliente. Per vendere sul chip grande servono almeno 5 volte VCS, il concorrente, banco compreso: si prova con il primo cliente, prima di vendergli.

**Deciso da Mirco il 24/12:** il 5,5× vale per il motore da solo; con UVM 4× il miglior Verilator per andare da un cliente e 5× VCS, banco compreso, per vendere sul chip grande. I numeri si scrivono sempre insieme. Il banco UVM gira sul computer, non sulle FPGA. Con un motore da 5,5× e i pacchetti UVM il cliente vedrebbe circa 4 volte se il banco pesa il 20% del tempo, circa 2,8 se pesa il 50% (stimato, un po' meno se i viaggi fra computer e FPGA sono lenti). Con un motore da 5,5× e pacchetti che alleggeriscono il banco 4 volte (ipotesi), il 4× si raggiunge solo se il banco pesa al massimo il 9-27% del tempo (STIMATO).

## Le tappe
Date se tutto va liscio, fra parentesi con intoppi. Valgono alle condizioni in cima.

| Tappa | Fine stimata | Prova che la chiude | Cosa serve da te |
| --- | --- | --- | --- |
| 1. Chiudere il traduttore (compilatore con i lotti, scambio e UVM G1-G4 sono chiusi) | pulito 30/12 (04/01), nel convertitore 02/01 (09/01); in un altro account | revisione pulita | niente |
| 2. Sintesi di prova del core v4 | fatta il 24/12 | 229,9 MHz: si tiene il core v4 | mandare il file intero, quando puoi |
| 3. Motore completo sulla carta | 05/01 (11/01) | chip lr10 uguale a Verilator dal reset | niente: il sì alla corsia c'è |
| 4. Cancello del 5,5× sulla carta | **07/01 (16/01)** | clock vero per programma vero, almeno 5,5 volte Verilator | sì alla sintesi di lr10 con la corsia, 9-20 €, e lanciarla verso il 05/01 |
| 4b. Usare le 32 vCPU, poi richiedere le 192 | 30/12, risposta verso il 06/01, se il sì è adesso | il motore piccolo gira su una F2 vera | sì a circa 48 € (tetto 73 €) entro il 02/01, poi mandare la domanda ad AWS |
| 5. Una FPGA vera | 30/01 (09/02) | stessi risultati di Verilator a ogni ciclo | sì a 442 €, tetto 714 € |
| 6. Otto FPGA: il numero | **13/02 (16/03)** | almeno 5,5× misurato | quota da 192 entro il 26/01 (tappa 4b), sì del giorno alla misura dello scambio (78 €, tetto 129 €, già approvata), sì a 876 €, tetto 1.436 € |
| 7. UVM sul motore vero | 25/02 (28/03) | stesso esito, almeno 4× Verilator con il banco, costo più basso | sì a 178 € più circa 110 € |
| 7b. Prova su chip diversi: 25 subito, gli altri dopo la tappa 4 | primi 25: 06/01 (14/01), esame 02/03 (12/04) | 60 chip mai visti: 0 sbagliati, al massimo 1 fermo | dopo il 5,5× sì a 246 €, tetto 591 € |
| 8. Prodotto e lancio | **09/03 (20/04)** | un estraneo lo usa senza aiuto | sì a 178 €, prezzo, "live" |

Le tappe 1-4 si sovrappongono. UVM va avanti accanto al motore da oggi, ed è gratis fino alla tappa 7, salvo la prova nel simulatore di Vivado se si fa su AWS (4-7 €).

Servono anche, senza costo: un accesso AWS limitato per le tappe 5-8 (o incolli tu i comandi), il sì a riaprire il lavoro su stampa, fine del test e prove RISC-V fermato il 22/12 (alle memorie riempite da file Mirco ha detto sì il 24/12).

Totale stimato: circa 2.204 €, comprese le sintesi di prova (fino a 75 €). Tetto con le riserve: circa 4.618 €.

## Chi decide cosa
**Claude da solo:** codice, prove gratis, revisioni, correzioni, documenti e passaggio fra tappe gratis. Quale lavoro parte lo dice una sessione gstack.

**Tu:** soldi, quota AWS, thread in corso, cancellazioni, cose pubbliche, cambi di prodotto, prezzo e lancio.

## Tre proposte da rivedere insieme
- Le 30 sintesi (299 €) partono solo se sulla carta c'è il 5,5×, non il 3× del piano.
- Si pagano a blocchi da 5. Dopo 10 ci si ferma a guardare la prova su una FPGA vera: se va male, le altre 20 non partono.
- Un tuo sì per fase copre la fase fino al suo tetto.

## Sospesa: la sintesi a 324 core
Era proposta per il 31/12. Il circuito cambia con i 5 stadi e la corsia, quindi la sostituisce la sintesi di lr10, verso il 5 gennaio. Adesso non c'è niente da lanciare.

## gstack in ogni tappa
Piano, costruzione, revisione, prova, consegna e bilancio, più un revisore esterno nuovo. Lancio e controllo dopo il lancio solo nella tappa 8.

## Cosa non è verificato
- Il clock vero, se 306 core con la corsia stanno in ogni FPGA, lo scambio fra 8 FPGA.
- Un banco UVM vero sul nostro motore, e quanto pesa.
- Quanto siamo più veloci di VCS: senza licenza non si misura.
- Se i chip grandi pubblici bastano per un secondo esame. Senza, il secondo esame non si può fare.
- Quanto uso delle 32 vCPU basta ad AWS per darne 192.
- Se le licenze UVM dei clienti si possono usare su AWS. Da questo dipendono molti dei clienti possibili.

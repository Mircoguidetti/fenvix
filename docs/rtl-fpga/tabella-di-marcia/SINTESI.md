# Tabella di marcia fino al lancio

**Le date sono sospese dal 25/12.** Abbiamo misurato Verilator sul chip grande: va 2,15 volte più veloce del numero che usavamo, preso da un articolo. Sulla carta il nostro motore oggi fa **3,2-3,4 volte** Verilator, non 5,5 (stimato, a 250 MHz; 2,7-2,8 a 210). Una sessione gstack cerca la strada per arrivare a 5,5. Finché non c'è, il 7 marzo e il 15 aprile non valgono e non ne scrivo di nuove. L'obiettivo di 5,5× e la regola dei 4 mesi, che finiscono il 16 aprile, restano.

**Chiusi il 25/12, gratis:** compilatore con i lotti, orologio scelto per i core, UVM fino a G4, prove più severe su lr10, prima parte delle memorie riempite da file.

## Le quattro condizioni per andare live
1. **Risultati, la più importante:** zero differenze non segnalate rispetto a Verilator, su chip veri e test UVM veri (confermata da Mirco il 24/12). Finché può dare un risultato sbagliato senza dirlo, non si vende.
2. **Prova su chip diversi (Mirco, 24/12):** alla fine un esame su 60 chip mai visti, medi e grandi, con zero risultati sbagliati e al massimo 1 chip che si ferma, da correggere prima di vendere (tappa 7b).
3. **Motore:** almeno 5,5 volte Verilator, misurato su 8 FPGA vere (tappa 6). Verilator misurato da noi fa 19,96 kHz, quindi servono 109,8 kHz. Oggi sulla carta siamo a 3,2-3,4 volte con 324 core a 250 MHz (stimato). Vale se 324 core stanno in ogni FPGA e reggono quel clock, se lo scambio fra le FPGA dura quanto stimato e se il chip gira da solo, senza un banco che interviene a ogni ciclo.
4. **UVM:** un banco UVM vero gira sul motore, con lo stesso esito di Verilator e almeno 4 volte più veloce del miglior Verilator, banco compreso, misurato da noi, a costo più basso (tappa 7): serve per andare da un cliente. Per vendere sul chip grande servono almeno 5 volte VCS, il concorrente, banco compreso: si prova con il primo cliente, prima di vendergli.

**Deciso da Mirco il 24/12:** il 5,5× vale per il motore da solo; con UVM 4× il miglior Verilator per andare da un cliente e 5× VCS, banco compreso, per vendere sul chip grande. I numeri si scrivono sempre insieme. Il banco UVM gira sul computer, non sulle FPGA. Con un motore da 5,5× e i pacchetti UVM il cliente vedrebbe circa 4 volte se il banco pesa il 20% del tempo, circa 2,8 se pesa il 50% (stimato, un po' meno se i viaggi fra computer e FPGA sono lenti). Con un motore da 5,5× e pacchetti che alleggeriscono il banco 4 volte (ipotesi), il 4× si raggiunge solo se il banco pesa al massimo il 9-27% del tempo (STIMATO).

## Le tappe
Le date sono quelle di prima della misura: **sospese**.

| Tappa | Fine stimata | Prova che la chiude | Cosa serve da te |
| --- | --- | --- | --- |
| 1. Chiudere il traduttore (compilatore con i lotti, scambio e UVM G1-G4 sono chiusi) | sospesa | revisione pulita | niente |
| 2. Sintesi di prova del core v4 | fatta il 24/12 | 229,9 MHz: si tiene il core v4 | mandare il file intero, quando puoi |
| 3. Motore completo sulla carta | 04/01 | chip lr10 uguale a Verilator dal reset | niente |
| 4. Cancello del 5,5× sulla carta | 05/01 | clock vero per programma vero, almeno 5,5 volte Verilator (oggi 3,2-3,4) | Verilator misurato il 25/12. Più avanti: lanciare la sintesi di lr10 |
| 4b. Usare le 32 vCPU, poi richiedere le 192 | 05/01, risposta verso il 12/01 | il motore piccolo gira su una F2 vera | sì a circa 48 € (tetto 73 €), poi mandare la domanda ad AWS |
| 5. Una FPGA vera | 28/01 | stessi risultati di Verilator a ogni ciclo | sì a 442 €, tetto 714 € |
| 6. Otto FPGA: il numero | 11/02 | almeno 5,5× misurato | quota da 192 entro il 24/01 (tappa 4b), sì del giorno alla misura dello scambio (78 €, tetto 129 €, già approvata), sì a 876 €, tetto 1.436 € |
| 7. UVM sul motore vero | 23/02 | stesso esito, almeno 4× Verilator con il banco, costo più basso | sì a 178 € più circa 110 € |
| 7b. Prova su chip diversi: 25 subito, gli altri dopo la tappa 4 | primi 25: 06/01, esame 28/02 | 60 chip mai visti: 0 sbagliati, al massimo 1 fermo | sì ai primi 25; dopo il 5,5× sì a 246 €, tetto 591 € |
| 8. Prodotto e lancio | 07/03 | un estraneo lo usa senza aiuto | sì a 178 €, prezzo, "live" |

Le tappe 1-4 si sovrappongono. UVM va avanti accanto al motore da oggi, ed è gratis fino alla tappa 7, salvo la prova nel simulatore di Vivado se si fa su AWS (4-7 €).

Servono anche, senza costo: un accesso AWS limitato per le tappe 5-8 (o incolli tu i comandi), il sì a riaprire il lavoro su stampa, fine del test e prove RISC-V fermato il 22/12 (alle memorie riempite da file Mirco ha detto sì il 24/12), e la scelta sulla corsia prima della sintesi di lr10.

Totale stimato: circa 2.204 €, comprese le sintesi di prova (fino a 75 €). Tetto con le riserve: circa 4.618 €.

## Chi decide cosa
**Claude da solo:** codice, prove gratis, revisioni, correzioni, documenti e passaggio fra tappe gratis. Quale lavoro parte lo dice una sessione gstack.

**Tu:** soldi, quota AWS, thread in corso, cancellazioni, cose pubbliche, cambi di prodotto, prezzo e lancio.

## Tre proposte da rivedere insieme
- Le 30 sintesi (299 €) partono solo se sulla carta c'è il 5,5×, non il 3× di adesso.
- Si pagano a blocchi da 5. Dopo 10 ci si ferma a guardare la prova su una FPGA vera: se va male, le altre 20 non partono.
- Un tuo sì per fase copre la fase fino al suo tetto.

## Sospesa: la sintesi a 324 core
Era proposta per il 31/12. Aspetta la strada nuova per il 5,5×: se il circuito cambia, sarebbe da rifare. Adesso non c'è niente da decidere né da lanciare.

## gstack in ogni tappa
Piano, costruzione, revisione, prova, consegna e bilancio, più un revisore esterno nuovo. Lancio e controllo dopo il lancio solo nella tappa 8.

## Cosa non è verificato
- Il clock vero, se 324 core stanno in ogni FPGA, lo scambio fra 8 FPGA.
- Un banco UVM vero sul nostro motore, e quanto pesa.
- Quanto siamo più veloci di VCS: senza licenza non si misura.
- Se i chip grandi pubblici bastano per un secondo esame. Senza, il secondo esame non si può fare.
- Quanto uso delle 32 vCPU basta ad AWS per darne 192.
- Se le licenze UVM dei clienti si possono usare su AWS. Da questo dipendono molti dei clienti possibili.

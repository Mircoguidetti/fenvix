# "Prova il software del tuo chip AI prima del chip": valutata da zero, senza il nostro motore

## Risposta: non si può ancora dire, manca sapere se qualcuno pagherebbe noi
**L'idea è buona a metà.** Il bisogno è vero, e alcune startup hanno già usato un servizio così. Però lo hanno preso da grandi venditori. Altre hanno alternative gratuite o già pronte. Nessuna prova dice che passerebbero a noi.

**Anche VCS non è dimostrato:** lì non abbiamo mai misurato se siamo più veloci di VCS.

**Consiglio: non cambiare adesso,** perché cambieremmo un dubbio con un altro. Teniamo questa idea come prima riserva, da riguardare il 16 aprile se il nostro motore non è abbastanza veloce.

## 1. Chi ha il problema
La grandezza del chip decide quasi tutto. Nel nostro elenco di 150 aziende AI fuori dalla Cina, circa 108 sono indipendenti e **28 di queste fanno chip piccoli**. Di 10 aziende conosco la potenza del chip:

| Il loro chip più piccolo sta in | Quante su 10 (stima) | Esempi |
| --- | --- | --- |
| una FPGA di AWS | da 2 a 4 | Kneron |
| otto FPGA | da 5 a 6 | SiMa.ai, DeepX |
| più di otto | da 1 a 3 | Axelera |

Otto FPGA è un massimo teorico: dividere il chip rallenta molto. I chip per data center sono molto più grandi: per il primo di Groq servirebbero circa 360 FPGA (stima). Di quelli si può provare solo un pezzo.

## 2. Come fanno oggi
- **Affittano un emulatore.** Lo hanno fatto NeuReality, SiMa.ai (che poi ne ha preso anche uno suo) e SimpleMachines (chiusa nel 2021). È la prova migliore a favore, ma la raccontano i venditori. Il prezzo non è pubblico.
- **Comprano una scheda** con una FPGA molto grande: 88.500 $, in offerta. Ci starebbero 9 dei 10 chip (stima).
- **Fanno da sole:** Apex Compute, Quadric e BrainChip hanno già il loro chip su FPGA.
- **Usano un modello scritto in software:** costa poco, ma è meno preciso.
- **Perché non FireSim, che è gratis?** Non lo so, nessuna azienda che ho trovato lo spiega. Gli indizi: è difficile da usare con i progetti di molte aziende, e ogni modifica chiede ore.

## 3. Perché dovrebbero pagare noi
- **Invece di un emulatore:** costiamo meno che comprarlo. Se costiamo meno che affittarlo non lo so.
- **Invece della scheda:** niente da comprare e da montare.
- **Invece di FireSim:** la comodità.

**Altri promettono già cose simili:** Oboe, una startup di 7 persone; Zero ASIC, dal browser; Cadence, Synopsys e Siemens, che affittano le loro macchine.

## 4. La prima versione che qualcuno potrebbe pagare
**Il chip del cliente su una FPGA, da usare dal browser.** Lo provano i suoi programmatori, e lui lo mostra ai suoi clienti prima di produrlo. Servono 35-65 giorni e meno di 2.000 € (stime), **più il lavoro per adattare il chip di ogni cliente, che non so stimare.**

**Il limite:** serve solo chi ha un chip che sta in una FPGA, da 2 a 4 aziende su 10 (stima). Quelle che hanno affittato un emulatore hanno chip più grandi.

## 5. Questa idea o VCS, partendo da zero in tutti e due i casi

| | Questa idea | VCS |
| --- | --- | --- |
| Aziende AI indipendenti | 35 nominano un emulatore o una FPGA (37 con BrainChip e Quadric) | 44 fanno il lavoro che di solito si fa con VCS o simili; solo 11 nominano un simulatore a pagamento |
| Mercato mondiale (anni diversi) | emulatori oltre 1.500 milioni di $ (2026), FPGA 216 (2020). I chip grandi, cioè il grosso, non li raggiungiamo | circa 560 milioni l'anno (dato di prima del 2021). A noi servono solo i test lunghi, e quanti siano non lo so |
| Tempo (stima) | 35-65 giorni di lavoro, più ogni cliente | circa 3-4 mesi di calendario con il motore più difficile: non si confrontano direttamente |
| Si riesce a costruire? | probabile: altri lo fanno, noi mai | dubbio |
| Che cosa avremmo di diverso | la comodità | niente ore di attesa a ogni modifica, ma solo con il motore più difficile. Gli emulatori ce l'hanno già |

**Nessuna delle due vince in modo chiaro.** Quale ha più clienti dipende da come si conta. Questa idea ha meno rischio tecnico.

## 6. Che cosa riuseremmo
Il programma sul computer, i collegamenti con i test, il confronto con Verilator e l'esperienza con AWS. Si butterebbe il grosso: il motore e il programma che prepara il chip.

## Il motivo più forte contro il consiglio di non cambiare
**Su VCS abbiamo già prove contrarie, e la prossima misura non le toglie.**
- La prova del 13 febbraio (16 marzo con intoppi) dice se battiamo Verilator, non VCS.
- Se il programma di prova del cliente pesa metà del tempo, con noi spende di più. I pochi casi pubblici sono così.
- Di test pubblici adatti a noi ne ho trovato uno solo che ci si avvicina.

## Quando riguardarla
- **Il 16 aprile,** se il motore non arriva a 5,5 volte Verilator. Io proporrei la prima versione del punto 4, e decide Mirco. Quella data però non dice se qualcuno pagherebbe.
- **Dopo, con il prodotto in mano,** se 3 dei primi 10 clienti chiedono questo.
- **Per avere prima il dato che manca** bisogna chiedere a qualche azienda con un chip piccolo se pagherebbe. Oggi la regola è niente clienti prima del prodotto: può cambiarla solo Mirco.

---
27/12/2026. Fonti, conti e limiti: [DETTAGLI.md](DETTAGLI.md). Proposta di Claude, da confermare con Mirco.

*Parole. **FPGA**: chip che si configura per imitarne un altro. **Emulatore**: macchina da circa un milione di dollari in su, fatta per imitare chip grandi. **FireSim**: programma gratuito che mette un chip su FPGA. **VCS**: il simulatore a pagamento con cui si cercano gli errori di un chip. **Verilator**: quello gratuito.*

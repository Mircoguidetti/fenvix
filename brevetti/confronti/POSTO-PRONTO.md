# L'idea del posto pronto, confrontata con gli originali
30/12/2026. Privato, non va nel repository. Non è un parere legale. Letti i testi originali, non riassunti.

## Risposta
**No: preparare il posto prima non toglie nessun passo. Li facciamo comunque tutti, ne anticipiamo due.** L'idea com'è detta (forma A) rientra in US 12321675 di Synopsys, attivo fino al 25/11/2043 secondo Google.

**C'è una forma vicina che ne resta fuori (forma B):** il posto c'è dalla prima compilazione, e i blocchi scelti sono programma sempre, in ogni versione, mai circuito.

**Correzione, 30/12/2026, dopo il terzo giro del revisore:** la forma B è fuori da US 12321675, ma non è libera. I suoi blocchi girano su 128 processori da un bit, e un gruppo di processori così è coperto alla lettera da **US 8516454** (Cadence, vivo fino al 15/6/2030). La prima versione di questo foglio non lo nominava.

## Le tre forme
| Forma | Che cosa fa | Verdetto |
| --- | --- | --- |
| **A** | Il blocco sospetto è già circuito. Durante il debug gli si prepara accanto un posto con piccoli processori; la correzione ci entra come programma | **Buttata**: tutti i passi della rivendicazione 1 |
| **A2** | Come A, ma l'FPGA si rifà durante il debug e il blocco vecchio non c'è più | **In sospeso**: il testo non scioglie il dubbio. Non si costruisce |
| **B** | Un gruppo di blocchi scelto all'inizio è programma da sempre, gli altri sono circuito da sempre. Una correzione nel gruppo è solo un programma nuovo | **Fuori da US 12321675, coperta alla lettera da US 8516454.** Tenuta solo sulla difesa di due testi più vecchi, come il direttore veloce |

## US 12321675 (Synopsys), rivendicazione 1, passo per passo
| Passo chiesto | A | B |
| --- | --- | --- |
| "identifying a change to a portion of a circuit design, wherein the circuit design without the change was previously compiled to a field programmable gate array (FPGA)" | c'è | discutibile |
| "configuring a transactor of the FPGA to simulate the portion of the circuit design with the change" | c'è | c'è, se i processori valgono come transactor |
| "configuring an input of the portion of the circuit design without the change previously compiled to the FPGA to refer to the transactor" | c'è, solo anticipato | **manca**: quel blocco non è mai stato circuito, non c'è un ingresso da spostare |
| "configuring the transactor to refer to an output of the portion of the circuit design without the change previously compiled to the FPGA" | c'è, solo anticipato | **manca**, per lo stesso motivo |

Perché anticipare non basta:
- La rivendicazione non dice quando collegare i fili.
- Il brevetto stesso prepara i posti prima: "During this baseline compile, transactor instrumentation 305 is added to the FPGAs".
- Usare processori dentro l'FPGA invece di un computer esterno non ci salva: il testo prevede "an in-FPGA programmable circuit evaluation processor".
- Le rivendicazioni 9 e 16 chiedono le stesse cose; la 16 in più confronta il file vecchio con quello nuovo.

**L'argomento contrario più forte:** gli ultimi due passi si potrebbero leggere come da fare dopo aver trovato la modifica. È una difesa seria ma non sicura, e non ci si costruisce sopra un prodotto.

## Gli altri vicini
| Brevetto | Stato secondo Google | A | B |
| --- | --- | --- | --- |
| US 11853668, Synopsys | attivo fino al 18/10/2041 | **si avvicina dal secondo errore in poi**: la 16 chiede di far girare il chip e "concurrently execute a second place-and-route operation". È quello che faremmo preparando un posto in sottofondo mentre un altro lavora | manca quel passo, se nessun circuito si rifà mentre l'emulatore lavora |
| US 10885247, VMware | attivo fino al 5/4/2039 | fuori: manca "simulates the component while the hardware compiler compiles the component". Ci rientra se poi il blocco corretto diventa circuito in sottofondo | fuori, stesso motivo |
| US 11003471, VMware | **scaduto, tasse non pagate** | chiede una funzione "open_loop" | fuori |
| US 10990730, VMware | **scaduto, tasse non pagate** | chiede due code, "update queue" ed "evaluate queue" | fuori |
| US 10997338, VMware | **scaduto, tasse non pagate** | chiede di mostrare valori all'utente con una funzione "display(s)" | fuori |

## Condizioni della forma B
1. I blocchi del gruppo non sono mai circuito, in nessuna versione.
2. Nessun blocco passa da programma a circuito, o al contrario.
3. Nessun filo si sposta quando arriva una correzione.
4. Nessun circuito si ricompila mentre l'emulatore lavora.
5. I processori sono quelli di `ripartenza/velocita/ibm/codice/`, con tutte le regole delle idee I e K. **Quindi velocità e spazio qui sotto, misurati su un altro processore, vanno rifatti.**

**Punto debole più grosso:** US 8516454. La difesa sono due testi più vecchi, US 2004/0123258 (2004) e US 5551013 (IBM, 1996). È una difesa, non un permesso: tabella passo per passo in `../verdetti/VERDETTI.md`, idea I. Prima di costruirla su FPGA o venderla va chiusa.

**Altri due brevetti vivi, fino all'11/2/2029:** US 8928352 (1) e US 8674721 (15), "configurably storing" del segnale che arriva. Il processore misurato, `pezzo-cambiato/codice/bp2.v`, scrive il bit in arrivo solo quando il programma lo ordina: ci somiglia molto. Difesa: US 5551013, un campo "independently controls the latching of data in the four respective latches for later use".

**Altro punto debole:** se un giudice leggesse "compiled to the FPGA" come "anche un programma caricato", B si avvicinerebbe. Il testo parla di un circuito già compilato e aggirato, quindi la giudico una lettura forzata, non impossibile.
**Non è nuova:** US 11853668 descrive già un'FPGA in parte a processori e in parte a circuito ("part of the FPGA has overlay architecture, and the rest of the FPGA is using traditional place-and-routed circuit"). Non lo rivendica da solo. Se Synopsys ha altre domande collegate non l'ho verificato.

## Quanto costa B
Numeri di `velocita-palladium/pezzo-cambiato/RISULTATI.md`, su Gemmini 64, a 250 MHz ipotizzati:
- **Velocità:** con un blocco a programma il caso di mezzo è 822 mila cicli al secondo. In B si paga sempre, non solo dopo una correzione. Più blocchi insieme: **non misurato**.
- **Tempo:** 468 secondi misurati dalla riga cambiata al programma pronto, caricamento escluso. Per i 5 minuti va accorciata la conversione, che da sola ne prende 332.
- **Copertura:** non è nota. 183 tipi di blocco su 220 ci stanno, ma **provati uno alla volta**; quanti ne stanno insieme non è misurato. Una correzione fuori dal gruppo richiede ancora ore.

## Come è stato controllato
- Letti per intero, rivendicazioni e descrizione: US 12321675, US 11853668, US 10885247. Di US 11003471, US 10990730 e US 10997338 solo le rivendicazioni.
- gstack (forma di `plan-eng-review`, non installata): un giro. Un revisore esterno nuovo, con i soli originali e la domanda: un giro. Stesso verdetto su A, A2 e B, senza conoscere il mio.
- Un programma ha controllato che ogni frase citata qui fra virgolette in inglese stia nell'originale.

# Revisori esterni: la strada per il 5,5× (25/12/2026)

Ogni giro un Claude nuovo, con i soli file e la domanda. Oggetto: `../STRADA-5.5x-25-12.md` e `lab/rtl-fpga/lavori-lanciabili/road/`.

## Giro 1: non pulito, 0 critici, 4 alti, 5 medi, 4 bassi
| Rilievo | Esito |
| --- | --- |
| **ALTO** il confronto "da 3,4× a 4,8-6,1×" mescolava due stime dello scambio | corretto: stesse ipotesi prima e dopo, e il risultato con la stima vecchia |
| **ALTO** "a 14 stadi lo scambio ferma tutto, qualunque cosa si faccia": non contava le scadenze e gli invii anticipati dalle istruzioni ricche | corretto, scadenze aggiunte fra le leve |
| **ALTO** 275-300 MHz contro il limite di 250 del repository; mancava il numero a 229,9 MHz | corretto: 229,9 in cima, sopra 250 tolto |
| **ALTO** la prima prova non diceva con quale scambio, quale ciclo, e la soglia prometteva il 5,5× | riscritta |
| Medi: L provati (3, 4, 7, 14, non 6 e 8); uso dello scambio fuori dalla zona provata; 7 stadi e ultimo dato; UVM sotto 5,2×; ricezione al 7% | corretti |
| Bassi: esponente di Parendi, codice in cache senza fonte, L nei comandi della sintesi, corsia e scambio | corretti |

## Giro 2: non pulito, 0 critici, 3 alti, 7 medi, 7 bassi
| Rilievo | Esito |
| --- | --- |
| **ALTO** "due cicli in volo" non nasconde lo scambio a 9 µs; con 2.288 cicli nessuna leva arriva a 5,5× | corretto, e scritto in cima. Tolta la riserva |
| **ALTO** soglia 2.474 ambigua: due scambi, il compilatore sceglie il periodo, prima pagina diversa dal §7 | riscritta: ciclo senza scambio, ultimo dato con 1.919, un solo L |
| **ALTO** la corsia batteva i 5 stadi in ogni prova salvata, e non era scritto | scritto. Provata anche con lo scambio (`road/results/eight-fpgas-lane-exchange1933.txt`): meglio anche lì. È entrata nella prima prova e nella strada |
| Medi: 353 non basta con la stima vecchia; soglie a 229,9; la previsione cade sulla soglia; lr10 con e senza memoria; 5,9× fuori dalla zona provata; circuito delle istruzioni ricche non stimato; corsia da decidere prima della sintesi | corretti |
| Bassi: −14% e non −15%, percentuale sulle attese, core più pieno, invii a 14 stadi, 940 e 2.884 di due FPGA, limite della doppia via | corretti; il conto dello scambio non allunga l'ultimo invio per le parole ricevute (al massimo +2,4% di 940, cioè 23 cicli): resta così |

## Giro 3: non pulito, 0 critici, 2 alti, 6 medi, 4 bassi
| Rilievo | Esito |
| --- | --- |
| **ALTO** nella zona prevista la prova non decide, e lo spareggio sul periodo boccia sempre | spareggio tolto. Scritto che l'esito più probabile è "non deciso", e che cosa si fa in quel caso |
| **ALTO** "se non passa la corsia, nessuna strada" poggiava su un programma che tratta male lo scambio: con il compilatore vero i 5 stadi (3.150) battono la corsia (3.501) | frase tolta, tabella con il compilatore vero, la corsia non si boccia con quel programma |
| Medi: casi con la stima vecchia in cima; ultimo invio fermo a 940; 242 MHz; 2.288 e uso interno; soglia 820 ottimista; scadenze per lotto e programma da adattare | corretti |
| Bassi: circuito delle istruzioni ricche contro corsia; controllo di `fuse.py`; previsione senza memoria; fonte di Parendi | corretti |

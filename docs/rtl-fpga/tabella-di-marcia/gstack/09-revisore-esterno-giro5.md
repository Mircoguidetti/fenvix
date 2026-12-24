# Revisore esterno, giro 5: sintesi per Mirco (24/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 2 medi, 1 basso, tutti in `SINTESI.md` (S). TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`.

## Controllato
- Date di S uguali a TM §2 e a `calendar.txt`. Costi per fase uguali a P4 §7. 16/04/2027 uguale a P4 §8.
- Totali: 1.752 + 75 + 19 + 110 = 1.956; 3.818 + 75 + 19 + 110 = 4.022.
- **I tre rilievi di `gstack/08` sono corretti in TM:** totale con i 110 € (r. 127), cella "2,7-2,9×" (r. 84), virgola "(2,7-6,4 µs), se passa" (r. 11).
- P4: lette le sezioni 1-5 e 7-9; la 6 in parte (fasi 0-2 e ricerca di parole nelle fasi 3-5). Programmi non rilanciati: letti i risultati salvati. Prezzi e quota AWS non controllati (niente rete).

## Rilievi

**1. ALTO. S dà per chiusa la condizione per andare live, che in TM è una decisione aperta di Mirco, e tace il numero che serve per decidere.**
- S r. 6-7: "Motore: almeno 5,5 volte", "UVM: ... almeno 2,45 volte". Nessuna domanda.
- TM r. 12: con un motore da 5,5× e i pacchetti "circa 4 volte se il banco pesa il 20% del tempo, circa 2,8 se pesa il 50% (STIMATO). È la domanda aperta per Mirco". TM r. 107: "il 5,5× vale per il motore da solo, o anche con UVM?". TM r. 89: "Decide Mirco".
- Conta: per dare 5,5× anche con UVM serve un motore da 7,65-9,30× (banco al 20%), e con il banco al 50% non ci si arriva (TM r. 88).
- Correzione: mettere in S la domanda, i due numeri (circa 4 e 2,8) e il consiglio.

**2. MEDIO. Il 7,8-10,5× ha una sola condizione in S, cinque in TM.**
- S r. 6: "se il circuito regge 250 MHz". TM r. 11 chiede anche 324 core per FPGA, lo scambio stimato, la revisione del programma nuovo e il chip che gira da solo.
- S r. 41 recupera core e scambio come "non verificati"; le ultime due non ci sono. Senza il programma nuovo, a 250 MHz si fa 5,2-6,9× (`clock55.txt`): può mancare il 5,5×.
- Correzione: "se regge 250 MHz e se passa la revisione il programma nuovo (senza: 5,2-6,9×), con il chip che gira da solo".

**3. MEDIO. Nella colonna "Cosa serve da te" mancano sì e soldi.**
- Le cifre in tabella: 442 + 876 + 178 + 110 + 178 + 19 = 1.803. Con le 5 sintesi (75) fa 1.878, non 1.956: mancano i **78 €** (tetto 129) dello scambio su 8 FPGA, che chiedono il sì del giorno (TM r. 118).
- Mancano anche: dire cosa ha risposto AWS ("Adesso", TM r. 106), il sì a riaprire il lavoro fermato il 22/12 (r. 114), la corsia (r. 115), l'accesso AWS (r. 117).
- Correzione: aggiungerli, anche in una riga sola sotto la tabella.

**4. BASSO. Tappa 7: manca metà della prova.**
- S r. 7 e 19: stesso esito e 2,45×. TM r. 27: "almeno 2,45× Verilator **e costo più basso**" (come P4 §2, obiettivo 2).
- Correzione: aggiungere "e costo più basso".

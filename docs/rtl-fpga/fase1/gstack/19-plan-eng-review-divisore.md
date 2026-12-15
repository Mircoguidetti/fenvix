# gstack plan-eng-review: divisore v0 (S7), come si scrive

- Skill: gstack `plan-eng-review` 1.111.7.0 (architettura, qualità, test, prestazioni), 15/12/2026, scritto **prima**
  del codice. Revisore esterno: altra istanza di Claude (registro).
- Già deciso (PROGETTO-fase1 S7, rivisto nei rapporti 01 e 02): KaHyPar 1.3.7 da pip nel `venv`, obiettivo km1,
  k = 2, 4, 8, squilibrio 3%, configurazione `km1_kKaHyPar_sea20.ini` (sha256 `fcac49bf…6466`, MISURATO con
  `sha256sum` il 15/12); esecuzione a pezzi con scambi a giri; prova = stesso hash dello stato dell'interprete intero
  a ogni ciclo; numeri per la fase 2: giri di scambio per ciclo, valori scambiati per ciclo, squilibrio.
- Qui si decidono i dettagli che S7 non fissa.

## Decisioni (deciso da Claude, da rivedere)

**D1. Vertici.** Un vertice per ogni operazione (`nodi`), uno per ogni registro, uno per ogni memoria **insieme a
tutte le sue letture `memr`** (una lettura in un altro pezzo vorrebbe due scambi, domanda e risposta: in v0 la
lettura sta con la sua memoria). Gli ingressi del modulo non sono vertici: arrivano dall'esterno a tutti i pezzi
(nell'FPGA li dà l'host), e non contano come scambi; lo si scrive nei numeri.

**D2. Pesi.** Peso 1 per operazione e per registro; la memoria con le sue letture pesa 1 + numero di letture. È il
lavoro per ciclo in un simulatore a operazioni (fase 2). I bit di memoria per pezzo si stampano a parte (vincolo
di spazio dell'FPGA, da guardare in fase 2), non entrano nel peso v0.

**D3. Iperarchi.** Uno per ogni valore prodotto (operazione, registro) che qualcuno usa: pin = chi lo produce +
chi lo usa (operazioni, il registro di cui è il `next`, la memoria se è abilitazione, indice o dato di una sua
scrittura). Peso 1 per iperarco in v0 (conta i valori, non i bit); i bit scambiati si stampano a parte.

**D4. Esecuzione a pezzi (giudice, in Python).** Ogni pezzo tiene solo i suoi valori: i suoi registri, le sue
memorie, gli ingressi e quello che riceve. Un ciclo: giro 1, ogni pezzo calcola, nell'ordine del file (che è già
topologico: il convertitore crea gli argomenti prima di chi li usa), tutte le operazioni i cui argomenti ha già;
poi i valori calcolati che servono ad altri pezzi passano dalla coda; giro 2, e così via finché tutte le operazioni
sono fatte. Al fronte: i `next` e le scritture calcolati in un pezzo diverso dal padrone del registro o della memoria
passano con un ultimo scambio. Le uscite si leggono dai pezzi che le calcolano. Nessun pezzo legge i valori di un
altro senza la coda (lo si controlla: valore mancante = errore).

**D5. Prova.** Per ogni k e per ogni circuito (test di test_memorie, PicoRV32, Rocket piccolo con il programma di
prova): stesso hash dello stato (registri e memorie) e stesse uscite dell'interprete intero a ogni ciclo, con gli
stessi ingressi del banco. Più un controllo statico: il numero di giri misurato è uguale al cammino più lungo
contato in attraversamenti fra pezzi (calcolato sul grafo).

**D6. Numeri (MISURATI, per la fase 2).** Per k = 2, 4, 8: km1, squilibrio vero (peso massimo / peso medio − 1),
giri per ciclo (fisso: dipende dal grafo), valori e bit scambiati per ciclo (fissi: dipendono dal taglio), più il
tempo di KaHyPar e la sua memoria. Seme fisso (`setSeed(1)`), così il risultato si rifà uguale.

**D7. Dove.** `fnxir/divisore.py` (grafo, KaHyPar, file dei pezzi: una riga per vertice con il pezzo),
`fnxir/a_pezzi.py` (esecuzione D4), `test/test_divisore.py` (D5 sui casi piccoli, k = 2, 4, 8),
`prova_divisore.py` (D5 e D6 su PicoRV32 e Rocket). Nessun cambio a `ops.py` né al formato FNX-IR.

## Alternative scartate
- Leggere le memorie da un altro pezzo (domanda e risposta): due scambi per lettura e un protocollo in più; si
  valuta in fase 2 se le memorie grandi non entrano in un FPGA.
- Peso per bit invece che per operazione: in fase 2 il costo di un'operazione su un processore a parole non cresce
  con i bit fino a 64; si stampa comunque.
- Ingressi come vertici: aggiungono scambi che nell'FPGA non ci sono (l'host scrive in tutti).

## Rischi e piano B
- KaHyPar non rispetta il 3% con vertici pesanti (memoria con molte letture): si stampa lo squilibrio vero; piano B:
  squilibrio 5%, poi memorie grandi divise per pezzo solo in fase 2.
- Troppi giri per ciclo (catene lunghe che attraversano i pezzi): è un numero per la fase 2, non un errore; piano B
  in fase 2 (km1 pesato sui cammini).
- Lentezza del giudice in Python su Rocket: si confrontano meno cicli (es. 2000) e si scrive quanti.

## Test
`test_divisore.py`: per ogni caso di test_memorie (FIRRTL e Verilog) e k = 2, 4, 8: 500 cicli con ingressi casuali,
hash uguale a ogni ciclo; caso rosso: un pezzo che legge un valore che non ha ricevuto deve fermare l'esecuzione
(si toglie a mano un valore dalla coda); controllo statico dei giri.

## Revisore esterno (giro 10): PULITO, 2 BASSO, corretti nel piano
Ha scritto D4 a parte e l'ha confrontato con l'interprete su Rocket piccolo, k = 4, 30 cicli: tutto uguale; valori
scambiati per ciclo = km1 (66 = 66); KaHyPar 0,4-0,5 s, squilibrio 1,2-1,7% (MISURATO dal revisore).
- D3: si tolgono i pin ripetuti (un'operazione che usa due volte lo stesso valore, più letture della stessa memoria
  con lo stesso indirizzo: 17 iperarchi in Rocket) e gli iperarchi con un solo pin; con i pin ripetuti KaHyPar
  avvisa e il km1 esce diverso (74 invece di 66).
- D5: il confronto usa tutto lo stato dell'interprete (`R` e `M`, anche i registri `interno`), non solo `stato()`.

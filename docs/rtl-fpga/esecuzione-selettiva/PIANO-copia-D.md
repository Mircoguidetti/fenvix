# Piano di misura: quanta logica va copiata per l'alternativa D (un solo scambio per ciclo), 16/12/2026

Sì di Mirko al passo: 16/12, ore 10:21 UTC ("si" alla proposta in `RISULTATO.md`).

## Perché

`RISULTATO.md` stima che con l'alternativa D (PIANO-v3 r. 128, metodo RepCut) arriviamo a 4,48× con 2 µs e 3,36× con
10 µs. Il calcolo usa due numeri presi da fuori:
- la logica copiata, 3,81% (RIPORTATO da RepCut su un SoC grande);
- lo squilibrio dei pezzi, 1.

Questa misura li sostituisce con i numeri dei nostri chip.

## Modello D (cosa vuol dire "un solo scambio")

- Ogni elemento di stato appartiene a un solo pezzo (FPGA, k = 8). Sono elementi di stato i registri, le memorie e
  le uscite del modulo.
- In un ciclo il pezzo p calcola da solo:
  - il cono combinatorio di tutti i suoi elementi di stato: `next` dei registri, terne `memw` delle memorie, uscite;
  - il cono si ferma a registri, ingressi e costanti; una `memr` e il cono del suo indirizzo stanno nel cono.
- I registri letti da p ma posseduti da un altro pezzo arrivano con l'unico scambio, al fronte. Si ricavano dai coni
  chiusi, non da `a_pezzi.registri_fuori` (che viene dalla divisione per operazioni: revisore giro 2).
- **Memorie (corretto dopo la review giro 1, CRITICO).** Una `memr` nel cono di p su una memoria m di un altro pezzo
  non si può servire con uno scambio a metà ciclo, quindi in p serve una copia di m. La copia però non richiede di
  calcolare i coni delle scritture di m. Le scritture si applicano solo al fronte, quindi il padrone di m manda le terne
  (en, indirizzo, dato) nello stesso unico scambio, insieme ai registri. È quello che `a_pezzi.serve_fronte` fa già
  per le `memw`. Niente punto fisso.
- **Cosa si conta per ogni pezzo:**
  - operazioni nel cono chiuso (`ops(p)`);
  - registri posseduti; memorie (possedute più copiate) e i loro bit.
  - Carico = operazioni + registri + memorie, lo stesso peso di `misura.Struttura`.

## Numeri in uscita (MISURATI)

1. Logica copiata: Σ_p |ops(p)| / |ops| − 1.
2. Bit di memoria copiati: Σ_p bit(mem(p)) / bit totali − 1. Serve per capire se la memoria dell'FPGA basta.
3. Squilibrio: max_p carico(p) / (carico totale senza copie / k). È il fattore q di `conti_velocita.py`.
4. Bit scambiati per ciclo al fronte. Si sommano:
   - i registri letti da pezzi che non li possiedono;
   - le terne `memw` delle memorie copiate.
   Ogni valore conta una volta per ogni pezzo che lo riceve. `conti_velocita.py` usa 2-10 µs per scambio qualunque sia
   la sua dimensione: è un'ipotesi. Il numero 4 serve a legarla alla misura del passo 3a.
5. La velocità rifatta con `conti_velocita.py`: caso D con q = squilibrio misurato.

## Due modi di dividere (k = 8)

- **M1:** gli elementi di stato tengono il pezzo dato dalla divisione di oggi (`divisore.dividi`, KaHyPar sul grafo
  delle operazioni). Le operazioni si ricavano dai coni.
- **M2 (stile RepCut):**
  - Vertici: gli elementi di stato.
  - Peso del vertice = 1 + Σ, sulle operazioni del suo cono, di 1 / (numero di elementi nel cui cono cade
    l'operazione), arrotondato e scalato per 100. Così la somma dei pesi è circa il numero di operazioni.
  - Correzione della review giro 1 (ALTO): con il peso "1 + cono" le operazioni condivise si contano più volte. KaHyPar
    rispetterebbe ε sui suoi pesi, ma il carico vero resterebbe squilibrato (circa 2 nella prova del revisore).
  - Si riporta anche M2 con peso "1 + cono", per confronto. ε non controlla lo squilibrio vero: lo squilibrio è
    sempre quello misurato sul carico vero (numero 3).
  - Un iperarco per ogni operazione, con pin = gli elementi di stato nel cui cono chiuso cade l'operazione, peso 1.
  - Gli iperarchi con lo stesso insieme di pin si fondono sommando i pesi.
  - KaHyPar km1, stesso file .ini, seme 1, ε = 0,03.
  - km1 pesato = operazioni copiate in più: deve coincidere con il numero 1 calcolato dai coni. È il primo controllo
    incrociato.

## Controlli (una violazione ferma il programma)

- **(a) Due modi indipendenti per i coni:**
  - all'indietro con maschere: per ogni operazione, la maschera degli elementi di stato nel cui cono cade, propagata
    dagli usi agli argomenti in ordine topologico inverso;
  - visita all'indietro da ogni elemento di stato, con insiemi Python.
  - Gli insiemi `ops(p)` devono essere identici.
- **(b) Chiusura statica.** Ogni argomento di ogni operazione in `ops(p)` deve essere:
  - in `ops(p)`, oppure
  - un registro (di p o ricevuto al fronte), un ingresso o una costante, oppure
  - nessun'altra eccezione: anche le `memr` stanno in `ops(p)`, e la loro memoria è posseduta o copiata da p.
  Il `next` e le `memw` delle memorie possedute da p devono stare in `ops(p)`, o essere un registro, un ingresso o
  una costante. Le `memw` delle memorie copiate arrivano dallo scambio.
- **(c) Prova dinamica su Rocket piccolo, 300 cicli.** Ogni pezzo valuta solo le sue operazioni, con una copia propria
  dei registri ricevuti e delle memorie che possiede o copia. Le copie ricevono le terne al fronte. Dopo ogni fronte
  lo stato posseduto e le memorie copiate devono essere uguali a quelli dell'interprete intero.
- **(d)** km1 di M2 uguale a Σ|ops(p)| − |operazioni in almeno un cono|. Il numero 1 si riporta su due basi: tutte
  le operazioni, e solo quelle in almeno un cono (su Pico 2 operazioni non stanno in nessun cono).

## Chip

- Rocket piccolo e Rocket grande: obbligatori, FIRRTL già generati.
- Rocket a 32 core: se la generazione (`lab/rtl-fpga/fase1/rocket/misura_core.sh`) e i coni stanno nel tetto di memoria e in circa 1 ora.
  È il più vicino a lr10 per numero di giri.
- PicoRV32 si fa comunque (secondi), come controllo.

## Stima (da senior, lavoro per lavoro)

| lavoro | tempo | motivo |
|---|---|---|
| programma `copia_d.py` (coni chiusi, M1, M2, controlli a-d) | 3 h | coni e valutazione esistono già in `misura.py` |
| corse Pico, Rocket piccolo, Rocket grande | 0,5 h | `misura.py` girava in 1-2 minuti |
| Rocket 32 core (facoltativo) | 1-2 h | generazione Java più conversione già misurate in fase 1 |
| review gstack, revisore esterno, correzioni | 2-3 h | come la misura di prima |
| totale | circa 1 giorno | |

## Piano B

- **KaHyPar su M2:** la prova del revisore dà 4.014 iperarchi fusi su Rocket grande, al massimo 537 pin, 2-6 s.
  Nessun piano B serve qui.
- **Rocket 32 core troppo grande:** si riporta solo piccolo e grande, scrivendo che il numero di 32 core manca.
- **Copia o squilibrio alti:** è un risultato, non un errore. Si riporta e si rifà la velocità. Il ribilanciamento
  sul carico vero (spostare elementi di stato dal pezzo più carico e rimisurare) è il passo dopo, solo con un nuovo sì
  di Mirko.

## Fuori da questo passo

- Nessun cambio al motore o al compilatore.
- Nessuna spesa.

## Revisione

- Giro 1: `plan-eng-review` (1 CRITICO: memorie con punto fisso; 1 ALTO: peso di M2; 2 MEDIO: piano B inutile, scambio
  indipendente dalla dimensione; 1 BASSO). Revisore esterno: PULITO (3 BASSO: base del controllo d, controllo a mal
  descritto, copie non confrontate in c). Tutti corretti sopra.
- Giro 2: revisore esterno PULITO (1 MEDIO: i registri da ricevere vengono dai coni, non da `a_pezzi`; 2 BASSO:
  percorso, `memr` nel cono). Corretti sopra; li rilegge il revisore del codice.

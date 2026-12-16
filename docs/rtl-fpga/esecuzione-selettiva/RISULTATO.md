# Esecuzione selettiva (il trucco di Lotus): risultato della misura, 16/12/2026

## In breve

Saltare i pezzi con gli ingressi fermi rende il calcolo **1,08-1,44× più veloce (MISURATO, criterio di Lotus;
1,01-1,33× con il criterio più stretto)**. Il numero vale sui 3 chip
che abbiamo, sui cicli in cui il programma gira. Lotus dichiara fino a 2,3× (RIPORTATO in `ceo-review-39x-contro-3x.md`): noi stiamo in basso nella sua
forbice.

C'è però un fatto più importante, trovato durante la misura. **La velocità la decidono gli scambi tra FPGA, non il
calcolo.** Nel nostro disegno ogni ciclo fa tanti scambi quanti sono i giri: 5-6 su Rocket a 1 core, 7 a 32 core, 13 a 64 core
(giri MISURATI, scambi STIMATI dal modello di `a_pezzi.py`), non 1 come nel conto del 39×. lr10 non è misurato.
Con 2 µs a scambio: **3,2-4,2× Verilator con 5-6 scambi**, sopra la soglia di 3×, ma **2,3-2,6× con 13**. Con 10 µs:
1,3-1,7× e sotto 1× (STIMATO). La strada per tornare sopra è già nel piano: l'alternativa D (RepCut), un solo scambio
per ciclo, che riporta a 4,6-6,2× con 2 µs.

Il tempo di uno scambio non è pubblicato. Il piano lo misura nel passo 3a: è il numero che decide.

## Cosa abbiamo misurato

- **Cosa si misura.** Per ogni ciclo e per ogni pezzo del divisore della fase 1 (k = 8, 64 o 256 pezzi), si
  controlla se il pezzo si può saltare.
  - Metodo 1: nessuno stato nel cono del pezzo è cambiato. È un limite basso.
  - Metodo 2b: tutti i valori che entrano nel pezzo sono uguali al ciclo prima. È il criterio di Lotus.
- **Guadagno.** Il guadagno è la somma su tutti i giri del pezzo più lento in quel giro. Prima si conta senza
  salti, poi con i salti, e si fa il rapporto. Un giro aspetta sempre il suo pezzo più lento.
- **Controlli.**
  - Se il metodo 1 dice quieto, anche il 2b deve dire quieto.
  - Un pezzo quieto deve avere operazioni, next e memw uguali al ciclo prima.
  - Una sola violazione ferma la misura. In tutte le corse le violazioni sono state 0.
  - Le memorie sono controllate per intero ogni 1.000 cicli.
- **Corse.** 12.000 cicli dopo il reset. La finestra del metodo 2b sono i cicli 21-2020, dove il programma gira su
  tutti i chip. Programma: `lab/rtl-fpga/esecuzione-selettiva/misura.py`. Risultati: `.../risultati/*.txt`.

Guadagno sul calcolo, cicli della finestra (MISURATO):

| chip | operazioni | k=8 m1 / 2b | k=64 m1 / 2b | k=256 m1 / 2b | frazione saltabile 2b, k=256 |
|---|---|---|---|---|---|
| PicoRV32 | 1.987 | 1,007 / 1,082 | 1,098 / 1,358 | 1,050 / 1,340 | 0,61 |
| Rocket piccolo | 12.477 | 1,170 / 1,178 | 1,329 / 1,441 | 1,181 / 1,368 | 0,70 |
| Rocket grande | 32.565 | 1,120 / 1,172 | 1,140 / 1,246 | 1,164 / 1,372 | 0,75 |

Il guadagno resta basso anche quando molti pezzi sono saltabili. Su Rocket grande a k=256 si può saltare il 75% del
peso, ma il guadagno è solo 1,37×. Il motivo è che in quasi ogni giro almeno un pezzo grosso è attivo, e il giro aspetta
lui. In un caso ideale, con il lavoro attivo ridistribuito tra i core a ogni ciclo, il guadagno sarebbe 1/(1−0,75) = 4×
(STIMATO). Su un FPGA con istruzioni fisse non si può fare.

Le singole operazioni con gli argomenti fermi sono il 78-94% (MISURATO, 2c).

## Dove si ferma la misura

- **Cicli dopo la fine del programma.** Dopo `main`, Rocket esegue `wfi`. I registri cambiati scendono da circa
  43.000 a 1.010 per blocco di 1.000 cicli (piccolo) e da circa 53.000 a 23.000-30.000 (grande), MISURATO
  (`attivita_rocket.py`, `risultati/attivita_rocket.txt`). Per questo
  si usa la finestra (cicli 21-2020). Il metodo 1 su tutti i 12.000 cicli è più alto, ed è scritto nei file ma non
  usato qui.
- **lr10 non è misurato.** I 3 chip sono piccoli, e lr10 può avere più o meno attività.
- **Controlli più deboli del previsto (revisore, BASSO).** I controlli verificano i valori, non il criterio dei coni. Un
  errore nei coni che non cambia valori su questa traccia passerebbe inosservato.
- **Costo della decisione.** Per decidere se saltare, un pezzo confronta in media 6,7-290 valori, secondo chip e k.
  Questo costo non è sottratto dal guadagno.

## La forbice di velocità rifatta (STIMATO)

Il conto del 39× (`ceo-review-39x-contro-3x.md`) aggiungeva un solo scambio da 2-10 µs per ciclo. Ma nel nostro disegno
un ciclo fa uno scambio per ogni attraversamento tra pezzi, più uno al fronte. In `a_pezzi.py` i giri sono
1 + attraversamenti, quindi gli scambi per ciclo sono uguali ai giri (dopo l'ultimo giro non resta niente da scambiare:
provato dal revisore con un contatore, 0 valori). Su 8 FPGA Rocket grande fa 6 giri (MISURATO con `misura.py` e
`prova_divisore.py`); la fase 1 ne contava 5 su un FIRRTL precedente. Quindi 5-6 scambi per ciclo.

Programma: `lab/rtl-fpga/esecuzione-selettiva/conti_velocita.py`, rifatto in due modi (tempi sommati e frequenze in
serie). Ipotesi: calcolo 21,3 µs a ciclo (47 kHz, tetto medio con il lavoro diviso alla perfezione su 3.184 core),
Verilator 9,27 kHz. Il guadagno selettivo è preso in due modi: 1,17 (k=8, la stessa divisione degli scambi) e 1,37
(k=256, più vicino a come il lavoro è diviso fra i core). Applicarlo al tetto è un'estrapolazione.

| scambi per ciclo | guadagno selettivo | 2 µs a scambio | 10 µs a scambio |
|---|---|---|---|
| 1 (conto vecchio) | 1,00 | 4,63× | 3,45× |
| 1 (conto vecchio) | 1,37 | 6,16× | 4,23× |
| 5-6 | 1,00 | 3,24-3,45× | 1,33-1,51× |
| 5-6 | 1,17 | 3,58-3,83× | 1,38-1,58× |
| 5-6 | 1,37 | 3,92-4,23× | 1,43-1,65× |
| 7 (32 core) | 1,00-1,37 | 3,06-3,66× | 1,18-1,26× |
| 13 (64 core, k=4) | 1,00-1,37 | 2,28-2,60× | 0,71-0,74× |

Quindi la forbice 5,6-9,6× del documento sul 39× non regge. Si basava su 2,3× di esecuzione selettiva e su un solo
scambio per ciclo. Con i numeri misurati oggi il bersaglio realistico, con più scambi per ciclo, è **2,3-4,2× se lo scambio dura
circa 2 µs**; con un solo scambio per ciclo (alternativa D) torna **4,6-6,2×**. I giri crescono con i core: su lr10
saranno probabilmente più di 6 (non misurato).

## Come arrivare all'obiettivo

Il risultato è vicino alla soglia di 3×, e la strada passa dagli scambi, non dal calcolo.

0. **Un solo scambio per ciclo (alternativa D del piano, `PIANO-v3.md` r. 128):** copiare un po' di logica nei pezzi
   (RepCut, 3,81% di logica copiata, RIPORTATO) toglie gli scambi in mezzo al ciclo. Con 1 scambio: 4,63-6,16× a 2 µs e
   3,45-4,23× a 10 µs (STIMATO, `conti_velocita.py`). È la strada più forte, ed è già prevista (+2-3 settimane, 0 €).
1. **Misurare lo scambio** (passo 3a del piano, già previsto). Se dura circa 2 µs, siamo sopra la soglia.
2. **Meno giri tra FPGA.** La fase 1 aveva già un piano B per "troppi giri": KaHyPar pesato sui cammini. Ogni giro in
   meno toglie uno scambio su 5-6. Con 3 scambi invece di 6 si arriva a 3,95× con 2 µs e 2,10× con 10 µs; con anche
   il salto selettivo, 5,02× e 2,37× (STIMATO, `conti_velocita.py`). Quanti giri si possono togliere non è misurato.
3. **Il trucco di Lotus vero** non è il salto selettivo, ma i pezzi che non si aspettano tutti a ogni giro (CMB) più le
   fibre a 200 ns. Su F2 le fibre non ci sono.

Prossimo passo possibile, solo con il sì di Mirko: idea C (e-graphs, 4 giorni). Oppure, secondo me più utile, i giri
tra FPGA (punto 2).

## gstack e revisori

- Piano: `plan-eng-review`, 3 giri di revisore esterno (R1: 1 CRITICO, 3 MEDIO, 3 BASSO; R2: 1 ALTO; R3: PULITO).
- Programma `misura.py`: `review` full con gli specialisti (testing, edge-case, manutenibilità e semplificazione,
  prestazioni, affidabilità e cross-cutting; security, data-migration, api-contract, design e state-machines non
  applicabili). 0 CRITICO, 0 ALTO, 4 MEDIO (violazioni che non fermavano la misura, commit non salvato, metodi 1 e 2b
  su cicli diversi, uscita in /tmp) corretti. Revisore esterno sul programma e PicoRV32: PULITO al giro 1 (3 BASSO,
  scritti sopra).
- Rapporto e conti: `review` sui file prodotti e revisore esterno, giro 1 NON PULITO (1 ALTO trovato da tutti e due:
  scambi = giri, non giri + 1; 3 MEDIO: etichetta degli scambi, guadagno preso da un'altra divisione, intervalli che non
  tornavano; 3 BASSO). Tutti corretti qui sopra.
- Giro 2 del revisore esterno: PULITO (1 MEDIO: i giri di Rocket a 1 core applicati a lr10, mancavano i 7 e 13 giri
  già misurati a 32 e 64 core; 1 BASSO: mancava l'alternativa D del piano). Corretti, passano a un revisore nuovo.

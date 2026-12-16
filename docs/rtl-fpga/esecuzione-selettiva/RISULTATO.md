# Esecuzione selettiva (il trucco di Lotus): risultato della misura, 16/12/2026

## In breve

Saltare i pezzi con gli ingressi fermi rende il calcolo **1,05-1,44× più veloce (MISURATO)**. Il numero vale sui 3 chip
che abbiamo, sui cicli in cui il programma gira. Lotus dichiara 1,00-2,31× (RIPORTATO): noi stiamo in basso nella sua
forbice.

C'è però un fatto più importante, trovato durante la misura. **La velocità la decidono gli scambi tra FPGA, non il
calcolo.** Ogni ciclo fa 6-7 scambi (MISURATO su Rocket grande), non 1 come nel conto del 39×. Con 2 µs a scambio
arriviamo a **3,2-3,9× Verilator**, sopra la soglia di 3×. Con 10 µs a scambio scendiamo a **1,3-1,4×** (STIMATO, per
tutti e due).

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
  43.000 a 1.010 per blocco di 1.000 cicli (piccolo) e da circa 53.000 a 23.000-30.000 (grande), MISURATO. Per questo
  si usa la finestra (cicli 21-2020). Il metodo 1 su tutti i 12.000 cicli è più alto, ed è scritto nei file ma non
  usato qui.
- **lr10 non è misurato.** I 3 chip sono piccoli, e lr10 può avere più o meno attività.
- **Controlli più deboli del previsto (revisore, BASSO).** I controlli verificano i valori, non il criterio dei coni. Un
  errore nei coni che non cambia valori su questa traccia passerebbe inosservato.
- **Costo della decisione.** Per decidere se saltare, un pezzo confronta in media 6,7-290 valori, secondo chip e k.
  Questo costo non è sottratto dal guadagno.

## La forbice di velocità rifatta (STIMATO)

Il conto del 39× (`ceo-review-39x-contro-3x.md`) aggiungeva un solo scambio da 2-10 µs per ciclo. Ma nel nostro disegno
un ciclo fa un giro per ogni attraversamento tra pezzi, più il fronte (`a_pezzi.py`). Su 8 FPGA, Rocket grande fa
6 giri (MISURATO con `misura.py` e con `prova_divisore.py`), quindi 7 scambi per ciclo. La fase 1 ne contava 5 su un
FIRRTL precedente: 6 scambi.

Programma: `lab/rtl-fpga/esecuzione-selettiva/conti_velocita.py`, rifatto in due modi (tempi sommati e frequenze in
serie). Ipotesi: calcolo 21,3 µs a ciclo (47 kHz, tetto medio), Verilator 9,27 kHz.

| scambi per ciclo | guadagno selettivo | 2 µs a scambio | 10 µs a scambio |
|---|---|---|---|
| 1 (conto vecchio) | 1,00 | 4,63× | 3,45× |
| 1 (conto vecchio) | 1,37 | 6,16× | 4,23× |
| 6-7 | 1,00 | 3,06-3,24× | 1,18-1,33× |
| 6-7 | 1,37 | 3,66-3,92× | 1,26-1,43× |

Quindi la forbice 5,6-9,6× del documento sul 39× non regge. Si basava su 2,3× di esecuzione selettiva e su un solo
scambio per ciclo. Con i numeri misurati oggi il bersaglio realistico è **3-4× se lo scambio dura circa 2 µs**.

## Come arrivare all'obiettivo

Il risultato è vicino alla soglia di 3×, e la strada passa dagli scambi, non dal calcolo.

1. **Misurare lo scambio** (passo 3a del piano, già previsto). Se dura circa 2 µs, siamo sopra la soglia.
2. **Meno giri tra FPGA.** La fase 1 aveva già un piano B per "troppi giri": KaHyPar pesato sui cammini. Ogni giro in
   meno vale circa 1/7 del tempo di scambio. Con 3 scambi invece di 7 si arriva a 3,95× con 2 µs e 2,10× con 10 µs; con anche
   il salto selettivo, 5,02× e 2,37× (STIMATO, `conti_velocita.py`). Quanti giri si possono togliere non è misurato.
3. **Il trucco di Lotus vero** non è il salto selettivo, ma i pezzi che non si aspettano tutti a ogni giro (CMB) più le
   fibre a 200 ns. Su F2 le fibre non ci sono.

Prossimo passo possibile, solo con il sì di Mirco: idea C (e-graphs, 4 giorni). Oppure, secondo me più utile, i giri
tra FPGA (punto 2).

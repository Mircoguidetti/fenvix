# Esecuzione selettiva (il trucco di Lotus): risultato della misura, 16/12/2026

## In breve

Saltare i pezzi con gli ingressi fermi rende il calcolo **1,08-1,44× più veloce (MISURATO, criterio di Lotus;
1,01-1,33× con il criterio più stretto)**. Il numero vale sui 3 chip
che abbiamo, sui cicli in cui il programma gira. Lotus dichiara fino a 2,3× (RIPORTATO in `ceo-review-39x-contro-3x.md`): noi stiamo in basso nella sua
forbice.

C'è però un fatto più importante, trovato durante la misura e la revisione. **Con gli scambi a giri, come nel
disegno di oggi, la velocità la decidono gli scambi e lo squilibrio fra FPGA in ogni giro, non il calcolo.**
- Ogni ciclo fa tanti scambi quanti sono i giri: 5-6 su Rocket a 1 core, 7 a 32 core, 13 a 64 core (giri MISURATI,
  scambi STIMATI dal modello di `a_pezzi.py`). lr10 non è misurato.
- In ogni giro si aspetta l'FPGA più carico: sulla divisione di Rocket grande in 8 il tempo di calcolo è 2,16 volte
  quello con il lavoro diviso alla perfezione (MISURATO).
- Risultato con 2 µs a scambio: **1,5-2,5× Verilator**, sotto la soglia di 3× (STIMATO).

**La strada per tornare sopra 3× è già nel piano: l'alternativa D (RepCut), un solo scambio per ciclo e niente giri.**
Dà **4,48× con 2 µs e 3,36× con 10 µs** (STIMATO, `conti_velocita.py`), cioè sopra la soglia anche con lo scambio
lento, ma con poco margine a 10 µs. In D il salto selettivo non aiuta: senza giri conta il pezzo attivo più grande, e
quasi sempre ce n'è uno attivo (guadagno 1,0001 a k=8, MISURATO dal revisore giro 4). Quanta logica va copiata sui nostri chip non è ancora misurato (RepCut riporta 3,81%).

Il tempo di uno scambio non è pubblicato. Il piano lo misura nel passo 3a.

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

Il conto del 39× (`ceo-review-39x-contro-3x.md`) aggiungeva un solo scambio da 2-10 µs per ciclo, con il lavoro diviso
alla perfezione. Nel disegno di oggi non è così, per due motivi.
1. **Più scambi.** Un ciclo fa uno scambio per ogni attraversamento tra pezzi, più uno al fronte. In `a_pezzi.py` i giri
   sono 1 + attraversamenti, quindi gli scambi per ciclo sono uguali ai giri. Dopo l'ultimo giro non resta niente da
   scambiare: il revisore l'ha provato con un contatore, 0 valori.
   - Giri a k=8 su Rocket grande: 6 oggi (MISURATO con `misura.py` e `prova_divisore.py`), 5 in fase 1 su un FIRRTL
     precedente.
   - Giri a k=8 su Rocket a 32 core: 7. A 64 core già 13 con k=4 (`fase1/risultati/divisore-rocket-*.txt`).
2. **Squilibrio per giro.** Ogni giro aspetta l'FPGA più carico in quel giro. KaHyPar bilancia il lavoro totale, non
   quello di ogni giro. Su Rocket grande a k=8 la somma sui giri del pezzo più lento è 9.330, contro 34.569 / 8 =
   4.321 con il lavoro diviso alla perfezione: 2,16 volte (MISURATO). Si usa lo stesso 2,16 per gli altri casi
   (STIMATO).

Programma: `lab/rtl-fpga/esecuzione-selettiva/conti_velocita.py`, rifatto in due modi (tempi sommati e frequenze in
serie); uscita in `risultati/conti_velocita.txt`.
- Ipotesi: calcolo 21,3 µs a ciclo (47 kHz, tetto medio con il lavoro diviso alla perfezione su 3.184 core);
  Verilator 9,27 kHz.
- Il guadagno selettivo è 1,00, 1,17 (k=8) o 1,37 (k=256). Applicarlo al tetto è un'estrapolazione.

| caso | scambi per ciclo | 2 µs a scambio | 10 µs a scambio |
|---|---|---|---|
| conto vecchio | 1 | 4,63-6,16× | 3,45-4,23× |
| **alternativa D** (RepCut, +3,81% di logica, salto selettivo inutile) | 1 | **4,48×** | **3,36×** |
| disegno di oggi, con squilibrio 2,16 | 5-6 | 1,86-2,48× | 1,02-1,29× |
| disegno di oggi, con squilibrio 2,16 | 7 | 1,80-2,27× | 0,93-1,04× |
| disegno di oggi, con squilibrio 2,16 | 13 | 1,50-1,81× | 0,61-0,66× |
| se una divisione bilanciasse ogni giro | 5-6 | 3,24-4,23× | 1,33-1,65× |
| se una divisione bilanciasse ogni giro | 7-13 | 2,28-3,66× | 0,71-1,26× |

Ogni intervallo va dal guadagno selettivo 1,00 al guadagno 1,37 (per D solo 1,00).

Ipotesi non verificata: il 21,3 µs suppone il lavoro diviso alla perfezione anche fra i core dentro ogni FPGA. Lo
squilibrio contato qui è solo quello fra le 8 FPGA. Con lo stesso modello a giri, a k=256 lo squilibrio sarebbe 10,5
(revisore giro 4). Se il compilatore non lo evita, tutti i numeri della tabella scendono, D compreso.

Quindi la forbice 5,6-9,6× del documento sul 39× non regge così com'è: si basava su 2,3× di esecuzione selettiva e su
un solo scambio per ciclo. Un solo scambio per ciclo però si può avere, con l'alternativa D: lì la forbice è
**4,48× con 2 µs** e resta sopra 3× anche con 10 µs (3,36×).

## Come arrivare all'obiettivo

Il disegno a giri sta sotto la soglia, ma l'alternativa D del piano ci porta sopra con margine. Le strade, in ordine:

1. **Alternativa D, un solo scambio per ciclo** (`PIANO-v3.md` r. 128, +2-3 settimane, 0 €). Si copia nei pezzi la
   logica che serve, così ogni FPGA calcola tutto il suo ciclo da solo e scambia solo i registri al fronte. Non ci sono
   giri, quindi non c'è nemmeno lo squilibrio per giro. Risultato: 4,48× con 2 µs, 3,36× con 10 µs (STIMATO;
   il salto selettivo qui non aggiunge niente). Il punto da misurare è quanta logica va copiata sui nostri chip a k=8. RepCut riporta 3,81% su un SoC
   grande. Si misura gratis con il codice che c'è (coni di stato di `misura.py`).
2. **Misurare lo scambio** (passo 3a del piano, già previsto). Decide fra il caso 2 µs e il caso 10 µs.
3. **Divisione bilanciata per giro**: KaHyPar pesato sui cammini, il piano B della fase 1. Se togliesse tutto lo
   squilibrio, con 5-6 giri si arriverebbe a 3,24-4,23× con 2 µs (STIMATO). Resta sotto D.
4. **Il trucco di Lotus vero** non è il salto selettivo, ma i pezzi che non si aspettano tutti a ogni giro (CMB) più le
   fibre a 200 ns. Su F2 le fibre non ci sono.

Prossimo passo proposto, solo con il sì di Mirko: misurare la logica da copiare per l'alternativa D su Rocket, gratis,
circa 1 giorno (STIMATO: il codice dei coni esiste già). Idea C (e-graphs, 4 giorni) viene dopo.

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
- Giro 3 del revisore esterno: NON PULITO, 1 ALTO: il calcolo supponeva il lavoro diviso alla perfezione, ma con i giri
  ogni giro aspetta l'FPGA più carico (2,16 volte, rifatto da me con `misura.Struttura`: base 9.330, totale 34.569).
  2 BASSO: mancava il caso a 7 scambi con 10 µs; il costo della logica copiata in D non era contato. Corretti.
- Giro 4 del revisore esterno: PULITO. 1 MEDIO: il guadagno selettivo non vale per D, che non ha giri (misurato
  1,0001): D scende a 4,48× e 3,36×. 1 BASSO: squilibrio fra i core dentro l'FPGA non contato, scritto come ipotesi.
  Corretti, passano a un revisore nuovo.
- Giro 5 del revisore esterno: **PULITO**. 2 BASSO, scritti qui e non corretti nei numeri perché non cambiano le
  conclusioni: (1) D suppone i pezzi bilanciati; con lo squilibrio vero di KaHyPar a k=8 (4.437 contro 4.321, 1,027)
  D scende a 4,37× con 2 µs e 3,30× con 10 µs; (2) il limite alto degli intervalli usa il guadagno di k=256 con i giri
  di k=8, quindi è ottimista; la conclusione "sotto 3×" vale già con il limite basso.

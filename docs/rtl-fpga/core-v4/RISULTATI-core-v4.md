# Core sull'ISA v4 (V = 1): risultati, 22/12/2026

Codice: `lab/rtl-fpga/core-v4/`. Progetto: `PROGETTO-core-v4.md`. Tutto in Verilator, 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** il core RTL fa le stesse scritture del modello C++, a ogni ciclo vero, pause comprese, su tutte le prove
  qui sotto; il modello C++ dà lo stesso stato di quello Python del contratto; due chip veri con una FPGA danno le
  stesse uscite e lo stesso stato dell'interprete della fase 1.
- **NON verificato:** area e frequenza (serve la sintesi, a pagamento, decisa da Mirco); la shell F2 e il DMA; un chip vero diviso su
  più FPGA (serve il compilatore v4, progetto §4); V = 2.
- **La velocità non è misurata qui.** I chip veri passano da una conversione di prova (ingressi in testa, uscite in coda)
  che allunga il periodo.

## Prove
`python3 prove4.py`, uscita intera in `lab/rtl-fpga/core-v4/risultati/prove4.json`.

**2.022 casi, 0 errori** (MISURATO, 23/12, sul circuito della sintesi, con i registri sui fili che arrivano a tutti i core, `PROGETTO-core-v4.md` §2.5): 13.793.720 cicli veri, 66.741 Vcycle, 32.558.576 scritture uguali
a quelle del modello.

| Prova | Casi | Programmi | Vcycle | Effetti confrontati | Pause | Cosa guarda |
| --- | --- | --- | --- | --- | --- | --- |
| alu | 1 | 1 | 0 | 0 | 0 | testo della ALU uguale alla fase 3 |
| circuiti | 1.000 | 491 | 16.250 | 793.101 | 24.068 | circuiti a caso di `genera_v4`, 1-3 FPGA (509 semi saltati: Rn = 512 o programma che non sta) |
| densi | 400 | 400 | 10.123 | 19.112.595 | 11.658 | programmi quasi senza NOP, L 3-14 |
| senza memoria | 20 | 20 | 575 | 640.288 | 884 | due core costruiti senza memoria locale |
| toro 12x8 | 8 | 8 | 144 | 3.569.344 | 200 | 96 core, L = 14 |
| partenze | 40 | 40 | 636 | 1.242.396 | 652 | j e numero di corsa scritti dall'host, anche al giro dei contatori |
| ricarica | 20 | 20 | 464 | 882.869 | 659 | nuovo caricamento, reset a metà corsa |
| ingressi a flusso | 80 | 80 | 2.106 | 16.848 | 220 | fermata con ingressi già mandati |
| uscite lunghe | 40 | 40 | 537 | 310.400 | 65 | raccolta in ritardo, porta lenta |
| periodi corti | 30 | 30 | 1.998 | 24.432 | 0 | periodo da L a L + 8 cicli |
| senza pause | 60 | 60 | 720 | 3.430.166 | 0 | X dal conto del caricatore: 0 pause |
| comandi in corsa | 20 | 20 | 276 | 292.697 | 32 | comandi vietati dell'host |
| partenza piena | 5 | 5 | 55 | 1.320 | 38 | tante scadenze all'inizio |
| stato in anticipo | 28 | 28 | 1.518 | 96.561 | 177 | una FPGA parte molto dopo; 3 casi con DP = 16 e DT = 1, dove l'apertura è al limite |
| attimi | 10 | 355 | 27.421 | 92.260 | 0 | un lotto guardato proprio nel ciclo in cui cambia j, la corsa o lo stato |
| limiti | 28 | 134 | 1.059 | 360.411 | 1.621 | i limiti del progetto §2.7; tabelle fino a 3.000 passi su 4.096, code fino a 316 valori su 512 |
| scambio | 19 | 19 | 247 | 110.279 | 8 | casi peggiori dello scambio trovati dai revisori |
| XSEND a caso | 200 | 200 | 2.600 | 1.574.209 | 878 | con l'X calcolato: 0 pause dopo il primo periodo |
| errori | 8 | 8 | 0 | 0 | 0 | i bit di errore da 1 a 7 (il bit 0 è in "comandi in corsa") |
| rifiuti | 5 | 5 | 12 | 8.400 | 0 | quello che il caricatore rifiuta |

- **Modello C++ contro Python** (`prove_modello.py`): 144 circuiti e 75 programmi densi, 4.268 Vcycle, tutti uguali (156 semi saltati: Rn = 512,
  o programma che non sta nel periodo).
- **Periodi attaccati:** nelle prove "periodi corti" e "senza pause" 0 pause; un periodo comincia al ciclo dopo la fine di quello prima.
- **Scambio dentro la macchina:** il caricatore calcola quanto deve valere X; nelle prove "scambio" e "XSEND a caso" lo scambio misurato non lo
  supera mai. Con le quantità vere di Rocket su 8 FPGA da 96 core (matrice di A2) è 387 cicli se gli `XSEND` sono sparsi
  nel periodo e 788-789 se partono tutti insieme (MISURATO il 23/12 con la consegna nuova, `scambio_a2.py`, uscita in `risultati/scambio-a2.txt`; prima 381 e 787-788): più della stima fatta prima a mano
  (166-588). Il conto del caricatore, che è un limite alto, dà 700 e 1.236. **Corretto il 22/12 sera:** in questa prova i core di arrivo sono a caso; con i core veri di un programma del Rocket sono
  1.128-1.841 cicli, e 749-1.915 in sei programmi se il compilatore divide i valori fra i core (MISURATO, `conti-d4/scambio_vero.txt`; `CONFRONTO-D4-stime.md` §2). In X va sommato il trasporto. Quando partono gli `XSEND` lo ha scelto
  la prova, non un compilatore.

## Guasti
`python3 guasti4.py`: una riga dell'RTL rotta alla volta, poi le prove. **171 presi su 171** (MISURATO il 23/12 con la consegna nuova, `risultati/guasti.txt`): 169 nella corsa intera, gli altri 2 da soli, con prove aggiunte dopo.
La corsa intera ne ha presi 169 su 170: "apertura prima del tempo" (22/12: preso) non si vedeva più, perché la consegna ora scrive uno o più cicli dopo e con le taglie provate il guasto non fa danni. Con DP = 16 e DT = 1
ne fa: `caso_anticipo` lo prende con 8 semi su 8, ed è entrato nelle prove e nella lista.
Il secondo lo ha trovato un revisore (un gruppo di ingressi guardato proprio quando cambia j): lo prende `caso_attimo_ingresso`.
Nel primo giro erano 133 su 134; i guasti che i revisori hanno trovato fuori dalla lista sono entrati nella lista, con una prova che li vede.
Dopo questa corsa nell'RTL sono cambiati solo commenti.

## Chip veri, una FPGA
| Chip | Toro | VCPL v2 → con la conversione di prova | Corsa sul core RTL | Esito |
| --- | --- | --- | --- | --- |
| PicoRV32, firmware intero | 3 × 3, L 14 | 610 → 663 | 625.000 Vcycle, 1.443.880.972 scritture confrontate | uscite uguali all'interprete a ogni Vcycle, 625.125 confronti dello stato intero; firmware "ok" al ciclo 621.533, come nella fase 1 |
| Rocket piccolo | 8 × 8, L 14 | 1.232 → 1.262 | 24.000 Vcycle, 419.193.334 scritture confrontate | uscite uguali a ogni Vcycle, 24.005 confronti dello stato intero (23/12, circuito della sintesi) |

Uscite in `lab/rtl-fpga/core-v4/risultati/chip-pico.txt` e `chip-rocket.txt`. Tutte e due le corse sono del 23/12, sul circuito della sintesi (433.752.750 e 30.936.165 cicli veri: uno in più per ogni corsa, perché il motore si dichiara fermo un ciclo dopo).
Dopo prove, chip e guasti, nel circuito del core è cambiato un commento e una funzione è stata spostata più in alto. La porta dell'host con i registri (`HR = 1`, quella della sintesi) la provano `prove_cl4.py` e il suo banco a caso (`PIANO-sintesi-v4.md` §3).
Le pause in queste corse (una per Vcycle) vengono dagli ingressi reattivi: l'host risponde alle uscite del Vcycle prima.

## Tempo
Stima 18 g da senior (progetto §6). Fatto in mezza giornata di macchina: fuori dal ± 30 %, quindi per la regola di Mirco il codice
conta come "da junior" e la revisione del codice lo rilegge da capo, tutto, non solo le parti nuove.

## Revisione del codice
Un giro = skill gstack `review` completa (tutti gli specialisti) e un revisore esterno, tutti e due su tutta la cartella. Voti: critici / alti /
medi / bassi, solo con la prova. Rapporti in `gstack/`.

| Giro | gstack `review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 0 / 5 / 3 PULITO | 0 / 0 / 2 / 2 PULITO | corretti tutti |
| 2 | 0 / 1 / 1 / 3 NON PULITO | 0 / 0 / 1 / 4 PULITO | corretti tutti; l'alto era `prove_modello.py` che si fermava, non il core |
| 3 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 2 / 0 PULITO | corretti tutti |
| 4 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 0 / 2 PULITO | corretti tutti |
| 5 | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 1 PULITO | corretto (lo stesso rilievo per tutti e due); solo bassi: chiuso qui, prove rifatte |

In nessun giro un programma valido, accettato dal caricatore, ha dato un valore sbagliato. I giri del progetto (9, l'ultimo pulito con soli bassi) sono
in `PROGETTO-core-v4.md` §8.

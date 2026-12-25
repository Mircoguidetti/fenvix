# Compilatore v4, lotti e ordine degli invii: risultati (25/12/2026)

**Stato: codice, prove e misura fatti; chiusi. Giri 3 e 4 puliti per gstack e per il revisore esterno.**

**Esito: gli invii partono presto e lo scambio pesa molto meno.** Il ciclo della macchina contando lo scambio (il **periodo**), con le FPGA che partono insieme, un lotto per coppia:

| Chip | Scambio (X, STIMATO) | Programma di oggi | Con gli invii presto | |
| --- | --- | --- | --- | --- |
| Rocket a 64 core | 1.700 cicli | 5.303 | **4.679** | −11,8 % |
| Rocket a 64 core | 2.666 | 6.269 | **5.645** | −10,0 % |
| lr10 | 1.378 | 3.909 | **2.571** | −34,2 % |
| lr10 | 2.288 | 4.819 | **3.242** | −32,7 % |

Su lr10 con lo scambio veloce il periodo è uguale al solo calcolo: lo scambio sta tutto nascosto. I cicli sono MISURATI dai programmi; X è STIMATO, perché per il trasporto vero fra FPGA serve la quota AWS.
La regola del piano passa: sul Rocket i numeri stanno a +0,04 % da quelli già misurati in `quota-scambio` (soglia +1 %).

Piano: `PIANO-lotti-invii.md`. Codice e uso: `lab/rtl-fpga/compilatore-v4/LEGGIMI.md`. Misura: `lab/rtl-fpga/compilatore-v4/risultati/batches-measure.txt` e `.json`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** con `--exchange` i programmi danno a ogni ciclo i valori dell'interprete (circuiti a caso e il Rocket a 64 core, §1); senza l'opzione esce tutto come prima; il periodo non è mai uscito più lungo di quello del programma di oggi;
  un controllo scritto a parte rilegge i lotti dalle istruzioni finite, a ogni compilazione; il trasporto dentro la macchina (raccolta) sta nei limiti del core v4.
- **NON verificato:**
  - **X**, cioè quanto dura lo scambio: STIMATO. Per questo ci sono due valori per chip.
  - **La macchina che manda mentre calcola**: il modello esegue il programma ISA v2, con lo scambio a fine Vcycle. Prova che i valori sono giusti, non il tempo. Il tempo lo provano la v4 (o la strada B) su RTL.
  - **Il programma del Rocket con lo scambio dopo i giri 10-20**: è quello del 24/12, non rifatto per non ripetere una misura già fatta (§1).
  - **La velocità in cicli del chip simulato al secondo**: qui ci sono cicli per Vcycle, non clock.

## 1. Le prove del piano
| # | Prova | Esito |
| --- | --- | --- |
| L1 | Senza `--exchange` contro la prima parte | **passa**: 563 casi su 563 uguali, tolto l'elenco scritto di cose nuove (`ADDED` in `golden.py`); la prima parte è quella del commit `5714919c`; e 170 circuiti uguali con X = 0 e costo e K a caso |
| L2 | 1.000 circuiti a caso eseguiti, F 1-8, registri pochi, X fino a 3.000 | **passa**: 829 eseguiti e uguali all'interprete, 156 rifiutati come senza `--exchange`, 15 senza stato vivo. Programma diverso da quello di oggi in 726; un rimedio dei registri parte con gli invii presto in 107. 200 circuiti anche dalla riga di comando: 174 programmi e lotti uguali, 25 rifiuti uguali, 1 senza stato vivo |
| L3 | Scambi ricostruiti solo dai lotti | **passa**, sugli stessi circuiti |
| L4 | Tagli contro tutti i tagli possibili | **passa**: 3.000 su 3.000 i migliori. Tagliando ogni coppia per conto suo si finirebbe prima in 128 casi su 894, di più del 5 % in 66. Un caso su quattro ha lotti al più di 1 o 2 righe: in 260 un lotto troppo lungo si evita tagliando. In 140 casi con più di un gruppo i cicli con invii sono da 20 a 40. Un caso su sei usa i numeri più grandi che le opzioni accettano (9 decimali, quasi 1.000 cicli per riga) |
| L5 | Periodo mai più lungo di quello del programma di oggi | **passa**: mai, nemmeno sul chip del giro 1 dove al primo colpo ci sta solo il calendario che manda presto. Più corto in 699; in 23 di questi si sono spostati anche gli alberi. Quello di chi riparte appena può, che non decide la scelta, è più lungo in 52 (di più del 3 % in 7) e più corto in 496 |
| L6 | Raccolta: `_raccolta` del caricatore v4 | **passa**: stessi passi e stesse code in 3.000 casi, e sui lotti veri. In 745 la coda è ancora piena nel Vcycle dopo |
| L7 | Periodo di chi riparte appena può, contro una simulazione | **passa**: 1.500 su 1.500; in 1.046 lo decide un giro di più FPGA |
| L8 | Guasti e `coverage_check.py` | **passa**: 90 guasti su 90 presi, con due gruppi di semi; 4.522 lotti rovinati apposta fanno uscire tutti i 17 tipi di errore del controllo. Regole: i 52 pezzi del §2 del piano, 41 con i loro guasti, 11 che non sono regole. I cambiamenti a macchina sui file nuovi e sulle righe cambiate sono nella corsa intera del 25/12 su GitHub Actions, con quelli della prima parte: tutti visti o spiegati, tranne uno, chiuso con un caso nuovo in `command` |

**Rocket a 64 core, programma vero** (compilato dalla riga di comando con `--exchange 2666`, stato tenuto): uguale all'interprete a ogni ciclo per 300 cicli (76.073 registri e 945 memorie confrontati; ne cambiano 9.410 e 402), VCPL 3.882, periodo 5.645. Log: `risultati/c64-exchange-2666-run.txt`. È il programma del 24/12 e non è stato ricompilato dopo i giri 10-20. Quei giri hanno cambiato come si sistemano da capo le memorie quando non ci stanno: qui ci stanno al primo colpo (nel log non c'è un secondo tentativo), ma che oggi esca lo stesso programma non è provato.

## 2. La misura
X è quanto passa fra l'arrivo dell'ultimo invio e quando l'altra FPGA può ricominciare. "Ognuna appena può": ogni FPGA riparte appena ha i suoi lotti, senza aspettare le altre (strada B). K = lotti al più per coppia.
Due casi per ogni scambio: dati dentro X, oppure X senza il tempo in cui chi manda scrive le righe, più un costo per riga.

| Chip, X, costo di una riga | K | Periodo, insieme | Ognuna appena può | VCPL del solo calcolo | Ultimo invio |
| --- | --- | --- | --- | --- | --- |
| Rocket, 1.700, 0 | 1 | 5.303 → 4.679 (−11,8 %) | 5.299,5 → 4.094,5 | 3.603 → 3.842 | 3.589 → 2.965 |
| Rocket, 1.543, 1,17 | 1 | 5.296 → 4.679 (−11,7 %) | 5.185,4 → 4.039,4 | 3.603 → 3.842 | 3.589 → 2.965 |
| Rocket, 1.543, 1,17 | 2 | 5.155,4 → 4.546,6 (−11,8 %) | 5.095,2 → 3.952,7 | 3.603 → 3.842 | 3.589 → 2.965 |
| Rocket, 1.543, 1,17 | 3 | 5.155,4 → 4.538,4 (−12,0 %) | 5.095,2 → 3.949,2 | 3.603 → 3.842 | 3.589 → 2.965 |
| Rocket, 1.543, 1,17 | 6 | 5.155,4 → 4.538,4 (−12,0 %) | 5.095,2 → 3.949,2 | 3.603 → 3.842 | 3.589 → 2.965 |
| Rocket, 2.666, 0 | 1 | 6.269 → 5.645 (−10,0 %) | 6.265,5 → 5.050 | 3.603 → 3.882 | 3.589 → 2.965 |
| Rocket, 2.431, 1,75 | 1 | 6.262 → 5.645 (−9,9 %) | 6.124,1 → 4.967,6 | 3.603 → 3.882 | 3.589 → 2.965 |
| Rocket, 2.431, 1,75 | 2 | 6.051,6 → 5.459,1 (−9,8 %) | 5.989 → 4.846,6 | 3.603 → 3.882 | 3.589 → 2.965 |
| Rocket, 2.431, 1,75 | 3 | 6.051,6 → 5.434,6 (−10,2 %) | 5.989 → 4.832,5 | 3.603 → 3.882 | 3.589 → 2.965 |
| Rocket, 2.431, 1,75 | 6 | 6.051,6 → 5.434,6 (−10,2 %) | 5.989 → 4.832,5 | 3.603 → 3.882 | 3.589 → 2.965 |
| lr10, 1.378, 0 | 1 | 3.909 → 2.571 (−34,2 %) | 3.540,3 → 2.571 | 2.556 → 2.571 | 2.517 → 1.168 |
| lr10, 1.329, 1,17 | 1 | 3.871,7 → 2.571 (−33,6 %) | 3.502,7 → 2.571 | 2.556 → 2.571 | 2.517 → 1.168 |
| lr10, 1.329, 1,17 | 2 | 3.862,3 → 2.571 (−33,4 %) | 3.385,3 → 2.571 | 2.556 → 2.571 | 2.517 → 1.168 |
| lr10, 1.329, 1,17 | 3 | 3.862,3 → 2.571 (−33,4 %) | 3.385,3 → 2.571 | 2.556 → 2.571 | 2.517 → 1.168 |
| lr10, 1.329, 1,17 | 6 | 3.862,3 → 2.571 (−33,4 %) | 3.385,3 → 2.571 | 2.556 → 2.571 | 2.517 → 1.168 |
| lr10, 2.288, 0 | 1 | 4.819 → 3.242 (−32,7 %) | 4.450,3 → 3.190,5 | 2.556 → 2.884 | 2.517 → 940 |
| lr10, 2.216, 1,75 | 1 | 4.764,5 → 3.234,9 (−32,1 %) | 4.395,3 → 3.159,7 | 2.556 → 2.884 | 2.517 → 940 |
| lr10, 2.216, 1,75 | 2 | 4.750,5 → 3.184 (−33,0 %) | 4.276,7 → 3.129 | 2.556 → 2.884 | 2.517 → 940 |
| lr10, 2.216, 1,75 | 3 | 4.750,5 → 3.177 (−33,1 %) | 4.276,5 → 3.126 | 2.556 → 2.878 | 2.517 → 940 |
| lr10, 2.216, 1,75 | 6 | 4.750,5 → 3.175 (−33,2 %) | 4.276,5 → 3.123 | 2.556 → 2.878 | 2.517 → 940 |

- **Il VCPL del solo calcolo si allunga un po'** (Rocket da 3.603 a 3.842-3.882, lr10 da 2.556 a 2.571-2.884): è il prezzo di far partire presto gli invii. Su una macchina che non manda mentre calcola si compila con X = 0.
- **K di serie: 2.** È il più piccolo entro l'1 % del meglio su tutti e due i chip; il terzo lotto toglie meno dello 0,5 %.
- **Strada B vera** (la consegna si fa a motore fermo; conto di `conti_d4.py` FPGA per FPGA, passi contati sui lotti fatti qui): Rocket 5.307 → 4.964 e 6.273 → 5.649; lr10 3.913 → 2.770 e 4.823 → 3.246.
  Con lo scambio veloce a decidere è la consegna (Rocket, FPGA 3: 1.090 passi), non lo scambio: un ordine delle voci che aiuta chi riceve toglierebbe altri cicli. È lavoro di `XRCV` o della strada B.
- **Raccolta del core v4:** al più 1.882 passi (tetto 4.096) e 60 valori in coda (tetto 512). **Registri:** nessun rimedio parte; la rete arriva a 241 registri su 256 nel peggiore dei candidati del Rocket (193 nel programma di oggi, senza invii presto): sta, ma il margine è poco.

## 3. La maschera delle memorie per la sintesi (il resto di O8)
`memory_mask.py --torus 12x8 --every 4` stampa il valore di `MEM_MASK`: i core da costruire con la memoria, presi dalla stessa funzione del compilatore. Per 12 × 8 e N 4 è `2048'h444111444111444111444111`.
La prova: `controlla_misure` del caricatore accetta un core costruito con quella maschera e ne rifiuta uno a cui manca una memoria usata (75 FPGA). **Metterla nei comandi della sintesi tocca a chi ha la CL:** oggi `MEM_MASK` è tutta a 1, quindi la sintesi conta le memorie in tutti i core.

## 4. Revisioni
| Giro | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 2 / 1 / 5 NON PULITO (`gstack/35`) | 0 / 3 / 2 / 3 NON PULITO (`gstack/35b`) | nessun programma sbagliato. Corretti i cinque alti diversi, sotto |
| 2 | 0 / 1 / 1 / 4 NON PULITO (`gstack/36`) | 0 / 2 / 1 / 4 NON PULITO (`gstack/36b`) | nessun programma sbagliato e nessun difetto alto nel compilatore: i tre alti sono regole che si potevano rompere con le prove verdi. Sotto |
| 3 | 0 / 0 / 1 / 1 **PULITO** (`gstack/37`) | 0 / 0 / 1 / 2 **PULITO** (`gstack/37b`) | corretti anche i medi e i bassi, sotto |
| 4 | 0 / 0 / 1 / 1 **PULITO** (`gstack/38`) | 0 / 0 / 1 / 1 **PULITO** (`gstack/38b`) | solo le correzioni del giro 3. Il medio, lo stesso per tutti e due, è scritto come limite; il basso ha la sua prova |

### Dopo il giro 1
- **Il controllo mangiava la memoria (alto di gstack, medio dell'esterno).** Con pochi cicli di calcolo e molto scambio la raccolta non sta dietro al Vcycle, e il controllo simulava 10.000 Vcycle tenendo tutto: un chip valido finiva la memoria, anche senza `--exchange`. Ora in quel caso si ferma subito, e negli altri bastano 8 Vcycle.
- **Periodo più lungo di quello di oggi (alto dell'esterno).** Se al primo colpo ci stava solo il calendario che manda presto, quello di oggi non si cercava più: 96 cicli contro 90. Ora si cerca sempre; su quel chip il periodo non è più lungo di quello di oggi.
- **Chip rifiutato quando il programma di oggi andava bene (alto dell'esterno).** Il programma più corto superava i passi della raccolta. Ora, prima di rifiutare, si prova quello di oggi. Se non va neanche quello, il rifiuto dice che cosa fare, ed è scritto nel LEGGIMI.
- **Dieci guasti della prima parte non entravano più nel codice (alto di gstack).** Riscritti e presi. `coverage_check.py rules` ora prova a metterli tutti.
- **`--row-cost` con 16 cifre (alto dell'esterno, medio di gstack).** I conti uscivano dai 64 bit: errore di Python o tagli peggiori. Ora si accettano al più 9 decimali e 1.000 cicli, con un messaggio chiaro, e le prove usano quei numeri.
- **Bassi.** Corrette le frasi: 23 circuiti dentro i 699 e non in più, i tipi di errore del controllo erano 18 e non 20 (ora 17, due uniti), 193 registri e non 194, che cosa è cambiato ai giri 10-20.
- **Cambiamenti a macchina.** La corsa su GitHub Actions ne aveva trovati molti che nessuna prova vedeva, quasi tutti nei file nuovi: chiusi con prove nuove, con codice più semplice, o in `mutants.txt` con il motivo.

### Dopo il giro 2
- **Il ripiego sul programma di oggi (due alti e un medio).** Il codice faceva le cose giuste, ma tre regole non erano guardate: solo i limiti del core v4 fanno provare il programma di oggi, quello provato è proprio quello di oggi, e un errore ferma anche senza `--exchange`. **Cambio di metodo:** invece di aggiungere un caso alla volta, la decisione è stata ridotta a due funzioni piccole, le stesse in memoria e su disco, e la prova `stopped` fa tutti i casi (errore dei lotti, errore degli altri controlli, solo limiti, al primo tentativo o a tutti e due, con e senza l'opzione, senza un programma di oggi). La scelta del programma di oggi si confronta con la regola riscritta a parte su 3.000 casi.
- **Più di 8.160 parole fra due FPGA (medio di gstack).** Con costo 0 usciva sempre un lotto solo, e il chip si rifiutava. Ora si taglia, se i lotti chiesti bastano; il consiglio nel rifiuto è corretto. Il chip del revisore, 9.000 parole, compila. Sui programmi misurati non cambia niente: al più 4.480 parole per FPGA.
- **Bassi.** `--row-cost 1e99999999` non rispondeva: ora gli esponenti si rifiutano subito. Tolto da `mutants.txt` un motivo falso. Corretti i numeri dei cambiamenti e la durata delle prove.
- **Sei guasti nuovi**, tutti presi. I cambiamenti a macchina sulle funzioni toccate sono tutti visti o spiegati (provati qui; la corsa intera è su GitHub Actions).

### Dopo il giro 3
- **Memoria (medio di gstack).** La regola delle 255 righe usava tabelle grandi quanto il quadrato dei cicli con invii, anche con costo 0 e senza `--exchange`: un chip costruito apposta con 12.000 parole fra due FPGA finiva la memoria. Con costo 0 quelle tabelle non servono: ora basta una passata, 0,02 secondi e 34 MiB su 12.000 cicli.
- **1.024 righe per verso (medio dell'esterno): resta un limite, scritto nel LEGGIMI.** Ogni lotto in più può costare una riga, e con un'FPGA al 99 % del tetto (2.336 parole a ciascuna di altre 7) il taglio la porta oltre: rifiutata con K 2, compila con `--batches 1`. Non si cambia K da soli perché K l'ha chiesto chi compila; il rifiuto e il LEGGIMI ora dicono di provarne un altro. I chip misurati sono al 27 % del tetto (4.480 parole su 16.384).
- **Bassi.** Prove dei tagli con 20-40 cicli e del costo a 9 cifre scritto nel file; il tetto vero delle parole nel LEGGIMI.
- **Resta scritto:** con un costo maggiore di 0 la ricerca dei tagli usa memoria e tempo con il quadrato dei cicli con invii: 4.000 cicli, 687 MB e 2 secondi con K 2, 945 MB e 33 secondi con K 7 (misurato dal revisore).
- **Tre guasti nuovi**, presi.

### Dopo il giro 4
- **Con costo 0 il taglio può costare qualche riga in più (medio di tutti e due), scritto come limite.** Si taglia all'ultimo ciclo possibile, e può dividere anche coppie che starebbero in un lotto. Un chip costruito apposta (8.200 parole a una FPGA e 1.344 a ciascuna di altre 6: 16.264 su 16.384) compilava prima dell'ultima correzione e ora supera di 6 righe il tetto di 1.024: rifiutato con ogni K.
  Non si corregge perché serve insieme una coppia oltre 8.160 parole e un'FPGA oltre circa il 98 % del tetto, mentre i chip misurati sono al 27 %; la ricerca esatta è quella che finiva la memoria. Se un chip vero ci arriva, si sceglie il taglio con meno righe fra quelli con gli stessi gruppi.
- **Il taglio con costo 0 e tanti cicli (basso di tutti e due)** non era guardato da nessuna prova: aggiunti i casi e il guasto.

### Rilettura finale (rapporti 39 e 39b)
- **Foglio di passaggio e ultime modifiche: puliti per tutti e due.** gstack 0/0/3/4, revisore esterno 0/0/1/7 (critici/alti/medi/bassi), tutti corretti. I medi erano nel foglio.
- **Con costo 0 le prove dei tagli non andavano oltre 4 gruppi (basso):** un limite messo apposta a 4 passava. Ora con costo 0 K arriva a 7 e in 9 casi servono proprio 7 gruppi: un limite messo a 4, 5 o 6 fa fallire la prova (57, 33 e 9 casi sbagliati).
- **Seconda rilettura (rapporti 40 e 40b): puliti tutti e due,** 0/0/0/3 e 0/0/0/2. I bassi, corretti: la prova appena detta si fermava a 5 gruppi, una citazione sbagliata nel foglio, una frase vecchia nei risultati della prima parte. Due giri di fila con soli dettagli: al posto di un terzo giro uguale c'è la prova automatica con i tre limiti.
- **Rilettura della corsa intera (rapporti 41 e 41b): puliti tutti e due,** 0/0/0/3 e 0/0/0/4: un conto sbagliato di uno e tre frasi vecchie, corretti.

## 5. Cosa resta
`XRCV`, scadenze e formato v4: li fa A3, che aspetta il via di Mirco (`PASSAGGIO.md` §2). Con le scadenze i tagli dei lotti e l'ordine delle voci si rivedono.

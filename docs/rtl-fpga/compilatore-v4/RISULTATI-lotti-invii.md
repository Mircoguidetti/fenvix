# Compilatore v4, lotti e ordine degli invii: risultati (25/12/2026)

**Stato: codice, prove e misura fatti; revisione in corso (giro 1).**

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
- **Verificato:** con `--exchange` i programmi danno a ogni ciclo i valori dell'interprete (circuiti a caso e il Rocket a 64 core, §1); senza l'opzione esce tutto come prima; il periodo non è mai più lungo di quello del programma di oggi;
  un controllo scritto a parte rilegge i lotti dalle istruzioni finite, a ogni compilazione; il trasporto dentro la macchina (raccolta) sta nei limiti del core v4.
- **NON verificato:**
  - **X**, cioè quanto dura lo scambio: STIMATO. Per questo ci sono due valori per chip.
  - **La macchina che manda mentre calcola**: il modello esegue il programma ISA v2, con lo scambio a fine Vcycle. Prova che i valori sono giusti, non il tempo. Il tempo lo provano la v4 (o la strada B) su RTL.
  - **La velocità in cicli del chip simulato al secondo**: qui ci sono cicli per Vcycle, non clock.

## 1. Le prove del piano
| # | Prova | Esito |
| --- | --- | --- |
| L1 | Senza `--exchange` contro la prima parte | **passa**: 563 casi su 563 uguali, tolto l'elenco scritto di cose nuove (`ADDED` in `golden.py`); la prima parte è quella del commit `5714919c`; e 170 circuiti uguali con X = 0 e costo e K a caso |
| L2 | 1.000 circuiti a caso eseguiti, F 1-8, registri pochi, X fino a 3.000 | **passa**: 829 eseguiti e uguali all'interprete, 156 rifiutati come senza `--exchange`, 15 senza stato vivo. Programma diverso da quello di oggi in 726; un rimedio dei registri parte con gli invii presto in 107. 200 circuiti anche dalla riga di comando: 174 programmi e lotti uguali, 25 rifiuti uguali, 1 senza stato vivo |
| L3 | Scambi ricostruiti solo dai lotti | **passa**, sugli stessi circuiti |
| L4 | Tagli contro tutti i tagli possibili | **passa**: 1.500 su 1.500 i migliori. Tagliando ogni coppia per conto suo si finirebbe prima in 100 casi su 646, di più del 5 % in 52 |
| L5 | Periodo mai più lungo di quello del programma di oggi | **passa**: mai. Più corto in 699, più 23 solo spostando gli alberi. Quello di chi riparte appena può, che non decide la scelta, è più lungo in 52 (di più del 3 % in 7) e più corto in 496 |
| L6 | Raccolta: `_raccolta` del caricatore v4 | **passa**: stessi passi e stesse code in 600 casi, e sui lotti veri |
| L7 | Periodo di chi riparte appena può, contro una simulazione | **passa**: 1.500 su 1.500; in 1.046 lo decide un giro di più FPGA |
| L8 | Guasti e `coverage_check.py` | **passa**: 74 guasti su 74 presi, con due gruppi di semi; 4.344 lotti rovinati apposta fanno uscire tutti i 20 tipi di errore del controllo. Regole: i 49 pezzi del §2 del piano, 38 con i loro guasti, 11 che non sono regole. I cambiamenti a macchina sui file nuovi e sulle righe cambiate girano su GitHub Actions con quelli della prima parte: **non ancora finiti** |

**Rocket a 64 core, programma vero** (compilato dalla riga di comando con `--exchange 2666`, stato tenuto): uguale all'interprete a ogni ciclo per 300 cicli (76.073 registri e 945 memorie confrontati; ne cambiano 9.410 e 402), VCPL 3.882, periodo 5.645. Log: `risultati/c64-exchange-2666-run.txt`. Compilato con il codice di prima dei giri 10-19 della prima parte e non rifatto dopo: quei giri non hanno cambiato nessuno dei casi fissati che già compilavano (L1).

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
- **Raccolta del core v4:** al più 1.882 passi (tetto 4.096) e 60 valori in coda (tetto 512). **Registri:** nessun rimedio parte; la rete arriva a 241 registri su 256 nel peggiore dei candidati del Rocket (oggi 194 nel programma uscito): sta, ma il margine è poco.

## 3. La maschera delle memorie per la sintesi (il resto di O8)
`memory_mask.py --torus 12x8 --every 4` stampa il valore di `MEM_MASK`: i core da costruire con la memoria, presi dalla stessa funzione del compilatore. Per 12 × 8 e N 4 è `2048'h444111444111444111444111`.
La prova: `controlla_misure` del caricatore accetta un core costruito con quella maschera e ne rifiuta uno a cui manca una memoria usata (75 FPGA). **Metterla nei comandi della sintesi tocca a chi ha la CL:** oggi `MEM_MASK` è tutta a 1, quindi la sintesi conta le memorie in tutti i core.

## 4. Revisioni
| Giro | gstack `review` completa | Revisore esterno | Dopo |
| --- | --- | --- | --- |

## 5. Cosa resta
`XRCV`, scadenze e formato v4: aspettano il risultato della sintesi di prova. Con le scadenze i tagli dei lotti e l'ordine delle voci si rivedono.

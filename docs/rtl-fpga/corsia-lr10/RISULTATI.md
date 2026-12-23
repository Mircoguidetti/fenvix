# La corsia su lr10 vero: quanto scende il VCPL della macchina (23/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip.
Qui non ci sono numeri di mercato. Piano: `PIANO.md`. Programmi e uscite: `lab/rtl-fpga/corsia-lr10/` (`esegui.sh` rifà tutto). Costo 0 €.
**La regola per decidere:** le soglie e i punti 1 e 2 sono scritti prima. Nel punto 3 (6 semi) la parte "non serve" è stata aggiunta dopo aver visto le FPGA 5 e 6 a 315 core, seme 1, ma il punto 3 non è servito.
Il punto 4 (vale il numero della ricerca lunga) è cambiato dopo le stesse due corse, e pesa: con la ricerca di prima la
FPGA 6 era a 2.541, con quella lunga è a 2.194 (`PIANO.md`, "Cosa è cambiato"). La ricerca lunga è la stessa a 315 e a 420 core.
Compilatore, motore, ISA, RTL, piano e file della corsia non sono cambiati.

**È una misura, non un passo del piano:** la corsia non è una voce di `PIANO-v4.md`. Se metterla nel piano lo decide Mirco.

La **corsia** è un core speciale, uno per FPGA: 8 istruzioni per ciclo, risultato pronto dopo 4 cicli invece di 14. Ci vanno le istruzioni che si aspettano una con l'altra. Il **VCPL** sono i cicli del motore per
ogni ciclo del chip simulato: più è basso, più si va veloci.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** il VCPL del calendario di lr10 senza stato morto, tutte e 8 le FPGA, 3 semi di KaHyPar, memorie in 1 core su 4 (O8, N 4), corsia a 8 posti con Lf 4: a 331 core senza corsia, a 315 e a 420 con la
  corsia; in più 420 senza corsia. Ogni calendario è ricontrollato da un altro programma che non usa gli archi del compilatore: 0 errori su tutti. Registri, `SEND` e core che parlano con la corsia.
- **MISURATO prima, da un altro lavoro** (`../corsia-calendario/registri/RISULTATI.md`): la corsia da sola regge 250 MHz (Vivado, Lf 4).
- **STIMATO:** la velocità (il tempo di scambio fra le FPGA, t_x, è una stima), i core per FPGA e i LUT.
- **NON verificato:** la frequenza con corsia, incroci e core normali insieme nella stessa FPGA (serve Vivado, fase 3); il programma vero sul motore (qui c'è il calendario, non le istruzioni codificate; i revisori
  però hanno eseguito alcuni calendari con valori a caso, 0 errori); che 420 core stiano in una FPGA; altri chip con questa ricerca.

## In breve

1. **La corsia serve su lr10** (regola: almeno 5% di velocità come mediana, e più veloce in tutti e tre i semi). A 315 core la macchina scende da **2.570 a 2.200** cicli (mediana di 3 semi: 2.194, 2.200, 2.202), cioè il 14% in meno.
   In velocità è **1,13 volte** (t_x 2,74; 1,10 con 6,38; 1,17 senza scambio). Contro lo stesso 331 core con la priorità corretta, che è il confronto della regola (2.549, 2.814, 2.555): 1,123, 1,213 e 1,122,
   mediana **1,12**.
2. **Con la corsia i core oltre 331 servono** (stessa regola; misurato, non è una garanzia: §2). Da 315 a 420 core la macchina scende da 2.200 a **1.933** (1.933, 1.950, 1.931), cioè **1,10 volte** più veloce (1,07 con 6,38; 1,14 senza scambio).
   Tutto insieme, 420 core con la corsia contro 331 senza: **1,24 volte**.
3. **Senza corsia, con questo calendario, i core in più non servono alla macchina**, come in O8: 420 contro 331 fa 0,96, 1,04 e 1,03 volte. Quasi tutte le FPGA scendono (22 coppie su 24),
   ma quella che comanda, la 5, sale nel seme 1 (2.549 → 2.685) e scende poco negli altri due.
4. **Il costo della corsia:** circa 17-22 core normali per FPGA. Ne restano 314 se il circuito si fa su misura, 309 se è uno solo per tutte le FPGA (STIMATO); la misura è a 315.
5. **Raccomandazione:** mettere la corsia nella lista dei passi dopo la fase 2, con la sintesi di 315 core più corsia insieme come prima prova. I 420 core vengono dopo e chiedono anche una logica più piccola del 33-37%.

## 1. VCPL di ogni FPGA (MISURATO)

| Core, corsia | Seme | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | **Macchina** |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 331 senza corsia | 1 | 2.481 | 2.497 | 2.398 | 2.540 | 2.505 | 2.549 | 2.549 | 2.529 | **2.549** |
| 331 senza corsia | 2 | 2.523 | 2.556 | 2.264 | 2.516 | 2.498 | 2.814 | 2.546 | 2.494 | **2.814** |
| 331 senza corsia | 3 | 2.510 | 2.535 | 2.275 | 2.522 | 2.521 | 2.555 | 2.538 | 2.548 | **2.555** |
| 315 con la corsia | 1 | 2.185 | 2.161 | 1.624 | 2.160 | 2.163 | 1.578 | 2.194 | 2.171 | **2.194** |
| 315 con la corsia | 2 | 2.154 | 2.168 | 1.642 | 2.142 | 2.178 | 1.612 | 2.200 | 2.172 | **2.200** |
| 315 con la corsia | 3 | 2.156 | 2.162 | 1.606 | 2.188 | 2.194 | 1.629 | 2.202 | 2.172 | **2.202** |
| 420 con la corsia | 1 | 1.931 | 1.929 | 1.473 | 1.912 | 1.919 | 1.448 | 1.933 | 1.893 | **1.933** |
| 420 con la corsia | 2 | 1.935 | 1.912 | 1.485 | 1.903 | 1.938 | 1.447 | 1.950 | 1.934 | **1.950** |
| 420 con la corsia | 3 | 1.900 | 1.896 | 1.490 | 1.923 | 1.899 | 1.442 | 1.931 | 1.927 | **1.931** |
| 420 senza corsia | 1 | 2.289 | 2.235 | 2.176 | 2.269 | 2.268 | 2.685 | 2.519 | 2.258 | **2.685** |
| 420 senza corsia | 2 | 2.291 | 2.576 | 2.116 | 2.255 | 2.322 | 2.674 | 2.320 | 2.300 | **2.674** |
| 420 senza corsia | 3 | 2.281 | 2.289 | 2.073 | 2.300 | 2.281 | 2.476 | 2.302 | 2.272 | **2.476** |

La macchina va al passo della FPGA più lenta. Il 331 senza corsia ha già la stessa priorità corretta che usa la corsia (30 giri): senza, il seme 1 è a 2.570, lo stesso numero di O8.
Il 2.814 del seme 2 viene dalla sola FPGA 5, dove il calendario senza corsia è lontano dal suo limite (2.214): per questo decide la mediana e non il numero migliore.

## 2. Velocità della macchina (STIMATO)

Velocità = (VCPL_a / 250 + t_x) / (VCPL_b / 250 + t_x), in µs. t_x 2,74 e 6,38 sono le stime di `../lr10-fnxir/RISULTATI-LR10.md` §4; con t_x 0 si ha il limite alto.

| Da → a | Seme 1 | Seme 2 | Seme 3 | **Mediana, t_x 2,74** | t_x 0 | t_x 6,38 |
| --- | --- | --- | --- | --- | --- | --- |
| 331 senza corsia → 315 con la corsia | 1,123 | 1,213 | 1,122 | **1,123** | 1,162 | 1,094 |
| 315 con la corsia → 420 con la corsia | 1,100 | 1,095 | 1,104 | **1,100** | 1,135 | 1,074 |
| 331 senza corsia → 420 con la corsia | 1,235 | 1,328 | 1,239 | **1,239** | 1,323 | 1,177 |
| 331 senza corsia → 420 senza corsia | 0,960 | 1,042 | 1,025 | **1,025** | 1,032 | 1,019 |
| 420 senza corsia → 420 con la corsia | 1,287 | 1,275 | 1,208 | **1,275** | 1,371 | 1,204 |

**Il caso peggiore per ogni risposta.** Il `limite` è il VCPL sotto il quale non si scende con quella divisione. Con la corsia vale solo per l'insieme di istruzioni messo nella corsia: un insieme diverso può andare più in basso.
- Risposta 1: se il 331 senza corsia arrivasse al suo limite (2.416-2.441) e la corsia restasse com'è, la corsia andrebbe ancora **1,074-1,086** volte più veloce. Per queste tre divisioni la risposta non dipende dal nostro calendario.
- Risposta 2: se i 315 core arrivassero al limite dell'insieme trovato (2.099-2.111) e i 420 restassero come sono, i 420 andrebbero **1,061-1,068** volte più veloci. Con il limite più basso visto nel seme 1 (2.059,
  con un altro insieme) sarebbe **1,048**. Quindi non è una garanzia: una ricerca migliore solo a 315 core potrebbe portare il guadagno sotto il 5%.
- **Prova contraria, fuori dalla regola** (MISURATO, FPGA 6 e 0, seme 1, `risultati/lunga-s1.jsonl`): stesso programma, ricerca più lunga e più fine (8 catene invece di 16, 5 giri per passo invece di 3, pazienza 60 invece di 40; 10-12 minuti a corsa), 0 errori al ricontrollo.
  A 315 core quasi non cambia (FPGA 6: 2.194 → 2.203; FPGA 0: 2.185 → 2.171), a 420 scende ancora (1.933 → 1.885; 1.931 → 1.886). Su queste due FPGA cercare di più allarga il guadagno dei 420 core, non lo stringe.

Margine sul traguardo di 27,8 kHz (3 volte il miglior Verilator), con t_x 2,74 e 6,38, mediana dei semi: 331 senza corsia 3,25 e 2,89; 315 con la corsia 3,77 e 3,36; 420 con la corsia 4,30 e 3,83; 420 senza corsia 3,11 e 2,77. Sopra 1 il traguardo è raggiunto. È lo stesso conto di `../lr10-fnxir/RISULTATI-LR10.md` §4.

## 3. Perché adesso i core in più servono

- **Senza corsia** la coda del calendario tiene fermo il VCPL: poche istruzioni si aspettano una con l'altra e quasi tutti i core sono fermi. Nella FPGA 5 a 331 core, seme 1, negli ultimi quattro decimi del calendario lavora
  l'8%, il 4%, l'1% e lo 0% dei core (MISURATO dal revisore, `gstack/08`). Core in più accorciano il calendario di quasi tutte le altre FPGA, ma non questa coda.
- **Con la corsia** si accorcia la catena che finisce per ultima: nella FPGA 6 prima ha 56 istruzioni da 14 cicli, dopo ne ha 35 da 4 e 10 da 14 (`gstack/08`). La fila più lunga (90 istruzioni, 1.260 cicli) resta
  nei core normali in 7 FPGA su 8 (seme 1, 315 core): lì non è lei che comanda. Nella FPGA 5 è di 99 e per due terzi va nella corsia. Il lavoro per core pesa di più: nella FPGA 6, seme 1, il core più carico passa da 1.915 nodi a 315 core a 1.404 a 420, e il VCPL da 2.194 a 1.933. A 420 core una coda c'è ancora.
- **La FPGA 5, che senza corsia comanda (nel seme 1 alla pari con la 6), con la corsia è fra le due più veloci:** scende a 1.578-1.629. Adesso comanda la 6, che ha più lavoro.
- **I registri della corsia non sono il freno.** A 315 core il banco più pieno arriva a 256 su 256 in 19 corse su 24 (a 420 core in 1; massimo 256). Per questo ho rifatto le 8 FPGA del seme 1 a 315 core con
  512 registri per banco (`banchi512.sh`, MISURATO): la macchina passa da 2.194 a 2.197 (il banco più pieno ne usa fino a 318). Nel seme 1 raddoppiare i registri non serve, e il guadagno dei 420 core viene dai core.
- **Quanto manca al meglio:** ogni VCPL con la corsia sta dallo 0,1% all'8,6% sopra il limite del suo insieme; con un altro insieme può scendere di più.

## 4. Quanti core stanno accanto alla corsia (STIMATO)

Tetto prudente di O8: 1.086.400 LUT, 3.273 per core. Corsia Lf 4: 26.716 LUT più gli incroci, contati come in `../corsia-calendario/registri/`.

| | Corsia e incroci | Core da 3.273 LUT che restano | LUT per core se i core sono quelli misurati |
| --- | --- | --- | --- |
| 315 core, incroci su misura per le 8 FPGA | 58.196 | 314 | 3.264 |
| 315 core, un circuito solo, ogni core può parlare con la corsia | 74.176 | 309 | 3.213 |
| 420 core, incroci su misura per le 8 FPGA | 57.408 | 314 | 2.449 |
| 420 core, un circuito solo, ogni core può parlare con la corsia | 89.996 | 304 | 2.372 |

- **I 315 core misurati sono 1-6 in più di quelli che restano.** Togliere 6 core costa circa 20-45 cicli, l'1-2% (STIMATO: dalla curva fra 315 e 420 core, o in proporzione al lavoro per core).
- **A 420 core** la logica del core deve scendere da 2.468 a circa 1.570-1.650 LUT (−33% / −37%); senza corsia bastava il −28% (`../o8-memorie/RISULTATI-O8.md` §3). Lo decide la sintesi della fase 3.
- Non contata: la coda degli `XSEND` della corsia (al più 4 `XSEND`, in poche FPGA).
- Registri dei core normali (massimi): 331 senza corsia 645 e 234; 315 con la corsia 679 e 253; 420 con la corsia 603 e 138; 420 senza corsia 592 e 108 su 1.792 e 256: nessun core li supera, ma a 315 core la rete è quasi piena (253 su 256).

## 5. Prove che i numeri sono giusti

- **Il calendario C++ è uguale a quello Python** del compilatore e della corsia: stesso ciclo, posto, porta e banco per 965.142 nodi (FPGA 5 e 6, `risultati/prove.txt`). Il VCPL di partenza è uguale a quello di O8 in ogni
  corsa che c'era già.
- **Ricontrollo** (`ricontrolla.py`) di ogni calendario, dal programma del chip: valori arrivati in tempo, riporti, memorie, rete, posti e banchi: 0 errori. Con 15 errori messi apposta li trova tutti (`risultati/guasti.txt`).
- **Un terzo modo:** i revisori hanno eseguito alcuni calendari ciclo per ciclo con valori a caso e registri veri, contro il programma in ordine: 0 errori (`gstack/06`, `07` e `09`).
- **Tabelle in due modi:** `conti.py` e `conti.sh` (jq e awk) danno le stesse righe.
- **La ricerca è stata regolata** sulle FPGA 5 e 6 a 315 core, seme 1; gli altri semi, le altre FPGA e i 420 core usano la stessa, senza ritocchi, e danno numeri vicini.

## 6. Cosa resta

- **Prima cosa, gratis, se Mirco dice sì:** il programma vero con la corsia, eseguito dall'interprete del motore sul PicoRV32 e sul Rocket piccolo e confrontato con Verilator. Oggi c'è solo il calendario: chiede la corsia nell'ISA e nel
  compilatore, quindi è un lavoro nuovo.
- **Seconda, a pagamento (sì di Mirco):** sintesi con corsia, incroci e core normali insieme. È la prova che manca per la frequenza e per il numero vero di core. Piano B se non regge i 250 MHz: un registro in più sugli
  incroci (ritardo più lungo verso la corsia, si misura prima nel calendario), poi due corsie da 4 posti.
- **Nota per chi usa `corsia-calendario`:** `divisione_con_corsia` può mettere una somma con riporto nella corsia e lasciare fuori chi le dà il riporto (2 casi su 879 nella FPGA 5 di lr10). Il programma sbaglierebbe i
  conti. Rimedio, già usato qui: spostare la catena di riporto intera (`con_catene` in `corsia_lr10.py`). I numeri già scritti per Rocket e PicoRV32 usano quel codice: quanti riporti spezzano è contato in `../riporti-corsia/RISULTATI.md` (Rocket piccolo, Rocket grande, Rocket a 6 core con Lf 2 e PicoRV32 k 4 sì, PicoRV32 k 16 no).
  `con_catene` basta per un gruppo solo; per due corsie da 4 posti serve prima l'assegnazione per catene. Non ho toccato quei file.

## 7. Revisioni

| Giro | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1, piano | 0 CRITICO, 1 ALTO, 5 MEDIO, 3 BASSO | 0 / 0 / 2 / 3 | corretti tutti |
| 2, piano | 0 / 1 / 1 / 4 | 0 / 0 / 2 / 3 | corretti tutti (i riporti spezzati) |
| 3, piano | 0 / 0 / 0 / 3 | 0 / 0 / 1 / 2 | pulito; cambiata la ricerca |
| 4, codice | 0 / 0 / 2 / 5 | nel giro 5 | pulito; corretti tutti |
| 5, risultati | 0 / 0 / 2 / 4 | 0 / 0 / 3 / 2 | numeri confermati; corrette le frasi che dicevano più della misura |
| 6, dopo le correzioni | 0 / 0 / 0 / 2 | 0 / 0 / 0 / 2 | **PULITO**; corretti i bassi, prove automatiche rifatte |
| 7, solo la ricerca più lunga di §2 | prima rilettura 0 / 0 / 1 / 3 (il passo 5 di `esegui.sh`) | seconda, revisore nuovo: 0 / 0 / 0 / 2 | **PULITO**; corretti tutti. Aggiunta piccola: due revisori esterni, senza rifare la skill gstack intera |

**Durata:** dalle 02:05 alle 07:01 del 23/12, ora italiana. Il piano diceva 5-6 ore di macchina più 2 di revisioni.

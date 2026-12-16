# plan-ceo-review (gstack): perché Lotus va 39 volte Verilator e noi puntiamo a 3?

Data: 16/12/2026. Skill: gstack `plan-ceo-review`, passi 0A (premesse), 0C (stato di arrivo), 0D (alternative),
commit `f0b7675`, sezioni lette e seguite a mano. Domanda di Mirco (16/12, 9:40).

## 0A. Premesse: i due numeri non misurano la stessa cosa

| | Lotus 39× | Noi 3× |
|---|---|---|
| Che cos'è | velocità **misurata** (RIPORTATO, tab. IV) | **obiettivo minimo** del piano (soglia per andare avanti), non una previsione (`PIANO-v4.md` r. 39-40) |
| Chip | Vl-NTT (pipeline NTT da 2048 punti) e Vl-Chronos (512 core, 64 tile), scritti in Verilog | lr10, SoC Rocket grande |
| Verilator di confronto | parallelo su un server da 128 core: 4,3 e 2,9 kHz | il migliore multithread su lr10: 9,27 kHz (Parendi tab. 3, RIPORTATO) |
| Velocità assoluta | 116 e 165 kHz | obiettivo 27,8 kHz |
| Hardware | 8 FPGA proprie collegate con fibre (200 ns), circa 86.000 $ | 8 FPGA affittate su F2 che si parlano solo attraverso la memoria dell'host |

Perché 39×: (RIPORTATO dagli autori di Lotus) su questi due chip Verilator va particolarmente male: genera codice
separato per ogni unità ripetuta, ha colli di bottiglia e carico sbilanciato. Su lr10, con lo stesso tipo di metodo,
Parendi arriva a 4,13× il miglior Verilator multithread (RIPORTATO). Quindi il "39×" dipende molto dal chip e dal
Verilator di confronto. Lotus resta più lento di un emulatore stimato a 800 kHz (0,15× e 0,21×, RIPORTATO; gli autori chiamano la stima
"ottimistica"). Sui 4 design scritti nel suo linguaggio, contro il proprio backend su CPU, Lotus fa 5-13,6× (media
7,98×, RIPORTATO dal revisore): un altro segno che il 39× dipende dal chip e dal confronto.

## 0C. Quanto potremmo andare noi su lr10 (tetti, STIMATO)

Dal nostro programma `lab/rtl-fpga/script/tetti_fase2.py` (rifatto oggi, MISURATO l'output; i tetti sono stime e non
contano lo scambio tra FPGA):
- 8 FPGA, efficienza media di Manticore: **47 kHz = 5,1×** il miglior Verilator (47 / 9,27);
- 8 FPGA, efficienza migliore di Manticore: **173 kHz = 18,7×** (173,03 / 9,27).
Il 3× nel piano è la **soglia di stop** (`PIANO.md` r. 86: "se la stima su 8 FPGA sta sotto 3× ... stop e decisione di
Mirko"); il motivo della scelta di 3 non è scritto nel piano (cercato in PIANO, PIANO-v4). [Corretto dopo il revisore]

## Cosa ha Lotus che noi non abbiamo nel piano

1. **Fibre dirette (200 ns)** contro memoria dell'host: non si può copiare su F2.
2. **Esecuzione selettiva:** salta i compiti i cui ingressi non sono cambiati (RIPORTATO: 2,3× sul design Multicore,
   nessun effetto su NTT e MatMult). Tecnica nota (anche ESSENT), **si può adottare** nel nostro compilatore.
3. **Niente orologio globale:** Lotus sincronizza i compiti tra loro (Chandy-Misra-Bryant); Manticore (come il nostro
   disegno) si ferma tutto insieme, che gli autori di Lotus dicono difficile da scalare su più chip.

## 0D. Alternative

- **A. Tenere il 3× come unico obiettivo.** Prudente, ma sotto il tetto medio e sotto la ricerca (Parendi 4,13×).
- **B. Tenere il 3× come soglia minima e aggiungere un obiettivo ambizioso**, da fissare con la misura della fase 2.
  Forbice (STIMATO, conto del revisore rifatto da me): ciclo a 47 kHz = 21,3 µs; con l'esecuzione selettiva al massimo
  visto da Lotus (2,3×, misurato su un solo design, 1,05× su Cores, 1,00× su NTT e MatMult, mai su Verilog) diventa 9,26 µs; più lo scambio
  tra FPGA del piano (2-10 µs): 1/(9,26+2) µs = 88,8 kHz = **9,6×**; 1/(9,26+10) µs = 51,9 kHz = **5,6×**. Senza
  esecuzione selettiva: 1/(21,3+2) = 42,9 kHz = 4,6×; 1/(21,3+10) = 32,0 kHz = 3,4×.
  Quindi l'ambizione ragionevole è **circa 5,6-9,6×**, e vale solo se l'esecuzione selettiva funziona su lr10 (non provato).
- **C. Puntare subito a 39×.** Non ha base: Lotus non ha numeri su lr10 e usa hardware che su F2 non c'è.

**RACCOMANDAZIONE: B.** Il 3× resta il "si va avanti o no"; il bersaglio ambizioso è nella forbice 5,6-9,6×, fissato dopo la fase 2, e l'esecuzione selettiva entra
come lavoro da valutare in fase 2 (prima misura: quanti compiti di lr10 hanno gli ingressi invariati a ogni ciclo, con
il nostro interprete). *Deciso da Claude, da rivedere.* Non cambia il piano finché Mirco non dice sì.

## Revisore esterno, giro 1: NON PULITO (1 ALTO, 1 MEDIO, 2 BASSO), corretti

1. ALTO: il "10×" non reggeva (2,3× visto su un solo design; scambio non contato): sostituito con la forbice 5-10× e i
   conti con lo scambio di 2 e 10 µs.
2. MEDIO: il motivo del 3× non è scritto nel piano: corretto, è la soglia di stop di `PIANO.md` r. 86.
3. BASSO: "512 core" vale solo per Vl-Chronos: corretto.
4. BASSO: aggiunto il 5-13,6× di Lotus sui suoi design nel proprio linguaggio.

## Revisore esterno, giro 2: PULITO (4 BASSO, 3 corretti; il nome "Mirco" è voluto)

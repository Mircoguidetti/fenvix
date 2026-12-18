# T8: il primo numero della fase 2 e la decisione sulla voce C (17/12/2026)

Base: `PROGETTO-fase2.md` §T8 (piano già passato da plan-eng-review). Programmi: `lab/rtl-fpga/fase2/numeri/soglia.py`,
rifatto in `numeri/soglia.awk`, dati in `numeri/dati.txt`; uscita in `lab/rtl-fpga/fase2/risultati/soglia.txt`.

## Cosa ha verificato / cosa NON ha verificato
- **Aggiornato alla revisione di fine fase (18/12, `RISULTATI-fase2.md`):** i programmi di oggi (VCPL 635, 1.232,
  1.465) sono confrontati con Verilator fino alla fine del programma di prova (`risultati/confronto-verilator-oggi.txt`,
  MISURATO); il 64 core a k 96 (VCPL 5.135, da cui il margine 1,65) dà 300 cicli del modello C++ uguali
  all'interprete, stesso hash di k 80 (`risultati/t8-64core-k96-cpp.txt`, MISURATO).
- **Aggiornato il 17/12 sera (riparto dei registri, `REGISTRI.md`, commit 0534d2e):** il compilatore produce il
  programma al carico per core di lr10. **R misurato a quel carico** (64 core su 8 FPGA, k dato): k 80 (2.298
  operazioni per core, come lr10 a 266 core per FPGA) VCPL 6.084, **R 2,65**; k 96 (1.915, come lr10 a 320) VCPL 5.135,
  **R 2,68** (MISURATO, `risultati/t8-64core-k80-sposta.txt`, `t8-64core-k96-sposta.txt`; conto in `soglia.py`,
  rifatto in `soglia.awk`, `risultati/soglia.txt`, sezioni "R misurato al carico" e "carico"). Margine per lr10 a 250
  MHz e t_x 2 µs: **1,40 a 266 core per FPGA e 1,65 a 320** (prima, stimati con R 4,08: 0,91 e 1,09). Superati: il
  prerequisito "il compilatore non produce un programma a k 80" (`risultati/t8-64core-k80.txt`, oggi compila) e la
  stima di lr10 con R a 718 operazioni per core, che resta scritta sotto come confronto.
- **Aggiornato il 17/12 (sesto giro, sì di Mirco):** tutti i chip sono compilati con il compilatore di oggi, cioè con
  le catene di mux ad albero (T6 passo 1) e lo spostamento di alberi (voce C di `SPOSTA.md`). Le corse sono dei commit
  f7adf5b e precedenti, il PicoRV32 di 561ad72 (i Rocket a 1 FPGA rifatti con lo spostamento in `sposta-rocket-f1.txt`); fino a 561ad72 il
  compilatore cambia solo il campo `applicato`, che non tocca il VCPL. Numeri superati:
  PicoRV32 731 -> 635, Rocket piccolo 1.531 (k 32) -> 1.232 (k 64), Rocket grande 1.847 (k 64) -> 1.465 (k 128),
  Rocket a 64 core su 8 FPGA 4.193 -> 3.394 (catene) -> 2.927 (spostamento).
- **MISURATO:** VCPL e core usati di ogni chip dal compilatore sul FNX-IR dopo C0: PicoRV32 k 4, VCPL 635
  (`risultati/t8-pico-oggi.txt`, 50.000 cicli uguali a Verilator); Rocket piccolo k 64, VCPL 1.232 e Rocket grande
  k 128, VCPL 1.465 (`risultati/catene-mux.txt`; lo spostamento non cambia niente a F = 1,
  `risultati/sposta-rocket-f1.txt`); Rocket a 64 core su 8 FPGA con 256 core per FPGA (il `k` del compilatore è per
  FPGA: 2.048 core in tutto), VCPL 2.927, 300 cicli del modello C++ uguali all'interprete
  (`risultati/sposta-64core-cpp.txt`); istruzioni x86 di Verilator per ciclo e cicli al secondo di Verilator su
  questa macchina (T9, `risultati/istruzioni-verilator.txt`; il chip è lo stesso, quindi non cambiano).
- **RIPORTATO:** obiettivo 27,8 kHz su lr10 (3 × 9,27 kHz, PIANO-v3); lr10 5,12 M istruzioni x86 per ciclo (Parendi);
  Manticore 1,71 nel benchmark migliore e 6,29 di media (`dati/risultato_tetti_fase2.txt`).
- **STIMATO:** efficienza ammessa e velocità (formule sotto, con f e t_x non misurati: t_x lo misura la fase 3a); il
  VCPL di lr10 dal lavoro per core (§2), conto in `soglia.py` rifatto in `soglia.awk`, uscite uguali in
  `risultati/soglia.txt`.
- **MISURATO dal revisore della plan-eng-review (`gstack/23-plan-eng-review-voce-c.md`, P1-P2), prima delle catene:**
  Rocket grande compilato a 64, 128, 256 core: VCPL 1.847, 1.767, 1.874; cammino critico dopo `legalizza`
  (`analisi/misura_cammino.py`): Rocket grande 219 istruzioni, Rocket a 64 core 281. Con le catene il Rocket grande
  dà 1.764 a k 64, 1.465 a k 128 e 1.421 a k 256 (`risultati/catene-mux.txt`, VCPL dei k provati: il compilatore
  sceglie 128 perché a 256 il guadagno, 3%, è sotto la sua tolleranza del 5%, `TOLLERANZA` in `compila.py`).
- **Conti a mano** (non nei programmi, rifatti dai revisori del sesto giro): 1,244 x86 per operazione del Rocket
  grande (40.511 / 32.565) e il 16% che ne segue (1 − 1,048 / 1,244); il 3% di `TOLLERANZA` (1.465 / 1.421); il 14%
  (3,89 / 3,40) e il 9% (1 − 3,70 / 4,08) del §2; R dai VCPL dei k provati e delle corse su 8 FPGA, con R = VCPL × core
  in tutto / operazioni (§2): Rocket grande k 16, 32, 64 a 1 FPGA 1,50, 2,19, 3,47 (2.035, 1.018, 509 operazioni per
  core); Rocket piccolo k 8 e 32 a 1 FPGA 1,46 e 3,83 (1.560, 390); Rocket grande a 8 FPGA k 8 4,09 (2.083 × 64 /
  32.565, 509 per core); Rocket piccolo a 8 FPGA k 4 4,41 (1.721 × 32 / 12.477, 390 per core).
- **NON verificato:** il VCPL di lr10 (non c'è il suo FNX-IR: si stima sotto, con R del 64 core misurato allo stesso
  carico per core; R non è costante fra chip diversi); la velocità sulle FPGA vere (fase 3).
- **MISURATO, programma giusto al carico di lr10:** il modello C++ con il programma della corsa k 80 (riparato) dà
  per 300 cicli lo stesso stato dell'interprete della fase 1 a ogni ciclo (hash finale c43068a106cc65de, lo stesso
  della corsa k 256; `risultati/t8-64core-k80-cpp.txt`).

## 1. Traguardo ricalcolato (STIMATO)
Il traguardo si dice meglio in **VCPL**: lr10 arriva a 27,8 kHz se il suo VCPL è al più f × (35,96 µs − t_x):
**8.490 a 250 MHz con t_x 2 µs** (caso del piano), 6.490 con 10 µs (il più stretto a 250 MHz), 12.734 a 375 MHz con
2 µs. In efficienza (core × VCPL / 5,12 M) con 398 core per FPGA e 250 MHz: 5,59 (t_x 0), **5,28 (2 µs)**, 4,81
(5 µs), 4,04 (10 µs); con 256 core per FPGA (il massimo che il compilatore usa oggi, `compila.py` K_MAX) 3,40 a 2 µs.
Tabella intera in `lab/rtl-fpga/fase2/risultati/soglia.txt`.

**Il piano v2 non torna, e si sa perché:** dava 4,81 (2 µs), 4,61 (5 µs), 4,22 (10 µs) a 250 MHz. Le pendenze fra i suoi
tre punti sono −0,0667 e −0,0780 per µs: diverse, quindi nessuna formula lineare in t_x (come questa, che è il conto
del tempo di un ciclo) dà quei tre numeri. Il nostro 4,81 cade a 5 µs. Vale questo programma; il piano v2 non ha un
programma nel repo.
**Il 6,20 della voce B (clock 375-500 MHz, piano v3, RIPORTATO senza programma; `PROGETTO-fase2.md`, catena) non
torna nemmeno lui:** con questo programma, a 375 MHz e 398 core per FPGA, l'efficienza ammessa è 8,39 (t_x 0), 7,92
(2 µs), 7,22 (5 µs) e 6,05 (10 µs) (`risultati/soglia.txt`, riga 398); 6,20 vorrebbe t_x di circa 9,4 µs (conto a mano,
lineare fra 0 e 10 µs). Vale questo programma (aggiunto alla revisione di fine fase, 17/12).

## 2. Numeri misurati (MISURATO dai dati del §0) e velocità (STIMATO)

| Chip | core in tutto | VCPL | x86/ciclo | efficienza | velocità a 250 MHz | Verilator qui (MISURATO) |
| --- | --- | --- | --- | --- | --- | --- |
| PicoRV32 | 4 | 635 | 1.712 | 1,48 | 394 kHz | 6.490 kHz |
| Rocket piccolo | 64 | 1.232 | 15.483 | 5,09 | 203 kHz | 470 kHz |
| Rocket grande | 128 | 1.465 | 40.511 | 4,63 | 171 kHz | 170 kHz |
| Rocket a 64 core, 8 FPGA | 2.048 (256 per FPGA) | 2.927 | 1.541.605 | 3,89 | 73,0 kHz con t_x 2 µs (46,1-85,4 con 10-0 µs) | 0,70 kHz |

- **In efficienza (più bassa è meglio) il 64 core sta dentro il traguardo con 398 core per FPGA, fuori con 256.** 3,89
  contro 5,28 ammessa con 398 core per FPGA, e contro 3,40 con i 256 di oggi (14% sopra). Ma l'efficienza dipende da quanti core si danno al chip: i Rocket piccolo e grande oggi usano il doppio
  dei core di prima (k 64 e 128 contro 32 e 64), quindi la loro efficienza sale (3,16 -> 5,09 e 2,92 -> 4,63) anche
  se il VCPL scende. Per questo il traguardo si guarda in VCPL.
- **R misurato al carico di lr10 (17/12 sera, MISURATO il VCPL, STIMATO lr10; `risultati/soglia.txt`, sezione "R
  misurato al carico").** A pari operazioni per core il VCPL stimato di lr10 è il VCPL misurato della corsa:

  | corsa del 64 core, 8 FPGA | operazioni per core | lr10 con lo stesso carico | VCPL (MISURATO) | R | margine 250 MHz, 2 µs | con la FPGA lenta corretta | clock minimo, 2 µs |
  | --- | --- | --- | --- | --- | --- | --- | --- |
  | k 80 (640 core) | 2.298 | 265,7 core per FPGA | 6.084 | 2,65 | **1,40** | 1,65 (VCPL 5.151) | 179 MHz |
  | k 96 (768 core) | 1.915 | 318,8 core per FPGA | 5.135 | 2,68 | **1,65** | 1,88 (VCPL 4.522) | 151 MHz |

  **lr10 sta dentro il traguardo con margine anche nel caso prudente (266 core per FPGA, 250 MHz, t_x 2 µs), e anche
  con t_x 10 µs (1,07 e 1,26).** R scende da 4,08 a 718 operazioni per core a 2,65-2,68 a 1.915-2.298 (fra k 96 e k 80 è piatto: 1%, dentro
  la variazione di una divisione di KaHyPar), come era il segnale dei Rocket a 1 FPGA (sotto). Tutte e 8 le FPGA hanno avuto bisogno del riparto a k 80 (1 giro, 3-5 sottoalberi, al più 1.894 registri
  dopo), 7 su 8 a k 96. Lo spostamento di alberi tiene un passo a k 96 (FPGA 3 da 5.376 a 5.135) e nessuno a k 80. La
  FPGA 3 resta la più lenta (6.084 contro al più 5.151 delle altre a k 80, 5.135 contro 4.522 a k 96): è il margine
  in più della colonna "corretta". Limiti: lr10 non è il 64 core (R non è costante fra chip; x86 per operazione del 64
  core, 1,048); la riga "64core-F8" a 718 operazioni per core di quella sezione corrisponderebbe a 850 core per FPGA, che
  non esistono: non conta.
- **Stima di prima, con R a 718 operazioni per core (superata dalla misura qui sopra, tenuta per confronto).** Il VCPL di lr10 non è noto (non c'è il suo FNX-IR); stima dal lavoro per core (STIMATO, `soglia.py`, rifatto in
  `soglia.awk`, tabella in `risultati/soglia.txt`).** R = VCPL × core in tutto / operazioni del chip: PicoRV32 1,28,
  Rocket piccolo 6,32, grande 5,76, 64 core **4,08** (prima 5,84; sul 64 core le operazioni messe nelle FPGA, 1,077 volte
  quelle del chip: 78.674 copie fra FPGA, 1,053 volte, più 34.129 operazioni di catene e letture anticipate, e lo
  sbilanciamento, 1,028, sono dentro il VCPL misurato e quindi dentro R). Per lr10 vale R del 64 core: è il chip più
  vicino a lr10 (8 FPGA, 2.048 core) e quello con più operazioni per core fra le corse principali (718, k 256 dato a mano; i Rocket
  piccolo e grande ne hanno 195 e 254 a 1 FPGA; le corse dei Rocket su 8 FPGA, `risultati/sposta-rocket-f8-k8.txt` e
  `sposta-rocket-piccolo-fx.txt`, ne hanno 509 e 390). lr10 ha circa 4,89 M
  operazioni (5,12 M istruzioni x86 / 1,048 x86 per operazione come sul 64 core). VCPL di lr10 = R × 4,89 M / core di
  lr10.

  | core per FPGA | VCPL lr10 con R di oggi (4,08) | con la FPGA lenta corretta (R 3,81) | margine 250 MHz, 2 µs (8.490) | margine 375 MHz, 2 µs (12.734) |
  | --- | --- | --- | --- | --- |
  | 256 (il `K_MAX` della serie di oggi) | 9.721 | 9.080 | 0,87 / 0,93 | 1,31 / 1,40 |
  | **266 (caso prudente, 2 URAM di dati + 1 di istruzioni per core)** | 9.356 | 8.739 | 0,91 / 0,97 | 1,36 / 1,46 |
  | **320 (tetto con 2 + 1 URAM, 960 URAM)** | 7.777 | 7.264 | 1,09 / 1,17 | 1,64 / 1,75 |
  | 398 (solo con 1 URAM di dati per core) | 6.253 | 5.841 | 1,36 / 1,45 | 2,04 / 2,18 |

  **Quale riga vale per lr10.** `PROGETTO-fase2.md` T1: la memoria per core è il numero intero di URAM che contiene la
  memoria più grande del chip; il Rocket grande ne vuole 2 (64 KiB), e con 2 + 1 URAM i core per FPGA sono circa 266
  (caso prudente) o 320 (tetto). La memoria più grande di lr10 non è nota qui (non c'è il suo FNX-IR): finché non lo
  è, valgono le righe 266 e 320; la riga 398 vale solo se lr10 sta in 1 URAM per core.
  **Il risultato è buono e vicino al traguardo:** a 266-320 core per FPGA, 250 MHz e t_x 2 µs il margine
  (VCPL ammesso / VCPL stimato di lr10; sopra 1 = dentro il traguardo) è 0,91-1,09 con R di oggi (prima 0,63-0,76) e
  0,97-1,17 con la FPGA lenta corretta. Per arrivarci anche a 266 core basta R 3,70 (oggi 4,08, il 9% in meno) oppure il clock
  minimo di 276 MHz invece di 250; a 320 core ci siamo già. Le stime hanno la precisione della prima cifra (R non è
  costante). Il clock a 375 MHz **non è gratis**: la voce B della fase 2 è solo rifare il conto (`PIANO-v3.md`,
  "+1 g, 0 €"); il clock vero è la voce C della fase 3 (5 sintesi, 54,38 €, una spesa che chiede il sì di Mirco).
  **Prerequisito misurato, prima di tutto questo (risolto il 17/12 sera dal riparto dei registri: k 80 e k 96 compilano,
  vedi sopra):** al carico per core di lr10 il compilatore di allora non produceva un programma. La corsa del 64 core con F = 8 e k 80 (640 core, 2.298 operazioni per core, come lr10 a 266 core per
  FPGA), con catene e spostamento, si ferma con `ErroreCalendario "core 28: 2604 registri, più di 2.048"`
  (`risultati/t8-64core-k80.txt`, MISURATO il 17/12). Il salvataggio dei registri in memoria locale è nel piano
  (`PROGETTO-fase2.md` T3 passo 5) ma non è scritto nel compilatore (`calendario.py` si ferma con l'errore; il passo che lo affronta è il riparto dei lettori di valori fissi, `REGISTRI.md` e `compilatore/registri.py`, 17/12). È lavoro
  della fase 2, non voce C; aggiunge letture e scritture in memoria, quindi può alzare R proprio al carico di lr10.
  Anche il tetto di 4.096 istruzioni per core (`compila.py` P_MAX) potrebbe non bastare a quel carico: due stime di
  revisori fatte prima delle catene non sono d'accordo (4.290-5.112 istruzioni sul core più carico a 256-266 core per
  FPGA; 3.934-4.070 parole a 2.296 operazioni per core) e nessuna era misurata; le corse k 80 e k 96 del 17/12 sera compilano, quindi nessun core supera 4.096 istruzioni
  (`compila.py` si ferma con `ErroreCompila` sopra `P_MAX`).
  **R a più operazioni per core: un segnale buono (confermato il 17/12 sera sul 64 core: R 2,65-2,68 a 1.915-2.298
  operazioni per core).** R del 64 core è misurato con 718
  operazioni per core; lr10 ne avrebbe 1.908-2.296. Sui Rocket a 1 FPGA, con il compilatore di oggi, le corse con
  k 8-32 sul piccolo e 16-32 sul grande riescono e danno R molto più basso (MISURATO, VCPL dei k provati in `risultati/catene-mux.txt`; R =
  VCPL × k / operazioni): Rocket grande k 16, 2.035 operazioni per core, R 1,50; k 32, 1.018, R 2,19; Rocket piccolo
  k 8, 1.560, R 1,46. Se il 64 core seguisse lo stesso andamento, R a 2.298 operazioni per core (la corsa k 80, come lr10 a 266 core) starebbe sotto 3,70 e
  lr10 sarebbe dentro il traguardo anche a 266 core. Ma sono chip a 1 FPGA, senza scambi fra FPGA, e le loro corse non si
  fermavano sui registri mentre la corsa k 80 del 64 core sì (prima del riparto). A pari operazioni per core 8 FPGA danno R più alto di 1
  FPGA (Rocket grande a 509 operazioni per core 4,09 contro 3,47; Rocket piccolo a 390, 4,41 contro 3,83: circa il 15-18%
  in più, `risultati/sposta-rocket-f8-k8.txt`, `sposta-rocket-piccolo-fx.txt`, `catene-mux.txt`), quindi il dato
  non si trasferiva così com'è: l'hanno misurato le corse k 80 e k 96 del 17/12 sera (sopra). Inoltre la stima usa 1,048 istruzioni x86 per
  operazione del 64 core (coerente con il suo R); con quella del Rocket grande (1,244) il VCPL di lr10 scenderebbe di
  circa il 16%.
- **Come scendere ancora:** nel 64 core la FPGA 3 ha VCPL 2.927, le altre sette 2.521-2.734
  (`risultati/sposta-64core-cpp.txt`) con quasi le stesse operazioni (203.541 contro al più 202.818). Se la FPGA 3
  scendesse come le altre, il VCPL del 64 core sarebbe circa 2.734 (STIMATO): efficienza 3,63, R 3,81. Lo spostamento
  di alberi (voce C di `SPOSTA.md`) ha già portato la FPGA lenta da 3.394 a 2.927.
- **Velocità:** sui chip a 1 core il motore stimato a 250 MHz è più lento di Verilator su questa macchina o pari
  (Rocket piccolo 0,43 volte, Rocket grande 1,00; il PicoRV32, 0,06 volte, ha un banco reattivo che sul motore vuol
  dire un giro con l'host a ogni ciclo, quindi sarebbe ancora più lento e, come dice `PROGETTO-fase2.md` §T8, la sua
  velocità non entra nel primo numero; a 500 MHz il Rocket grande va 2,01 volte): sui chip piccoli Verilator basta.
  Sul 64 core è 66-122 volte Verilator su questa macchina a 250 MHz (t_x da 10 a 0 µs; questa CPU è lenta: Xeon a
  2,3 GHz in macchina virtuale, 0,47 istruzioni per ciclo sul 64 core; su una CPU da banco il rapporto scende, non
  misurato).

## 3. Decisione sulla voce C (compilatore ottimizzato, MILP, +14 g, 0 €)
La voce C della catena serve se il VCPL non arriva al traguardo. Quello che segue fino all'esito è lo stato prima
del 17/12 sera, tenuto com'era. **Raccomandazione: non decidere adesso, misurare
prima** ("deciso da Claude, da rivedere"). Allora la stima diceva "vicino al traguardo" (0,91-1,09 a 250 MHz con R di
oggi, 0,97-1,17 con la FPGA lenta corretta) e poggia su un R misurato a 718 operazioni per core, mentre lr10 ne avrebbe 1.908-2.296 e a quel carico il
compilatore non produceva ancora un programma. Ordine dei lavori, tutti gratis:
1. **salvataggio dei registri in memoria** (T3 passo 5 del piano, non ancora scritto: è lavoro della fase 2);
2. **corse del 64 core al carico di lr10** (k esplicito, accettato da `compila_fpga`): F = 8 con k 80 (2.298
   operazioni per core, come lr10 a 266 core per FPGA) e k 96 (1.915, come a 320): danno R misurato al carico vero;
3. **FPGA lenta del 64 core** (T6 e voce C di `SPOSTA.md`): R già da 5,84 a 4,08, verso 3,81.
Poi si decide con R misurato. Fra le due voci che restano, la C della fase 2 (0 €, +14 g) viene prima del clock a
375 MHz della fase 3 (54,38 €): regola del progetto "si parte gratis".

**Esito delle soglie con R misurato (17/12 sera, *deciso da Claude, da rivedere*):** il punto 1 è stato
sostituito dal riparto dei registri (piano A di `REGISTRI.md`, che spiega perché il salvataggio in memoria non basta:
è la voce E della sua catena e non serve); punto 2 fatto (corse k 80 e k 96); punto 3 non fatto (la soglia 1 si
controlla quindi senza, con il R di oggi, che è il caso peggiore); R misurato 2,65 a 266 core per FPGA e 2,68 a 320, sotto la
soglia 1 (3,70 e 4,45) con margine: **la voce C della fase 2 non si pianifica**; la soglia 3 non scatta (le corse
compilano: nessun core oltre 2.048 registri né oltre 4.096 istruzioni). Resta la soglia 4 (t_x e clock misurati in
fase 3a e 3). L'esito vale se i programmi riparati sono giusti: le prove del riparto lo controllano sui circuiti di
prova (modello contro interprete) e il modello C++ sulla corsa k 80 dà 300 cicli uguali all'interprete
(`risultati/t8-64core-k80-cpp.txt`, MISURATO). Il punto 3 (FPGA lenta) non serve al traguardo: dà margine in più (colonna "corretta").

**Soglie** (R massimo da `risultati/soglia.txt`, alla riga dei core per FPGA che si potranno usare, 266 finché la
memoria di lr10 non è nota):
1. R misurato al punto 2, dopo i punti 1 e 3, sopra **3,70** (prima del 17/12 sera, a 718 operazioni per core, 4,08; misurato al carico 2,65-2,68) (266 core, 250 MHz, 2 µs) o **4,45** (320) → si
   pianifica la voce C della fase 2, prima di qualsiasi spesa della fase 3;
2. R sopra **5,55** (266, 375 MHz, 2 µs) o **6,67** (320) → la C da sola potrebbe non bastare nemmeno con il clock a
   375 MHz: si scrive a Mirco con i numeri (decisione grande, voci D ed E della catena);
3. le corse del punto 2 non si compilano nemmeno con il salvataggio dei registri (prima del 17/12 sera, senza riparto, k 80 si
   ferma sui registri, `risultati/t8-64core-k80.txt`; poi può fermarsi su `P_MAX` di 4.096 istruzioni) → prima si
   corregge il compilatore (piano v1), poi si rifà il conto;
4. in fase 3a (t_x) e in fase 3 (clock) i valori misurati si mettono in `soglia.py` con R misurato; se il VCPL
   stimato di lr10 supera quello ammesso → catena della fase 3 (clock, poi le altre voci).
Questa decisione passa da plan-eng-review prima di valere.

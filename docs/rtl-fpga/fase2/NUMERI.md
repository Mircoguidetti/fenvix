# T8: il primo numero della fase 2 e la decisione sulla voce C (17/12/2026)

Base: `PROGETTO-fase2.md` §T8 (piano già passato da plan-eng-review). Programmi: `lab/rtl-fpga/fase2/numeri/soglia.py`,
rifatto in `numeri/soglia.awk`, dati in `numeri/dati.txt`; uscita in `lab/rtl-fpga/fase2/risultati/soglia.txt`.

## Cosa ha verificato / cosa NON ha verificato
- **Numeri SUPERATI (17/12, T6 passo 1, catene di mux ad albero nel compilatore, MISURATO,
  `risultati/catene-mux.txt`):** Rocket piccolo VCPL 1.531 -> 1.232 (k 64), Rocket grande 1.847 -> 1.465 (k 128),
  Rocket a 64 core su 8 FPGA (k 256 per FPGA) 4.193 -> 3.394; poi 3.394 -> 2.927 con lo spostamento di alberi
  (voce C, 17/12, MISURATO, `risultati/sposta-64core-cpp.txt`, SPOSTA.md §4). I conti qui sotto sono ancora sui numeri di prima:
  la stima di lr10 resta ferma in attesa della decisione di Mirco sul sesto giro, e quando ripartirà si rifà con i
  numeri nuovi.
- **MISURATO:** VCPL e core usati di ogni chip dal compilatore sul FNX-IR dopo C0 (PicoRV32 k 4, VCPL 731; Rocket
  piccolo k 32, VCPL 1.531; Rocket grande k 64, VCPL 1.847: `risultati/confronto-verilator.txt`, corse uguali a
  Verilator; Rocket a 64 core su 8 FPGA con 256 core per FPGA (il `k` del compilatore è per FPGA: 2.048 core in tutto), VCPL 4.193: `risultati/fra-fpga.txt`); istruzioni x86 di Verilator per
  ciclo e cicli al secondo di Verilator su questa macchina (T9, `risultati/istruzioni-verilator.txt`).
- **RIPORTATO:** obiettivo 27,8 kHz su lr10 (3 × 9,27 kHz, PIANO-v3); lr10 5,12 M istruzioni x86 per ciclo (Parendi);
  Manticore 1,71 nel benchmark migliore e 6,29 di media (`dati/risultato_tetti_fase2.txt`).
- **STIMATO:** efficienza ammessa e velocità (formule sotto, con f e t_x non misurati: t_x lo misura la fase 3a).
- **MISURATO dal revisore della plan-eng-review (`gstack/23-plan-eng-review-voce-c.md`, P1-P2):** Rocket grande
  compilato a 64, 128, 256 core: VCPL 1.847, 1.767, 1.874 (il VCPL non scende con più core); cammino critico dopo
  `legalizza` (`analisi/misura_cammino.py`): Rocket grande 219 istruzioni, Rocket a 64 core 281.
- **STIMATO (revisioni di T8, giri 2-3; conto in `soglia.py` e `soglia.awk`):** VCPL di lr10 dal lavoro per core
  (§2): a 266-320 core per FPGA 13.402-11.141 con R di oggi e 8.576-7.129 con la FPGA lenta corretta; il margine del
  64 core (2,0 volte) non vale per lr10; al carico per core di lr10 il compilatore di oggi non produce un programma
  (registri oltre 2.048, salvataggio in memoria non ancora scritto).
- **Conti a mano** (non nei programmi, rifatti da due revisori): 2,0 volte (8.490 / 4.193), 5% (5,57 / 5,28), R del
  Rocket grande 6,95 e 14,73 (da `gstack/23`), 1,244 x86 per operazione del Rocket grande e il 16% che ne segue.
- **NON verificato:** il VCPL 4.193 del 64 core in una corsa del modello C++ (il compilatore l'ha calcolato; la corsa
  ciclo per ciclo del 64 core nel modello resta da fare, T6); il VCPL di lr10 (non c'è il suo FNX-IR: si stima sotto).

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

## 2. Numeri misurati (MISURATO dai dati del §0) e velocità (STIMATO)

| Chip | core in tutto | VCPL | x86/ciclo | efficienza | velocità a 250 MHz | Verilator qui (MISURATO) |
| --- | --- | --- | --- | --- | --- | --- |
| PicoRV32 | 4 | 731 | 1.712 | 1,71 | 342 kHz | 6.490 kHz |
| Rocket piccolo | 32 | 1.531 | 15.483 | 3,16 | 163 kHz | 470 kHz |
| Rocket grande | 64 | 1.847 | 40.511 | 2,92 | 135 kHz | 170 kHz |
| Rocket a 64 core, 8 FPGA | 2.048 (256 per FPGA) | 4.193 | 1.541.605 | 5,57 | 53,3 kHz con t_x 2 µs (37,4-59,6 con 0-10 µs) | 0,70 kHz |

- **Il 64 core è vicino al traguardo in efficienza.** 5,57 contro 5,28 ammessa con 398 core per FPGA (5% sopra) e
  contro 3,40 con i 256 di oggi. Ma l'efficienza dipende da quanti core si danno al chip: sul Rocket grande il VCPL non
  scende passando da 64 a 256 core (1.847, 1.767, 1.874, misura del revisore), quindi con più core l'efficienza peggiora
  senza che il compilatore cambi. Per questo il traguardo si guarda in VCPL.
- **Il VCPL di lr10 non è noto (non c'è il suo FNX-IR); stima dal lavoro per core (STIMATO, `soglia.py`, rifatto in
  `soglia.awk`, tabella in `risultati/soglia.txt`).** R = VCPL × core in tutto / operazioni del chip: Rocket piccolo
  3,93, grande 3,63, 64 core 5,84 (sul 64 core copie fra FPGA, 1,055 volte il chip, e sbilanciamento, 1,030, sono
  dentro il VCPL misurato e quindi dentro R). lr10 ha circa 4,89 M operazioni (5,12 M istruzioni x86 / 1,048 x86 per
  operazione come sul 64 core). VCPL di lr10 = R × 4,89 M / core di lr10. Con R del 64 core la stima coincide con la
  proporzione dall'efficienza (8.957 a 398 core per FPGA): è lo stesso modello.

  | core per FPGA | VCPL lr10 con R di oggi (5,84) | con la FPGA lenta corretta (R 3,74) | margine 250 MHz, 2 µs (8.490) | margine 375 MHz, 2 µs (12.734) |
  | --- | --- | --- | --- | --- |
  | 256 (il `K_MAX` della serie di oggi) | 13.926 | 8.911 | 0,61 / 0,95 | 0,91 / 1,43 |
  | **266 (caso prudente, 2 URAM di dati + 1 di istruzioni per core)** | 13.402 | 8.576 | 0,63 / 0,99 | 0,95 / 1,48 |
  | **320 (tetto con 2 + 1 URAM, 960 URAM)** | 11.141 | 7.129 | 0,76 / 1,19 | 1,14 / 1,79 |
  | 398 (solo con 1 URAM di dati per core) | 8.957 | 5.732 | 0,95 / 1,48 | 1,42 / 2,22 |

  **Quale riga vale per lr10.** `PROGETTO-fase2.md` T1: la memoria per core è il numero intero di URAM che contiene la
  memoria più grande del chip; il Rocket grande ne vuole 2 (64 KiB), e con 2 + 1 URAM i core per FPGA sono circa 266
  (caso prudente) o 320 (tetto). La memoria più grande di lr10 non è nota qui (non c'è il suo FNX-IR): finché non lo
  è, valgono le righe 266 e 320; la riga 398 vale solo se lr10 sta in 1 URAM per core.
  **Il risultato è vicino al traguardo:** a 266-320 core per FPGA, 250 MHz e t_x 2 µs lr10 starebbe al 63-76% del
  VCPL ammesso con R di oggi; con la FPGA lenta corretta 0,99-1,19, cioè al limite (le stime hanno la precisione
  della prima cifra, R non è costante). Con anche il clock a 375 MHz 1,48-1,79. Il clock a 375 MHz **non è gratis**:
  la voce B della fase 2 è solo rifare il conto (`PIANO-v3.md`, "+1 g, 0 €"); il clock vero è la voce C della fase 3
  (5 sintesi, 54,38 €, una spesa che chiede il sì di Mirco).
  **Prerequisito misurato, prima di tutto questo:** al carico per core di lr10 il compilatore di oggi non produce un
  programma. La corsa del 64 core con F = 4 e k 256 (1.024 core, 1.436 operazioni per core) si ferma con
  `ErroreCalendario "core 194: 3082 registri, più di 2.048"` (`risultati/fra-fpga.txt`); lr10 avrebbe 1.908-2.296
  operazioni per core (non registri: più operazioni che nella corsa fallita). Il salvataggio dei registri in memoria locale è nel piano (`PROGETTO-fase2.md` T3 passo 5) ma non è
  scritto nel compilatore (`calendario.py` si ferma con l'errore). È lavoro della fase 2, non voce C; aggiunge letture
  e scritture in memoria, quindi può alzare R proprio al carico di lr10. Anche il tetto di 4.096 istruzioni per core
  (`compila.py` P_MAX) a 256-266 core per FPGA potrebbe non bastare (stima di un revisore: 4.290-5.112 istruzioni sul
  core più carico, non misurato).
  **Rischio scritto, non misurato:** R è misurato con 390-718 operazioni per core; lr10 ne avrebbe 1.908-2.296. Sul
  Rocket grande il VCPL resta circa 1.800 da 64 a 256 core (`gstack/23`), quindi R sale quando le operazioni per core
  scendono (3,63, 6,95, 14,73 a 509, 254, 127): con più operazioni per core R dovrebbe scendere, ma oltre 718 c'è solo
  la corsa fallita sui registri. Inoltre la stima usa 1,048 istruzioni x86 per operazione del 64 core (coerente con il
  suo R); con quella del Rocket grande (1,244) il VCPL di lr10 scenderebbe di circa il 16%.
- **Come scendere ancora, senza la voce C:** nel 64 core una FPGA sola ha VCPL 4.193, le altre sette 2.613-2.683
  (`risultati/fra-fpga.txt`) con quasi le stesse operazioni (199.624 contro al più 198.635). Se quella FPGA scendesse
  come le altre, il VCPL del 64 core sarebbe circa 2.683 (STIMATO): efficienza 3,56, R 3,74. Capire perché la FPGA 2
  è più lenta è il primo passo da fare (lavoro di T6, gratis), prima di qualsiasi ottimizzazione grande.
- **Velocità:** sui chip a 1 core il motore stimato a 250 MHz è più lento di Verilator su questa macchina (Rocket
  piccolo 0,35 volte, Rocket grande 0,80; il PicoRV32, 0,05 volte, ha un banco reattivo che sul motore vuol dire un
  giro con l'host a ogni ciclo, quindi sarebbe ancora più lento e, come dice `PROGETTO-fase2.md` §T8, la sua velocità
  non entra nel primo numero; a 500 MHz il Rocket grande va 1,59 volte): sui chip piccoli Verilator basta. Sul 64
  core è 53-85 volte Verilator su questa macchina a 250 MHz (questa CPU è lenta: Xeon a 2,3 GHz in macchina virtuale,
  0,47 istruzioni per ciclo sul 64 core; su una CPU da banco il rapporto scende, non misurato).

## 3. Decisione sulla voce C (compilatore ottimizzato, MILP, +14 g, 0 €)
La voce C della catena serve se il VCPL non arriva al traguardo. **Raccomandazione: non decidere adesso, misurare
prima** ("deciso da Claude, da rivedere"). Oggi la stima dice "al limite" (0,99-1,19 a 250 MHz con la FPGA lenta
corretta) e poggia su un R misurato a 718 operazioni per core, mentre lr10 ne avrebbe 1.908-2.296 e a quel carico il
compilatore non produce ancora un programma. Ordine dei lavori, tutti gratis:
1. **salvataggio dei registri in memoria** (T3 passo 5 del piano, non ancora scritto: è lavoro della fase 2);
2. **corse del 64 core al carico di lr10** (k esplicito, accettato da `compila_fpga`): F = 8 con k 80 (2.298
   operazioni per core, come lr10 a 266 core per FPGA) e k 96 (1.915, come a 320): danno R misurato al carico vero;
3. **FPGA lenta del 64 core** (T6): R da 5,84 verso 3,74.
Poi si decide con R misurato. Fra le due voci che restano, la C della fase 2 (0 €, +14 g) viene prima del clock a
375 MHz della fase 3 (54,38 €): regola del progetto "si parte gratis".

**Soglie** (R massimo da `risultati/soglia.txt`, alla riga dei core per FPGA che si potranno usare, 266 finché la
memoria di lr10 non è nota):
1. R misurato al punto 2, dopo i punti 1 e 3, sopra **3,70** (266 core, 250 MHz, 2 µs) o **4,45** (320) → si
   pianifica la voce C della fase 2, prima di qualsiasi spesa della fase 3;
2. R sopra **5,55** (266, 375 MHz, 2 µs) o **6,67** (320) → la C da sola potrebbe non bastare nemmeno con il clock a
   375 MHz: si scrive a Mirco con i numeri (decisione grande, voci D ed E della catena);
3. le corse del punto 2 non si compilano nemmeno con il salvataggio dei registri (registri, o `P_MAX` di 4.096
   istruzioni: a 2.296 operazioni per core un revisore stima 3.934-4.070 parole prima del salvataggio) → prima si
   corregge il compilatore (piano v1), poi si rifà il conto;
4. in fase 3a (t_x) e in fase 3 (clock) i valori misurati si mettono in `soglia.py` con R misurato; se il VCPL
   stimato di lr10 supera quello ammesso → catena della fase 3 (clock, poi le altre voci).
Questa decisione passa da plan-eng-review prima di valere.

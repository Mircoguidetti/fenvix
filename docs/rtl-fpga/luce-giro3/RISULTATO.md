# Luce, giro 3: il test di Olix, con prove costruite e misurate (18/12/2026)

Richiesta di Mirco (18/12, "Fallo" e "Sì" a costruire e misurare): trovare una "luce" come quella di Olix, essere
creativi, provare davvero le 2-3 idee migliori a 0 € contro Verilator, buttare quello che non regge.
Skill: gstack `office-hours` (fasi 2B idee, 2.75 panorama, 3 premesse, 4 alternative; gstack 1.111.7.0, commit
`c2a5f2a`, sezioni lette e seguite a mano) per le idee; `review` per codice e misure (sezione "Revisione" in fondo).
Codice: `lab/rtl-fpga/luce-giro3/` (solo file nuovi; motore, compilatore e interprete usati da fuori, non toccati).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO su questa macchina** (Xeon 2,1 GHz, 4 core, AVX-512; un thread): velocità del prototipo "lotti" e di
  Verilator 5.054 sullo stesso chip e con lo stesso banco, con 1, 2 e 8 PicoRV32; risultati identici a Verilator a
  fine programma (1 e 2 core; 8 core: stessa impronta, trap al ciclo 621.533, testo "ok"). VCPL del compilatore vero
  con la "catena" su PicoRV32 e su 16 PicoRV32 (k 32-256, K 1-14), registri e parole per core.
- **STIMATO:** tutto quello che riguarda F2 (velocità in kHz, dollari): le FPGA non ci sono, si calcola dai VCPL.
  Applicare al Rocket a 64 core il rapporto VCPL/lavoro misurato su 16 PicoRV32 è una stima.
- **NON verificato:** Rocket grande e Rocket a 64 core in questa sessione (la generazione con Chisel si è fermata:
  il server Maven risponde 429 e un altro server è chiuso dal proxy; vedi "Rischi"). Verilator con più thread (questa
  macchina ha 4 core). Il prototipo "lotti" con valori da 32 bit (16 corsie per istruzione invece di 8).

## La regola usata: cos'è una "luce" (dal caso Olix)

Olix **non** calcola con la luce: calcola con chip elettronici normali e usa la luce solo per collegarli (correzione
del coordinatore, RIPORTATO vlsi.kr; `debug-e-luce/office-hours-nostra-luce.md` lo descrive male). La sua luce è una
**combinazione di pezzi che esistono** (modello steso su tanti chip in fila, modello tutto nella SRAM senza HBM,
collegamenti ottici), **mai costruita prima**, **contro il collo di bottiglia del leader** (HBM e collegamenti di
NVIDIA). Il test per ogni idea quindi è: (1) quale punto debole misurato del leader attacca; (2) quali pezzi
esistenti combina; (3) qualcuno l'ha già costruita?; (4) **funziona davvero, misurata**.

## 1. I punti deboli di Verilator (il leader per i nostri clienti)

| Punto debole | Dato | Fonte |
| --- | --- | --- |
| La CPU aspetta le istruzioni: sui chip grandi il codice generato non sta nella cache | 76,1% degli slot della CPU vuoti per mancanza di istruzioni (front-end bound), il più alto fra i simulatori provati | RIPORTATO, ARMOR, [arXiv 2608.08462](https://arxiv.org/pdf/2608.08462), sez. V-C2 |
| Il multithread scala poco | su XiangShan, GSIM 1 thread = 3,72× Verilator 1 thread e 1,18× Verilator 8 thread: quindi 8 thread ≈ 3,2× uno (STIMATO dal rapporto) | RIPORTATO, GSIM, [arXiv 2508.02236](https://arxiv.org/pdf/2508.02236) |
| Compilazione lunga sui chip grandi | Rocket a 64 core: verilator 125 s + g++ 1.856 s = 33 min su 4 core | MISURATO, `lab/rtl-fpga/fase2/risultati/istruzioni-verilator*.txt` |
| Un test alla volta: la regressione si fa con tanti processi | "the de facto way is to fork multiple Verilator processes" | RIPORTATO, RTLflow, [ICPP 2022](https://tsung-wei-huang.github.io/papers/icpp22-rtlflow.pdf) |

Il nostro piano attacca già il secondo (tanti core su FPGA, come Lotus). Per il primo e il quarto ho cercato
combinazioni nuove; per il terzo il nostro compilatore oggi non è più veloce (64 core: 2.440 s, MISURATO in
`fase2/risultati/sposta-64core-cpp.txt`, contro 1.981 s di Verilator): non è una luce, oggi.

## 2. Idee (office-hours, fase 2B: anche strane, poi il controllo)

| # | Combinazione | Punto debole | Già costruita? | Esito |
| --- | --- | --- | --- | --- |
| L1 | **Lotti sulla CPU**: ogni operazione del chip diventa un'istruzione SIMD che lavora su 8 test diversi insieme (il lotto di RTLflow, che è su GPU, portato sulla CPU con AVX-512) | front-end bound + un test alla volta | Parziale: RTLflow lo fa su GPU; Dedup (tesi UCSC 2026) fa girare più simulazioni insieme ma come processi separati; BatchSim (ISVLSI 2024) mette insieme più **cicli**, non più test; "Exhaustive Bit-Parallel Simulation" (arXiv 2612.07223) usa le corsie SIMD solo per circuiti combinatori a livello di porte. Sulla CPU con test diversi nelle corsie non l'ho trovato. La sezione 5.2.3 della tesi UCSC ("Batch-Stimulus Transpilation") non l'ho potuta leggere (sito chiuso dal proxy) | **Costruita e misurata: non regge** (§3) |
| L2 | **Catena di montaggio di test sul nostro motore**: come Olix (modello steso su tanti chip in fila + tante richieste in volo), ogni istruzione si esegue K volte di fila, una per test, con K banchi di registri e un solo programma; la latenza e lo scambio lento fra FPGA restano coperti dagli altri test | latenza della pipeline (L = 14), scambio lento su F2, core vuoti (R 2,65-3,89 in `fase2/NUMERI.md`) | Parziale: FireAxe usa la stessa idea (FAME-5) per i moduli uguali **dentro** una simulazione, per coprire la latenza fra FPGA (RIPORTATO, [FireAxe](https://par.nsf.gov//servlets/purl/10520473)); RAMP Gold la usa per simulare core; Lotus non ha lotti né più test (RIPORTATO, [Lotus](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)). Su un motore a processori con test indipendenti non l'ho trovata | **Misurata sul compilatore: funziona, ma non è una luce** (§4) |
| L3 | Scheletro di controllo + simulatore di istruzioni come oracolo, controllo dopo | calcolo dei dati | Fable, idea 2 (`idee-fable/LISTA-FABLE.md`): non trovata da Fable, probabilità di guadagno vero 7% | Non provata in questo giro: la prova statica chiede il Rocket (bloccato) |
| — | Previsione e ritorno indietro, riuso dei risultati, cache della CI, spedire solo i cambiamenti, fette di tempo, e-graph, esecuzione selettiva | vari | Già fatte (giri 1 e 2, `debug-e-luce/office-hours-idee-luce*.md`; esecuzione selettiva misurata 1,08-1,44×, `esecuzione-selettiva/RISULTATO.md`) | Non rifatte |

Ho scelto L1 e L2 da provare perché sono le sole con una parte non trovata e una prova a 0 € fattibile oggi.

## 3. L1, lotti sulla CPU: costruito e misurato. Non regge.

**Cosa ho costruito.** `lab/rtl-fpga/luce-giro3/lotti/genera_lotti.py`: da FNX-IR a C++ in cui ogni valore è un
vettore di B parole (B test), ogni operazione una istruzione vettoriale senza salti (i `mux` calcolano tutte e due
le strade). Banco uguale a quello della fase 1 per ogni corsia. Chip: 1, 2 e 8 PicoRV32 in un modulo
(`multi_pico.py`), perché il Rocket non si è potuto generare. Verilator con `-O3`, C++ `-O3 -march=native` per tutti
e due, un thread. Programmi: `prova_multi.sh`, uscite in `lotti/risultati/prova-multi.txt`.

**Correttezza (MISURATO).** Programma intero (700.000 cicli): stessa impronta di Verilator, trap al ciclo 621.533,
testo "ok", in ogni corsia, con 1, 2 e 8 core.

**Velocità, cicli simulati al secondo con un core della CPU (MISURATO, 300.000 cicli):**

| Chip | Verilator, 1 test | Lotti B=1 | Lotti B=4 | **Lotti B=8** | Lotti B=16 | **Lotti B=8 / Verilator** |
| --- | --- | --- | --- | --- | --- | --- |
| 1 PicoRV32 (1.986 op.) | 6,86 M | 2,30 M | 5,89 M | **6,01 M** | 2,96 M | **0,88** |
| 2 PicoRV32 (3.972 op.) | 4,15 M | 0,60 M | 1,83 M | **2,80 M** | 1,39 M | **0,68** |
| 8 PicoRV32 (15.888 op.) | 0,698 M | 0,123 M | 0,366 M | **0,561 M** | 0,169 M | **0,80** |

(Con il programma intero, 8 core: Verilator 0,761 M, lotti B=8 0,544 M, 0,72.)

**Perché non regge.** Le istruzioni SIMD fanno davvero 8 test con una istruzione: B=8 è 2,6-4,7 volte B=1. Ma il
codice senza salti costa 3-7 volte quello di Verilator per un test (B=1 contro Verilator: 3,0, 6,9 e 5,7). Il motivo
probabile (giudizio, non misurato) è che Verilator salta i rami non presi e ottimizza il codice, mentre qui ogni
operazione si calcola sempre. Le due cose si mangiano: resta 0,68-0,88×. B=16 è
peggio di B=8 (due registri AVX-512 per valore: il compilatore spilla). **Butto L1 come luce.** Piano B provato
solo a parole: valori da 32 bit (16 corsie) potrebbero dare fino a 2× su PicoRV32, ma il punto di partenza è sotto
Verilator e non arriva a una differenza "da Olix" (giudizio, STIMATO).

## 4. L2, catena di montaggio sul motore: misurata. Funziona, ma non è una luce.

**Come si misura senza FPGA.** Con K test a turno, fra un'istruzione e quella che dipende da lei passano K cicli:
equivale a compilare ogni test con latenza L' = ceil(14 / K). Un ciclo del chip per K test costa K × VCPL(L') cicli
di macchina; velocità totale = f / VCPL(L'). Compilatore vero, non modificato
(`lab/rtl-fpga/luce-giro3/catena/misura_catena.py`; uscite `catena/risultati/catena_m16.json`, `catena_pico.json`).
La latenza dei salti della rete non è divisa per K: il conto è prudente.

**16 PicoRV32 (31.776 operazioni), MISURATO:**

| k (core) | K=1 VCPL | K=2 | K=4 | K=14 | lavoro core più carico | registri per core | **totale K=14 / K=1, stessi core** |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 32 | 1.077 | 1.070 | 1.067 | 1.064 | 1.064 | 369-377 | 1,01 |
| 64 | 699 | 652 | 643 | 627 | 590 | 246-268 | 1,12 |
| 128 | 659 | 407 | 368 | 359 | 322 | 148-179 | 1,84 |
| 256 | 732 | 424 | 310 | 282 | 211 | 99-104 | **2,60** |

- **Funziona:** sui core sparsi (k 256) la catena dà 2,6 volte i cicli simulati con gli stessi core, e il VCPL per
  test scende verso il lavoro del core più carico. I registri bastano: a k 256 un test ne usa circa 100 su 2.048,
  quindi 14 test ci stanno (MISURATO). Sul Rocket a 64 core a k 80 i registri sono già 1.818-1.894 per core
  (`fase2/risultati/t8-64core-k80-sposta.txt`): lì la catena non ci sta; a k 256 non è misurato.
- **Ma non batte le copie affiancate:** il miglior "cicli per core" resta k 32 con un test (1.077 × 32); la catena a
  k 256 con K 14 dà 0,48 di quello. È lo stesso risultato già misurato con due Rocket nello stesso programma
  (`idee-fable/RISULTATI-TEST3-DUE-ROCKET.md`).
- **E un test solo va più piano**, perché aspetta il suo turno: la catena serve alla regressione, non al test singolo.

**Per €, nella regressione (STIMATO, `catena/economia.py`, rifatto in due modi, `catena/risultati/economia.txt`):**

| Caso, Rocket a 64 core | kHz in tutto | $/h | rispetto a Verilator su CPU, per $ |
| --- | --- | --- | --- |
| Verilator, c7a.48xlarge, 192 test insieme | 249,6 | 9,85 | 1,00 |
| F2 oggi, 1 test, t_x 2 µs | 73,0 | 15,84 | 0,18 |
| F2 oggi + Verilator sui core dell'host | 169,0 | 15,84 | 0,42 |
| F2 con catena K=14 + host | 331,3 | 15,84 | **0,83** |

La catena porta F2 da 0,18 a 0,83 di Verilator per dollaro, ma non sopra. In regressione la CPU resta più economica
(e il conto la favorisce già, perché non conta la contesa della memoria fra 192 copie). **Non è una luce.**

## 5. Risposta: c'è una luce come Olix?

**No.** In questo giro ho costruito e misurato due idee nuove (L1, L2). Tutte e due funzionano come meccanismo e danno
risultati identici a Verilator, ma nessuna batte il leader dove conta: L1 sta a 0,68-0,88× di Verilator per core,
L2 arriva a 0,83× per dollaro in regressione. È un fallimento di questo giro, detto apertamente.

Cosa ho imparato, misurato:
1. **Il nostro vantaggio vero resta il test singolo veloce sui chip grandi** (Rocket a 64 core: 56× Verilator a un
   thread su GitHub, STIMATO in `verilator-veloce/RISULTATI.md`), non il costo della regressione. In regressione la
   CPU vince per dollaro anche con la catena. Questo cambia come si vende: tempo di attesa dello sviluppatore, non
   costo della regressione. Decide Mirco (decisione grande).
2. **La catena è un buon piano B per lo scambio lento su F2**, non una luce: due test a turno nascondono lo scambio
   senza il compilatore a ritmo modulare che la sovrapposizione richiede (`sovrapposizione/RISULTATO.md`). Serve solo
   dove i registri bastano (a k 256 sì; il Rocket a 64 core a k 80 no).
3. **La differenza "senza salti contro con i salti" è la ragione per cui SIMD e GPU perdono contro Verilator sui
   chip piccoli**: vale anche per i nostri core (che sono senza salti), quindi la vittoria si cerca solo dove
   Verilator non sta nella cache, come nel piano.

## 6. Prossimo passo proposto (con la soluzione, a 0 €)

- **Rocket:** rifare `installa-rocket.sh` quando Maven non risponde più 429 (sta riprovando da solo); se resta
  chiuso, chiedere a Mirco di aprire nel proxy il server di riserva (s01.oss.sonatype.org). Poi rifare L1 sul Rocket
  grande (dove Verilator è front-end bound: 40.511 istruzioni per ciclo contro 1.712 di PicoRV32), perché lì la
  forbice di L1 può cambiare: è l'unico caso non misurato che può ribaltare il §3. Costo: 0,5 g.
- **Luce, giro 4 (se Mirco vuole):** cercare dalla parte del test singolo, dove abbiamo il vantaggio misurato: il
  punto debole è "Verilator multithread scala poco" (8 thread ≈ 3,2× uno). La domanda da misurare è quanto va
  Verilator con 8-16 thread sul Rocket a 64 core: serve una macchina più grande, cioè una spesa, e chiede il sì.

## Rischi e limiti

- Il chip grande qui è fatto di PicoRV32 uguali, non è un SoC (niente cache, niente rete): Verilator su un SoC vero
  è più front-end bound (ARMOR), e L1 potrebbe andare meglio. Per questo il primo passo proposto è il Rocket.
- I conti in dollari usano prezzi on-demand e un Verilator per core uguale su Zen 4 e Zen 5 (STIMATO).

## Revisione

(compilata dopo i giri di revisione, sotto)

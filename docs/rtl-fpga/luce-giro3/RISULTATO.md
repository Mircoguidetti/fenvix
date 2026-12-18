# Luce, giro 3: il test di Olix, con prove costruite e misurate (18/12/2026)

Richiesta di Mirco (18/12, "Fallo" e "Sì" a costruire e misurare): trovare una "luce" come quella di Olix, essere
creativi, provare davvero le 2-3 idee migliori a 0 € contro Verilator, buttare quello che non regge.
Skill: gstack `office-hours` (fasi 2B idee, 2.75 panorama, 3 premesse, 4 alternative; gstack 1.111.7.0, commit
`c2a5f2a`, sezioni lette e seguite a mano) per le idee; `review` per codice e misure (sezione "Revisione" in fondo).
Codice: `lab/rtl-fpga/luce-giro3/` (solo file nuovi; motore, compilatore e interprete usati da fuori, non toccati).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO su questa macchina** (Xeon 2,1 GHz, 4 core, AVX-512; un thread): velocità del prototipo "lotti" e di
  Verilator 5.054 sullo stesso chip e con lo stesso banco, con 1, 2 e 8 PicoRV32; risultati identici a Verilator a
  fine programma in tutte le 16 corsie, con 1, 2 e 8 core (`lotti/risultati/prova-multi-intero.txt`); equivalenza
  con l'interprete di riferimento su 40 circuiti casuali con stimoli diversi in ogni corsia (`lotti/prova_lotti.py`,
  `lotti/risultati/prova-lotti.txt`, 40 su 40 uguali). VCPL del compilatore vero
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
testo "ok", 16 corsie su 16, con 1, 2 e 8 core (`prova-multi-intero.txt`). Qui tutte le corsie hanno lo stesso
firmware; l'indipendenza delle corsie è provata a parte da `prova_lotti.py` (stimoli diversi per corsia, 40 circuiti
casuali da 1 a 130 bit, 0 differenze dall'interprete). Il generatore rifiuta, fermandosi con un messaggio, alcune
operazioni che PicoRV32 non usa (mul, div e shrs larghi, confronti con segno larghi): per il Rocket vanno aggiunte.

**Velocità, cicli simulati al secondo con un core della CPU (MISURATO, 300.000 cicli):**

| Chip | Verilator, 1 test | Lotti B=1 | Lotti B=4 | **Lotti B=8** | Lotti B=16 | **Lotti B=8 / Verilator** |
| --- | --- | --- | --- | --- | --- | --- |
| 1 PicoRV32 (1.986 op.) | 6,86 M | 2,30 M | 5,89 M | **6,01 M** | 2,96 M | **0,88** |
| 2 PicoRV32 (3.972 op.) | 4,15 M | 0,60 M | 1,83 M | **2,80 M** | 1,39 M | **0,68** |
| 8 PicoRV32 (15.888 op.) | 0,698 M | 0,123 M | 0,366 M | **0,561 M** | 0,169 M | **0,80** |

(Con il programma intero, 8 core: Verilator 0,761 M, lotti B=8 0,544-0,577 M, 0,72-0,76.) **Attenzione al rumore
(trovato dal revisore esterno al giro 1, poi misurato da me: `lotti/risultati/rumore.txt`, 5 corse alternate per
chip, processo fissato su un core).** Verilator su questa macchina va da 3,9 a 7,6 M cicli/s fra una corsa e l'altra
(1 core). Rapporto lotti B=8 / Verilator, mediana (minimo-massimo): 0,88 (0,75-1,38) con 1 core, 0,85 (0,61-1,09) con
2 core, 0,79 (0,74-0,96) con 8 core. Migliore corsa contro migliore corsa: 6,35/7,58 = 0,84, 2,74/4,34 = 0,63,
0,587/0,790 = 0,74. Con 1 core quindi è vicino alla pari ma sotto; con 2 e 8 core è sotto.

**Perché non regge.** Le istruzioni SIMD fanno davvero 8 test con una istruzione: B=8 è 2,6-4,7 volte B=1. Ma il
codice senza salti costa 3-7 volte quello di Verilator per un test (B=1 contro Verilator: 3,0, 6,9 e 5,7). Il motivo
probabile (giudizio, non misurato) è che Verilator salta i rami non presi e ottimizza il codice, mentre qui ogni
operazione si calcola sempre. Le due cose si mangiano: resta 0,68-0,88× in queste corse (0,63-0,84 migliore contro migliore, sopra). B=16 è
peggio di B=8 (due registri AVX-512 per valore; motivo probabile: il compilatore spilla, giudizio non misurato). **Butto L1 come luce.** Piano B provato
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
| 32 | 1.077 | 1.070 | 1.067 | 1.064 | 1.064 | 364-377 | 1,01 |
| 64 | 699 | 652 | 643 | 627 | 590 | 243-268 | 1,12 |
| 128 | 659 | 407 | 368 | 359 | 322 | 144-179 | 1,84 |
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
| F2 con catena K=14 + host | 317,7 | 15,84 | **0,79** |

La catena porta F2 da 0,18 a 0,52-0,79 di Verilator per dollaro, ma non sopra. (Giro 1 di revisione: prima era 0,83,
perché il conto usava la media per core della FPGA più carica al posto del core più carico; ora il VCPL di oggi,
2.927, si moltiplica per il guadagno misurato della catena a k 256, così il calcolo è lo stesso del motore di oggi.)
**Ipotesi che favoriscono F2 (STIMATO):** (1) con K ≥ 2 lo scambio fra FPGA (t_x 2 µs) si suppone tutto nascosto
dagli altri test; se si paga una volta per giro, K = 14 dà 0,77, se si paga per ogni test 0,62 (`economia.py`, seconda
tabella); (2) 14 banchi di registri per core nel Rocket a 64 core a k 256 non sono misurati (a k 80 un test usa già
1.818-1.894 registri su 2.048); con K = 2 il rapporto è 0,61, e con K = 2 e t_x pagato scende a 0,52-0,56; (3) il
VCPL stimato per il Rocket con K = 14 (2.927 × 0,385 = 1.128) è probabilmente sotto il lavoro del suo core più carico
(almeno 1.186 istruzioni vere in una compilazione precedente: in `fase2/risultati/catene-mux.txt`, FPGA 5, "per core
max" 1.284 meno "NOP max" 98; trovato dal revisore esterno al giro 3, limite corretto al giro 4): con quel limite
250e6/1.186 + 96 = 306,8 kHz, cioè 0,76. Quindi per dollaro: **0,52-0,79**, sempre sotto Verilator. Controllo dei
conti: il secondo modo di `economia.py` controlla unità e costanti scritte a mano; il confronto fra due campi del
JSON controlla solo che `economia.py` legga le righe giuste (il secondo campo è calcolato dagli stessi VCPL), non la
misura, che viene dal compilatore vero. In regressione la CPU resta più economica
(e il conto la favorisce già, perché non conta la contesa della memoria fra 192 copie). **Non è una luce.**

## 5. Risposta: c'è una luce come Olix?

**No.** In questo giro ho costruito e misurato due idee nuove (L1, L2). Tutte e due funzionano come meccanismo e danno
risultati identici a Verilator, ma nessuna batte il leader dove conta: L1 sta a 0,63-0,84× di Verilator per core
(migliore corsa contro migliore; mediane 0,79-0,88), L2 sta a 0,52-0,79× per dollaro in regressione. È un fallimento di questo giro, detto apertamente.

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

**Giro 1** (commit 7087bb6). Skill gstack `review`, revisione completa con tutti gli specialisti (applicati in linea
da un'altra istanza di Claude: gstack non è installato come skill, gli script di telemetria sono saltati; Codex non
installato): 0 CRITICAL, 5 INFORMATIONAL. Ha scritto una prova differenziale (64 semi, 0 differenze; divisioni con
segno 22.742 casi, 0 differenze). Rilievi: prova di equivalenza citata ma assente; corse del programma intero con 1 e
2 core non salvate; operazioni rifiutate non dichiarate; registri a k 32 "369-377" invece di 364-377; righe della
catena non tarate sul motore di oggi. Revisore esterno nuovo (solo file e domanda): **PULITO**, 1 MEDIO (conto in
dollari: 0,83 troppo favorevole, giusto circa 0,79), 2 BASSO (corse con 1 e 2 core non nel file; controllo di
correttezza più debole del detto: stesso firmware in ogni corsia, stampate solo 3 corsie). Ha trovato anche il rumore
di Verilator (sopra, §3) e nessun lavoro precedente mancante (ha aggiunto FoldSim e RTeAAL Sim, stessa categoria).
Correzioni: tutte applicate (`prova_lotti.py` nel repo, `prova-multi-intero.txt` con le 16 corsie contate, rifiuti
scritti nel generatore e qui, 364-377, `economia.py` tarato, rumore scritto).

**Giro 2** (commit 8c20cba). Skill gstack `review` (una passata in linea, gli specialisti applicati da un'altra istanza
di Claude senza leggere uno per uno i file delle sezioni: scostamento dichiarato da lei; script di gstack saltati):
0 CRITICAL, 2 INFORMATIONAL (ipotesi su t_x non scritta qui; numeri del rumore senza file). Ha provato che
`prova_lotti.py` prende errori messi apposta (`ule` sbagliato, corsie mescolate). Revisore esterno nuovo: **PULITO**,
3 BASSO (intervalli dei registri a k 64 e 128; i due modi di `economia.py` non indipendenti; "il compilatore spilla"
non misurato). Correzioni: rumore misurato e salvato (`lotti/risultati/rumore.txt`), ipotesi su t_x e sui registri
scritte (0,61-0,79), intervalli 243-268 e 144-179, secondo modo di `economia.py` rifatto da zero, "spilla" segnato come
giudizio.

**Giro 3** (commit 0e34241). Skill gstack `review` completa (questa volta con tutti i file degli specialisti letti
uno per uno; script di gstack saltati): 0 CRITICAL, 4 INFORMATIONAL (secondo modo di `economia.py` ancora non
indipendente per le righe della catena; caso combinato delle ipotesi non scritto e casi di t_x senza programma;
`rumore.txt` senza script; tolleranza del controllo larga). Revisore esterno nuovo: **PULITO**, 2 BASSO (stesso punto
sui due modi; VCPL del Rocket con K = 14 probabilmente sotto il lavoro del core più carico: 0,77 invece di 0,79).
Correzioni: casi di t_x e caso combinato calcolati in `economia.py` (0,52-0,79), controllo del guadagno da due campi
del JSON, tolleranza 1e-3, frase sui due modi corretta, `misura_rumore.sh` salvato.

**Riepilogo dei giri:** giro 1 PULITO (1 MEDIO, 2 BASSO; gstack 5 INFO); giro 2 PULITO (3 BASSO; gstack 2 INFO);
giro 3 PULITO (2 BASSO; gstack 4 INFO). Giro 4 sulle correzioni del giro 3: sotto.

**Giro 4** (sulle correzioni del giro 3; skill gstack `review` completa con tutti gli specialisti, eseguita da
un'istanza di Claude perché gli script di gstack non sono installati e la skill non ha un revisore esterno suo; più un
revisore esterno nuovo, che ha ricevuto solo i file e la domanda). Revisore esterno: **PULITO**, 1 BASSO (il limite
"almeno 1.173" non è il più stretto: FPGA 5 dà 1.186, quindi 0,76 invece di 0,77). gstack: 0 CRITICI, 3 INFO (lo
stesso limite; il confronto fra due campi del JSON controlla la lettura, non la misura; `misura_rumore.sh` senza
`set -euo pipefail`, senza data e senza riga nel README). Correzioni: limite 1.186 e 0,76 con il calcolo, frase sul
controllo del JSON corretta (anche in `economia.py`), `misura_rumore.sh` si ferma se manca una misura, scrive la data
ed è nel README. L'intervallo 0,52-0,79 non cambia. Giro 5 sulle correzioni del giro 4: sotto.

**Giro 5** (sulle correzioni del giro 4; stessa skill gstack `review` completa, revisore esterno nuovo). Revisore
esterno: **PULITO**, 0 rilievi. gstack: 0 CRITICI, 3 INFO non corretti, con il motivo: se un eseguibile fallisce,
`misura_rumore.sh` si ferma con il suo codice di uscita ma senza un messaggio suo (l'uscita resta comunque segnalata);
i numeri passano come testo a `python3 -c` (vengono dai nostri eseguibili, nessun rischio); "250e6/1.186 + 96" mescola
Hz e kHz nella scrittura, ma il numero 306,8 kHz è giusto. Correggerli avrebbe aperto un sesto giro, oltre il limite di
5, per cose che non cambiano nessun numero.

**Riepilogo finale:** 5 giri, tutti PULITO. Rilievi del revisore esterno: giro 1: 1 MEDIO, 2 BASSO; giro 2: 3 BASSO;
giro 3: 2 BASSO; giro 4: 1 BASSO; giro 5: 0. Nessun CRITICO o ALTO in nessun giro.

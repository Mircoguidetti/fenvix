# Revisore esterno indipendente: `lab/rtl-fpga/fase3a/RISULTATI.md` (21/12/2026)

Cosa ho ricevuto: i file e la domanda ("ogni frase e ogni numero è vero rispetto alle righe grezze, al codice e alle
fonti? etichette giuste? conclusioni oltre i dati? le prove del conto si accorgono di un errore?"). Non ho letto le
altre revisioni in `docs/rtl-fpga/fase3a/gstack/`.

**Esito: PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO provati).

## Come ho controllato

1. Ho fatto girare i due conti e la prova:
   `python3 conto/otto.py risultati/corsa-21-12.txt`, `awk -v dati=../fase2/numeri/dati.txt -f conto/otto.awk
   risultati/taratura.txt risultati/corsa-21-12.txt` (stesse righe), `bash conto/prova_otto.sh` → `PROVA OTTO: OK`.
2. Ho rifatto tutti i conti con un programma mio (`/tmp/ris-esterno4/mio.py`), scritto senza guardare la struttura di
   `otto.py`: bande ricavate da `cicli` (512 × 4096 B / (cicli × 4 ns)) invece del `GB/s` stampato, scrittore più
   carico ricavato da 2.545 parole × 2 B arrotondate a blocchi da 64 B, margini, fattori di lr10, costo.
3. Ho letto `misura/misura.c` (come si fanno p50, p99, n dei campioni, M7, M8, controllo di 0x14), `aws/sulla_macchina.sh`
   (come si contano i minuti, `shutdown`), `aws/tetto.sh`, `costo.py`, e le fonti della fase 2 e dei piani.
4. Ho rifatto la barriera della macchina di sviluppo (`banco/barriera.c`, 4 thread, 3 corse).
5. Ho fatto 4 mutazioni del conto (in una copia in `/tmp/ris-esterno4/m/`) per vedere se `prova_otto.sh` se ne accorge.

## Confermati (veri, con la prova)

**Righe grezze e misure (MISURATO, etichette giuste)**
- 49 righe FNX nel file (righe 4-52), `FNX|FINE|1min|pcim=si|righe=49|errori=0`, tre `FINE_MISURA|errori=0` (r. 17, 44, 51).
- M1 288 cicli = 1,152 µs, p99 291 = 1,164; 4 KB 416 = 1,664. M2 343 = 1,372, p99 404 = 1,616; 4 KB 614 = 2,456.
- L_w = (343 − 288 − 3) × 4 = 208 ns; b(1) = 3 in `taratura.txt`.
- M3: 512 × 4096 / (41.625 × 4) = 12,596 GB/s (stampato 12,60); in_volo=1 2,46; in_volo=4 9,74 (cresce) e 9,64
  (fisso): differenza 0,10, quindi "±0,1" vero. M4: 512 × 4096 / (36.643 × 4) = 14,308.
- p99/p50: M1 291/288 = 1,010; M2 404/343 = 1,178; M5 1900/1610 = 1,180; M6 3330/1920 = 1,734; 7060/3260 = 2,166.
- n dei campioni: M5, M6 64 B e OCL `n < 2000 ? : 2000`; M6 4 KB `m = 200`; M7 `g < 2 ? 200 : 20` (64 B e 4 KB su
  200, 64 KB e 1 MiB su 20); M8 media di `t / GIRI_BARRIERA` con 100.000 giri; 8 thread fissati su `id % 24`.
- M6 64 B max 601.663.707 ns = 0,6 s; p99 = `v[n*99/100]` = indice 1980 di 2000: sopra stanno al più 19 campioni,
  quindi "al più 20" è vero.
- M6 4 KB: 4096/3260 = 1,256 GB/s. M7 64 KB h2c: 65536/32880 = 1,993 GB/s.
- 0x14: `misura.c` stampa `FNX|AVVISO|0x14 ...` se il valore non è 31; nessun AVVISO fra le 49 righe. Vero.
- `contatore_shell` 32.768 = 512 × 64. Vero.
- M9: 2 thread × 12 core × 1 socket = 24 vCPU, 1 nodo. Vero.
- Minuti: `minuti()` fa la divisione intera per 60 da `T0`, preso subito prima di `FNX|INIZIO`: "1min" vuol dire
  60-119 s. "Fra 1 e 2 min" e "al più verso le 15:28:30" (15:11:27 + 119 s + 15 min = 15:28:26) veri.
- Costo con il disco da 120 GB: 18 min → 0,674 €, 25 min → 0,936 €; tipico 60 min con 300 GB → 2,27 €. Ripartizione
  "5 + 15 + 2 + 10 = 32" e "28" uguale al commento di `costo.py` r. 11-12 e a `TIPICO_MIN=60` di `tetto.sh`.

**Conto a 8 FPGA (STIMATO, etichette giuste)**
- PCIM diretto: mio conto 5,709 e 13,926 µs (con le bande da `cicli`; con le bande stampate, come `otto.py`, 5,71 e
  13,92). Pezzi: scrittura 208 + 35.840/14,31 = 2.713 ns; attesa 1.152-2.304; lettura 1.844-3.996. Veri.
- p99: 1,5 × (440 + 2.504,5 + 3 × 1.164 + 2.844,4) + 404 = 14.327 ns → 14,33; 14,68 − 14,33 = 0,35. Veri.
- Con l'host: BAR4 33.853-55.845 ns; XDMA 57.649-71.661; barriera attiva 1 µs 12.052-34.044 e 35.848-49.860; 2 µs
  13.052-35.044 e 36.848-50.860. Veri.
- Margini 64 core: k 96 250 MHz 1,073-1,473, 375 MHz 1,609-2,209; k 80 0,905-1,243 e 1,358-1,864. Veri.
  Con l'host: al più 0,102 (250) e 0,154 (375); attiva 1,164 / 1,115 (k 96, 250), 0,982 / 0,941 (k 80, 250); XDMA al
  più 0,008. Veri.
- 35,958 − 6.084/250 = 11,622 µs; 13,92 − 11,62 = 2,30; seconda lettura di attesa × 1,5 = 1.728 ns = 1,73. Veri.
- Fase 2: margini 1,07 e 1,26 a 10 µs e 250 MHz (`RISULTATI-fase2.md` r. 32); budget 14,68 a r. 57 di `PIANO-v3.md`;
  13,92 − 10 = 3,92. Veri.
- Byte: FPGA 3 manda 2.544, 2.539, 2.539, 2.543, 2.539, 2.545, 2.539 = 17.788 parole (`a2-contatori-k96.txt`);
  ⌈2.545 × 2 / 64⌉ × 64 = 5.120 B; 7 × 5.120 = 35.840; media 34.865 × 2 / 8 = 8.716. Formula uguale al piano sez. 5.

**lr10 (STIMATO, etichette giuste)**
- f = 5.120.000 / 1.541.605 = 3,3212; esponente ln(34.865/3.291) / ln(1.470.854/32.565) = 0,6194; f2 = 2,1034.
  Fonti: 3.291 parole del Rocket grande a F = 8 (`FRA-FPGA.md` r. 253), 32.565 operazioni (r. 11 e `dati.txt`),
  34.865 (`REGISTRI.md` r. 281), 1.470.854 (`FRA-FPGA.md` r. 242).
- t_x: f = 3,32 → 13,130-32,554 µs; f2 → 9,236-22,781. Margini f = 3,32: k 96 0,166-1,111 / 0,249-1,667; k 80
  0,140-0,938 / 0,210-1,407. Veri.
- Fattori massimi: k 96 250 4,037 e 1,186; 375 6,179 e 2,039; k 80 250 2,850 e 0,713; 375 5,387 e 1,724. Veri.
- "3 casi su 4 con × 3,32, 4 su 4 con × 2,10, nel pesante no": con f2 il margine leggero più basso è 1,098 (k 80,
  250); il fattore massimo pesante più alto è 2,04 < 2,10. Vero.
- 32,55 − 14,68 = 17,87 → 17,9; lettore alla media 21,826 µs, differenza 10,728 → "circa 10,7"; k da 1,5 a 1,0 vale
  10,717 → "circa 10,7"; 21,82 − 14,68 = 7,14. Veri.
- A2: 15.694 / 34.865 = 45,0%; 2.048/2.545 = 80,5%, 2.048/2.539 = 80,7% → "80-81%"; "+1-2 g" e "aspetta la misura di
  t_x della fase 3a" in `REGISTRI.md` sez. 4 (r. 177-180). Veri.
- `PIANO-v4.md` r. 65: "quota F2 a 192 vCPU". Vero.

**Barriera della macchina di sviluppo** (rifatta qui: 4 thread, 3 corse): attiva 614, 569, 793 ns; `pthread_barrier`
27.924, 25.563, 26.341 ns. Dentro gli intervalli scritti ("da 0,57 a 1,28 µs", "25-32 µs").

**Le prove del conto si accorgono di un errore (mutazioni, `/tmp/ris-esterno4/m/`)**
- solo in `otto.py`, fattore massimo pesante diviso per `b_lo` invece di `b_hi` → `PROVA OTTO: FALLITA`;
- solo in `otto.awk`, esponente con 3.290 invece di 3.291 → `FALLITA` (diff 9.24 contro 9.23);
- stesso errore nei due modi (404 ns tolti dal caso pesante di lr10) → `FALLITA` (caso a mano).

## Rilievi

**BASSO 1 — un errore uguale nei due modi, nei margini a 375 MHz, passa la prova.** Il caso a mano controlla solo
"250 MHz" (margine k 96 e fattore massimo k 96); i margini a 375 MHz, quelli di k 80 e le righe dei margini di lr10
li controlla solo il confronto python-awk. Prova: ho messo in tutti e due i programmi lo stesso errore (VCPL × 1,1 a
375 MHz nei margini di lr10): `prova_otto.sh` → `PROVA OTTO: OK`, mentre `otto.py` stampa `375 MHz 0.23-1.52`
invece di `0.25-1.67`. I numeri di oggi sono giusti (rifatti da me sopra): è un buco della prova, non un errore nei
risultati. Si chiude aggiungendo al caso a mano una riga a 375 MHz e una riga dei margini di lr10.

**BASSO 2 — il limite basso del costo è un po' alto.** "Fra circa 18 e 25 min ... fra 0,67 e 0,94 €". Dalle righe:
accesa 15:10:32, `FNX|FINE` al più presto 15:11:27 + 60 s, spegnimento 15 min dopo → al più presto 15:27:27, cioè
16,9 min → 0,63 € (stessi prezzi di `costo.py`, disco 120 GB). Il limite basso giusto è "circa 17 min, 0,63 €".
Differenza di 4 centesimi, su un numero già STIMATO: non cambia nulla.

**BASSO 3 — nella seconda stima di lr10 l'esponente è preso fra parole e operazioni, ma si applica al rapporto delle
istruzioni x86.** f = 3,32 è il rapporto delle istruzioni x86 (lr10 / 64 core); l'esponente 0,62 è fra parole e
operazioni FNX-IR. Il testo non dice che si prende il rapporto x86 al posto di quello delle operazioni (che per lr10
non c'è). Fatto tutto con le x86 (Rocket grande 40.511, 64 core 1.541.605, `dati.txt`): esponente
ln(10,594)/ln(38,05) = 0,649, fattore 2,18 invece di 2,10; t_x 9,48-23,38 µs invece di 9,23-22,78; margini leggeri
ancora tutti sopra 1 (il più basso 1,088), pesanti ancora tutti sotto 1 (il più alto 0,918). Le conclusioni non
cambiano; basta una frase che lo dica.

## Aperti (non verificabili con le fonti che ho, non sono errori)

- "I numeri sono stati rifatti ... dai revisori (gstack/08*, 09*)": non ho letto quella cartella per regola.
- Ora di accensione, "in spegnimento" alle 15:35, disco da 120 GB, controllo finale 0/0/0: vengono dall'uscita di
  `raccogli.sh` incollata, già scritti come DICHIARATO.
- Quanto A2 abbassi davvero i byte di lr10: lr10 non ha FNX-IR, e il testo lo dice ("si sa solo con la matrice").
- Nota di lavoro: la prima volta ho fatto girare `prova_otto.sh` così com'è, e lo script costruisce sempre in
  `/tmp/fnx-3a-otto` (cartella che c'era già); le mutazioni le ho fatte su una copia che costruisce in
  `/tmp/ris-esterno4/fnx`. Nessun file del repo è cambiato, tranne questo rapporto.

## Conclusioni oltre i dati?

No. Ogni numero "64 core" ha accanto "se lr10 scambiasse quanto il 64 core"; la sezione lr10 dice che il caso
pesante non arriva all'obiettivo e di quanto; le barriere attive sono scritte come STIMATO, non misurate sulla F2;
k, Δ_s e la bandierina vista da un'altra FPGA sono scritti come non misurati.

**Esito: PULITO** — 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.

# Fase 3a, revisore esterno indipendente dei risultati (09b, 21/12/2026)

Domanda: ogni frase e ogni numero di `lab/rtl-fpga/fase3a/RISULTATI.md` è vero rispetto alle righe grezze, al codice e
alle fonti? Le etichette sono giuste? Le conclusioni dicono più dei dati? I programmi del conto e i test sono giusti?

Letto: `RISULTATI.md`, `conto/otto.py`, `conto/otto.awk`, `conto/prova_otto.sh`, `banco/barriera.c`,
`risultati/corsa-21-12.txt`, `risultati/taratura.txt`, `risultati/barriera-sviluppo-21-12.txt`, `misura/misura.c`,
`aws/sulla_macchina.sh`, `aws/raccogli.sh`, `aws/tetto.sh`, `costo.py`, `PIANO-3a.md` sez. 5 e rischi R4-R6,
`fase2/numeri/dati.txt`, `fase2/numeri/soglia.py`, `fase2/risultati/a2-contatori-k80.txt` e `-k96.txt`,
`RISULTATI-fase2.md`, `PIANO-v3.md` r. 55-59, `PIANO-v4.md` r. 63-67. Non letto: il contenuto di
`docs/rtl-fpga/fase3a/gstack/` (solo `ls` per vedere che i file 08 e 08b citati esistono).
Lavori temporanei in `/tmp/ris-esterno2/`.

## Cosa ho fatto

1. Conto mio da capo (`/tmp/ris-esterno2/mio_conto.py`), con i numeri presi dalle righe grezze e non dai campi
   arrotondati: B_r = 512 × 4096 B / (41.625 × 4 ns) = 12,596 GB/s; B_w = 512 × 4096 / (36.644 × 4) = 14,308 GB/s;
   L_r = 288 × 4 = 1.152 ns; L_w = (343 − 288 − 3) × 4 = 208 ns; W = R_max = 7 × 80 × 64 = 35.840 B (2.545 parole
   × 2 B = 5.090 B, cioè 80 blocchi da 64 B); R_min = 34.865 × 2 / 8 = 8.716 B. Risultato:

   | | mio conto | RISULTATI.md |
   | --- | --- | --- |
   | PCIM diretto | 5,709-13,926 µs | 5,71-13,92 |
   | PCIM, p99 di M1 e M2 | 14,328 | 14,33 |
   | host BAR4 / XDMA | 33,853-55,845 / 57,649-71,661 | 33,85-55,84 / 57,65-71,66 |
   | host con barriera attiva BAR4 / XDMA | 12,052-34,044 / 35,848-49,860 | 12,05-34,04 / 35,85-49,86 |
   | margini k 96 (250 / 375 MHz) | 1,073-1,473 / 1,609-2,209 | 1,07-1,47 / 1,61-2,21 |
   | margini k 80 | 0,905-1,243 / 1,358-1,864 | 0,91-1,24 / 1,36-1,86 |
   | t_x per margine 1, k 80 a 250 MHz | 11,62 µs | 11,62 |

   (13,926 contro 13,92: viene dal campo `GB/s=12.60` già arrotondato nelle righe; 6 ns, nessun effetto.)
2. `python3 conto/otto.py risultati/corsa-21-12.txt` e `awk -v dati=../fase2/numeri/dati.txt -f conto/otto.awk ...`:
   stesse righe, uguali ai numeri sopra.
3. `conto/prova_otto.sh` su una copia in `/tmp/ris-esterno2/albero` (cartella di costruzione e SDK di AWS copiati in
   `/tmp/ris-esterno2`, per non toccare `/tmp/fnx-3a-otto` e `/home/claude/ext/aws-fpga`): `PROVA OTTO: OK`.
   Ho rifatto a mano il caso tondo del test (basso 7.871,6 ns, alto 17.780 ns, BAR4 7.679 e 14.864 ns, margine
   0,885-1,367): giusto.
4. `banco/barriera.c` compilato e fatto girare qui (stessa macchina: Intel Xeon 2,3 GHz, 4 core, 1 thread per core):
   pthread 26.269 e 32.234 ns, attiva 897 e 1.035 ns con 4 thread; con 2 thread 13.955 e 427 ns. La barriera ad
   attesa attiva è corretta (il contatore si azzera prima di cambiare il giro, nessuno esce prima).

## Confermati (veri rispetto a righe, codice e fonti)

- Righe: 49 righe FNX, `righe=49`, tre `FINE_MISURA|errori=0`, nessuna riga `AVVISO` (che `sulla_macchina.sh` manda
  sulla console con le altre, r. 87): quindi anche "0x14 come atteso, nessun avviso" (misura.c r. 400-401) è vero.
- Tabella dei numeri MISURATI: tutti giusti (M1 288/291/416 cicli; M2 343/404/614; M3 12,60 a 16 e 32 in volo,
  2,46 a 1, 9,74 a 4 con fisso 9,64, quindi ±0,1; M4 14,31 nei due modi; M5 1.610 ns; M6 1.920 / 3.260 / 970 ns,
  max 601.663.707 ns = 0,6 s; M7 26.360 / 26.090 / 32.880 / 36.060 / 140.700 / 150.640 ns, 65.536 / 32.880 =
  1,99 GB/s; M8 22.801 ns). Campioni: 10.000 (M1, M2), 2.000 (M5, M6 64 B, OCL), 200 (M6 4 KB, M7 64 B e 4 KB),
  20 (M7 64 KB e 1 MiB) come in misura.c r. 258, 284, 306, 336. p99 / p50: 1,01, 1,18, 1,18, 1,73, 2,17.
  "Al più 20 campioni sopra p99": misura.c prende `v[n*99/100]` = indice 1.980, quindi al più 19 sopra: vero.
- M8: thread fissati alle CPU 0-7 (misura.c r. 358), media su 100.000 barriere. 32.768 / 512 = 64 = 4.096 / 64.
- Topologia: 2 × 12 × 1 = 24 vCPU, un nodo (`node0|cpu=0-23`).
- Tempi: `minuti()` è divisione intera da T0 (sulla_macchina.sh r. 15, 19): "fra 1 e 2 min" giusto;
  15:11:27 + 2 + 15 min = 15:28:27. Costo: con 1,98 $/h, disco 120 GB, IPv4, cambio 1,0855, IVA 1,22 viene 2,246 €/h:
  18 min 0,67 €, 25 min 0,94 €; `costo.py` dà 2,27 € per 60 min. 15 + 2 + 10 + 5 = 32 come nel commento di costo.py.
- Formula: otto.py e otto.awk fanno esattamente la sez. 5 del piano (k e Δ_s solo nel modo PCIM; modo con l'host
  M5 + W/B_w + R/B + M8 + Δ_s; XDMA con latenza a 64 B più banda a 64 KB). Byte per ciclo: la FPGA 3 manda
  2.544 + 2.539 + 2.539 + 2.543 + 2.539 + 2.545 + 2.539 = 17.788 parole, più della metà di 34.865: vero; la divisione
  fra FPGA è la stessa a k 80 e k 96 (`a2-contatori-k80.txt` e `-k96.txt` hanno le stesse coppie), quindi usare gli
  stessi byte per le due righe è giusto.
- Margini della fase 2: con la stessa formula 250 × (35,958 − 10) / 6.084 = 1,07 e / 5.135 = 1,26, con 2 µs 1,40 e
  1,65: uguali a `RISULTATI-fase2.md` r. 31-32. 13,92 − 10 = 3,92; 14,68 − 14,33 = 0,35; 1,5 × 1.152 = 1,73 µs;
  13,92 − 11,62 = 2,30.
- Fonti citate: PIANO-v3 r. 57 (14,68 µs, STIMATO), PIANO-v4 r. 65 (f2.48xlarge, quota 192 vCPU): giuste.
- Barriera sulla macchina di sviluppo: 0,57-0,83 µs e 27,0-30,7 µs con 4 thread sono i numeri del file.
- Etichette: MISURATO per le righe della corsa, STIMATO per t_x, k, Δ_s, costo e barriera attiva, RIPORTATO per
  obiettivo e byte della fase 2: giuste, con le eccezioni sotto.

## Rilievi

### ALTO 1. Il t_x usa i byte del chip a 64 core, ma viene confrontato con budget e obiettivo di lr10; il rischio R5 del piano non è applicato né dichiarato

Prova (righe dei file):
- `PIANO-3a.md` r. 252: "R5: lr10 non ha FNX-IR (fase 2): i suoi byte scambiati si stimano dal 64 core in proporzione".
  r. 202-203: il t_x va in `soglia.py` "per dare la velocità su lr10".
- `otto.py` r. 18-20 e `otto.awk` r. 222: W e R sono i byte del 64 core (`a2-contatori-k96.txt`, file
  `/tmp/c0/64/rocket.fnx`), senza nessuna proporzione verso lr10.
- I termini di confronto sono di lr10: budget 14,68 µs ("Per il 3× su lr10 ... allo scambio restano 14,68 µs",
  PIANO-v3 r. 57); obiettivo 27.810 Hz = 3 × Parendi su lr10 (`dati.txt` r. 3); VCPL 6.084 e 5.135 sono presi
  "al carico per core di lr10 a 266 / 320 core per FPGA" (`dati.txt` r. 10-11); i margini 1,07-1,26 di confronto sono
  quelli di lr10 (`RISULTATI-fase2.md` r. 31).
- `RISULTATI.md` non nomina mai lr10 né R5 (grep: nessuna riga), e la sezione "NON verificato" non lo dichiara.

Conto (`/tmp/ris-esterno2/mio_conto.py`): lr10 ha 5.120.000 / (1.541.605 / 1.470.854) = 4,885 M operazioni,
3,32 volte il 64 core (stessa formula di `soglia.py`). Con i byte moltiplicati per un fattore s e le latenze uguali:
- il caso pesante supera il budget di 14,68 µs già con s = 1,094 (9,4 % di byte in più);
- con s = 3,32 (proporzione alle operazioni): t_x 13,13-32,55 µs, margini a 250 MHz k 80 0,14-0,94, k 96 0,17-1,11;
- con s = 1,82 (radice di 3,32, crescita più lenta): t_x 8,34-20,53 µs, margini k 80 0,63-1,13, k 96 0,75-1,34.

Quindi le frasi "Il modo PCIM diretto ci sta in tutto l'intervallo, anche nel caso più pesante" (r. 72-73) e "a 375
MHz, e a 250 MHz con k 96, si arriva all'obiettivo in tutto l'intervallo" (r. 89) valgono per il chip a 64 core, non
per lr10, che è il caso a cui si riferiscono budget e obiettivo. Non è provato quanto scambia lr10 (non ha FNX-IR):
è provato che RISULTATI non applica il passo che il piano chiedeva e non lo dichiara, e che basta il 9,4 % di byte in
più per far cadere la frase sul budget. Correzione minima: dire che t_x è con i byte del 64 core, aggiungere R5 a
"NON verificato" e la sensibilità ai byte (soglia 1,094 per il budget; margini con s = 3,32), oppure fare la
proporzione come dice il piano.

### BASSO 1. La barriera attiva da 1 µs con 8 thread è meno prudente di quanto dice il "quindi"

`RISULTATI.md` r. 96-98: da 0,57-0,83 µs con 4 thread "1 µs con 8 thread sulla F2 è quindi STIMATO". Sulla stessa
macchina, con lo stesso programma, ho misurato 0,897 e 1,035 µs con 4 thread (sopra 1 µs già con 4); il commento di
`otto.py` r. 27 cita a sua volta 0,66-1,13 µs. L'etichetta STIMATO c'è e la conclusione non cambia: perché il modo
BAR4 leggero perda il margine 1 a k 96 / 250 MHz serve t_x > 35,958 − 5.135 / 250 = 15,42 µs, cioè una barriera
oltre 4,37 µs. Correzione: scrivere la forbice vera vista qui (0,57-1,13 µs con 4 thread) e che 8 thread costano di più.

### BASSO 2. Due fatti del paragrafo sul costo non sono nei file del repo

"il disco vero da 120 GB" e "raccogli.sh ... l'ha trovata in spegnimento" non stanno in `corsa-21-12.txt` (la
testata ha solo il controllo finale) né in altri file (grep "120 GB": solo RISULTATI.md). Effetto sul costo: 180 GB
in meno = 0,0197 $/h, meno di 0,01 € su 25 min. Correzione: segnarli come DICHIARATI (da dove) o salvare l'uscita di
`raccogli.sh`. Nello stesso paragrafo "1-2 min invece dei 32 previsti (... avvio 5)": i 32 contano l'avvio, gli
1-2 no (l'avvio vero è circa 1 min, 15:10:32 → 15:11:27); nessun effetto sui numeri.

## Aperti (non provati, non contano come rilievi)

- Δ_s = 2 × 202 ns (AnandTech) e "F2 usa Milan": non ho ricontrollato la fonte sul web; la M9 dice AMD EPYC 7R13,
  che è Milan, quindi la seconda parte torna.
- I p99 come "la più lenta delle 8 FPGA": il massimo atteso di 8 campioni sta più vicino al p89 che al p99, quindi
  il conto con i p99 è prudente; non l'ho misurato.
- Le bande M3 e M4 sono con una FPGA sola; con 8 FPGA è il fattore k, già dichiarato STIMATO.
- I test di `prova_otto.sh` non hanno un caso fatto a mano per XDMA e per la barriera attiva (solo l'uguaglianza
  python = awk); il mio conto da capo dà gli stessi numeri, quindi oggi non c'è un errore.

## Esito

Rilievi provati: CRITICO 0, ALTO 1, MEDIO 0, BASSO 2.

**NON PULITO** (un ALTO: il t_x a 8 FPGA è con i byte del 64 core ma è confrontato con budget e obiettivo di lr10,
senza il passo R5 del piano e senza dichiararlo).

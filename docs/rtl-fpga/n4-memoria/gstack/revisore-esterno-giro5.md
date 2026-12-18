# N4 (O7, O8, O5): revisore esterno, giro 5 (18/12/2026)

Revisore: un'istanza di Claude nuova, che ha ricevuto solo i file e la domanda. Non ho letto i rapporti degli altri
revisori in `gstack/`. Non ho cambiato nessun file del repo tranne questo. Le mie uscite sono in `/tmp/rev5e/`.

Domanda: misurare O7 (la memoria più grande di lr10 sta in 64 KiB per core?), O8 (URAM di dati se le memorie stanno solo
in alcuni core) e O5 (memoria di programma risparmiata con un programma condiviso), con le etichette sui numeri, e
portare O5 e O8 a Mirco con i numeri e una raccomandazione, senza deciderle.

## Cosa ho controllato e come

1. **Diff dell'ultimo commit** (`git diff 3cd77da 2f360b7`): definizione di "parole" del programma, A3 e A4 in "In breve"
   e §1, nota su G del 64 core, O5 che si riapre anche con il piano B "1 su 2", seconda porta di scrittura in A2,
   `conti_extra.sh` che legge le quote da `o5-quota.txt`, righe "1 su 2" in `conti_n4.py` e `conti_n4.awk`.
2. **Passi 6 e 7 di `esegui.sh` rifatti** con uscite in `/tmp/rev5e/`: `o8-o5-conti.txt`, `o8-o5-conti-awk.txt` e
   `conti-extra.txt` sono uguali a quelli in `risultati/` (diff senza le righe `#`: nessuna differenza).
3. **O8 e A5 rifatti con un programma mio** (`/tmp/rev5e/mio_conto.py`, non usa `conti_n4.py`): legge `core.tsv` e
   `memorie.tsv` e controlla che la somma delle memorie sia uguale alla somma per core. Mette le memorie insieme con il
   best-fit decrescente invece del first-fit, e calcola anche il limite inferiore ceil(parole / 16.384). Risultati
   uguali al documento: per FPGA "al posto" 60-72, "insieme" 9-10 (uguale al limite inferiore, quindi è il minimo vero),
   "una a testa" 104-163; Gemmini 69, 14, 166. Core per FPGA con 4, 3 e 2 BRAM, per "oggi", "al posto", "insieme",
   "1 su 2/4/8" e A5 ("1 su 2" 533 / 640 con 3 e 2 BRAM; 800 / 960 e 840 / 1.008 con 2 BRAM): tutti uguali.
4. **"Insieme" contato in core da 2 URAM** (`/tmp/rev5e/core_mem.py`): il documento conta le URAM, ma un core con memoria
   ne ha 2 e una memoria non si divide fra core. Servono 5 core per FPGA nel 64 core e 7 in Gemmini (5 memorie da 32.768
   parole). Con "1 su 8" ce ne sono 32 e 10, quindi la conclusione "messe insieme bastano sempre" regge anche così.
5. **Quote di O5 rifatte a modo mio** (`/tmp/rev5e/mia_quota.py`): conto i nodi per copia dalla mappa `*.ist.json` e le
   istruzioni da `w.tsv` con il collegamento a registri e memorie. Escono 94,52% e 95,83% (64 core, 64 × 21.723 e 63 ×
   34.153 + 1 × 34.150), 23,91% e 38,51% (PE, 256 × 115 e 256 × 332), 10,93% e 9,09% (corsie, 15 × 1.252 + 1 × 1.274).
   Tutte uguali a `o5-quota.txt`. Limite: `w.tsv` l'ha scritto `quota_ripetuta.py`, quindi il conteggio delle
   istruzioni è indipendente solo dal collegamento in poi.
6. **Numeri nuovi dell'ultimo commit, a mano, da `o8-o5-conti.txt`:** "1 su 2" con 3 BRAM: 64 core 523, 560, 560, 526,
   560, 560 (prudente) e 628-672 (tetto); Gemmini 452, 491, 505 e 542, 590, 606. Contro 400 / 480 si va da +13% (452 / 400)
   a +40% (560 / 400, 672 / 480). Con 4 BRAM 420 / 504, cioè +5%. Con 2 BRAM nel 64 core 523-688 / 628-826. A5 "1 su 2"
   con 3 BRAM 533 / 640, cioè +33%. Tutto giusto. `conti_extra.sh` prende le 4 righe "istruzioni FNX-W" e usa la 2, la 3
   e la 4 (0,3851, 0,0909, 0,476): giusto; 46,7, 43,8 e 2,9 sono uguali.
7. **Nota su G del 64 core (7-9 copie per FPGA, un tile su due FPGA):** rifatta da `memorie.tsv`, guardando dove stanno
   le memorie di ogni tile: per FPGA 9, 8, 8, 7, 9, 8, 8, 8 tile, e solo `tile_prci_domain_15` ha memorie su 2 FPGA. Questo
   torna (vedi l'aperto 2).
8. **O7:** il dump `mt-mm_32.dump` r. 89-95 (`_end+0x3f` = 0x80005a7f, `bgeu a0,a1` verso se stessa); pila 0x4000 sopra
   tp = 0x80005a40, quindi 0x80009a40 = 39.488 byte; `.hex` di 8.192 righe, l'ultima non zero è la 2.368. `SimTLRAM.sv`
   r. 318 `SIZE(16384)`, `BITS(8)`, `LANES(8)` = 128 KiB. Ho cercato tutti gli array `reg [..] x [0:N]` nel Verilog con un
   comando mio: il più grande è 2.048 × 64 bit (8.192 parole); `SimRAMLoadHex` ha `storage [0:SIZE-1]` da 64 bit, cioè
   65.536 parole. La lista `o7-lr10-lista.tsv.gz` dà 5.605 memorie, 1.914.345 parole, una sola sopra 8.192 parole, 101 da
   8.192 (97 cache dati e 4 banchi L2) e un `cc_dir` da 6.656. Tutto come nel documento.
9. **Riferimenti:** `CAPACITA.md` r. 279/281/282 (O5/O8/O7), r. 103 (2.016 BRAM, 800/960); `ISA.md` r. 38-40 (W ≤ 32.768);
   `isa.csv`, bit liberi di `LLD` (36-15) e di `LST` (58-48), campo `f` di `LUT` in due pezzi; `FnxRocket.scala` r. 47
   (`WithExtMemSize(0x10000)` in `FnxMultiProvaConfig`); `legalizza.py` r. 452; `compila.py` r. 27 e 81-83; `costo.py`
   r. 6; `catene-mux.txt` r. 74 (131.072); `sposta-64core-cpp.txt` (VCPL 2.927); `compilatore-corsa.txt` r. 27 (3.969,
   217.064, 2.951); `CONTROLLO.md` N4 (1-1,5 g, piano C 3-5 g); `PIANO-v4.md` r. 36-38. Tutti giusti.
10. **Altri conti:** costi O8 3-4 g e O5 8-11,5 g (somme giuste); durata 09:26-10:19 = 0,9 h; ore dei commit (10:19,
    10:42, 10:59, 11:09, 11:18) uguali al §6; A1, 4 compilazioni = circa 53 min (1.546 s l'una per il 64 core); 945 / 518
    = 1,82; 5.605 / 640 = 8,76; Gemmini più piccolo programma 2.386 > 2.048 (A5 non vale), 64 core più grande 1.407.

## Rilievi (solo provati)

**B1 — BASSO. "Con 3 BRAM per core nemmeno" è sbagliato per "1 su 4", e manca un terzo caso in cui O5 si riapre.**
"In breve" punto 3 (r. 69-71): "con O8 a "1 su 4" o "1 su 8" oggi non aggiunge core (con 3 BRAM per core nemmeno: O8 "1 su
8" arriva già al tetto, 560 / 672)". Prova da `risultati/o8-o5-conti.txt`, blocco con 3 BRAM: "1 core su 4 con 2 URAM: ...
core per FPGA 533 / 640", mentre O5 con "1 su 4" dà "560 / 672" in tutte le 9 righe (64 core e Gemmini). Quindi con 3
BRAM e N = 4 (la scelta che il §3 consiglia quando conta il margine del VCPL) O5 aggiunge +5%, non zero. Il §4 (r. 257)
dice "Si riapre in due casi" e non conta questo. Peso piccolo: è lo stesso +5% che il documento chiama "solo +5%" nel caso
"1 su 2" con 4 BRAM, e la raccomandazione non cambia. Correzione: "con 3 BRAM e "1 su 8" nemmeno; con 3 BRAM e "1 su 4"
+5% (533 / 640 → 560 / 672)".

**B2 — BASSO. "+a% / +b%" vuol dire due cose diverse.** Nel documento "x / y" vuol dire caso prudente / tetto (800 / 960
URAM libere), per esempio "420 / 504 (+58% / +57%)". Però "785-840 / 942-1.008, +23% / +31%" (r. 72 e 238), "316-370 ...
(+19% / +39%)" e "288-309 ... (+8% / +16%)" (r. 65-66) usano "+a% / +b%" per dire dal minimo al massimo. Prova: 785 / 640 =
+22,7% e 840 / 640 = +31,3% nel caso prudente; 942 / 768 = +22,7% e 1.008 / 768 = +31,3% nel tetto. Quindi tutti e due i
casi vanno da +23% a +31%. Chi legge "+23% / +31%" come prudente / tetto pensa che il caso prudente dia +23% e il tetto
+31%, e sbaglia. I numeri sono giusti, è sbagliata solo la scrittura. Il punto c'era già prima dell'ultimo commit.
Correzione: scrivere "da +23% a +31%", come il documento fa già con "da +13% a +40%".

Nessun rilievo CRITICO, ALTO o MEDIO.

## Aperti (si chiudono solo con una prova che qui non si può fare; senza voto)

1. **O5 e O8 insieme.** Se G copie uguali leggono lo stesso programma (I1), anche i core che tengono le memorie di ogni
   copia devono stare nello stesso posto in ogni copia. Quei posti devono cadere sui core con URAM di dati della forma "1 su
   N". I numeri "O5 + O8" del §4 contano solo le URAM e non questo vincolo. Per contare (STIMATO): ogni tile del 64 core
   ha circa 18.000-20.000 parole di memoria, quindi gli bastano 1-2 core da 2 URAM. Il vincolo sembra facile, ma lo
   dice solo il compilatore con I1.
2. **"Un tile sta su due FPGA" (r. 221).** L'ho rifatto solo dal posto delle memorie (`memorie.tsv`): lì un solo tile,
   il 15, è diviso. Il posto della logica di ogni tile non è nei file salvati (bisognerebbe rifare la compilazione di
   26 min), quindi la logica di altri tile potrebbe essere divisa. Questo cambia solo la frase, non G = 8, che il
   documento già scrive come scelta che chiede I1 e non come misura.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (B1, B2), 2 aperti. Tutti i numeri che ho rifatto a modo mio sono uguali
al documento e ai file dei risultati, anche quelli cambiati nell'ultimo commit.

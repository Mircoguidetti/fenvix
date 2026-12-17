# Revisore esterno, giro 3: CAPACITA.md (17/12/2026)

Giudicati: `docs/rtl-fpga/capacita/CAPACITA.md` e `calcoli/` (dati.txt, capacita.py, capacita.awk, le due uscite).
Non ho letto le revisioni precedenti in `gstack/`. Non ho modificato nessun file oltre a questo. Nessuna compilazione.
Mio programma di controllo: `/tmp/rev3/controllo.py` (fuori dal repo).

## Verdetto: PULITO

Zero rilievi CRITICO o ALTO provati. Tre rilievi MEDIO (etichette e condizioni da scrivere meglio, nessun numero del
documento è sbagliato nei conti) e un BASSO.

## Cosa ho rifatto

- `python3 -I capacita.py dati.txt` e `awk -f capacita.awk dati.txt` rieseguiti: `diff` con le uscite salvate vuoto
  per tutti e due (stampato "PYSAME" e "AWKSAME").
- Ogni riga `corsa` di dati.txt confrontata con i file: rocket128 k 12 (parole_max 4028, istruzioni 46908), gem_piccolo
  k 44 (3019, 120187), gem_piccolo k 40 fermo sui registri, gem_serie k 80 (2951, 217064, riga 27; `k_minimo` 80 riga
  41), gem_serie k 72 fermo sui registri (corsa 2), r64 k 256 (`sposta-64core-cpp.txt`), r64 k 80 fermo con "core 28:
  2604 registri" (`t8-64core-k80.txt`). Tutti giusti.
- Costo delle 8 FPGA: somma delle 8 FPGA 1.583.657 = 1.504.983 + 78.674 copie; massimo 203.541; 1,0767 × 1,0282 =
  1,1071. Giusto.
- 1.292 parole: `catene-mux.txt` riga 75 ("FPGA 1 ... per core max 1292"). Ho controllato nel codice che sono parole
  del programma con i NOP: `fpga_lenta.py` riga 88 usa `i['istruzioni']`, che in `compila.py` è `len(p)` del
  programma. Giusto.

## Punti confermati (con la prova)

1. **Parendi** (letto il 17/12 su arxiv.org/html/2403.04714v2): "sr15 and lr10 have about 20 million gates (excluding
   SRAMs)"; "we estimated sr2 and lr2 to have about 200 and 320 thousand gates"; tab. 3 lr2 0,09 e lr10 5,12 M
   istruzioni x64 per ciclo; "srN is a N×N Constellation mesh NoC consisting of N×N-3 small Rocket cores"; "lrN is
   similar to srN, but we use large cores with an FPU and VM". Quindi 97 core per lr10 è corretto come STIMATO.
2. **Manticore** (arXiv 2301.09413v4): tab. 7 LUT 545, BRAM 4, URAM 2, DSP 1; "The quantity of URAMs limits the
   number of cores to 398"; nota: "Out of 800 available URAMs, the cache requires four". Il registro è in 4 BRAM
   2048×17 (per questo 4 BRAM per core ha senso anche per noi).
3. **Gemmini** (arXiv 1911.09925, fig. 6a): "Spatial Array (16x16) 116K", "Scratchpad (256 KB) 544K", "CPU (Rocket,
   1 core) 171K". Giusto.
4. **ZeBu Server 5** (scheda Synopsys mar. 2023): "Max Capacity Up to 3.8 billion gates, single rack". DICHIARATO, giusto.
5. **FoldSim** (arXiv 2611.26472, UCLA): "with 4,096 logical Rocket tiles sharing just two physical copies"; "the
   1,024-node datacenter uses 865 k versus 174 M"; FPGA Alveo V80. Giusto.
6. **Samsung 1-2 miliardi di porte, non IA**: coerente con `aziende-ai/FONTI-GREZZE.md` riga 58 e `ANALISI.md` righe
   150-155.
7. **ISA**: 2.048 registri, 4.096 istruzioni da 64 bit, 16.384 parole per URAM, `SEND #core` con indirizzo assoluto
   del core (`isa.csv` riga 25: `core:36:26`). Il cambio per un programma condiviso (§6, punto 2) è reale.
8. **Memoria dati per core** (§2): `compila.py` righe 76-79, `parole_per_core` = numero intero di URAM della memoria
   più grande, al più `W_MAX` 32.768 parole (2 URAM). Gemmini 16×16 usa 2 URAM ("core da 32768 parole" negli errori
   di `compilatore-corsa.txt`). Quindi 266/320 core per FPGA per Rocket grande, 64 core e Gemmini 16×16 è coerente.
9. **Conti del §4, §6, §7**: rifatti dai due programmi, uguali. Quota ripetuta 99,3%, tabella G, 3-4 copie di
   Gemmini per FPGA (3 × 80 × 3 URAM = 720 ≤ 800), rapporti 31-181 e 118-345.
10. **Il ponte x86 regge su un terzo chip di Parendi** (mio controllo): sr2, 200.000 porte e 0,06 M x86, con 1,241
    x86 per operazione (nostro Rocket piccolo, 15.483 / 12.477) dà 4,14 porte per operazione, dentro l'intervallo
    3,73-4,86. Dice che in Parendi porte / x86 è quasi costante (3,3-3,9); non dice se la loro x86 vale la nostra
    (vedi rilievo M2).
11. **Il tetto del programma di 2.873 (Rocket) ha un riscontro misurato**: `catene-mux.txt` riga 17, Rocket piccolo a
    k 4 (3.119 operazioni per core) si ferma su "programmi oltre 4096 parole: {(0, 1): 4177, ...}". Un tetto misurato
    fra 1.560 e 3.119 per quel chip è coerente con 2.137-2.873 stimati.

## Rilievi (corretti, con la prova)

### M1. MEDIO. "Oggi" a 1 FPGA e "limite misurato" a 8 FPGA: l'estrapolazione del carico non è dichiarata come stima

- §1 punto 3 dice "carichi misurati a 1 FPGA, STIMATO solo il numero di core per FPGA" e dà 0,41-0,90 M operazioni
  per FPGA "oggi". Ma il carico per core è misurato a k 12-80, non a 266-320: anche il fatto che quel carico regga con
  3-27 volte più core è una stima. Nessuna corsa del repo ha più di 80 core a 1 FPGA con un carico alto (Rocket grande
  k 128 e 256 hanno 254 e 127 operazioni per core; Gemmini 16×16 k 160 ne ha 770).
- I dati del repo dicono che il carico che riesce cambia molto da chip a chip e non cresce con la taglia:
  Rocket 128 bit (33.898 operazioni) riesce a 2.825; Gemmini 8×8 (83.694) si ferma a 2.092; Gemmini 16×16 (123.145)
  si ferma a 1.710 e anche a 1.924 (k 64, `compilatore-corsa.txt`); il 64 core (stessi core Rocket, 1,47 M) si ferma
  a 2.298 a 8 FPGA. Il valore alto, 0,90 M = 320 × 2.825, è 27 volte il chip su cui è misurato.
- Allo stesso modo §1 punto 2 ha il titolo "Il limite di oggi su 8 FPGA, misurato", ma "meno di 4,89-5,88 M" è un
  conto (2.298 × 8 × 266-320) fatto con un solo chip a k 80: è misurato che il 64 core a k 80 si ferma, non che ogni
  chip a 266-320 core si fermi sopra quel carico. Il §4 lo mette sotto "STIMATO", il §1 no.
- Correzione: in §1 punti 2 e 3 scrivere "STIMATO: carico misurato su un solo chip e a k 12-80, portato a 266-320
  core". I numeri non cambiano.

### M2. MEDIO. "Il conto diretto ... è sbagliato per un motivo misurabile" (§5) non è provato

- Parendi: lr2 = 2 × 2 − 3 = **1 core Rocket grande** con FPU e VM, cioè lo stesso tipo di core del nostro Rocket
  grande, più una rete 2×2. Il §5 dice che lr2 ha 2,2 volte le nostre istruzioni x86 "quindi è un chip più grande".
  Ma Parendi usa "Verilator v5.006 ... (-O3)", noi 5.054 (`istruzioni-verilator.txt` riga 2): la differenza può venire
  dalla versione o dal banco, non solo dalla taglia. Il documento stesso lo scrive fra i limiti, poi lo esclude.
- Il mio controllo (`/tmp/rev3/controllo.py`, eseguito): x86 di Parendi per core in più da lr3 a lr10 =
  51.579-54.000; nostri per core in più (64 core contro Rocket grande) = 23.827; rapporto 2,16. lr2 / nostro Rocket
  grande = 2,22. Lo stesso fattore circa 2,2 vale per core e per chip intero: va bene sia con "i core di lr sono 2,2
  volte i nostri" (scelta del documento) sia con "la x86 di Parendi è 2,2 volte la nostra per la stessa logica".
  I dati non scelgono.
- Peso: con la seconda ipotesi le porte per operazione sono circa 9,8 invece di 3,7-4,9 (tutte le colonne "porte"
  circa 2-2,6 volte più alte) e lr10 ha circa 2,2 M operazioni invece di 4,1-4,9 M (ci starebbe più facilmente). La
  direzione delle conclusioni non cambia (lr10 non peggiora, il chip da miliardi di porte resta fuori), ma
  l'intervallo in porte non è chiuso.
- Correzione: togliere "è sbagliato"; scrivere che 3,7-4,9 vale se la x86 per operazione è la stessa fra le due
  versioni di Verilator, e che 9,8 non è escluso finché non si fa O3 (Yosys sul nostro Rocket grande dà le porte per
  operazione senza passare dalla x86, e quindi anche le operazioni di lr10 = 20 M / porte per operazione). Anche "buon
  segno" sull'accordo lr10/lr2: i due intervalli usano gli stessi due rapporti x86 nostri, quindi l'accordo prova solo
  che porte/x86 di Parendi è costante (punto 10 sopra).

### M3. MEDIO. "lr10 ci sta a 320 core" non scrive la condizione sulla memoria più grande di lr10

- `compila.py` righe 76-79: la memoria locale è al più `W_MAX` 32.768 parole (64 KiB) e una memoria non si divide fra
  core (`PROGETTO-fase2.md` T1: "Una memoria non si divide fra core"). Se la memoria più grande di lr10 supera 64 KiB,
  lr10 non si compila affatto con l'ISA v1 (campo `#base` da 15 bit, `ISA.md` §1); se sta in 32 KiB valgono 400-480
  core invece di 266-320.
- `fase2/NUMERI.md` §2 lo dice: "La memoria più grande di lr10 non è nota qui (non c'è il suo FNX-IR)". CAPACITA.md
  §1 punto 5 e §7 dicono "ci sta a 320 core per FPGA" senza questa condizione, e il §0 "NON verificato" non la elenca.
- Correzione: aggiungere al §0 e al §1 punto 5 "se la memoria più grande di lr10 sta in 64 KiB (non noto)".

### B1. BASSO. "Oggi il limite sono i 2.048 registri" (§3) non vale per i Rocket a 1 FPGA

- `catene-mux.txt` riga 17: Rocket piccolo a k 4 scartato per "programmi oltre 4096 parole"; riga 29: Rocket grande a
  k 1-8 scartato per "in media più di 4096 istruzioni per core" (k 8 = 4.071 operazioni per core). Per i chip Rocket a
  1 FPGA il limite misurato oggi è già la memoria di programma, non i registri. Il resto del §3 non cambia (anzi è un
  riscontro del tetto, punto 11).
- Correzione: "oggi il limite sono i registri per Gemmini e per il 64 core a 8 FPGA; per i Rocket a 1 FPGA è già il
  programma".

## Punti aperti (da decidere con un test o una misura)

| # | Punto | Come si chiude |
| --- | --- | --- |
| A1 | Porte per operazione: 3,7-4,9 o fino a 9,8 (M2) | O3 del documento: Yosys sul Verilog del Rocket grande, poi lr10 = 20 M / porte per operazione |
| A2 | Carico per core a 266-320 core, a 1 e a 8 FPGA (M1) | O2 del documento (corse k 80 e k 96 del 64 core dopo il salvataggio dei registri) |
| A3 | Memoria più grande di lr10 (M3) | Generare lr10 con Chipyard e contare le righe `mem` del suo FNX-IR, come fatto per i Rocket |
| A4 | Tetto del programma a 8 FPGA 2.277 (lineare, da una corsa prima dello spostamento) | O2; le stime dei revisori in `NUMERI.md` (4.290-5.112 istruzioni e 3.934-4.070 parole a circa 2.296 per core) danno un tetto fra circa 1.840 e 2.390: il documento cita solo la prima |
| A5 | Numeri NVDLA (1.024 MAC int8, 2,4 mm², 16 nm, WikiChip) | Non li ho verificati: WikiChip non risponde ai programmi automatici. Non pesano sulle conclusioni |
| A6 | Core per FPGA veri (266-320) e programma condiviso nel core RTL | Sintesi della fase 3 (O1, O5 del documento) |

## Note senza voto

- BRAM: 70,9 Mb / 36 Kb dà 2.016,7; 2.016 blocchi danno 70,875 Mb (70,9 arrotondato). Il documento usa 2.017. Nessun
  effetto: 2.016 / 4 = 504 e 2.016 × 800 / 960 / 4 = 420, gli stessi numeri.
- §0 dice "Durata vera nel §9", ma il §9 è ancora vuoto ("Da completare dopo i giri"): da riempire prima di chiudere.
- Il secondo modo (awk) legge lo stesso dati.txt: controlla i conti, non i dati. I dati li ho controllati io sui file
  (sopra).

## Fonti lette da me

- arxiv.org/html/2403.04714v2 (Parendi), arxiv.org/pdf/2301.09413v4 (Manticore), arxiv.org/pdf/1911.09925 (Gemmini),
  arxiv.org/abs/2611.26472 e /pdf (FoldSim), synopsys.com zebu-server5-spec-mar2023.pdf.
- File del repo: quelli citati sopra con le righe.

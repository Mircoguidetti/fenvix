# N4: tre misure che decidono la forma del core della fase 3 (O7, O8, O5) (18/12/2026)

Richiesta: Mirco, 18/12 09:25 UTC (thread "Misurare memoria core fase 3"), voce N4 di
`../controllo-piano/CONTROLLO.md` e righe 276-282 di `../capacita/CAPACITA.md`. Costo 0 €. Nessun file del motore, del
compilatore, dell'interprete o della fase 3 toccato: programmi in `lab/rtl-fpga/n4-memoria/`, che usano il
compilatore della fase 2 da fuori.

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` r. 36-38):** ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui non ci sono
numeri di mercato: solo memoria del core.

Etichette: MISURATO (misurato da noi oggi), STIMATO (calcolo o giudizio nostro), RIPORTATO (fonte terza o altro file
del repo), DICHIARATO (detto da un venditore). 1 URAM = 16.384 parole da 16 bit = 32 KiB (`contratti/ISA.md`).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** le memorie di lr10 lette dal suo Verilog pubblicato da Parendi (due programmi diversi, stessi numeri);
  i programmi della fase 2 rigenerati e ricompilati in questa macchina (64 core su 8 FPGA a k 256, Gemmini 16×16 a
  k 80), uguali a quelli salvati (stesse operazioni, stesso VCPL: `risultati/rigenera.txt`); dove il compilatore mette
  ogni memoria, core per core; quanta parte dei due chip sta in copie uguali (mappa delle istanze, due programmi).
- **RIPORTATO:** che `BigRocket10x10CoreMeshConfig` sia il lr10 dell'articolo: lo dicono il nome (10×10 − 3 = 97
  core, la formula di Parendi per srN/lrN, `CAPACITA.md` §0) e il conteggio, 97 core (MISURATO); la cartella è del
  repository `epfl-vlsc/parendi-paperspace-demo` degli autori, commit 46cb8a7 del 15/02/2024; il Makefile la compila
  per l'IPU con `ROCKET_SIZE=Big`, `DIMS=10x10`.
- **STIMATO:** core per FPGA (800-960 URAM libere e 4 BRAM per core, come in `CAPACITA.md` §2: la sintesi del core
  non c'è ancora); il guadagno del programma condiviso (vale solo con un compilatore che compila un blocco una volta,
  idea I1); i giorni di lavoro.
- **NON verificato:** il VCPL quando le memorie stanno solo in alcuni core (serve il cambio del compilatore: la prova
  è scritta al §5, punto aperto A1); quanti BRAM usa davvero il nostro core (lo dice la sintesi della fase 3, O1); le
  memorie di lr10 nel nostro FNX-IR (abbiamo il suo Verilog, non il suo FIRRTL: §1).

## In breve

1. **O7: No, la memoria più grande di lr10 non sta in 64 KiB: è di 128 KiB (4 URAM).** È la memoria del banco di
   prova (`TestHarness/mem/srams/mem`, 16.384 voci da 64 bit, indirizzo a 14 bit), non del chip. Tutte le altre 5.507
   memorie di lr10 stanno in 16 KiB o meno (al più 8.192 parole, mezza URAM): cache dati dei 97 core, banchi della L2.
   (MISURATO, `risultati/o7-lr10.txt`, rifatto in `o7-lr10-awk.txt`.) Il nostro 64 core ha la stessa memoria del banco
   a 64 KiB: per questo oggi ci sta. **Soluzione:** un core con 4 URAM di dati per quella sola memoria (campo
   `#base` da 15 a 16 bit; c'è posto libero nelle istruzioni `LLD` e `LST`, `ISA.md` §7). Con O8 (sotto) è lo stesso
   meccanismo, quindi costa poco in più (STIMATO 0,5 g). Piano B: memoria divisa fra due core nel compilatore (3-5 g,
   STIMATO in `CONTROLLO.md` N4).
2. **O8: le URAM di dati sono quasi tutte vuote; se le memorie stanno solo in alcuni core, i core per FPGA passano da
   266 a 420 (+58%) e da 320 a 504 (+57%)**, e lì si fermano sul tetto dei BRAM (STIMATO, 4 BRAM per core). Lo
   confermano i programmi veri (MISURATO il posto delle memorie):
   - 64 core su 8 FPGA: oggi 512 URAM di dati per FPGA; ne servono 60-72 lasciando le memorie dove le mette il
     compilatore di oggi, 9-10 mettendole insieme. Su 2.048 core solo 518 hanno una memoria.
   - Gemmini 16×16 (1 FPGA, 80 core): oggi 160 URAM; ne servono 69 dove sono oggi, 14 messe insieme.
   **Raccomandazione: Sì a O8, nella forma "1 core su 4 ha 2 URAM di dati, gli altri nessuna"** (più un core da 4 URAM
   per O7): basta a tutti e due i chip con le memorie messe insieme nei core con memoria (128 URAM per FPGA contro 10
   servite; 40 contro 14). Costo STIMATO 3-4 g fra ISA, compilatore, modelli e core (§5). Punto aperto da misurare
   prima di chiudere il core: quanto cresce il VCPL quando le letture delle memorie si concentrano in meno core (A1).
3. **O5: con il programma condiviso le URAM di programma scendono molto (64 core: -47% a -84% con 2-8 copie per
   URAM), ma dopo O8 non danno core in più**, perché il limite diventa il BRAM, non le URAM. Senza O8, O5 da solo dà
   316-370 core per FPGA invece di 266 (+19% / +39%) sul 64 core e 288-313 su Gemmini (+8% / +18%), meno di O8 da
   solo. Quota in copie uguali (MISURATA): 64 core **94,5%** delle operazioni (95,8% delle istruzioni), non il 99,3%
   STIMATO in `CAPACITA.md`; Gemmini 16×16 **23,9%** (38,5% delle istruzioni) nelle 256 PE della matrice, 34,8% con
   le 16 corsie dell'unità di scala. **Raccomandazione: No per ora** (una memoria di programma per core, come oggi):
   costa di più (indirizzo relativo di `SEND`/`XSEND`, istruzione distribuita a più core, compilatore che compila un
   blocco una volta) e oggi non aggiunge core. Si riapre solo se la sintesi della fase 3 mostra 2 BRAM per core o
   meno: allora O5 + O8 arrivano a 840-1.008 core per FPGA (STIMATO, §4).

O5 e O8 sono decisioni di Mirco (`CAPACITA.md` r. 279 e r. 281): qui ci sono i numeri e una raccomandazione, non la
decisione.

## 1. O7: la memoria più grande di lr10

**Fonte (RIPORTATO):** il Verilog di lr10 generato dagli autori di Parendi, in
`github.com/epfl-vlsc/parendi-paperspace-demo`, cartella `workloads/src/rocket/BigRocket10x10CoreMeshConfig`
(1.568 file, 70 MB). Il repository di Parendi non ha la configurazione di lr10; questa cartella sì, già generata.

**Come (MISURATO, due modi):**
- `memorie_verilog.py`: legge tutti i moduli, segue la gerarchia da `TestHarness` con i parametri delle istanze e conta
  ogni memoria in ogni istanza; rimette insieme le memorie che il generatore di macro ha spezzato (`split_*` dentro
  `*_ext`), perché nel FIRRTL, la nostra entrata, sono una memoria sola. Parole come il nostro compilatore:
  profondità × ceil(larghezza / 16) (`legalizza.py` r. 452, `compila.py` r. 81-83).
- `memorie_verilog.sh` (secondo modo, grep e awk, senza gerarchia): parametri `SIZE`, `BITS`, `LANES` dell'istanza di
  `SimRAMLoadHex`, somma delle parti di ogni `*_ext`, il più grande array scritto nei moduli, istanze di
  `TilePRCIDomain`.

**Risultato (tutti e due i modi uguali):**

| Memoria di lr10 | Dimensione | Parole da 16 bit | URAM | Sta in 64 KiB? |
| --- | --- | --- | --- | --- |
| Banco di prova, `TestHarness/mem/srams/mem/storage` | 16.384 × 64 bit = 128 KiB | 65.536 | 4,00 | **No** |
| L2, `cc_banks_0..3` (una per banco) | 2.048 × 64 bit = 16 KiB | 8.192 | 0,5 | Sì |
| Cache dati di ogni core, `data_arrays_0` (97) | 512 × 256 bit = 16 KiB | 8.192 | 0,5 | Sì |
| Directory della L2, `cc_dir` | 128 × 832 bit | 6.656 | 0,41 | Sì |
| Tutte le altre (5.400 circa) | | al più 4.096 | | Sì |

- 97 core (MISURATO, istanze di `TilePRCIDomain`), come la formula di Parendi.
- Riscontro con un nostro numero: la cache dati di ogni core di lr10 ha 131.072 bit, uguale alla nostra misurata sul 64
  core (`fase2/risultati/catene-mux.txt` r. 74, `rockettile_dcache_data_arrays_0`, 131.072).
- In tutto 5.508 memorie, 1,86 M parole (114 URAM se messe insieme; 110 senza il banco di prova). 4.423 di queste sono
  code piccole (meno di 64 parole) scritte come array nel Verilog di firtool-1.30; nel nostro FIRRTL potrebbero essere
  di meno (il 64 core ne ha 945 per 64 core): non lo sappiamo senza il FIRRTL di lr10.
- La dimensione della memoria del banco di prova è un parametro del banco di Parendi (`SIZE(16384)` in `SimTLRAM.sv`).
  Il programma di prova (`mt-mm_32.hex`) riempie le prime 2.368 righe da 64 bit su 8.192 (18,5 KiB), ma la memoria
  usata durante la corsa (pile, dati) non l'ho misurata: rimpicciolirla cambierebbe il chip rispetto a quello misurato
  da Parendi, quindi non si propone.

**Soluzione proposta (STIMATO):** un core con 4 URAM di dati che tiene solo quella memoria. Servono: `#base` a 16 bit
(oggi 15, `ISA.md` r. 39 e r. 168: in `LLD` i bit 36-15 sono liberi, in `LST` i bit 58-48; un campo in due pezzi è già
previsto, `ISA.md` §7), W per core nel file del programma, e nel compilatore il permesso di una memoria fino a 4 URAM
in quel core. Con O8 sono gli stessi cambi (W diverso per core): +0,5 g. Piano B: memoria divisa fra due core nel
compilatore (3-5 g, `CONTROLLO.md` N4); piano C: 4 URAM in tutti i core che possono tenerla (costa URAM, peggio di
oggi).

## 2. Programmi della fase 2 rifatti

I FNX-IR e i programmi compilati della fase 2 non sono salvati nel repo (stavano in `/tmp` di un'altra macchina). Con il
sì di Mirco (18/12 09:30) sono stati rifatti qui, con gli script del repo e le versioni che fissano
(`lab/rtl-fpga/n4-memoria/esegui.sh`, `risultati/rigenera.txt`, MISURATO):
- Rocket a 64 core: 1.470.854 operazioni, 945 memorie; compilato su 8 FPGA a k 256: **VCPL 2.927, uguale alla corsa
  salvata** `fase2/risultati/sposta-64core-cpp.txt`. 1.546 s.
- Gemmini 16×16 + Rocket: 123.145 operazioni, 161 memorie; compilato a k 80: **VCPL 3.969, 217.064 parole, core più
  pieno 2.951, uguali a** `gemmini/risultati/compilatore-corsa.txt`. 44 s.

`compila_e_misura.py` scrive, per ogni core, le parole di programma e le parole di memoria che il compilatore ci ha
messo, e per ogni memoria il suo core (`risultati/*.core.tsv`, `*.memorie.tsv`).

## 3. O8: URAM di dati se le memorie stanno solo in alcuni core

**Cosa si conta (per FPGA):** URAM di dati in quattro modi. *Oggi*: ogni core prende la memoria della memoria più grande
del chip (2 URAM). *Al posto*: le memorie restano nei core dove le mette il compilatore di oggi, ma solo quei core
prendono URAM (ceil(parole del core / 16.384)). *Insieme*: le memorie della FPGA messe nel minor numero di URAM
(first-fit decrescente; una memoria non si divide). *Una a testa*: ogni memoria in un core suo. Programmi
`conti_n4.py` e, in modo indipendente, `conti_n4.awk` (legge un altro file, `memorie.tsv`, e rifà tutto, anche
l'impacchettamento): stessi numeri, `risultati/o8-o5-conti.txt` e `o8-o5-conti-awk.txt`.

| Chip, corsa | Core | Core con memorie | URAM dati oggi | Al posto | Insieme | Una a testa |
| --- | --- | --- | --- | --- | --- | --- |
| 64 core, 8 FPGA, k 256 (per FPGA) | 256 | 60-68 | 512 | **60-72** | **9-10** | 104-163 |
| 64 core, 8 FPGA (in tutto) | 2.048 | 518 | 4.096 | 524 | 76 | 946 |
| Gemmini 16×16, 1 FPGA, k 80 | 80 | 62 | 160 | **69** | **14** | 166 |

Tutto MISURATO (posto delle memorie dato dal compilatore). Il programma riempie il 26,9% delle sue URAM nel 64 core e il
66,2% in Gemmini.

**Core per FPGA** (STIMATO: core = min(URAM libere / (1 + URAM di dati per core), tetto BRAM); URAM libere 800 nel
caso prudente e 960 nel tetto, `CAPACITA.md` §2; densità della FPGA più carica):

| Caso | 4 BRAM per core (come Manticore) | 2 BRAM per core |
| --- | --- | --- |
| Oggi (2 URAM di dati per core) | 266 / 320 | 266 / 320 |
| 64 core, al posto | **420 / 504 (+58% / +57%)**, tetto BRAM | 624 / 749 |
| 64 core, insieme | 420 / 504, tetto BRAM | 769 / 923 |
| Gemmini, al posto | **420 / 504**, tetto BRAM | 429 / 515 |
| Gemmini, insieme | 420 / 504, tetto BRAM | 680 / 817 |
| Gemmini, una a testa | 260 / 312 (-2%) | 260 / 312 |
| **Proposta: 1 core su 4 con 2 URAM** | **420 / 504** | 533 / 640 |

`CAPACITA.md` §6 aveva STIMATO 10-326 URAM di dati per FPGA e 420 / 504 core: la misura cade dentro (60-72 al posto,
9-10 insieme) e conferma i 420 / 504.

**La forma proposta, "1 core su 4 con 2 URAM di dati":** il core della fase 3 si sintetizza in due versioni (con e
senza memoria dati), e il compilatore mette le memorie solo nei core con memoria. Con 256 core per FPGA ci sono 128 URAM
di dati: bastano per il 64 core (servono 10 insieme, 72 al posto) e per Gemmini (40 contro 14 insieme; al posto ne
servirebbero 69, quindi il compilatore deve metterle insieme nei core con memoria). "1 core su 8" basta solo messe
insieme e non dà core in più con 4 BRAM per core (stesso tetto). Il core da 4 URAM per O7 si aggiunge a parte.

## 4. O5: programma condiviso fra core uguali

**Quota in copie uguali (MISURATO, `quota_ripetuta.py` sulla mappa delle istanze; secondo modo `quota_ripetuta.sh` con
jq: stesse operazioni):**

| Chip | Blocco ripetuto | Copie | Operazioni FNX-IR nelle copie | Istruzioni FNX-W nelle copie |
| --- | --- | --- | --- | --- |
| Rocket a 64 core | core Rocket (`tile_prci_domain*`) | 64 × 21.723 | **94,52%** | **95,83%** (64 × 34.153, una ne ha 3 in meno) |
| Gemmini 16×16 + Rocket | PE della matrice (`mesh_i_j`) | 256 × 115 | **23,91%** | **38,51%** (256 × 332) |
| Gemmini 16×16 + Rocket | corsie dell'unità di scala | 16 × 841 | 10,93% | 9,09% (non tutte uguali: 1.274 e 1.252) |

Le istruzioni FNX-W sono contate dopo `legalizza` e prima di catene, bilanciamento e LUT (lì `W.da_dove` dice da
quale operazione nasce ogni istruzione, `costo.py` r. 6). Il 99,3% di `CAPACITA.md` §6 era STIMATO con un modello
lineare: l'uncore del 64 core è 80.582 operazioni, non 9.735 (cresce con i core).

**Guadagno (STIMATO, formula di `CAPACITA.md` §6: programma per core = (1 − s) + s / G URAM):** G è il numero di core
che leggono la stessa URAM di programma; deve stare **nella stessa FPGA**, quindi nel 64 core su 8 FPGA G è al più 8
(8 copie per FPGA). In Gemmini una PE pesa 332 istruzioni: un core ne tiene circa una riga (16 PE), quindi G = 16.

| Chip | G | URAM di programma | Core per FPGA senza O8 | Con O8, 4 BRAM per core | Con O8, 2 BRAM per core |
| --- | --- | --- | --- | --- | --- |
| 64 core (s 94,5-95,8%) | 2 | 2.048 → 1.067-1.080 (-47%) | 316-317 / 379-380 | 420 / 504 (niente in più) | |
| 64 core | 4 | → 576-596 (-71%) | 349-350 / 419-420 | 420 / 504 | |
| 64 core | 8 | → 331-354 (-83%) | 368-370 / 441-444 | 420 / 504 | 840 / 1.008 |
| Gemmini (s 23,9-47,6%) | 16 | 80 → 44-62 (-22% / -45%) | 288-313 / 345-375 | 420 / 504 | 840 / 1.008 (insieme) |

**Perché la raccomandazione è No per ora:** con 4 BRAM per core (la stima di oggi) O8 da solo arriva già al tetto dei
BRAM, e O5 non aggiunge core; senza O8, O5 dà meno di O8 (+19-39% contro +57-58%) e solo sui chip fatti di copie (sul
Rocket grande, un core solo, zero). In più costa di più: `SEND #core` e le caselle di `XSEND` con indirizzo relativo,
una URAM che manda la stessa istruzione a G core nello stesso ciclo (da progettare e misurare in sintesi), e un
compilatore che compila il blocco una volta e lo mette G volte con lo stesso schema (idea I1) (`CAPACITA.md` §6). Si
riapre se la sintesi della fase 3 (O1) mostra 2 BRAM per core o meno: allora O5 + O8 danno 840-1.008 core per FPGA
contro 420-504 di O8 da solo.

## 5. Costo delle due scelte e punti aperti

**Stima del lavoro (STIMATO, senior, voce per voce):**

| Lavoro | O8 (1 core su 4) | O5 | Motivo |
| --- | --- | --- | --- |
| ISA e file del programma: W per core, `#base` a 16 bit (O7) | 0,5 g | 1-1,5 g (`SEND` e `XSEND` relativi) | contratto, prove del modello |
| Compilatore: memorie solo nei core con memoria, messe insieme | 1-1,5 g | 3-5 g (I1: blocco compilato una volta, schema uguale) | `dividi.py` mette le memorie con un limite uguale per tutti |
| Modello di riferimento e modello C++ | 0,5 g | 1 g | W per core; istruzione distribuita |
| Core RTL della fase 3 | 0,5-1 g (due versioni dello stesso core) | 2-3 g (URAM condivisa, distribuzione dell'istruzione) | il core si scrive comunque in fase 3 |
| gstack e revisore | 0,5 g | 1 g | |
| **Totale** | **3-4 g** | **8-11,5 g** | |

**Punti aperti, con la prova che li chiude (non con un'altra revisione):**
- **A1 (O8):** mettere le memorie solo in 1 core su 4 concentra le loro letture e scritture in meno core: nel 64 core
  oggi le memorie stanno in 60-68 core per FPGA, con la proposta in 64; in Gemmini oggi in 62 core, con la proposta in
  20. Il VCPL può salire. Prova: compilare 64 core e Gemmini con il vincolo (dopo il cambio del compilatore, 0 €,
  circa 1 h di macchina) e confrontare il VCPL con 2.927 e 3.969. Piano B se sale troppo: 1 core su 2 con memoria
  (400 / 480 core per FPGA, STIMATO, `o8-o5-conti.txt`) oppure le memorie piccole
  in BRAM nei core senza URAM.
- **A2 (O5 e O8):** BRAM per core del nostro core vero: lo dice la sintesi della fase 3 (O1, già nel piano).
- **A3 (O7):** memorie di lr10 nel nostro FNX-IR (numero di code piccole): lo dice il FIRRTL di lr10 quando lo si
  genera (Chipyard con `BigRocket10x10CoreMeshConfig`); la memoria più grande non cambia, perché è un parametro del
  banco di prova (`SIZE 16384`).

## 6. Durata e revisione

**Stima (CONTROLLO.md N4):** 1-1,5 g (O7 0,5 g, O8 0,25-0,5 g, O5 0,25-0,5 g). **Durata vera (MISURATA dagli orari):**
inizio 09:26 UTC, strumenti 09:30-09:42, programmi rifatti 09:42-10:13, conti e documento fino alle 10:40 circa: circa
1,2 h prima della revisione. **Molto prima della stima, quindi per la regola del progetto il lavoro si rivede da
capo:** il revisore esterno rifà i numeri dai file di partenza (vedi sotto). Motivi del tempo corto: il Verilog di lr10
era già pubblicato dagli autori (la stima contava di ricostruirlo dalla configurazione), e gli script di installazione
e di compilazione del repo hanno funzionato al primo colpo.

Revisione gstack e revisore esterno: rapporti in `gstack/` (vedi la tabella dei giri sotto, aggiunta dopo la
revisione).

# N4: tre misure che decidono la forma del core della fase 3 (O7, O8, O5) (18/12/2026)

Richiesta: Mirco, 18/12 09:25 UTC (thread "Misurare memoria core fase 3"), voce N4 di
`../controllo-piano/CONTROLLO.md` e righe 276-282 di `../capacita/CAPACITA.md`. Costo 0 €. Nessun file del motore, del
compilatore, dell'interprete o della fase 3 toccato: programmi in `lab/rtl-fpga/n4-memoria/`, che usano il
compilatore della fase 2 da fuori.

**Cosa vendiamo e a chi (riga di riferimento, `PIANO-v4.md` r. 36-38):** ore di simulazione RTL più veloci di
Verilator, dentro la CI, a startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Qui non ci sono
numeri di mercato: solo memoria del core.

Etichette: MISURATO (misurato da noi oggi), STIMATO (calcolo o giudizio nostro), RIPORTATO (fonte terza o altro file
del repo), DICHIARATO (detto da un venditore). 1 URAM = 16.384 parole da 16 bit = 32 KiB (`contratti/ISA.md`). Per il
programma invece "parole" vuol dire istruzioni da 64 bit: una URAM ne tiene 4.096 (per esempio 217.064, 2.951, 2.048 e
1.407 sono istruzioni).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** le memorie di lr10 lette dal suo Verilog pubblicato da Parendi (due programmi diversi, stessi numeri);
  quanta memoria del banco di prova può toccare il programma di prova di Parendi (lettura statica del suo dump);
  i programmi della fase 2 rigenerati e ricompilati in questa macchina (64 core su 8 FPGA a k 256, Gemmini 16×16 a
  k 80), uguali a quelli salvati (stesse operazioni, stesso VCPL: `risultati/rigenera.txt`); dove il compilatore mette
  ogni memoria, core per core; quanta parte dei due chip sta in copie uguali (mappa delle istanze, due programmi).
- **RIPORTATO:** che `BigRocket10x10CoreMeshConfig` sia il lr10 dell'articolo: lo dicono il nome (10×10 − 3 = 97
  core, la formula di Parendi per srN/lrN, `CAPACITA.md` §0) e il conteggio, 97 core (MISURATO); la cartella è del
  repository `epfl-vlsc/parendi-paperspace-demo` degli autori, commit 46cb8a7 del 15/02/2024; il Makefile la compila
  per l'IPU con `ROCKET_SIZE=Big`, `DIMS=10x10`.
- **STIMATO:** core per FPGA (800-960 URAM libere e 4 BRAM per core, come in `CAPACITA.md` §2: la sintesi del core
  non c'è ancora); il guadagno del programma condiviso (vale solo con un compilatore che compila un blocco una volta,
  idea I1); i giorni di lavoro; (aggiunto il 18/12 con A2) i core per FPGA della variante a frequenza doppia e il suo
  tetto di 368 MHz per il core (metà dei 737 MHz dei BRAM in NO_CHANGE del grado -2, RIPORTATO da AMD DS923 tab. 33;
  grado -2 della FPGA di F2 RIPORTATO dall'HDK di AWS; dettagli e fonti in `RISULTATI-A4-A2.md`).
- **NON verificato:** (che lr10 con il banco di prova a 64 KiB dia gli stessi cicli di quello a 128 KiB: fatto dopo,
  la corsa A4 del 18/12 lo conferma, `RISULTATI-A4-A2.md`); il VCPL quando le memorie stanno solo in alcuni core (serve il cambio del compilatore: la prova
  è scritta al §5, punto aperto A1); quanti BRAM usa davvero il nostro core (lo dice la sintesi della fase 3, O1; A2 del 18/12 ha sintetizzato solo il
  banco dei registri, `RISULTATI-A4-A2.md`); le
  memorie di lr10 nel nostro FNX-IR (abbiamo il suo Verilog, non il suo FIRRTL: §1).

## In breve

1. **O7: No, così com'è la memoria più grande di lr10 non sta in 64 KiB: è di 128 KiB (4 URAM).** È la memoria del
   banco di prova (`TestHarness/mem/srams/mem`, 16.384 voci da 64 bit), non del chip. Tutte le altre 5.604 memorie di
   lr10 stanno in 16 KiB o meno (al più 8.192 parole, mezza URAM): cache dati dei 97 core, banchi della L2. (MISURATO,
   `risultati/o7-lr10.txt`, rifatto in `o7-lr10-awk.txt`.) **Ma il programma di prova di Parendi ne usa al più 38,6
   KiB** (MISURATO dal suo dump: solo il core 0 va avanti, gli altri 96 girano fermi su un salto a se stessi; dati e pila
   finiscono a 39.488 byte dall'inizio). **Soluzione A (0 giorni):** banco di prova a 64 KiB, come nel nostro 64 core
   (`SIZE` 8.192 invece di 16.384); nel Verilog di Parendi cambia solo il banco di prova (nel nostro flusso è il
   parametro `WithExtMemSize` del chip, `FnxRocket.scala` r. 47, già a 64 KiB nel 64 core) e lr10 sta nelle 2 URAM
   di oggi. Confermata per il programma dalla corsa A4 del 18/12 (a 64 e 128 KiB stesso ciclo di "Test passed", 451.524, e
   stesse impronte, `RISULTATI-A4-A2.md`); resta A3 (il chip a 64 KiB del nostro flusso). **Soluzione B, se A non regge:** un core con 4 URAM per quella memoria; vuol dire una nuova versione dell'ISA
   (W oltre 32.768, `ISA.md` v1 r. 38-40, v2 r. 49-51; il posto per un `#base` a 16 bit c'è in `LLD` e `LST`), 0,5-1 g in più con O8
   (STIMATO). Piano C: memoria divisa fra due core nel compilatore (3-5 g, `CONTROLLO.md` N4).
2. **O8: le URAM di dati sono quasi tutte vuote; se le memorie stanno solo in alcuni core, i core per FPGA passano da
   266 a 420 (+58%) e da 320 a 504 (+57%)**, e lì si fermano sul tetto dei BRAM (STIMATO, 4 BRAM per core). Lo
   confermano i programmi veri (MISURATO il posto delle memorie):
   - 64 core su 8 FPGA: oggi 512 URAM di dati per FPGA; ne servono 60-72 lasciando le memorie dove le mette il
     compilatore di oggi, 9-10 mettendole insieme. Su 2.048 core solo 518 hanno una memoria.
   - Gemmini 16×16 (1 FPGA, 80 core): oggi 160 URAM; ne servono 69 dove sono oggi, 14 messe insieme.
   **Raccomandazione: Sì a O8, nella forma "1 core su N ha 2 URAM di dati, gli altri nessuna"**, con N da scegliere
   dopo A1 (VCPL) e A2 (BRAM per core): con 4 BRAM per core N = 4 (420 / 504 core per FPGA); con 2 BRAM per core
   N = 8 dà di più (640 / 768 contro 533 / 640). In tutti e due i chip serve il cambio del compilatore che mette le
   memorie **insieme** nei core con memoria: lasciandole dove sono oggi non bastano (con N = 4, 64 core: 68 core con
   memoria contro 64; Gemmini: 62 contro 20); messe insieme sì (N = 4: 128 URAM per FPGA contro 10 servite nel 64
   core, 40 contro 14 in Gemmini; STIMATO). Costo STIMATO 3-4 g fra ISA, compilatore, modelli e core (§5). Punto
   aperto da misurare prima di chiudere il core: quanto cresce il VCPL quando le letture delle memorie si concentrano
   in meno core (A1).
   **Attenzione (prova A2 del 18/12, `RISULTATI-A4-A2.md`):** le 4 BRAM per core ci sono con 1 scrittura nel banco dei
   registri (messaggi come `SET`, come Manticore) o con il banco diviso. Con le 2 scritture di `ISA.md` v1 §4 e un
   clock solo, nelle forme provate il banco usa 8 BRAM e i core scendono a 210 / 252, con O8 o senza (sotto i 266 /
   320 di oggi). Senza cambiare l'ISA resta la variante a frequenza doppia (2 BRAM, STIMATO: 533 / 640 con "1 su 4",
   640 / 768 con "1 su 8"), con il core al più a 368 MHz sulla FPGA di F2 (318 MHz se il BRAM legge e scrive nello
   stesso ciclo suo).
   **Deciso da Mirco il 19/12: banco diviso.** `ISA.md` v2: i registri 1.792-2.047 li scrive solo la rete, gli altri
   solo la pipeline (Rn = 256, proposto da Claude e confermato da Mirco il 19/12: `BANCO-DIVISO.md`); 4 BRAM e 420 / 504 core per FPGA.
3. **O5: con il programma condiviso le URAM di programma scendono molto (64 core: -47% a -84% con 2-8 copie per
   URAM), ma dopo O8 non danno core in più**, perché il limite diventa il BRAM, non le URAM. Senza O8, O5 da solo dà
   (con 4 BRAM per core) 316-370 core per FPGA invece di 266 (da +19% a +39%) sul 64 core e 288-309 su Gemmini (da +8% a +16%), meno di O8 da
   solo. Quota in copie uguali (MISURATA): 64 core **94,5%** delle operazioni (95,8% delle istruzioni), non il 99,3%
   STIMATO in `CAPACITA.md`; Gemmini 16×16 **23,9%** (38,5% delle istruzioni) nelle 256 PE della matrice, 34,8% con
   le 16 corsie dell'unità di scala. **Raccomandazione: No per ora** (una memoria di programma per core, come oggi):
   costa di più (indirizzo relativo di `SEND`/`XSEND`, istruzione distribuita a più core, compilatore che compila un
   blocco una volta) e con O8 a "1 su 4" o "1 su 8" e 4 BRAM per core non aggiunge core (con 3 BRAM aggiunge il 5% a
   "1 su 4", da 533 / 640 a 560 / 672, e niente a "1 su 8", già al tetto 560 / 672). Si riapre in due casi (STIMATO,
   §4): se la sintesi della fase 3 mostra 2 BRAM per core o meno (O5 porta i core per FPGA da 640 / 768 di O8 "1 su 8"
   a 785-840 / 942-1.008, da +23% a +31%); oppure se A1
   costringe al piano B "1 su 2" (O8 da solo 400 / 480; con O5 e 3 BRAM 523-560 / 628-672 nel 64 core e 452-505 /
   542-606 in Gemmini, da +13% a +40%; con 4 BRAM solo +5%, 420 / 504). Una variante più semplice, due programmi in una URAM (una porta per core, senza cambio dell'ISA),
   dimezza le URAM di programma del 64 core, ma solo finché ogni programma sta in 2.048 parole (§4).

O5 e O8 sono decisioni di Mirco (`CAPACITA.md` r. 279 e r. 281). **Decise da Mirco il 18/12 alle 12:59 UTC:
"O8 sì, O5 no per ora"**, e sì alle prove A4 e A2 (piano in `PIANO-A4-A2.md`, risultati in `RISULTATI-A4-A2.md`).

## 1. O7: la memoria più grande di lr10

**Fonte (RIPORTATO):** il Verilog di lr10 generato dagli autori di Parendi, in
`github.com/epfl-vlsc/parendi-paperspace-demo`, cartella `workloads/src/rocket/BigRocket10x10CoreMeshConfig`
(1.568 file, 70 MB). Il repository di Parendi non ha la configurazione di lr10; questa cartella sì, già generata,
con il programma di prova che usa il suo Makefile (`chipyard-common/bench/mt-mm/mt-mm_32.hex` e il suo `.dump`).

**Come (MISURATO, due modi):**
- `memorie_verilog.py`: legge tutti i moduli, segue la gerarchia da `TestHarness` con i parametri delle istanze e conta
  ogni memoria in ogni istanza; rimette insieme le memorie che il generatore di macro ha spezzato (`split_*` dentro
  `*_ext`), perché nel FIRRTL, la nostra entrata, sono una memoria sola. Parole come il nostro compilatore:
  profondità × ceil(larghezza / 16) (`legalizza.py` r. 452, `compila.py` r. 81-83).
- `memorie_verilog.sh` (secondo modo, grep e awk): parametri `SIZE`, `BITS`, `LANES` dell'istanza di `SimRAMLoadHex`,
  somma delle parti di ogni `*_ext`, il più grande array scritto nei moduli, istanze di `TilePRCIDomain`, e i totali
  con la gerarchia rifatta in awk (punto 5); al punto 6 legge il dump del programma di prova.

**Risultato (tutti e due i modi uguali):**

| Memoria di lr10 | Dimensione | Parole da 16 bit | URAM | Sta in 64 KiB? |
| --- | --- | --- | --- | --- |
| Banco di prova, `TestHarness/mem/srams/mem/storage` | 16.384 × 64 bit = 128 KiB | 65.536 | 4,00 | **No** |
| L2, `cc_banks_0..3` (una per banco) | 2.048 × 64 bit = 16 KiB | 8.192 | 0,5 | Sì |
| Cache dati di ogni core, `data_arrays_0` (97) | 512 × 256 bit = 16 KiB | 8.192 | 0,5 | Sì |
| Directory della L2, `cc_dir` | 128 × 832 bit | 6.656 | 0,41 | Sì |
| Tutte le altre (5.502) | | al più 4.096 | | Sì |

- 97 core (MISURATO, istanze di `TilePRCIDomain`), come la formula di Parendi.
- Riscontro con un nostro numero: la cache dati di ogni core di lr10 ha 131.072 bit, uguale alla nostra misurata sul 64
  core (`fase2/risultati/catene-mux.txt` r. 74, `rockettile_dcache_data_arrays_0`, 131.072).
- In tutto 5.605 memorie, 1,91 M parole (116,8 URAM se messe insieme; 1,85 M e 112,8 URAM senza la memoria del banco
  di prova; tutti e due i programmi). 4.423 di queste sono code piccole (meno di 64 parole) scritte come array nel
  Verilog di firtool-1.30; nel nostro FIRRTL potrebbero essere di meno (il 64 core ne ha 945 per 64 core): non lo
  sappiamo senza il FIRRTL di lr10 (A3).

**Quanta memoria del banco di prova usa la corsa di Parendi (MISURATO, lettura statica, `memorie_verilog.sh` punto
6; il revisore esterno del giro 1 l'ha trovato per primo):** nel dump `mt-mm_32.dump` r. 89-95 il codice di avvio
legge `mhartid`, fa `li a1,1` e `bgeu a0,a1` verso la stessa istruzione: solo il core 0 va avanti (il sorgente
`common/crt.S` r. 123-125 dice "for now, assume only 1 core"). `_end` è a 0x80005a40; la pila del core 0 è 16 KiB sopra
(`crt.S` r. 127-131), quindi la corsa tocca al più 0x80009a40, cioè 39.488 byte dall'inizio della memoria: meno di 64
KiB. Il file `.hex` caricato ha 8.192 righe da 64 bit (64 KiB, le ultime vuote dalla riga 2.369). Quindi un banco di
prova da 8.192 voci (64 KiB, la stessa misura del nostro 64 core) carica lo stesso programma e, se la corsa non tocca
altro (nel dump non ci sono `malloc` né `sbrk`), dà gli stessi cicli: è la soluzione A. La corsa A4 del 18/12 lo conferma per il programma (voce più alta 4.935,
cioè 39.488 byte; stesso ciclo e stesse impronte a 64 e 128 KiB, `RISULTATI-A4-A2.md`); resta A3 (il chip a 64 KiB del
nostro flusso). Nota per altri confronti con Parendi: nella sua corsa di lr10 96 core su 97 stanno fermi su un salto.

**Soluzioni, in ordine di costo:**
- **A (0 g):** banco di prova a 64 KiB (`SIZE(8192)` in `SimTLRAM.sv` r. 318 del Verilog di Parendi; quando
  genereremo il FIRRTL di lr10, la memoria esterna si fissa a 64 KiB come nel nostro 64 core, che ha
  `memory@80000000` fino a 0x80010000). Nel Verilog di Parendi il chip è lo stesso e cambia solo il banco di prova;
  nel nostro flusso la misura è il parametro `WithExtMemSize(0x10000)` del chip (`lab/rtl-fpga/fase1/rocket/
  FnxRocket.scala` r. 47, `FnxMultiProvaConfig` del 64 core), quindi quando genereremo il FNX-IR di lr10 a 64 KiB
  bisogna contare anche le sue operazioni e memorie (A3), oltre ai cicli della corsa A4. La memoria più grande diventa
  32.768 parole e sta nelle 2 URAM di oggi.
- **B, se A4 mostra che serve la memoria intera (STIMATO 0,5-1 g in più con O8):** un core con 4 URAM per quella sola
  memoria. Passare W ≤ 32.768 è una nuova versione dell'ISA (`ISA.md` v1 r. 38-40, v2 r. 49-51): `#base` a 16 bit (in `LLD` i bit
  36-15 sono liberi, in `LST` i bit 58-48, `isa.csv`; un campo in due pezzi è già previsto, `ISA.md` §7), W per core nel
  file del programma, e nel compilatore una memoria fino a 4 URAM in quel core. Con O8 il W per core c'è già.
- **C:** memoria divisa fra due core nel compilatore (3-5 g, `CONTROLLO.md` N4).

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

MISURATE le colonne fino ad "Al posto" (posto delle memorie dato dal compilatore); "Insieme" e "Una a testa" sono
STIMATE (come sarebbero con un compilatore diverso), calcolate sulle stesse memorie misurate. Il programma riempie il 26,9% delle sue URAM nel 64 core e il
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
| **Proposta con 4 BRAM per core: 1 core su 4 con 2 URAM** (memorie messe insieme) | **420 / 504** | 533 / 640 |
| 1 core su 8 con 2 URAM (memorie messe insieme) | 420 / 504 | **640 / 768** |

`CAPACITA.md` §6 aveva STIMATO 10-326 URAM di dati per FPGA e 420 / 504 core: "al posto" cade dentro (60-72),
"insieme" sul minimo o appena sotto (9-10: 4 FPGA su 8 ne usano 9), e i 420 / 504 sono confermati.

Le righe "1 core su N" escono da `conti_n4.py` e `conti_n4.awk`: "1 core su 2" dà 400 / 480 core per FPGA, "1 core su
4" e "1 core su 8" 420 / 504 (tetto BRAM) con 4 BRAM per core; con 3 BRAM 533 / 640 e 560 / 672; con 2 BRAM 533 / 640 e
640 / 768.

**La forma proposta, "1 core su N con 2 URAM di dati":** il core della fase 3 si sintetizza in due versioni (con e
senza memoria dati), e il compilatore mette le memorie solo nei core con memoria, **messe insieme**. Lasciarle nei core
dove le mette il compilatore di oggi non basta: con N = 4 nel 64 core servono 68 core con memoria in una FPGA contro 64
disponibili, in Gemmini 62 contro 20 (MISURATO il posto, `o8-o5-conti.txt`); con N = 2 basta solo nel 64 core (68
contro 128). Messe insieme bastano sempre: con N = 4 ci sono 128 URAM di dati per FPGA contro 10 servite (64 core) e
40 contro 14 (Gemmini); con N = 8, 64 contro 10 e 20 contro 14. N si sceglie dopo A1 e A2: con 4 BRAM per core N = 4 e
N = 8 danno lo stesso (420 / 504) e N = 4 lascia più margine al VCPL; con 3 BRAM N = 8 dà 560 / 672 contro 533 / 640;
con 2 BRAM N = 8 dà 640 / 768 contro 533 / 640. Se per O7 serve la soluzione B, il core da 4 URAM si aggiunge a parte.

## 4. O5: programma condiviso fra core uguali

**Quota in copie uguali (MISURATO, `quota_ripetuta.py` sulla mappa delle istanze; secondo modo con jq e awk:
`quota_ripetuta.sh` per le operazioni, `quota_w.sh` per le istruzioni, che rifà da solo il collegamento istruzione →
istanza sull'elenco "da dove nasce" del compilatore; stessi numeri in tutte le righe, `risultati/o5-quota.txt` e
`o5-quota-jq.txt`):**

| Chip | Blocco ripetuto | Copie | Operazioni FNX-IR nelle copie | Istruzioni FNX-W nelle copie |
| --- | --- | --- | --- | --- |
| Rocket a 64 core | core Rocket (`tile_prci_domain*`) | 64 × 21.723 | **94,52%** | **95,83%** (64 × 34.153, una ne ha 3 in meno) |
| Gemmini 16×16 + Rocket | PE della matrice (`mesh_i_j`) | 256 × 115 | **23,91%** | **38,51%** (256 × 332) |
| Gemmini 16×16 + Rocket | corsie dell'unità di scala | 16 × 841 | 10,93% | 9,09% (non tutte uguali: 1.274 e 1.252) |
| Gemmini 16×16 + Rocket | PE e corsie insieme | | 34,83% | 47,60% |

Le istruzioni FNX-W sono contate dopo `legalizza` e prima di catene, bilanciamento e LUT (lì `W.da_dove` dice da
quale operazione nasce ogni istruzione, `costo.py` r. 6). Il 99,3% di `CAPACITA.md` §6 era STIMATO con un modello
lineare: l'uncore del 64 core è 80.582 operazioni, non 9.735 (cresce con i core).

**Guadagno (STIMATO, formula di `CAPACITA.md` §6: programma per core = (1 − s) + s / G URAM):** G è il numero di core
che leggono la stessa URAM di programma; deve stare **nella stessa FPGA**, quindi nel 64 core su 8 FPGA G è al più 8
(8 copie per FPGA, se il compilatore mette le copie intere e allineate in una FPGA: con il compilatore di oggi le
copie per FPGA sono 7-9 e un tile sta su due FPGA, revisore esterno del giro 4; G = 8 è quindi una scelta che chiede
l'idea I1, non una misura). In Gemmini una PE pesa 332 istruzioni e un core ne tiene circa 8 (2.713 parole in media a k 80):
le 256 PE stanno in circa 32 core uguali, G = 32; con le corsie dell'unità di scala (16 copie, circa 2 per core) si usa
G = 8 per tutti e due (STIMATO): 80 × (0,524 + 0,476 / 8) = 46,7 URAM di programma, contro 43,8 con G 32 per le PE e
G 8 per le corsie (80 × (0,524 + 0,3851 / 32 + 0,0909 / 8)): circa 3 URAM in più, nella direzione prudente
(`conti_extra.sh`, due modi, `risultati/conti-extra.txt`).

| Chip | G | URAM di programma | Core per FPGA senza O8 | Con O8, 4 BRAM per core | Con O8, 2 BRAM per core |
| --- | --- | --- | --- | --- | --- |
| 64 core (s 94,5-95,8%) | 2 | 2.048 → 1.067-1.080 (-47%) | 316-317 / 379-380 | 420 / 504 (niente in più) | 778-783 / 934-940 |
| 64 core | 4 | → 576-596 (-71%) | 349-350 / 419-420 | 420 / 504 | 840 / 1.008 |
| 64 core | 8 | → 331-354 (-83%) | 368-370 / 441-444 | 420 / 504 | 840 / 1.008 |
| Gemmini, PE (s 23,9-38,5%) | 32 | 80 → 50-61 (da -23% a -37%) | 288-304 / 346-365 | 420 / 504 | 630-709 / 756-851 |
| Gemmini, PE e corsie (s 47,6%) | 8 | 80 → 47 (-42%) | 309 / 371 | 420 / 504 | 738 / 886 |

Le colonne "Con O8" usano la forma "1 core su 4 con 2 URAM". Con 2 BRAM per core la forma migliore di O8 da sola è
"1 su 8" (640 / 768): con O5 sopra, "1 su 8" arriva a 785-840 / 942-1.008 (Gemmini con G 32 e s 23,9% 785 / 942, tutti
gli altri casi al tetto 840 / 1.008), cioè da +23% a +31% su O8 da solo (`o8-o5-conti.txt`, `--bram 2`). Con 3 BRAM
per core O8 "1 su 8" è già al tetto (560 / 672) e O5 aggiunge 0; a "1 su 4" (533 / 640) O5 aggiunge il 5% (560 / 672). Con 2 BRAM anche A5 (due programmi in una URAM, sotto)
con O8 dà 800 / 960 ("1 su 4") e 840 / 1.008 ("1 su 8") nel 64 core, senza cambiare l'ISA.

**Variante più semplice (aperta, A5): due programmi in una URAM.** Una URAM ha due porte (A e B; RIPORTATO dal revisore
esterno del giro 1 da AMD UG573 e UG974): due core vicini possono tenere i loro programmi, diversi, in una URAM, ognuno
con la sua porta, se ognuno sta in 2.048 parole. Non serve cambiare l'ISA né compilare i blocchi una volta. Nel 64 core
a k 256 tutti i 2.048 programmi stanno in 2.048 parole (il più pieno 1.407, MISURATO): URAM di programma 2.048 → 1.024,
core per FPGA 320 / 384 senza O8 (+20%), 420 / 504 con O8 e 4 BRAM, con O8 e 2 BRAM 800 / 960 ("1 su 4") e 840 /
1.008 ("1 su 8") (STIMATO). In Gemmini a
k 80 nessun programma sta in 2.048 parole (il più piccolo è sopra): non vale. Vale solo a carico basso: al carico di
lr10 (1.608-2.296 operazioni per core, `CAPACITA.md` §1) i programmi sono più lunghi. Condizione: il core della fase 3
non usa la seconda porta per caricare il programma (lo dice la sintesi, O1).

**Perché la raccomandazione è No per ora:** con 4 BRAM per core (la stima di oggi) O8 da solo arriva già al tetto dei
BRAM, e O5 non aggiunge core; senza O8, O5 dà meno di O8 (da +19% a +39% contro +57-58%) e solo sui chip fatti di copie (sul
Rocket grande, un core solo, zero). In più costa di più: `SEND #core` e le caselle di `XSEND` con indirizzo relativo,
una URAM che manda la stessa istruzione a G core nello stesso ciclo (da progettare e misurare in sintesi), e un
compilatore che compila il blocco una volta e lo mette G volte con lo stesso schema (idea I1) (`CAPACITA.md` §6). Si
riapre in due casi. Primo: la sintesi della fase 3 (O1) mostra 2 BRAM per core o meno; allora O5 + O8 "1 su 8" danno
785-840 / 942-1.008 core per FPGA contro 640 / 768 di O8 "1 su 8" da solo (da +23% a +31%); nel 64 core la stessa cifra
si ha anche con A5, che costa meno. Con 3 BRAM e "1 su 4" O5 aggiunge il 5% (533 / 640 → 560 / 672): troppo poco
per il suo costo, e "1 su 8" ci arriva senza O5. Secondo: A1 mostra che il VCPL regge solo con il piano B "1 su 2" (O8 da solo 400 /
480 con ogni numero di BRAM da 2 a 4). Con 3 BRAM per core O5 dà 523-560 / 628-672 nel 64 core e 452-505 / 542-606 in
Gemmini (da +13% a +40%) e A5 533 / 640 nel 64 core (+33%); con 2 BRAM O5 dà 523-688 / 628-826 nel 64 core; con 4
BRAM O5 arriva al tetto 420 / 504 (+5%). Righe "con O8 1 su 2" di `o8-o5-conti.txt` e `o8-o5-conti-awk.txt`.

## 5. Costo delle due scelte e punti aperti

**Stima del lavoro (STIMATO, senior, voce per voce):**

| Lavoro | O8 (1 core su 4) | O5 | Motivo |
| --- | --- | --- | --- |
| ISA e file del programma: W per core (più `#base` a 16 bit solo con la soluzione B di O7) | 0,5 g | 1-1,5 g (`SEND` e `XSEND` relativi) | contratto, prove del modello |
| Compilatore: memorie solo nei core con memoria, messe insieme | 1-1,5 g | 3-5 g (I1: blocco compilato una volta, schema uguale) | `dividi.py` mette le memorie con un limite uguale per tutti |
| Modello di riferimento e modello C++ | 0,5 g | 1 g | W per core; istruzione distribuita |
| Core RTL della fase 3 | 0,5-1 g (due versioni dello stesso core) | 2-3 g (URAM condivisa, distribuzione dell'istruzione) | il core si scrive comunque in fase 3 |
| gstack e revisore | 0,5 g | 1 g | |
| **Totale** | **3-4 g** | **8-11,5 g** | |

**Punti aperti, con la prova che li chiude (non con un'altra revisione):**
- **A1 (O8):** mettere le memorie solo in 1 core su N concentra le loro letture e scritture in meno core: nel 64 core
  oggi le memorie stanno in 60-68 core per FPGA, con N = 4 in 64 e con N = 8 in 32; in Gemmini oggi in 62 core, con
  N = 4 in 20 e con N = 8 in 10. Il VCPL può salire. Prova: compilare 64 core e Gemmini con il vincolo, sia con N = 4
  sia con N = 8 (dopo il cambio del compilatore, 0 €, circa 1 h di macchina: 4 compilazioni, il 64 core circa 26 minuti
  l'una, Gemmini meno di 1) e confrontare il VCPL con 2.927 e 3.969. La stessa prova va rifatta su lr10 quando ci sarà
  il suo FNX-IR (A3): nel Verilog ha 5.605 memorie, e con "1 su 4" su 8 FPGA da 320 core (640 core con memoria) sono
  circa 8,8 memorie per core con memoria, contro 1,8 nel 64 core (945 su 518) (STIMATO, conto del revisore esterno
  del giro 2, rifatto in `conti_extra.sh`; nel nostro FNX-IR le code piccole possono essere meno). Piano B se il VCPL sale troppo: 1 core su 2 con
  memoria (400 / 480 core per FPGA, STIMATO, `o8-o5-conti.txt`) oppure le memorie piccole in BRAM nei core senza
  URAM.
- **A2 (O5 e O8):** BRAM per core del nostro core vero: lo dice la sintesi della fase 3 (O1, già nel piano). Si può
  avere prima sintetizzando solo il banco dei registri (2.048 registri da 17 bit, 4 letture e 1 scrittura per ciclo,
  perché `LUT` legge 4 registri, `isa.csv`): è la parte che decide i BRAM. Con 1 lettura per porta servono 4 copie del
  banco, quindi 2 BRAM per core è il caso meno probabile (STIMATO, revisore esterno del giro 2). La prova deve contare
  anche una seconda porta di scrittura, se serve per `SEND` che scrive nel registro di un altro core (revisore esterno
  del giro 4): va nella stessa direzione. 0 € con uno strumento
  di sintesi gratuito, ma è un lavoro nuovo, quindi chiede il sì di Mirco. **Fatta il 18/12 (`RISULTATI-A4-A2.md`,
  Yosys):** 4 BRAM con 1 scrittura; con le 2 scritture di `ISA.md` v1 §4 e un clock solo, nelle forme provate, 8 BRAM (210 /
  252 core per FPGA); con il banco diviso o con i messaggi come `SET` (Manticore) 4 BRAM.
  Mirco ha scelto il banco diviso il 19/12: `ISA.md` v2, con 256 registri per la rete (`BANCO-DIVISO.md`).
- **A3 (O7):** memorie e operazioni di lr10 nel nostro FNX-IR: lo dice il FIRRTL di lr10 quando lo si genera
  (Chipyard con `BigRocket10x10CoreMeshConfig` e `WithExtMemSize(0x10000)`, come il nostro 64 core). Si contano le
  code piccole, la memoria più grande (attesa 32.768 parole con 64 KiB) e le operazioni, da confrontare con il FNX-IR
  a 128 KiB: nel nostro flusso la misura della memoria è un parametro del chip, non solo del banco di prova.
- **A4 (O7):** che lr10 con il banco di prova a 64 KiB dia gli stessi cicli: corsa di Verilator sul Verilog di Parendi
  con `SIZE(8192)` contro `SIZE(16384)` (`SimTLRAM.sv` r. 318), stesse uscite e stesso numero di cicli fino alla fine
  del programma. Prova il programma di prova, non il chip: se anche il chip di Parendi ha la memoria esterna a 128 KiB,
  il chip a 64 KiB del nostro flusso si controlla con A3. 0 €, su questa macchina; è un lavoro nuovo (compilare lr10 con Verilator), quindi chiede il sì di
  Mirco. Piano B se differisce: soluzione B. **Fatta il 18/12 (`RISULTATI-A4-A2.md`):** stessa corsa, soluzione A
  confermata per il programma.
- **A5 (O5):** due programmi per URAM: se il core della fase 3 lascia libera la seconda porta della URAM (sintesi, O1).

## 6. Durata e revisione

**Stima (CONTROLLO.md N4):** 1-1,5 g (O7 0,5 g, O8 0,25-0,5 g, O5 0,25-0,5 g). **Durata vera (MISURATA dagli orari):**
inizio 09:26 UTC, strumenti 09:30-09:42, programmi rifatti 09:42-10:13, conti e prima versione del documento fino alle
10:19 (commit `ca32cfd`): circa 0,9 h prima della revisione; giro 1 di revisione 10:20-10:31, correzioni fino alle
10:42 (commit `d0ca4d2`); giro 2 10:42-10:52, correzioni del giro 2 fino alle 10:59 (commit `0c91836`); giro 3
10:59-11:08 (ora dei due rapporti), correzioni del giro 3 dalle 11:08 (orari dei giri dopo nella colonna "Orari" della
tabella qui sotto). **Molto prima della stima, quindi per la regola del progetto il lavoro si rivede da
capo:** il revisore esterno rifà i numeri dai file di partenza (vedi sotto). Motivi del tempo corto: il Verilog di lr10
era già pubblicato dagli autori (la stima contava di ricostruirlo dalla configurazione), e gli script di installazione
e di compilazione del repo hanno funzionato al primo colpo.

**Revisione** (rapporti in `gstack/`): gstack 1.113.0.0 (clonato da github.com/garrytan/gstack in
`~/.claude/skills/gstack`, non modificato), skill `review` in modalità "full review" con `--all-specialists` sui file
prodotti, eseguita da un'altra istanza di Claude (specialisti in linea: quell'istanza non può lanciare sotto-agenti;
Codex non installato). Revisore esterno: a ogni giro un'istanza di Claude nuova con solo i file e la domanda.

| Giro | Orari (UTC) | gstack `review` | Revisore esterno | Correzioni |
| --- | --- | --- | --- | --- |
| 1 | revisione 10:20-10:31, correzioni fino alle 10:42 | PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO (confronto O5 + O8 con BRAM diversi; durata scritta prima della fine; quote in istruzioni e somme senza secondo modo), 6 BASSO (memoria BHT da 1 bit persa: 5.605 memorie, non 5.508; G 16 di Gemmini; "uguale a" un file con 1.517.711 operazioni; "Tutto MISURATO" anche per colonne ipotetiche; uso di `conti_n4.py` sbagliato; totali di lr10 senza programma) | **NON PULITO**: 1 ALTO (O7: la soluzione a costo zero, banco di prova a 64 KiB, scartata senza prova; il dump di Parendi la dimostra), 1 MEDIO (stesso del gstack), 1 BASSO (G 16); 3 aperti (due programmi per URAM; VCPL con il vincolo; corsa di conferma per O7) | tutte fatte: O7 riscritta con la memoria usata (verificata con un programma nostro, punto 6), secondi modi per tutte le quote, regex della BHT, G 32 e 8, colonne etichettate, tabella O5 con la forma proposta, variante A5 e aperto A4 |
| 2 | revisione 10:42-10:52, correzioni fino alle 10:59 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (controllo "al posto basta" che confrontava URAM invece di core con memoria; orario futuro scritto come MISURATO), 2 BASSO (5.497 invece di 5.502; `esegui.sh` e l'intestazione di `o5-quota-jq.txt` senza i comandi) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (con 2 BRAM O5 confrontato con O8 "1 su 4" invece di "1 su 8"), 3 BASSO (5.502; A5 con O8 a 2 BRAM; G 8 di Gemmini: circa 3 URAM, non meno di 1); 3 aperti (A1 su lr10; banco dei registri sintetizzato prima; `WithExtMemSize` è del chip nel nostro flusso) | tutte fatte: controllo "al posto" sui core con memoria in tutti e due i programmi (64 core 68 contro 64, Gemmini 62 contro 20: non basta), forma "1 su N" con N dopo A1 e A2, casi O5 e A5 con "1 su 8", conti con 3 BRAM, orari misurati, comandi esatti in `esegui.sh` (rifatti e confrontati: stessi numeri), aperti P1-P3 in A1, A2, A4 |
| 3 | revisione 10:59-11:08, correzioni fino alle 11:09 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (`WithExtMemSize` non portato in A3 e A4; A1 provava solo N = 4), 3 BASSO (riga 42 invece di 47 di `FnxRocket.scala`; orari promessi nella tabella e non scritti; il passo 1 di `esegui.sh` dà una riga diversa, il percorso del dump) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (riga 42 invece di 47; A4 descritta in due modi; "cade dentro" con 9 URAM sotto il 10; 43,8 e 8,8 fatti a mano); 3 aperti (copie uguali solo con I1; G con copie intere nei core; memoria esterna del chip di Parendi) | tutte fatte: A3 conta operazioni e memorie di lr10 a 64 KiB, A4 prova il programma e non il chip; A1 con N = 4 e N = 8; riga 47; colonna degli orari; nota sul percorso in `esegui.sh`; 9-10 "sul minimo o appena sotto"; `conti_extra.sh` (due modi) per 43,8 e 8,8; P3 del giro 2 portato anche in A3 |
| 4 | revisione 11:09-11:16, correzioni fino alle 11:18 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO ("In breve" e §1 dicevano ancora che A si conferma solo con A4), 2 BASSO (riga del giro 2 riscritta con A3, che al giro 2 non c'era; `conti_extra.sh` con le quote scritte a mano) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (O5 si riapre anche con il piano B "1 su 2": +13% a +40% con 3 BRAM), 1 BASSO ("parole" sia da 16 bit sia istruzioni da 64 bit); 3 aperti (G del 64 core, 7-9 copie per FPGA con il compilatore di oggi; seconda porta di scrittura per `SEND` nel banco dei registri; memoria esterna del chip di Parendi) | tutte fatte: A3 e A4 in "In breve" e §1; riga del giro 2 rimessa com'era; `conti_extra.sh` legge le quote da `o5-quota.txt`; caso "1 su 2" aggiunto a O5 e A5 in `conti_n4.py` e `conti_n4.awk` (stessi numeri) e nel testo; definizione di "parole" del programma; aperti su G e sulla porta di `SEND` scritti in §4 e A2 |
| 5 | revisione 11:18-11:23, correzioni fino alle 11:24 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (con 3 BRAM e "1 su 4" O5 aggiunge il 5%, il testo diceva "nemmeno") | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (stesso del gstack; "+23% / +31%" letto come prudente / tetto invece che come intervallo); 2 aperti (posto uguale delle memorie in ogni copia con O5 e O8 insieme, solo con I1; tile su due FPGA confermato solo dal posto delle memorie) | fatte: caso 3 BRAM "1 su 4" (+5%) in "In breve" e §4; intervalli scritti "da +x% a +y%" |
| 6 | rilettura delle correzioni del giro 5, 11:24-11:27 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (resta "(-23% / -37%)" nella tabella di §4; la riga del giro 5 rimandava a una riga del giro 6 che non c'era ancora) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (stesso "(-23% / -37%)") | fatte: "(da -23% a -37%)"; riga del giro 5 senza rimando; questa riga. Rilette al giro 7 |
| 7 | rilettura delle correzioni del giro 6, 11:27-11:30 | PULITO: 0 rilievi | PULITO: 0 rilievi | nessuna (questa riga è solo il registro del giro) |

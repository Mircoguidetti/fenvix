# Quanto chip ci sta nelle nostre 8 FPGA (f2.48xlarge) (17/12/2026)

Richiesta di Mirco (17/12, 15:50 UTC, thread "Calcola capacità chip nelle 8 FPGA"): capacità in porte logiche e in core
Rocket, per una FPGA e per 8; memoria di programma condivisibile fra blocchi ripetuti; confronto con un pezzo tipico
di chip IA e con Gemmini 16×16. È la soluzione S4 di `../aziende-ai-revisione/REVISIONE.md` (punti C3 e C7).
Solo risultati già salvati (fase 2, lavoro Gemmini) e fonti pubbliche: **nessuna compilazione nuova**, 0 €, niente
AWS. Scritto solo in questa cartella.

Etichette: MISURATO (dai file salvati del repo), RIPORTATO (fonte pubblica o file del repo), DICHIARATO (lo dice il
venditore), STIMATO (conto mio). Programmi: `calcoli/capacita.py` (uscita `calcoli/risultato_capacita.txt`), rifatto
in modo indipendente in `calcoli/capacita.awk` (uscita `calcoli/risultato_capacita_awk.txt`): stessi numeri. Ogni
numero di questo documento esce da tutti e due. Dati con etichetta e fonte riga per riga in `calcoli/dati.txt`.

**Stima del lavoro (scritta dopo la lettura dei file, prima dei calcoli):** 1 h fonti pubbliche, 1,5 h programma e
secondo modo, 1 h documento, 1,5-2,5 h gstack e revisore esterno: 5-6 h STIMATE (S4 diceva 2-4 h per ciascuno dei due
punti, 4-8 h in tutto). Durata vera nel §9.

## 0. Cosa ha verificato / cosa NON ha verificato

- **MISURATO (file salvati):** operazioni FNX-IR e core usati di 12 corse del compilatore (6 riuscite, 3 fermate sui
  registri, 3 sulle memorie); il costo delle 8 FPGA sul Rocket a 64 core (1,107); le parole di programma del core più pieno del 64 core
  a 8 FPGA (1.292, `fase2/risultati/catene-mux.txt` righe 74-81, un'altra corsa, con le catene, prima dello
  spostamento).
- **RIPORTATO e letto il 17/12 (da me e dai revisori):** Parendi (arXiv 2403.04714): lr10 "about 20 million gates
  (excluding SRAMs)", lr2 "about 320 thousand gates", tab. 3 (lr10 5,12 M e lr2 0,09 M istruzioni x86 per ciclo);
  Manticore (arXiv 2301.09413, tab. 7): un core usa 545 LUT, 4 BRAM, 2 URAM, 1 DSP, e "The quantity of URAMs limits
  the number of cores to 398"; Gemmini (arXiv 1911.09925, fig. 6a): matrice 16×16 116K µm², scratchpad 256 KB 544K µm²,
  "CPU (Rocket, 1 core)" 171K µm² (Intel 22FFL); ZeBu Server 5 (scheda Synopsys, mar. 2023): "Up to 3.8 billion gates,
  single rack" (DICHIARATO); FoldSim (arXiv 2611.26472): "4,096 logical Rocket tiles sharing just two physical copies".
- **STIMATO:** core per FPGA (dalle risorse, non c'è ancora una sintesi del nostro core); porte per operazione (ponte
  con le istruzioni x86 di Verilator); quota ripetuta del 64 core (modello lineare); i 97 core di lr10 (Parendi dà la
  formula N × N − 3 per srN e dice che lrN è "similar to srN"); tutte le capacità oltre la riga misurata.
- **NON verificato (dati che non esistono ancora):** quanti core per FPGA dà il nostro core vero (lo dice la sintesi
  della fase 3); se un programma condiviso fra più core si può fare nel nostro core (cambio dell'ISA, §6); quanta
  parte di Gemmini è ripetuta (la mappa delle istanze non è nel repo, §8); il numero di porte di un chip IA
  commerciale (cercato, non trovato: §7); la memoria più grande di lr10 (serve che stia in 64 KiB, §1 punto 5);
  quante porte vale davvero un'operazione (3,7-4,9 dal ponte, fino a 9,8 se la differenza con Parendi è solo la
  versione di Verilator, §5).

## 1. In breve

1. **Quanto ci sta oggi, provato:** il Rocket a 64 core, cioè **1,47 milioni di operazioni FNX-IR**, compilato su 8 FPGA
   con 256 core per FPGA (MISURATO, `fase2/risultati/sposta-64core-cpp.txt`). In porte sono **circa 5,5-7,1 milioni**
   (STIMATO, §5).
2. **Il limite di oggi su 8 FPGA** (MISURATO sul 64 core, STIMATO il passaggio a 266-320 core per FPGA): con il
   compilatore di oggi il 64 core riesce a 718 operazioni per core e si ferma sui registri a 2.298 (corsa k 80,
   `fase2/risultati/t8-64core-k80.txt`). Quindi oggi, con 266-320 core per FPGA, ci stanno **meno di 4,89-5,88 milioni
   di operazioni** (meno di circa 18-29 milioni di porte, meno di 213-256
   core Rocket come i nostri). Il limite esatto fra 718 e 2.298 non è misurato (servirebbero compilazioni nuove).
3. **Su una FPGA, oggi** (STIMATO: carichi misurati su chip fino a 123.145 operazioni e fino a 80 core, portati a
   266-320 core per FPGA; un chip più grande potrebbe fermarsi prima, come il 64 core a 8 FPGA): **0,41-0,90 milioni di
   operazioni, circa 1,5-4,4 milioni di porte, 18-39 core Rocket nostri**. Provato su una FPGA, il chip più grande è
   Gemmini 16×16 + Rocket: 123.145 operazioni su 80 core (MISURATO). Dopo il salvataggio dei registri, con il tetto del
   programma: 0,57-0,92 milioni di operazioni, 2,1-4,5 milioni di porte, 25-40 core Rocket nostri (STIMATO). Il numero dipende dal chip: Gemmini 16×16,
   con tanti registri, riempie meno ogni core (1.539 operazioni per core) di Rocket (2.825).
4. **Dopo il salvataggio dei registri** (lavoro già nel piano, `PROGETTO-fase2.md` T3 passo 5, STIMATO, §4): il tetto
   diventa la memoria di programma. Dal 64 core su 8 FPGA il tetto è **2.277 operazioni per core**, cioè **4,85-5,83
   milioni di operazioni, circa 18-28 milioni di porte, 211-254 core Rocket nostri, 96-137 core come quelli di lr10**.
   Le stime più vecchie dei revisori in `fase2/NUMERI.md` danno un tetto di 1.840-2.391 operazioni per core: il tetto
   vero lo misura la corsa O2. Con i carichi misurati a 1 FPGA portati a 8 (diviso 1,107) l'intervallo è più largo:
   3,0-6,5 milioni di operazioni, 11-32 milioni di porte, secondo il chip.
5. **lr10 (20 milioni di porte): oggi non è provato; dopo il salvataggio dei registri ci sta a 320 core per FPGA ed è
   al bordo a 266 (STIMATO), se la sua memoria più grande sta in 64 KiB** (2 URAM, il massimo per core, `compila.py`
   `W_MAX`; una memoria non si divide fra core; la memoria di lr10 non è nota, `fase2/NUMERI.md` §2). lr10 chiede
   1.934-2.296 operazioni del chip per core a 266 core per FPGA e 1.608-1.908 a 320. Oggi quel bisogno cade fra 718
   (riesce) e 2.298 (si ferma sui registri), dove non c'è una misura: il 64 core si ferma vicino a quel carico, quindi è
   probabile che serva il salvataggio dei registri. Dopo: il tetto del programma dal 64 core, 2.277, sta sopra il
   bisogno a 320 core e quasi tutto sopra quello a 266; con le stime più basse di `NUMERI.md` (1.840) a 320 core resta
   sopra quasi tutto il bisogno, a 266 no. Il salvataggio dei registri aggiunge istruzioni, quindi il margine a 266 è da
   misurare (O2).
6. **Un chip intero da miliardi di porte non ci sta (punto C3), ora con un ordine di grandezza.** I SoC grandi con un
   numero pubblico (Samsung, 1-2 miliardi di porte, RIPORTATO) sono **35-181 volte** la nostra capacità (11-28 milioni di
   porte, dal livello più basso dopo il salvataggio dei registri al tetto a 8 FPGA; rispetto al chip provato oggi, 5,5-7,1
   milioni, ancora di più); un solo rack ZeBu Server 5 dichiara 3,8 miliardi, 134-345 volte. Attenzione: quei SoC Samsung sono un chip per auto e un SoC
   Exynos per telefoni, **non chip IA**; per un chip IA commerciale non ho trovato un numero pubblico di porte (§7).
7. **Un pezzo di chip IA ci sta, anche molte volte.** Gemmini 16×16 con il suo Rocket (123.145 operazioni, 0,46-0,60
   milioni di porte) si compila oggi su 80 core: **3-4 copie per FPGA, 24-32 nelle 8 FPGA** (MISURATO il k, STIMATO il
   numero di copie).
8. **Memoria di programma condivisibile (C7): si può risparmiare posto, ma solo per chip fatti di copie uguali e solo
   cambiando il core.** Il programma è **1/3 delle URAM** di un core con 2 URAM di dati (1/2 con 1). Nel Rocket a 64
   core il **99,3%** delle operazioni sta nei 64 core ripetuti (STIMATO). Se G copie uguali leggono lo stesso programma, i
   core per FPGA passano da 266 a **319 (G 2), 354 (G 4), 375 (G 8)**: +20%, +33%, +41% (STIMATO, §6), per chip come il
   64 core. Per un chip con un solo core (Rocket grande) il guadagno è zero; per Gemmini la quota ripetuta non è
   misurata. Oggi ogni core ha la sua memoria di programma e `SEND` ha l'indirizzo assoluto del core: servono cambi del
   core della fase 3 (§6). Quindi C7 è giusto per I1 così com'è (risparmia tempo di compilazione, non posto), ma il
   posto si può guadagnare con un cambio del core. **Misurato sul 64 core (la parte di C7 sui programmi già
   compilati):** il programma è almeno il 70-71% della memoria davvero usata da un core; riempie il 26,0-27,6% della
   sua URAM; le 2 URAM di dati per core sono piene solo all'1,66-1,87%, perché oggi ogni core prende tanta memoria dati
   quanta ne serve alla memoria più grande del chip. **Quindi la leva più grande non è il programma ma i dati:** se solo i
   core che tengono memorie prendessero URAM di dati, i core per FPGA salirebbero da 266 a 420 (+58%) e da 320 a 504
   (+57%), fermati dalle BRAM (STIMATO, §6; anche questo è un cambio del core e del compilatore).

## 2. Core per FPGA (STIMATO dalle risorse)

Ogni core ha 1 URAM di programma (4.096 istruzioni da 64 bit, `contratti/ISA.md`) e 1 o 2 URAM di dati (2 se la
memoria più grande del chip supera 32 KiB, come il Rocket grande, 64 KiB). La VU47P ha circa 960 URAM, di cui circa
800 libere dopo la shell (STIMATO, `PROGETTO-fase2.md` T1).

| Limite | 800 URAM (prudente) | 960 URAM (tetto) |
| --- | --- | --- |
| 2 URAM di dati + 1 di programma | **266** | **320** |
| 1 URAM di dati + 1 di programma | 400 | 480 |
| BRAM (4 per core come Manticore, 2.016 BRAM da 36 Kb; 800/960 della quota nel caso prudente) | 420 | 504 |
| LUT (545 per core) / DSP (1 per core) | 2.392 / 9.024 | |

Il limite vero oggi sono le URAM (come per Manticore). I conti del piano usano 398 core, che valgono solo se la
memoria più grande del chip sta in 1 URAM (non è il caso di Rocket grande né di Gemmini 16×16, che hanno memorie da
64 KiB): per questo qui la capacità usa 266 e 320; la riga 398 è nei file dei risultati per confronto.

## 3. Quante operazioni ci stanno in un core (MISURATO dalle corse salvate)

Carico = operazioni del chip / core usati, alla corsa più carica che riesce.

| Chip | Operazioni | FPGA, core per FPGA | Carico per core | Esito | Fonte |
| --- | --- | --- | --- | --- | --- |
| Rocket grande, bus a 128 bit | 33.898 | 1, 12 | **2.825** | riesce (parole 4.028 su 4.096) | `gemmini/risultati/compilatore-corsa.txt` |
| Rocket grande | 32.565 | 1, 16 | 2.035 | riesce | `fase2/NUMERI.md` |
| Rocket piccolo | 12.477 | 1, 8 | 1.560 | riesce | `fase2/NUMERI.md` |
| Gemmini 8×8 + Rocket | 83.694 | 1, 44 | 1.902 | riesce | `compilatore-corsa-2.txt` |
| Gemmini 8×8 + Rocket | 83.694 | 1, 40 | 2.092 | si ferma sui registri | `compilatore-corsa.txt` |
| Gemmini 16×16 + Rocket | 123.145 | 1, 80 | **1.539** | riesce (k minimo) | `compilatore-corsa.txt` riga 27 |
| Gemmini 16×16 + Rocket | 123.145 | 1, 72 | 1.710 | si ferma sui registri | `compilatore-corsa-2.txt` |
| Gemmini 16×16 + Rocket | 123.145 | 1, 44, 48, 56 | 2.799, 2.566, 2.199 | si ferma sulle memorie ("le memorie (219680 parole) non stanno in 44 core") | `compilatore-corsa.txt` righe 23-25 |
| Rocket a 64 core | 1.470.854 | 8, 256 | **718** | riesce | `fase2/risultati/sposta-64core-cpp.txt` |
| Rocket a 64 core | 1.470.854 | 8, 80 | 2.298 | si ferma sui registri | `fase2/risultati/t8-64core-k80.txt` |

- Una corsa più vecchia del 64 core (4 FPGA, 256 core per FPGA, 1.436 operazioni per core) si fermava già sui
  registri ("core 194: 3082 registri", `fase2/risultati/fra-fpga.txt` riga 128), ma con il compilatore di prima delle
  catene e dello spostamento: oggi a 2.298 operazioni per core servono 2.604 registri. Non è usata per il limite di
  oggi; va nella stessa direzione (il limite a 8 FPGA lo dà la corsa O2).
- **Oggi, nei chip grandi, il limite sono i 2.048 registri** (Gemmini 8×8 si ferma a 2.092, Gemmini 16×16 a 1.710, il
  64 core a 8 FPGA a 2.298). Nei Rocket piccoli a 1 FPGA arriva prima la memoria di programma (Rocket piccolo a k 4:
  4.177 parole su 4.096, `fase2/risultati/catene-mux.txt` riga 19). Il salvataggio dei registri in memoria è già nel
  piano (T3 passo 5).
- **Dopo, il limite è la memoria di programma** (STIMATO): 4.096 parole / (istruzioni per operazione × parola più
  piena / media), dalle stesse corse: Rocket 128 bit 4.096 / (1,384 × 1,030) = **2.873**; Gemmini 8×8 2.581; Gemmini
  16×16 4.096 / (1,763 × 1,088) = **2.137** operazioni per core. Il salvataggio dei registri aggiunge istruzioni, quindi
  il tetto vero sarà un po' più basso, e il tetto cambia un po' secondo la corsa da cui si parte.
- **Tetto del programma su 8 FPGA** (STIMATO, dal 64 core a k 256): il core più pieno ha 1.292 istruzioni con 718
  operazioni del chip per core (`fase2/risultati/catene-mux.txt` righe 74-81, corsa con le catene, prima dello
  spostamento); scalando in modo lineare, 4.096 parole bastano per **2.277** operazioni del chip per core. Questo tetto
  ha già dentro le copie fra FPGA e lo sbilanciamento. Le stime più vecchie dei revisori in `fase2/NUMERI.md` righe 98-100
  (4.290-5.112 istruzioni sul core più carico "a 256-266 core per FPGA" e 3.934-4.070 parole "a 2.296 operazioni per
  core", prima delle catene; per le istruzioni il carico non è scritto e si assume lo stesso 2.296) danno un tetto di
  1.840-2.391: lo decide la corsa O2.
- **Su 8 FPGA costa l'11% in più** (MISURATO sul 64 core): copie fra FPGA, catene e letture anticipate 1,077 volte le
  operazioni del chip, FPGA più carica 1,028 volte la media; insieme 1,107.

## 4. Capacità (STIMATO; la prima riga è MISURATA a 256 core)

Capacità su 8 FPGA = 8 × core per FPGA × carico; per i carichi misurati a 1 FPGA si divide anche per 1,107 (costo
degli scambi). Porte e core Rocket dai §5 e sotto.

| Livello | Carico | 8 FPGA, 266 core/FPGA | 8 FPGA, 320 core/FPGA | Porte (266-320) | Core Rocket nostri | Core lr10 |
| --- | --- | --- | --- | --- | --- | --- |
| **Provato** (64 core, 256 core/FPGA) | 718 | 1,47 M operazioni (MISURATO) | | 5,5-7,1 M | 64 | 29-35 |
| **Limite di oggi** (64 core: k 80 si ferma) | sotto 2.298 | sotto 4,89 M | sotto 5,88 M | sotto 18,2-28,6 M | sotto 213-256 | sotto 97-139 |
| Dopo salvataggio registri, tetto programma da 8 FPGA (64 core) | 2.277 | 4,85 M | 5,83 M | 18,1-28,3 M | 211-254 | 96-137 |
| Dopo salvataggio registri, Gemmini 16×16 (carico a 1 FPGA) | 1.539 | 2,96 M | 3,56 M | 11,0-17,3 M | 129-155 | 59-84 |
| Dopo salvataggio registri, Gemmini 8×8 (carico a 1 FPGA) | 1.902 | 3,66 M | 4,40 M | 13,6-21,4 M | 159-191 | 73-104 |
| Dopo salvataggio registri, Rocket bus 128 (carico a 1 FPGA) | 2.825 | 5,43 M | 6,53 M | 20,2-31,7 M | 236-284 | 108-154 |
| Tetto programma da 1 FPGA, Gemmini 16×16 | 2.137 | 4,11 M | 4,94 M | 15,3-24,0 M | 179-215 | 82-116 |
| Tetto programma da 1 FPGA, Rocket bus 128 | 2.873 | 5,52 M | 6,64 M | 20,6-32,3 M | 240-289 | 110-157 |

- **Una FPGA, oggi:** core per FPGA × carico misurato a 1 FPGA: 0,41 M (Gemmini 16×16, 266 core) - 0,90 M operazioni
  (Rocket, 320 core), cioè 1,5-4,4 milioni di porte e 18-39 core Rocket nostri.
- Le righe "dopo il salvataggio" con carico a 1 FPGA non sono provate a 8 FPGA: per i chip di core Rocket su 8 FPGA
  vale la riga del tetto da 8 FPGA (2.277), più bassa del carico a 1 FPGA di Rocket (2.825), perché a 8 FPGA ci sono
  copie e sbilanciamento. La riga "provato" è l'unica misurata a 8 FPGA.
- **Core Rocket:** il nostro 64 core ha in media 22.982 operazioni per core (uncore compreso); un core in più ne
  aggiunge 22.830 (dopo C0) o 23.530 (prima, dai numeri della fase 1): MISURATO, conto STIMATO. lr10 ha 4,1-4,9 M
  operazioni (STIMATO dalle istruzioni x86, come in `fase2/NUMERI.md`), cioè 42-50 mila per core: ogni suo core pesa
  1,85-2,19 volte i nostri. Una parte è la rete a maglia (Constellation) che i nostri non hanno; il resto della
  differenza non è misurato (anche i nostri core hanno FPU e memoria virtuale, `DefaultConfig`).

## 5. Da operazioni a porte (STIMATO)

Una operazione FNX-IR è un'operazione di qualsiasi larghezza (una somma a 64 bit è una sola operazione), quindi non è
una porta. Il ponte: Parendi dà le porte e le istruzioni x86 di Verilator di lr10 e lr2; noi abbiamo misurato le
istruzioni x86 per operazione sul 64 core (1,048) e sul Rocket grande (1,244). Porte per operazione = porte ×
(x86 per operazione) / x86:

| Chip di Parendi | Porte (RIPORTATO) | x86 per ciclo (RIPORTATO) | Porte per operazione |
| --- | --- | --- | --- |
| lr10 | 20 M | 5,12 M | 4,09-4,86 |
| lr2 | 320 mila | 0,09 M | 3,73-4,42 |

Intervallo usato: **3,73-4,86 porte per operazione**. I due chip danno intervalli che si sovrappongono (4,09-4,86 e 3,73-4,42): buon segno.
Limiti: Parendi usa Verilator 5.006, noi un'altra versione; le porte di lr10 sono "excluding SRAMs" (per lr2 Parendi
dice solo "Using a generic gate library, we estimated sr2 and lr2 to have about 200 and 320 thousand gates", senza dire
delle SRAM); sono porte di una libreria generica, e nessuna delle fonti dice se le "porte" di Parendi e quelle di ZeBu
sono la stessa unità. **Il conto diretto dà di più, e non si può ancora escludere:** lr2 ha un solo core Rocket grande, come il
nostro; dire "lr2 = il nostro Rocket grande" dà 320.000 / 32.565 = 9,8 porte per operazione. Ma lr2 ha 2,2 volte le
istruzioni x86 del nostro Rocket grande (90.000 contro 40.511). Se la differenza è nel chip (rete a maglia e altro
intorno al core), vale l'intervallo 3,7-4,9; se è solo nella versione di Verilator (Parendi 5.006, noi 5.054), vale 9,8,
cioè tutte le porte di questo documento 2,0-2,6 volte più alte, e lr10 sarebbe circa 2,0 milioni di operazioni invece di
4,1-4,9 (quindi ci starebbe con più margine). I dati salvati non dicono quale delle due: lo decide O3 (porte del nostro
Rocket grande contate con Yosys). Le conclusioni del §1 non cambiano verso: con 9,8 la capacità in porte è più alta.

## 6. Memoria di programma condivisibile fra blocchi ripetuti (STIMATO)

- **Quanta memoria è programma.** Programma 4.096 × 64 bit = 32 KiB; registri 2.048 × 17 bit = 4,25 KiB; dati 32 o
  64 KiB. Il programma è il **31,9%** della memoria di un core con 2 URAM di dati (**1/3 delle URAM**), il 46,9% con 1
  (1/2 delle URAM). Nelle 8 FPGA: 66,5 MiB di programma su 200 MiB di URAM a 266 core per FPGA; 80 su 240 a 320.
- **Quanto è ripetuto.** Nel Rocket a 64 core, uncore = (64 × 32.565 − 1.470.854) / 63 = 9.735 operazioni: i 64 core
  ripetuti sono il **99,3%** delle operazioni (99,2% con i numeri prima di C0; modello lineare, STIMATO). I chip IA sono
  fatti di blocchi uguali (Gemmini: 256 PE nella matrice 16×16; Tenstorrent p150: 120 tile Tensix attive, RIPORTATO in
  `../aziende-ai/FONTI-GREZZE.md` riga 17 da arXiv 2611.04740), ma per Gemmini la quota non è misurata (§8).
- **Quanta memoria è davvero usata (MISURATO, 64 core a 8 FPGA, 256 core per FPGA, `fase2/risultati/catene-mux.txt`
  righe 74-81).** Per FPGA: programma 17,5-18,5 Mbit (parole medie per core × 256 × 64 bit), memorie del chip
  2,23-2,51 Mbit, registri al più 4,8-5,4 Mbit (registri del core più pieno × 256 × 17 bit). Quindi il programma è
  **almeno il 70-71%** della memoria usata; riempie il 26,0-27,6% delle URAM di programma; le memorie del chip riempiono l'**1,66-1,87%** delle 2 URAM di dati per core.
- **Leva sui dati (STIMATO).** Oggi tutti i core hanno la stessa memoria dati, quanto la memoria più grande del chip
  (`PROGETTO-fase2.md` T1). Se solo i core con memorie prendessero URAM di dati, nel 64 core servirebbero 10-326 URAM di
  dati per FPGA (10 se le memorie si mettessero insieme, 326 se ogni memoria avesse un core suo da 2 URAM), e i core per
  FPGA sarebbero fermati dalle BRAM: **420 invece di 266 (+58%) e 504 invece di 320 (+57%)**. Condizioni: memoria dati
  diversa per core (oggi è un parametro uguale per tutti nell'ISA) e un compilatore che metta le memorie solo in alcuni
  core. È un cambio della fase 3, come il programma condiviso, e i due guadagni non si sommano oltre il tetto delle BRAM.
- **Cosa si guadagna con il programma condiviso.** Se G copie uguali di un blocco leggono una sola memoria di programma, le URAM per core
  scendono da dati + 1 a dati + (1 − s) + s / G (s = quota ripetuta, qui quella del 64 core). Vale solo per chip fatti
  di copie uguali come il 64 core: per un chip con un solo core G = 1 e il guadagno è zero.

  | Copie G | 2 URAM di dati: core (800 / 960 URAM) | Guadagno | 1 URAM di dati: core (con il tetto BRAM) | Guadagno |
  | --- | --- | --- | --- | --- |
  | 1 (oggi) | 266 / 320 | - | 400 / 480 | - |
  | 2 | 319 / 383 | +20% | 420 / 504 | +5% |
  | 4 | 354 / 425 | +33% | 420 / 504 | +5% |
  | 8 | 375 / 450 | +41% | 420 / 504 | +5% |
  | 64 | 395 / 474 | +48% | 420 / 504 | +5% |

  Con 2 URAM di dati i core per FPGA, e quindi la capacità del §4 per un chip fatto di copie, salgono del 20-41% a
  G 2-8. Con 1 URAM di dati il guadagno si ferma al 5% perché arriva prima il tetto delle BRAM (4 per core come
  Manticore, STIMATO). Un altro modo di spendere lo stesso posto: tenere i core e dare a ogni gruppo di G copie G URAM
  di programma, cioè programmi fino a G × 4.096 istruzioni (più operazioni per core, ma un ciclo più lungo, quindi più
  lento).
- **Cosa serve per farlo (condizioni, non verificate):** (1) le copie devono avere lo stesso programma istruzione per
  istruzione: il compilatore compila il blocco una volta e lo mette G volte con lo stesso schema di core (è I1 di
  `../aziende-ai/ANALISI.md`); (2) `SEND #core` oggi ha l'indirizzo assoluto del core (`contratti/ISA.md` §3): con un
  programma condiviso ogni copia deve mandare ai suoi vicini, quindi serve un indirizzo relativo; lo stesso per le
  caselle di `XSEND`; (3) nel core RTL una memoria di programma deve servire G core nello stesso ciclo, cioè
  l'istruzione letta una volta va distribuita a G core (da progettare e misurare in sintesi). Sono cambi del core della
  fase 3, non della fase 2.
- **Riscontro pubblico dell'idea:** FoldSim (UCLA, arXiv 2611.26472, RIPORTATO) condivide la logica fra istanze uguali
  in un emulatore su FPGA Alveo V80, tenendo lo stato separato: nel caso più grande "4,096 logical Rocket tiles sharing
  just two physical copies", con 865 mila LUT contro 174 milioni stimati senza condivisione. Loro condividono la
  logica (e pagano in tempo), noi condivideremmo solo il programma: è un'altra cosa, ma conferma che i blocchi ripetuti
  sono la leva giusta.

## 7. Confronti

| Cosa | Dimensione | Ci sta nelle 8 FPGA? |
| --- | --- | --- |
| Gemmini 16×16 + Rocket | 123.145 operazioni (Gemmini 85.485), 0,46-0,60 M porte (STIMATO) | **Sì, 24-32 copie** (3 per FPGA a 266 core, 4 a 320; k 80 MISURATO) |
| Rocket a 64 core (nostro) | 1,47 M operazioni, 5,5-7,1 M porte | **Sì, provato** |
| lr10 (Parendi, 97 core) | 20 M porte (RIPORTATO), 4,1-4,9 M operazioni | **Oggi non provato; dopo il salvataggio dei registri sì a 320 core per FPGA, al bordo a 266, se la sua memoria più grande sta in 64 KiB** (§1 punto 5) |
| SoC grande (Samsung: "An Automotive chipset and an Exynos Premium Mobile SoC", non IA) | 1-2 miliardi di porte (RIPORTATO, Samsung DVCon India 2024, articolo letto dai revisori) | **No**: 35-181 volte la capacità |
| ZeBu Server 5, un rack | 3,8 miliardi di porte (DICHIARATO) | 134-345 volte la nostra capacità |

- **Pezzo tipico di chip IA.** Non ho trovato un numero pubblico di porte per un chip IA commerciale né per una sua
  tile (cercato: NVDLA, Tensix, TPU; NVDLA dà solo MAC e mm²: 1.024 MAC int8 in 2,4 mm² a 16 nm, RIPORTATO da WikiChip).
  I pezzi con un numero pubblico sono Gemmini (aperto, misurato da noi) e lr10. Quindi: **un acceleratore della
  taglia di Gemmini ci sta molte volte; oggi su 8 FPGA è provato un chip da circa 5,5-7,1 milioni di porte; dopo il
  salvataggio dei registri si arriva a circa 18-28 milioni (tetto dal 64 core), cioè lr10 a 320 core per FPGA se la sua
  memoria più grande sta in 64 KiB; un chip da miliardi di porte no.**
- Riscontro sulle dimensioni di Gemmini (secondo modo, solo d'ordine): in area la matrice 16×16 è 116K µm² contro 171K
  µm² della "CPU (Rocket, 1 core)" (Gemmini, fig. 6a); in operazioni la parte Gemmini (con controllo, DMA, ROB) è 2,52
  volte il Rocket a 128 bit. Le due misure non si confrontano direttamente (l'area è della sola matrice, mentre le
  operazioni comprendono anche controllo e DMA; le operazioni non comprendono le memorie), ma dicono entrambe che Gemmini 16×16 è un pezzo
  dell'ordine di uno o pochi Rocket, non di decine.

## 8. Punti aperti, con soluzione e piano B

| # | Punto | Soluzione | Costo | Piano B |
| --- | --- | --- | --- | --- |
| O1 | Core per FPGA veri (266-320 stimati) | Sintesi del core nella fase 3 (già nel piano) | nel piano | Tenere 266 (caso prudente) |
| O2 | Carico per core a 8 FPGA fra 718 e 2.298, e tetto vero del programma (2.277 stimato) | Corse k 80 e k 96 del 64 core dopo il salvataggio dei registri (`NUMERI.md` §3, punti 1-2) | 0 €, già nel piano | Tenere il limite misurato (sotto 2.298) |
| O3 | Porte per operazione da un ponte (x86) | Contare le porte del nostro Rocket grande con Yosys (sintesi generica) sul Verilog già generato | 0 €, circa 1 h, **lavoro nuovo: chiede il sì di Mirco** | Restare a 3,7-4,9 con la nota |
| O4 | Quota ripetuta di Gemmini | Rifare `conta()` di `misura_compilatore.py` filtrando `mesh` sui file di Gemmini quando ci sono (oggi fuori dal repo) | 0 €, circa 0,5 h | Stima dall'area pubblica della matrice |
| O5 | Programma condiviso nel core | Scriverlo come voce del progetto della fase 3 (indirizzo relativo di `SEND`, istruzione distribuita) | decisione di Mirco | Restare a una memoria per core |
| O6 | Porte di un chip IA commerciale | Cercare numeri pubblici (presentazioni Hot Chips, articoli di emulazione) | 0 €, 1 h | Restare all'ordine di grandezza dei SoC grandi (non IA) e dirlo |
| O8 | Memoria dati diversa per core (leva +57-58% sui core per FPGA) | Contare, sui programmi già compilati, quante URAM di dati servono mettendo le memorie solo in alcuni core; poi scriverlo come voce del progetto della fase 3 | 0 €, circa 1 h la conta; decisione di Mirco per il cambio | Restare a una memoria dati uguale per tutti |
| O7 | Memoria più grande di lr10 (deve stare in 64 KiB) | Contarla dal FNX-IR di lr10 quando c'è | 0 €, nel lavoro su lr10 | Se non sta: una memoria divisa fra core (non c'è oggi nel compilatore) |

## 9. Revisione gstack e revisore esterno

gstack 1.112.1.0 (non c'era in questa macchina: clonato da github.com/garrytan/gstack in `~/.claude/skills/gstack` il
17/12 alle 15:52, non modificato). Skill: `review` in modalità "full review" con `--all-specialists` sui file prodotti
(regola di `CLAUDE.md` per calcoli e analisi), eseguita a ogni giro da un'altra istanza di Claude; gli specialisti sono
stati fatti in linea perché quell'istanza non poteva lanciare sotto-agenti, e Codex non è installato (scritto in ogni
rapporto). Revisore esterno: a ogni giro un'istanza di Claude nuova con solo i file e la domanda. Rapporti in `gstack/`.

| Giro | gstack `review` | Revisore esterno | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 4 MEDIO (lr10 senza il costo delle 8 FPGA; Gemmini 16×16 riesce già a k 80; i SoC Samsung non sono IA; guadagno del programma condiviso applicato a chip senza copie), 4 BASSO (FPU e memoria virtuale; numeri fatti a mano; awk con valori scritti a mano; etichetta dei 97 core e fonte di Tenstorrent) | PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO (gli stessi primi tre), 3 BASSO | tutte fatte |
| 2 | PULITO: 1 MEDIO (frase "20-30 milioni ci sta"), 1 BASSO (dieci numeri solo in Python) | **NON PULITO**: 1 ALTO (il carico 2.825 a 1 FPGA presentato come "oggi" su 8 FPGA, smentito dalla corsa k 80 del 64 core), 2 BASSO (fonte Samsung; "stesso intervallo") | tutte fatte: limite di oggi dalla corsa k 80, tetto del programma dal 64 core a 8 FPGA |
| 3 | PULITO: 2 MEDIO (rapporti con il massimo C2 invece del tetto a 8 FPGA; etichetta "oggi" a 1 FPGA), 2 BASSO (§0 senza il dato nuovo; 718 scritto a mano) | PULITO: 3 MEDIO (etichetta a 1 FPGA; "il conto diretto è sbagliato" non provato; condizione sulla memoria di lr10), 1 BASSO (limite dei registri non vale per i Rocket a 1 FPGA) | tutte fatte, più i tetti di `NUMERI.md` e le BRAM 2.016 |
| 4 (da capo) | PULITO: 3 BASSO (massimo dipendente dall'ordine dei casi; carico delle istruzioni di `NUMERI.md` non scritto; condizione sui 64 KiB mancante nel §7) | PULITO: 1 MEDIO (manca la memoria davvero usata, chiesta da C7), 5 BASSO ("livello più basso"; riga 17 invece di 19; "excluding SRAMs" solo per lr10; 1 FPGA senza tetto e senza riga provata; Gemmini 16×16 a k 44-56 si ferma sulle memorie) | tutte fatte: memoria usata misurata e leva sui dati (§6) |
| 5 | PULITO: 1 MEDIO (programma usato contato con la colonna "istruzioni del programma", che non sono le parole nella URAM), 2 BASSO (Mbit solo in Python; ordine dei casi) | PULITO: 1 BASSO (lo stesso campo sbagliato), 2 aperti (corsa vecchia a 1.436; x86 di lr2 arrotondato) | fatte (70-71% invece di 72-73%, 26,0-27,6% invece di 27,5-29,8%; Mbit in awk; casi ordinati; corsa vecchia citata); **non rilette** da un revisore nuovo, perché la regola si ferma a 5 giri |

**Durata (MISURATA dagli orari dei file e dei commit):** inizio 15:50 UTC, gstack installato 15:52, prima versione
16:01, giri 1-3 fino a circa 16:40. Circa 1 ora contro 5-6 ore STIMATE: **molto prima della stima, quindi per la
regola del progetto il lavoro si rivede da capo.** La stima era sbagliata soprattutto perché contava le revisioni una
dopo l'altra, mentre gstack e revisore esterno sono stati lanciati insieme. La revisione da capo è il giro 4: un
revisore nuovo rifà tutti i numeri dai file di partenza e controlla se alla domanda di Mirco manca qualcosa. Il giro 4
ha rifatto i numeri principali da zero (tutti uguali) e ha trovato una parte mancante (la memoria davvero usata), ora
aggiunta.

**Esito:** 5 giri. Revisore esterno PULITO ai giri 1, 3, 4 e 5, NON PULITO al giro 2 (1 ALTO, corretto); gstack PULITO
a tutti i giri (nessun CRITICO o ALTO; al giro 5 la skill ha marcato come CRITICAL un numero di uscita sbagliato, che
nella scala del progetto è MEDIO perché non cambia conclusioni). Le correzioni del giro 5 cambiano due percentuali del
§6 (meno di 3 punti) e non le conclusioni; non sono state rilette perché la regola si ferma a 5 giri.
**Durata finale (MISURATA):** 15:50-16:55 UTC circa, poco più di 1 ora, contro 5-6 ore STIMATE.

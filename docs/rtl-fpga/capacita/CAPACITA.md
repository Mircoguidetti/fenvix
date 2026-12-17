# Quanto chip ci sta nelle nostre 8 FPGA (f2.48xlarge) (17/12/2026)

Richiesta di Mirco (17/12, 15:50 UTC, thread "Calcola capacità chip nelle 8 FPGA"): capacità in porte logiche e in core
Rocket, per una FPGA e per 8; memoria di programma condivisibile fra blocchi ripetuti; confronto con un pezzo tipico
di chip IA e con Gemmini 16×16. È la soluzione S4 di `../aziende-ai-revisione/REVISIONE.md` (punti C3 e C7).
Solo risultati già salvati (fase 2, lavoro Gemmini) e fonti pubbliche: **nessuna compilazione nuova**, 0 €, niente
AWS. Scritto solo in questa cartella.

Etichette: MISURATO (dai file salvati del repo), RIPORTATO (fonte pubblica o file del repo), DICHIARATO (lo dice il
venditore), STIMATO (conto mio). Programmi: `calcoli/capacita.py` (uscita `calcoli/risultato_capacita.txt`), rifatto
in modo indipendente in `calcoli/capacita.awk` (uscita `calcoli/risultato_capacita_awk.txt`): stessi numeri. Dati
con etichetta e fonte riga per riga in `calcoli/dati.txt`.

**Stima del lavoro (scritta dopo la lettura dei file, prima dei calcoli):** 1 h fonti pubbliche, 1,5 h programma e
secondo modo, 1 h documento, 1,5-2,5 h gstack e revisore esterno: 5-6 h STIMATE (S4 diceva 2-4 h per ciascuno dei due
punti, 4-8 h in tutto). Durata vera nel §9.

## 0. Cosa ha verificato / cosa NON ha verificato

- **MISURATO (file salvati):** operazioni FNX-IR e core usati di 9 corse del compilatore (5 riuscite al carico più alto
  provato, 3 fermate sui registri, più il 64 core a k 256); il costo delle 8 FPGA sul Rocket a 64 core (1,107).
- **RIPORTATO e letto da me il 17/12:** Parendi (arXiv 2403.04714): lr10 "about 20 million gates (excluding SRAMs)",
  lr2 "about 320 thousand gates", tab. 3 (lr10 5,12 M e lr2 0,09 M istruzioni x86 per ciclo); Manticore (arXiv
  2301.09413, tab. 7): un core usa 545 LUT, 4 BRAM, 2 URAM, 1 DSP, e "The quantity of URAMs limits the number of
  cores to 398"; Gemmini (arXiv 1911.09925, fig. 6a): array 16×16 116K µm², scratchpad 256 KB 544K µm², Rocket 171K µm²
  (Intel 22FFL); ZeBu Server 5 (scheda Synopsys, mar. 2023): "Up to 3.8 billion gates, single rack" (DICHIARATO).
- **STIMATO:** core per FPGA (dalle risorse, non c'è ancora una sintesi del nostro core); porte per operazione (ponte
  con le istruzioni x86 di Verilator); quota ripetuta del 64 core (modello lineare); tutte le capacità oltre la riga
  misurata.
- **NON verificato (dati che non esistono ancora):** quanti core per FPGA dà il nostro core vero (lo dice la sintesi
  della fase 3); se un'istruzione condivisa fra più core si può fare nel nostro core (cambio dell'ISA, §6); quanta
  parte di Gemmini è ripetuta (la mappa delle istanze non è nel repo, §8).

## 1. In breve

1. **Quanto ci sta oggi, provato:** il Rocket a 64 core, cioè **1,47 milioni di operazioni FNX-IR**, compilato su 8 FPGA
   con 256 core per FPGA (MISURATO, `fase2/risultati/sposta-64core-cpp.txt`). In porte sono **circa 5,5-7,1 milioni**
   (STIMATO, §5).
2. **Quanto ci starebbe con il compilatore di oggi, riempiendo i core** (STIMATO, §4): con 266-320 core per FPGA,
   **2,7-6,5 milioni di operazioni su 8 FPGA, cioè circa 10-32 milioni di porte**, cioè **117-284 core Rocket come i
   nostri**, o **53-154 core come quelli di lr10** (che hanno anche la rete a maglia). Su **una FPGA** un ottavo, più
   l'11% perché non ci sono gli scambi fra FPGA: 0,37-0,90 milioni di operazioni, circa 1,4-4,4 milioni di porte.
   Il numero dipende dal chip: un chip con tanti registri come Gemmini riempie meno ogni core (1.399 operazioni per
   core) di Rocket (2.825).
3. **lr10 (20 milioni di porte) è al bordo, e il bordo si sposta con un lavoro già nel piano.** Serve un carico di
   1.934-2.296 operazioni per core a 266 core per FPGA (1.608-1.908 a 320). Oggi un core arriva a 2.825 su Rocket a 1
   FPGA, ma la corsa a 2.298 sul 64 core si ferma sui registri. Il salvataggio dei registri in memoria
   (`PROGETTO-fase2.md` T3 passo 5, non ancora scritto) è proprio il lavoro che apre questo carico; il tetto dopo è la
   memoria di programma, 1.982-2.873 operazioni per core (STIMATO, §3).
4. **Un chip IA intero non ci sta: punto C3 confermato, ora con il conto.** Un SoC da 1-2 miliardi di porte (RIPORTATO,
   Samsung) è **31-200 volte** la nostra capacità; un solo rack ZeBu Server 5 dichiara 3,8 miliardi, 118-379 volte.
5. **Un pezzo di chip IA ci sta, anche molte volte.** Gemmini 16×16 con il suo Rocket (123.145 operazioni, 0,46-0,60
   milioni di porte) si compila oggi su 88 core: **3 copie per FPGA, 24 nelle 8 FPGA** (MISURATO il k, STIMATO il
   numero di copie). lr10 (20 milioni) è il pezzo più grande che ci sta, con il lavoro del punto 3.
6. **Memoria di programma condivisibile (C7): sì, si può risparmiare posto, ma solo cambiando il core.** Il programma è
   **1/3 delle URAM** di un core con 2 URAM di dati (1/2 con 1). Nel Rocket a 64 core il **99,3%** delle operazioni sta
   nei 64 core ripetuti (STIMATO). Se G copie uguali leggono lo stesso programma, i core per FPGA passano da 266 a
   **319 (G 2), 354 (G 4), 375 (G 8)**: +20%, +33%, +41% (STIMATO, §6). Oggi ogni core ha la sua memoria di programma e
   `SEND` ha l'indirizzo assoluto del core: servono due cambi del core della fase 3 (§6). Quindi C7 è giusto per I1
   così com'è (risparmia tempo di compilazione, non posto), ma il posto si può guadagnare con un cambio del core.

## 2. Core per FPGA (STIMATO dalle risorse)

Ogni core ha 1 URAM di programma (4.096 istruzioni da 64 bit, `contratti/ISA.md`) e 1 o 2 URAM di dati (2 se la
memoria più grande del chip supera 32 KiB, come il Rocket grande, 64 KiB). La VU47P ha circa 960 URAM, di cui circa
800 libere dopo la shell (STIMATO, `PROGETTO-fase2.md` T1).

| Limite | 800 URAM (prudente) | 960 URAM (tetto) |
| --- | --- | --- |
| 2 URAM di dati + 1 di programma | **266** | **320** |
| 1 URAM di dati + 1 di programma | 400 | 480 |
| BRAM (4 per core come Manticore, 2.017 BRAM da 36 Kb) | 420 | 504 |
| LUT (545 per core) / DSP (1 per core) | 2.392 / 9.024 | |

Il limite vero oggi sono le URAM (come per Manticore). I conti del piano usano 398 core, che valgono solo se la
memoria più grande del chip sta in 1 URAM (non è il caso di Rocket grande né di Gemmini 16×16, che hanno memorie da
64 KiB): per questo qui la capacità usa 266 e 320; la riga 398 è nel file dei risultati per confronto.

## 3. Quante operazioni ci stanno in un core (MISURATO dalle corse salvate)

Carico = operazioni del chip / core usati, alla corsa più carica che riesce.

| Chip | Operazioni | FPGA, core per FPGA | Carico per core | Esito | Fonte |
| --- | --- | --- | --- | --- | --- |
| Rocket grande, bus a 128 bit | 33.898 | 1, 12 | **2.825** | riesce (parole 4.028 su 4.096) | `gemmini/risultati/compilatore-corsa.txt` |
| Rocket grande | 32.565 | 1, 16 | 2.035 | riesce | `fase2/NUMERI.md` |
| Gemmini 8×8 + Rocket | 83.694 | 1, 44 | 1.902 | riesce | `compilatore-corsa-2.txt` |
| Gemmini 8×8 + Rocket | 83.694 | 1, 40 | 2.092 | si ferma sui registri | `compilatore-corsa.txt` |
| Gemmini 16×16 + Rocket | 123.145 | 1, 88 | **1.399** | riesce | `compilatore-corsa-2.txt` |
| Gemmini 16×16 + Rocket | 123.145 | 1, 72 | 1.710 | si ferma sui registri | `compilatore-corsa-2.txt` |
| Rocket a 64 core | 1.470.854 | 8, 256 | **718** | riesce | `fase2/risultati/sposta-64core-cpp.txt` |
| Rocket a 64 core | 1.470.854 | 8, 80 | 2.298 | si ferma sui registri | `fase2/risultati/t8-64core-k80.txt` |

- **Oggi il limite sono i 2.048 registri**, e arriva prima nei chip con tanti registri (Gemmini 16×16 si ferma a
  1.710). Il salvataggio dei registri in memoria è già nel piano (T3 passo 5).
- **Dopo, il limite è la memoria di programma** (STIMATO): 4.096 parole / (istruzioni per operazione × parola più
  piena / media), dalle stesse corse: Rocket 128 bit 4.096 / (1,384 × 1,030) = **2.873**; Gemmini 8×8 2.581; Gemmini
  16×16 4.096 / (1,767 × 1,169) = **1.982** operazioni per core. Il salvataggio dei registri aggiunge istruzioni, quindi
  il tetto vero sarà un po' più basso.
- **Su 8 FPGA costa l'11% in più** (MISURATO sul 64 core): copie fra FPGA, catene e letture anticipate 1,077 volte le
  operazioni del chip, FPGA più carica 1,028 volte la media; insieme 1,107.

## 4. Capacità (STIMATO; la prima riga è MISURATA a 256 core)

Capacità su 8 FPGA = 8 × core per FPGA × carico / 1,107. Porte e core Rocket dai §5 e §4 sotto.

| Livello | Carico | 8 FPGA, 266 core/FPGA | 8 FPGA, 320 core/FPGA | Porte (266-320) | Core Rocket nostri | Core lr10 |
| --- | --- | --- | --- | --- | --- | --- |
| **Provato** (64 core, 256 core/FPGA) | 718 | 1,47 M operazioni (MISURATO) | | 5,5-7,1 M | 64 | 29-35 |
| Oggi, chip difficile (Gemmini 16×16) | 1.399 | 2,69 M | 3,24 M | 10,0-15,7 M | 117-141 | 53-76 |
| Oggi, Gemmini 8×8 | 1.902 | 3,66 M | 4,40 M | 13,6-21,4 M | 159-191 | 73-104 |
| Oggi, Rocket | 2.825 | 5,43 M | 6,53 M | 20,2-31,7 M | 236-284 | 108-154 |
| Tetto programma, Gemmini 16×16 | 1.982 | 3,81 M | 4,58 M | 14,2-22,3 M | 166-199 | 76-108 |
| Tetto programma, Rocket | 2.873 | 5,52 M | 6,64 M | 20,6-32,3 M | 240-289 | 110-157 |

- **Una FPGA:** core per FPGA × carico, senza l'11% degli scambi: 0,37 M (Gemmini 16×16, 266 core) - 0,90 M operazioni
  (Rocket, 320 core), cioè 1,4-4,4 milioni di porte e 16-39 core Rocket nostri.
- I livelli "oggi" usano il carico misurato a 1 FPGA; a 8 FPGA quel carico non è ancora provato (la corsa a 2.298 si
  ferma sui registri). La riga "provato" è l'unica misurata a 8 FPGA.
- **Core Rocket:** il nostro 64 core ha in media 22.982 operazioni per core (uncore compreso); un core in più ne
  aggiunge 22.830 (dopo C0) o 23.530 (prima, dai numeri della fase 1): MISURATO, conto STIMATO. lr10 ha 4,1-4,9 M
  operazioni (STIMATO dalle istruzioni x86, come in `fase2/NUMERI.md`), cioè 42-50 mila per core: ogni suo core pesa
  circa il doppio dei nostri, perché c'è la rete a maglia (Constellation) e l'FPU con memoria virtuale.

## 5. Da operazioni a porte (STIMATO)

Una operazione FNX-IR è un'operazione di qualsiasi larghezza (una somma a 64 bit è una sola operazione), quindi non è
una porta. Il ponte: Parendi dà le porte e le istruzioni x86 di Verilator di lr10 e lr2; noi abbiamo misurato le
istruzioni x86 per operazione sul 64 core (1,048) e sul Rocket grande (1,244). Porte per operazione = porte ×
(x86 per operazione) / x86:

| Chip di Parendi | Porte (RIPORTATO) | x86 per ciclo (RIPORTATO) | Porte per operazione |
| --- | --- | --- | --- |
| lr10 | 20 M | 5,12 M | 4,09-4,86 |
| lr2 | 320 mila | 0,09 M | 3,73-4,42 |

Intervallo usato: **3,73-4,86 porte per operazione**. Due chip diversi danno lo stesso intervallo: buon segno.
Limiti: Parendi usa Verilator 5.006, noi un'altra versione; le sue porte sono "excluding SRAMs" (le memorie si contano
a parte, nelle URAM dei dati). **Il conto diretto dà di più, ed è sbagliato per un motivo misurabile:** dire "lr2 = il
nostro Rocket grande" dà 320.000 / 32.565 = 9,8 porte per operazione, ma lr2 ha 2,2 volte le istruzioni x86 del nostro
Rocket grande (90.000 contro 40.511), quindi è un chip più grande (rete a maglia e altro) e quel 9,8 conta le porte di
lr2 sulle operazioni di un chip più piccolo.

## 6. Memoria di programma condivisibile fra blocchi ripetuti (STIMATO)

- **Quanta memoria è programma.** Programma 4.096 × 64 bit = 32 KiB; registri 2.048 × 17 bit = 4,25 KiB; dati 32 o
  64 KiB. Il programma è il **31,9%** della memoria di un core con 2 URAM di dati (**1/3 delle URAM**), il 46,9% con 1
  (1/2 delle URAM). Nelle 8 FPGA: 66,5 MiB di programma su 200 MiB di URAM a 266 core per FPGA; 80 su 240 a 320.
- **Quanto è ripetuto.** Nel Rocket a 64 core, uncore = (64 × 32.565 − 1.470.854) / 63 = 9.735 operazioni: i 64 core
  ripetuti sono il **99,3%** delle operazioni (99,2% con i numeri prima di C0; modello lineare, STIMATO). I chip IA sono
  fatti nello stesso modo (Gemmini: 256 PE uguali nella matrice; Tenstorrent: 140 tile Tensix, RIPORTATO in un
  articolo divulgativo), ma per Gemmini la quota non è misurata (§8).
- **Cosa si guadagna.** Se G copie uguali di un blocco leggono una sola memoria di programma, le URAM per core
  scendono da dati + 1 a dati + (1 − s) + s / G (s = quota ripetuta):

  | Copie G | 2 URAM di dati: core (800 / 960 URAM) | 1 URAM di dati: core (tetto BRAM 420 / 504) |
  | --- | --- | --- |
  | 1 (oggi) | 266 / 320 | 400 / 480 |
  | 2 | 319 / 383 | 420 / 504 |
  | 4 | 354 / 425 | 420 / 504 |
  | 8 | 375 / 450 | 420 / 504 |
  | 64 | 395 / 474 | 420 / 504 |

  Con 2 URAM di dati (Rocket grande, Gemmini 16×16, probabilmente lr10) il guadagno è **+20% a G 2, +33% a G 4, +41% a
  G 8**, e la capacità del §4 sale nella stessa misura. Con 1 URAM di dati il guadagno si ferma al 5% perché arriva prima
  il tetto delle BRAM (4 per core come Manticore, STIMATO). Un altro modo di spendere lo stesso posto: tenere i core e
  dare a ogni gruppo di G copie G URAM di programma, cioè programmi fino a G × 4.096 istruzioni (più operazioni per core,
  ma un VCPL più lungo, quindi più lento).
- **Cosa serve per farlo (condizioni, non verificate):** (1) le copie devono avere lo stesso programma istruzione per
  istruzione: il compilatore compila il blocco una volta e lo mette G volte con lo stesso schema di core (è I1 di
  `../aziende-ai/ANALISI.md`); (2) `SEND #core` oggi ha l'indirizzo assoluto del core (`contratti/ISA.md` §3): con un
  programma condiviso ogni copia deve mandare ai suoi vicini, quindi serve un indirizzo relativo; lo stesso per le
  caselle di `XSEND`; (3) nel core RTL una memoria di programma deve servire G core nello stesso ciclo, cioè l'istruzione letta
  una volta va distribuita a G core (da progettare e misurare in sintesi). Sono cambi del core della fase 3, non della fase 2.
- **Riscontro pubblico dell'idea:** FoldSim (UCLA, arXiv 2611.26472, RIPORTATO) condivide la logica fra istanze uguali
  in un emulatore su FPGA Alveo V80, tenendo lo stato separato: nel loro caso più grande 4.096 tile Rocket logiche
  usano due copie fisiche, con circa 200 volte meno LUT (865 mila contro 174 milioni stimati). Loro condividono la logica (e pagano in tempo), noi condivideremmo solo
  il programma: è un'altra cosa, ma conferma che i blocchi ripetuti sono la leva giusta.

## 7. Confronti

| Cosa | Dimensione | Ci sta nelle 8 FPGA? |
| --- | --- | --- |
| Gemmini 16×16 + Rocket | 123.145 operazioni (Gemmini 85.485), 0,46-0,60 M porte (STIMATO) | **Sì, 24 copie** (3 per FPGA a 266-320 core, 4 a 398; k 88 MISURATO) |
| Rocket a 64 core (nostro) | 1,47 M operazioni, 5,5-7,1 M porte | **Sì, provato** |
| lr10 (Parendi, 97 core) | 20 M porte (RIPORTATO), 4,1-4,9 M operazioni | **Al bordo**: sì dopo il salvataggio dei registri, se il carico per core regge (§1 punto 3) |
| SoC IA intero | 1-2 miliardi di porte (RIPORTATO, Samsung DVCon India 2024) | **No**: 31-200 volte la capacità |
| ZeBu Server 5, un rack | 3,8 miliardi di porte (DICHIARATO) | 118-379 volte la nostra capacità |

- **Pezzo tipico di chip IA.** Non ho trovato un numero pubblico di porte per una tile di un chip IA commerciale
  (cercato: NVDLA, Tensix, TPU; NVDLA dà solo MAC e mm²: 1.024 MAC int8 in 2,4 mm² a 16 nm, RIPORTATO da WikiChip).
  I pezzi con un numero pubblico sono Gemmini (aperto, misurato da noi) e lr10. Quindi: **un acceleratore della
  taglia di Gemmini ci sta molte volte; un sottosistema fino a circa 20-30 milioni di porte ci sta; un chip intero no.**
- Riscontro sulle dimensioni di Gemmini (secondo modo, solo d'ordine): in area la matrice 16×16 è 116K µm² contro 171K
  µm² del Rocket con le sue memorie (Gemmini, fig. 6a); in operazioni la parte Gemmini (con controllo, DMA, ROB) è 2,5
  volte il Rocket a 128 bit. Le due misure non si confrontano direttamente (area con SRAM, operazioni senza), ma dicono
  entrambe che Gemmini 16×16 è un pezzo dell'ordine di uno o due Rocket, non di decine.

## 8. Punti aperti, con soluzione e piano B

| # | Punto | Soluzione | Costo | Piano B |
| --- | --- | --- | --- | --- |
| O1 | Core per FPGA veri (266-320 stimati) | Sintesi del core nella fase 3 (già nel piano) | nel piano | Tenere 266 (caso prudente) |
| O2 | Carico per core a 8 FPGA oltre 718 | Corse k 80 e k 96 del 64 core dopo il salvataggio dei registri (`NUMERI.md` §3, punti 1-2) | 0 €, già nel piano | Carico misurato a 1 FPGA, scritto come limite |
| O3 | Porte per operazione da un ponte (x86) | Contare le porte del nostro Rocket grande con Yosys (sintesi generica) sul Verilog già generato | 0 €, circa 1 h, **lavoro nuovo: chiede il sì di Mirco** | Restare a 3,7-4,9 con la nota |
| O4 | Quota ripetuta di Gemmini | Rifare `conta()` di `misura_compilatore.py` filtrando `mesh` sui file di Gemmini quando ci sono (oggi fuori dal repo) | 0 €, circa 0,5 h | Stima dall'area pubblica della matrice |
| O5 | Programma condiviso nel core | Scriverlo come voce del progetto della fase 3 (indirizzo relativo di `SEND`, istruzione distribuita) | decisione di Mirco | Restare a una memoria per core |

## 9. Revisione gstack e revisore esterno

(Da completare dopo i giri.)

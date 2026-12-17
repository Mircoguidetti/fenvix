# Revisore esterno, giro 1: CAPACITA.md e calcoli/ (17/12/2026)

Cosa ho letto: `docs/rtl-fpga/capacita/CAPACITA.md`, `calcoli/` (dati.txt, capacita.py, capacita.awk e le due uscite).
Cosa ho controllato: i file di partenza (`lab/rtl-fpga/gemmini/risultati/`, `lab/rtl-fpga/fase2/risultati/`,
`fase2/NUMERI.md`, `fase2/PROGETTO-fase2.md`, `fase1/RISULTATI-fase1.md`, `contratti/ISA.md` e `isa.csv`,
`aziende-ai-revisione/REVISIONE.md`, `aziende-ai/ANALISI.md`, `lab/rtl-fpga/fase1/rocket/FnxRocket.scala`,
`lab/rtl-fpga/fase2/compilatore/compila.py`) e le fonti pubbliche citate (Parendi, Manticore, Gemmini, ZeBu Server 5,
Samsung DVCon India 2024, FoldSim, WikiChip NVDLA, rocket-chip). Programma di controllo mio: `/tmp/rev/controllo.py`
(numeri presi dai file di partenza, non da `dati.txt`). Non ho modificato nessun file del repo; non ho fatto commit.

## 1. Rieseguito

```
python3 -I capacita.py dati.txt  > /tmp/py.txt;  diff /tmp/py.txt  risultato_capacita.txt      -> nessuna differenza
awk -f capacita.awk dati.txt     > /tmp/awk.txt; diff /tmp/awk.txt risultato_capacita_awk.txt  -> nessuna differenza
```

Le due uscite salvate sono quelle dei programmi. Tutti i numeri del documento che ho rifatto a parte (core per FPGA,
carichi, 1,107, porte per operazione, tabella del §4, core Rocket e core lr10, una FPGA, MiB di programma, 99,3% e
99,2%, tabella G del §6, rapporti con SoC e ZeBu) tornano, salvo quelli dei rilievi sotto.

## 2. Rilievi (provati)

### R1. MEDIO: Gemmini 16×16 si compila già con k 80, non 88: il carico misurato è 1.539, non 1.399

Il documento (§3) dice "Carico = operazioni del chip / core usati, alla corsa più carica che riesce" e dà per Gemmini
16×16 k 88, 1.399 (`compilatore-corsa-2.txt`); §1 punto 5 e §7 dicono "si compila oggi su 88 core", "3 copie per
FPGA, 24 nelle 8 FPGA". Ma nel file della prima corsa, salvato nello stesso commit (`67d68f8`, stesso FNX-IR: conti
identici 123.145 / 13.030 / 161), k 80 riesce:

```
$ grep "^serie 80" lab/rtl-fpga/gemmini/risultati/compilatore-corsa.txt
serie 80 {"sta": true, "vcpl": 3969, "parole_max": 2951, "nop": 1372, "istruzioni": 217064, ...}
$ python3 -c "...compilatore-1.json..."   -> migliore serie: k_minimo '80'
```

La seconda corsa non ha provato k 80 (ha provato 72, che si ferma sui registri, poi 88), per questo il suo k minimo
è 88. Conto (`/tmp/rev/controllo.py`): 123.145 / 80 = **1.539** operazioni per core; tetto del programma con i dati
di k 80 = 4.096 / (1,763 × 1,088) = **2.137** (non 1.982). Riga "chip difficile" del §4: 2,96-3,56 M operazioni,
11,0-17,3 M porte, 129-155 core Rocket (non 2,69-3,24 M, 10,0-15,7 M, 117-141). Copie: 266 // 80 = 3, ma
320 // 80 = **4**: in 8 FPGA **24-32 copie**, non "24". Rapporti col SoC da 1-2 miliardi: 31-181 volte (non 31-200);
ZeBu 118-345 (non 118-379).
Il documento sbaglia dalla parte prudente: nessuna conclusione si ribalta, ma un numero etichettato MISURATO non è
quello dei file. Correzione: usare k 80 (1.539) o scrivere perché la corsa 1 non vale.

### R2. MEDIO: il "SoC IA intero da 1-2 miliardi di porte" di Samsung non è un chip IA

§1 punto 4 ("Un chip IA intero non ci sta ... Un SoC da 1-2 miliardi di porte (RIPORTATO, Samsung)"), tabella del
§7 ("SoC IA intero | 1-2 miliardi di porte (RIPORTATO, Samsung DVCon India 2024)"), e l'uscita del programma
("SoC IA 1 miliardo"). La fonte (dvcon-proceedings.org, 5B1-DVCon_India_2024_Final_Paper_3974.pdf) dice che i due
SoC sono "a pair of intricate SoCs (An Automotive chipset and an Exynos Premium Mobile SoC)" e non usa mai le parole
AI, NPU o neural. Lo stesso repo lo aveva già scritto: `aziende-ai/ANALISI.md` riga 153, "Sono SoC Samsung, non chip
IA". Il numero è RIPORTATO per un SoC grande, non per un chip IA. Il punto C3 ("un chip IA intero non ci sta") non si
ribalta, ma oggi poggia su una fonte che non parla di chip IA. Correzione: scrivere "SoC grande (Samsung: chipset auto
ed Exynos mobile), non chip IA" e dire che per un chip IA intero non c'è un numero pubblico di porte.

### R3. MEDIO: il carico che serve a lr10 è confrontato con i carichi a 1 FPGA senza l'11% delle 8 FPGA

§1 punto 3: "Serve un carico di 1.934-2.296 operazioni per core a 266 core per FPGA (1.608-1.908 a 320). Oggi un core
arriva a 2.825 su Rocket a 1 FPGA ... il tetto dopo è la memoria di programma, 1.982-2.873". I numeri 1.934-2.296
sono operazioni del chip / (8 × core) (`capacita.py`: `lr10_ops / (8 * 266)`), senza il costo delle 8 FPGA; i
2.825 e i tetti 1.982-2.873 sono misurati a 1 FPGA, dove quel costo non c'è. Il §4 dello stesso documento usa la
regola giusta (capacità = 8 × core × carico / 1,107). Con la stessa regola il carico a 1 FPGA che serve a lr10 è:

```
266 core: 4.115.741-4.885.021 × 1,1071 / (8 × 266) = 2.141-2.541   (non 1.934-2.296)
320 core:                                        = 1.780-2.113   (non 1.608-1.908)
```

Il confronto con 2.298 della corsa k 80 a 8 FPGA invece è giusto (stessa definizione, come in `NUMERI.md`). La
conclusione "lr10 è al bordo" resta (2.141-2.541 sta fra i tetti 1.982 e 2.873; anche la tabella del §4 a 266 core
dà 5,43 M operazioni contro 4,1-4,9 M di lr10), ma i due intervalli del punto 3 vanno alzati dell'11% o scritti
come "a 8 FPGA, da confrontare con 2.298".

### R4. BASSO: i core del nostro Rocket hanno già FPU e memoria virtuale

§4: lr10 pesa "circa il doppio dei nostri, perché c'è la rete a maglia (Constellation) e l'FPU con memoria virtuale".
Il nostro Rocket grande è `DefaultConfig` e il 64 core è `WithNBigCores(N)` (`lab/rtl-fpga/fase1/rocket/FnxRocket.scala`
righe 36-49); in rocket-chip `DefaultConfig = WithNBigCores(1) ++ ...` (`src/main/scala/system/Configs.scala` riga 24)
e `RocketCoreParams` ha di base `useVM: Boolean = true` e `fpu: Option[FPUParams] = Some(FPUParams())`
(`src/main/scala/rocket/RocketCore.scala`, letto sul ramo master, non sul commit usato). Quindi FPU e memoria virtuale
ci sono già anche nei nostri core: non spiegano il doppio. Il numero (42-50 mila per core) non cambia; va tolta la
spiegazione "FPU con memoria virtuale" (resta la rete a maglia e il resto del SoC di Chipyard, non misurato).

### R5. BASSO: il "secondo modo" non rifà tutti i numeri del documento

Il documento dice "rifatto in modo indipendente in `calcoli/capacita.awk` ...: stessi numeri". L'awk non calcola: la
capacità su una FPGA (0,37-0,90 M, 1,4-4,4 M porte, 16-39 core), la colonna "Core lr10" del §4 e i 29-35 della riga
provata, le operazioni di lr10 per core (42-50 mila), il carico che serve a lr10 (1.934-2.296 / 1.608-1.908), i MiB di
programma (66,5 / 80), il 99,2% prima di C0, le copie a 320 e 398 core. La regola del progetto (`CLAUDE.md`, "rifatto
in un secondo modo indipendente") non è rispettata per questi numeri. Li ho rifatti io a parte e tornano (a meno di
R1 e R3), quindi è un difetto di metodo, non di numeri.

### R6. BASSO: un numero senza fonte

§6: "Tenstorrent: 140 tile Tensix, RIPORTATO in un articolo divulgativo": la fonte non ha nome né collegamento, né nel
documento né in `dati.txt`. Va scritta.

## 3. Punti confermati (con la prova)

- Le uscite salvate sono quelle dei programmi (diff vuoti, §1 sopra).
- Costo delle 8 FPGA 1,107: somma per FPGA 1.583.657 / 1.470.854 = 1,0767; 203.541 / (1.583.657 / 8) = 1,0282
  (`fase2/risultati/sposta-64core-cpp.txt`, riga "per FPGA [...]"). Giusto.
- Carichi delle corse: rocket128 k 12 2.825 (parole 4.028), grande k 16 2.035 (k 8 scartato per "in media più di 4096
  istruzioni", `catene-mux.txt` riga 29), Gemmini 8×8 k 44 1.902 e k 40 fermo sui registri, Gemmini 16×16 k 72 fermo
  sui registri (2.110), 64 core k 256 718 e k 80 fermo (core 28: 2.604 registri, `t8-64core-k80.txt`). Giusti
  (salvo R1).
- Core per FPGA 266 / 320 / 400 / 480, BRAM 420 / 504, LUT 2.392, DSP 9.024: conti giusti sui dati di
  `PROGETTO-fase2.md` T1. Il compilatore usa davvero 2 URAM di dati (32.768 parole) per Gemmini 16×16: errore
  "non stanno in 44 core da 32768 parole" in `compilatore-corsa.txt`; regola in `compila.py` riga 77-79.
- Parendi (arXiv 2403.04714 v2): "about 20 million gates (excluding SRAMs)" per sr15 e lr10; lr2 circa 320 mila porte
  ("using a generic gate library"); tab. 3, colonna "#I (M)", lr2 0,09 e lr10 5,12; Verilator v5.006. Giusto.
- Porte per operazione 3,73-4,86 e il conto "ingenuo" 9,83 con lr2 2,22 volte il nostro Rocket grande: giusti.
- Manticore (arXiv 2301.09413 v4, tab. 7): LUT 545, BRAM 4, URAM 2, DSP 1; §7.2 "The quantity of URAMs limits the
  number of cores to 398", nota 4 "Out of 800 available URAMs, the cache requires four"; appendice: "two are required
  per core (one for the instruction memory and one for the local scratchpad)". Giusto.
- Gemmini (arXiv 1911.09925, fig. 6a): Spatial Array (16x16) 116K µm², Scratchpad 256 KB 544K, CPU (Rocket, 1 core)
  171K; Intel 22FFL. Giusto.
- ZeBu Server 5 (scheda Synopsys mar. 2023): "Up to 3.8 billion gates, single rack". Giusto, etichetta DICHIARATO
  giusta.
- FoldSim (arXiv 2611.26472, UCLA): "with 4,096 logical Rocket tiles sharing just two physical copies"; "the 1,024-node
  datacenter uses 865 k versus 174 M (200× reduction)"; Alveo V80. Giusto.
- NVDLA (WikiChip): configurazione grande "1024 MACs for INT8", 2,4 mm², TSMC 16 nm. Giusto.
- §6: programma 32 KiB = 31,9% della memoria del core con 2 URAM di dati (1/3 delle URAM), 46,9% con 1; uncore 9.735;
  quota ripetuta 99,3% (99,2% prima di C0); tabella G (319/354/375/395 a 800 URAM; +20%, +33%, +41%); tetto BRAM
  420/504 con 1 URAM di dati. Conti giusti sul modello dichiarato (STIMATO).
- `SEND #core` ha l'indirizzo assoluto del core: `contratti/isa.csv` riga 25 ("manda V[a] al registro rd del core
  core della stessa FPGA"). Giusto: la condizione (2) del §6 è reale.
- Conclusioni: il 64 core su 8 FPGA è provato; un SoC da miliardi di porte non ci sta (31-200 volte); un pezzo della
  taglia di Gemmini ci sta molte volte; C7 vale per I1 così com'è e il posto si guadagna solo cambiando il core.
  Confermate (con i numeri corretti di R1-R3 dove servono).

## 4. Punti corretti (con la prova, sopra)

| # | Dove | Scritto | Corretto | Prova |
| --- | --- | --- | --- | --- |
| R1 | §1 p. 2 e 5, §3, §4, §7 | Gemmini 16×16 k 88, 1.399, tetto 1.982, 24 copie | k 80, 1.539, tetto 2.137, 24-32 copie | `compilatore-corsa.txt` "serie 80 ... sta: true" |
| R2 | §1 p. 4, §7, dati.txt, uscita | "SoC IA intero", Samsung | SoC grande (auto ed Exynos mobile), non chip IA | articolo Samsung; `ANALISI.md` riga 153 |
| R3 | §1 p. 3 | lr10 serve 1.934-2.296 (266) / 1.608-1.908 (320) contro carichi a 1 FPGA | 2.141-2.541 / 1.780-2.113 | conto sopra, regola del §4 |
| R4 | §4 | lr10 più pesante per "l'FPU con memoria virtuale" | anche i nostri core le hanno | `FnxRocket.scala`, rocket-chip |
| R5 | intestazione | awk "stessi numeri" | l'awk rifà solo una parte dei numeri | lettura di `capacita.awk` |
| R6 | §6 | Tenstorrent 140 tile, "articolo divulgativo" | fonte da nominare | `CAPACITA.md`, `dati.txt` |

## 5. Punti aperti (da decidere con un test o una misura)

- **Core per FPGA veri** (266-320): solo con la sintesi del core (fase 3, O1 del documento).
- **Carico per core a 8 FPGA oltre 718**: corse k 80 / k 96 del 64 core dopo il salvataggio dei registri (O2).
- **Porte per operazione** (3,73-4,86 dal ponte delle istruzioni x86): conteggio diretto con Yosys sul nostro Rocket
  grande (O3, chiede il sì di Mirco). Resta aperto anche se le "porte" di Parendi (libreria generica) e quelle di
  ZeBu (DICHIARATO dal venditore) sono la stessa unità: nessuna delle due fonti lo dice; non è un errore provato.
- **Se k 80 di Gemmini 16×16 è ripetibile**: le due corse sono dello stesso commit e dello stesso FNX-IR, ma non ho
  rieseguito il compilatore (regola: nessuna compilazione nuova). Una corsa k 80 (e k 76) lo chiude.
- **Tetto della memoria di programma**: lo stesso chip dà 1.982 con i dati di k 88 e 2.137 con quelli di k 80, quindi
  la stima dipende dalla corsa da cui si parte; la dice solo una corsa al carico vero dopo il salvataggio dei registri.
- **Quota ripetuta di Gemmini** e **programma condiviso nel core**: O4 e O5 del documento.

## 6. Verdetto

Errori provati: 0 CRITICO, 0 ALTO, 3 MEDIO (R1, R2, R3), 3 BASSO (R4, R5, R6).

**PULITO** (zero errori CRITICO o ALTO provati). I tre MEDIO vanno corretti prima di dare i numeri a Mirco: R1 cambia
un numero etichettato MISURATO (dalla parte prudente), R2 cambia l'etichetta di una fonte, R3 alza dell'11% il carico
che serve a lr10 nel riassunto.

Fonti lette:
- [Parendi, arXiv 2403.04714 v2](https://arxiv.org/html/2403.04714v2)
- [Manticore, arXiv 2301.09413 v4](https://arxiv.org/pdf/2301.09413v4)
- [Gemmini, arXiv 1911.09925](https://arxiv.org/pdf/1911.09925)
- [ZeBu Server 5, scheda Synopsys mar. 2023](https://origin-www.synopsys.com/content/dam/synopsys/verification/technical-papers/zebu-server5-spec-mar2023.pdf)
- [Samsung, DVCon India 2024](https://dvcon-proceedings.org/wp-content/uploads/5B1-DVCon_India_2024_Final_Paper_3974.pdf)
- [FoldSim, arXiv 2611.26472](https://arxiv.org/html/2611.26472)
- [WikiChip, NVDLA](https://en.wikichip.org/wiki/nvidia/microarchitectures/nvdla)
- rocket-chip, ramo master: `src/main/scala/rocket/RocketCore.scala`, `src/main/scala/system/Configs.scala`
  (raw.githubusercontent.com/chipsalliance/rocket-chip)

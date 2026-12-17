# Revisore esterno, giro 4 (revisione da capo), 17/12/2026

Domanda di Mirco: quanto chip ci sta nelle 8 FPGA di f2.48xlarge, solo con i risultati salvati della fase 2; capacità
in porte e in core Rocket (1 FPGA e 8); memoria di programma condivisibile; confronto con un pezzo di chip IA e con
Gemmini 16×16; ogni numero con etichetta e fonte.

File giudicati: `docs/rtl-fpga/capacita/CAPACITA.md` e `docs/rtl-fpga/capacita/calcoli/`. Non ho letto le revisioni
precedenti in `gstack/` (giudizio indipendente). Non ho modificato nessun file del lavoro, non ho lanciato
compilazioni, non ho fatto commit.

## Verdetto: PULITO

0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO. Tutti i numeri principali tornano, rifatti da me dai file di partenza (non da
`dati.txt`). Le citazioni pubbliche controllate sono giuste. Il MEDIO non cambia nessun numero, ma manca una parte della
risposta al punto 3 della domanda (e a C7).

## Come ho controllato

1. **Programmi del lavoro rieseguiti:** `python3 -I capacita.py dati.txt | diff - risultato_capacita.txt` → nessuna
   differenza; `awk -f capacita.awk dati.txt | diff - risultato_capacita_awk.txt` → nessuna differenza.
2. **Programma mio, `/tmp/rev4/rifai.py`:** legge direttamente `gemmini/risultati/compilatore-corsa*.txt`,
   `fase2/risultati/sposta-64core-cpp.txt` e `catene-mux.txt` righe 74-81, più i numeri di Parendi e di
   `istruzioni-verilator.txt`. Risultati (tutti uguali al documento):
   - carichi: Rocket 128 k 12 → 2.825 (tetto 2.873); Gemmini 8×8 k 44 → 1.902 (tetto 2.581, k 40 si ferma sui
     registri); Gemmini 16×16 k 80 → 1.539 (tetto 2.137, k 72 si ferma sui registri); 64 core 718 (k 256) e 2.298 (k 80);
   - costo delle 8 FPGA: 8 × 203.541 / 1.470.854 = **1,107**; somma delle 8 FPGA 1.583.657 (= 1.504.983 + 78.674 copie);
   - core più pieno 1.292 parole → tetto 4.096 × 718,19 / 1.292 = **2.277**;
   - porte per operazione 4,09 / 4,86 / 3,73 / 4,42 → **3,73-4,86**; lr10 4.115.741-4.885.021 operazioni, 42.430-50.361
     per core;
   - a 266 / 320 core per FPGA: limite di oggi 4,89 / 5,88 M operazioni (18,2-28,6 M porte, 213-256 core nostri);
     tetto C3 4,85 / 5,83 M (18,1-28,3 M porte, 211-254 core, 96-137 core lr10); bisogno di lr10 1.934-2.296 e
     1.608-1.908 operazioni per core;
   - quota ripetuta s = 99,34%; core con G 1/2/4/8/64 (2 URAM di dati): 266-319-354-375-395 (800) e 320-383-425-450-474
     (960); con 1 URAM di dati tetto BRAM 420/504;
   - copie di Gemmini 16×16: 266 // 80 = 3, 320 // 80 = 4 → 24-32; rapporti SoC 35-181, ZeBu 134-345.
3. **Codice del compilatore letto:** `compila.py` riga 26 (`R, P_MAX, URAM, W_MAX = 2048, 4096, 16384, 32768`),
   `parole_per_core` (1 o 2 URAM per la memoria più grande), `info['istruzioni'] = len(p)` (le parole contano anche i
   `NOP`: quindi 1.292 sono parole vere, non solo istruzioni utili).
4. **Fonti pubbliche lette oggi con WebFetch** (frasi esatte):
   - Parendi (arxiv.org/html/2403.04714v2): "sr15 and lr10 have about 20 million gates (excluding SRAMs)"; "Using a
     generic gate library, we estimated sr2 and lr2 to have about 200 and 320 thousand gates"; "lrN is similar to srN,
     but we use large cores with an FPU and VM"; srN "consisting of N×N−3 small Rocket cores"; tab. 3: lr2 #I 0,09,
     lr10 #I 5,12 ("#I is the millions of x64 instructions per RTL cycle (Verilator)"); "We use Verilator v5.006".
   - Manticore (arxiv.org/pdf/2301.09413v4, tab. 7): LUT 545, BRAM 4, URAM 2, DSP 1; limite 398 core dalle URAM (nota:
     800 URAM disponibili, 4 alla cache, 796 / 2).
   - Gemmini (arxiv.org/pdf/1911.09925, fig. 6a): "Spatial Array (16x16)" 116K µm², "Scratchpad (256 KB)" 544K,
     "CPU (Rocket, 1 core)" 171K, Intel 22FFL.
   - ZeBu Server 5 (scheda Synopsys mar. 2023): "Max Capacity Up to 3.8 billion gates, single rack".
   - Samsung DVCon India 2024: "SoC1 (1Billion Gates) SoC2 (2Billion Gates)"; "An Automotive chipset and an Exynos
     Premium Mobile SoC"; l'articolo non parla di IA.
   - FoldSim (arxiv.org/html/2611.26472, UCLA): "with 4,096 logical Rocket tiles sharing just two physical copies";
     "the 1,024-node datacenter uses 865 k versus 174 M (200× reduction)".
   - WikiChip NVDLA: "For the large configuration on TSMC 16 nm process at 1 GHz:", 1.024 MAC INT8, 2,4 mm²; nessun
     numero di porte.

## Punti confermati

- §1 punto 1: provato 1,47 M operazioni su 8 FPGA a 256 core per FPGA (MISURATO, 300 cicli uguali all'interprete in
  `sposta-64core-cpp.txt`), 5,5-7,1 M porte (STIMATO).
- §1 punto 2 e §3: limite di oggi dalla corsa k 80 che si ferma (`t8-64core-k80.txt`: "core 28: 2604 registri, più
  di 2.048"); sotto 4,89-5,88 M operazioni.
- §1 punto 3: una FPGA oggi 0,41-0,90 M operazioni, 1,5-4,4 M porte, 18-39 core (STIMATO, con l'avvertenza giusta).
- §1 punti 4-5 e §4: tetto 2.277, livelli B e C, lr10 "al bordo a 266, ci sta a 320 dopo il salvataggio dei
  registri, se la memoria più grande sta in 64 KiB". I conti tornano e la condizione sulla memoria è scritta.
- §1 punto 6 e §7: un SoC da 1-2 miliardi di porte e un rack ZeBu non ci stanno; i SoC Samsung non sono chip IA
  (confermato dall'articolo).
- §1 punto 7: Gemmini 16×16 + Rocket 3-4 copie per FPGA, 24-32 in tutto (k 80 MISURATO, `compilatore-corsa.txt`).
- §2: core per FPGA 266/320/400/480, BRAM 420/504, LUT 2.392, DSP 9.024 (dati di Manticore verificati).
- §5: ponte porte/operazione 3,73-4,86, e l'alternativa 9,83 dichiarata aperta (O3) con il verso giusto.
- §6: 1/3 e 1/2 delle URAM, s = 99,3%, tabella dei G, condizioni (stesso programma, `SEND #core` assoluto, verificato
  in `contratti/ISA.md` riga 99 e §4, istruzione distribuita a G core).
- §7: riscontro su Gemmini (fig. 6a) e su NVDLA; FoldSim citato bene.
- Etichette: ho trovato ogni numero con etichetta e fonte; le fonti di repo citate esistono e dicono quello che il
  documento riporta (salvo la riga del BASSO 2).

## Punti corretti (con la prova)

### MEDIO 1. Punto 3 / C7: la parte "misurata" della memoria di programma manca

C7 (`aziende-ai-revisione/REVISIONE.md` riga 171) chiede di "misurare quanto della memoria di un core è programma
(condivisibile fra copie) e quanto è stato (no) ... sui programmi già compilati della fase 2". Il §6 dà solo la quota
**allocata** dai parametri dell'ISA (programma 31,9% della memoria del core, 1/3 delle URAM). La quota **usata** si
ricava dai file salvati, e dice una cosa diversa.

Prova (`/tmp/rev4/rifai.py` su `fase2/risultati/catene-mux.txt` righe 74-81, 64 core, 8 FPGA, 256 core per FPGA;
parole = media per core × 256 × 64 bit; registri: limite alto = 256 × "registri max" × 17 bit):

| FPGA | programma usato | memorie del chip usate | registri (al più) | programma / usato | dati usati / allocati |
| --- | --- | --- | --- | --- | --- |
| 0 | 18,5 Mbit | 2,51 Mbit | 5,4 Mbit | 0,70 | 1,9% |
| 3 | 17,5 Mbit | 2,29 Mbit | 5,0 Mbit | 0,70 | 1,7% |
| tutte | 17,5-18,5 | 2,23-2,51 | 4,8-5,4 | 0,70-0,71 | 1,7-1,9% |

Quindi, MISURATO sul 64 core: della memoria davvero usata, **almeno il 70% è programma**; il programma usa il 26-28%
della sua URAM (media 1.067-1.129 parole su 4.096); le 2 URAM di dati per core sono **piene all'1,7-1,9%** (256 core ×
64 KiB = 134 Mbit allocati, 2,2-2,5 Mbit usati).

Cosa cambia: nessun numero del documento. Ma la risposta al punto 3 è incompleta: (a) manca il dato misurato che C7
chiedeva; (b) manca il fatto che i 2/3 delle URAM che limitano i core (§2: "Il limite vero oggi sono le URAM") sono
quasi vuoti sul 64 core, perché ogni core prende la memoria dati della memoria più grande del chip (`parole_per_core`,
stessa W per tutti i core, `PROGETTO-fase2.md` T1). È una leva sulle URAM da mettere accanto al programma condiviso;
quanto vale in core non lo calcolo qui (servirebbe un core con memoria dati diversa per core: cambio del core come il
programma condiviso). Correzione proposta: aggiungere al §6 la tabella sopra con etichetta MISURATO e una riga sulla
memoria dati, e una voce nei punti aperti.

### BASSO 1. "Dal livello più basso" nei rapporti con i SoC (§1 punto 6)

Il documento divide per 11-28 M porte "dal livello più basso al tetto a 8 FPGA". Il livello più basso della tabella
del §4 è il "Provato", 5,5-7,1 M porte. Con quello: 1e9 / (1.470.854 × 4,86) = 140; 2e9 / (1.470.854 × 3,73) = 365;
ZeBu 532-693 volte. La conclusione ("non ci sta") non cambia; basta scrivere che 11 M è il livello più basso **dopo il
salvataggio dei registri**, o dare anche i rapporti col provato.

### BASSO 2. Riga sbagliata in una citazione (§3)

"Rocket piccolo a k 4: 4.177 parole su 4.096, `catene-mux.txt` riga 17". Prova: `cat -n catene-mux.txt | sed -n 17,19p`
→ riga 17 è "== p_new", il 4.177 è alla **riga 19**.

### BASSO 3. "Excluding SRAMs" vale solo per lr10 e sr15 (§5)

Il §5 dice "le sue porte sono 'excluding SRAMs'". Parendi lo scrive solo per "sr15 and lr10"; per lr2 scrive "Using a
generic gate library, we estimated ... lr2 ... 320 thousand gates", senza dire se le SRAM sono fuori. Il ponte lr2
(3,73-4,42) potrebbe quindi contare anche le memorie. Inoltre la frase "generic gate library" è un'informazione utile
sull'unità delle porte di Parendi, che il §5 dichiara sconosciuta: va aggiunta.

### BASSO 4. Punto 2, una FPGA: manca il tetto dopo il salvataggio dei registri

Per 8 FPGA il documento dà oggi, limite e tetto; per 1 FPGA dà solo "oggi" (0,41-0,90 M). Il tetto del programma a 1
FPGA è già nel `risultato_capacita.txt` (righe C1 e C2): **0,57-0,92 M operazioni, 2,1-4,5 M porte, 25-40 core**
(266-320 core per FPGA). Non è nel testo. Manca anche, scritta chiara, la riga "provato su 1 FPGA": il chip più grande
compilato su 1 FPGA è Gemmini 16×16 + Rocket, 123.145 operazioni su 80 core (0,46-0,60 M porte).

### BASSO 5. Gemmini 16×16: non si ferma solo sui registri (§3)

Il §3 dice "Oggi, nei chip grandi, il limite sono i 2.048 registri". Per Gemmini 16×16 i k 44, 48, 56 si fermano su
un altro errore: "ErroreDividi: le memorie (219680 parole) non stanno in 44 core da 32768 parole"
(`gemmini/risultati/compilatore-corsa.txt`). È il posizionamento delle memorie (`dividi.py` righe 131-146, scelta
avida), non i registri. I numeri usati (k 72 si ferma sui registri, k 80 riesce) restano giusti; basta una riga.

## Punti aperti (da decidere con un test o una misura)

Concordo con O1-O7 del §8. Aggiungo:

- **A1 (dal MEDIO 1):** quanto vale in core per FPGA una memoria dati non uguale per tutti i core (solo i core che
  tengono memorie prendono 2 URAM). Si misura sui programmi già salvati (memorie per core, dato già nel compilatore) e
  poi con la sintesi del core (fase 3).
- **A2:** quale delle due spiegazioni del ponte porte/operazione è giusta. Riscontro che va nella direzione dei 9,8:
  lr10 ha 5,12 M / 97 = 52.784 istruzioni x86 per core, il nostro 64 core 24.088 per core
  (`istruzioni-verilator.txt` riga 61): 2,19 volte, quasi lo stesso 2,22 di lr2 contro il nostro Rocket grande. Lo
  spiegano tutte e due le ipotesi del §5, quindi non decide: decide O3 (Yosys).
- **A3:** il 1.292 viene dalla corsa con le catene, prima dello spostamento (VCPL 3.394); la corsa misurata con lo
  spostamento (VCPL 2.927) non stampa le parole per core. Il tetto 2.277 è già detto STIMATO e lo decide O2.

## Manca qualcosa per rispondere ai 4 punti?

1. Solo risultati salvati, nessuna compilazione: **sì, rispettato.**
2. Porte e core Rocket, 1 FPGA e 8: **quasi completo**; per 1 FPGA mancano tetto e riga "provato" (BASSO 4).
3. Memoria di programma condivisibile: **risposto in URAM, manca la parte misurata** chiesta da C7 (MEDIO 1).
4. Confronto con un pezzo di chip IA e Gemmini 16×16: **Gemmini sì; per un chip IA commerciale il numero di porte
   non c'è** e il documento lo dichiara (O6). Ho cercato anch'io: per NVDLA ci sono area (WikiChip) e LUT su FPGA
   (nv_small 74.575 LUT su ZCU102, arXiv 2508.16095, tab. I), non porte. Il buco è dichiarato bene, non è un errore.

## Riepilogo

| Voto | Quanti | Quali |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 1 | parte misurata della memoria (programma ≥ 70% dell'usato; dati 1,7-1,9% pieni) mancante |
| BASSO | 5 | "livello più basso"; riga 17 → 19; "excluding SRAMs" solo lr10; 1 FPGA senza tetto; ErroreDividi |

**Verdetto: PULITO** (zero CRITICO o ALTO provati).

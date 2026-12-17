# Revisore esterno, giro 2: CAPACITA.md e calcoli/ (17/12/2026)

Revisore indipendente: ho ricevuto solo i file e la domanda di Mirco. Non ho letto le revisioni precedenti in
`capacita/gstack/`. L'unico file che ho scritto è questo. Non ho modificato altri file e non ho fatto commit.

**Verdetto: NON PULITO.** C'è 1 rilievo ALTO provato (R1). Poi ci sono 2 rilievi BASSI. Non ci sono CRITICI.

## Cosa ho controllato e come

- **Ho rieseguito i due programmi.** Il comando `python3 -I capacita.py dati.txt | diff - risultato_capacita.txt`
  dà `PY_UGUALE`. Il comando `awk -f capacita.awk dati.txt | diff - risultato_capacita_awk.txt` dà `AWK_UGUALE`.
  Python e awk danno gli stessi numeri.
- **Ho fatto un terzo controllo partendo dai file grezzi** (`/tmp/rev2/c.py`). Ho ricalcolato il costo delle 8 FPGA:
  la somma per FPGA è 1.583.657 e 8 × 203.541 / 1.470.854 = 1,1071. Ho ricalcolato anche il tetto del programma,
  il bisogno di lr10, la tabella della condivisione (319/383, 354/425, 375/450, 395/474) e le copie di Gemmini.
  Tutto torna.
- **Ho confrontato ogni riga della tabella §3 con i file salvati.** Sono uguali:
  - `compilatore-corsa.txt`: rocket128 k 12, parole_max 4028, istruzioni 46908; serie k 80, parole_max 2951,
    istruzioni 217064 (riga 27); piccolo k 40 si ferma con "2193 registri".
  - `compilatore-corsa-2.txt`: piccolo k 44; serie k 72 si ferma con "2110 registri"; operazioni Gemmini 85485.
  - `sposta-64core-cpp.txt` e `t8-64core-k80.txt` ("core 28: 2604 registri, più di 2.048").
- **Ho letto le fonti pubbliche il 17/12 con WebFetch.** Le frasi citate ci sono tutte:
  - Parendi v2 (arxiv.org/html/2403.04714v2): "Using a generic gate library, we estimated sr2 and lr2 to have about
    200 and 320 thousand gates, respectively, while sr15 and lr10 have about 20 million gates (excluding SRAMs)".
    Nella tab. 3, "#I is the million number of x86 instructions per RTL cycle (Verilator)": lr10 5.12, lr2 0.09.
    C'è anche "Verilator v5.006", e "lrN is similar to srN, but we use large cores with an FPU and VM".
  - Manticore (arXiv 2301.09413), tab. 7: LUT 545, BRAM 4, URAM 2, DSP 1. Ci sono anche "The quantity of URAMs
    limits the number of cores to 398" e "Out of 800 available URAMs".
  - Gemmini (arXiv 1911.09925), fig. 6a: "Spatial Array (16x16) 116K", "Scratchpad (256 KB) 544K", "CPU (Rocket,
    1 core) 171K", Intel 22FFL.
  - ZeBu Server 5, scheda di marzo 2023: "Up to 3.8 billion gates, single rack".
  - FoldSim (arXiv 2611.26472, UCLA, Alveo V80): "with 4,096 logical Rocket tiles sharing just two physical
    copies" e "865 k versus 174 M".
  - WikiChip NVDLA: "2.4 mm²", 1024 MAC INT8, 16 nm. La pagina non dà un numero di porte.
  - Samsung DVCon India 2024: "SoC1 (1Billion Gates)", "SoC2 (2Billion Gates)" e "a pair of intricate SoCs (An
    Automotive chipset and an Exynos Premium Mobile SoC)".

## Rilievi corretti (con la prova)

### R1 — ALTO: il punto 2 del §1 e la riga "Oggi, Rocket" del §4 dicono "con il compilatore di oggi" una cosa che una misura del repo smentisce, per i chip fatti di core Rocket come i nostri

- **Cosa dice il documento.** Il §1 punto 2 dice: "Quanto ci starebbe con il compilatore di oggi, riempiendo i core
  [...] 129-284 core Rocket come i nostri". Il massimo, 284 (236 a 266 core), viene dalla riga "Oggi, Rocket" con
  carico 2.825. Il §4 dice che a 8 FPGA quel carico "non è ancora provato".
- **La misura.** Il file `lab/rtl-fpga/fase2/risultati/t8-64core-k80.txt` riguarda il Rocket a 64 core (i nostri
  core Rocket), su 8 FPGA, con il compilatore di oggi. A k 80 il carico è 1.470.854 / 640 = **2.298** operazioni per
  core, e la corsa si ferma: `calendario.ErroreCalendario: core 28: 2604 registri, più di 2.048`.
- **Il conto (`/tmp/rev2/c.py`).**
  - 284 core nostri valgono 284 × 1.470.854 / 64 = 6,53 M operazioni. A 320 core per FPGA serve un carico di
    6,53 M × 1,107 / (8 × 320) = **2.823**.
  - Per mettere il 64 core a quel carico servirebbe k = 72 per FPGA (1.470.854 × 1,107 / (8 × 2.825) = 72,05).
    La corsa a k 80, che è più leggera, già si ferma.
  - A 266 core per FPGA, la corsa che si ferma a 2.298 dice che oggi un chip di core Rocket ci sta con meno di
    8 × 266 × 2.298 = 4,89 M operazioni, cioè **meno di 213 core Rocket**. Il documento ne scrive 236.
- **Perché 2.825 non vale per i core Rocket.** Il carico 2.825 viene dal solo `rocket128`. È un chip a un core, su
  1 FPGA, con 2.022 registri in tutto (`compilatore-corsa.txt` riga 1): tutto il suo stato sta nei 2.048 registri
  di un solo core. Lo stesso documento lo ammette nel §1 punto 3 ("la corsa a 2.298 [...] si ferma sui registri").
  Così il punto 2 e il punto 3 del §1 si contraddicono.
- **Correzione proposta.**
  - Nel §1 punto 2 e nel §4, la riga "Oggi, Rocket 2.825" va scritta come valida solo per un chip piccolo a 1 FPGA.
  - Per i chip fatti di core Rocket su 8 FPGA, oggi il dato è questo: provato 718, si ferma a 2.298. Quindi oggi
    il tetto misurato è sotto 213 core Rocket (a 266 core per FPGA) o sotto 256 (a 320).
  - L'intervallo "oggi" va da 129 core (carico 1.539) a 159-191 core (carico 1.902). Nessuno dei due carichi è
    ancora provato a 8 FPGA.
  - I numeri di 2.825 e 2.873 vanno dopo il salvataggio dei registri (T3 passo 5), come fa già il §1 punto 3.

### R2 — BASSO: una fonte citata non contiene quello che le viene attribuito

- **Cosa dice il documento.** `dati.txt` (riga `soc_porte_min`) e il §7 dicono: "chip per auto e Exynos per
  telefoni, NON chip IA: aziende-ai/ANALISI.md riga 153".
- **Cosa c'è davvero.** La riga 153 di ANALISI.md dice solo "Sono SoC Samsung, non chip IA". "Auto" ed "Exynos"
  non ci sono (comando `sed -n 153p`, e `grep -i exynos` su `aziende-ai/` non trova niente).
- **Il fatto però è vero.** L'articolo Samsung dice: "a pair of intricate SoCs (An Automotive chipset and an Exynos
  Premium Mobile SoC)".
- **Correzione.** Citare direttamente l'articolo DVCon India 2024.

### R3 — BASSO: "Due chip diversi danno lo stesso intervallo" (§5)

- I numeri non sono lo stesso intervallo: lr10 dà 4,09-4,86 e lr2 dà 3,73-4,42 (`risultato_capacita.txt` §3).
  I due intervalli si sovrappongono (4,09-4,42), ma non sono uguali.
- **Correzione.** Scrivere "intervalli che si sovrappongono".

## Punti confermati

- §0 e i ritagli delle fonti: tutte le frasi citate fra virgolette sono state trovate nelle fonti (vedi sopra).
  I 97 core di lr10 sono marcati STIMATO, ed è giusto, perché Parendi scrive "similar to srN".
- §1 punto 1: il 64 core, 1,47 M operazioni, è compilato su 8 × 256 core, con 300 cicli uguali all'interprete. È
  MISURATO. In porte sono 5,5-7,1 M (STIMATO, conto giusto).
- §2: 266/320/400/480 core dalle URAM; BRAM 420/504; LUT 2.392; DSP 9.024. I conti sono giusti e il compilatore
  usa davvero 32.768 parole (2 URAM) per core: lo dicono gli errori "core da 32768 parole" di Gemmini.
- §3: tutti i carichi e il costo 1,107 sono uguali ai file.
- §3, il tetto del programma (2.873 e 2.137): li ho rifatti in un secondo modo, partendo dal 64 core vero su
  8 FPGA. Le sue istruzioni sono 2.213.087 per Vcycle (`sposta-64core-cpp.txt`), cioè 1,397 istruzioni per
  operazione messa (rocket128: 1,384). Con questo dato, al bisogno più alto di lr10 a 266 core (2.542) servono
  circa 3.552 parole medie, e 3.658 con uno sbilanciamento di 1,03. Sono sotto 4.096. La frase "2.873, sopra il
  bisogno di lr10 a 266 e 320" regge, con il margine indicato nel punto aperto A1.
- §1 punto 3: i bisogni di lr10 (2.141-2.542 a 266 core, 1.780-2.113 a 320) e il confronto con 2.873 e 2.137
  ("sotto a 266" per Gemmini: 2.137 < 2.141) sono giusti.
- §1 punto 4 e §7: i rapporti 31-181 (SoC) e 118-345 (ZeBu) sono giusti rispetto alla capacità usata, e le cifre
  delle fonti sono giuste. La differenza di unità fra le "porte" delle varie fonti è già dichiarata.
- §1 punto 5 e §7: 24-32 copie di Gemmini 16×16 (266 // 80 = 3, 320 // 80 = 4, k 80 MISURATO); 0,46-0,60 M
  porte; rapporto 2,52.
- §6: programma = 31,9% della memoria del core (1/3 delle URAM); 66,5 MiB su 200 e 80 su 240. La quota ripetuta è
  99,3% (uncore 9.735). La tabella G è giusta, e il tetto delle BRAM con 1 URAM di dati è giusto. Le condizioni
  (`SEND` con indirizzo assoluto, cambio del core in fase 3) sono scritte come non verificate. La citazione di
  FoldSim è esatta.
- §4: le conversioni in core nostri (22.982 operazioni per core) e in core di lr10 (42-50 mila) sono giuste.

## Punti aperti (si decidono con un test o una misura, non sono errori)

- **A1. Margine del tetto del programma a 266 core.** Nel 64 core su 8 FPGA a basso carico, lo sbilanciamento delle
  parole dentro la FPGA 0 è 1.282 / 1.129 = 1,136 (`catene-mux.txt` riga 74), non 1,03. Con 1,136 il bisogno più
  alto di lr10 a 266 core arriva a circa 4.035 parole su 4.096: un margine dell'1,5%. A carico alto lo
  sbilanciamento misurato è più basso (1,03-1,10 nelle corse a 1 FPGA), quindi non è un errore.
  - In più, `fase2/NUMERI.md` riporta stime più vecchie (4.290-5.112 istruzioni sul core più carico), che
    CAPACITA.md non cita.
  - Si decide con la corsa k 80 del 64 core dopo il salvataggio dei registri (già O2).
- **A2. Carico 2.825 su chip con molti core Rocket.** Serve la stessa corsa (k 72-80 dopo il salvataggio dei
  registri). Fino ad allora vale la correzione di R1.
- **A3. Porte per operazione (3,73-4,86).** È un ponte che passa dalle istruzioni x86. Lo misura O3 (Yosys sul
  Verilog già generato), che è lavoro nuovo e chiede il sì di Mirco.
- **A4. Unità delle "porte".** Non si sa se le porte di Samsung e di ZeBu includano le memorie. Il documento lo
  dichiara solo per ZeBu e Parendi: va aggiunto anche per i SoC Samsung. I rapporti 31-181 possono cambiare di un
  fattore che oggi non si conosce. La conclusione "un chip da miliardi di porte non ci sta" resta comunque.

## Conteggio

| Voto | Numero |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (R1) |
| MEDIO | 0 |
| BASSO | 2 (R2, R3) |

**Esito: NON PULITO.** Basta correggere R1: è una correzione di testo e di etichette, senza calcoli nuovi. Il
numero giusto ("oggi, chip di core Rocket su 8 FPGA: provato 64 core, sotto 213-256") esce dai file già salvati.
Dopo la correzione, il documento torna a un revisore nuovo.

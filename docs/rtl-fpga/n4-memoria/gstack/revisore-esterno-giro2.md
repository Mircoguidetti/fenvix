# N4: revisore esterno, giro 2 (18/12/2026)

Revisore: istanza di Claude nuova, con solo i file e la domanda. Non ho letto i rapporti precedenti in `gstack/` e nemmeno
i file in `/tmp/rev2/` che non sono miei: i miei programmi e i loro risultati stanno in `/tmp/rev2/g2/` (`firme.py`,
`quota.py`, `o8.py`, `conti_rev.py`, `gem80.*`). Non ho cambiato nessun file del lavoro e non ho fatto commit.

Domanda giudicata: O7, O8 e O5 per la forma del core della fase 3, con le etichette sui numeri e, per O5 e O8, i numeri
più una raccomandazione, senza decidere.

## Confermati (rifatti da capo, con prova)

1. **O7: la memoria più grande di lr10 è il banco di prova, 16.384 × 64 bit = 65.536 parole = 4 URAM: non sta nei
   64 KiB.** `SimTLRAM.sv` r. 317-319: `SimRAMLoadHex #(.SIZE(16384), .BITS(8), .LANES(8))`, indirizzo
   `auto_in_a_bits_address[16:3]`. Ho cercato con grep tutti gli array `reg [..] x [0:N]` del Verilog di lr10: il più
   grande dopo il banco di prova è `ram [0:2047]` da 64 bit (8.192 parole, la parte di `cc_banks_0_ext`); la cache dati
   unita dalle sue 32 parti da 8 bit fa 512 × 256 bit = 8.192 parole. 97 istanze di `TilePRCIDomain` in `DigitalTop.sv`
   (grep: 97).
2. **O7: soluzione A (banco di prova a 64 KiB).** Il Makefile di lr10 (`workloads/large/rocket/Makefile`, che include
   `medium/rocket/Makefile` r. 28) carica `mt-mm_32.hex`. Il dump r. 90-120: `_end+0x3f` = 0x80005a7f, `bgeu a0,a1`
   verso se stessa (solo l'hart 0 va avanti), `sll sp,sp,0xe` (STKSHIFT 14 in `crt.S`, pila 16 KiB). Quindi la corsa
   arriva al più a 0x80009a40 = 39.488 byte. Il `.hex` ha 8.192 righe e l'ultima non vuota è la 2.368. I numeri del
   documento sono giusti.
3. **I programmi rifatti sono quelli della fase 2.** Ho ricompilato Gemmini a k 80 con `compila_e_misura.py` in
   `/tmp/rev2/g2`: VCPL 3.969 e `cmp` dice che `core.tsv` e `memorie.tsv` sono **identici** a quelli in `risultati/`.
   Le righe citate esistono: `sposta-64core-cpp.txt` r. 2 (VCPL 2927, 1.470.854 operazioni) e `compilatore-corsa.txt`
   r. 27 (vcpl 3969, istruzioni 217064, parole_max 2951).
4. **O8: i numeri sono giusti** (`o8.py`, un terzo modo con best-fit invece di first-fit). Per FPGA nel 64 core: core
   con memorie 60-68, al posto 60-72, insieme 9-10, **uguale al limite inferiore** ceil(parole/16.384). In Gemmini:
   62, 69, 14 (anche questo uguale al limite inferiore). Il conto `parole = profondità × ceil(larghezza/16)` torna su
   tutte le 945 + 161 righe (0 errori). Il compilatore mette le memorie una dopo l'altra, senza allineamento
   (`compila.py` r. 131-136), quindi "al posto" conta bene le URAM. Con la proposta "1 su 4", core da 2 URAM che
   servono davvero: 5 per FPGA nel 64 core e 7 in Gemmini, contro 64 e 20 che ci sono.
5. **O5: le quote sono giuste, e le copie sono uguali davvero, non solo nel numero.** Con `quota.py` (legge il FNX-IR
   riga per riga) ottengo 64 × 21.723, 94,52%, e 256 × 115, 23,91%. Il documento controlla solo che le copie abbiano
   lo stesso numero di operazioni. Con `firme.py` ho fatto di più: ho confrontato le operazioni con gli operandi
   rinominati (dentro la copia o fuori). Le 64 copie del core Rocket hanno **una sola firma**, le 256 PE una sola, le
   16 corsie dell'unità di scala una sola.
6. **Core per FPGA e tabelle O5.** Ho rifatto tutte le righe delle tabelle §3 e §4 dalla formula
   min(URAM libere / (programma + dati), BRAM / BRAM per core): tornano (`conti_rev.py`, e le righe di
   `o8-o5-conti.txt` e `-awk.txt`).
7. **Con 4 BRAM per core le raccomandazioni seguono dai numeri.** O8 porta i core da 266/320 a 420/504 (tetto BRAM).
   O5 dopo O8 non aggiunge core. Senza O8, O5 dà 288-370 contro 420 di O8. Una prova in più per i 4 BRAM, che il
   documento non usa: in `isa.csv` `LUT` legge 4 registri (`a b c d`). Con 1 scrittura e 1 lettura per BRAM servono 4
   copie del banco dei registri, a meno di far lavorare i BRAM a doppio clock. Quindi "2 BRAM per core" non è il caso
   più probabile. È STIMATO: lo dice la sintesi.

## Da correggere (con la prova)

**M1. MEDIO: il guadagno di O5 nel caso "2 BRAM per core" è confrontato solo con O8 nella forma "1 su 4", non con la
forma di O8 che rende di più allo stesso costo.**
- Documento r. 62-64 e r. 215-216, 232-233: "O5 porta i core per FPGA da 533 / 640 a 630-840 / 756-1.008 (+18% /
  +58%)".
- Il file del documento stesso, `o8-o5-conti.txt`, sezione a 2 BRAM, dice "1 core su 8 con 2 URAM: … servono insieme
  al più 10 (basta) … core per FPGA 640 / 768" per il 64 core, e lo stesso per Gemmini (14, basta).
- La forma "1 su 8" è lo stesso lavoro della "1 su 4" (cambia solo quanti core hanno la memoria), ma dà 640 / 768.
  Contro di lei O5 aggiunge da +22% a +31% sul 64 core (778-840) e da −2% a +15% su Gemmini (630-738), non +18% / +58%.
- A 3 BRAM per core (`conti_rev.py`) "1 su 8" arriva già al tetto 560 / 672, quindi O5 aggiunge 0.
- Anche "A5 + 1 su 4" (due programmi per URAM, senza cambio dell'ISA) dà 800 / 960 a 2 BRAM, quasi quanto O5.
- Conseguenze: la raccomandazione "No per ora" su O5 diventa più forte, non cambia. Ma il numero con cui si
  "riapre" O5 è gonfiato. E nel §3 la forma proposta di O8 ("1 su 4") viene scelta con l'argomento "1 su 8 non dà core
  in più", che vale solo a 4 BRAM: a 2 BRAM "1 su 8" dà +20% di core (640 contro 533).
- Correzione: confrontare O5 con la forma migliore di O8 a parità di BRAM. Scrivere che la scelta fra "1 su 4" e
  "1 su 8" dipende dal BRAM per core e da A1 (più concentrazione con "1 su 8").

**B1. BASSO: tabella §1, r. 94: "Tutte le altre (5.497)" va scritto 5.502.** Nel file `o7-lr10-lista.tsv.gz`, su
5.605 memorie, quelle oltre 4.096 parole sono 1 (65.536) + 101 (8.192) + 1 (6.656) = 103. Quindi 5.605 − 103 = 5.502.
Le conclusioni non cambiano.

**B2. BASSO: "al posto basta" con "1 su 4" nel 64 core guarda solo le URAM, non i core.**
- Documento r. 178 ("servono 10 insieme, 72 al posto"); `conti_n4.py` e `.awk` scrivono "al_posto al più 72 (basta)".
- Ma nel 64 core le memorie stanno oggi in 66-68 core per FPGA (FPGA 0, 3, 4, 6, 7: `o8-o5-conti.txt`), e "1 su 4"
  ne dà 64. Quindi le memorie non possono restare tutte dove sono: almeno 2-4 per FPGA vanno spostate.
- La raccomandazione non cambia, perché propone già di metterle insieme.

**B3. BASSO: §4 r. 204-205, "si usa G = 8 (STIMATO; sotto 1 URAM di differenza su 80)": la differenza è di circa 3
URAM.**
- G 8 per tutto (PE e corsie): 80 × (0,524 + 0,476/8) = 46,7 URAM.
- G 32 per le PE e G 8 per le corsie: 80 × (0,524 + 0,3851/32 + 0,0909/8) = 43,8 (`conti_rev.py`).
- L'errore va nella direzione prudente (sottostima O5) e non cambia la raccomandazione.

## Aperti (si chiudono solo con un test o una misura)

- **P1 (A1 su lr10).** La prova A1 del documento (il VCPL con le memorie in pochi core) è prevista solo sul 64 core e
  su Gemmini. lr10 è il chip per cui serve O7 e nel suo Verilog ha 5.605 memorie, contro le 945 del 64 core.
  - Con "1 su 4" a 320 core per FPGA su 8 FPGA ci sono 640 core con memoria: circa 8,8 memorie per core con memoria
    (contro 945 / 512 = 1,8 nel 64 core).
  - Non è provato che il VCPL salga: nel nostro FNX-IR le code piccole possono essere di meno (A3).
  - Si chiude con A3 (il FNX-IR di lr10) e poi con A1 rifatta anche su lr10.
- **P2 (A2 anticipata).** Il BRAM per core decide quanto valgono sia O5 sia O8 (M1), e le scelte vanno fatte prima
  della sintesi del core. Sintetizzare solo il banco dei registri (2.048 × 17 bit, 4 letture e 1 scrittura per ciclo)
  dà il numero prima della sintesi del core intero. Si chiude con quella sintesi (la regola chiede il sì di Mirco).
- **P3 (A4).** È già nel documento: la corsa di lr10 con `SIZE(8192)` contro `SIZE(16384)`. Nella stessa corsa
  conviene contare anche le operazioni: il nostro flusso fissa la memoria con `WithExtMemSize(0x10000)`
  (`fase1/rocket/FnxRocket.scala` r. 42), che è un parametro del sistema, non solo del banco di prova. Quindi "il chip
  non cambia" va confermato.

## Alla domanda di Mirco manca qualcosa?

- Manca il BRAM per core. È il numero che decide se O5 e la forma di O8 servono, e oggi è STIMATO (P2). Il documento
  lo scrive come A2, ma presenta i numeri a 2 BRAM come se O8 avesse una sola forma (M1).
- lr10, il chip per cui conta O7, non entra nelle misure di O8 e O5 (P1). La domanda non lo chiedeva, ma la forma del
  core vale anche per lr10.
- Le etichette ci sono su tutti i numeri che ho controllato. "Al posto" è scritto MISURATO per il posto e STIMATO per
  il conto, come deve.

## Verdetto

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO (M1), 3 BASSO (B1, B2, B3). Aperti: 3 (P1, P2, P3).

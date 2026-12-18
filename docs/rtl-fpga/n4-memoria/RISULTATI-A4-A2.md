# Risultati delle prove A4 e A2 (N4), 18/12/2026

Richiesta: Mirco, 18/12 12:59 UTC ("Sì ad A4 e A2 … O8 sì, O5 no per ora"). Piano: `PIANO-A4-A2.md`. Costo 0 €,
questa macchina. Programmi in `lab/rtl-fpga/n4-memoria/a4/` e `lab/rtl-fpga/n4-memoria/a2/`.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** A4 con due corse di Verilator 5.054 sul Verilog di lr10 di Parendi; A2 con Yosys 0.72 per
  UltraScale+ (celle dopo la sintesi).
- **RIPORTATO:** come Manticore porta i messaggi della rete nel banco dei registri (arXiv 2301.09413); quali FPGA ha il
  Vivado gratuito (pagina AMD "Vivado licensing options"); LUT e RAM distribuita della VU47P (guida AMD UltraScale+).
- **STIMATO:** i core per FPGA (formula del piano); la variante a doppia frequenza (non sintetizzata).
- **MISURATO con una simulazione:** che le varianti 2b e 2c del banco dei registri facciano la stessa cosa della 2.
- **NON verificato:** i tempi (frequenza) di tutte le varianti: Yosys non piazza; i LUT che darebbe Vivado.

## A4: lr10 con il banco di prova a 64 KiB

**Esito: sì.** Con il banco di prova a 64 KiB lr10 fa la stessa corsa che a 128 KiB.

**Come (MISURATO, `a4/prepara_a4.sh` e `a4/corsa_a4.sh`):** Verilog di Parendi (`BigRocket10x10CoreMeshConfig`,
commit 46cb8a7), Verilator 5.054 con le opzioni del Makefile di Parendi per x86, programma `mt-mm_32.hex`,
`+max-cycles=1000000`. Due corse: `SIZE(16384)` (128 KiB, com'è) e `SIZE(8192)` (64 KiB, `SimTLRAM.sv` r. 318). Le
misure sono in una copia di `SimRAMLoadHex.sv` che conta e non cambia il circuito.

| Misura (MISURATO) | 128 KiB | 64 KiB |
| --- | --- | --- |
| "Test passed" al ciclo | 451.524 | 451.524 |
| Voce più alta letta o scritta (voci da 8 byte) | 4.935 | 4.935 |
| Letture / scritture del banco di prova | 2.312 / 24 | 2.312 / 24 |
| Ultima scrittura al ciclo | 430.699 | 430.699 |
| Impronta delle scritture (FNV-1a) | 599429b53407891f | 599429b53407891f |
| Impronta dei primi 64 KiB alla fine | 400aef3865d9d447 | 400aef3865d9d447 |
| Tempo della corsa | 1.529 s | 1.789 s (girava insieme a un'altra compilazione) |

File: `a4/risultati/corsa-s16384.txt`, `corsa-s8192.txt`; Verilator `verilator-*.txt` (660 file C++, 7,2 GB, 319-347 s).
Tutta l'uscita delle due corse è uguale, tolti tempo e `SIZE` (confronto con `diff`).

**Cosa vuol dire:**
- La voce più alta è 4.935: il programma tocca i byte fino a (4.935 + 1) × 8 = **39.488** (38,6 KiB), lo stesso numero
  letto prima dal dump del programma (`N4-MEMORIA.md`, "In breve" punto 1 e §1). È sotto le 8.192 voci dei 64 KiB: nessun accesso sopra.
  Quindi la corsa a 64 KiB accede alle stesse voci per costruzione, e la seconda corsa lo conferma: stesso ciclo e
  stesse impronte.
- **O7, soluzione A confermata per il programma:** il banco di prova a 64 KiB basta, la memoria più grande sta in 2 URAM
  per core come oggi.
- **Limite:** prova il programma di Parendi sul suo chip, non il chip a 64 KiB del nostro flusso: quello resta A3
  (FIRRTL di lr10 con `WithExtMemSize(0x10000)`, memorie e operazioni nel nostro FNX-IR).

## A2: quanti BRAM per core usa il banco dei registri

**Vivado:** non si può avere qui. La rete della sessione rifiuta www.xilinx.com, download.amd.com e www.amd.com (403),
serve un account AMD, e il livello gratuito di Vivado (BASIC) non ha le Virtex UltraScale+: le ha da CORE in su, a
pagamento; gratis ci sono le Kintex UltraScale+ KU3P e KU5P (RIPORTATO, pagina AMD "Vivado licensing options", letta
il 18/12). La sintesi è fatta con **Yosys 0.72** (`yowasp-yosys` da PyPI, versione fissata) con
`synth_xilinx -family xcup`: famiglia UltraScale+, gli stessi blocchi RAMB36E2 / RAMB18E2 della VU47P. Yosys conta le
celle; non piazza e non dice la frequenza.

**Cosa si sintetizza:** solo il banco dei registri del core: 2.048 registri da 17 bit (`V` 16 bit + `C`, `ISA.md`
§1), 4 letture per ciclo (`LUT` legge 4 registri), lettura sincrona. Il contratto chiede **2 scritture per ciclo**:
"una porta di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` §4 r. 122-123).

**Risultato (MISURATO, `a2/sintesi_a2.sh`, `risultati/a2-sintesi.txt` e `a2-*.stat`; il banco dei registri sta sempre in
RAMB, mai in LUTRAM o flip-flop):**

| Variante | Scritture | BRAM da 36 Kb | LUT in più | FF | Core per FPGA (STIMATO) |
| --- | --- | --- | --- | --- | --- |
| 1. 4 copie da 1 lettura e 1 scrittura (come Manticore) | 1 | **4** (4 RAMB36E2) | 0 | 0 | **420 / 504** (tetto BRAM) |
| 2. Tabella "chi ha scritto per ultimo" (LVT) in flip-flop, vettore `reg [2047:0]`; 2 banchi × 4 copie | 2 | 8 (8 RAMB36E2) | 10.836 | 2.052 | 95 / 114 (tetto LUT) |
| 2b. Come la 2, tabella scritta come array `reg lvt [0:2047]` | 2 | 8 | 6.959 | 2.052 | 144 / 173 (tetto LUT) |
| 2c. Come la 2, tabella col metodo XOR (LaForest e Steffan): due tabelle da 1 scrittura in LUTRAM | 2 | 8 | 2.872 (312 di logica + 320 RAM64M8 da 8 LUT) | 4 | **186 / 223** (tetto LUTRAM; BRAM 210 / 252) |
| 3. Banco diviso: registri 0-1.023 scritti dalla pipeline, 1.024-2.047 dalla rete | 2 | **4** (8 RAMB18E2) | 68 | 4 | **420 / 504** (tetto BRAM) |
| 4. 2 copie a frequenza doppia, porta doppia (non sintetizzata) | 2 | 2 (STIMATO) | — | — | 533 / 640 (tetto URAM), se i BRAM reggono il doppio della frequenza |

Core per FPGA = min(URAM, BRAM, LUT, LUTRAM) (STIMATO, `a2/conti_a2.sh`, `risultati/a2-conti.txt`, due modi con gli
stessi numeri): URAM con O8 "1 core su 4" 533 / 640; BRAM floor(1.680 / b) e floor(2.016 / b); LUT con 1.303.640 LUT
(= 2.392 core × 545, `CAPACITA.md` r. 104; la VU47P ne ha 1.304K, guida AMD UltraScale+) e 545 LUT per core di
Manticore più i LUT in più della variante (anche le celle `INV` e gli 8 LUT di ogni RAM64M8); LUTRAM con 36,7 Mb di RAM
distribuita della VU47P (RIPORTATO, guida AMD UltraScale+) e 512 bit per RAM64M8. Il secondo modo conta i BRAM dalla
forma dei blocchi (RAMB36E2 = 2.048 × 18, RAMB18E2 = 1.024 × 18) e rilegge LUT e LUTRAM con awk: stessi numeri.

**Le varianti 2b e 2c fanno la stessa cosa della 2** (MISURATO, `a2/equivalenza_a2.sh`, `risultati/a2-equivalenza.txt`):
Verilator 5.054, 200.000 cicli con scritture casuali su pochi registri (lo stesso registro scritto dalle due porte in
cicli vicini, mai nello stesso ciclo) e confronto con un modello di riferimento: 0 errori su 799.996 controlli per le
varianti 2, 2b e 2c. La stessa prova con la 2c rotta apposta (metà delle scritture della rete perse) dà 133.216 errori:
la prova vede gli errori. Le varianti 2b e 2c vengono dai due revisori del giro 1.

**Una quarta forma con 2 scritture, non presa:** XOR sui dati (banco P scritto dalla pipeline, banco N dalla rete,
valore = P ^ N, 10 RAMB36E2, proposta dal revisore esterno: 168 / 201 core, tetto BRAM). Dà meno core della 2c, la
scrittura arriva un ciclo dopo (serve un ciclo in più o un inoltro, lo dice il revisore stesso) e la sua prova teneva le
due porte su registri diversi (pipeline in 0x00-0x3f, rete in 0x40-0x7f di ogni blocco da 128), quindi non provava lo
scontro sullo stesso registro.

**Cosa vuol dire:**
- Con il contratto di oggi (2 scritture) e un clock solo, tutte le forme sintetizzate usano 8 BRAM per core: il tetto
  è **210 / 252 core per FPGA** anche con zero LUT in più; la migliore misurata (2c) dà **186 / 223**. Con 1 scrittura
  o con il banco diviso si resta a 4 BRAM e **420 / 504**: circa 2,3 volte di più.
- Manticore non ha questo problema: i messaggi della rete diventano istruzioni `SET` scritte nella memoria di
  programma, quindi il banco ha una sola porta di scrittura (RIPORTATO, arXiv 2301.09413, app. A.2: "Each message is
  translated on the fly to a SET instruction and is written into instruction memory"; §5.1: "four write-mirrored and
  identical BRAMs"). `ISA.md` r. 126 dice "Differenza da Manticore: nessuna", ma la r. 123 (porta della rete in più) è
  una differenza.
- **Raccomandazione (decisione di Mirco, perché cambia il contratto `ISA.md` §4):** tenere 4 BRAM per core in uno di
  due modi. (a) Come Manticore: la porta della rete scrive nella memoria di programma come `SET` (1 scrittura nel
  banco, variante 1); costa un'istruzione per messaggio ricevuto. (b) Banco diviso (variante 3): i `SEND` scrivono solo
  nei registri 1.024-2.047, la pipeline solo in 0-1.023; nessuna istruzione in più, ma metà dei registri per ciascuno.
  Con tutti e due restano i 420 / 504 core per FPGA usati per O8. La variante 4 (2 BRAM, 2 scritture, `ISA.md` com'è)
  darebbe 533 / 640, ma solo se i BRAM reggono il doppio della frequenza del core: si vede solo con la sintesi vera
  della fase 3 (O1); se lì regge, è la strada che non cambia il contratto.

## Revisione

Piano: `plan-eng-review` (`gstack/10-plan-eng-review-a4-a2.md`, NON PULITO: 1 ALTO, 5 MEDIO, 3 BASSO) e revisore
esterno (`gstack/revisore-esterno-piano-a4-a2.md`, PULITO: 2 MEDIO, 1 BASSO); tutti corretti nel piano.

| Giro | gstack `review` (full, `--all-specialists`) | Revisore esterno (altra istanza di Claude, solo file e domanda) | Correzioni |
| --- | --- | --- | --- |
| 1 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO (95 / 114 dipende da come è scritta la tabella LVT: come array 144 / 173, XOR in LUTRAM 186 / 223; la doppia frequenza regge 2 scritture), 1 BASSO (`sintesi_a2.sh` ricopiava `.stat` vecchi se Yosys non li scriveva) — `gstack/11-review-a4-a2.md` | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO (con XOR sui dati 168 / 201, non 95 / 114), 2 BASSO (1.303.640 attribuito a `CAPACITA.md` §2; celle `INV` non contate) — `gstack/revisore-esterno-a4-a2.md` | varianti 2b e 2c sintetizzate e provate in simulazione contro un modello; XOR sui dati scritto con i motivi per cui non è preso; doppia frequenza con 2 scritture; controllo delle statistiche in `sintesi_a2.sh` (provato con `YOSYS=/bin/true`: si ferma); fonte di 1.303.640; `INV` e LUTRAM nei conti |
